import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import '../config/api_endpoints.dart';
import '../services/smart_loop_service.dart';
import '../utils/funta_formatters.dart';
import '../utils/funta_geo.dart';
import 'mock_seed_data.dart';

class MockRestServer {
  static const String tokenWithTrips = 'mock_token_with_trips';
  static const String tokenEmptyTrips = 'mock_token_empty_trips';
  static const String _destinationsDbAsset = 'assets/mock/destinations_db.json';

  static const Duration _simulatedLatency = Duration(milliseconds: 600);
  static const Map<String, String> _jsonHeaders = {
    'content-type': 'application/json; charset=utf-8',
  };

  // In-memory mock server database keyed by Bearer token so updates persist across requests.
  static final Map<String, Map<String, dynamic>> _profilesByToken = {
    tokenWithTrips: {
      'id': 'usr_001',
      'name': 'Indra Puji',
      'email': 'indra@funta.id',
      'phone': '+62 812 3456 7890',
      'home_city': 'Jakarta, Indonesia',
      'bio': 'Weekend explorer chasing sunrises across Java & Denpasar.',
      'badge': 'Explorer',
      'travel_interests': [
        'Nature',
        'Culture',
        'Food',
        'Wellness',
      ],
      'completed_trips': 4,
      'visited_cities': 3,
    },
    tokenEmptyTrips: {
      'id': 'usr_002',
      'name': 'Explorer Baru',
      'email': 'baru@funta.id',
      'phone': '',
      'home_city': 'Jakarta, Indonesia',
      'bio': '',
      'badge': 'New Explorer',
      'travel_interests': <String>[],
      'completed_trips': 0,
      'visited_cities': 0,
    },
  };

  static final Map<String, Map<String, dynamic>> _preferencesByToken = {
    tokenWithTrips: {
      'daily_pace': 'balanced',
      'interests': ['Nature', 'Culture', 'Food', 'Wellness'],
      'transport': 'car',
      'budget': 'mid',
      'early_morning_starts': true,
      'avoid_toll_roads': false,
    },
    tokenEmptyTrips: {
      'daily_pace': 'balanced',
      'interests': ['Nature', 'Food'],
      'transport': 'car',
      'budget': 'mid',
      'early_morning_starts': true,
      'avoid_toll_roads': false,
    },
  };

  static final Map<String, List<String>> _favoritesByToken = {
    tokenWithTrips: [
      'dest_dps_01',
      'dest_ygj_01',
      'dest_dps_02',
      'dest_jkt_01',
    ],
    tokenEmptyTrips: <String>[],
  };

  static int _tripIdCounter = 5;

  static final Map<String, List<Map<String, dynamic>>> _tripsByToken = {
    tokenWithTrips: [
      {
        'id': 'trip_001',
        'title': 'Jakarta Day Trip',
        'city': 'Jakarta, Indonesia',
        'date_range': 'Dec 18',
        'destination_count': 4,
        'total_distance_km': 14.8,
        'status': 'Completed',
        'trip_type': 'single_day',
        'duration_days': 1,
        'is_multi_day': false,
        'is_custom': false,
        'plan_mode': 'picked',
        'transport': 'Public Transit',
        'hotel': 'Thamrin Skyline Hotel, Jakarta',
        'image_asset': 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        'completed_at_ms': 1797552000000,
      },
      {
        'id': 'trip_002',
        'title': 'Custom 1-Day',
        'city': 'Jakarta, Indonesia',
        'date_range': 'Dec 14',
        'destination_count': 4,
        'total_distance_km': 14.2,
        'status': 'Completed',
        'trip_type': 'single_day',
        'duration_days': 1,
        'is_multi_day': false,
        'is_custom': true,
        'plan_mode': 'from_scratch',
        'transport': 'Public Transit',
        'hotel': 'Thamrin Skyline Hotel, Jakarta',
        'image_asset': 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        'completed_at_ms': 1797206400000,
      },
      {
        'id': 'trip_003',
        'title': 'Jakarta Adventure',
        'city': 'Jakarta, Indonesia',
        'date_range': 'Dec 8 – 10',
        'destination_count': 8,
        'total_distance_km': 42.5,
        'status': 'Completed',
        'trip_type': 'multi_day',
        'duration_days': 3,
        'is_multi_day': true,
        'is_custom': false,
        'plan_mode': 'picked',
        'transport': 'Public Transit',
        'hotel': 'Thamrin Skyline Hotel, Jakarta',
        'image_asset': 'assets/images/jakarta_adventure_trip.jpg',
        'completed_at_ms': 1796860800000,
      },
      {
        'id': 'trip_004',
        'title': 'Custom 3-Day',
        'city': 'Jakarta, Indonesia',
        'date_range': 'Nov 28 – 30',
        'destination_count': 12,
        'total_distance_km': 71.6,
        'status': 'Completed',
        'trip_type': 'multi_day',
        'duration_days': 3,
        'is_multi_day': true,
        'is_custom': true,
        'plan_mode': 'from_scratch',
        'transport': 'Public Transit',
        'hotel': 'Thamrin Skyline Hotel, Jakarta',
        'image_asset': 'assets/images/dest_scbd_ashta_jakarta.jpg',
        'completed_at_ms': 1795996800000,
      },
    ],
    tokenEmptyTrips: <Map<String, dynamic>>[],
  };

  static final Map<String, List<Map<String, dynamic>>> _savedTripsByToken = {
    tokenWithTrips: <Map<String, dynamic>>[],
    tokenEmptyTrips: <Map<String, dynamic>>[],
  };

  static final List<Map<String, dynamic>> _festivals =
      MockSeedData.createFestivalsSeed();
  static final List<Map<String, dynamic>> _tips =
      MockSeedData.createTipsSeed();
  static final Map<String, List<Map<String, dynamic>>> _reviewsByDestinationId =
      MockSeedData.createReviewsSeed();
  static final List<Map<String, dynamic>> _routePresets =
      MockSeedData.createRoutePresetsSeed();
  static final List<Map<String, dynamic>> _placesAutocomplete =
      MockSeedData.createPlacesAutocompleteSeed();
  static final Map<String, Map<String, dynamic>> _itinerariesByTripId =
      MockSeedData.createTripItinerariesSeed();
  static final Map<String, Map<String, dynamic>> _accountsByEmail = {
    'indra@funta.id': {
      'id': 'usr_001',
      'name': 'Indra Puji',
      'email': 'indra@funta.id',
      'password': '123456',
      'token': tokenWithTrips,
    },
    'baru@funta.id': {
      'id': 'usr_002',
      'name': 'Explorer Baru',
      'email': 'baru@funta.id',
      'password': '123456',
      'token': tokenEmptyTrips,
    },
  };
  static final Map<String, Map<String, dynamic>> _resetCodesByEmail = {};
  static final Set<String> _revokedTokens = <String>{};
  static int _resetTokenCounter = 1;
  static int _reviewIdCounter = 100;
  static int _userIdCounter = 3;

  @visibleForTesting
  static void resetSavedTripsForTest() {
    _savedTripsByToken[tokenWithTrips] = <Map<String, dynamic>>[];
    _savedTripsByToken[tokenEmptyTrips] = <Map<String, dynamic>>[];
    _savedTripsByToken.removeWhere(
      (key, _) => key != tokenWithTrips && key != tokenEmptyTrips,
    );
  }

  @visibleForTesting
  static void resetAuthForTest() {
    _revokedTokens.clear();
    _accountsByEmail.removeWhere(
      (email, _) => email != 'indra@funta.id' && email != 'baru@funta.id',
    );
    _profilesByToken.removeWhere(
      (token, _) => token != tokenWithTrips && token != tokenEmptyTrips,
    );
    _preferencesByToken.removeWhere(
      (token, _) => token != tokenWithTrips && token != tokenEmptyTrips,
    );
    _favoritesByToken.removeWhere(
      (token, _) => token != tokenWithTrips && token != tokenEmptyTrips,
    );
    _tripsByToken.removeWhere(
      (token, _) => token != tokenWithTrips && token != tokenEmptyTrips,
    );
    _userIdCounter = 3;
  }

