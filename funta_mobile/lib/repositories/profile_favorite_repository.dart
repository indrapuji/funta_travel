import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/destination_model.dart';
import '../models/user_profile_models.dart';
import '../services/local_cache_service.dart';

class ProfileApiException implements Exception {
  final int statusCode;
  final String message;

  const ProfileApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'ProfileApiException($statusCode): $message';
}

class FavoritesResponse {
  final List<DestinationModel> destinations;
  final List<String> favoriteIds;
  final int total;

  const FavoritesResponse({
    required this.destinations,
    required this.favoriteIds,
    required this.total,
  });
}

class ProfileFavoriteRepository {
  static String get baseUrl => FuntaApiConfig.userBaseUrl;

  final http.Client _client;

  ProfileFavoriteRepository({http.Client? client})
      : _client = FuntaApiConfig.createClient(overrideClient: client);

  static final ProfileFavoriteRepository instance = ProfileFavoriteRepository();

  Future<UserProfileData> fetchProfile({required String token}) async {
    final uri = Uri.parse('$baseUrl/api/v1/profile');
    final cache = FuntaLocalCacheService.instance;
    const cacheKey = 'user_profile_v1';

    try {
      final response = await _client.get(
        uri,
        headers: _authHeaders(token),
      );

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = ProfileApiException(
          statusCode: response.statusCode,
          message:
              (decoded['message'] as String?) ?? 'Gagal memuat profil pengguna',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        final cached = await cache.readCachedPayload(cacheKey);
        if (cached is Map<String, dynamic>) {
          return UserProfileData.fromJson(cached);
        }
        throw apiError;
      }

      final data = decoded['data'];
      if (data is! Map<String, dynamic>) {
        throw const ProfileApiException(
          statusCode: 500,
          message: 'Format data profil dari server tidak valid',
        );
      }

      await cache.writeCachedPayload(cacheKey, data);
      cache.notifyNetworkActivitySucceeded();
      return UserProfileData.fromJson(data);
    } on ProfileApiException {
      rethrow;
    } catch (_) {
      final cached = await cache.readCachedPayload(cacheKey);
      if (cached is Map<String, dynamic>) {
        return UserProfileData.fromJson(cached);
      }
      rethrow;
    }
  }

  Future<UserProfileData> updateProfile({
    required String token,
    required UserProfileData profile,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/profile');
    final response = await _client.put(
      uri,
      headers: _authJsonHeaders(token),
      body: jsonEncode({
        'name': profile.name.trim(),
        'email': profile.email.trim(),
        'phone': profile.phone.trim(),
        'home_city': profile.homeCity.trim(),
        'bio': profile.bio.trim(),
        'travel_interests': profile.travelInterests,
      }),
    );

    final decoded = _decodeJsonMap(response.body);
    _throwIfError(response.statusCode, decoded, 'Gagal memperbarui profil');

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const ProfileApiException(
        statusCode: 500,
        message: 'Format respons pembaruan profil tidak valid',
      );
    }

    await FuntaLocalCacheService.instance
        .writeCachedPayload('user_profile_v1', data);
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return UserProfileData.fromJson(data);
  }

  Future<TravelPreferencesData> fetchPreferences({required String token}) async {
    final uri = Uri.parse('$baseUrl/api/v1/profile/preferences');
    final cache = FuntaLocalCacheService.instance;
    const cacheKey = 'user_preferences_v1';

    try {
      final response = await _client.get(
        uri,
        headers: _authHeaders(token),
      );

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = ProfileApiException(
          statusCode: response.statusCode,
          message: (decoded['message'] as String?) ??
              'Gagal memuat preferensi perjalanan',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        final cached = await cache.readCachedPayload(cacheKey);
        if (cached is Map<String, dynamic>) {
          return TravelPreferencesData.fromJson(cached);
        }
        throw apiError;
      }

      final data = decoded['data'];
      if (data is! Map<String, dynamic>) {
        throw const ProfileApiException(
          statusCode: 500,
          message: 'Format data preferensi dari server tidak valid',
        );
      }

      await cache.writeCachedPayload(cacheKey, data);
      cache.notifyNetworkActivitySucceeded();
      return TravelPreferencesData.fromJson(data);
    } on ProfileApiException {
      rethrow;
    } catch (_) {
      final cached = await cache.readCachedPayload(cacheKey);
      if (cached is Map<String, dynamic>) {
        return TravelPreferencesData.fromJson(cached);
      }
      rethrow;
    }
  }

  Future<TravelPreferencesData> updatePreferences({
    required String token,
    required TravelPreferencesData preferences,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/profile/preferences');
    final response = await _client.put(
      uri,
      headers: _authJsonHeaders(token),
      body: jsonEncode(preferences.toJson()),
    );

    final decoded = _decodeJsonMap(response.body);
    _throwIfError(response.statusCode, decoded, 'Gagal menyimpan preferensi perjalanan');

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const ProfileApiException(
        statusCode: 500,
        message: 'Format respons preferensi dari server tidak valid',
      );
    }

    await FuntaLocalCacheService.instance
        .writeCachedPayload('user_preferences_v1', data);
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return TravelPreferencesData.fromJson(data);
  }

