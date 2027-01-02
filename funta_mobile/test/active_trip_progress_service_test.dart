import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:funta/repositories/funta_api_repository.dart';
import 'package:funta/services/active_trip_progress_service.dart';
import 'package:funta/services/local_cache_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

SavedTripSnapshot _makeSnap(
  String id,
  String name, {
  String destination = 'Jakarta, Indonesia',
  int savedAtMs = 1000,
  int totalDays = 1,
}) {
  return SavedTripSnapshot(
    id: id,
    tripName: name,
    destination: destination,
    hotel: 'Central Hotel, ${destination.split(',').first}',
    transport: 'Public Transportation',
    departureTime: '08:00',
    returnTime: '20:00',
    isMulti: totalDays > 1,
    totalDays: totalDays,
    isCustom: false,
    stopsCount: totalDays * 4,
    distanceLabel: '12.5 km',
    costLabel: 'Rp 50.000',
    imageAsset: '',
    savedAtMs: savedAtMs,
    estimatedCostIdr: 50000,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final service = ActiveTripProgressService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    FuntaLocalCacheService.instance.setPreferencesForTest(prefs);
    service.resetForTest();
    FuntaApiRepository.instance.setClientForTest(
      MockClient(
        (_) async => http.Response(
          jsonEncode({'status': 'success', 'data': []}),
          200,
        ),
      ),
    );
  });

  tearDown(() {
    service.resetForTest();
    FuntaApiRepository.instance.setClientForTest(null);
    FuntaLocalCacheService.instance.setPreferencesForTest(null);
  });

  group('Local saved trips persistence & restore', () {
    test(
        'saveTrip stores newest first, deduplicates by id, and restores from disk',
        () async {
      service.saveTrip(_makeSnap('s1', 'Jakarta Morning', savedAtMs: 1000));
      service.saveTrip(_makeSnap('s2', 'Bandung Weekend',
          destination: 'Bandung, Indonesia', savedAtMs: 2000));
      // Updating s1 moves it to index 0 without duplicating
      service.saveTrip(_makeSnap('s1', 'Jakarta Updated', savedAtMs: 3000));

      expect(service.savedTrips.length, 2);
      expect(service.savedTrips.first.id, 's1');
      expect(service.savedTrips.first.tripName, 'Jakarta Updated');
      expect(service.savedTrips[1].id, 's2');

      // Allow fire-and-forget cache write microtasks to complete
      await Future<void>.delayed(Duration.zero);

      // Simulate cold restart (clear in-memory state, keep SharedPreferences)
      service.resetForTest();
      expect(service.savedTrips, isEmpty);

      await service.restoreFromDisk();

      expect(service.savedTrips.length, 2);
      expect(service.savedTrips.first.tripName, 'Jakarta Updated');
      expect(service.savedTrips[1].id, 's2');
      // Both guest saves were also queued and restored
      expect(service.pendingSavedSyncCount, 2);
    });
  });

  group('Offline queue & automatic retry flush', () {
    test('queues save when offline and flushes to server when back online',
        () async {
      var serverOnline = false;
      final remoteStore = <Map<String, dynamic>>[];

      FuntaApiRepository.instance.setClientForTest(
        MockClient((request) async {
          if (!serverOnline) {
            return http.Response(jsonEncode({'message': 'Offline'}), 503);
          }
          if (request.method == 'PUT' &&
              request.url.path.startsWith('/api/v1/saved-trips/')) {
            final payload = jsonDecode(request.body) as Map<String, dynamic>;
            remoteStore.removeWhere((m) => m['id'] == payload['id']);
            remoteStore.add(payload);
            return http.Response(
              jsonEncode({'status': 'success', 'data': payload}),
              200,
            );
          }
          if (request.method == 'POST' &&
              request.url.path == '/api/v1/saved-trips/sync') {
            return http.Response(
              jsonEncode({'status': 'success', 'data': remoteStore}),
              200,
            );
          }
          return http.Response(
              jsonEncode({'status': 'success', 'data': []}), 200);
        }),
      );

      service.setAuthSession(authToken: 'tok_user_a');
      await Future<void>.delayed(Duration.zero);

      // Save while server returns 503
      service.saveTrip(_makeSnap('off_1', 'Offline Plan', savedAtMs: 5000));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(service.savedTrips.length, 1);
      expect(service.pendingSavedSyncCount, 1);
      expect(service.pendingSyncQueue.first.type, 'save_saved_trip');
      expect(remoteStore, isEmpty);

      // Server recovers and flush runs
      serverOnline = true;
      final flushed = await service.flushPendingSync();

      expect(flushed, 1);
      expect(service.pendingSavedSyncCount, 0);
      expect(remoteStore.length, 1);
      expect(remoteStore.first['id'], 'off_1');
    });

    test('removing unsent guest save cancels queued save without orphan delete',
        () async {
      service.saveTrip(_makeSnap('guest_1', 'Guest Plan', savedAtMs: 1000));
      await Future<void>.delayed(Duration.zero);
      expect(service.pendingSavedSyncCount, 1);

      service.removeSavedTrip('guest_1');
      await Future<void>.delayed(Duration.zero);

      expect(service.savedTrips, isEmpty);
      expect(service.pendingSavedSyncCount, 0);
    });

    test(
        'offline delete queues delete_saved_trip and prevents resurrection on sync',
        () async {
      var serverOnline = true;
      final remoteStore = <Map<String, dynamic>>[
        _makeSnap('srv_keep', 'Keep Me', savedAtMs: 1000).toJson(),
        _makeSnap('srv_del', 'Delete Me Offline', savedAtMs: 2000).toJson(),
      ];

      FuntaApiRepository.instance.setClientForTest(
        MockClient((request) async {
          if (!serverOnline) {
            return http.Response(jsonEncode({'message': 'Offline'}), 500);
          }
          if (request.method == 'DELETE') {
            final id = request.url.path.split('/').last;
            remoteStore.removeWhere((m) => m['id'] == id);
            return http.Response(
              jsonEncode({
                'status': 'success',
                'data': {'deleted_id': id}
              }),
              200,
            );
          }
          if (request.method == 'POST' &&
              request.url.path == '/api/v1/saved-trips/sync') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            final deletedIds =
                (body['deleted_ids'] as List?)?.cast<String>() ?? const [];
            remoteStore.removeWhere((m) => deletedIds.contains(m['id']));
            return http.Response(
              jsonEncode({'status': 'success', 'data': remoteStore}),
              200,
            );
          }
          return http.Response(
              jsonEncode({'status': 'success', 'data': []}), 200);
        }),
      );

      service.setAuthSession(authToken: 'tok_sync_del');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.savedTrips.map((s) => s.id), ['srv_del', 'srv_keep']);

      // Drop connection and delete 'srv_del'
      serverOnline = false;
      service.removeSavedTrip('srv_del');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(service.savedTrips.map((s) => s.id), ['srv_keep']);
      expect(service.pendingSavedSyncCount, 1);
      expect(service.pendingSyncQueue.first.type, 'delete_saved_trip');
      expect(service.pendingSyncQueue.first.targetId, 'srv_del');

      // Reconnect & sync: flushPendingSync runs DELETE first, and even if server
      // still returned srv_del in sync response before DELETE, deletedIds stops resurrection
      serverOnline = true;
      final ok = await service.syncSavedTripsFromServer();
      expect(ok, isTrue);
      expect(service.pendingSavedSyncCount, 0);
      expect(service.savedTrips.map((s) => s.id), ['srv_keep']);
    });
  });

  group('Cross-device sync & multi-account isolation', () {
    test(
        'syncSavedTripsFromServer pulls remote plans saved from another device',
        () async {
      final remoteByToken = <String, List<Map<String, dynamic>>>{
        'tok_account_a': [
          _makeSnap('remote_a1', 'Denpasar Sunset',
                  destination: 'Denpasar, Indonesia', savedAtMs: 8000)
              .toJson(),
        ],
        'tok_account_b': [
          _makeSnap('remote_b1', 'Yogyakarta Temples',
                  destination: 'Yogyakarta, Indonesia', savedAtMs: 9000)
              .toJson(),
        ],
      };

      FuntaApiRepository.instance.setClientForTest(
        MockClient((request) async {
          final auth = request.headers['Authorization'] ?? '';
          final token = auth.replaceFirst('Bearer ', '').trim();
          final items = remoteByToken[token] ?? const [];
          return http.Response(
            jsonEncode({'status': 'success', 'data': items}),
            200,
          );
        }),
      );

      // Sign in as Account A
      service.setAuthSession(authToken: 'tok_account_a');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(service.savedTrips.length, 1);
      expect(service.savedTrips.first.tripName, 'Denpasar Sunset');
      expect(service.savedTripsLastSyncedAt, isNotNull);

      // Switch to Account B: clears Account A data and pulls Account B plans
      service.setAuthSession(authToken: 'tok_account_b');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(service.savedTrips.length, 1);
      expect(service.savedTrips.first.tripName, 'Yogyakarta Temples');
    });

    test('onAppResumed triggers saved trips sync when authenticated', () async {
      var syncCalls = 0;
      FuntaApiRepository.instance.setClientForTest(
        MockClient((request) async {
          if (request.url.path == '/api/v1/saved-trips/sync') {
            syncCalls++;
            return http.Response(
              jsonEncode({
                'status': 'success',
                'data': [
                  _makeSnap('resumed_1', 'From Second Device', savedAtMs: 7000)
                      .toJson(),
                ],
              }),
              200,
            );
          }
          return http.Response(
              jsonEncode({'status': 'success', 'data': []}), 200);
        }),
      );

      service.setAuthSession(authToken: 'tok_resume');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final initialCalls = syncCalls;

      await service.onAppResumed();
      expect(syncCalls, greaterThan(initialCalls));
      expect(service.savedTrips.first.id, 'resumed_1');
    });
  });
}