  static MockClient createClient({
    AssetBundle? assetBundle,
    Duration? simulatedLatency,
  }) {
    final bundle = assetBundle ?? rootBundle;
    final delay = simulatedLatency ?? _simulatedLatency;

    return MockClient((http.Request request) async {
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }

      final method = request.method.toUpperCase();
      final path = request.url.path;

      if (method == 'GET' && path == FuntaApiEndpoints.health) {
        return _handleHealth();
      }

      if (method == 'POST' && path == FuntaApiEndpoints.authLogin) {
        return _handleLogin(request);
      }

      if (method == 'POST' && path == FuntaApiEndpoints.authRegister) {
        return _handleRegister(request);
      }

      if (method == 'POST' && path == FuntaApiEndpoints.authRefresh) {
        return _handleRefreshToken(request);
      }

      if (method == 'POST' && path == FuntaApiEndpoints.authLogout) {
        return _handleLogout(request);
      }

      if (method == 'POST' && path == FuntaApiEndpoints.authForgotPassword) {
        return _handleForgotPassword(request);
      }

      if (method == 'POST' && path == FuntaApiEndpoints.authVerifyResetOtp) {
        return _handleVerifyResetOtp(request);
      }

      if (method == 'POST' && path == FuntaApiEndpoints.authResetPassword) {
        return _handleResetPassword(request);
      }

      if (method == 'GET' && path == '/api/v1/trips') {
        return _handleGetTrips(request);
      }

      if (method == 'POST' && path == '/api/v1/trips') {
        return _handleCreateTrip(request);
      }

      if (path.startsWith('/api/v1/trips/')) {
        final segments = path
            .substring('/api/v1/trips/'.length)
            .split('/')
            .where((s) => s.isNotEmpty)
            .toList();
        if (segments.length == 1 && method == 'GET') {
          return _handleGetTripById(request, segments[0]);
        }
        if (segments.length == 2 && segments[1] == 'itinerary') {
          if (method == 'GET') {
            return _handleGetTripItinerary(request, segments[0]);
          }
          if (method == 'PUT') {
            return _handleUpdateTripItinerary(request, segments[0]);
          }
        }
        if (segments.length == 2 &&
            segments[1] == 'progress' &&
            method == 'PATCH') {
          return _handlePatchTripProgress(request, segments[0]);
        }
      }

      if (method == 'GET' && path == '/api/v1/saved-trips') {
        return _handleGetSavedTrips(request);
      }

      if (method == 'POST' && path == '/api/v1/saved-trips/sync') {
        return _handleSyncSavedTrips(request);
      }

      if (path.startsWith('/api/v1/saved-trips/')) {
        final savedId = Uri.decodeComponent(
          path.substring('/api/v1/saved-trips/'.length),
        );
        if (savedId.isNotEmpty && !savedId.contains('/')) {
          if (method == 'PUT') {
            return _handleUpsertSavedTrip(request, savedId);
          }
          if (method == 'DELETE') {
            return _handleDeleteSavedTrip(request, savedId);
          }
        }
      }

      if (method == 'GET' && path == '/api/v1/festivals') {
        return _handleGetFestivals(request);
      }

      if (method == 'GET' && path.startsWith('/api/v1/festivals/')) {
        final festivalId = path.substring('/api/v1/festivals/'.length);
        if (festivalId.isNotEmpty && !festivalId.contains('/')) {
          return _handleGetFestivalById(festivalId);
        }
      }

      if (method == 'GET' && path == '/api/v1/tips') {
        return _handleGetTips(request);
      }

      if (method == 'GET' && path == '/api/v1/routes/presets') {
        return _handleGetRoutePresets(request);
      }

      if (method == 'GET' && path.startsWith('/api/v1/routes/presets/')) {
        final presetId = path.substring('/api/v1/routes/presets/'.length);
        if (presetId.isNotEmpty && !presetId.contains('/')) {
          return _handleGetRoutePresetById(presetId);
        }
      }

      if (method == 'POST' && path == '/api/v1/routes/compute') {
        return _handleComputeRoute(request);
      }

      if (method == 'GET' && path == '/api/v1/places/autocomplete') {
        return _handlePlacesAutocomplete(request);
      }

      if (method == 'GET' && path == '/api/v1/destinations') {
        return _handleGetDestinations(request, bundle);
      }

      if (path.startsWith('/api/v1/destinations/')) {
        final segments = path
            .substring('/api/v1/destinations/'.length)
            .split('/')
            .where((s) => s.isNotEmpty)
            .toList();
        if (segments.length == 1 && method == 'GET') {
          return _handleGetDestinationById(segments[0], bundle);
        }
        if (segments.length == 2 && segments[1] == 'reviews') {
          if (method == 'GET') {
            return _handleGetDestinationReviews(segments[0]);
          }
          if (method == 'POST') {
            return _handleAddDestinationReview(request, segments[0]);
          }
        }
      }

      if (method == 'GET' && path == '/api/v1/profile') {
        return _handleGetProfile(request);
      }

      if (method == 'PUT' && path == '/api/v1/profile') {
        return _handleUpdateProfile(request);
      }

      if (method == 'GET' && path == '/api/v1/profile/preferences') {
        return _handleGetPreferences(request);
      }

      if (method == 'PUT' && path == '/api/v1/profile/preferences') {
        return _handleUpdatePreferences(request);
      }

      if (method == 'GET' && path == '/api/v1/favorites') {
        return _handleGetFavorites(request, bundle);
      }

      if (method == 'POST' && path == '/api/v1/favorites') {
        return _handleAddFavorite(request, bundle);
      }

      if (method == 'DELETE' && path.startsWith('/api/v1/favorites/')) {
        final destinationId = path.substring('/api/v1/favorites/'.length);
        if (destinationId.isNotEmpty && !destinationId.contains('/')) {
          return _handleRemoveFavorite(request, destinationId);
        }
      }

      return _jsonResponse(
        404,
        {
          'status': 'error',
          'code': 404,
          'message': 'Endpoint $method $path tidak ditemukan',
        },
      );
    });
  }

  static Future<List<Map<String, dynamic>>> _loadDestinationsDb(
    AssetBundle bundle,
  ) async {
    final rawJson = await bundle.loadString(_destinationsDbAsset);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      return const [];
    }
    final list = decoded['destinations'];
    if (list is! List) {
      return const [];
    }
    return list
        .whereType<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<http.Response> _handleGetDestinations(
    http.Request request,
    AssetBundle bundle,
  ) async {
    final allItems = await _loadDestinationsDb(bundle);
    final params = request.url.queryParameters;

    final cityFilter = (params['city'] ?? 'All').trim();
    final categoryFilter = (params['category'] ?? 'All').trim();
    final searchFilter = (params['search'] ?? '').trim().toLowerCase();
    final sortParam = (params['sort'] ?? 'trending').trim().toLowerCase();

    final lat = double.tryParse(params['lat'] ?? '');
    final lng = double.tryParse(params['lng'] ?? '');
    final radiusKm = double.tryParse(params['radius_km'] ?? '');
    final minRating = double.tryParse(params['min_rating'] ?? '') ?? 0.0;
    final durationFilter = (params['duration'] ?? 'any').trim().toLowerCase();

    final page = math.max(1, int.tryParse(params['page'] ?? '1') ?? 1);
    final limit = math.max(1, int.tryParse(params['limit'] ?? '10') ?? 10);

    var filtered = allItems.where((item) {
      final itemCity = (item['city'] as String? ?? '').toLowerCase();
      final itemCategory = (item['category'] as String? ?? '').toLowerCase();
      final itemName = (item['name'] as String? ?? '').toLowerCase();
      final itemDistrict = (item['district'] as String? ?? '').toLowerCase();
      final itemRating = (item['rating'] as num?)?.toDouble() ?? 0.0;
      final itemVisitMins =
          (item['estimated_visit_mins'] as num?)?.toInt() ?? 0;

      final matchesCity = cityFilter.isEmpty ||
          cityFilter.toLowerCase() == 'all' ||
          itemCity == cityFilter.toLowerCase();

      final matchesCategory = categoryFilter.isEmpty ||
          categoryFilter.toLowerCase() == 'all' ||
          itemCategory == categoryFilter.toLowerCase();

      final matchesSearch = searchFilter.isEmpty ||
          itemName.contains(searchFilter) ||
          itemDistrict.contains(searchFilter) ||
          itemCity.contains(searchFilter);

      final matchesRating = minRating <= 0.0 || itemRating >= minRating;

      final matchesDuration = switch (durationFilter) {
        'short' => itemVisitMins < 120,
        'medium' => itemVisitMins >= 120 && itemVisitMins <= 240,
        'long' => itemVisitMins > 240,
        _ => true,
      };

      return matchesCity &&
          matchesCategory &&
          matchesSearch &&
          matchesRating &&
          matchesDuration;
    }).toList();

    if (lat != null && lng != null) {
      final withDistance = <Map<String, dynamic>>[];
      for (final item in filtered) {
        final itemLat = (item['latitude'] as num?)?.toDouble();
        final itemLng = (item['longitude'] as num?)?.toDouble();
        if (itemLat == null || itemLng == null) continue;

        final distance = FuntaGeo.haversineKm(lat, lng, itemLat, itemLng);
        if (radiusKm != null && distance > radiusKm) {
          continue;
        }
        final copy = Map<String, dynamic>.from(item);
        copy['distance_km'] = double.parse(distance.toStringAsFixed(2));
        withDistance.add(copy);
      }

      withDistance.sort((a, b) {
        final distA = (a['distance_km'] as num).toDouble();
        final distB = (b['distance_km'] as num).toDouble();
        return distA.compareTo(distB);
      });

      filtered = withDistance;
    } else if (sortParam == 'popularity') {
      filtered.sort((a, b) {
        final rA = (a['rating'] as num?)?.toDouble() ?? 0.0;
        final rB = (b['rating'] as num?)?.toDouble() ?? 0.0;
        return rB.compareTo(rA);
      });
    } else if (sortParam == 'duration') {
      filtered.sort((a, b) {
        final dA = (a['estimated_visit_mins'] as num?)?.toInt() ?? 0;
        final dB = (b['estimated_visit_mins'] as num?)?.toInt() ?? 0;
        return dA.compareTo(dB);
      });
    } else if (sortParam == 'nearest') {
      const refLat = -6.1944;
      const refLng = 106.8229;
      filtered.sort((a, b) {
        final distA = FuntaGeo.haversineKm(
          refLat,
          refLng,
          (a['latitude'] as num?)?.toDouble() ?? 0.0,
          (a['longitude'] as num?)?.toDouble() ?? 0.0,
        );
        final distB = FuntaGeo.haversineKm(
          refLat,
          refLng,
          (b['latitude'] as num?)?.toDouble() ?? 0.0,
          (b['longitude'] as num?)?.toDouble() ?? 0.0,
        );
        return distA.compareTo(distB);
      });
    }

    final total = filtered.length;
    final totalPages = total == 0 ? 1 : (total / limit).ceil();
    final startIndex = (page - 1) * limit;
    final endIndex = math.min(startIndex + limit, total);
    final pagedData = startIndex < total
        ? filtered.sublist(startIndex, endIndex)
        : <Map<String, dynamic>>[];

    return _cacheableJsonResponse(
      request,
      {
        'status': 'success',
        'code': 200,
        'message': 'Data destinasi berhasil diambil',
        'meta': {
          'total': total,
          'page': page,
          'limit': limit,
          'total_pages': totalPages,
        },
        'data': pagedData,
      },
    );
  }

  static Future<http.Response> _handleGetDestinationById(
    String id,
    AssetBundle bundle,
  ) async {
    final allItems = await _loadDestinationsDb(bundle);
    for (final item in allItems) {
      if ((item['id'] as String?) == id) {
        return _jsonResponse(
          200,
          {
            'status': 'success',
            'code': 200,
            'message': 'Detail destinasi berhasil diambil',
            'data': item,
          },
        );
      }
    }

    return _jsonResponse(
      404,
      {
        'status': 'error',
        'code': 404,
        'message': 'Destinasi dengan id "$id" tidak ditemukan',
      },
    );
  }

  static http.Response _handleLogin(http.Request request) {
    Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(request.body);
      if (decoded is! Map<String, dynamic>) {
        return _jsonResponse(
          400,
          {
            'status': 'error',
            'code': 400,
            'message': 'Format JSON tidak valid',
          },
        );
      }
      payload = decoded;
    } catch (_) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Body permintaan harus berupa JSON valid',
        },
      );
    }

    final email = (payload['email'] as String? ?? '').trim().toLowerCase();
    final password = payload['password'] as String? ?? '';

    final account = _accountsByEmail[email];
    if (account != null && account['password'] == password) {
      final token = account['token'] as String;
      _revokedTokens.remove(token);
      return _jsonResponse(
        200,
        {
          'status': 'success',
          'code': 200,
          'message': 'Login berhasil',
          'data': {
            'token': token,
            'user': {
              'id': account['id'],
              'name': account['name'],
              'email': account['email'],
            },
          },
        },
      );
    }

    return _jsonResponse(
      401,
      {
        'status': 'error',
        'code': 401,
        'message': 'Email atau password salah',
      },
    );
  }

  static http.Response _handleHealth() {
    return _jsonResponse(
      200,
      {
        'status': 'ok',
        'code': 200,
        'message': 'FUNTA API ready',
        'data': {
          'service': 'funta-mock-api',
          'version': '1.0.0',
          'endpoints_count': FuntaApiEndpoints.catalog.length,
          'timestamp_ms': DateTime.now().millisecondsSinceEpoch,
        },
      },
    );
  }

  static http.Response _handleRegister(http.Request request) {
    final payload = _tryDecodeJsonObject(request.body);
    if (payload == null) {
      return _badRequestResponse('Body permintaan harus berupa JSON valid');
    }

    final name = (payload['name'] as String? ?? '').trim();
    final email = (payload['email'] as String? ?? '').trim().toLowerCase();
    final phone = (payload['phone'] as String? ?? '').trim();
    final password = payload['password'] as String? ?? '';

    if (name.isEmpty) {
      return _badRequestResponse('Nama wajib diisi');
    }
    if (email.isEmpty || !email.contains('@')) {
      return _badRequestResponse('Masukkan alamat email yang valid');
    }
    if (password.length < 6) {
      return _badRequestResponse('Password minimal 6 karakter');
    }
    if (_accountsByEmail.containsKey(email)) {
      return _jsonResponse(
        409,
        {
          'status': 'error',
          'code': 409,
          'message': 'Email sudah terdaftar. Silakan login.',
        },
      );
    }

    final numericId = _userIdCounter++;
    final userId = 'usr_${numericId.toString().padLeft(3, '0')}';
    final token = 'mock_token_$userId';

    _accountsByEmail[email] = {
      'id': userId,
      'name': name,
      'email': email,
      'password': password,
      'token': token,
    };
    _profilesByToken[token] = {
      'id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'home_city': 'Jakarta, Indonesia',
      'bio': '',
      'badge': 'New Explorer',
      'travel_interests': <String>['Nature', 'Food'],
      'completed_trips': 0,
      'visited_cities': 0,
    };
    _preferencesByToken[token] = {
      'daily_pace': 'balanced',
      'interests': ['Nature', 'Food'],
      'transport': 'car',
      'budget': 'mid',
      'early_morning_starts': true,
      'avoid_toll_roads': false,
    };
    _favoritesByToken[token] = <String>[];
    _tripsByToken[token] = <Map<String, dynamic>>[];
    _savedTripsByToken[token] = <Map<String, dynamic>>[];

    return _jsonResponse(
      201,
      {
        'status': 'success',
        'code': 201,
        'message': 'Registrasi berhasil',
        'data': {
          'token': token,
          'user': {
            'id': userId,
            'name': name,
            'email': email,
          },
        },
      },
    );
  }

  static http.Response _handleRefreshToken(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final profile = _profilesByToken[token]!;
    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Token diperbarui',
        'data': {
          'token': token,
          'user': {
            'id': profile['id'],
            'name': profile['name'],
            'email': profile['email'],
          },
        },
      },
    );
  }

  static http.Response _handleLogout(http.Request request) {
    final token = _extractValidToken(request);
    if (token != null) {
      _revokedTokens.add(token);
    }
    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Logout berhasil',
        'data': {'logged_out': true},
      },
    );
  }

  static http.Response _handleForgotPassword(http.Request request) {
    final payload = _decodeBodyMap(request);
    if (payload == null) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Format JSON tidak valid',
        },
      );
    }

    final email = (payload['email'] as String? ?? '').trim().toLowerCase();
    if (email.isEmpty || !email.contains('@')) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Masukkan alamat email yang valid',
        },
      );
    }

    if (!_accountsByEmail.containsKey(email)) {
      return _jsonResponse(
        404,
        {
          'status': 'error',
          'code': 404,
          'message':
              'Email tidak terdaftar. Coba indra@funta.id atau baru@funta.id.',
        },
      );
    }

    final random = math.Random();
    final otp = (100000 + random.nextInt(900000)).toString();
    final expiresAtMs =
        DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch;
    _resetCodesByEmail[email] = {
      'otp': otp,
      'expires_at_ms': expiresAtMs,
      'verified': false,
      'reset_token': null,
    };

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Kode OTP verifikasi telah dikirim ke $email.',
        'data': {
          'email': email,
          'expires_in_seconds': 600,
          'demo_otp': otp,
        },
      },
    );
  }

  static http.Response _handleVerifyResetOtp(http.Request request) {
    final payload = _decodeBodyMap(request);
    if (payload == null) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Format JSON tidak valid',
        },
      );
    }

    final email = (payload['email'] as String? ?? '').trim().toLowerCase();
    final otp = (payload['otp'] as String? ?? '').trim();
    if (email.isEmpty || otp.length != 6) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Masukkan kode OTP 6 digit yang valid',
        },
      );
    }

    final entry = _resetCodesByEmail[email];
    if (entry == null) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Permintaan reset password tidak ditemukan. Kirim ulang kode.',
        },
      );
    }

    final expiresAtMs = (entry['expires_at_ms'] as num?)?.toInt() ?? 0;
    if (DateTime.now().millisecondsSinceEpoch > expiresAtMs) {
      _resetCodesByEmail.remove(email);
      return _jsonResponse(
        410,
        {
          'status': 'error',
          'code': 410,
          'message': 'Kode OTP sudah kedaluwarsa. Silakan minta kode baru.',
        },
      );
    }

    if (entry['otp'] != otp) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Kode OTP tidak sesuai. Periksa kembali kode Anda.',
        },
      );
    }

    final resetToken =
        'rst_${DateTime.now().millisecondsSinceEpoch}_${_resetTokenCounter++}';
    entry['verified'] = true;
    entry['reset_token'] = resetToken;

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Kode OTP berhasil diverifikasi.',
        'data': {
          'email': email,
          'reset_token': resetToken,
          'verified': true,
        },
      },
    );
  }

  static http.Response _handleResetPassword(http.Request request) {
    final payload = _decodeBodyMap(request);
    if (payload == null) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Format JSON tidak valid',
        },
      );
    }

    final email = (payload['email'] as String? ?? '').trim().toLowerCase();
    final resetToken = (payload['reset_token'] as String? ?? '').trim();
    final otp = (payload['otp'] as String? ?? '').trim();
    final newPassword = payload['new_password'] as String? ?? '';

    if (newPassword.length < 6) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Password baru minimal 6 karakter',
        },
      );
    }

    final account = _accountsByEmail[email];
    final entry = _resetCodesByEmail[email];
    if (account == null || entry == null) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Sesi reset password tidak valid atau sudah digunakan.',
        },
      );
    }

    final expiresAtMs = (entry['expires_at_ms'] as num?)?.toInt() ?? 0;
    if (DateTime.now().millisecondsSinceEpoch > expiresAtMs) {
      _resetCodesByEmail.remove(email);
      return _jsonResponse(
        410,
        {
          'status': 'error',
          'code': 410,
          'message': 'Sesi reset password sudah kedaluwarsa. Ulangi proses.',
        },
      );
    }

    final tokenValid = resetToken.isNotEmpty &&
        entry['verified'] == true &&
        entry['reset_token'] == resetToken;
    final otpValid = otp.isNotEmpty && entry['otp'] == otp;
    if (!tokenValid && !otpValid) {
      return _jsonResponse(
        403,
        {
          'status': 'error',
          'code': 403,
          'message': 'Verifikasi OTP tidak valid untuk mengubah password.',
        },
      );
    }

    account['password'] = newPassword;
    _resetCodesByEmail.remove(email);

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Password berhasil diperbarui. Silakan login kembali.',
        'data': {
          'email': email,
          'updated': true,
        },
      },
    );
  }

  static Map<String, dynamic>? _decodeBodyMap(http.Request request) {
    try {
      final decoded = jsonDecode(request.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Fall through to null.
    }
    return null;
  }

  static http.Response _handleGetTrips(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) {
      return _unauthorizedResponse();
    }

    final params = request.url.queryParameters;
    final statusFilter = (params['status'] ?? '').trim().toLowerCase();
    final tripTypeFilter = (params['trip_type'] ?? '').trim().toLowerCase();
    final planModeFilter = (params['plan_mode'] ?? '').trim().toLowerCase();

    final rawTrips = _tripsByToken[token] ?? <Map<String, dynamic>>[];
    final trips = rawTrips.where((t) {
      final status = (t['status'] as String? ?? '').trim().toLowerCase();
      final tripType = (t['trip_type'] as String? ?? '').trim().toLowerCase();
      final planMode = (t['plan_mode'] as String? ?? '').trim().toLowerCase();

      if (statusFilter.isNotEmpty && statusFilter != 'all' && status != statusFilter) {
        return false;
      }
      if (tripTypeFilter.isNotEmpty && tripTypeFilter != 'all' && tripType != tripTypeFilter) {
        return false;
      }
      if (planModeFilter.isNotEmpty && planModeFilter != 'all' && planMode != planModeFilter) {
        return false;
      }
      return true;
    }).map((t) => Map<String, dynamic>.from(t)).toList();

    trips.sort((a, b) {
      final aMs = (a['completed_at_ms'] as num?)?.toInt() ?? 0;
      final bMs = (b['completed_at_ms'] as num?)?.toInt() ?? 0;
      return bMs.compareTo(aMs);
    });

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': trips.isEmpty
            ? 'Belum ada rencana perjalanan tersimpan'
            : 'Daftar rencana perjalanan berhasil diambil',
        'meta': {
          'total': trips.length,
          'page': 1,
          if (statusFilter.isNotEmpty) 'status': statusFilter,
          if (tripTypeFilter.isNotEmpty) 'trip_type': tripTypeFilter,
          if (planModeFilter.isNotEmpty) 'plan_mode': planModeFilter,
        },
        'data': trips,
      },
    );
  }

  static http.Response _handleGetTripById(
    http.Request request,
    String tripId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) {
      return _unauthorizedResponse();
    }

    final rawTrips = _tripsByToken[token] ?? <Map<String, dynamic>>[];
    for (final trip in rawTrips) {
      if ((trip['id'] as String?) == tripId) {
        return _jsonResponse(
          200,
          {
            'status': 'success',
            'code': 200,
            'message': 'Detail perjalanan berhasil diambil',
            'data': Map<String, dynamic>.from(trip),
          },
        );
      }
    }

    return _jsonResponse(
      404,
      {
        'status': 'error',
        'code': 404,
        'message': 'Perjalanan dengan id "$tripId" tidak ditemukan',
      },
    );
  }

  static http.Response _handleCreateTrip(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(request.body);
      if (decoded is! Map<String, dynamic>) {
        return _jsonResponse(
          400,
          {
            'status': 'error',
            'code': 400,
            'message': 'Format JSON tidak valid',
          },
        );
      }
      payload = decoded;
    } catch (_) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Body permintaan harus berupa JSON valid',
        },
      );
    }

    final title = (payload['title'] as String? ?? '').trim();
    final city = (payload['city'] as String? ?? '').trim();
    if (title.isEmpty) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Judul perjalanan tidak boleh kosong',
        },
      );
    }
    if (city.isEmpty) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Kota tujuan tidak boleh kosong',
        },
      );
    }

    final dateRange = (payload['date_range'] as String? ?? '').trim();
    final destCount = (payload['destination_count'] as num?)?.toInt() ?? 4;
    final totalKm = (payload['total_distance_km'] as num?)?.toDouble() ?? 18.5;
    final rawStatus = (payload['status'] as String? ?? 'Upcoming').trim();
    final status = rawStatus.isEmpty ? 'Upcoming' : rawStatus;

    final rawTripType = (payload['trip_type'] as String? ?? '').trim().toLowerCase();
    final rawDays = (payload['duration_days'] as num?)?.toInt();
    final isMultiDay = payload['is_multi_day'] is bool
        ? payload['is_multi_day'] as bool
        : (rawTripType == 'multi_day' || (rawDays != null && rawDays > 1));
    final durationDays = rawDays != null && rawDays > 0
        ? rawDays
        : (isMultiDay ? 3 : 1);
    final rawPlanMode = (payload['plan_mode'] as String? ?? '').trim().toLowerCase();
    final isCustom = payload['is_custom'] is bool
        ? payload['is_custom'] as bool
        : (rawPlanMode == 'from_scratch' || rawPlanMode == 'custom');
    final planMode = rawPlanMode.isNotEmpty
        ? rawPlanMode
        : (isCustom ? 'from_scratch' : 'picked');
    final transport = (payload['transport'] as String? ?? 'Public Transit').trim();
    final hotel = (payload['hotel'] as String? ?? '').trim();
    final imageAsset = (payload['image_asset'] as String? ?? '').trim();
    final completedAtMs = (payload['completed_at_ms'] as num?)?.toInt() ??
        (status.toLowerCase() == 'completed'
            ? DateTime.now().millisecondsSinceEpoch
            : 0);

    final newId = 'trip_${_tripIdCounter.toString().padLeft(3, '0')}';
    _tripIdCounter++;

    final created = <String, dynamic>{
      'id': newId,
      'title': title,
      'city': city,
      'date_range': dateRange.isEmpty ? '15 – 17 Mar 2027' : dateRange,
      'destination_count': destCount < 1 ? 1 : destCount,
      'total_distance_km': totalKm < 0 ? 0.0 : totalKm,
      'status': status,
      'trip_type': isMultiDay || durationDays > 1 ? 'multi_day' : 'single_day',
      'duration_days': durationDays,
      'is_multi_day': isMultiDay || durationDays > 1,
      'is_custom': isCustom,
      'plan_mode': planMode,
      'transport': transport.isEmpty ? 'Public Transit' : transport,
      'hotel': hotel,
      if (imageAsset.isNotEmpty) 'image_asset': imageAsset,
      'completed_at_ms': completedAtMs,
    };

    final list =
        _tripsByToken.putIfAbsent(token, () => <Map<String, dynamic>>[]);
    list.insert(0, created);

    return _jsonResponse(
      201,
      {
        'status': 'success',
        'code': 201,
        'message': 'Rencana perjalanan berhasil ditambahkan',
        'data': Map<String, dynamic>.from(created),
      },
    );
  }

  static String? _extractValidToken(http.Request request) {
    final authHeader = _findHeaderIgnoreCase(request.headers, 'authorization');
    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return null;
    }
    final token = authHeader.substring('Bearer '.length).trim();
    if (_revokedTokens.contains(token) || !_profilesByToken.containsKey(token)) {
      return null;
    }
    return token;
  }

  static http.Response _unauthorizedResponse() {
    return _jsonResponse(
      401,
      {
        'status': 'error',
        'code': 401,
        'message': 'Unauthorized: silakan login terlebih dahulu',
      },
    );
  }

  static http.Response _handleGetProfile(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final profile = Map<String, dynamic>.from(_profilesByToken[token]!);
    final favCount = _favoritesByToken[token]?.length ?? 0;
    final completedCount = (_tripsByToken[token] ?? const [])
        .where((t) => (t['status'] as String? ?? '').toLowerCase() == 'completed')
        .length;

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Profil pengguna berhasil diambil',
        'data': {
          'id': profile['id'],
          'name': profile['name'],
          'email': profile['email'],
          'phone': profile['phone'],
          'home_city': profile['home_city'],
          'bio': profile['bio'],
          'badge': profile['badge'],
          'travel_interests': profile['travel_interests'],
          'stats': {
            'completed_trips': completedCount,
            'saved_places': favCount,
            'visited_cities': profile['visited_cities'] ?? 0,
          },
        },
      },
    );
  }

  static http.Response _handleUpdateProfile(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(request.body);
      if (decoded is! Map<String, dynamic>) {
        return _jsonResponse(
          400,
          {
            'status': 'error',
            'code': 400,
            'message': 'Format JSON tidak valid',
          },
        );
      }
      payload = decoded;
    } catch (_) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Body permintaan harus berupa JSON valid',
        },
      );
    }

    final name = (payload['name'] as String?)?.trim() ?? '';
    final email = (payload['email'] as String?)?.trim() ?? '';
    if (name.isEmpty) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Nama lengkap tidak boleh kosong',
        },
      );
    }
    if (email.isEmpty || !email.contains('@')) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Format email tidak valid',
        },
      );
    }

    final current = _profilesByToken[token]!;
    current['name'] = name;
    current['email'] = email;
    if (payload.containsKey('phone')) {
      current['phone'] = (payload['phone'] as String? ?? '').trim();
    }
    if (payload.containsKey('home_city')) {
      current['home_city'] = (payload['home_city'] as String? ?? '').trim();
    }
    if (payload.containsKey('bio')) {
      current['bio'] = (payload['bio'] as String? ?? '').trim();
    }
    if (payload['travel_interests'] is List) {
      current['travel_interests'] =
          (payload['travel_interests'] as List).whereType<String>().toList();
    }

    return _handleGetProfile(request);
  }

  static http.Response _handleGetPreferences(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Preferensi perjalanan berhasil diambil',
        'data': Map<String, dynamic>.from(_preferencesByToken[token]!),
      },
    );
  }

  static http.Response _handleUpdatePreferences(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(request.body);
      if (decoded is! Map<String, dynamic>) {
        return _jsonResponse(
          400,
          {
            'status': 'error',
            'code': 400,
            'message': 'Format JSON tidak valid',
          },
        );
      }
      payload = decoded;
    } catch (_) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Body permintaan harus berupa JSON valid',
        },
      );
    }

    const validPaces = {'relaxed', 'balanced', 'fast'};
    const validTransports = {'car', 'transit', 'cycling', 'walking'};
    const validBudgets = {'budget', 'mid', 'luxury'};

    final current = _preferencesByToken[token]!;
    final pace = (payload['daily_pace'] as String?)?.toLowerCase();
    if (pace != null && !validPaces.contains(pace)) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Nilai daily_pace tidak valid',
        },
      );
    }
    final transport = (payload['transport'] as String?)?.toLowerCase();
    if (transport != null && !validTransports.contains(transport)) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Nilai transport tidak valid',
        },
      );
    }
    final budget = (payload['budget'] as String?)?.toLowerCase();
    if (budget != null && !validBudgets.contains(budget)) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Nilai budget tidak valid',
        },
      );
    }

    if (pace != null) current['daily_pace'] = pace;
    if (transport != null) current['transport'] = transport;
    if (budget != null) current['budget'] = budget;
    if (payload['interests'] is List) {
      current['interests'] =
          (payload['interests'] as List).whereType<String>().toList();
    }
    if (payload['early_morning_starts'] is bool) {
      current['early_morning_starts'] = payload['early_morning_starts'];
    }
    if (payload['avoid_toll_roads'] is bool) {
      current['avoid_toll_roads'] = payload['avoid_toll_roads'];
    }

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Preferensi perjalanan berhasil disimpan',
        'data': Map<String, dynamic>.from(current),
      },
    );
  }

  static Future<http.Response> _handleGetFavorites(
    http.Request request,
    AssetBundle bundle,
  ) async {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final favIds = _favoritesByToken[token] ?? <String>[];
    final allItems = await _loadDestinationsDb(bundle);
    final byId = {
      for (final item in allItems)
        if (item['id'] is String) item['id'] as String: item,
    };

    final rawCategory =
        (request.url.queryParameters['category'] ?? 'All').trim();
    final filterLower = rawCategory.toLowerCase();

    final favorites = <Map<String, dynamic>>[];
    for (final id in favIds) {
      final dest = byId[id];
      if (dest == null) continue;
      if (filterLower.isNotEmpty && filterLower != 'all') {
        final catLower = (dest['category'] as String? ?? '').toLowerCase();
        if (catLower != filterLower) continue;
      }
      favorites.add(dest);
    }

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Daftar tempat favorit berhasil diambil',
        'meta': {
          'total': favIds.length,
          'filtered': favorites.length,
        },
        'favorite_ids': List<String>.from(favIds),
        'data': favorites,
      },
    );
  }

  static Future<http.Response> _handleAddFavorite(
    http.Request request,
    AssetBundle bundle,
  ) async {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(request.body);
      if (decoded is! Map<String, dynamic>) {
        return _jsonResponse(
          400,
          {
            'status': 'error',
            'code': 400,
            'message': 'Format JSON tidak valid',
          },
        );
      }
      payload = decoded;
    } catch (_) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'Body permintaan harus berupa JSON valid',
        },
      );
    }

    final destinationId = (payload['destination_id'] as String? ?? '').trim();
    if (destinationId.isEmpty) {
      return _jsonResponse(
        400,
        {
          'status': 'error',
          'code': 400,
          'message': 'destination_id wajib diisi',
        },
      );
    }

    final allItems = await _loadDestinationsDb(bundle);
    final exists = allItems.any((item) => item['id'] == destinationId);
    if (!exists) {
      return _jsonResponse(
        404,
        {
          'status': 'error',
          'code': 404,
          'message': 'Destinasi $destinationId tidak ditemukan',
        },
      );
    }

    final favList = _favoritesByToken.putIfAbsent(token, () => <String>[]);
    final alreadySaved = favList.contains(destinationId);
    if (!alreadySaved) {
      favList.insert(0, destinationId);
    }

    return _jsonResponse(
      alreadySaved ? 200 : 201,
      {
        'status': 'success',
        'code': alreadySaved ? 200 : 201,
        'message': alreadySaved
            ? 'Destinasi sudah ada di favorit'
            : 'Destinasi ditambahkan ke favorit',
        'data': {
          'destination_id': destinationId,
          'favorite_ids': List<String>.from(favList),
          'total': favList.length,
        },
      },
    );
  }

  static http.Response _handleRemoveFavorite(
    http.Request request,
    String destinationId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final favList = _favoritesByToken.putIfAbsent(token, () => <String>[]);
    final removed = favList.remove(destinationId);

    return _jsonResponse(
      removed ? 200 : 404,
      removed
          ? {
              'status': 'success',
              'code': 200,
              'message': 'Destinasi dihapus dari favorit',
              'data': {
                'destination_id': destinationId,
                'favorite_ids': List<String>.from(favList),
                'total': favList.length,
              },
            }
          : {
              'status': 'error',
              'code': 404,
              'message': 'Destinasi tidak ditemukan di daftar favorit',
            },
    );
  }

  static http.Response _handleGetFestivals(http.Request request) {
    final params = request.url.queryParameters;
    final cityFilter = (params['city'] ?? '').trim().toLowerCase();
    final featuredParam = (params['featured'] ?? '').trim().toLowerCase();
    final searchFilter = (params['search'] ?? '').trim().toLowerCase();

    final list = _festivals.where((item) {
      final city = (item['city'] as String? ?? '').toLowerCase();
      final title = (item['title'] as String? ?? '').toLowerCase();
      final venue = (item['venue'] as String? ?? '').toLowerCase();
      final summary = (item['summary'] as String? ?? '').toLowerCase();
      final isFeatured = item['is_featured'] == true;

      if (cityFilter.isNotEmpty && cityFilter != 'all' && city != cityFilter) {
        return false;
      }
      if (featuredParam == 'true' && !isFeatured) return false;
      if (featuredParam == 'false' && isFeatured) return false;
      if (searchFilter.isNotEmpty &&
          !title.contains(searchFilter) &&
          !venue.contains(searchFilter) &&
          !city.contains(searchFilter) &&
          !summary.contains(searchFilter)) {
        return false;
      }
      return true;
    }).map(_deepCloneMap).toList();

    list.sort((a, b) => (a['start_date'] as String? ?? '')
        .compareTo(b['start_date'] as String? ?? ''));

    return _cacheableJsonResponse(
      request,
      {
        'status': 'success',
        'code': 200,
        'message': 'Daftar festival berhasil diambil',
        'meta': {
          'total': list.length,
          if (cityFilter.isNotEmpty) 'city': cityFilter,
        },
        'data': list,
      },
    );
  }

  static http.Response _handleGetFestivalById(String festivalId) {
    for (final item in _festivals) {
      if ((item['id'] as String?) == festivalId) {
        return _jsonResponse(
          200,
          {
            'status': 'success',
            'code': 200,
            'message': 'Detail festival berhasil diambil',
            'data': _deepCloneMap(item),
          },
        );
      }
    }
    return _jsonResponse(
      404,
      {
        'status': 'error',
        'code': 404,
        'message': 'Festival dengan id "$festivalId" tidak ditemukan',
      },
    );
  }

  static http.Response _handleGetTips(http.Request request) {
    final cityFilter =
        (request.url.queryParameters['city'] ?? '').trim().toLowerCase();
    final cityShort = cityFilter.split(',').first.trim();

    final list = _tips.where((item) {
      if (cityShort.isEmpty || cityShort == 'all') return true;
      return (item['city'] as String? ?? '').toLowerCase() == cityShort;
    }).map(_deepCloneMap).toList();

    return _cacheableJsonResponse(
      request,
      {
        'status': 'success',
        'code': 200,
        'message': 'Tips perjalanan berhasil diambil',
        'meta': {'total': list.length},
        'data': list,
      },
    );
  }

  static http.Response _handleGetDestinationReviews(String destinationId) {
    final raw = _reviewsByDestinationId[destinationId] ?? const [];
    final reviews = raw.map(_deepCloneMap).toList();
    final avgRating = reviews.isEmpty
        ? 0.0
        : double.parse(
            (reviews.fold<int>(
                      0,
                      (sum, r) => sum + ((r['rating'] as num?)?.toInt() ?? 0),
                    ) /
                    reviews.length)
                .toStringAsFixed(1),
          );

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Ulasan destinasi berhasil diambil',
        'meta': {
          'destination_id': destinationId,
          'total': reviews.length,
          'average_rating': avgRating,
        },
        'data': reviews,
      },
    );
  }

  static http.Response _handleAddDestinationReview(
    http.Request request,
    String destinationId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final payload = _tryDecodeJsonObject(request.body);
    if (payload == null) {
      return _badRequestResponse('Body permintaan harus berupa JSON valid');
    }

    final rating = (payload['rating'] as num?)?.toInt() ?? 0;
    final comment = (payload['comment'] as String? ?? '').trim();
    if (rating < 1 || rating > 5) {
      return _badRequestResponse('Rating harus bernilai antara 1 hingga 5');
    }
    if (comment.isEmpty) {
      return _badRequestResponse('Komentar ulasan tidak boleh kosong');
    }

    final profile = _profilesByToken[token]!;
    final author = (profile['name'] as String? ?? 'Funta Explorer').trim();
    final parts =
        author.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : (author.isNotEmpty ? author[0].toUpperCase() : 'F');
    final tags = payload['tags'] is List
        ? (payload['tags'] as List).whereType<String>().toList()
        : <String>[];

    final review = <String, dynamic>{
      'id': 'rev_usr_${_reviewIdCounter++}',
      'author': author,
      'initials': initials,
      'visited_label': 'Visited recently',
      'rating': rating,
      'comment': comment,
      'tags': tags,
      'helpful_count': 0,
      'is_user_submitted': true,
    };

    final bucket = _reviewsByDestinationId.putIfAbsent(
      destinationId,
      () => <Map<String, dynamic>>[],
    );
    bucket.insert(0, review);

    return _jsonResponse(
      201,
      {
        'status': 'success',
        'code': 201,
        'message': 'Ulasan berhasil ditambahkan',
        'data': _deepCloneMap(review),
      },
    );
  }

  static http.Response _handleGetRoutePresets(http.Request request) {
    final params = request.url.queryParameters;
    final cityFilter =
        (params['city'] ?? '').trim().toLowerCase().split(',').first.trim();
    final tripTypeFilter = (params['trip_type'] ?? '').trim().toLowerCase();
    final daysFilter = int.tryParse(params['days'] ?? '');

    final list = _routePresets.where((item) {
      final itemCity = (item['city'] as String? ?? '')
          .toLowerCase()
          .split(',')
          .first
          .trim();
      final itemType = (item['trip_type'] as String? ?? '').toLowerCase();
      final itemDays = (item['duration_days'] as num?)?.toInt() ?? 0;

      if (cityFilter.isNotEmpty &&
          cityFilter != 'all' &&
          itemCity != cityFilter) {
        return false;
      }
      if (tripTypeFilter.isNotEmpty &&
          tripTypeFilter != 'all' &&
          itemType != tripTypeFilter) {
        return false;
      }
      if (daysFilter != null && daysFilter > 0 && itemDays != daysFilter) {
        return false;
      }
      return true;
    }).map(_deepCloneMap).toList();

    return _cacheableJsonResponse(
      request,
      {
        'status': 'success',
        'code': 200,
        'message': 'Preset rute berhasil diambil',
        'meta': {'total': list.length},
        'data': list,
      },
    );
  }

  static http.Response _handleGetRoutePresetById(String presetId) {
    for (final item in _routePresets) {
      if ((item['id'] as String?) == presetId) {
        return _jsonResponse(
          200,
          {
            'status': 'success',
            'code': 200,
            'message': 'Detail preset rute berhasil diambil',
            'data': _deepCloneMap(item),
          },
        );
      }
    }
    return _jsonResponse(
      404,
      {
        'status': 'error',
        'code': 404,
        'message': 'Preset rute dengan id "$presetId" tidak ditemukan',
      },
    );
  }

  static Map<String, dynamic>? _findUserTrip(String token, String tripId) {
    final userTrips = _tripsByToken[token] ?? const [];
    for (final trip in userTrips) {
      if ((trip['id'] as String?) == tripId) {
        return trip;
      }
    }
    return null;
  }

  static http.Response _handleGetTripItinerary(
    http.Request request,
    String tripId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final trip = _findUserTrip(token, tripId);
    if (trip == null) {
      return _jsonResponse(
        404,
        {
          'status': 'error',
          'code': 404,
          'message': 'Perjalanan dengan id "$tripId" tidak ditemukan',
        },
      );
    }

    final existing = _itinerariesByTripId[tripId];
    if (existing != null) {
      return _jsonResponse(
        200,
        {
          'status': 'success',
          'code': 200,
          'message': 'Itinerary berhasil diambil',
          'data': _deepCloneMap(existing),
        },
      );
    }

    final emptyItinerary = <String, dynamic>{
      'trip_id': tripId,
      'title': trip['title'],
      'hotel': trip['hotel'] ?? '',
      'transport': trip['transport'] ?? 'Public Transit',
      'departure_time': '08:00',
      'return_time': '19:30',
      'is_custom': trip['is_custom'] == true,
      'is_completed':
          (trip['status'] as String? ?? '').toLowerCase() == 'completed',
      'active_day_idx': 0,
      'days': <Map<String, dynamic>>[],
    };
    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Itinerary belum memiliki daftar perhentian',
        'data': emptyItinerary,
      },
    );
  }

  static http.Response _handleUpdateTripItinerary(
    http.Request request,
    String tripId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final trip = _findUserTrip(token, tripId);
    if (trip == null) {
      return _jsonResponse(
        404,
        {
          'status': 'error',
          'code': 404,
          'message': 'Perjalanan dengan id "$tripId" tidak ditemukan',
        },
      );
    }

    final payload = _tryDecodeJsonObject(request.body);
    if (payload == null) {
      return _badRequestResponse('Body permintaan harus berupa JSON valid');
    }

    final current = _itinerariesByTripId[tripId] ??
        <String, dynamic>{
          'trip_id': tripId,
          'title': trip['title'],
          'hotel': trip['hotel'] ?? '',
          'transport': trip['transport'] ?? 'Public Transit',
          'departure_time': '08:00',
          'return_time': '19:30',
          'is_custom': trip['is_custom'] == true,
          'is_completed':
              (trip['status'] as String? ?? '').toLowerCase() == 'completed',
          'active_day_idx': 0,
          'days': <Map<String, dynamic>>[],
        };

    final updated = _deepCloneMap(current);
    for (final key in [
      'title',
      'hotel',
      'transport',
      'departure_time',
      'return_time',
      'is_custom',
      'is_completed',
      'active_day_idx',
      'days',
    ]) {
      if (payload.containsKey(key)) {
        updated[key] = payload[key];
      }
    }
    updated['trip_id'] = tripId;
    _itinerariesByTripId[tripId] = updated;

    if (updated['days'] is List) {
      final daysList = updated['days'] as List;
      int totalStops = 0;
      for (final day in daysList) {
        if (day is Map<String, dynamic> && day['stops'] is List) {
          totalStops += (day['stops'] as List).length;
        }
      }
      if (totalStops > 0) trip['destination_count'] = totalStops;
      if (daysList.isNotEmpty) {
        trip['duration_days'] = daysList.length;
        trip['is_multi_day'] = daysList.length > 1;
        trip['trip_type'] = daysList.length > 1 ? 'multi_day' : 'single_day';
      }
    }
    if (updated['hotel'] is String) trip['hotel'] = updated['hotel'];
    if (updated['transport'] is String) {
      trip['transport'] = updated['transport'];
    }

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Itinerary berhasil disimpan',
        'data': _deepCloneMap(updated),
      },
    );
  }

  static http.Response _handlePatchTripProgress(
    http.Request request,
    String tripId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final trip = _findUserTrip(token, tripId);
    if (trip == null) {
      return _jsonResponse(
        404,
        {
          'status': 'error',
          'code': 404,
          'message': 'Perjalanan dengan id "$tripId" tidak ditemukan',
        },
      );
    }

    final payload = _tryDecodeJsonObject(request.body);
    if (payload == null) {
      return _badRequestResponse('Body permintaan harus berupa JSON valid');
    }

    final itinerary = _itinerariesByTripId.putIfAbsent(
      tripId,
      () => <String, dynamic>{
        'trip_id': tripId,
        'title': trip['title'],
        'hotel': trip['hotel'] ?? '',
        'transport': trip['transport'] ?? 'Public Transit',
        'departure_time': '08:00',
        'return_time': '19:30',
        'is_custom': trip['is_custom'] == true,
        'is_completed':
            (trip['status'] as String? ?? '').toLowerCase() == 'completed',
        'active_day_idx': 0,
        'days': <Map<String, dynamic>>[],
      },
    );

    if (payload['active_day_idx'] is num) {
      final idx = (payload['active_day_idx'] as num).toInt();
      itinerary['active_day_idx'] = idx < 0 ? 0 : idx;
    }

    if (payload['visited_stop_ids'] is List && itinerary['days'] is List) {
      final visitedSet = (payload['visited_stop_ids'] as List)
          .whereType<String>()
          .toSet();
      for (final day in itinerary['days'] as List) {
        if (day is Map<String, dynamic> && day['stops'] is List) {
          for (final stop in day['stops'] as List) {
            if (stop is Map<String, dynamic>) {
              final stopId = stop['id'] as String?;
              stop['visited'] = stopId != null && visitedSet.contains(stopId);
            }
          }
        }
      }
    }

    if (payload['is_completed'] is bool) {
      final completed = payload['is_completed'] as bool;
      itinerary['is_completed'] = completed;
      if (completed) {
        trip['status'] = 'Completed';
        trip['completed_at_ms'] = DateTime.now().millisecondsSinceEpoch;
      } else if ((trip['status'] as String? ?? '').toLowerCase() ==
          'completed') {
        trip['status'] = 'In Progress';
      }
    }

    int totalStops = 0;
    int visitedStops = 0;
    if (itinerary['days'] is List) {
      for (final day in itinerary['days'] as List) {
        if (day is Map<String, dynamic> && day['stops'] is List) {
          for (final stop in day['stops'] as List) {
            if (stop is Map<String, dynamic>) {
              totalStops++;
              if (stop['visited'] == true) visitedStops++;
            }
          }
        }
      }
    }
    final progressPct =
        totalStops == 0 ? 0 : ((visitedStops / totalStops) * 100).round();

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Progres perjalanan berhasil diperbarui',
        'data': {
          'trip_id': tripId,
          'status': trip['status'],
          'is_completed': itinerary['is_completed'] == true,
          'active_day_idx': itinerary['active_day_idx'] ?? 0,
          'total_stops': totalStops,
          'visited_stops': visitedStops,
          'progress_pct': progressPct,
        },
      },
    );
  }

  /// Mock Google Places API (New) style autocomplete endpoint.
  static http.Response _handlePlacesAutocomplete(http.Request request) {
    final params = request.url.queryParameters;
    final input = (params['input'] ?? '').trim().toLowerCase();
    final cityFilter =
        (params['city'] ?? '').trim().toLowerCase().split(',').first.trim();
    final typeFilter = (params['type'] ?? '').trim().toLowerCase();

    final suggestions = _placesAutocomplete.where((item) {
      final primary = (item['primary_text'] as String? ?? '').toLowerCase();
      final secondary = (item['secondary_text'] as String? ?? '').toLowerCase();
      final city = (item['city'] as String? ?? '').toLowerCase();
      final type = (item['type'] as String? ?? '').toLowerCase();

      if (cityFilter.isNotEmpty && cityFilter != 'all' && city != cityFilter) {
        return false;
      }
      if (typeFilter.isNotEmpty && typeFilter != 'all' && type != typeFilter) {
        return false;
      }
      if (input.isNotEmpty &&
          !primary.contains(input) &&
          !secondary.contains(input) &&
          !city.contains(input)) {
        return false;
      }
      return true;
    }).map(_deepCloneMap).toList();

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Saran lokasi berhasil diambil',
        'data': {
          'suggestions': suggestions,
        },
      },
    );
  }

  /// Mock Google Routes API (`computeRoutes`) style endpoint with Smart Loop
  /// nearest-neighbor + 2-opt optimization, traffic-aware ETA, Jakarta transit
  /// corridor hints, and opening-hours conflict checks.
  static http.Response _handleComputeRoute(http.Request request) {
    final payload = _tryDecodeJsonObject(request.body);
    if (payload == null) {
      return _badRequestResponse('Body permintaan harus berupa JSON valid');
    }

    final origin = _parseLatLng(payload['origin']);
    final destination = _parseLatLng(payload['destination']) ?? origin;
    if (origin == null || destination == null) {
      return _badRequestResponse(
        'origin dan destination wajib menyertakan latitude & longitude',
      );
    }

    final rawWaypoints = payload['waypoints'] is List
        ? (payload['waypoints'] as List).whereType<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];

    final validWaypoints = <Map<String, dynamic>>[];
    for (int i = 0; i < rawWaypoints.length; i++) {
      final wp = rawWaypoints[i];
      final coords = _parseLatLng(wp);
      if (coords == null) continue;
      validWaypoints.add({
        'original_index': i,
        'id': wp['id'] ?? 'wp_$i',
        'name': wp['name'] ?? 'Stop ${i + 1}',
        'latitude': coords.lat,
        'longitude': coords.lng,
        'hours': (wp['hours'] as String?) ?? '',
        'duration_min': (wp['duration_min'] as num?)?.toInt() ?? 75,
        if (wp['category'] is String) 'category': wp['category'],
      });
    }

    final travelMode = SmartLoopService.normalizeTravelMode(
      (payload['travel_mode'] as String? ?? 'transit'),
    );
    final departureMin = SmartLoopService.parseTimeMinutes(
          (payload['departure_time'] as String?) ?? '09:00',
        ) ??
        (9 * 60);
    final tripWeekday = (payload['trip_weekday'] as num?)?.toInt();
    final pinnedStartId = (payload['pinned_start_id'] as String?)?.trim();
    final pinnedEndId = (payload['pinned_end_id'] as String?)?.trim();
    int? pinnedStartIndex = (payload['pinned_start_index'] as num?)?.toInt();
    int? pinnedEndIndex = (payload['pinned_end_index'] as num?)?.toInt();
    if (pinnedStartIndex == null &&
        pinnedStartId != null &&
        pinnedStartId.isNotEmpty) {
      final found = validWaypoints.indexWhere(
        (wp) => (wp['id'] as String) == pinnedStartId,
      );
      if (found >= 0) pinnedStartIndex = found;
    }
    if (pinnedEndIndex == null &&
        pinnedEndId != null &&
        pinnedEndId.isNotEmpty) {
      final found = validWaypoints.indexWhere(
        (wp) => (wp['id'] as String) == pinnedEndId,
      );
      if (found >= 0) pinnedEndIndex = found;
    }

    final shouldOptimize = payload['optimize_waypoint_order'] == true;
    final orderedWaypoints = <Map<String, dynamic>>[];
    if (shouldOptimize && validWaypoints.length > 1) {
      final order = SmartLoopService.optimizeLoopIndices(
        origin: origin,
        endOrigin: destination,
        coords: validWaypoints
            .map(
              (wp) => (
                lat: (wp['latitude'] as num).toDouble(),
                lng: (wp['longitude'] as num).toDouble(),
              ),
            )
            .toList(),
        hoursList: validWaypoints.map((wp) => wp['hours'] as String).toList(),
        durationsMin: validWaypoints
            .map((wp) => (wp['duration_min'] as num).toInt())
            .toList(),
        stopIds: validWaypoints.map((wp) => wp['id'] as String).toList(),
        names: validWaypoints.map((wp) => wp['name'] as String).toList(),
        categories: validWaypoints
            .map((wp) => (wp['category'] as String?) ?? '')
            .toList(),
        tripWeekday: tripWeekday,
        travelMode: travelMode,
        departureMin: departureMin,
        pinnedStartIndex: pinnedStartIndex,
        pinnedEndIndex: pinnedEndIndex,
      );
      for (final idx in order) {
        orderedWaypoints.add(validWaypoints[idx]);
      }
    } else {
      orderedWaypoints.addAll(validWaypoints);
    }

    final schedule = SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      endOrigin: destination,
      orderedStops: orderedWaypoints
          .map(
            (wp) => (
              id: wp['id'] as String,
              name: wp['name'] as String,
              coord: (
                lat: (wp['latitude'] as num).toDouble(),
                lng: (wp['longitude'] as num).toDouble(),
              ),
              hours: wp['hours'] as String,
              durationMin: (wp['duration_min'] as num).toInt(),
            ),
          )
          .toList(),
      travelMode: travelMode,
      departureMin: departureMin,
      tripWeekday: tripWeekday,
    );

    final speedKmh = SmartLoopService.speedKmhForMode(travelMode);
    const roadFactor = 1.28;
    final overallTraffic = SmartLoopService.estimateTrafficForMinute(
      schedule.effectiveDepartureMin,
      travelMode,
    );

    final originName = (payload['origin'] is Map<String, dynamic>
            ? (payload['origin']['name'] as String?)
            : null) ??
        'Origin';
    final destName = (payload['destination'] is Map<String, dynamic>
            ? (payload['destination']['name'] as String?)
            : null) ??
        'Destination';

    final chain = <({String id, String name, double lat, double lng, int stayMin})>[
      (id: 'origin', name: originName, lat: origin.lat, lng: origin.lng, stayMin: 0),
      for (int i = 0; i < orderedWaypoints.length; i++)
        (
          id: orderedWaypoints[i]['id'] as String,
          name: orderedWaypoints[i]['name'] as String,
          lat: (orderedWaypoints[i]['latitude'] as num).toDouble(),
          lng: (orderedWaypoints[i]['longitude'] as num).toDouble(),
          stayMin: i < schedule.stops.length
              ? schedule.stops[i].visitDurationMin
              : (orderedWaypoints[i]['duration_min'] as num).toInt(),
        ),
      (
        id: 'destination',
        name: destName,
        lat: destination.lat,
        lng: destination.lng,
        stayMin: 0,
      ),
    ];

    double totalKm = 0.0;
    int totalSeconds = 0;
    var clockMin = schedule.effectiveDepartureMin;
    final legs = <Map<String, dynamic>>[];

    for (int i = 0; i < chain.length - 1; i++) {
      final from = chain[i];
      final to = chain[i + 1];
      final legKm = FuntaGeo.haversineKm(from.lat, from.lng, to.lat, to.lng) *
          roadFactor;
      final legTraffic =
          SmartLoopService.estimateTrafficForMinute(clockMin, travelMode);
      final legSeconds =
          math.max(180, ((legKm / speedKmh) * 3600 * legTraffic.multiplier).round());
      final scheduledStop =
          i < schedule.stops.length ? schedule.stops[i] : null;
      totalKm += legKm;
      totalSeconds += legSeconds;
      final transitHint = travelMode == 'transit'
          ? SmartLoopService.buildTransitHint(
              fromId: from.id,
              toId: to.id,
              fromName: from.name,
              toName: to.name,
            )
          : null;
      legs.add({
        'from': from.name,
        'to': to.name,
        'distance_meters': (legKm * 1000).round(),
        'distance_km': double.parse(legKm.toStringAsFixed(2)),
        'duration_seconds': legSeconds,
        'duration_text': FuntaFormatters.formatSecondsShort(legSeconds),
        'traffic_level': legTraffic.level,
        if (scheduledStop != null && scheduledStop.waitBeforeOpenMin > 0)
          'wait_before_open_min': scheduledStop.waitBeforeOpenMin,
        if (transitHint != null) 'transit_hint': transitHint,
      });
      if (scheduledStop != null) {
        clockMin = scheduledStop.departMin;
      } else {
        clockMin += (legSeconds / 60).round() + to.stayMin;
      }
    }

    final closedDayWarnings = SmartLoopService.computeClosedDayWarnings(
      stops: orderedWaypoints
          .map(
            (wp) => (
              id: wp['id'] as String,
              name: wp['name'] as String,
            ),
          )
          .toList(),
      weekday: tripWeekday,
    );

    final inferredCity = (payload['city'] as String?)?.trim().isNotEmpty == true
        ? (payload['city'] as String).trim()
        : SmartLoopService.inferCityFromContext(
            stopIds: orderedWaypoints.map((wp) => wp['id'] as String).toList(),
          );
    final usedStopIds = orderedWaypoints
        .map((wp) => wp['id'] as String)
        .toSet();
    final replacementSuggestions = <Map<String, dynamic>>[];
    for (int i = 0; i < schedule.stops.length; i++) {
      final sched = schedule.stops[i];
      if (!sched.closedOnDate && !sched.arrivedClosed) continue;
      final wp = orderedWaypoints[i];
      final alt = SmartLoopService.suggestOpenAlternative(
        stopId: sched.id,
        city: inferredCity,
        preferredCategory: wp['category'] as String?,
        nearCoord: (
          lat: (wp['latitude'] as num).toDouble(),
          lng: (wp['longitude'] as num).toDouble(),
        ),
        tripWeekday: tripWeekday,
        arrivalMin: sched.arriveMin,
        excludeIds: usedStopIds,
      );
      if (alt == null) continue;
      usedStopIds.add(alt.id);
      replacementSuggestions.add({
        'stop_id': sched.id,
        'stop_name': sched.name,
        'reason': sched.closedOnDate ? 'closed_on_day' : 'arrives_near_closing',
        'suggested': {
          'id': alt.id,
          'name': alt.name,
          'area': alt.area,
          'hours': alt.hours,
          'duration_min': alt.durationMin,
          'image_asset': alt.imageAsset,
        },
      });
    }

    final totalVisitMin = schedule.stops.fold<int>(
      0,
      (sum, s) => sum + s.visitDurationMin,
    );
    final totalDayMinutes =
        (totalSeconds / 60).round() + totalVisitMin + schedule.lunchDurationMin;
    final middayStopName = orderedWaypoints.isNotEmpty
        ? orderedWaypoints[(orderedWaypoints.length - 1) ~/ 2]['name'] as String
        : null;
    final lunchBreakNote = schedule.lunchNote ??
        SmartLoopService.suggestLunchBreak(
          departureMin: schedule.effectiveDepartureMin,
          totalDurationMin: totalDayMinutes,
          middayStopName: middayStopName,
        );
    final paceWarning = SmartLoopService.computePaceWarning(
      totalDayMinutes: totalDayMinutes,
      pace: payload['pace'] as String?,
    );

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Rute berhasil dihitung',
        'data': {
          'travel_mode': travelMode,
          'distance_meters': (totalKm * 1000).round(),
          'distance_km': double.parse(totalKm.toStringAsFixed(2)),
          'duration_seconds': totalSeconds,
          'duration_text': FuntaFormatters.formatSecondsShort(totalSeconds),
          'traffic_level': overallTraffic.level,
          'traffic_note': overallTraffic.note,
          'requested_departure_time': SmartLoopService.formatMinutesAsTime(
            schedule.requestedDepartureMin,
          ),
          'adjusted_departure_time': schedule.effectiveDepartureTime,
          'was_departure_adjusted': schedule.wasDepartureAdjusted,
          'return_time': schedule.returnTime,
          'schedule_adjustments': schedule.adjustmentNotes,
          'opening_hour_warnings': schedule.warnings
              .where((w) => !w.contains('typically closed on'))
              .toList(),
          'closed_day_warnings': closedDayWarnings,
          if (replacementSuggestions.isNotEmpty)
            'replacement_suggestions': replacementSuggestions,
          if (lunchBreakNote != null) 'lunch_break_note': lunchBreakNote,
          if (schedule.lunchAfterStopIndex != null)
            'lunch_after_stop_index': schedule.lunchAfterStopIndex,
          if (schedule.lunchStartMin != null)
            'lunch_start_time':
                SmartLoopService.formatMinutesAsTime(schedule.lunchStartMin!),
          if (schedule.lunchDurationMin > 0)
            'lunch_duration_min': schedule.lunchDurationMin,
          if (paceWarning != null) 'pace_warning': paceWarning,
          'scheduled_stops': schedule.stops
              .map(
                (s) => {
                  'id': s.id,
                  'name': s.name,
                  'leg_min': s.legMin,
                  'wait_before_open_min': s.waitBeforeOpenMin,
                  'arrive_time': SmartLoopService.formatMinutesAsTime(s.arriveMin),
                  'depart_time': SmartLoopService.formatMinutesAsTime(s.departMin),
                  'visit_duration_min': s.visitDurationMin,
                  'arrived_closed': s.arrivedClosed,
                  'closed_on_date': s.closedOnDate,
                  if (s.effectiveHours.isNotEmpty)
                    'effective_hours': s.effectiveHours,
                  if (s.adjustmentNote != null) 'adjustment_note': s.adjustmentNote,
                },
              )
              .toList(),
          'optimized_waypoint_order': orderedWaypoints
              .map((wp) => wp['original_index'] as int)
              .toList(),
          'ordered_waypoints': orderedWaypoints
              .map(
                (wp) => {
                  'id': wp['id'],
                  'name': wp['name'],
                  'latitude': wp['latitude'],
                  'longitude': wp['longitude'],
                },
              )
              .toList(),
          'legs': legs,
        },
      },
    );
  }

  static ({double lat, double lng})? _parseLatLng(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final nested = raw['location'];
    final source = nested is Map<String, dynamic> ? nested : raw;
    final lat = (source['latitude'] ?? source['lat']) as num?;
    final lng = (source['longitude'] ?? source['lng']) as num?;
    if (lat == null || lng == null) return null;
    return (lat: lat.toDouble(), lng: lng.toDouble());
  }

  static Map<String, dynamic>? _tryDecodeJsonObject(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static http.Response _badRequestResponse(String message) {
    return _jsonResponse(
      400,
      {
        'status': 'error',
        'code': 400,
        'message': message,
      },
    );
  }

  static Map<String, dynamic> _deepCloneMap(Map<String, dynamic> source) {
    return jsonDecode(jsonEncode(source)) as Map<String, dynamic>;
  }

  static String? _findHeaderIgnoreCase(
    Map<String, String> headers,
    String targetKey,
  ) {
    final lowerTarget = targetKey.toLowerCase();
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == lowerTarget) {
        return entry.value;
      }
    }
    return null;
  }

  static http.Response _handleGetSavedTrips(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final list = _savedTripsByToken.putIfAbsent(
      token,
      () => <Map<String, dynamic>>[],
    );
    final sorted = list.map(_deepCloneMap).toList()
      ..sort((a, b) {
        final aMs = (a['saved_at_ms'] as num?)?.toInt() ?? 0;
        final bMs = (b['saved_at_ms'] as num?)?.toInt() ?? 0;
        return bMs.compareTo(aMs);
      });

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Saved trips retrieved successfully',
        'meta': {'total': sorted.length},
        'data': sorted,
      },
    );
  }

  static http.Response _handleUpsertSavedTrip(
    http.Request request,
    String savedId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final payload = _tryDecodeJsonObject(request.body);
    if (payload == null) {
      return _badRequestResponse('Body permintaan harus berupa JSON valid');
    }

    final resolvedId = ((payload['id'] as String?) ?? savedId).trim();
    if (resolvedId.isEmpty) {
      return _badRequestResponse('id saved trip wajib diisi');
    }

    final clone = _deepCloneMap(payload)..['id'] = resolvedId;
    clone['saved_at_ms'] = (clone['saved_at_ms'] as num?)?.toInt() ??
        DateTime.now().millisecondsSinceEpoch;

    final list = _savedTripsByToken.putIfAbsent(
      token,
      () => <Map<String, dynamic>>[],
    );
    list.removeWhere((item) => (item['id'] as String?) == resolvedId);
    list.insert(0, clone);

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Saved trip synced successfully',
        'data': _deepCloneMap(clone),
      },
    );
  }

  static http.Response _handleSyncSavedTrips(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final payload = _tryDecodeJsonObject(request.body);
    if (payload == null) {
      return _badRequestResponse('Body permintaan harus berupa JSON valid');
    }

    final list = _savedTripsByToken.putIfAbsent(
      token,
      () => <Map<String, dynamic>>[],
    );

    final rawDeleted = payload['deleted_ids'];
    if (rawDeleted is List) {
      final deletedSet = rawDeleted
          .map((e) => e.toString().trim())
          .where((id) => id.isNotEmpty)
          .toSet();
      list.removeWhere((item) => deletedSet.contains(item['id']));
    }

    final rawIncoming = payload['saved_trips'];
    if (rawIncoming is List) {
      for (final entry in rawIncoming.whereType<Map<String, dynamic>>()) {
        final id = (entry['id'] as String? ?? '').trim();
        if (id.isEmpty) continue;
        final incomingMs = (entry['saved_at_ms'] as num?)?.toInt() ?? 0;
        final existingIdx = list.indexWhere((item) => item['id'] == id);
        if (existingIdx < 0) {
          list.add(_deepCloneMap(entry));
        } else {
          final existingMs =
              (list[existingIdx]['saved_at_ms'] as num?)?.toInt() ?? 0;
          if (incomingMs >= existingMs) {
            list[existingIdx] = _deepCloneMap(entry);
          }
        }
      }
    }

    list.sort((a, b) {
      final aMs = (a['saved_at_ms'] as num?)?.toInt() ?? 0;
      final bMs = (b['saved_at_ms'] as num?)?.toInt() ?? 0;
      return bMs.compareTo(aMs);
    });

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Saved trips synchronized successfully',
        'meta': {'total': list.length},
        'data': list.map(_deepCloneMap).toList(),
      },
    );
  }

  static http.Response _handleDeleteSavedTrip(
    http.Request request,
    String savedId,
  ) {
    final token = _extractValidToken(request);
    if (token == null) return _unauthorizedResponse();

    final list = _savedTripsByToken.putIfAbsent(
      token,
      () => <Map<String, dynamic>>[],
    );
    list.removeWhere((item) => (item['id'] as String?) == savedId);

    return _jsonResponse(
      200,
      {
        'status': 'success',
        'code': 200,
        'message': 'Saved trip deleted successfully',
        'data': {'deleted_id': savedId},
      },
    );
  }

  static String _computeWeakEtag(String encodedBody) {
    var hash = 0x811c9dc5;
    for (var i = 0; i < encodedBody.length; i++) {
      hash ^= encodedBody.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return 'W/"${hash.toRadixString(16)}"';
  }

  static http.Response _cacheableJsonResponse(
    http.Request request,
    Map<String, dynamic> body,
  ) {
    final encoded = jsonEncode(body);
    final etag = _computeWeakEtag(encoded);
    final ifNoneMatch = _findHeaderIgnoreCase(request.headers, 'if-none-match');
    if (ifNoneMatch != null && ifNoneMatch.trim() == etag) {
      return http.Response(
        '',
        304,
        headers: {
          ..._jsonHeaders,
          'etag': etag,
          'cache-control': 'public, max-age=300',
        },
      );
    }
    return http.Response(
      encoded,
      200,
      headers: {
        ..._jsonHeaders,
        'etag': etag,
        'cache-control': 'public, max-age=300',
      },
    );
  }

  static http.Response _jsonResponse(
      int statusCode, Map<String, dynamic> body) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: _jsonHeaders,
    );
  }
}
