import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/destination_model.dart';
export '../models/destination_model.dart';
import '../network/mock_rest_server.dart';
import '../services/destination_coordinate_registry.dart';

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
  static const String baseUrl = 'https://api.funta.id';

  final http.Client _client;

  DestinationRepository({http.Client? client})
      : _client = client ?? MockRestServer.createClient();

  static final DestinationRepository instance = DestinationRepository();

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

    final uri = Uri.parse('$baseUrl/api/v1/destinations').replace(
      queryParameters: queryParams,
    );

    final response = await _client.get(
      uri,
      headers: const {'accept': 'application/json'},
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DestinationApiException(
        statusCode: response.statusCode,
        message:
            (decoded['message'] as String?) ?? 'Gagal memuat daftar destinasi',
      );
    }

    final rawList = decoded['data'];
    final destinations = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(DestinationModel.fromJson)
            .toList()
        : <DestinationModel>[];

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

    return PaginatedDestinationsResponse(
      destinations: destinations,
      meta: meta,
    );
  }

  Future<DestinationModel> fetchDestinationById(String id) async {
    final uri = Uri.parse('$baseUrl/api/v1/destinations/$id');
    final response = await _client.get(
      uri,
      headers: const {'accept': 'application/json'},
    );

    final decoded = _decodeJsonMap(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DestinationApiException(
        statusCode: response.statusCode,
        message: (decoded['message'] as String?) ?? 'Destinasi tidak ditemukan',
      );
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
    return destination;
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
