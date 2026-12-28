import 'dart:convert';
import 'package:http/http.dart' as http;
import '../network/mock_rest_server.dart';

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

/// Typed client repository for Funta's recommended fake REST API endpoints
/// (festivals, travel tips, destination reviews, curated route presets,
/// trip itineraries & progress, plus Google-shaped place autocomplete and
/// route computation).
class FuntaApiRepository {
  static const String baseUrl = 'https://api.funta.id';

  final http.Client _client;

  FuntaApiRepository({http.Client? client})
      : _client = client ?? MockRestServer.createClient();

  static final FuntaApiRepository instance = FuntaApiRepository();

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
    final uri = Uri.parse('$baseUrl/api/v1/festivals').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    final decoded = await _getJson(uri);
    return _extractMapList(decoded['data']);
  }

  Future<Map<String, dynamic>> fetchFestivalById(String festivalId) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/festivals/${Uri.encodeComponent(festivalId)}',
    );
    final decoded = await _getJson(uri);
    return _extractMap(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> fetchTips({String? city}) async {
    final query = <String, String>{
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    };
    final uri = Uri.parse('$baseUrl/api/v1/tips').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    final decoded = await _getJson(uri);
    return _extractMapList(decoded['data']);
  }

  Future<List<Map<String, dynamic>>> fetchDestinationReviews(
    String destinationId,
  ) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/destinations/${Uri.encodeComponent(destinationId)}/reviews',
    );
    final decoded = await _getJson(uri);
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
      '$baseUrl/api/v1/destinations/${Uri.encodeComponent(destinationId)}/reviews',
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
    final uri = Uri.parse('$baseUrl/api/v1/routes/presets').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    final decoded = await _getJson(uri);
    return _extractMapList(decoded['data']);
  }

  Future<Map<String, dynamic>> fetchRoutePresetById(String presetId) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/routes/presets/${Uri.encodeComponent(presetId)}',
    );
    final decoded = await _getJson(uri);
    return _extractMap(decoded['data']);
  }

  Future<Map<String, dynamic>> fetchTripItinerary({
    required String token,
    required String tripId,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/trips/${Uri.encodeComponent(tripId)}/itinerary',
    );
    final decoded = await _getJson(uri, headers: _authHeaders(token));
    return _extractMap(decoded['data']);
  }

  Future<Map<String, dynamic>> updateTripItinerary({
    required String token,
    required String tripId,
    required Map<String, dynamic> itinerary,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/trips/${Uri.encodeComponent(tripId)}/itinerary',
    );
    final decoded = await _sendJson(
      method: 'PUT',
      uri: uri,
      headers: _authHeaders(token),
      body: itinerary,
    );
    return _extractMap(decoded['data']);
  }

  Future<Map<String, dynamic>> updateTripProgress({
    required String token,
    required String tripId,
    List<String>? visitedStopIds,
    int? activeDayIdx,
    bool? isCompleted,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/trips/${Uri.encodeComponent(tripId)}/progress',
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
    return _extractMap(decoded['data']);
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
    final uri = Uri.parse('$baseUrl/api/v1/places/autocomplete').replace(
      queryParameters: query,
    );
    final decoded = await _getJson(uri);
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
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/routes/compute');
    final decoded = await _sendJson(
      method: 'POST',
      uri: uri,
      headers: const {
        'content-type': 'application/json',
        'accept': 'application/json',
      },
      body: {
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
      },
    );
    return _extractMap(decoded['data']);
  }

  Map<String, String> _authHeaders(String token) => {
        'content-type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    Map<String, String>? headers,
  }) async {
    final response = await _client.get(
      uri,
      headers: headers ?? const {'accept': 'application/json'},
    );
    final decoded = _decodeJsonMap(response.body);
    _throwIfError(response.statusCode, decoded);
    return decoded;
  }

  Future<Map<String, dynamic>> _sendJson({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
  }) async {
    final encoded = jsonEncode(body);
    final response = switch (method) {
      'POST' => await _client.post(uri, headers: headers, body: encoded),
      'PUT' => await _client.put(uri, headers: headers, body: encoded),
      'PATCH' => await _client.patch(uri, headers: headers, body: encoded),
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
