import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:funta/models/trip_progress_models.dart';
import 'package:funta/network/mock_rest_server.dart';
import 'package:funta/repositories/funta_api_repository.dart';
import 'package:funta/services/local_cache_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

SavedTripSnapshot _buildSampleSnapshot({
  required String id,
  required String tripName,
  String destination = 'Jakarta, Indonesia',
  String hotel = 'Thamrin Skyline Hotel, Jakarta',
  String transport = 'Public Transportation',
  bool isMulti = false,
  int totalDays = 1,
  bool isCustom = false,
  int stopsCount = 4,
  String distanceLabel = '14.8 km',
  String costLabel = 'Rp 45.000',
  int? estimatedCostIdr = 45000,
  required int savedAtMs,
}) {
  return SavedTripSnapshot(
    id: id,
    tripName: tripName,
    destination: destination,
    hotel: hotel,
    transport: transport,
    departureTime: '08:00',
    returnTime: '20:00',
    isMulti: isMulti,
    totalDays: totalDays,
    isCustom: isCustom,
    stopsCount: stopsCount,
    distanceLabel: distanceLabel,
    costLabel: costLabel,
    imageAsset: '',
    savedAtMs: savedAtMs,
    estimatedCostIdr: estimatedCostIdr,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    FuntaLocalCacheService.instance.setPreferencesForTest(prefs);
    MockRestServer.resetSavedTripsForTest();
  });

  tearDown(() {
    FuntaLocalCacheService.instance.setPreferencesForTest(null);
    MockRestServer.resetSavedTripsForTest();
  });

  group('SavedTripSnapshot & OfflineSyncOperation models', () {
    test('SavedTripSnapshot toJson and fromJson preserve all core fields', () {
      final snapshot = _buildSampleSnapshot(
        id: 'snap_01',
        tripName: 'Bandung Highlands Loop',
        destination: 'Bandung, Indonesia',
        hotel: 'Dago Heritage Hotel, Bandung',
        transport: 'Private Car',
        isMulti: true,
        totalDays: 3,
        isCustom: true,
        stopsCount: 9,
        distanceLabel: '54.2 km',
        costLabel: 'Rp 180.000',
        estimatedCostIdr: 180000,
        savedAtMs: 1735689600000,
      );

      final roundTrip = SavedTripSnapshot.fromJson(snapshot.toJson());

      expect(roundTrip.id, 'snap_01');
      expect(roundTrip.tripName, 'Bandung Highlands Loop');
      expect(roundTrip.destination, 'Bandung, Indonesia');
      expect(roundTrip.hotel, 'Dago Heritage Hotel, Bandung');
      expect(roundTrip.transport, 'Private Car');
      expect(roundTrip.isMulti, isTrue);
      expect(roundTrip.totalDays, 3);
      expect(roundTrip.isCustom, isTrue);
      expect(roundTrip.stopsCount, 9);
      expect(roundTrip.distanceLabel, '54.2 km');
      expect(roundTrip.costLabel, 'Rp 180.000');
      expect(roundTrip.estimatedCostIdr, 180000);
      expect(roundTrip.savedAtMs, 1735689600000);
    });

    test('SavedTripSnapshot fromJson provides safe defaults for missing fields', () {
      final parsed = SavedTripSnapshot.fromJson(const {});

      expect(parsed.id, isEmpty);
      expect(parsed.tripName, isEmpty);
      expect(parsed.transport, 'Public Transportation');
      expect(parsed.departureTime, '08:00');
      expect(parsed.returnTime, '20:00');
      expect(parsed.totalDays, 1);
      expect(parsed.stopsCount, 0);
      expect(parsed.distanceLabel, '0 km');
      expect(parsed.costLabel, 'Free');
    });

    test('OfflineSyncOperation serializes save and delete saved trip ops', () {
      const saveOp = OfflineSyncOperation(
        type: 'save_saved_trip',
        targetId: 'snap_02',
        token: 'tok_user',
        payload: {'id': 'snap_02', 'trip_name': 'Jogja Heritage'},
        queuedAtMs: 1000,
      );
      const deleteOp = OfflineSyncOperation(
        type: 'delete_saved_trip',
        targetId: 'snap_03',
        token: 'tok_user',
        payload: {},
        queuedAtMs: 2000,
      );

      final parsedSave = OfflineSyncOperation.fromJson(saveOp.toJson());
      final parsedDelete = OfflineSyncOperation.fromJson(deleteOp.toJson());

      expect(parsedSave.type, 'save_saved_trip');
      expect(parsedSave.targetId, 'snap_02');
      expect(parsedSave.token, 'tok_user');
      expect(parsedSave.payload['trip_name'], 'Jogja Heritage');

      expect(parsedDelete.type, 'delete_saved_trip');
      expect(parsedDelete.targetId, 'snap_03');
      expect(parsedDelete.queuedAtMs, 2000);
    });
  });

  group('MockRestServer /api/v1/saved-trips endpoints', () {
    late http.Client mockClient;

    setUp(() {
      mockClient = MockRestServer.createClient(simulatedLatency: Duration.zero);
    });

    test('rejects unauthenticated requests with 401', () async {
      final getRes = await mockClient.get(
        Uri.parse('https://api.funta.id/api/v1/saved-trips'),
      );
      final putRes = await mockClient.put(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/snap_1'),
        body: jsonEncode({'id': 'snap_1'}),
      );
      final syncRes = await mockClient.post(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/sync'),
        body: jsonEncode({'saved_trips': []}),
      );
      final delRes = await mockClient.delete(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/snap_1'),
      );

      expect(getRes.statusCode, 401);
      expect(putRes.statusCode, 401);
      expect(syncRes.statusCode, 401);
      expect(delRes.statusCode, 401);
    });

    test('PUT upserts and GET returns sorted saved trips newest first', () async {
      final headers = {
        'content-type': 'application/json',
        'Authorization': 'Bearer ${MockRestServer.tokenWithTrips}',
      };

      final older = _buildSampleSnapshot(
        id: 'old_1',
        tripName: 'Old Jakarta Plan',
        savedAtMs: 1000,
      );
      final newer = _buildSampleSnapshot(
        id: 'new_1',
        tripName: 'New Bandung Plan',
        destination: 'Bandung, Indonesia',
        savedAtMs: 5000,
      );

      final putOld = await mockClient.put(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/old_1'),
        headers: headers,
        body: jsonEncode(older.toJson()),
      );
      final putNew = await mockClient.put(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/new_1'),
        headers: headers,
        body: jsonEncode(newer.toJson()),
      );
      expect(putOld.statusCode, 200);
      expect(putNew.statusCode, 200);

      final getRes = await mockClient.get(
        Uri.parse('https://api.funta.id/api/v1/saved-trips'),
        headers: headers,
      );
      expect(getRes.statusCode, 200);
      final decoded = jsonDecode(getRes.body) as Map<String, dynamic>;
      final data = (decoded['data'] as List).cast<Map<String, dynamic>>();
      expect(data.length, 2);
      expect(data[0]['id'], 'new_1');
      expect(data[1]['id'], 'old_1');
    });

    test('POST /sync merges by newest saved_at_ms and deletes deleted_ids',
        () async {
      final headers = {
        'content-type': 'application/json',
        'Authorization': 'Bearer ${MockRestServer.tokenWithTrips}',
      };

      // Seed initial server item at timestamp 2000 + a doomed item
      await mockClient.put(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/shared_id'),
        headers: headers,
        body: jsonEncode(
          _buildSampleSnapshot(
            id: 'shared_id',
            tripName: 'Server Version',
            savedAtMs: 2000,
          ).toJson(),
        ),
      );
      await mockClient.put(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/to_delete'),
        headers: headers,
        body: jsonEncode(
          _buildSampleSnapshot(
            id: 'to_delete',
            tripName: 'Will Be Deleted',
            savedAtMs: 1500,
          ).toJson(),
        ),
      );

      // Sync with stale local version (should NOT overwrite timestamp 2000) + new plan + deleted_ids
      final syncRes = await mockClient.post(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/sync'),
        headers: headers,
        body: jsonEncode({
          'saved_trips': [
            _buildSampleSnapshot(
              id: 'shared_id',
              tripName: 'Stale Offline Version',
              savedAtMs: 1000,
            ).toJson(),
            _buildSampleSnapshot(
              id: 'device_b_id',
              tripName: 'Created on Device B',
              savedAtMs: 4000,
            ).toJson(),
          ],
          'deleted_ids': ['to_delete'],
        }),
      );
      expect(syncRes.statusCode, 200);
      final body = jsonDecode(syncRes.body) as Map<String, dynamic>;
      final merged = (body['data'] as List).cast<Map<String, dynamic>>();

      expect(merged.map((m) => m['id']).toList(), ['device_b_id', 'shared_id']);
      expect(merged[1]['trip_name'], 'Server Version');

      // Now incoming timestamp 6000 DOES overwrite Server Version
      final overwriteRes = await mockClient.post(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/sync'),
        headers: headers,
        body: jsonEncode({
          'saved_trips': [
            _buildSampleSnapshot(
              id: 'shared_id',
              tripName: 'Updated Newer Title',
              savedAtMs: 6000,
            ).toJson(),
          ],
        }),
      );
      final updatedList = ((jsonDecode(overwriteRes.body)
              as Map<String, dynamic>)['data'] as List)
          .cast<Map<String, dynamic>>();
      expect(updatedList[0]['id'], 'shared_id');
      expect(updatedList[0]['trip_name'], 'Updated Newer Title');
    });

    test('DELETE removes item and accounts stay isolated per token', () async {
      final userAHeaders = {
        'content-type': 'application/json',
        'Authorization': 'Bearer ${MockRestServer.tokenWithTrips}',
      };
      final userBHeaders = {
        'content-type': 'application/json',
        'Authorization': 'Bearer ${MockRestServer.tokenEmptyTrips}',
      };

      await mockClient.put(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/plan_a'),
        headers: userAHeaders,
        body: jsonEncode(
          _buildSampleSnapshot(
            id: 'plan_a',
            tripName: 'User A Private Plan',
            savedAtMs: 3000,
          ).toJson(),
        ),
      );

      // User B must not see User A's saved plan
      final userBGet = await mockClient.get(
        Uri.parse('https://api.funta.id/api/v1/saved-trips'),
        headers: userBHeaders,
      );
      final userBData =
          ((jsonDecode(userBGet.body) as Map<String, dynamic>)['data'] as List);
      expect(userBData, isEmpty);

      // User A deletes plan_a
      final delRes = await mockClient.delete(
        Uri.parse('https://api.funta.id/api/v1/saved-trips/plan_a'),
        headers: userAHeaders,
      );
      expect(delRes.statusCode, 200);

      final userAGet = await mockClient.get(
        Uri.parse('https://api.funta.id/api/v1/saved-trips'),
        headers: userAHeaders,
      );
      final userAData =
          ((jsonDecode(userAGet.body) as Map<String, dynamic>)['data'] as List);
      expect(userAData, isEmpty);
    });
  });

  group('FuntaApiRepository saved trips API methods', () {
    test('upsertSavedTrip sends PUT with auth header and payload', () async {
      late http.Request captured;
      final repo = FuntaApiRepository(
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {'id': 's1', 'trip_name': 'Saved Loop'},
            }),
            200,
          );
        }),
      );

      final res = await repo.upsertSavedTrip(
        token: 'tok_123',
        savedTrip: {'id': 's1', 'trip_name': 'Saved Loop'},
      );

      expect(captured.method, 'PUT');
      expect(captured.url.path, '/api/v1/saved-trips/s1');
      expect(captured.headers['Authorization'], 'Bearer tok_123');
      expect(res['trip_name'], 'Saved Loop');
    });

    test('syncSavedTrips sends POST /sync and caches merged response', () async {
      late Map<String, dynamic> sentBody;
      final repo = FuntaApiRepository(
        client: MockClient((request) async {
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': [
                {'id': 's1', 'trip_name': 'Remote Loop', 'saved_at_ms': 999},
              ],
            }),
            200,
          );
        }),
      );

      final list = await repo.syncSavedTrips(
        token: 'tok_sync',
        savedTrips: [
          {'id': 's2', 'trip_name': 'Local Loop', 'saved_at_ms': 500},
        ],
        deletedIds: const ['del_9'],
      );

      expect(sentBody['deleted_ids'], ['del_9']);
      expect((sentBody['saved_trips'] as List).length, 1);
      expect(list.length, 1);
      expect(list.first['id'], 's1');

      final cached = await FuntaLocalCacheService.instance
          .readCachedPayload('saved_trips_remote_tok_sync');
      expect(cached, isA<List>());
      expect((cached as List).length, 1);
    });

    test('fetchSavedTrips falls back to cache on 500 and throws on 401',
        () async {
      var mode = 'ok';
      final repo = FuntaApiRepository(
        client: MockClient((request) async {
          if (mode == '500') {
            return http.Response(
              jsonEncode({'message': 'Server down'}),
              500,
            );
          }
          if (mode == '401') {
            return http.Response(
              jsonEncode({'message': 'Unauthorized'}),
              401,
            );
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': [
                {'id': 'cached_1', 'trip_name': 'Cached Trip'},
              ],
            }),
            200,
          );
        }),
      );

      final initial = await repo.fetchSavedTrips(token: 'tok_cache');
      expect(initial.first['id'], 'cached_1');

      mode = '500';
      final fallback = await repo.fetchSavedTrips(token: 'tok_cache');
      expect(fallback.first['id'], 'cached_1');

      mode = '401';
      expect(
        () => repo.fetchSavedTrips(token: 'tok_cache'),
        throwsA(isA<FuntaApiException>()),
      );
    });

    test('deleteSavedTrip sends DELETE and throws FuntaApiException on error',
        () async {
      late http.Request captured;
      var status = 200;
      final repo = FuntaApiRepository(
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({'message': status == 200 ? 'ok' : 'Not found'}),
            status,
          );
        }),
      );

      await repo.deleteSavedTrip(token: 'tok_del', savedTripId: 'id_42');
      expect(captured.method, 'DELETE');
      expect(captured.url.path, '/api/v1/saved-trips/id_42');

      status = 404;
      expect(
        () => repo.deleteSavedTrip(token: 'tok_del', savedTripId: 'id_42'),
        throwsA(
          isA<FuntaApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });
  });
}
