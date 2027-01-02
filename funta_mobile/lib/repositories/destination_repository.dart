import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../config/api_endpoints.dart';
import '../models/destination_model.dart';
export '../models/destination_model.dart';
import '../services/destination_coordinate_registry.dart';
import '../services/local_cache_service.dart';
import '../utils/funta_geo.dart';

class DestinationApiException implements Exception {
  final int statusCode;
  final String message;

  const DestinationApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'DestinationApiException($statusCode): $message';
}

class DestinationRepository {
  static String get baseUrl => FuntaApiConfig.catalogBaseUrl;

  final http.Client _client;
  http.Client? _overrideClient;

  DestinationRepository({http.Client? client})
      : _client = FuntaApiConfig.createClient(overrideClient: client);

  static final DestinationRepository instance = DestinationRepository();

  http.Client get _activeClient => _overrideClient ?? _client;

  @visibleForTesting
  void setClientForTest(http.Client? client) {
    _overrideClient = client;
  }

  Future<PaginatedDestinationsResponse> fetchDestinations({
    String city = 'All',
    String category = 'All',
    String search = '',
    String sort = 'trending',
    double? lat,
    double? lng,
    double? radiusKm,
    String duration = 'any',
    double? minRating,
    int page = 1,
    int limit = 10,
  }) async {
    final queryParams = <String, String>{
      'city': city,
      'category': category,
      'sort': sort,
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (duration != 'any' && duration.isNotEmpty) {
      queryParams['duration'] = duration;
    }
    if (minRating != null && minRating > 0) {
      queryParams['min_rating'] = minRating.toString();
    }
    if (lat != null && lng != null) {
      queryParams['lat'] = lat.toString();
      queryParams['lng'] = lng.toString();
      if (radiusKm != null) {
        queryParams['radius_km'] = radiusKm.toString();
      }
    }

    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.destinations}').replace(
      queryParameters: queryParams,
    );
    final cacheKey = _destinationsCacheKey(
      city: city,
      category: category,
      search: search,
      sort: sort,
      duration: duration,
      minRating: minRating,
      lat: lat,
      lng: lng,
      radiusKm: radiusKm,
      page: page,
      limit: limit,
    );
    final cache = FuntaLocalCacheService.instance;

