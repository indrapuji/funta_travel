import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../config/api_endpoints.dart';
import '../services/local_cache_service.dart';

class FuntaApiException implements Exception {
  final int statusCode;
  final String message;

  const FuntaApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'FuntaApiException($statusCode): $message';
}

/// Typed client repository for Funta REST API endpoints
/// (festivals, travel tips, destination reviews, curated route presets,
/// trip itineraries & progress, plus Google-shaped place autocomplete and
/// route computation).
class FuntaApiRepository {
  static String get baseUrl => FuntaApiConfig.geoBaseUrl;
  static String get _catalogBaseUrl => FuntaApiConfig.catalogBaseUrl;
  static String get _tripBaseUrl => FuntaApiConfig.authBaseUrl;

  final http.Client _client;
  http.Client? _overrideClient;

  FuntaApiRepository({http.Client? client})
      : _client = FuntaApiConfig.createClient(overrideClient: client);

  static final FuntaApiRepository instance = FuntaApiRepository();

  http.Client get _activeClient => _overrideClient ?? _client;

  @visibleForTesting
  void setClientForTest(http.Client? client) {
    _overrideClient = client;
  }

  Future<Map<String, dynamic>> checkHealth() async {
    final uri = Uri.parse('$_catalogBaseUrl${FuntaApiEndpoints.health}');
    final response = await _activeClient.get(
      uri,
      headers: const {'accept': 'application/json'},
    );
    final decoded = _decodeJsonMap(response.body);
    _throwIfError(response.statusCode, decoded);
    return _extractMap(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> fetchFestivals({
    String? city,
    bool? featured,
    String? search,
  }) async {
    final query = <String, String>{
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      if (featured != null) 'featured': featured ? 'true' : 'false',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };
    final uri = Uri.parse('$_catalogBaseUrl${FuntaApiEndpoints.festivals}').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    const s = FuntaLocalCacheService.safeCacheSegment;
    final cacheKey =
        'festivals_${s(city ?? 'all')}_${featured ?? 'any'}_${s(search ?? '')}';
    final decoded = await _getJsonWithCache(uri, cacheKey: cacheKey);
    return _extractMapList(decoded['data']);
  }

  Future<Map<String, dynamic>> fetchFestivalById(String festivalId) async {
    final uri = Uri.parse(
      '$_catalogBaseUrl${FuntaApiEndpoints.festivalById(festivalId)}',
    );
    final decoded = await _getJsonWithCache(
      uri,
      cacheKey:
          'festival_detail_${FuntaLocalCacheService.safeCacheSegment(festivalId)}',
    );
    return _extractMap(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> fetchTips({String? city}) async {
    final query = <String, String>{
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    };
    final uri = Uri.parse('$_catalogBaseUrl${FuntaApiEndpoints.tips}').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    final decoded = await _getJsonWithCache(
      uri,
      cacheKey:
          'tips_${FuntaLocalCacheService.safeCacheSegment(city ?? 'all')}',
    );
    return _extractMapList(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> fetchDestinationReviews(
    String destinationId,
  ) async {
    final uri = Uri.parse(
      '$_catalogBaseUrl${FuntaApiEndpoints.destinationReviews(destinationId)}',
    );
    final decoded = await _getJsonWithCache(
      uri,
      cacheKey:
          'dest_reviews_${FuntaLocalCacheService.safeCacheSegment(destinationId)}',
    );
    return _extractMapList(decoded['data']);
  }

  Future<Map<String, dynamic>> submitDestinationReview({
    required String token,
    required String destinationId,
    required int rating,
    required String comment,
    List<String> tags = const [],
  }) async {
    final uri = Uri.parse(
      '$_catalogBaseUrl${FuntaApiEndpoints.destinationReviews(destinationId)}',
    );
    final decoded = await _sendJson(
      method: 'POST',
      uri: uri,
      headers: _authHeaders(token),
      body: {
        'rating': rating,
        'comment': comment.trim(),
        'tags': tags,
      },
    );
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return _extractMap(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> fetchRoutePresets({
    String? city,
    String? tripType,
    int? days,
  }) async {
    final query = <String, String>{
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      if (tripType != null && tripType.trim().isNotEmpty)
        'trip_type': tripType.trim(),
      if (days != null && days > 0) 'days': '$days',
    };
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.routePresets}').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    const s = FuntaLocalCacheService.safeCacheSegment;
    final decoded = await _getJsonWithCache(
      uri,
      cacheKey:
          'route_presets_${s(city ?? 'all')}_${s(tripType ?? 'all')}_${days ?? 0}',
    );
    return _extractMapList(decoded['data']);
  }

  Future<Map<String, dynamic>> fetchRoutePresetById(String presetId) async {
    final uri = Uri.parse(
      '$baseUrl${FuntaApiEndpoints.routePresetById(presetId)}',
    );
    final decoded = await _getJsonWithCache(
      uri,
      cacheKey:
          'route_preset_detail_${FuntaLocalCacheService.safeCacheSegment(presetId)}',
    );
    return _extractMap(decoded['data']);
  }

  Future<Map<String, dynamic>> fetchTripItinerary({
    required String token,
    required String tripId,
  }) async {
    final uri = Uri.parse(
      '$_tripBaseUrl${FuntaApiEndpoints.tripItinerary(tripId)}',
    );
    final decoded = await _getJsonWithCache(
      uri,
      headers: _authHeaders(token),
      cacheKey:
          'trip_itinerary_${FuntaLocalCacheService.safeCacheSegment(tripId)}',
    );
    return _extractMap(decoded['data']);
  }

  Future<Map<String, dynamic>> updateTripItinerary({
    required String token,
    required String tripId,
    required Map<String, dynamic> itinerary,
  }) async {
    final uri = Uri.parse(
      '$_tripBaseUrl${FuntaApiEndpoints.tripItinerary(tripId)}',
    );
    final decoded = await _sendJson(
      method: 'PUT',
      uri: uri,
      headers: _authHeaders(token),
      body: itinerary,
    );
    final data = _extractMap(decoded['data']);
    await FuntaLocalCacheService.instance.writeCachedPayload(
      'trip_itinerary_${FuntaLocalCacheService.safeCacheSegment(tripId)}',
      data.isNotEmpty ? data : itinerary,
    );
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return data;
  }

  Future<Map<String, dynamic>> updateTripProgress({
    required String token,
    required String tripId,
    List<String>? visitedStopIds,
    int? activeDayIdx,
    bool? isCompleted,
  }) async {
    final uri = Uri.parse(
      '$_tripBaseUrl${FuntaApiEndpoints.tripProgress(tripId)}',
    );
    final decoded = await _sendJson(
      method: 'PATCH',
      uri: uri,
      headers: _authHeaders(token),
      body: {
        if (visitedStopIds != null) 'visited_stop_ids': visitedStopIds,
        if (activeDayIdx != null) 'active_day_idx': activeDayIdx,
        if (isCompleted != null) 'is_completed': isCompleted,
      },
    );
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return _extractMap(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> fetchSavedTrips({
    required String token,
  }) async {
    final uri = Uri.parse('$_tripBaseUrl${FuntaApiEndpoints.savedTrips}');
    final decoded = await _getJsonWithCache(
      uri,
      headers: _authHeaders(token),
      cacheKey: 'saved_trips_remote_${FuntaLocalCacheService.safeCacheSegment(token)}',
    );
    return _extractMapList(decoded['data']);
  }

  Future<Map<String, dynamic>> upsertSavedTrip({
    required String token,
    required Map<String, dynamic> savedTrip,
  }) async {
    final id = (savedTrip['id'] as String? ?? '').trim();
    final uri = Uri.parse(
      '$_tripBaseUrl${FuntaApiEndpoints.savedTripById(id)}',
    );
    final decoded = await _sendJson(
      method: 'PUT',
      uri: uri,
      headers: _authHeaders(token),
      body: savedTrip,
    );
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return _extractMap(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> syncSavedTrips({
    required String token,
    required List<Map<String, dynamic>> savedTrips,
    List<String> deletedIds = const [],
  }) async {
    final uri = Uri.parse('$_tripBaseUrl${FuntaApiEndpoints.savedTripsSync}');
    final decoded = await _sendJson(
      method: 'POST',
      uri: uri,
      headers: _authHeaders(token),
      body: {
        'saved_trips': savedTrips,
        if (deletedIds.isNotEmpty) 'deleted_ids': deletedIds,
      },
    );
    final list = _extractMapList(decoded['data']);
    await FuntaLocalCacheService.instance.writeCachedPayload(
      'saved_trips_remote_${FuntaLocalCacheService.safeCacheSegment(token)}',
      list,
    );
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return list;
  }

  Future<void> deleteSavedTrip({
    required String token,
    required String savedTripId,
  }) async {
    final uri = Uri.parse(
      '$_tripBaseUrl${FuntaApiEndpoints.savedTripById(savedTripId)}',
    );
    await _sendJson(
      method: 'DELETE',
      uri: uri,
      headers: _authHeaders(token),
      body: const {},
    );
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
  }

  Future<List<Map<String, dynamic>>> autocompletePlaces({
    required String input,
    String? city,
    String? type,
  }) async {
    final query = <String, String>{
      'input': input.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      if (type != null && type.trim().isNotEmpty) 'type': type.trim(),
    };
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.placesAutocomplete}').replace(
      queryParameters: query,
    );
    const s = FuntaLocalCacheService.safeCacheSegment;
    final decoded = await _getJsonWithCache(
      uri,
      cacheKey: 'places_ac_${s(input)}_${s(city ?? 'all')}_${s(type ?? 'all')}',
    );
    final data = _extractMap(decoded['data']);
    return _extractMapList(data['suggestions']);
  }

  Future<Map<String, dynamic>> computeRoute({
    required Map<String, dynamic> origin,
    required Map<String, dynamic> destination,
    List<Map<String, dynamic>> waypoints = const [],
    String travelMode = 'transit',
    bool optimizeWaypointOrder = true,
    String? departureTime,
    int? tripWeekday,
    String? pace,
    String? pinnedStartId,
    String? pinnedEndId,
    String? city,
  }) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.routesCompute}');
    final body = <String, dynamic>{
      'origin': origin,
      'destination': destination,
      'waypoints': waypoints,
      'travel_mode': travelMode,
      'optimize_waypoint_order': optimizeWaypointOrder,
      if (departureTime != null && departureTime.trim().isNotEmpty)
        'departure_time': departureTime.trim(),
      if (tripWeekday != null && tripWeekday >= 1 && tripWeekday <= 7)
        'trip_weekday': tripWeekday,
      if (pace != null && pace.trim().isNotEmpty) 'pace': pace.trim(),
      if (pinnedStartId != null && pinnedStartId.trim().isNotEmpty)
        'pinned_start_id': pinnedStartId.trim(),
      if (pinnedEndId != null && pinnedEndId.trim().isNotEmpty)
        'pinned_end_id': pinnedEndId.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    };
    final waypointIds =
        waypoints.map((w) => (w['id'] ?? w['name'] ?? '').toString()).join('-');
    const s = FuntaLocalCacheService.safeCacheSegment;
    final cacheKey =
        'route_compute_${s(travelMode)}_${s(origin['name']?.toString() ?? '')}_'
        '${s(destination['name']?.toString() ?? '')}_${s(waypointIds)}_'
        '${optimizeWaypointOrder ? 1 : 0}_${s(pace ?? '')}_'
        '${s(pinnedStartId ?? '')}_${s(pinnedEndId ?? '')}';

    final cache = FuntaLocalCacheService.instance;
    try {
      final decoded = await _sendJson(
        method: 'POST',
        uri: uri,
        headers: const {
          'content-type': 'application/json',
          'accept': 'application/json',
        },
        body: body,
      );
      final data = _extractMap(decoded['data']);
      await cache.writeCachedPayload(cacheKey, data);
      cache.notifyNetworkActivitySucceeded();
      return data;
    } on FuntaApiException catch (e) {
      if (e.statusCode < 500) rethrow;
      final cached = await cache.readCachedPayload(cacheKey);
      if (cached is Map<String, dynamic>) return cached;
      rethrow;
    } catch (_) {
      final cached = await cache.readCachedPayload(cacheKey);
      if (cached is Map<String, dynamic>) return cached;
      rethrow;
    }
  }

  Map<String, String> _authHeaders(String token) => {
        'content-type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> _getJsonWithCache(
    Uri uri, {
    required String cacheKey,
    Map<String, String>? headers,
  }) async {
    final cache = FuntaLocalCacheService.instance;
    try {
      final existingCached = await cache.readCachedPayload(cacheKey);
      final cachedEtag =
          existingCached != null ? await cache.readCachedEtag(cacheKey) : null;
      final requestHeaders = <String, String>{
        ...(headers ?? const {'accept': 'application/json'}),
        if (cachedEtag != null) 'If-None-Match': cachedEtag,
      };

      final response = await _activeClient.get(
        uri,
        headers: requestHeaders,
      );
      if (response.statusCode == 304 && existingCached != null) {
        final nextEtag = response.headers['etag'] ?? cachedEtag;
        await cache.writeCachedPayload(
          cacheKey,
          existingCached,
          etag: nextEtag,
        );
        cache.notifyNetworkActivitySucceeded();
        return {'data': existingCached};
      }

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = FuntaApiException(
          statusCode: response.statusCode,
          message: (decoded['message'] as String?) ?? 'Request failed',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        if (existingCached != null) return {'data': existingCached};
        throw apiError;
      }
      await cache.writeCachedPayload(
        cacheKey,
        decoded['data'],
        etag: response.headers['etag'],
      );
      cache.notifyNetworkActivitySucceeded();
      return decoded;
    } on FuntaApiException {
      rethrow;
    } catch (_) {
      final cached = await cache.readCachedPayload(cacheKey);
      if (cached != null) return {'data': cached};
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _sendJson({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
  }) async {
    final encoded = jsonEncode(body);
    final response = switch (method) {
      'POST' => await _activeClient.post(uri, headers: headers, body: encoded),
      'PUT' => await _activeClient.put(uri, headers: headers, body: encoded),
      'PATCH' => await _activeClient.patch(uri, headers: headers, body: encoded),
      'DELETE' => await _activeClient.delete(uri, headers: headers),
      _ => throw ArgumentError('Unsupported HTTP method: $method'),
    };
    final decoded = _decodeJsonMap(response.body);
    _throwIfError(response.statusCode, decoded);
    return decoded;
  }

  Map<String, dynamic> _decodeJsonMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Handled with empty map below.
    }
    return const {};
  }

  void _throwIfError(int statusCode, Map<String, dynamic> decoded) {
    if (statusCode < 200 || statusCode >= 300) {
      throw FuntaApiException(
        statusCode: statusCode,
        message: (decoded['message'] as String?) ?? 'Request failed',
      );
    }
  }

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return const {};
  }

  List<Map<String, dynamic>> _extractMapList(dynamic raw) {
    if (raw is! List) {
      return const [];
    }
    return raw.whereType<Map<String, dynamic>>().toList();
  }
}
