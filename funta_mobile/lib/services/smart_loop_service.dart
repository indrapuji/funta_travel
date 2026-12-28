import 'dart:math' as math;

import '../services/location_service.dart';

/// Parsed opening hours window represented in minutes since midnight.
typedef OpeningWindow = ({int openMin, int closeMin});

/// Geographic coordinate pair.
typedef GeoCoord = ({double lat, double lng});

/// Result of clustering a multi-day trip's stops into geographically compact days.
class SmartDayCluster<T> {
  final int day;
  final String theme;
  final List<T> stops;
  final double distKm;
  final int transitMin;

  const SmartDayCluster({
    required this.day,
    required this.theme,
    required this.stops,
    required this.distKm,
    required this.transitMin,
  });
}

/// Core Smart Loop planning engine for Funta:
/// - Resolves coordinates for known hotels and Jakarta catalog destinations
/// - Parses opening hours & detects schedule conflicts
/// - Clusters multi-day stops by geographic proximity with balanced days
/// - Provides Jakarta transit corridor hints (MRT, TransJakarta, KRL)
/// - Applies rush-hour traffic multipliers for road modes
class SmartLoopService {
  SmartLoopService._();

  static const double _roadFactor = 1.28;

  /// Real GPS coordinates for Funta's 12 Jakarta catalog stops plus
  /// all 40 destination records across Yogyakarta, Bandung, Surabaya, Denpasar.
  static const Map<String, GeoCoord> _stopCoords = {
    // Jakarta trip builder catalog
    'monas': (lat: -6.1754, lng: 106.8272),
    'istiqlal': (lat: -6.1702, lng: 106.8314),
    'cathedral': (lat: -6.1692, lng: 106.8331),
    'grand-indo': (lat: -6.1950, lng: 106.8213),
    'kota-tua': (lat: -6.1352, lng: 106.8133),
    'glodok': (lat: -6.1439, lng: 106.8141),
    'museum-macan': (lat: -6.1907, lng: 106.7681),
    'ancol': (lat: -6.1256, lng: 106.8453),
    'taman-mini': (lat: -6.3025, lng: 106.8952),
    'ragunan': (lat: -6.3125, lng: 106.8204),
    'gbk-senayan': (lat: -6.2186, lng: 106.8025),
    'pik-cove': (lat: -6.0912, lng: 106.7429),
    // Jakarta destinations DB
    'dest_jkt_01': (lat: -6.175392, lng: 106.827153),
    'dest_jkt_02': (lat: -6.1352, lng: 106.8133),
    'dest_jkt_03': (lat: -6.1256, lng: 106.8388),
    'dest_jkt_04': (lat: -6.3024, lng: 106.8952),
    'dest_jkt_05': (lat: -6.1702, lng: 106.8314),
    'dest_jkt_06': (lat: -6.1253, lng: 106.8335),
    'dest_jkt_07': (lat: -6.1950, lng: 106.8199),
    'dest_jkt_08': (lat: -6.3125, lng: 106.8202),
    'dest_jkt_09': (lat: -6.1869, lng: 106.8245),
    'dest_jkt_10': (lat: -6.0772, lng: 106.7376),
    'dest_jkt_11': (lat: -6.1912, lng: 106.7686),
    'dest_jkt_12': (lat: -6.1764, lng: 106.8216),
    'dest_jkt_13': (lat: -6.1691, lng: 106.8330),
    'dest_jkt_14': (lat: -6.1895, lng: 106.8389),
    'dest_jkt_15': (lat: -6.2134, lng: 106.8035),
    'dest_jkt_16': (lat: -6.2389, lng: 106.8532),
    'dest_jkt_17': (lat: -6.3408, lng: 106.8266),
    'dest_jkt_18': (lat: -6.2442, lng: 106.7986),
    'dest_jkt_19': (lat: -6.2259, lng: 106.7995),
    'dest_jkt_20': (lat: -5.7469, lng: 106.6147),
    'dest_jkt_21': (lat: -6.1352, lng: 106.8134),
    'dest_jkt_22': (lat: -6.1375, lng: 106.8130),
    'dest_jkt_23': (lat: -6.2248, lng: 106.8076),
    'dest_jkt_24': (lat: -6.0968, lng: 106.7418),
    'dest_jkt_25': (lat: -6.1997, lng: 106.8327),
    'dest_jkt_26': (lat: -6.1243, lng: 106.8427),
    // Yogyakarta
    'dest_ygj_01': (lat: -7.6079, lng: 110.2038),
    'dest_ygj_02': (lat: -7.7520, lng: 110.4915),
    'dest_ygj_03': (lat: -7.8101, lng: 110.3594),
    'dest_ygj_04': (lat: -7.7926, lng: 110.3658),
    'dest_ygj_05': (lat: -8.0256, lng: 110.3324),
    'dest_ygj_06': (lat: -7.7986, lng: 110.3659),
    'dest_ygj_07': (lat: -7.8045, lng: 110.3669),
    'dest_ygj_08': (lat: -8.1507, lng: 110.6126),
    'dest_ygj_09': (lat: -7.9267, lng: 110.4316),
    'dest_ygj_10': (lat: -7.7676, lng: 110.3543),
    // Bandung
    'dest_bdg_01': (lat: -7.1662, lng: 107.4021),
    'dest_bdg_02': (lat: -6.9255, lng: 107.6366),
    'dest_bdg_03': (lat: -6.9178, lng: 107.6095),
    'dest_bdg_04': (lat: -6.8935, lng: 107.6054),
    'dest_bdg_05': (lat: -6.7596, lng: 107.6098),
    'dest_bdg_06': (lat: -6.9025, lng: 107.6188),
    'dest_bdg_07': (lat: -6.8329, lng: 107.6056),
    'dest_bdg_08': (lat: -6.9209, lng: 107.6003),
    'dest_bdg_09': (lat: -6.8898, lng: 107.5957),
    'dest_bdg_10': (lat: -6.8341, lng: 107.6636),
    // Surabaya
    'dest_sby_01': (lat: -7.2458, lng: 112.7379),
    'dest_sby_02': (lat: -7.2308, lng: 112.7341),
    'dest_sby_03': (lat: -7.1972, lng: 112.7327),
    'dest_sby_04': (lat: -7.2959, lng: 112.7368),
    'dest_sby_05': (lat: -7.3095, lng: 112.8286),
    'dest_sby_06': (lat: -7.2620, lng: 112.7383),
    'dest_sby_07': (lat: -7.2584, lng: 112.7374),
    'dest_sby_08': (lat: -7.2654, lng: 112.7503),
    'dest_sby_09': (lat: -7.2528, lng: 112.7966),
    'dest_sby_10': (lat: -7.2913, lng: 112.6552),
    // Denpasar
    'dest_dps_01': (lat: -8.6717, lng: 115.2339),
    'dest_dps_02': (lat: -8.6914, lng: 115.2634),
    'dest_dps_03': (lat: -8.6584, lng: 115.2116),
    'dest_dps_04': (lat: -8.6574, lng: 115.2185),
    'dest_dps_05': (lat: -8.6476, lng: 115.2591),
    'dest_dps_06': (lat: -8.6562, lng: 115.2182),
    'dest_dps_07': (lat: -8.6867, lng: 115.2623),
    'dest_dps_08': (lat: -8.6673, lng: 115.2143),
    'dest_dps_09': (lat: -8.6365, lng: 115.2099),
    'dest_dps_10': (lat: -8.7124, lng: 115.2562),
  };

