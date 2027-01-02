import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../config/api_endpoints.dart';
import '../models/user_trip_models.dart';
import '../services/local_cache_service.dart';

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

class PasswordResetRequestResult {
  final String email;
  final int expiresInSeconds;
  final String? demoOtp;
  final String message;

  const PasswordResetRequestResult({
    required this.email,
    required this.expiresInSeconds,
    this.demoOtp,
    required this.message,
  });
}

class OtpVerificationResult {
  final String email;
  final String resetToken;
  final bool verified;
  final String message;

  const OtpVerificationResult({
    required this.email,
    required this.resetToken,
    required this.verified,
    required this.message,
  });
}

class AuthTripRepository {
  static String get baseUrl => FuntaApiConfig.authBaseUrl;

  final http.Client _client;
  http.Client? _overrideClient;

  AuthTripRepository({http.Client? client})
      : _client = FuntaApiConfig.createClient(overrideClient: client);

  static final AuthTripRepository instance = AuthTripRepository();

  http.Client get _activeClient => _overrideClient ?? _client;

  @visibleForTesting
  void setClientForTest(http.Client? client) {
    _overrideClient = client;
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.authLogin}');
    final response = await _activeClient.post(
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

    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return AuthSession.fromJson(data);
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.authRegister}');
    final response = await _activeClient.post(
      uri,
      headers: const {
        'content-type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      }),
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Gagal mendaftarkan akun baru',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const AuthTripApiException(
        statusCode: 500,
        message: 'Format data registrasi dari server tidak valid',
      );
    }

    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return AuthSession.fromJson(data);
  }

  Future<AuthSession> refreshSession({required String token}) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.authRefresh}');
    final response = await _activeClient.post(
      uri,
      headers: {
        'content-type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Gagal memperbarui sesi login',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const AuthTripApiException(
        statusCode: 500,
        message: 'Format data refresh sesi dari server tidak valid',
      );
    }

    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return AuthSession.fromJson(data);
  }

  Future<void> logout({required String token}) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.authLogout}');
    final response = await _activeClient.post(
      uri,
      headers: {
        'content-type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message: (decoded['message'] as String?) ?? 'Gagal logout dari server',
      );
    }
  }

  Future<PasswordResetRequestResult> requestPasswordReset({
    required String email,
  }) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.authForgotPassword}');
    final response = await _activeClient.post(
      uri,
      headers: const {
        'content-type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({'email': email.trim().toLowerCase()}),
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message: (decoded['message'] as String?) ??
            'Failed to send password reset code.',
      );
    }

    final data = decoded['data'];
    final dataMap =
        data is Map<String, dynamic> ? data : const <String, dynamic>{};
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return PasswordResetRequestResult(
      email: (dataMap['email'] as String?) ?? email.trim().toLowerCase(),
      expiresInSeconds: (dataMap['expires_in_seconds'] as num?)?.toInt() ?? 600,
      demoOtp: (dataMap['demo_otp'] as String?)?.trim(),
      message: (decoded['message'] as String?) ??
          'Verification code has been sent to your email.',
    );
  }

  Future<OtpVerificationResult> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.authVerifyResetOtp}');
    final response = await _activeClient.post(
      uri,
      headers: const {
        'content-type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
        'otp': otp.trim(),
      }),
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Invalid or expired OTP code.',
      );
    }

    final data = decoded['data'];
    final dataMap =
        data is Map<String, dynamic> ? data : const <String, dynamic>{};
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return OtpVerificationResult(
      email: (dataMap['email'] as String?) ?? email.trim().toLowerCase(),
      resetToken: (dataMap['reset_token'] as String?) ?? '',
      verified: dataMap['verified'] == true,
      message: (decoded['message'] as String?) ?? 'OTP verified.',
    );
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    String? resetToken,
    String? otp,
  }) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.authResetPassword}');
    final response = await _activeClient.post(
      uri,
      headers: const {
        'content-type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
        'new_password': newPassword,
        if (resetToken != null && resetToken.trim().isNotEmpty)
          'reset_token': resetToken.trim(),
        if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
      }),
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthTripApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Failed to update password.',
      );
    }
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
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
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.trips}').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    const s = FuntaLocalCacheService.safeCacheSegment;
    final cacheKey =
        'my_trips_${s(status ?? 'all')}_${s(tripType ?? 'all')}_${s(planMode ?? 'all')}';
    final cache = FuntaLocalCacheService.instance;

    try {
      final response = await _activeClient.get(
        uri,
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = AuthTripApiException(
          statusCode: response.statusCode,
          message: (decoded['message'] as String?) ??
              'Gagal memuat daftar perjalanan',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        final cached = await _readOfflineTripsFallback(
          cache: cache,
          cacheKey: cacheKey,
          status: status,
          tripType: tripType,
          planMode: planMode,
        );
        if (cached != null) return cached;
        throw apiError;
      }

      final rawList = decoded['data'];
      final tripMaps = rawList is List
          ? rawList.whereType<Map<String, dynamic>>().toList()
          : <Map<String, dynamic>>[];
      await cache.writeCachedPayload(cacheKey, tripMaps);
      cache.notifyNetworkActivitySucceeded();

      final serverTrips = tripMaps.map(TripModel.fromJson).toList();
      return await _mergeWithOfflineTrips(
        serverTrips,
        cache: cache,
        status: status,
        tripType: tripType,
        planMode: planMode,
      );
    } on AuthTripApiException {
      rethrow;
    } catch (_) {
      final cached = await _readOfflineTripsFallback(
        cache: cache,
        cacheKey: cacheKey,
        status: status,
        tripType: tripType,
        planMode: planMode,
      );
      if (cached != null) return cached;
      rethrow;
    }
  }

  Future<TripModel> fetchTripById({
    required String token,
    required String tripId,
  }) async {
    final uri =
        Uri.parse('$baseUrl${FuntaApiEndpoints.tripById(tripId)}');
    final cache = FuntaLocalCacheService.instance;
    final cacheKey =
        'trip_detail_${FuntaLocalCacheService.safeCacheSegment(tripId)}';

    try {
      final response = await _activeClient.get(
        uri,
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = AuthTripApiException(
          statusCode: response.statusCode,
          message: (decoded['message'] as String?) ??
              'Gagal memuat detail perjalanan',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        final cached = await _readCachedTripById(cache, cacheKey, tripId);
        if (cached != null) return cached;
        throw apiError;
      }

      final data = decoded['data'];
      if (data is! Map<String, dynamic>) {
        throw const AuthTripApiException(
          statusCode: 500,
          message: 'Format data perjalanan dari server tidak valid',
        );
      }

      await cache.writeCachedPayload(cacheKey, data);
      cache.notifyNetworkActivitySucceeded();
      return TripModel.fromJson(data);
    } on AuthTripApiException {
      rethrow;
    } catch (_) {
      final cached = await _readCachedTripById(cache, cacheKey, tripId);
      if (cached != null) return cached;
      rethrow;
    }
  }

  Future<TripModel> createTrip({
    required String token,
    required TripModel trip,
  }) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.trips}');
    final response = await _activeClient.post(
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

    final created = TripModel.fromJson(data);
    final cache = FuntaLocalCacheService.instance;
    await cache.writeCachedPayload(
      'trip_detail_${FuntaLocalCacheService.safeCacheSegment(created.id)}',
      data,
    );
    cache.notifyNetworkActivitySucceeded();
    return created;
  }

  Future<List<TripModel>?> _readOfflineTripsFallback({
    required FuntaLocalCacheService cache,
    required String cacheKey,
    String? status,
    String? tripType,
    String? planMode,
  }) async {
    final exact = await cache.readCachedPayload(cacheKey);
    List<TripModel>? baseTrips;
    if (exact is List) {
      baseTrips = exact
          .whereType<Map<String, dynamic>>()
          .map(TripModel.fromJson)
          .toList();
    } else if (cacheKey != 'my_trips_all_all_all') {
      final allCached = await cache.readCachedPayload('my_trips_all_all_all');
      if (allCached is List) {
        baseTrips = allCached
            .whereType<Map<String, dynamic>>()
            .map(TripModel.fromJson)
            .where((t) => _matchesFilters(
                  t,
                  status: status,
                  tripType: tripType,
                  planMode: planMode,
                ))
            .toList();
      }
    }

    final offlineMaps = await cache.readOfflineCreatedTrips();
    if (baseTrips == null && offlineMaps.isEmpty) {
      return null;
    }

    return _mergeWithOfflineTrips(
      baseTrips ?? const [],
      cache: cache,
      status: status,
      tripType: tripType,
      planMode: planMode,
    );
  }

  Future<List<TripModel>> _mergeWithOfflineTrips(
    List<TripModel> baseTrips, {
    required FuntaLocalCacheService cache,
    String? status,
    String? tripType,
    String? planMode,
  }) async {
    final offlineMaps = await cache.readOfflineCreatedTrips();
    if (offlineMaps.isEmpty) return baseTrips;

    final existingIds = baseTrips.map((t) => t.id).toSet();
    final extras = offlineMaps
        .map(TripModel.fromJson)
        .where((t) => !existingIds.contains(t.id))
        .where((t) => _matchesFilters(
              t,
              status: status,
              tripType: tripType,
              planMode: planMode,
            ))
        .toList();
    if (extras.isEmpty) return baseTrips;
    return [...extras, ...baseTrips];
  }

  Future<TripModel?> _readCachedTripById(
    FuntaLocalCacheService cache,
    String cacheKey,
    String tripId,
  ) async {
    final cached = await cache.readCachedPayload(cacheKey);
    if (cached is Map<String, dynamic>) {
      return TripModel.fromJson(cached);
    }
    final offlineMaps = await cache.readOfflineCreatedTrips();
    for (final m in offlineMaps) {
      if (m['id'] == tripId) {
        return TripModel.fromJson(m);
      }
    }
    return null;
  }

  bool _matchesFilters(
    TripModel trip, {
    String? status,
    String? tripType,
    String? planMode,
  }) {
    if (status != null &&
        status.trim().isNotEmpty &&
        trip.status.toLowerCase() != status.trim().toLowerCase()) {
      return false;
    }
    if (tripType != null &&
        tripType.trim().isNotEmpty &&
        trip.tripType.toLowerCase() != tripType.trim().toLowerCase()) {
      return false;
    }
    if (planMode != null &&
        planMode.trim().isNotEmpty &&
        trip.planMode.toLowerCase() != planMode.trim().toLowerCase()) {
      return false;
    }
    return true;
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
