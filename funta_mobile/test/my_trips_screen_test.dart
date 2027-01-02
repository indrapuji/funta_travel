import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:funta/models/user_trip_models.dart';
import 'package:funta/repositories/auth_trip_repository.dart';
import 'package:funta/repositories/funta_api_repository.dart';
import 'package:funta/screens/my_trips_screen.dart';
import 'package:funta/services/active_trip_progress_service.dart';
import 'package:funta/services/local_cache_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthTripRepository extends AuthTripRepository {
  final List<TripModel> tripsToReturn;

  _FakeAuthTripRepository({this.tripsToReturn = const []})
      : super(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({'status': 'success', 'data': []}),
              200,
            ),
          ),
        );

  @override
  Future<List<TripModel>> fetchMyTrips({
    required String token,
    String? status,
    String? tripType,
    String? planMode,
  }) async {
    return tripsToReturn;
  }
}

SavedTripSnapshot _savedSnap({
  required String id,
  required String tripName,
  required String destination,
  required String hotel,
  int totalDays = 1,
  int stopsCount = 4,
  int savedAtMs = 1000,
}) {
  return SavedTripSnapshot(
    id: id,
    tripName: tripName,
    destination: destination,
    hotel: hotel,
    transport: 'Public Transportation',
    departureTime: '08:00',
    returnTime: '20:00',
    isMulti: totalDays > 1,
    totalDays: totalDays,
    isCustom: false,
    stopsCount: stopsCount,
    distanceLabel: '15.0 km',
    costLabel: 'Rp 60.000',
    imageAsset: '',
    savedAtMs: savedAtMs,
    estimatedCostIdr: 60000,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final progressService = ActiveTripProgressService.instance;
  late List<Map<String, dynamic>> remoteSavedTrips;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    FuntaLocalCacheService.instance.setPreferencesForTest(prefs);
    progressService.resetForTest();
    remoteSavedTrips = <Map<String, dynamic>>[];

    FuntaApiRepository.instance.setClientForTest(
      MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'POST' && path == '/api/v1/saved-trips/sync') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final deleted =
              (body['deleted_ids'] as List?)?.cast<String>() ?? const [];
          remoteSavedTrips.removeWhere((m) => deleted.contains(m['id']));
          final incoming = (body['saved_trips'] as List?)
                  ?.whereType<Map<String, dynamic>>()
                  .toList() ??
              const [];
          for (final item in incoming) {
            remoteSavedTrips.removeWhere((m) => m['id'] == item['id']);
            remoteSavedTrips.add(item);
          }
          return http.Response(
            jsonEncode({'status': 'success', 'data': remoteSavedTrips}),
            200,
          );
        }
        if (request.method == 'PUT' &&
            path.startsWith('/api/v1/saved-trips/')) {
          final payload = jsonDecode(request.body) as Map<String, dynamic>;
          remoteSavedTrips.removeWhere((m) => m['id'] == payload['id']);
          remoteSavedTrips.add(payload);
          return http.Response(
            jsonEncode({'status': 'success', 'data': payload}),
            200,
          );
        }
        if (request.method == 'DELETE' &&
            path.startsWith('/api/v1/saved-trips/')) {
          final id = path.split('/').last;
          remoteSavedTrips.removeWhere((m) => m['id'] == id);
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {'deleted_id': id}
            }),
            200,
          );
        }
        return http.Response(
            jsonEncode({'status': 'success', 'data': []}), 200);
      }),
    );
  });

  tearDown(() {
    progressService.resetForTest();
    FuntaApiRepository.instance.setClientForTest(null);
    FuntaLocalCacheService.instance.setPreferencesForTest(null);
  });

  Future<void> pumpMyTrips(
    WidgetTester tester, {
    List<TripModel> repoTrips = const [],
  }) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    progressService.setAuthSession(authToken: 'test_token_widget');
    await tester.pumpWidget(
      MaterialApp(
        home: MyTripsScreen(
          showBottomNav: false,
          isGuest: false,
          authToken: 'test_token_widget',
          repository: _FakeAuthTripRepository(tripsToReturn: repoTrips),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('MyTripsScreen recommendations removal', () {
    testWidgets(
        'Upcoming tab shows empty state and never shows recommendations',
        (tester) async {
      await pumpMyTrips(tester);

      expect(find.text('No trips planned yet'), findsOneWidget);
      expect(find.text('Ready Circular Routes'), findsNothing);
      expect(find.textContaining('Curated'), findsNothing);
    });

    testWidgets('Upcoming tab renders Planned Trips without recommendations',
        (tester) async {
      await pumpMyTrips(
        tester,
        repoTrips: const [
          TripModel(
            id: 'u1',
            title: 'Upcoming Bandung Escape',
            city: 'Bandung, Indonesia',
            dateRange: 'Next Weekend',
            destinationCount: 4,
            totalDistanceKm: 18.4,
            status: 'Upcoming',
          ),
        ],
      );

      expect(find.text('Planned Trips'), findsOneWidget);
      expect(find.text('Upcoming Bandung Escape'), findsOneWidget);
      expect(find.text('Ready Circular Routes'), findsNothing);
    });

    testWidgets('Saved tab shows user saved empty state with zero presets',
        (tester) async {
      await pumpMyTrips(tester);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      expect(find.text('No saved trips yet'), findsOneWidget);
      expect(find.text('Ready Circular Routes'), findsNothing);
      expect(find.text('Explore Curated'), findsNothing);
    });
  });

  group('MyTripsScreen Saved tab city filter visibility', () {
    testWidgets('hides city filter when saved plans are all in one city',
        (tester) async {
      remoteSavedTrips = [
        _savedSnap(
          id: 'jkt_1',
          tripName: 'Jakarta Heritage Loop',
          destination: 'Jakarta, Indonesia',
          hotel: 'Thamrin Skyline Hotel, Jakarta',
          savedAtMs: 2000,
        ).toJson(),
        _savedSnap(
          id: 'jkt_2',
          tripName: 'Jakarta Food Trail',
          destination: 'Jakarta, Indonesia',
          hotel: 'Kemang Hotel, Jakarta',
          savedAtMs: 1000,
        ).toJson(),
      ];

      await pumpMyTrips(tester);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      expect(find.text('Jakarta Heritage Loop'), findsOneWidget);
      expect(find.text('Jakarta Food Trail'), findsOneWidget);
      expect(find.text('All Cities'), findsNothing);
    });

    testWidgets('shows city filter when saved plans cover more than one city',
        (tester) async {
      remoteSavedTrips = [
        _savedSnap(
          id: 'jkt_1',
          tripName: 'Jakarta Loop',
          destination: 'Jakarta, Indonesia',
          hotel: 'Thamrin Hotel, Jakarta',
          savedAtMs: 3000,
        ).toJson(),
        _savedSnap(
          id: 'bdg_1',
          tripName: 'Bandung Nature Loop',
          destination: 'Bandung, Indonesia',
          hotel: 'Dago Hotel, Bandung',
          savedAtMs: 2000,
        ).toJson(),
      ];

      await pumpMyTrips(tester);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      expect(find.text('All Cities'), findsOneWidget);
      expect(find.text('Jakarta'), findsOneWidget);
      expect(find.text('Bandung'), findsOneWidget);

      // Filter by Bandung
      await tester.tap(find.text('Bandung'));
      await tester.pumpAndSettle();

      expect(find.text('Bandung Nature Loop'), findsOneWidget);
      expect(find.text('Jakarta Loop'), findsNothing);
      expect(find.text('1 saved plan'), findsOneWidget);

      // Return to All Cities
      await tester.tap(find.text('All Cities'));
      await tester.pumpAndSettle();

      expect(find.text('Jakarta Loop'), findsOneWidget);
      expect(find.text('Bandung Nature Loop'), findsOneWidget);
    });
  });

  group('MyTripsScreen Saved tab sorting & deleting & cross-device sync', () {
    testWidgets(
        'sort bottom sheet reorders saved plans by Name A-Z and Longest',
        (tester) async {
      remoteSavedTrips = [
        _savedSnap(
          id: 'z_short_new',
          tripName: 'Zebra Quick Loop',
          destination: 'Jakarta, Indonesia',
          hotel: 'Hotel A, Jakarta',
          totalDays: 1,
          savedAtMs: 9000,
        ).toJson(),
        _savedSnap(
          id: 'a_long_old',
          tripName: 'Alpha Extended Tour',
          destination: 'Jakarta, Indonesia',
          hotel: 'Hotel B, Jakarta',
          totalDays: 4,
          stopsCount: 12,
          savedAtMs: 1000,
        ).toJson(),
      ];

      await pumpMyTrips(tester);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      // Default sort: Newest -> Zebra is Latest Saved Plan
      expect(find.text('Sort: Newest'), findsOneWidget);
      expect(find.text('Latest Saved Plan'), findsOneWidget);

      // Open sort sheet and select Name A-Z
      await tester.tap(find.text('Sort: Newest'));
      await tester.pumpAndSettle();

      expect(find.text('Sort Saved Plans'), findsOneWidget);
      await tester.tap(find.text('Name A–Z'));
      await tester.pumpAndSettle();

      expect(find.text('Sort: Name A–Z'), findsOneWidget);
      expect(find.text('Top Saved Plan'), findsOneWidget);

      final alphaY = tester.getTopLeft(find.text('Alpha Extended Tour')).dy;
      final zebraY = tester.getTopLeft(find.text('Zebra Quick Loop')).dy;
      expect(alphaY, lessThan(zebraY));

      // Change sort to Longest
      await tester.tap(find.text('Sort: Name A–Z'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Longest'));
      await tester.pumpAndSettle();

      expect(find.text('Sort: Longest'), findsOneWidget);
      final alphaLongestY =
          tester.getTopLeft(find.text('Alpha Extended Tour')).dy;
      final zebraLongestY = tester.getTopLeft(find.text('Zebra Quick Loop')).dy;
      expect(alphaLongestY, lessThan(zebraLongestY));
    });

    testWidgets(
        'deleting last plan in filtered city removes it and clears single-city filter',
        (tester) async {
      remoteSavedTrips = [
        _savedSnap(
          id: 'jkt_only',
          tripName: 'Jakarta Only Trip',
          destination: 'Jakarta, Indonesia',
          hotel: 'Hotel J, Jakarta',
          savedAtMs: 3000,
        ).toJson(),
        _savedSnap(
          id: 'bdg_only',
          tripName: 'Bandung Only Trip',
          destination: 'Bandung, Indonesia',
          hotel: 'Hotel B, Bandung',
          savedAtMs: 2000,
        ).toJson(),
      ];

      await pumpMyTrips(tester);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      // Filter down to Bandung
      await tester.tap(find.text('Bandung'));
      await tester.pumpAndSettle();
      expect(find.text('Bandung Only Trip'), findsOneWidget);

      // Tap delete icon and confirm
      final deleteButton = find.byTooltip('Delete saved trip').first;
      await tester.ensureVisible(deleteButton);
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      expect(find.text('Delete Saved Trip?'), findsOneWidget);
      await tester.tap(find.text('Yes, Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
          find.text('Removed "Bandung Only Trip" from Saved.'), findsOneWidget);

      // Flush remaining SnackBar timers
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(progressService.savedTrips.length, 1);
      expect(progressService.savedTrips.first.id, 'jkt_only');
      // Only 1 city left -> city filter row disappears and Jakarta trip is visible
      expect(find.text('All Cities'), findsNothing);
      expect(find.text('Jakarta Only Trip'), findsOneWidget);
    });

    testWidgets(
        'Sync button pulls newly added remote plans from another device',
        (tester) async {
      remoteSavedTrips = [
        _savedSnap(
          id: 'jkt_1',
          tripName: 'Local Saved Trip',
          destination: 'Jakarta, Indonesia',
          hotel: 'Thamrin Hotel, Jakarta',
          savedAtMs: 1000,
        ).toJson(),
      ];

      await pumpMyTrips(tester);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Local Saved Trip'), findsOneWidget);

      // Simulate another device saving a Bali trip to the backend
      remoteSavedTrips.add(
        _savedSnap(
          id: 'dps_2',
          tripName: 'Bali Cross-Device Loop',
          destination: 'Denpasar, Indonesia',
          hotel: 'Seminyak Resort, Denpasar',
          savedAtMs: 5000,
        ).toJson(),
      );

      await tester.tap(find.text('Sync'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Saved plans synced across devices.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Bali Cross-Device Loop'), findsOneWidget);
      // Now spans 2 cities -> city filter appears automatically
      expect(find.text('All Cities'), findsOneWidget);
      expect(find.text('Denpasar'), findsOneWidget);
    });
  });
}