    try {
      final exactCached = await cache.readCachedPayload(cacheKey);
      final cachedEtag = exactCached is Map<String, dynamic>
          ? await cache.readCachedEtag(cacheKey)
          : null;
      final response = await _activeClient.get(
        uri,
        headers: {
          'accept': 'application/json',
          if (cachedEtag != null) 'If-None-Match': cachedEtag,
        },
      );

      if (response.statusCode == 304 && exactCached is Map<String, dynamic>) {
        final rawCachedList = exactCached['data'];
        final rawCachedMeta = exactCached['meta'];
        if (rawCachedList is List) {
          final destinations = rawCachedList
              .whereType<Map<String, dynamic>>()
              .map(DestinationModel.fromJson)
              .toList();
          final meta = rawCachedMeta is Map<String, dynamic>
              ? DestinationPaginationMeta.fromJson(rawCachedMeta)
              : DestinationPaginationMeta(
                  total: destinations.length,
                  page: page,
                  limit: limit,
                  totalPages: 1,
                );
          DestinationCoordinateRegistry.registerMany(destinations);
          await cache.writeCachedPayload(
            cacheKey,
            exactCached,
            etag: response.headers['etag'] ?? cachedEtag,
          );
          cache.notifyNetworkActivitySucceeded();
          return PaginatedDestinationsResponse(
            destinations: destinations,
            meta: meta,
          );
        }
      }

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = DestinationApiException(
          statusCode: response.statusCode,
          message: (decoded['message'] as String?) ??
              'Gagal memuat daftar destinasi',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        final cached = await _readOfflineDestinationsFallback(
          cache: cache,
          cacheKey: cacheKey,
          city: city,
          category: category,
          search: search,
          sort: sort,
          duration: duration,
          minRating: minRating,
          lat: lat,
          lng: lng,
          radiusKm: radiusKm,
          page: page,
          limit: limit,
        );
        if (cached != null) return cached;
        throw apiError;
      }

      final rawList = decoded['data'];
      final destinationMaps = rawList is List
          ? rawList.whereType<Map<String, dynamic>>().toList()
          : <Map<String, dynamic>>[];
      final destinations =
          destinationMaps.map(DestinationModel.fromJson).toList();

      final rawMeta = decoded['meta'];
      final meta = rawMeta is Map<String, dynamic>
          ? DestinationPaginationMeta.fromJson(rawMeta)
          : DestinationPaginationMeta(
              total: destinations.length,
              page: page,
              limit: limit,
              totalPages: 1,
            );

      DestinationCoordinateRegistry.registerMany(destinations);

      await cache.writeCachedPayload(
        cacheKey,
        {
          'data': destinations.map((d) => d.toJson()).toList(),
          'meta': meta.toJson(),
        },
        etag: response.headers['etag'],
      );
      await cache.mergeDestinationCatalog(destinationMaps);
      cache.notifyNetworkActivitySucceeded();

      return PaginatedDestinationsResponse(
        destinations: destinations,
        meta: meta,
      );
    } on DestinationApiException {
      rethrow;
    } catch (_) {
      final cached = await _readOfflineDestinationsFallback(
        cache: cache,
        cacheKey: cacheKey,
        city: city,
        category: category,
        search: search,
        sort: sort,
        duration: duration,
        minRating: minRating,
        lat: lat,
        lng: lng,
        radiusKm: radiusKm,
        page: page,
        limit: limit,
      );
      if (cached != null) return cached;
      rethrow;
    }
  }

  Future<DestinationModel> fetchDestinationById(String id) async {
    final uri = Uri.parse('$baseUrl${FuntaApiEndpoints.destinationById(id)}');
    final cache = FuntaLocalCacheService.instance;

    try {
      final response = await _activeClient.get(
        uri,
        headers: const {'accept': 'application/json'},
      );

      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final apiError = DestinationApiException(
          statusCode: response.statusCode,
          message:
              (decoded['message'] as String?) ?? 'Destinasi tidak ditemukan',
        );
        if (response.statusCode < 500) {
          throw apiError;
        }
        final offlineMap = await _readOfflineDestinationMapById(cache, id);
        if (offlineMap != null) {
          final destination = DestinationModel.fromJson(offlineMap);
          DestinationCoordinateRegistry.registerDestination(destination);
          return destination;
        }
        throw apiError;
      }

      final data = decoded['data'];
      if (data is! Map<String, dynamic>) {
        throw const DestinationApiException(
          statusCode: 500,
          message: 'Format detail destinasi dari server tidak valid',
        );
      }

      final destination = DestinationModel.fromJson(data);
      DestinationCoordinateRegistry.registerDestination(destination);
      await cache.writeCachedPayload('dest_detail_$id', data);
      await cache.mergeDestinationCatalog([data]);
      cache.notifyNetworkActivitySucceeded();
      return destination;
    } on DestinationApiException {
      rethrow;
    } catch (_) {
      final offlineMap = await _readOfflineDestinationMapById(cache, id);
      if (offlineMap != null) {
        final destination = DestinationModel.fromJson(offlineMap);
        DestinationCoordinateRegistry.registerDestination(destination);
        return destination;
      }
      rethrow;
    }
  }

  static const String _bundledDbAsset = 'assets/mock/destinations_db.json';
  static List<Map<String, dynamic>>? _bundledDestinationsCache;

  Future<List<Map<String, dynamic>>> _loadBundledDestinations() async {
    final cached = _bundledDestinationsCache;
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final raw = await rootBundle.loadString(_bundledDbAsset);
      final decoded = jsonDecode(raw);
      final List<dynamic> list = decoded is Map<String, dynamic>
          ? ((decoded['destinations'] as List?) ?? const [])
          : (decoded is List ? decoded : const []);
      final maps = list.whereType<Map<String, dynamic>>().toList();
      _bundledDestinationsCache = maps;
      return maps;
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, dynamic>?> _readOfflineDestinationMapById(
    FuntaLocalCacheService cache,
    String id,
  ) async {
    final cached = await cache.readCachedDestinationById(id);
    if (cached != null) return cached;
    final bundled = await _loadBundledDestinations();
    for (final item in bundled) {
      if (item['id'] == id) return item;
    }
    return null;
  }

  Future<PaginatedDestinationsResponse?> _readOfflineDestinationsFallback({
    required FuntaLocalCacheService cache,
    required String cacheKey,
    required String city,
    required String category,
    required String search,
    required String sort,
    required String duration,
    required double? minRating,
    required double? lat,
    required double? lng,
    required double? radiusKm,
    required int page,
    required int limit,
  }) async {
    final exact = await cache.readCachedPayload(cacheKey);
    if (exact is Map<String, dynamic>) {
      final rawList = exact['data'];
      final rawMeta = exact['meta'];
      if (rawList is List) {
        final destinations = rawList
            .whereType<Map<String, dynamic>>()
            .map(DestinationModel.fromJson)
            .toList();
        final meta = rawMeta is Map<String, dynamic>
            ? DestinationPaginationMeta.fromJson(rawMeta)
            : DestinationPaginationMeta(
                total: destinations.length,
                page: page,
                limit: limit,
                totalPages: 1,
              );
        DestinationCoordinateRegistry.registerMany(destinations);
        return PaginatedDestinationsResponse(
          destinations: destinations,
          meta: meta,
        );
      }
    }

    var catalogMaps = await cache.readDestinationCatalog();
    if (catalogMaps.isEmpty) {
      catalogMaps = await _loadBundledDestinations();
    }
    if (catalogMaps.isEmpty) return null;

    final cityNorm = city.split(',').first.trim().toLowerCase();
    final catNorm = category.trim().toLowerCase();
    final searchNorm = search.trim().toLowerCase();
    final durNorm = duration.trim().toLowerCase();

    var filtered = catalogMaps.map((raw) {
      final model = DestinationModel.fromJson(raw);
      if (lat != null && lng != null && model.distanceKm == null) {
        final km = FuntaGeo.haversineKm(
          lat,
          lng,
          model.latitude,
          model.longitude,
        );
        return DestinationModel(
          id: model.id,
          name: model.name,
          city: model.city,
          district: model.district,
          category: model.category,
          latitude: model.latitude,
          longitude: model.longitude,
          rating: model.rating,
          ticketPriceIdr: model.ticketPriceIdr,
          estimatedVisitMins: model.estimatedVisitMins,
          openHours: model.openHours,
          description: model.description,
          imageUrl: model.imageUrl,
          distanceKm: km,
        );
      }
      return model;
    }).where((d) {
      if (cityNorm.isNotEmpty && cityNorm != 'all') {
        if (!d.city.toLowerCase().contains(cityNorm)) return false;
      }
      if (catNorm.isNotEmpty && catNorm != 'all') {
        if (d.category.toLowerCase() != catNorm) return false;
      }
      if (searchNorm.isNotEmpty) {
        final haystack =
            '${d.name} ${d.city} ${d.district} ${d.category} ${d.description}'
                .toLowerCase();
        if (!haystack.contains(searchNorm)) return false;
      }
      if (durNorm == 'short' && d.estimatedVisitMins >= 90) {
        return false;
      } else if (durNorm == 'medium' &&
          (d.estimatedVisitMins < 90 || d.estimatedVisitMins > 180)) {
        return false;
      } else if (durNorm == 'long' && d.estimatedVisitMins <= 180) {
        return false;
      }
      if (minRating != null && minRating > 0 && d.rating < minRating) {
        return false;
      }
      if (radiusKm != null &&
          radiusKm > 0 &&
          d.distanceKm != null &&
          d.distanceKm! > radiusKm) {
        return false;
      }
      return true;
    }).toList();

    if (sort == 'rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (sort == 'distance') {
      filtered.sort(
        (a, b) => (a.distanceKm ?? 9999).compareTo(b.distanceKm ?? 9999),
      );
    } else if (sort == 'price_asc') {
      filtered.sort((a, b) => a.ticketPriceIdr.compareTo(b.ticketPriceIdr));
    } else {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    final total = filtered.length;
    final safeLimit = limit <= 0 ? 10 : limit;
    final totalPages = total == 0 ? 1 : ((total - 1) ~/ safeLimit) + 1;
    final safePage = page < 1 ? 1 : page;
    final startIdx = (safePage - 1) * safeLimit;
    final pageItems = startIdx >= total
        ? <DestinationModel>[]
        : filtered.sublist(
            startIdx,
            (startIdx + safeLimit) > total ? total : (startIdx + safeLimit),
          );

    DestinationCoordinateRegistry.registerMany(pageItems);

    return PaginatedDestinationsResponse(
      destinations: pageItems,
      meta: DestinationPaginationMeta(
        total: total,
        page: safePage,
        limit: safeLimit,
        totalPages: totalPages,
      ),
    );
  }

  String _destinationsCacheKey({
    required String city,
    required String category,
    required String search,
    required String sort,
    required String duration,
    required double? minRating,
    required double? lat,
    required double? lng,
    required double? radiusKm,
    required int page,
    required int limit,
  }) {
    const s = FuntaLocalCacheService.safeCacheSegment;
    return 'dest_list_${s(city)}_${s(category)}_${s(search)}_${s(sort)}_'
        '${s(duration)}_${minRating ?? 0}_${lat?.toStringAsFixed(2) ?? 'x'}_'
        '${lng?.toStringAsFixed(2) ?? 'x'}_${radiusKm ?? 0}_p${page}_l$limit';
  }

  Map<String, dynamic> _decodeJsonMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Handled via fallback map.
    }
    return const {};
  }
}