  /// Standard weekly closure days (ISO weekday: 1 = Monday .. 7 = Sunday).
  static const Map<String, ({int weekday, String label})> _closedWeekdays = {
    'monas': (weekday: DateTime.monday, label: 'Mondays (maintenance)'),
    'dest_jkt_01': (weekday: DateTime.monday, label: 'Mondays (maintenance)'),
    'museum-macan': (weekday: DateTime.monday, label: 'Mondays'),
    'ragunan': (weekday: DateTime.monday, label: 'Mondays (rest day)'),
    'dest_sby_01': (weekday: DateTime.monday, label: 'Mondays'),
    'dest_dps_04': (weekday: DateTime.monday, label: 'Mondays'),
  };

  /// Coordinates for seeded stays / hotels across supported cities.
  static const Map<String, GeoCoord> _hotelCoords = {
    // Jakarta
    'thamrin skyline': (lat: -6.1931, lng: 106.8230),
    'bundaran hi': (lat: -6.1931, lng: 106.8230),
    'scbd suites': (lat: -6.2246, lng: 106.8096),
    'kota tua heritage stay': (lat: -6.1376, lng: 106.8142),
    // Yogyakarta
    'malioboro courtyard': (lat: -7.7926, lng: 110.3658),
    'malioboro heritage': (lat: -7.7926, lng: 110.3658),
    'prawirotaman': (lat: -7.8190, lng: 110.3688),
    'tugu station': (lat: -7.7829, lng: 110.3670),
    // Bandung
    'braga heritage': (lat: -6.9175, lng: 107.6095),
    'dago highland': (lat: -6.8686, lng: 107.6186),
    'pasir kaliki': (lat: -6.9147, lng: 107.5944),
    'paskal': (lat: -6.9147, lng: 107.5944),
    // Surabaya
    'tunjungan': (lat: -7.2620, lng: 112.7393),
    'gubeng': (lat: -7.2654, lng: 112.7503),
    'kenjeran': (lat: -7.2528, lng: 112.7966),
    // Denpasar
    'sanur breeze': (lat: -8.6852, lng: 115.2624),
    'sanur beachfront': (lat: -8.6939, lng: 115.2623),
    'renon': (lat: -8.6716, lng: 115.2335),
    'seminyak': (lat: -8.6815, lng: 115.1740),
  };

  /// Geographic bounding boxes per city for proportional GPS-to-canvas projection.
  static const Map<String,
          ({double minLat, double maxLat, double minLng, double maxLng})>
      _cityCanvasBounds = {
    'jakarta': (
      minLat: -6.345,
      maxLat: -6.075,
      minLng: 106.735,
      maxLng: 106.900,
    ),
    'yogyakarta': (
      minLat: -8.155,
      maxLat: -7.600,
      minLng: 110.200,
      maxLng: 110.620,
    ),
    'bandung': (
      minLat: -7.170,
      maxLat: -6.755,
      minLng: 107.395,
      maxLng: 107.670,
    ),
    'surabaya': (
      minLat: -7.315,
      maxLat: -7.192,
      minLng: 112.650,
      maxLng: 112.835,
    ),
    'denpasar': (
      minLat: -8.720,
      maxLat: -8.630,
      minLng: 115.170,
      maxLng: 115.270,
    ),
    'bali': (
      minLat: -8.720,
      maxLat: -8.630,
      minLng: 115.170,
      maxLng: 115.270,
    ),
  };

  /// Fallback city centers.
  static const Map<String, GeoCoord> _cityCoords = {
    'jakarta': (lat: -6.1931, lng: 106.8230),
    'yogyakarta': (lat: -7.7956, lng: 110.3695),
    'bandung': (lat: -6.9175, lng: 107.6191),
    'surabaya': (lat: -7.2575, lng: 112.7521),
    'denpasar': (lat: -8.6705, lng: 115.2126),
    'bali': (lat: -8.6705, lng: 115.2126),
  };

  /// All cities supported by Funta's destination catalog & Smart Loop builder.
  static const List<
          ({String city, String label, String subtitle, String defaultStay})>
      supportedCities = [
    (
      city: 'Jakarta',
      label: 'Jakarta, Indonesia',
      subtitle: 'Central Heritage, Old Town & Coast',
      defaultStay: 'Thamrin Skyline Hotel, Jakarta',
    ),
    (
      city: 'Yogyakarta',
      label: 'Yogyakarta, Indonesia',
      subtitle: 'Temples, Malioboro & Southern Beaches',
      defaultStay: 'Malioboro Courtyard Hotel, Yogyakarta',
    ),
    (
      city: 'Bandung',
      label: 'Bandung, Indonesia',
      subtitle: 'Braga Heritage, Lembang & Volcano Lakes',
      defaultStay: 'Braga Heritage Inn, Bandung',
    ),
    (
      city: 'Surabaya',
      label: 'Surabaya, Indonesia',
      subtitle: 'Heroes Heritage, Quay & Culinary',
      defaultStay: 'Tunjungan Grand Hotel, Surabaya',
    ),
    (
      city: 'Denpasar',
      label: 'Denpasar, Indonesia',
      subtitle: 'Sanur Beach, Markets & Cultural Parks',
      defaultStay: 'Sanur Breeze Resort, Denpasar',
    ),
  ];

  /// Returns the default stay/hotel string for a given city name.
  static String defaultStayForCity(String city) {
    final key = city.split(',').first.trim().toLowerCase();
    for (final entry in supportedCities) {
      if (entry.city.toLowerCase() == key) {
        return entry.defaultStay;
      }
    }
    return 'Thamrin Skyline Hotel, Jakarta';
  }

