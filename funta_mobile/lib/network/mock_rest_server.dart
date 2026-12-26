import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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

  static int _tripIdCounter = 4;

  static final Map<String, List<Map<String, dynamic>>> _tripsByToken = {
    tokenWithTrips: [
      {
        'id': 'trip_001',
        'title': 'Denpasar Coastal Escape',
        'city': 'Denpasar, Indonesia',
        'date_range': '12 – 14 Jan 2027',
        'destination_count': 6,
        'total_distance_km': 42.5,
        'status': 'Optimized',
      },
      {
        'id': 'trip_002',
        'title': 'Yogyakarta Heritage Trail',
        'city': 'Yogyakarta, Indonesia',
        'date_range': '02 – 04 Feb 2027',
        'destination_count': 5,
        'total_distance_km': 31.8,
        'status': 'Upcoming',
      },
      {
        'id': 'trip_003',
        'title': 'Jakarta Old Town & Bay',
        'city': 'Jakarta, Indonesia',
        'date_range': '18 – 19 Feb 2027',
        'destination_count': 4,
        'total_distance_km': 19.4,
        'status': 'Draft',
      },
    ],
    tokenEmptyTrips: <Map<String, dynamic>>[],
  };

  static MockClient createClient({AssetBundle? assetBundle}) {
    final bundle = assetBundle ?? rootBundle;

    return MockClient((http.Request request) async {
      await Future<void>.delayed(_simulatedLatency);

      final method = request.method.toUpperCase();
      final path = request.url.path;

      if (method == 'POST' && path == '/api/v1/auth/login') {
        return _handleLogin(request);
      }

      if (method == 'GET' && path == '/api/v1/trips') {
        return _handleGetTrips(request);
      }

      if (method == 'POST' && path == '/api/v1/trips') {
        return _handleCreateTrip(request);
      }

      if (method == 'GET' && path == '/api/v1/destinations') {
        return _handleGetDestinations(request, bundle);
      }

      if (method == 'GET' && path.startsWith('/api/v1/destinations/')) {
        final destinationId = path.substring('/api/v1/destinations/'.length);
        if (destinationId.isNotEmpty && !destinationId.contains('/')) {
          return _handleGetDestinationById(destinationId, bundle);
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

        final distance = _haversineDistanceKm(lat, lng, itemLat, itemLng);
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
        final distA = _haversineDistanceKm(
          refLat,
          refLng,
          (a['latitude'] as num?)?.toDouble() ?? 0.0,
          (a['longitude'] as num?)?.toDouble() ?? 0.0,
        );
        final distB = _haversineDistanceKm(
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

    return _jsonResponse(
      200,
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

  static double _haversineDistanceKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLng = _degreesToRadians(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) =>
      degrees * (math.pi / 180.0);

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

    if (email == 'indra@funta.id' && password == '123456') {
      return _jsonResponse(
        200,
        {
          'status': 'success',
          'code': 200,
          'message': 'Login berhasil',
          'data': {
            'token': tokenWithTrips,
            'user': {
              'id': 'usr_001',
              'name': 'Indra Puji',
              'email': 'indra@funta.id',
            },
          },
        },
      );
    }

    if (email == 'baru@funta.id' && password == '123456') {
      return _jsonResponse(
        200,
        {
          'status': 'success',
          'code': 200,
          'message': 'Login berhasil',
          'data': {
            'token': tokenEmptyTrips,
            'user': {
              'id': 'usr_002',
              'name': 'Explorer Baru',
              'email': 'baru@funta.id',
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

  static http.Response _handleGetTrips(http.Request request) {
    final token = _extractValidToken(request);
    if (token == null) {
      return _unauthorizedResponse();
    }

    final rawTrips = _tripsByToken[token] ?? <Map<String, dynamic>>[];
    final trips = rawTrips.map((t) => Map<String, dynamic>.from(t)).toList();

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
        },
        'data': trips,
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
    if (!_profilesByToken.containsKey(token)) {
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
            'completed_trips': profile['completed_trips'] ?? 0,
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
    const validTransports = {'car', 'scooter', 'transit'};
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

  static http.Response _jsonResponse(
      int statusCode, Map<String, dynamic> body) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: _jsonHeaders,
    );
  }
}
