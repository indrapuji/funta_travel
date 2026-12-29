import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/destination_model.dart';

typedef RegistryGeoCoord = ({double lat, double lng});

/// Single in-memory source of truth for destination GPS coordinates, ticket
/// prices, and categories across `SmartLoopService` and
/// `google_maps_route_launcher.dart`.
///
/// Populated automatically from `assets/mock/destinations_db.json` on startup
/// via [preloadFromAsset], and updated dynamically whenever
/// `DestinationRepository` fetches records from the API/Admin backend.
class DestinationCoordinateRegistry {
  const DestinationCoordinateRegistry._();

  static final Map<String, RegistryGeoCoord> _coordsById = {};
  static final Map<String, int> _ticketPricesById = {};
  static final Map<String, String> _categoriesById = {};
  static bool _assetPreloaded = false;

  /// Legacy itinerary slug aliases mapped to canonical `destinations_db.json` IDs.
  static const Map<String, String> _slugAliases = {
    'monas': 'dest_jkt_01',
    'monas-alt': 'dest_jkt_12',
    'kota-tua': 'dest_jkt_02',
    'ancol': 'dest_jkt_03',
    'tmii': 'dest_jkt_04',
    'taman-mini': 'dest_jkt_04',
    'istiqlal': 'dest_jkt_05',
    'grand-indo': 'dest_jkt_07',
    'bundaran-hi': 'dest_jkt_07',
    'scbd-alt': 'dest_jkt_07',
    'ragunan': 'dest_jkt_08',
    'tmii-alt': 'dest_jkt_08',
    'museum-macan': 'dest_jkt_11',
    'cathedral': 'dest_jkt_13',
    'gbk-senayan': 'dest_jkt_15',
    'senayan-park': 'dest_jkt_15',
    'grand-indo-alt': 'dest_jkt_15',
    'museum-bi': 'dest_jkt_22',
    'scbd': 'dest_jkt_23',
    'pik-cove': 'dest_jkt_24',
  };

  /// Minimal fallbacks for legacy Jakarta landmarks without dedicated
  /// `dest_*` rows in `destinations_db.json`.
  static const Map<String, RegistryGeoCoord> _nonCatalogFallbacks = {
    'glodok': (lat: -6.143600, lng: 106.812400),
    'kota-tua-alt': (lat: -6.143600, lng: 106.812400),
    'lapangan-banteng': (lat: -6.170600, lng: 106.835000),
    'istiqlal-alt': (lat: -6.170600, lng: 106.835000),
    'sunda-kelapa': (lat: -6.120500, lng: 106.808700),
    'glodok-alt': (lat: -6.120500, lng: 106.808700),
    'kemayoran': (lat: -6.157300, lng: 106.854800),
    'ancol-alt': (lat: -6.157300, lng: 106.854800),
  };

  /// Registers or overrides coordinates and optional metadata by destination ID.
  static void register(
    String id,
    double lat,
    double lng, {
    int? ticketPriceIdr,
    String? category,
  }) {
    final norm = id.trim().toLowerCase();
    if (norm.isEmpty || !lat.isFinite || !lng.isFinite) return;
    _coordsById[norm] = (lat: lat, lng: lng);
    if (ticketPriceIdr != null && ticketPriceIdr >= 0) {
      _ticketPricesById[norm] = ticketPriceIdr;
    }
    if (category != null && category.trim().isNotEmpty) {
      _categoriesById[norm] = category.trim();
    }
  }

  /// Registers coordinates and metadata from a single [DestinationModel] returned by the API.
  static void registerDestination(DestinationModel destination) {
    register(
      destination.id,
      destination.latitude,
      destination.longitude,
      ticketPriceIdr: destination.ticketPriceIdr,
      category: destination.category,
    );
  }

  /// Registers coordinates and metadata from a batch of [DestinationModel] records.
  static void registerMany(Iterable<DestinationModel> destinations) {
    for (final destination in destinations) {
      registerDestination(destination);
    }
  }

  /// Preloads all destination coordinates and metadata from `assets/mock/destinations_db.json`.
  /// Safe to call multiple times; skips reloading once populated.
  static Future<void> preloadFromAsset({
    String assetPath = 'assets/mock/destinations_db.json',
  }) async {
    if (_assetPreloaded) return;
    try {
      final raw = await rootBundle.loadString(assetPath);
      final decoded = jsonDecode(raw);
      final list =
          decoded is Map<String, dynamic> ? decoded['destinations'] : decoded;
      if (list is List) {
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final id = item['id'];
            final lat = item['latitude'];
            final lng = item['longitude'];
            final ticketPrice = item['ticket_price_idr'];
            final category = item['category'];
            if (id is String && lat is num && lng is num) {
              register(
                id,
                lat.toDouble(),
                lng.toDouble(),
                ticketPriceIdr: ticketPrice is num ? ticketPrice.toInt() : null,
                category: category is String ? category : null,
              );
            }
          }
        }
      }
      _assetPreloaded = true;
    } catch (_) {
      // Leave registry empty; callers fall back gracefully to city/area coords.
    }
  }

  /// Looks up coordinates by destination ID or legacy slug alias.
  static RegistryGeoCoord? lookup(String id) {
    final norm = id.trim().toLowerCase();
    if (norm.isEmpty) return null;

    final direct = _coordsById[norm];
    if (direct != null) return direct;

    final aliasTarget = _slugAliases[norm];
    if (aliasTarget != null) {
      final aliased = _coordsById[aliasTarget];
      if (aliased != null) return aliased;
    }

    return _nonCatalogFallbacks[norm];
  }

  /// Looks up entry ticket fee in IDR by destination ID or legacy slug alias.
  static int? lookupTicketPriceIdr(String id) {
    final norm = id.trim().toLowerCase();
    if (norm.isEmpty) return null;

    final direct = _ticketPricesById[norm];
    if (direct != null) return direct;

    final aliasTarget = _slugAliases[norm];
    if (aliasTarget != null) {
      return _ticketPricesById[aliasTarget];
    }
    return null;
  }

  /// Looks up category by destination ID or legacy slug alias.
  static String? lookupCategory(String id) {
    final norm = id.trim().toLowerCase();
    if (norm.isEmpty) return null;

    final direct = _categoriesById[norm];
    if (direct != null) return direct;

    final aliasTarget = _slugAliases[norm];
    if (aliasTarget != null) {
      return _categoriesById[aliasTarget];
    }
    return null;
  }

  /// Returns a formatted `"lat,lng"` coordinate string suitable for Google Maps URLs.
  static String? lookupQuery(String id) {
    final coord = lookup(id);
    if (coord == null) return null;
    return '${coord.lat.toStringAsFixed(6)},${coord.lng.toStringAsFixed(6)}';
  }
}