  Future<FavoritesResponse> fetchFavorites({
    required String token,
    String category = 'All',
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/favorites').replace(
      queryParameters: {
        if (category.trim().isNotEmpty && category.trim() != 'All')
          'category': category.trim(),
      },
    );
    final cache = FuntaLocalCacheService.instance;
    final cacheKey =
        'user_favorites_${FuntaLocalCacheService.safeCacheSegment(category)}';

    try {
      final response = await _client.get(
        uri,
        headers: _authHeaders(token),
      );

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = ProfileApiException(
          statusCode: response.statusCode,
          message:
              (decoded['message'] as String?) ?? 'Gagal memuat daftar favorit',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        final cached = await _readFavoritesFallback(cache, cacheKey);
        if (cached != null) return cached;
        throw apiError;
      }

      final rawList = decoded['data'];
      final destinationMaps = rawList is List
          ? rawList.whereType<Map<String, dynamic>>().toList()
          : <Map<String, dynamic>>[];
      final destinations =
          destinationMaps.map(DestinationModel.fromJson).toList();

      final rawIds = decoded['favorite_ids'];
      final favoriteIds = rawIds is List
          ? rawIds.whereType<String>().toList()
          : destinations.map((d) => d.id).toList();

      final meta = decoded['meta'];
      final total = meta is Map<String, dynamic>
          ? (meta['total'] as num?)?.toInt() ?? favoriteIds.length
          : favoriteIds.length;

      await cache.writeCachedPayload(cacheKey, {
        'destinations': destinationMaps,
        'favorite_ids': favoriteIds,
        'total': total,
      });
      cache.notifyNetworkActivitySucceeded();

      return FavoritesResponse(
        destinations: destinations,
        favoriteIds: favoriteIds,
        total: total,
      );
    } on ProfileApiException {
      rethrow;
    } catch (_) {
      final cached = await _readFavoritesFallback(cache, cacheKey);
      if (cached != null) return cached;
      rethrow;
    }
  }

  Future<FavoritesResponse?> _readFavoritesFallback(
    FuntaLocalCacheService cache,
    String cacheKey,
  ) async {
    final cached = await cache.readCachedPayload(cacheKey);
    if (cached is! Map<String, dynamic>) return null;
    final rawDests = cached['destinations'];
    final destinations = rawDests is List
        ? rawDests
            .whereType<Map<String, dynamic>>()
            .map(DestinationModel.fromJson)
            .toList()
        : <DestinationModel>[];
    final rawIds = cached['favorite_ids'];
    final favoriteIds = rawIds is List
        ? rawIds.map((e) => e.toString()).toList()
        : destinations.map((d) => d.id).toList();
    final total = (cached['total'] as num?)?.toInt() ?? favoriteIds.length;
    return FavoritesResponse(
      destinations: destinations,
      favoriteIds: favoriteIds,
      total: total,
    );
  }

  Future<List<String>> addFavorite({
    required String token,
    required String destinationId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/favorites');
    final response = await _client.post(
      uri,
      headers: _authJsonHeaders(token),
      body: jsonEncode({'destination_id': destinationId}),
    );

    final decoded = _decodeJsonMap(response.body);
    _throwIfError(response.statusCode, decoded, 'Gagal menambahkan ke favorit');

    final data = decoded['data'];
    final rawIds = data is Map<String, dynamic> ? data['favorite_ids'] : null;
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return rawIds is List ? rawIds.whereType<String>().toList() : const [];
  }

  Future<List<String>> removeFavorite({
    required String token,
    required String destinationId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/favorites/$destinationId');
    final response = await _client.delete(
      uri,
      headers: _authHeaders(token),
    );

    final decoded = _decodeJsonMap(response.body);
    _throwIfError(response.statusCode, decoded, 'Gagal menghapus dari favorit');

    final data = decoded['data'];
    final rawIds = data is Map<String, dynamic> ? data['favorite_ids'] : null;
    FuntaLocalCacheService.instance.notifyNetworkActivitySucceeded();
    return rawIds is List ? rawIds.whereType<String>().toList() : const [];
  }

  Map<String, String> _authHeaders(String token) => {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Map<String, String> _authJsonHeaders(String token) => {
        'content-type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  void _throwIfError(
    int statusCode,
    Map<String, dynamic> decoded,
    String fallbackMessage,
  ) {
    if (statusCode < 200 || statusCode >= 300) {
      throw ProfileApiException(
        statusCode: statusCode,
        message: (decoded['message'] as String?) ?? fallbackMessage,
      );
    }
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
}
