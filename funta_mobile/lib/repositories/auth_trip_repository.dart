import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_trip_models.dart';
import '../network/mock_rest_server.dart';

class AuthTripApiException implements Exception {
  final int statusCode;
  final String message;

  const AuthTripApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'AuthTripApiException($statusCode): $message';
}

class AuthTripRepository {
  static const String baseUrl = 'https://api.funta.id';

  final http.Client _client;

  AuthTripRepository({http.Client? client})
      : _client = client ?? MockRestServer.createClient();

  static final AuthTripRepository instance = AuthTripRepository();

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/auth/login');
    final response = await _client.post(
      uri,
      headers: const {
        'content-type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Gagal melakukan autentikasi',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const AuthTripApiException(
        statusCode: 500,
        message: 'Format data sesi login dari server tidak valid',
      );
    }

    return AuthSession.fromJson(data);
  }

  Future<List<TripModel>> fetchMyTrips({
    required String token,
    String? status,
    String? tripType,
    String? planMode,
  }) async {
    final queryParams = <String, String>{
      if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
      if (tripType != null && tripType.trim().isNotEmpty)
        'trip_type': tripType.trim(),
      if (planMode != null && planMode.trim().isNotEmpty)
        'plan_mode': planMode.trim(),
    };
    final uri = Uri.parse('$baseUrl/api/v1/trips').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    final response = await _client.get(
      uri,
      headers: {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Gagal memuat daftar perjalanan',
      );
    }

    final rawList = decoded['data'];
    if (rawList is! List) {
      return const [];
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(TripModel.fromJson)
        .toList();
  }

  Future<TripModel> fetchTripById({
    required String token,
    required String tripId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/trips/${Uri.encodeComponent(tripId)}');
    final response = await _client.get(
      uri,
      headers: {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Gagal memuat detail perjalanan',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const AuthTripApiException(
        statusCode: 500,
        message: 'Format data perjalanan dari server tidak valid',
      );
    }

    return TripModel.fromJson(data);
  }

  Future<TripModel> createTrip({
    required String token,
    required TripModel trip,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/trips');
    final response = await _client.post(
      uri,
      headers: {
        'content-type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'title': trip.title.trim(),
        'city': trip.city.trim(),
        'date_range': trip.dateRange.trim(),
        'destination_count': trip.destinationCount,
        'total_distance_km': trip.totalDistanceKm,
        'status': trip.status.trim(),
        'trip_type': trip.tripType,
        'duration_days': trip.durationDays,
        'is_multi_day': trip.isMultiDay,
        'is_custom': trip.isCustom,
        'plan_mode': trip.planMode,
        'transport': trip.transport,
        'hotel': trip.hotel,
        if (trip.imageAsset != null && trip.imageAsset!.trim().isNotEmpty)
          'image_asset': trip.imageAsset!.trim(),
        if (trip.completedAtMs > 0) 'completed_at_ms': trip.completedAtMs,
      }),
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message: (decoded['message'] as String?) ??
            'Gagal menyimpan rencana perjalanan',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const AuthTripApiException(
        statusCode: 500,
        message: 'Format data perjalanan dari server tidak valid',
      );
    }

    return TripModel.fromJson(data);
  }

  Map<String, dynamic> _decodeJsonMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Ditangani lewat map kosong di bawah.
    }
    return const {};
  }
}
