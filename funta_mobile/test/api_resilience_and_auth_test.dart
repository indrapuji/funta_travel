import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:funta/config/api_endpoints.dart';
import 'package:funta/network/funta_http_client.dart';
import 'package:funta/network/mock_rest_server.dart';
import 'package:funta/repositories/auth_trip_repository.dart';
import 'package:funta/repositories/destination_repository.dart';
import 'package:funta/repositories/funta_api_repository.dart';
import 'package:funta/repositories/profile_favorite_repository.dart';
import 'package:funta/services/local_cache_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    FuntaLocalCacheService.instance.setPreferencesForTest(prefs);
    MockRestServer.resetAuthForTest();
    MockRestServer.resetSavedTripsForTest();
    FuntaHttpClient.onUnauthorized = null;
    FuntaHttpClient.tokenRefresher = null;
  });

  tearDown(() {
    FuntaLocalCacheService.instance.setPreferencesForTest(null);
    MockRestServer.resetAuthForTest();
    MockRestServer.resetSavedTripsForTest();
    FuntaHttpClient.onUnauthorized = null;
    FuntaHttpClient.tokenRefresher = null;
    AuthTripRepository.instance.setClientForTest(null);
    DestinationRepository.instance.setClientForTest(null);
    FuntaApiRepository.instance.setClientForTest(null);
    ProfileFavoriteRepository.instance.setClientForTest(null);
  });

  group('FuntaApiEndpoints catalog', () {
    test('contains 36 unique method+path definitions across 9 domains', () {
      expect(FuntaApiEndpoints.catalog.length, 36);
      final keys = FuntaApiEndpoints.catalog
          .map((e) => '${e.method} ${e.path}')
          .toSet();
      expect(keys.length, 36);

      final domains =
          FuntaApiEndpoints.catalog.map((e) => e.domain).toSet();
      expect(
        domains,
        containsAll([
          'system',
          'auth',
          'trips',
          'saved_trips',
          'destinations',
          'catalog',
          'routing',
          'profile',
          'favorites',
        ]),
      );
    });
  });

  group('FuntaHttpClient resilience and hooks', () {
    test('retries transient 503 GET responses and attaches X-Request-Id',
        () async {
      var attempts = 0;
      String? capturedRequestId;
      final client = FuntaHttpClient(
        maxRetries: 2,
        retryDelay: (_) async {},
        inner: MockClient((request) async {
          attempts++;
          capturedRequestId = request.headers['X-Request-Id'];
          if (attempts < 3) {
            return http.Response('{"message":"upstream busy"}', 503);
          }
          return http.Response('{"status":"ok"}', 200);
        }),
      );

      final response = await client.get(
        Uri.parse('https://api.funta.id/api/v1/health'),
      );

      expect(response.statusCode, 200);
      expect(attempts, 3);
      expect(capturedRequestId, isNotNull);
      expect(capturedRequestId!.startsWith('ft_'), isTrue);
    });

    test('retries GET on TimeoutException up to maxRetries', () async {
      var attempts = 0;
      final client = FuntaHttpClient(
        timeout: const Duration(milliseconds: 20),
        maxRetries: 1,
        retryDelay: (_) async {},
        inner: MockClient((request) async {
          attempts++;
          if (attempts == 1) {
            await Future<void>.delayed(const Duration(milliseconds: 80));
          }
          return http.Response('{"status":"ok"}', 200);
        }),
      );

      final response = await client.get(
        Uri.parse('https://api.funta.id/api/v1/tips'),
      );

      expect(response.statusCode, 200);
      expect(attempts, 2);
    });

    test('does not retry non-idempotent POST or deterministic 400 errors',
        () async {
      var postAttempts = 0;
      var badRequestAttempts = 0;

      final postClient = FuntaHttpClient(
        maxRetries: 2,
        retryDelay: (_) async {},
        inner: MockClient((request) async {
          postAttempts++;
          return http.Response('{"message":"bad gateway"}', 502);
        }),
      );
      final postRes = await postClient.post(
        Uri.parse('https://api.funta.id/api/v1/routes/compute'),
        body: '{}',
      );
      expect(postRes.statusCode, 502);
      expect(postAttempts, 1);

      final getClient = FuntaHttpClient(
        maxRetries: 2,
        retryDelay: (_) async {},
        inner: MockClient((request) async {
          badRequestAttempts++;
          return http.Response('{"message":"bad request"}', 400);
        }),
      );
      final getRes = await getClient.get(
        Uri.parse('https://api.funta.id/api/v1/destinations'),
      );
      expect(getRes.statusCode, 400);
      expect(badRequestAttempts, 1);
    });

    test('triggers onUnauthorized for protected 401 but ignores login 401',
        () async {
      final unauthorizedUrls = <Uri>[];
      final client = FuntaHttpClient(
        maxRetries: 0,
        onUnauthorized: (uri, _) => unauthorizedUrls.add(uri),
        inner: MockClient((request) async {
          return http.Response('{"message":"Unauthorized"}', 401);
        }),
      );

      await client.post(
        Uri.parse('https://api.funta.id${FuntaApiEndpoints.authLogin}'),
        body: '{}',
      );
      expect(unauthorizedUrls, isEmpty);

      await client.get(
        Uri.parse('https://api.funta.id${FuntaApiEndpoints.profile}'),
      );
      expect(unauthorizedUrls.length, 1);
      expect(unauthorizedUrls.first.path, FuntaApiEndpoints.profile);
    });

    test(
        'performs single-flight silent token refresh across concurrent 401 calls and replays with new token',
        () async {
      var refreshCalls = 0;
      var unauthorizedCount = 0;

      final client = FuntaHttpClient(
        maxRetries: 0,
        onUnauthorized: (_, __) => unauthorizedCount++,
        tokenRefresher: (failedToken) async {
          refreshCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          if (failedToken == 'expired_tok') {
            return 'fresh_tok';
          }
          return null;
        },
        inner: MockClient((request) async {
          final auth = request.headers['Authorization'];
          if (auth == 'Bearer fresh_tok') {
            return http.Response(
              jsonEncode({'path': request.url.path, 'ok': true}),
              200,
            );
          }
          return http.Response('{"message":"Expired"}', 401);
        }),
      );

      const staleHeaders = {'Authorization': 'Bearer expired_tok'};
      final responses = await Future.wait([
        client.get(
          Uri.parse('https://api.funta.id${FuntaApiEndpoints.profile}'),
          headers: staleHeaders,
        ),
        client.get(
          Uri.parse('https://api.funta.id${FuntaApiEndpoints.favorites}'),
          headers: staleHeaders,
        ),
      ]);

      expect(refreshCalls, 1);
      expect(unauthorizedCount, 0);
      expect(responses[0].statusCode, 200);
      expect(responses[1].statusCode, 200);
    });

    test('fires onUnauthorized when silent token refresh returns null',
        () async {
      var unauthorizedCount = 0;
      final client = FuntaHttpClient(
        maxRetries: 0,
        onUnauthorized: (_, __) => unauthorizedCount++,
        tokenRefresher: (_) async => null,
        inner: MockClient((request) async {
          return http.Response('{"message":"Expired"}', 401);
        }),
      );

      final res = await client.get(
        Uri.parse('https://api.funta.id${FuntaApiEndpoints.profile}'),
        headers: const {'Authorization': 'Bearer dead_tok'},
      );

      expect(res.statusCode, 401);
      expect(unauthorizedCount, 1);
    });
  });

  group('ETag and 304 Not Modified conditional caching', () {
    test('FuntaApiRepository sends If-None-Match and reuses cache on 304',
        () async {
      final serverClient =
          MockRestServer.createClient(simulatedLatency: Duration.zero);
      var totalRequests = 0;
      var notModifiedCount = 0;

      final spyClient = MockClient((request) async {
        totalRequests++;
        final forwarded = http.Request(request.method, request.url)
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes;
        final res = await serverClient.send(forwarded);
        final bytes = await res.stream.toBytes();
        if (res.statusCode == 304) {
          notModifiedCount++;
        }
        return http.Response.bytes(bytes, res.statusCode, headers: res.headers);
      });

      final repo = FuntaApiRepository(client: spyClient);

      final first = await repo.fetchFestivals();
      expect(first, isNotEmpty);
      expect(totalRequests, 1);
      expect(notModifiedCount, 0);

      final storedEtag = await FuntaLocalCacheService.instance
          .readCachedEtag('festivals_all_any_all');
      expect(storedEtag, isNotNull);
      expect(storedEtag!.startsWith('W/"'), isTrue);

      final second = await repo.fetchFestivals();
      expect(second.length, first.length);
      expect(totalRequests, 2);
      expect(notModifiedCount, 1);
    });

    test('DestinationRepository reuses cached page cleanly on 304', () async {
      var requestCount = 0;
      String? seenIfNoneMatch;

      final client = MockClient((request) async {
        requestCount++;
        seenIfNoneMatch = request.headers['If-None-Match'];
        if (seenIfNoneMatch == 'W/"dest_v1"') {
          return http.Response('', 304, headers: {'etag': 'W/"dest_v1"'});
        }
        return http.Response(
          jsonEncode({
            'status': 'success',
            'meta': {'total': 1, 'page': 1, 'limit': 10, 'total_pages': 1},
            'data': [
              {
                'id': 'dest_01',
                'name': 'Monas',
                'city': 'Jakarta',
                'district': 'Gambir',
                'category': 'Culture',
                'latitude': -6.1754,
                'longitude': 106.8272,
                'rating': 4.8,
                'ticket_price_idr': 15000,
                'estimated_visit_mins': 90,
                'open_hours': '08:00-16:00',
                'description': 'National Monument',
                'image_url': '',
              }
            ],
          }),
          200,
          headers: {'etag': 'W/"dest_v1"'},
        );
      });

      final repo = DestinationRepository(client: client);
      final first = await repo.fetchDestinations(city: 'Jakarta');
      expect(first.destinations.length, 1);
      expect(requestCount, 1);

      final second = await repo.fetchDestinations(city: 'Jakarta');
      expect(requestCount, 2);
      expect(seenIfNoneMatch, 'W/"dest_v1"');
      expect(second.destinations.length, 1);
      expect(second.destinations.first.name, 'Monas');
    });
  });

  group('FuntaLocalCacheService TTL and auth isolation', () {
    test('readCachedPayload enforces maxAge while keeping offline stale reads',
        () async {
      final cache = FuntaLocalCacheService.instance;
      const key = 'festivals_all_any_';
      await cache.writeCachedPayload(
        key,
        [
          {'id': 'fest_01', 'title': 'Jakarta Fair'},
        ],
        cachedAtMs: 100000,
      );

      final fresh = await cache.readCachedPayload(
        key,
        maxAge: const Duration(minutes: 5),
        nowMs: 150000,
      );
      expect(fresh, isA<List>());

      final expired = await cache.readCachedPayload(
        key,
        maxAge: const Duration(minutes: 5),
        nowMs: 500000,
      );
      expect(expired, isNull);

      final staleAllowed = await cache.readCachedPayload(key);
      expect(staleAllowed, isA<List>());
    });

    test('clearAuthScopedCaches purges private keys and keeps public catalogs',
        () async {
      final cache = FuntaLocalCacheService.instance;
      await cache.writeCachedPayload('user_profile_v1', {'name': 'Indra'});
      await cache.writeCachedPayload('my_trips_all_all_all', [
        {'id': 'trip_1'}
      ]);
      await cache.writeCachedPayload('saved_trips_remote_tok', [
        {'id': 'saved_1'}
      ]);
      await cache.writeCachedPayload('festivals_all_any_', [
        {'id': 'fest_1'}
      ]);

      await cache.clearAuthScopedCaches();

      expect(await cache.readCachedPayload('user_profile_v1'), isNull);
      expect(await cache.readCachedPayload('my_trips_all_all_all'), isNull);
      expect(await cache.readCachedPayload('saved_trips_remote_tok'), isNull);
      expect(await cache.readCachedPayload('festivals_all_any_'), isNotNull);
    });

    test('compresses large JSON payloads and round-trips cleanly', () async {
      final cache = FuntaLocalCacheService.instance;
      final largePayload = List.generate(
        20,
        (i) => {
          'id': 'dest_$i',
          'name': 'Destination Name Number $i',
          'city': 'Jakarta, Indonesia',
          'description':
              'Historic cultural landmark and culinary spot in central Jakarta.',
        },
      );

      await cache.writeCachedPayload('dest_list_jakarta_all', largePayload);
      final rawStored = await cache.readString('dest_list_jakarta_all');
      expect(rawStored, isNotNull);
      expect(rawStored!.startsWith('gz1:'), isTrue);

      final restored = await cache.readCachedPayload('dest_list_jakarta_all');
      expect(restored, isA<List>());
      expect((restored as List).length, 20);
      expect(restored.first['id'], 'dest_0');
    });

    test('bounded LRU evicts least-recently-used dest_list/places_ac keys',
        () async {
      final cache = FuntaLocalCacheService.instance;
      cache.setCacheLimitsForTest(maxEntries: 3, maxBytes: 1024 * 1024);

      await cache.writeCachedPayload('user_profile_v1', {'name': 'Indra'});
      await cache.writeCachedPayload('dest_list_k1', {'q': 1}, cachedAtMs: 100);
      await cache.writeCachedPayload('places_ac_k2', {'q': 2}, cachedAtMs: 200);
      await cache.writeCachedPayload('dest_list_k3', {'q': 3}, cachedAtMs: 300);

      // Promote k1 to MRU via read so k2 becomes the least-recently-used key.
      expect(await cache.readCachedPayload('dest_list_k1', nowMs: 350),
          {'q': 1});
      await Future<void>.delayed(Duration.zero);

      // Writing a 4th bounded key should evict places_ac_k2 while preserving k1, k3, k4.
      await cache.writeCachedPayload('places_ac_k4', {'q': 4}, cachedAtMs: 400);

      expect(cache.boundedCacheEntryCount, 3);
      expect(await cache.readCachedPayload('places_ac_k2'), isNull);
      expect(await cache.readCachedPayload('dest_list_k1'), {'q': 1});
      expect(await cache.readCachedPayload('dest_list_k3'), {'q': 3});
      expect(await cache.readCachedPayload('places_ac_k4'), {'q': 4});
      // Non-bounded user profile cache must remain untouched.
      expect(await cache.readCachedPayload('user_profile_v1'), {'name': 'Indra'});
    });

    test('bounded LRU enforces byte budget and clearBoundedCaches resets index',
        () async {
      final cache = FuntaLocalCacheService.instance;
      // Each envelope above encodes to ~60-61 bytes, so 2 entries (~121B) fit
      // within 150B while adding a 3rd (~182B) evicts the oldest entry.
      cache.setCacheLimitsForTest(maxEntries: 50, maxBytes: 150);

      await cache.writeCachedPayload(
        'dest_list_b1',
        {'text': 'alpha_unique_payload_01'},
        cachedAtMs: 10,
      );
      await cache.writeCachedPayload(
        'places_ac_b2',
        {'text': 'beta_unique_payload_02'},
        cachedAtMs: 20,
      );
      await cache.writeCachedPayload(
        'dest_list_b3',
        {'text': 'gamma_unique_payload_03'},
        cachedAtMs: 30,
      );

      expect(cache.boundedCacheTotalBytes, lessThanOrEqualTo(150));
      expect(await cache.readCachedPayload('dest_list_b1'), isNull);
      expect(await cache.readCachedPayload('places_ac_b2'), isNotNull);
      expect(await cache.readCachedPayload('dest_list_b3'), isNotNull);

      await cache.clearBoundedCaches();
      expect(cache.boundedCacheEntryCount, 0);
      expect(cache.boundedCacheTotalBytes, 0);
    });
  });

  group('MockRestServer health, register, refresh, and logout endpoints', () {
    late http.Client mockClient;

    setUp(() {
      mockClient = MockRestServer.createClient(simulatedLatency: Duration.zero);
    });

    test('checkHealth returns service readiness and 36 endpoint count',
        () async {
      final repo = FuntaApiRepository(client: mockClient);
      final data = await repo.checkHealth();

      expect(data['service'], 'funta-mock-api');
      expect(data['endpoints_count'], 36);
      expect(data['timestamp_ms'], isA<int>());
    });

    test('register creates new user session and rejects duplicate email (409)',
        () async {
      final authRepo = AuthTripRepository(client: mockClient);
      final profileRepo = ProfileFavoriteRepository(client: mockClient);

      final created = await authRepo.register(
        name: 'Sari Dewi',
        email: 'sari@funta.id',
        password: 'password123',
        phone: '+62 811 2233 4455',
      );

      expect(created.token.startsWith('mock_token_usr_'), isTrue);
      expect(created.name, 'Sari Dewi');
      expect(created.email, 'sari@funta.id');

      final profile = await profileRepo.fetchProfile(token: created.token);
      expect(profile.name, 'Sari Dewi');
      expect(profile.phone, '+62 811 2233 4455');

      expect(
        () => authRepo.register(
          name: 'Sari Duplicate',
          email: 'sari@funta.id',
          password: 'password123',
        ),
        throwsA(
          isA<AuthTripApiException>().having((e) => e.statusCode, 'code', 409),
        ),
      );
    });

    test('refreshSession validates active token and logout revokes access',
        () async {
      final authRepo = AuthTripRepository(client: mockClient);
      final profileRepo = ProfileFavoriteRepository(client: mockClient);

      final refreshed = await authRepo.refreshSession(
        token: MockRestServer.tokenWithTrips,
      );
      expect(refreshed.token, MockRestServer.tokenWithTrips);
      expect(refreshed.email, 'indra@funta.id');

      await authRepo.logout(token: MockRestServer.tokenWithTrips);

      // Revoked token cannot refresh or load profile until fresh login.
      expect(
        () => profileRepo.fetchProfile(token: MockRestServer.tokenWithTrips),
        throwsA(
          isA<ProfileApiException>().having((e) => e.statusCode, 'code', 401),
        ),
      );

      final relogin = await authRepo.login(
        email: 'indra@funta.id',
        password: '123456',
      );
      expect(relogin.token, MockRestServer.tokenWithTrips);
      final profileAfterLogin =
          await profileRepo.fetchProfile(token: relogin.token);
      expect(profileAfterLogin.email, 'indra@funta.id');
    });
  });
}