  /// Strips timezone suffixes (WIB/WITA/WIT) and standardizes dash separators.
  static String normalizeHoursLabel(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'\s+(WIB|WITA|WIT)$', caseSensitive: false), '')
        .replaceAll(' - ', '–')
        .replaceAll('-', '–')
        .trim();
    return cleaned.isNotEmpty ? cleaned : '08:00–17:00';
  }

  /// Primary transit hub/corridor metadata for Jakarta stops.
  static const Map<String, ({String zone, String station, String line})>
      _transitHubs = {
    'monas': (
      zone: 'central',
      station: 'Halte Monas',
      line: 'TransJakarta Koridor 1',
    ),
    'istiqlal': (
      zone: 'central',
      station: 'Halte Juanda / Stasiun Juanda',
      line: 'TransJakarta Koridor 2 / KRL',
    ),
    'cathedral': (
      zone: 'central',
      station: 'Halte Juanda',
      line: 'TransJakarta Koridor 2 / Tunnel of Friendship',
    ),
    'grand-indo': (
      zone: 'central',
      station: 'MRT Bundaran HI',
      line: 'MRT Jakarta North–South / Koridor 1',
    ),
    'kota-tua': (
      zone: 'north_west',
      station: 'Stasiun Jakarta Kota',
      line: 'TransJakarta Koridor 1 / KRL Commuter',
    ),
    'glodok': (
      zone: 'north_west',
      station: 'Halte Glodok',
      line: 'TransJakarta Koridor 1',
    ),
    'museum-macan': (
      zone: 'west',
      station: 'Halte Kebon Jeruk',
      line: 'TransJakarta Koridor 8',
    ),
    'ancol': (
      zone: 'north',
      station: 'Halte Ancol',
      line: 'TransJakarta Koridor 5',
    ),
    'taman-mini': (
      zone: 'east',
      station: 'LRT TMII / Halte Garuda Taman Mini',
      line: 'LRT Jabodebek / TransJakarta Koridor 9',
    ),
    'ragunan': (
      zone: 'south',
      station: 'Halte Ragunan',
      line: 'TransJakarta Koridor 6',
    ),
    'gbk-senayan': (
      zone: 'south',
      station: 'MRT Istora Mandiri / Senayan',
      line: 'MRT Jakarta North–South',
    ),
    'pik-cove': (
      zone: 'north_west',
      station: 'Halte Pantai Maju (PIK)',
      line: 'TransJakarta 1A Pantai Maju',
    ),
  };

  /// Standard entry ticket fees in IDR across legacy catalog and all 66 DB destinations.
  static const Map<String, int> _ticketPriceById = {
    'monas': 15000,
    'monas-alt': 0,
    'istiqlal': 0,
    'istiqlal-alt': 0,
    'cathedral': 0,
    'grand-indo': 0,
    'grand-indo-alt': 0,
    'kota-tua': 5000,
    'kota-tua-alt': 0,
    'glodok': 0,
    'glodok-alt': 0,
    'museum-macan': 70000,
    'ancol': 30000,
    'ancol-alt': 15000,
    'taman-mini': 35000,
    'tmii': 25000,
    'tmii-alt': 15000,
    'ragunan': 4000,
    'gbk-senayan': 0,
    'senayan-park': 0,
    'pik-cove': 0,
    'scbd': 0,
    'scbd-alt': 0,
    'lapangan-banteng': 0,
    'sunda-kelapa': 0,
    'kemayoran': 0,
    'bundaran-hi': 0,
    // Jakarta DB
    'dest_jkt_01': 15000,
    'dest_jkt_02': 0,
    'dest_jkt_03': 25000,
    'dest_jkt_04': 25000,
    'dest_jkt_05': 0,
    'dest_jkt_06': 275000,
    'dest_jkt_07': 0,
    'dest_jkt_08': 4000,
    'dest_jkt_09': 0,
    'dest_jkt_10': 0,
    'dest_jkt_11': 100000,
    'dest_jkt_12': 25000,
    'dest_jkt_13': 0,
    'dest_jkt_14': 0,
    'dest_jkt_15': 0,
    'dest_jkt_16': 0,
    'dest_jkt_17': 0,
    'dest_jkt_18': 0,
    'dest_jkt_19': 0,
    'dest_jkt_20': 50000,
    'dest_jkt_21': 10000,
    'dest_jkt_22': 5000,
    'dest_jkt_23': 0,
    'dest_jkt_24': 0,
    'dest_jkt_25': 0,
    'dest_jkt_26': 150000,
    // Yogyakarta
    'dest_ygj_01': 50000,
    'dest_ygj_02': 50000,
    'dest_ygj_03': 15000,
    'dest_ygj_04': 0,
    'dest_ygj_05': 10000,
    'dest_ygj_06': 0,
    'dest_ygj_07': 0,
    'dest_ygj_08': 15000,
    'dest_ygj_09': 20000,
    'dest_ygj_10': 60000,
    // Bandung
    'dest_bdg_01': 30000,
    'dest_bdg_02': 200000,
    'dest_bdg_03': 0,
    'dest_bdg_04': 0,
    'dest_bdg_05': 30000,
    'dest_bdg_06': 5000,
    'dest_bdg_07': 35000,
    'dest_bdg_08': 0,
    'dest_bdg_09': 0,
    'dest_bdg_10': 17000,
    // Surabaya
    'dest_sby_01': 5000,
    'dest_sby_02': 0,
    'dest_sby_03': 10000,
    'dest_sby_04': 15000,
    'dest_sby_05': 25000,
    'dest_sby_06': 0,
    'dest_sby_07': 0,
    'dest_sby_08': 15000,
    'dest_sby_09': 20000,
    'dest_sby_10': 0,
    // Denpasar
    'dest_dps_01': 25000,
    'dest_dps_02': 0,
    'dest_dps_03': 0,
    'dest_dps_04': 50000,
    'dest_dps_05': 15000,
    'dest_dps_06': 0,
    'dest_dps_07': 0,
    'dest_dps_08': 0,
    'dest_dps_09': 0,
    'dest_dps_10': 0,
  };

  /// Returns exact real-world coordinates if [id] exists in Funta's catalog.
  static GeoCoord? exactCoordForId(String id) =>
      _stopCoords[id.trim().toLowerCase()];

  /// Infers the canonical supported city from hotel, trip name, or stop IDs.
  static String inferCityFromContext({
    String? hotel,
    String? tripName,
    List<String>? stopIds,
  }) {
    if (stopIds != null) {
      for (final raw in stopIds) {
        final id = raw.trim().toLowerCase();
        if (id.startsWith('dest_ygj_')) return 'Yogyakarta';
        if (id.startsWith('dest_bdg_')) return 'Bandung';
        if (id.startsWith('dest_sby_')) return 'Surabaya';
        if (id.startsWith('dest_dps_')) return 'Denpasar';
        if (id.startsWith('dest_jkt_')) return 'Jakarta';
      }
    }
    final text = '${hotel ?? ''} ${tripName ?? ''}'.toLowerCase();
    if (text.contains('yogyakarta') ||
        text.contains('jogja') ||
        text.contains('malioboro') ||
        text.contains('borobudur') ||
        text.contains('prambanan')) {
      return 'Yogyakarta';
    }
    if (text.contains('bandung') ||
        text.contains('braga') ||
        text.contains('lembang') ||
        text.contains('ciwidey')) {
      return 'Bandung';
    }
    if (text.contains('surabaya') ||
        text.contains('tunjungan') ||
        text.contains('kenjeran')) {
      return 'Surabaya';
    }
    if (text.contains('denpasar') ||
        text.contains('bali') ||
        text.contains('sanur') ||
        text.contains('kuta') ||
        text.contains('ubud')) {
      return 'Denpasar';
    }
    return 'Jakarta';
  }

  /// Formats an integer Rupiah amount as `'Free'` or `'Rp 15.000'`.
  static String formatRupiah(int amount) {
    if (amount <= 0) return 'Free';
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buf.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return 'Rp $buf';
  }

  /// Resolves entry ticket fee in IDR for a destination stop ID.
  static int ticketPriceIdrForStop(
    String id, {
    String? fallbackFeeText,
  }) {
    final key = id.trim().toLowerCase();
    if (_ticketPriceById.containsKey(key)) {
      return _ticketPriceById[key]!;
    }
    if (fallbackFeeText != null &&
        !fallbackFeeText.toLowerCase().contains('free')) {
      final digits = fallbackFeeText.replaceAll(RegExp(r'[^\d]'), '');
      if (digits.isNotEmpty) {
        return int.tryParse(digits) ?? 0;
      }
    }
    return 0;
  }

  /// Returns formatted entry fee label (`'Free'` or `'Rp 50.000'`).
  static String formattedTicketFeeForStop(
    String id, {
    String? fallbackFeeText,
  }) {
    return formatRupiah(
      ticketPriceIdrForStop(id, fallbackFeeText: fallbackFeeText),
    );
  }

  /// Returns whether a leg/city uses Jakarta-specific curated transit tables.
  static bool isJakartaContext({String? stopId, String? city}) {
    final id = (stopId ?? '').trim().toLowerCase();
    if (id.startsWith('dest_ygj_') ||
        id.startsWith('dest_bdg_') ||
        id.startsWith('dest_sby_') ||
        id.startsWith('dest_dps_')) {
      return false;
    }
    if (city != null && city.trim().isNotEmpty) {
      return city.trim().toLowerCase().contains('jakarta');
    }
    return true;
  }

  /// Computes public transit fare (IDR) for a single leg between stops.
  static int transitFareIdrForLeg({
    required String fromId,
    required String toId,
    String? city,
  }) {
    final fromKey = fromId.trim().toLowerCase();
    final toKey = toId.trim().toLowerCase();
    if ((fromKey == 'istiqlal' && toKey == 'cathedral') ||
        (fromKey == 'cathedral' && toKey == 'istiqlal') ||
        (fromKey == 'dest_jkt_05' && toKey == 'dest_jkt_13') ||
        (fromKey == 'dest_jkt_13' && toKey == 'dest_jkt_05')) {
      return 0;
    }
    final resolvedCity = city != null && city.trim().isNotEmpty
        ? city.split(',').first.trim().toLowerCase()
        : inferCityFromContext(stopIds: [toKey, fromKey]).toLowerCase();

    if (resolvedCity.contains('yogyakarta') || resolvedCity.contains('jogja')) {
      if (toKey == 'dest_ygj_01' ||
          toKey == 'dest_ygj_02' ||
          toKey == 'dest_ygj_05' ||
          toKey == 'dest_ygj_08') {
        return 8000;
      }
      return 3600;
    }
    if (resolvedCity.contains('bandung')) {
      if (toKey == 'dest_bdg_01' ||
          toKey == 'dest_bdg_05' ||
          toKey == 'dest_bdg_07' ||
          toKey == 'dest_bdg_10') {
        return 12000;
      }
      return 5000;
    }
    if (resolvedCity.contains('surabaya')) {
      return 5000;
    }
    if (resolvedCity.contains('denpasar') || resolvedCity.contains('bali')) {
      return 4400;
    }
    if (toKey == 'taman-mini' || toKey == 'tmii' || toKey == 'dest_jkt_04') {
      return 8500;
    }
    if (toKey == 'pik-cove' ||
        toKey == 'dest_jkt_10' ||
        toKey == 'dest_jkt_24') {
      return 7000;
    }
    if (toKey == 'gbk-senayan' ||
        toKey == 'scbd' ||
        toKey == 'grand-indo-alt' ||
        toKey == 'dest_jkt_15' ||
        toKey == 'dest_jkt_23') {
      return 5000;
    }
    return 3500;
  }

  /// Computes estimated driving/parking fee (IDR) for a destination stop.
  static int parkingFeeIdrForStop(
    String id, {
    String? city,
    String? travelMode,
  }) {
    final key = id.trim().toLowerCase();
    if (key == 'return' || key == 'hotel') return 0;
    final isScooter =
        travelMode != null && normalizeTravelMode(travelMode) == 'two-wheeler';
    if (isScooter) {
      if (key == 'grand-indo' || key == 'dest_jkt_07' || key == 'dest_sby_06') {
        return 5000;
      }
      return 3000;
    }
    if (key == 'grand-indo' || key == 'dest_jkt_07' || key == 'dest_sby_06') {
      return 15000;
    }
    final resolvedCity = city != null && city.trim().isNotEmpty
        ? city.split(',').first.trim().toLowerCase()
        : inferCityFromContext(stopIds: [key]).toLowerCase();
    if (resolvedCity.contains('jakarta')) return 10000;
    return 5000;
  }

  /// Projects a real-world GPS coordinate onto the 2D route canvas (`75..305`, `74..425`).
  static ({double dx, double dy}) projectCityCoordToCanvas({
    required double lat,
    required double lng,
    String? city,
  }) {
    final cityKey = (city ?? '').split(',').first.trim().toLowerCase();
    final bounds = _cityCanvasBounds[cityKey] ?? _cityCanvasBounds['jakarta']!;
    final latSpan = (bounds.maxLat - bounds.minLat).abs() < 0.001
        ? 0.05
        : (bounds.maxLat - bounds.minLat);
    final lngSpan = (bounds.maxLng - bounds.minLng).abs() < 0.001
        ? 0.05
        : (bounds.maxLng - bounds.minLng);
    final nx = ((lng - bounds.minLng) / lngSpan).clamp(0.0, 1.0);
    final ny = (1.0 - (lat - bounds.minLat) / latSpan).clamp(0.0, 1.0);
    return (dx: 75.0 + nx * 230.0, dy: 74.0 + ny * 351.0);
  }

  /// Resolves a stop's real GPS coordinate and projects it onto the 2D canvas.
  static ({double dx, double dy}) resolveStopCanvasPoint(
    String id, {
    String? area,
    String? city,
  }) {
    final resolvedCity = (city != null && city.trim().isNotEmpty)
        ? city.split(',').first.trim()
        : inferCityFromContext(stopIds: [id]);
    final coord = resolveStopCoords(id, area: area, city: resolvedCity);
    return projectCityCoordToCanvas(
      lat: coord.lat,
      lng: coord.lng,
      city: resolvedCity,
    );
  }

  /// Builds rich city-specific public transit guidance including multi-ride chains
  /// and transfer notes for all supported cities.
  static ({
    String? how,
    String price,
    String? transferNote,
    List<({String line, String route, String fare})>? rides,
    bool isWalk,
  }) cityDetailedTransitGuide({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
    String? city,
  }) {
    final fromKey = fromId.trim().toLowerCase();
    final toKey = toId.trim().toLowerCase();
    final shortFrom = fromName.split('(').first.split(',').first.trim();
    final shortTo = toName.split('(').first.split(',').first.trim();

    if ((fromKey == 'istiqlal' && toKey == 'cathedral') ||
        (fromKey == 'cathedral' && toKey == 'istiqlal') ||
        (fromKey == 'dest_jkt_05' && toKey == 'dest_jkt_13') ||
        (fromKey == 'dest_jkt_13' && toKey == 'dest_jkt_05')) {
      return (
        how: 'Walk 3 min via Tunnel of Friendship · $shortFrom → $shortTo',
        price: 'Free',
        transferNote: 'Direct pedestrian underpass with shaded walkway.',
        rides: null,
        isWalk: true,
      );
    }

    final resolvedCity = city != null && city.trim().isNotEmpty
        ? city.split(',').first.trim().toLowerCase()
        : inferCityFromContext(stopIds: [toKey, fromKey]).toLowerCase();

    final fareIdr = transitFareIdrForLeg(
      fromId: fromId,
      toId: toId,
      city: resolvedCity,
    );
    final fareText = formatRupiah(fareIdr);

    if (resolvedCity.contains('yogyakarta') || resolvedCity.contains('jogja')) {
      if (toKey == 'dest_ygj_01') {
        return (
          how: null,
          price: fareText,
          transferNote:
              'Board DAMRI Express at Terminal Jombor · 55 min scenic ride',
          rides: [
            (
              line: 'TransJogja Koridor 2A',
              route: '$shortFrom → Terminal Jombor',
              fare: 'Rp 3.600',
            ),
            (
              line: 'DAMRI Heritage Shuttle',
              route: 'Terminal Jombor → Borobudur Gate',
              fare: 'Rp 4.400',
            ),
          ],
          isWalk: false,
        );
      }
      if (toKey == 'dest_ygj_02') {
        return (
          how: 'Take TransJogja Koridor 1A · $shortFrom → Halte Prambanan',
          price: fareText,
          transferNote:
              'Direct east corridor · alight at Pasar Prambanan gate.',
          rides: null,
          isWalk: false,
        );
      }
      if (toKey == 'dest_ygj_05' || toKey == 'dest_ygj_08') {
        return (
          how: null,
          price: fareText,
          transferNote:
              'Transfer at Terminal Giwangan toward coastal feeder van.',
          rides: [
            (
              line: 'TransJogja Koridor 3A',
              route: '$shortFrom → Terminal Giwangan',
              fare: 'Rp 3.600',
            ),
            (
              line: 'DAMRI South Coast Line',
              route: 'Giwangan → $shortTo',
              fare: 'Rp 4.400',
            ),
          ],
          isWalk: false,
        );
      }
      return (
        how: 'Take TransJogja Koridor 1A / 2A · $shortFrom → $shortTo',
        price: fareText,
        transferNote: 'Tap QRIS or e-money at Malioboro / Tugu shelter.',
        rides: null,
        isWalk: false,
      );
    }

    if (resolvedCity.contains('bandung')) {
      final isHighland = toKey == 'dest_bdg_01' ||
          toKey == 'dest_bdg_05' ||
          toKey == 'dest_bdg_07' ||
          toKey == 'dest_bdg_10';
      if (isHighland) {
        return (
          how: null,
          price: fareText,
          transferNote:
              'Transfer at Terminal Leuwi Panjang / Stasiun Hall to mountain feeder.',
          rides: [
            (
              line: 'Trans Metro Bandung K2',
              route: '$shortFrom → Stasiun Hall',
              fare: 'Rp 5.000',
            ),
            (
              line: 'Bandung Highland Feeder',
              route: 'Stasiun Hall → $shortTo',
              fare: 'Rp 7.000',
            ),
          ],
          isWalk: false,
        );
      }
      return (
        how: 'Take Trans Metro Bandung / Bandros · $shortFrom → $shortTo',
        price: fareText,
        transferNote: 'Hop-on city loop along Braga, Gedung Sate & Dago.',
        rides: null,
        isWalk: false,
      );
    }

    if (resolvedCity.contains('surabaya')) {
      if (toKey == 'dest_sby_03' ||
          toKey == 'dest_sby_05' ||
          toKey == 'dest_sby_10') {
        return (
          how: null,
          price: fareText,
          transferNote:
              'Transfer at Halte Siola / Jembatan Merah with 1 QR scan.',
          rides: [
            (
              line: 'Suroboyo Bus R1',
              route: '$shortFrom → Jembatan Merah',
              fare: 'Rp 5.000',
            ),
            (
              line: 'Wirawiri Suroboyo Feeder',
              route: 'Jembatan Merah → $shortTo',
              fare: 'Included',
            ),
          ],
          isWalk: false,
        );
      }
      return (
        how: 'Take Suroboyo Bus / Trans Semanggi · $shortFrom → $shortTo',
        price: fareText,
        transferNote: 'QRIS / Tap-on-bus valid for 2h free transfer window.',
        rides: null,
        isWalk: false,
      );
    }

    if (resolvedCity.contains('denpasar') || resolvedCity.contains('bali')) {
      if (toKey == 'dest_dps_02' ||
          toKey == 'dest_dps_07' ||
          toKey == 'dest_dps_10') {
        return (
          how: null,
          price: fareText,
          transferNote:
              'Switch at Renon Hub to Sanur coastal electric shuttle.',
          rides: [
            (
              line: 'Trans Metro Dewata K2B',
              route: '$shortFrom → Renon Hub',
              fare: 'Rp 4.400',
            ),
            (
              line: 'Sanur Coastal Shuttle',
              route: 'Renon → $shortTo',
              fare: 'Included',
            ),
          ],
          isWalk: false,
        );
      }
      return (
        how: 'Take Trans Metro Dewata K1B / K2B · $shortFrom → $shortTo',
        price: fareText,
        transferNote: 'Cashless QRIS/card fare across Denpasar corridors.',
        rides: null,
        isWalk: false,
      );
    }

    return (
      how: 'Take TransJakarta / MRT Jakarta · $shortFrom → $shortTo',
      price: fareText,
      transferNote: 'JakLingko integrated card or QRIS across halts & MRT.',
      rides: null,
      isWalk: false,
    );
  }

  /// Builds city-specific public transit route instructions & fare for any leg.
  static ({String how, String price, String line, String route, bool isWalk})
      cityTransitLegGuide({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
    String? city,
  }) {
    final detailed = cityDetailedTransitGuide(
      fromId: fromId,
      toId: toId,
      fromName: fromName,
      toName: toName,
      city: city,
    );
    final shortFrom = fromName.split('(').first.split(',').first.trim();
    final shortTo = toName.split('(').first.split(',').first.trim();
    final rides = detailed.rides;
    final how = detailed.how ??
        (rides != null && rides.isNotEmpty
            ? '${rides.map((r) => r.line).join(' → ')} · $shortFrom → $shortTo'
            : '$shortFrom → $shortTo');
    final line = (rides != null && rides.isNotEmpty)
        ? rides.first.line
        : how.split('·').first.replaceFirst('Take ', '').trim();
    return (
      how: how,
      price: detailed.price,
      line: line,
      route: '$shortFrom → $shortTo',
      isWalk: detailed.isWalk,
    );
  }

  /// Resolves real-world coordinates for the starting hotel/stay.
  static GeoCoord resolveOriginCoords(String hotel, String city) {
    final lowerHotel = hotel.toLowerCase();
    for (final entry in _hotelCoords.entries) {
      if (lowerHotel.contains(entry.key)) {
        return entry.value;
      }
    }
    final cityKey = city.split(',').first.trim().toLowerCase();
    return _cityCoords[cityKey] ?? _cityCoords['jakarta']!;
  }

  /// Resolves coordinates for a destination stop by ID, with area fallback.
  static GeoCoord resolveStopCoords(
    String id, {
    String? area,
    String? city,
  }) {
    final exact = _stopCoords[id.trim().toLowerCase()];
    if (exact != null) return exact;

    final isJakarta = isJakartaContext(stopId: id, city: city);
    if (isJakarta) {
      final lowerArea = (area ?? '').toLowerCase();
      if (lowerArea.contains('north') && lowerArea.contains('west')) {
        return (lat: -6.1400, lng: 106.8000);
      }
      if (lowerArea.contains('north')) return (lat: -6.1256, lng: 106.8453);
      if (lowerArea.contains('west')) return (lat: -6.1700, lng: 106.7850);
      if (lowerArea.contains('east')) return (lat: -6.2800, lng: 106.8850);
      if (lowerArea.contains('south')) return (lat: -6.2650, lng: 106.8120);
      if (lowerArea.contains('central')) return (lat: -6.1810, lng: 106.8260);
    }

    final resolvedCity = (city != null && city.trim().isNotEmpty)
        ? city.split(',').first.trim().toLowerCase()
        : inferCityFromContext(stopIds: [id]).toLowerCase();
    return _cityCoords[resolvedCity] ?? _cityCoords['jakarta']!;
  }

  /// Maps free-text UI transport labels to API `travel_mode` strings.
  static String normalizeTravelMode(String raw) {
    final value = raw.trim().toLowerCase();
    if (value.contains('motor') ||
        value.contains('scooter') ||
        value.contains('two')) {
      return 'two-wheeler';
    }
    if (value.contains('driv') ||
        value.contains('car') ||
        value.contains('mobil')) {
      return 'driving';
    }
    if (value.contains('cycl') ||
        value.contains('bike') ||
        value.contains('bicycle') ||
        value.contains('sepeda')) {
      return 'cycling';
    }
    if (value.contains('walk') ||
        value.contains('foot') ||
        value.contains('jalan')) {
      return 'walking';
    }
    return 'transit';
  }

  static double speedKmhForMode(String travelMode) {
    return switch (normalizeTravelMode(travelMode)) {
      'walking' => 4.5,
      'cycling' => 14.0,
      'two-wheeler' => 28.0,
      'driving' => 26.0,
      _ => 20.0,
    };
  }

  /// Parses `"HH:MM"` into minutes since midnight. Returns null if invalid.
  static int? parseTimeMinutes(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  /// Parses opening hours strings like `"08:00–16:00"` or `"06:00 - 22:00"`.
  static OpeningWindow? parseHours(String raw) {
    final normalized = raw
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('to', '-')
        .trim();
    if (normalized.toLowerCase().contains('24h') ||
        normalized.toLowerCase().contains('24 hour')) {
      return (openMin: 0, closeMin: 24 * 60);
    }
    final parts = normalized.split('-');
    if (parts.length != 2) return null;
    final openMin = parseTimeMinutes(parts[0]);
    final closeMin = parseTimeMinutes(parts[1]);
    if (openMin == null || closeMin == null) return null;
    return (openMin: openMin, closeMin: closeMin);
  }

  /// Returns a traffic multiplier & human label for Jakarta peak windows.
  static ({double multiplier, String level, String note})
      estimateTrafficForMinute(
    int minuteOfDay,
    String travelMode,
  ) {
    final mode = normalizeTravelMode(travelMode);
    if (mode == 'walking' || mode == 'cycling') {
      return (
        multiplier: 1.0,
        level: 'low',
        note: 'Clear pedestrian / bike pace',
      );
    }
    final m = minuteOfDay % (24 * 60);
    final isMorningRush = m >= 7 * 60 && m <= 9 * 60 + 30;
    final isEveningRush = m >= 16 * 60 + 30 && m <= 19 * 60 + 30;
    final isMiddayBusy = m >= 11 * 60 + 30 && m <= 13 * 60 + 30;

    if (mode == 'transit') {
      if (isMorningRush || isEveningRush) {
        return (
          multiplier: 1.12,
          level: 'moderate',
          note: 'Dedicated MRT/Busway lane avoids most peak congestion',
        );
      }
      return (
        multiplier: 1.0,
        level: 'low',
        note: 'Smooth off-peak MRT & TransJakarta headway',
      );
    }

    if (isMorningRush || isEveningRush) {
      return (
        multiplier: 1.35,
        level: 'heavy',
        note: 'Peak Jakarta traffic window (07:00–09:30 / 16:30–19:30)',
      );
    }
    if (isMiddayBusy) {
      return (
        multiplier: 1.15,
        level: 'moderate',
        note: 'Moderate midday traffic along Sudirman–Thamrin',
      );
    }
    return (
      multiplier: 1.0,
      level: 'low',
      note: 'Light road traffic outside rush hour',
    );
  }

  /// Produces a realistic transit corridor hint across Jakarta, Yogyakarta,
  /// Bandung, Surabaya, and Denpasar.
  static String buildTransitHint({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) {
    final fromKey = fromId.trim().toLowerCase();
    final toKey = toId.trim().toLowerCase();
    final fromHub = _transitHubs[fromKey];
    final toHub = _transitHubs[toKey];

    if (fromKey == 'istiqlal' && toKey == 'cathedral' ||
        fromKey == 'cathedral' && toKey == 'istiqlal') {
      return 'Walk 3 min via Tunnel of Friendship · Free';
    }
    if (toHub != null && fromHub != null) {
      if (fromHub.line == toHub.line) {
        return '${toHub.line} · ${fromHub.station} → ${toHub.station} (Rp 3.500)';
      }
      return '${toHub.line} → ${toHub.station} (transfer Rp 3.500–Rp 7.000)';
    }
    if (toHub != null) {
      return '${toHub.line} → ${toHub.station} (Rp 3.500–Rp 7.000)';
    }
    if (toKey.startsWith('dest_ygj_')) {
      return 'TransJogja / KRL Solo–Jogja · $fromName → $toName (Rp 3.600–Rp 8.000)';
    }
    if (toKey.startsWith('dest_bdg_')) {
      return 'Trans Metro Bandung / Commuter · $fromName → $toName (Rp 5.000)';
    }
    if (toKey.startsWith('dest_sby_')) {
      return 'Suroboyo Bus / Trans Semanggi · $fromName → $toName (Rp 5.000)';
    }
    if (toKey.startsWith('dest_dps_')) {
      return 'Trans Metro Dewata · $fromName → $toName (Rp 4.400)';
    }
    return 'Public Transit · $fromName → $toName (Rp 3.500–Rp 7.000)';
  }

  /// Checks if any selected stop has a standard weekly closure matching [weekday].
  static List<String> computeClosedDayWarnings({
    required List<({String id, String name})> stops,
    int? weekday,
  }) {
    if (weekday == null || weekday < 1 || weekday > 7) return const [];
    final warnings = <String>[];
    for (final stop in stops) {
      final rule = _closedWeekdays[stop.id.trim().toLowerCase()];
      if (rule != null && rule.weekday == weekday) {
        warnings.add('${stop.name} is typically closed on ${rule.label}');
      }
    }
    return warnings;
  }

  /// Suggests a midday lunch break window when a day's itinerary spans lunch.
  static String? suggestLunchBreak({
    required int departureMin,
    required int totalDurationMin,
    required String? middayStopName,
  }) {
    final endMin = departureMin + totalDurationMin;
    if (departureMin <= 12 * 60 && endMin >= 13 * 60) {
      final near = (middayStopName != null && middayStopName.trim().isNotEmpty)
          ? ' near ${middayStopName.split('(').first.trim()}'
          : '';
      return 'Recommended lunch break 12:00–13:00$near';
    }
    return null;
  }

  /// Compares total active day duration against the chosen trip pace limit.
  static String? computePaceWarning({
    required int totalDayMinutes,
    String? pace,
  }) {
    final lower = (pace ?? 'balanced').trim().toLowerCase();
    final (maxMinutes, label) = switch (lower) {
      final p when p.contains('relax') => (6 * 60, 'Relaxed'),
      final p when p.contains('pack') || p.contains('fast') => (
          10 * 60,
          'Packed'
        ),
      _ => (8 * 60, 'Balanced'),
    };
    if (totalDayMinutes > maxMinutes) {
      return '$label pace target is ${formatDuration(maxMinutes)}/day (current: ${formatDuration(totalDayMinutes)}) — consider dropping 1 stop.';
    }
    return null;
  }

  /// Runs nearest-neighbor + 2-opt circular loop optimization over coordinates.
  static List<int> optimizeLoopIndices({
    required GeoCoord origin,
    required List<GeoCoord> coords,
    List<String>? hoursList,
    int? departureMin,
  }) {
    final n = coords.length;
    if (n <= 1) return List<int>.generate(n, (i) => i);

    // 1) Nearest-neighbor seeded from origin (with gentle bias toward stops
    //    that close earlier so opening hours are respected in morning loops).
    final remaining = List<int>.generate(n, (i) => i);
    final route = <int>[];
    var curr = origin;
    var clockMin = departureMin ?? (9 * 60);

    while (remaining.isNotEmpty) {
      var bestPos = 0;
      var bestScore = double.infinity;
      for (int i = 0; i < remaining.length; i++) {
        final idx = remaining[i];
        final d = FuntaLocationService.haversineDistanceKm(
          curr.lat,
          curr.lng,
          coords[idx].lat,
          coords[idx].lng,
        );
        var penalty = 0.0;
        if (hoursList != null && idx < hoursList.length) {
          final win = parseHours(hoursList[idx]);
          if (win != null) {
            final estArrive = clockMin + (d * _roadFactor / 22.0 * 60).round();
            if (estArrive > win.closeMin - 45) {
              penalty += 8.0; // strongly encourage visiting before closing
            } else if (win.closeMin <= 16 * 60 + 30) {
              penalty -=
                  1.2; // slight early-closing priority (e.g. Monas/Ragunan)
            }
          }
        }
        final score = d + penalty;
        if (score < bestScore) {
          bestScore = score;
          bestPos = i;
        }
      }
      final chosen = remaining.removeAt(bestPos);
      route.add(chosen);
      final legKm = FuntaLocationService.haversineDistanceKm(
            curr.lat,
            curr.lng,
            coords[chosen].lat,
            coords[chosen].lng,
          ) *
          _roadFactor;
      clockMin += (legKm / 22.0 * 60).round() + 75;
      curr = coords[chosen];
    }

    // 2) 2-opt refinement on the closed loop (origin -> route -> origin).
    double loopDistance(List<int> order) {
      if (order.isEmpty) return 0;
      var total = FuntaLocationService.haversineDistanceKm(
        origin.lat,
        origin.lng,
        coords[order.first].lat,
        coords[order.first].lng,
      );
      for (int i = 0; i < order.length - 1; i++) {
        total += FuntaLocationService.haversineDistanceKm(
          coords[order[i]].lat,
          coords[order[i]].lng,
          coords[order[i + 1]].lat,
          coords[order[i + 1]].lng,
        );
      }
      total += FuntaLocationService.haversineDistanceKm(
        coords[order.last].lat,
        coords[order.last].lng,
        origin.lat,
        origin.lng,
      );
      return total;
    }

    var improved = true;
    var bestDist = loopDistance(route);
    var passes = 0;
    while (improved && passes < 6 && route.length >= 3) {
      improved = false;
      passes++;
      for (int i = 0; i < route.length - 1; i++) {
        for (int k = i + 1; k < route.length; k++) {
          final candidate = <int>[
            ...route.sublist(0, i),
            ...route.sublist(i, k + 1).reversed,
            ...route.sublist(k + 1),
          ];
          final candDist = loopDistance(candidate);
          if (candDist + 0.05 < bestDist) {
            route
              ..clear()
              ..addAll(candidate);
            bestDist = candDist;
            improved = true;
          }
        }
      }
    }

    return route;
  }

  /// Synchronously estimates circular loop distance & travel time with
  /// road factor and traffic-aware speed.
  static ({double distKm, int transitMin}) estimateLoopMetrics({
    required GeoCoord origin,
    required List<GeoCoord> coords,
    required String travelMode,
    int departureMin = 9 * 60,
  }) {
    if (coords.isEmpty) return (distKm: 0.0, transitMin: 0);
    var curr = origin;
    var totalKm = 0.0;
    for (final pt in coords) {
      totalKm += FuntaLocationService.haversineDistanceKm(
            curr.lat,
            curr.lng,
            pt.lat,
            pt.lng,
          ) *
          _roadFactor;
      curr = pt;
    }
    totalKm += FuntaLocationService.haversineDistanceKm(
          curr.lat,
          curr.lng,
          origin.lat,
          origin.lng,
        ) *
        _roadFactor;

    final speed = speedKmhForMode(travelMode);
    final traffic = estimateTrafficForMinute(departureMin, travelMode);
    final minutes =
        math.max(10, ((totalKm / speed) * 60 * traffic.multiplier).round());
    return (
      distKm: double.parse(totalKm.toStringAsFixed(1)),
      transitMin: minutes,
    );
  }

  /// Evaluates scheduled arrival/departure windows against each stop's opening
  /// hours and returns concise warning strings for any conflicts.
  static List<String> computeOpeningHoursWarnings({
    required GeoCoord origin,
    required List<
            ({String name, GeoCoord coord, String hours, int durationMin})>
        orderedStops,
    required String travelMode,
    required int departureMin,
  }) {
    final warnings = <String>[];
    final speed = speedKmhForMode(travelMode);
    var curr = origin;
    var clock = departureMin;

    for (final stop in orderedStops) {
      final legKm = FuntaLocationService.haversineDistanceKm(
            curr.lat,
            curr.lng,
            stop.coord.lat,
            stop.coord.lng,
          ) *
          _roadFactor;
      final traffic = estimateTrafficForMinute(clock, travelMode);
      final legMin =
          math.max(5, ((legKm / speed) * 60 * traffic.multiplier).round());
      final arrive = clock + legMin;
      final depart = arrive + stop.durationMin;

      final win = parseHours(stop.hours);
      if (win != null) {
        if (arrive < win.openMin) {
          warnings.add(
            '${stop.name} opens at ${formatMinutesAsTime(win.openMin)} (ETA ${formatMinutesAsTime(arrive)})',
          );
        } else if (depart > win.closeMin) {
          warnings.add(
            '${stop.name} closes at ${formatMinutesAsTime(win.closeMin)} (visit ends ${formatMinutesAsTime(depart)})',
          );
        }
      }

      clock = depart;
      curr = stop.coord;
    }

    return warnings;
  }

  /// Automatically clusters multi-day stops into geographically tight, balanced
  /// days using coordinate-based K-means clustering + per-day loop ordering.
  static List<SmartDayCluster<T>> clusterStopsIntoDays<T>({
    required List<T> stops,
    required int dayCount,
    required GeoCoord origin,
    required String travelMode,
    required String Function(T) idOf,
    required String Function(T) areaOf,
    required String Function(T) hoursOf,
    int departureMin = 9 * 60,
    String? city,
  }) {
    final targetDays = math.max(1, dayCount);
    if (stops.isEmpty) return const [];

    final actualDays = math.min(targetDays, stops.length);
    final coords = stops
        .map((s) => resolveStopCoords(idOf(s), area: areaOf(s), city: city))
        .toList();

    // Initialize centroids with deterministic farthest-first spread.
    final centroidIdxs = <int>[0];
    while (centroidIdxs.length < actualDays) {
      var farthestIdx = 0;
      var bestMinDist = -1.0;
      for (int i = 0; i < coords.length; i++) {
        if (centroidIdxs.contains(i)) continue;
        var minDist = double.infinity;
        for (final cIdx in centroidIdxs) {
          final d = FuntaLocationService.haversineDistanceKm(
            coords[i].lat,
            coords[i].lng,
            coords[cIdx].lat,
            coords[cIdx].lng,
          );
          if (d < minDist) minDist = d;
        }
        if (minDist > bestMinDist) {
          bestMinDist = minDist;
          farthestIdx = i;
        }
      }
      centroidIdxs.add(farthestIdx);
    }

    final centroids = centroidIdxs
        .map((idx) => (lat: coords[idx].lat, lng: coords[idx].lng))
        .toList();
    final assignments = List<int>.filled(stops.length, 0);

    // Run 6 lightweight K-means iterations.
    for (int iter = 0; iter < 6; iter++) {
      for (int i = 0; i < coords.length; i++) {
        var bestCluster = 0;
        var bestDist = double.infinity;
        for (int c = 0; c < actualDays; c++) {
          final d = FuntaLocationService.haversineDistanceKm(
            coords[i].lat,
            coords[i].lng,
            centroids[c].lat,
            centroids[c].lng,
          );
          if (d < bestDist) {
            bestDist = d;
            bestCluster = c;
          }
        }
        assignments[i] = bestCluster;
      }

      for (int c = 0; c < actualDays; c++) {
        var sumLat = 0.0;
        var sumLng = 0.0;
        var count = 0;
        for (int i = 0; i < coords.length; i++) {
          if (assignments[i] == c) {
            sumLat += coords[i].lat;
            sumLng += coords[i].lng;
            count++;
          }
        }
        if (count > 0) {
          centroids[c] = (lat: sumLat / count, lng: sumLng / count);
        }
      }
    }

    // Group indices by cluster & prevent empty days or extreme imbalance.
    final buckets = List<List<int>>.generate(actualDays, (_) => <int>[]);
    for (int i = 0; i < stops.length; i++) {
      buckets[assignments[i]].add(i);
    }
    for (int c = 0; c < actualDays; c++) {
      if (buckets[c].isEmpty) {
        // Borrow from largest bucket.
        var donor = 0;
        for (int d = 1; d < actualDays; d++) {
          if (buckets[d].length > buckets[donor].length) donor = d;
        }
        if (buckets[donor].length > 1) {
          buckets[c].add(buckets[donor].removeLast());
        }
      }
    }

    // Sort days so the cluster closest to the hotel starts on Day 1.
    final indexedBuckets = <({List<int> idxs, double distFromOrigin})>[];
    for (final bucket in buckets) {
      if (bucket.isEmpty) continue;
      final avgLat =
          bucket.fold<double>(0, (s, i) => s + coords[i].lat) / bucket.length;
      final avgLng =
          bucket.fold<double>(0, (s, i) => s + coords[i].lng) / bucket.length;
      final dist = FuntaLocationService.haversineDistanceKm(
        origin.lat,
        origin.lng,
        avgLat,
        avgLng,
      );
      indexedBuckets.add((idxs: bucket, distFromOrigin: dist));
    }
    indexedBuckets.sort((a, b) => a.distFromOrigin.compareTo(b.distFromOrigin));

    final result = <SmartDayCluster<T>>[];
    for (int d = 0; d < indexedBuckets.length; d++) {
      final bucket = indexedBuckets[d].idxs;
      final bucketCoords = bucket.map((i) => coords[i]).toList();
      final bucketHours = bucket.map((i) => hoursOf(stops[i])).toList();
      final localOrder = optimizeLoopIndices(
        origin: origin,
        coords: bucketCoords,
        hoursList: bucketHours,
        departureMin: departureMin,
      );

      final orderedStops = localOrder.map((k) => stops[bucket[k]]).toList();
      final orderedCoords = localOrder.map((k) => bucketCoords[k]).toList();
      final metrics = estimateLoopMetrics(
        origin: origin,
        coords: orderedCoords,
        travelMode: travelMode,
        departureMin: departureMin,
      );

      result.add(
        SmartDayCluster<T>(
          day: d + 1,
          theme: _deriveThemeForDay(
            dayIdx: d,
            areas: orderedStops.map(areaOf).toList(),
            city: city,
          ),
          stops: orderedStops,
          distKm: metrics.distKm,
          transitMin: metrics.transitMin,
        ),
      );
    }

    return result;
  }

  static String _deriveThemeForDay({
    required int dayIdx,
    required List<String> areas,
    String? city,
  }) {
    final counts = <String, int>{};
    for (final raw in areas) {
      final key = raw.toLowerCase();
      if (key.contains('central')) {
        counts['Central & Heritage'] = (counts['Central & Heritage'] ?? 0) + 1;
      } else if (key.contains('north') || key.contains('west')) {
        counts['Old Town & North Coast'] =
            (counts['Old Town & North Coast'] ?? 0) + 1;
      } else if (key.contains('south') || key.contains('east')) {
        counts['South & Culture'] = (counts['South & Culture'] ?? 0) + 1;
      }
    }
    if (counts.isNotEmpty) {
      final sorted = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return sorted.first.key;
    }
    final cityShort = (city ?? 'Jakarta').split(',').first.trim();
    return '$cityShort Day ${dayIdx + 1}';
  }

  static String formatMinutesAsTime(int totalMinutes) {
    final m = totalMinutes % (24 * 60);
    final hh = (m ~/ 60).toString().padLeft(2, '0');
    final mm = (m % 60).toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String formatDuration(int totalMinutes) {
    final safe = math.max(1, totalMinutes);
    final h = safe ~/ 60;
    final m = safe % 60;
    if (h == 0) return '${m}m';
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }
}
