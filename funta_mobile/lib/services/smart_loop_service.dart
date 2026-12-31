import 'dart:math' as math;

import '../services/location_service.dart';
import '../utils/funta_formatters.dart';
import 'destination_coordinate_registry.dart';

/// Parsed opening hours window represented in minutes since midnight.
typedef OpeningWindow = ({int openMin, int closeMin});

/// Geographic coordinate pair.
typedef GeoCoord = ({double lat, double lng});

/// Result of scheduling one stop inside a day's opening-hours-aware timeline.
class SmartScheduledStop {
  final int index;
  final String id;
  final String name;
  final int legMin;
  final int waitBeforeOpenMin;
  final int arriveMin;
  final int departMin;
  final int visitDurationMin;
  final int? openMin;
  final int? closeMin;
  final bool arrivedClosed;
  final bool closedOnDate;
  final String effectiveHours;
  final String? adjustmentNote;

  const SmartScheduledStop({
    required this.index,
    required this.id,
    required this.name,
    required this.legMin,
    required this.waitBeforeOpenMin,
    required this.arriveMin,
    required this.departMin,
    required this.visitDurationMin,
    this.openMin,
    this.closeMin,
    this.arrivedClosed = false,
    this.closedOnDate = false,
    this.effectiveHours = '',
    this.adjustmentNote,
  });

  String get timeRange =>
      '${SmartLoopService.formatMinutesAsTime(arriveMin)} – ${SmartLoopService.formatMinutesAsTime(departMin)}';
}

/// Complete day timeline guaranteeing stops are visited during opening hours
/// whenever feasible, with transparent departure/buffer/lunch adjustments.
class SmartDaySchedule {
  final int requestedDepartureMin;
  final int effectiveDepartureMin;
  final int returnLegMin;
  final int returnArriveMin;
  final List<SmartScheduledStop> stops;
  final List<String> adjustmentNotes;
  final List<String> warnings;
  final int? lunchAfterStopIndex;
  final int? lunchStartMin;
  final int lunchDurationMin;
  final String? lunchNote;

  const SmartDaySchedule({
    required this.requestedDepartureMin,
    required this.effectiveDepartureMin,
    required this.returnLegMin,
    required this.returnArriveMin,
    required this.stops,
    this.adjustmentNotes = const [],
    this.warnings = const [],
    this.lunchAfterStopIndex,
    this.lunchStartMin,
    this.lunchDurationMin = 0,
    this.lunchNote,
  });

  bool get wasDepartureAdjusted =>
      effectiveDepartureMin != requestedDepartureMin;

  String get effectiveDepartureTime =>
      SmartLoopService.formatMinutesAsTime(effectiveDepartureMin);

  String get returnTime =>
      SmartLoopService.formatMinutesAsTime(returnArriveMin);
}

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

  /// Fallback coordinates only for legacy Jakarta slug IDs before
  /// [DestinationCoordinateRegistry] finishes preloading `destinations_db.json`.
  static const Map<String, GeoCoord> _stopCoords = {
    'monas': (lat: -6.175392, lng: 106.827153),
    'istiqlal': (lat: -6.1702, lng: 106.8314),
    'cathedral': (lat: -6.1691, lng: 106.8330),
    'grand-indo': (lat: -6.1950, lng: 106.8199),
    'kota-tua': (lat: -6.1352, lng: 106.8133),
    'glodok': (lat: -6.1436, lng: 106.8124),
    'museum-macan': (lat: -6.1912, lng: 106.7686),
    'ancol': (lat: -6.1256, lng: 106.8388),
    'taman-mini': (lat: -6.3024, lng: 106.8952),
    'ragunan': (lat: -6.3125, lng: 106.8202),
    'gbk-senayan': (lat: -6.2134, lng: 106.8035),
    'pik-cove': (lat: -6.0968, lng: 106.7418),
  };

  /// Standard weekly closure days (ISO weekday: 1 = Monday .. 7 = Sunday).
  static const Map<String, ({int weekday, String label})> _closedWeekdays = {
    'monas': (weekday: DateTime.monday, label: 'Mondays (maintenance)'),
    'monas-alt': (weekday: DateTime.monday, label: 'Mondays (museum closed)'),
    'dest_jkt_01': (weekday: DateTime.monday, label: 'Mondays (maintenance)'),
    'dest_jkt_12': (weekday: DateTime.monday, label: 'Mondays (museum closed)'),
    'museum-macan': (weekday: DateTime.monday, label: 'Mondays'),
    'dest_jkt_11': (weekday: DateTime.monday, label: 'Mondays'),
    'dest_jkt_21': (weekday: DateTime.monday, label: 'Mondays'),
    'dest_jkt_22': (weekday: DateTime.monday, label: 'Mondays'),
    'ragunan': (weekday: DateTime.monday, label: 'Mondays (rest day)'),
    'dest_jkt_08': (weekday: DateTime.monday, label: 'Mondays (rest day)'),
    'dest_sby_01': (weekday: DateTime.monday, label: 'Mondays'),
    'dest_dps_04': (weekday: DateTime.monday, label: 'Mondays'),
    'dest_ygj_03': (weekday: DateTime.monday, label: 'Mondays (heritage cleaning)'),
  };

  /// Extended or adjusted weekend (Saturday & Sunday) opening hours.
  static const Map<String, String> _weekendHours = {
    'monas': '08:00 – 17:00',
    'dest_jkt_01': '08:00 – 17:00',
    'kota-tua': '08:00 – 22:00',
    'dest_jkt_02': '08:00 – 22:00',
    'ancol': '06:00 – 22:00',
    'dest_jkt_03': '06:00 – 22:00',
    'taman-mini': '07:00 – 18:00',
    'tmii': '07:00 – 18:00',
    'dest_jkt_04': '07:00 – 18:00',
    'ragunan': '06:00 – 17:00',
    'dest_jkt_08': '06:00 – 17:00',
    'museum-macan': '10:00 – 19:00',
    'dest_jkt_11': '10:00 – 19:00',
    'pik-cove': '08:00 – 23:00',
    'dest_jkt_10': '08:00 – 23:00',
  };

  static const Map<String, String> _stopCategories = {
    'monas': 'Culture',
    'monas-alt': 'Culture',
    'istiqlal': 'Culture',
    'istiqlal-alt': 'Nature',
    'cathedral': 'Culture',
    'grand-indo': 'Shopping',
    'grand-indo-alt': 'Nightlife',
    'kota-tua': 'Culture',
    'kota-tua-alt': 'Food',
    'glodok': 'Food',
    'glodok-alt': 'Culture',
    'museum-macan': 'Culture',
    'ancol': 'Nature',
    'ancol-alt': 'Entertainment',
    'taman-mini': 'Culture',
    'tmii': 'Culture',
    'tmii-alt': 'Nature',
    'ragunan': 'Nature',
    'gbk-senayan': 'Nature',
    'pik-cove': 'Food',
    'scbd': 'Nightlife',
    'scbd-alt': 'Shopping',
    'kuliner-blok-m': 'Food',
    'scbd-ashta': 'Nightlife',
    'tebet-eco': 'Nature',
    'setu-babakan': 'Culture',
    'sea-world': 'Family',
    'pik2': 'Nature',
    'museum-nasional': 'Culture',
    'museum-bi': 'Culture',
    'museum-fatahillah': 'Culture',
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

  /// Common non-hotel drop-off hubs (stations, airports, harbours) per city.
  static const Map<String, List<({String label, GeoCoord coord})>>
      _cityEndpointPresets = {
    'jakarta': [
      (label: 'Gambir Station', coord: (lat: -6.1767, lng: 106.8306)),
      (label: 'Halim Whoosh HSR', coord: (lat: -6.2456, lng: 106.8891)),
      (
        label: 'Soekarno-Hatta Airport (CGK)',
        coord: (lat: -6.1256, lng: 106.6559),
      ),
    ],
    'yogyakarta': [
      (label: 'Tugu Yogyakarta Station', coord: (lat: -7.7892, lng: 110.3635)),
      (label: 'Adisutjipto / Lempuyangan', coord: (lat: -7.7903, lng: 110.3755)),
      (label: 'YIA Airport (Kulon Progo)', coord: (lat: -7.9007, lng: 110.0544)),
    ],
    'bandung': [
      (label: 'Bandung Station', coord: (lat: -6.9142, lng: 107.6025)),
      (label: 'Padalarang Whoosh HSR', coord: (lat: -6.8434, lng: 107.4976)),
      (label: 'Pasteur Toll Gate', coord: (lat: -6.8936, lng: 107.5858)),
    ],
    'surabaya': [
      (label: 'Surabaya Gubeng Station', coord: (lat: -7.2654, lng: 112.7521)),
      (label: 'Pasar Turi Station', coord: (lat: -7.2484, lng: 112.7314)),
      (label: 'Juanda Airport (SUB)', coord: (lat: -7.3798, lng: 112.7869)),
    ],
    'denpasar': [
      (label: 'Ngurah Rai Airport (DPS)', coord: (lat: -8.7467, lng: 115.1668)),
      (label: 'Sanur Harbour', coord: (lat: -8.6738, lng: 115.2633)),
      (label: 'Ubung / Mengwi Hub', coord: (lat: -8.6345, lng: 115.1973)),
    ],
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

  /// Returns the default center coordinate for a given city name.
  static GeoCoord centerCoordForCity(String city) {
    final cityKey = city.split(',').first.trim().toLowerCase();
    return _cityCoords[cityKey] ?? _cityCoords['jakarta']!;
  }

  /// Returns a verified hero/banner asset matching the active city.
  static String heroImageForCity(
    String? city, {
    String jakartaFallback = 'assets/images/hotel_thamrin_skyline_jakarta.jpg',
  }) {
    final key = (city ?? '').split(',').first.trim().toLowerCase();
    if (key.contains('yogyakarta') || key.contains('jogja')) {
      return 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg';
    }
    if (key.contains('bandung')) {
      return 'assets/images/dest_kawah_putih_bandung_1797695997922.jpg';
    }
    if (key.contains('surabaya')) {
      return 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg';
    }
    if (key.contains('denpasar') || key.contains('bali')) {
      return 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg';
    }
    return jakartaFallback;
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

  /// Fallback entry ticket fees in IDR for legacy non-catalog slug IDs.
  /// Canonical `dest_*` ticket prices live in [DestinationCoordinateRegistry]
  /// (backed by `destinations_db.json` and API responses).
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
  };

  /// Returns exact real-world coordinates from [DestinationCoordinateRegistry]
  /// (backed by `destinations_db.json` and API responses), with legacy fallback.
  static GeoCoord? exactCoordForId(String id) {
    final norm = id.trim().toLowerCase();
    return DestinationCoordinateRegistry.lookup(norm) ?? _stopCoords[norm];
  }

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
  static String formatRupiah(int amount) =>
      FuntaFormatters.formatRupiah(amount);

  /// Resolves entry ticket fee in IDR for a destination stop ID.
  static int ticketPriceIdrForStop(
    String id, {
    String? fallbackFeeText,
  }) {
    final key = id.trim().toLowerCase();
    final registered = DestinationCoordinateRegistry.lookupTicketPriceIdr(key);
    if (registered != null) {
      return registered;
    }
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

  static final Map<String, GeoCoord> _customOriginCoords = {};
  static GeoCoord? _activePlanOriginCoord;

  static String _originRegistryKey(String hotel, String city) {
    final normCity = city.split(',').first.trim().toLowerCase();
    final normHotel = hotel.trim().toLowerCase();
    return '$normCity::$normHotel';
  }

  /// Registers exact starting coordinates detected or selected during Plan Your Trip
  /// so downstream screens reuse them without re-detecting GPS.
  static void registerOriginCoords(
    String hotel,
    String city, {
    required double lat,
    required double lng,
  }) {
    final key = _originRegistryKey(hotel, city);
    final coord = (lat: lat, lng: lng);
    _customOriginCoords[key] = coord;
    _activePlanOriginCoord = coord;
  }

  /// Looks up previously registered coordinates for [hotel]/[city], if any.
  static GeoCoord? lookupRegisteredOriginCoords(String hotel, String city) {
    return _customOriginCoords[_originRegistryKey(hotel, city)];
  }

  /// Returns the most recently selected/detected starting coordinates from Plan Your Trip.
  static GeoCoord? get activePlanOriginCoord => _activePlanOriginCoord;

  /// Resolves real-world coordinates for the starting hotel/stay.
  /// Checks coordinates registered from Plan Your Trip first so downstream screens
  /// never need to re-detect GPS.
  static GeoCoord resolveOriginCoords(String hotel, String city) {
    final registered = lookupRegisteredOriginCoords(hotel, city);
    if (registered != null) {
      return registered;
    }
    final lowerHotel = hotel.toLowerCase();
    for (final entry in _hotelCoords.entries) {
      if (lowerHotel.contains(entry.key)) {
        return entry.value;
      }
    }
    final cityKey = city.split(',').first.trim().toLowerCase();
    return _cityCoords[cityKey] ?? _cityCoords['jakarta']!;
  }

  /// Returns preset non-hotel endpoint drop-off options for [city].
  static List<({String label, GeoCoord coord})> cityEndpointPresets(String city) {
    final cityKey = city.split(',').first.trim().toLowerCase();
    if (cityKey.contains('yogyakarta') || cityKey.contains('jogja')) {
      return _cityEndpointPresets['yogyakarta']!;
    }
    if (cityKey.contains('bandung')) {
      return _cityEndpointPresets['bandung']!;
    }
    if (cityKey.contains('surabaya')) {
      return _cityEndpointPresets['surabaya']!;
    }
    if (cityKey.contains('denpasar') || cityKey.contains('bali')) {
      return _cityEndpointPresets['denpasar']!;
    }
    return _cityEndpointPresets['jakarta']!;
  }

  /// Resolves endpoint coordinates when [endLocation] differs from the hotel.
  /// Returns [fallbackOrigin] (or `resolveOriginCoords(hotel, city)`) when null/empty.
  static GeoCoord resolveEndpointCoords({
    required String? endLocation,
    required String hotel,
    required String city,
  }) {
    final raw = (endLocation ?? '').trim();
    if (raw.isEmpty) {
      return resolveOriginCoords(hotel, city);
    }
    final lower = raw.toLowerCase();
    for (final preset in cityEndpointPresets(city)) {
      if (lower == preset.label.toLowerCase() ||
          lower.contains(preset.label.toLowerCase()) ||
          preset.label.toLowerCase().contains(lower)) {
        return preset.coord;
      }
    }
    for (final entry in _hotelCoords.entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }
    for (final item in DestinationCoordinateRegistry.lookupCityItems(city)) {
      if (item.name.toLowerCase().contains(lower)) {
        return (lat: item.lat, lng: item.lng);
      }
    }
    return resolveOriginCoords(hotel, city);
  }

  /// Resolves coordinates for a destination stop by ID, with area fallback.
  static GeoCoord resolveStopCoords(
    String id, {
    String? area,
    String? city,
  }) {
    final exact = exactCoordForId(id);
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

  /// Parses opening hours strings like `"08:00–16:00"`, `"06:00 - 22:00 WIB"`,
  /// `"Open 24 Hours"`, or overnight windows like `"17:00–01:00"`.
  static OpeningWindow? parseHours(String raw) {
    final normalized = raw
        .replaceAll(RegExp(r'\b(WIB|WITA|WIT)\b', caseSensitive: false), '')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll(RegExp(r'\s+to\s+', caseSensitive: false), '-')
        .trim();
    if (normalized.isEmpty) return null;
    if (normalized.toLowerCase().contains('24h') ||
        normalized.toLowerCase().contains('24 hour')) {
      return (openMin: 0, closeMin: 24 * 60);
    }
    final parts = normalized.split('-');
    if (parts.length != 2) return null;
    final openMin = parseTimeMinutes(parts[0]);
    final closeMin = parseTimeMinutes(parts[1]);
    if (openMin == null || closeMin == null) return null;
    final adjustedClose = closeMin <= openMin ? closeMin + 24 * 60 : closeMin;
    return (openMin: openMin, closeMin: adjustedClose);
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

  static ({int weekday, String label})? _resolveClosedRule(
    String id, {
    String? name,
  }) {
    final key = id.trim().toLowerCase();
    final direct = _closedWeekdays[key];
    if (direct != null) return direct;
    final lowerName = (name ?? '').trim().toLowerCase();
    if (lowerName.contains('monas') || lowerName.contains('national monument')) {
      return (weekday: DateTime.monday, label: 'Mondays (maintenance)');
    }
    if (lowerName.contains('ragunan')) {
      return (weekday: DateTime.monday, label: 'Mondays (rest day)');
    }
    if (lowerName.contains('museum') || lowerName.contains('gallery')) {
      return (weekday: DateTime.monday, label: 'Mondays (museum closed)');
    }
    return null;
  }

  static bool isClosedOnWeekday(
    String id, {
    int? weekday,
    String? name,
  }) {
    if (weekday == null || weekday < 1 || weekday > 7) return false;
    final rule = _resolveClosedRule(id, name: name);
    return rule != null && rule.weekday == weekday;
  }

  static String? closedRuleLabel(String id, {String? name}) =>
      _resolveClosedRule(id, name: name)?.label;

  static String weekdayShortLabel(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'Mon',
      DateTime.tuesday => 'Tue',
      DateTime.wednesday => 'Wed',
      DateTime.thursday => 'Thu',
      DateTime.friday => 'Fri',
      DateTime.saturday => 'Sat',
      DateTime.sunday => 'Sun',
      _ => 'Day',
    };
  }

  static String resolveEffectiveHours(
    String id,
    String baseHours, {
    int? weekday,
    String? name,
  }) {
    final normalized = normalizeHoursLabel(baseHours);
    if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
      final key = id.trim().toLowerCase();
      if (_weekendHours.containsKey(key)) {
        return _weekendHours[key]!;
      }
      final lower = (name ?? '').toLowerCase();
      if (lower.contains('monas')) return _weekendHours['monas']!;
      if (lower.contains('ragunan')) return _weekendHours['ragunan']!;
      if (lower.contains('taman mini') || lower.contains('tmii')) {
        return _weekendHours['tmii']!;
      }
      if (lower.contains('ancol')) return _weekendHours['ancol']!;
      if (lower.contains('macan')) return _weekendHours['museum-macan']!;
    }
    return normalized;
  }

  static String inferCategoryForStop(
    String id, {
    String? name,
    String? explicitCategory,
  }) {
    if (explicitCategory != null && explicitCategory.trim().isNotEmpty) {
      return explicitCategory.trim();
    }
    final key = id.trim().toLowerCase();
    final registered = DestinationCoordinateRegistry.lookupCategory(key);
    if (registered != null) return registered;
    if (_stopCategories.containsKey(key)) return _stopCategories[key]!;
    final lower = (name ?? '').toLowerCase();
    if (lower.contains('kuliner') ||
        lower.contains('food') ||
        lower.contains('glodok') ||
        lower.contains('cove') ||
        lower.contains('market')) {
      return 'Food';
    }
    if (lower.contains('scbd') ||
        lower.contains('night') ||
        lower.contains('rooftop')) {
      return 'Nightlife';
    }
    if (lower.contains('mall') ||
        lower.contains('plaza') ||
        lower.contains('grand indonesia')) {
      return 'Shopping';
    }
    if (lower.contains('park') ||
        lower.contains('zoo') ||
        lower.contains('ragunan') ||
        lower.contains('beach') ||
        lower.contains('pantai') ||
        lower.contains('crater') ||
        lower.contains('kawah')) {
      return 'Nature';
    }
    if (lower.contains('spa') || lower.contains('wellness')) {
      return 'Wellness';
    }
    if (lower.contains('ancol') || lower.contains('dufan')) {
      return 'Entertainment';
    }
    return 'Culture';
  }

  /// Soft penalty encouraging natural daily flow:
  /// outdoor/parks in cool morning, indoor malls/museums midday, food/nightlife later.
  static int timeOfDayAffinityPenalty({
    required String id,
    required int arriveMin,
    String? name,
    String? category,
  }) {
    final cat = inferCategoryForStop(
      id,
      name: name,
      explicitCategory: category,
    ).toLowerCase();
    final lowerName = (name ?? '').toLowerCase();
    final isWaterfrontSunset = id.contains('ancol') ||
        id.contains('pik') ||
        lowerName.contains('sunset') ||
        lowerName.contains('cove');

    if (cat == 'nightlife' || cat == 'food' || isWaterfrontSunset) {
      if (arriveMin < 11 * 60 + 30) return 24;
      if (arriveMin < 15 * 60) return 9;
      return 0;
    }
    if (cat == 'nature' || id.contains('monas') || id.contains('tmii') || id.contains('taman-mini')) {
      if (arriveMin >= 15 * 60) return 10;
      if (arriveMin >= 11 * 60 + 30) return 16;
      return 0;
    }
    if (cat == 'shopping' || cat == 'wellness' || cat == 'entertainment') {
      if (arriveMin < 10 * 60) return 8;
      return 0;
    }
    return 0;
  }

  /// Checks if any selected stop has a standard weekly closure matching [weekday].
  static List<String> computeClosedDayWarnings({
    required List<({String id, String name})> stops,
    int? weekday,
  }) {
    if (weekday == null || weekday < 1 || weekday > 7) return const [];
    final warnings = <String>[];
    for (final stop in stops) {
      final rule = _resolveClosedRule(stop.id, name: stop.name);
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

  static int paceMaxMinutes(String? pace) {
    final lower = (pace ?? 'balanced').trim().toLowerCase();
    return switch (lower) {
      final p when p.contains('relax') => 6 * 60,
      final p when p.contains('pack') || p.contains('fast') => 10 * 60,
      _ => 8 * 60,
    };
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

  static int _estimateLegMinutes({
    required GeoCoord from,
    required GeoCoord to,
    required int clockMin,
    required String travelMode,
  }) {
    final legKm = FuntaLocationService.haversineDistanceKm(
          from.lat,
          from.lng,
          to.lat,
          to.lng,
        ) *
        _roadFactor;
    final speed = speedKmhForMode(travelMode);
    final traffic = estimateTrafficForMinute(clockMin, travelMode);
    return math.max(5, ((legKm / speed) * 60 * traffic.multiplier).round());
  }

  static ({
    int closedCount,
    int overrunCount,
    int closeOverrunMin,
    int totalWaitMin,
    int preOpenCount,
    int affinityPenalty,
    double totalDistKm,
  }) _evaluateLoopOrder({
    required GeoCoord origin,
    GeoCoord? endOrigin,
    required List<GeoCoord> coords,
    required List<int> order,
    List<String>? hoursList,
    List<int>? durationsMin,
    List<String>? stopIds,
    List<String>? names,
    List<String>? categories,
    int? tripWeekday,
    required String travelMode,
    required int departureMin,
    bool includeLunchBreak = true,
    int lunchBreakDurationMin = 45,
  }) {
    final targetEnd = endOrigin ?? origin;
    var curr = origin;
    var clockMin = departureMin;
    var closedCount = 0;
    var overrunCount = 0;
    var closeOverrunMin = 0;
    var totalWaitMin = 0;
    var preOpenCount = 0;
    var affinityPenalty = 0;
    var totalDistKm = 0.0;
    var lunchInserted = false;

    for (int pos = 0; pos < order.length; pos++) {
      final idx = order[pos];
      final pt = coords[idx];
      final directKm = FuntaLocationService.haversineDistanceKm(
        curr.lat,
        curr.lng,
        pt.lat,
        pt.lng,
      );
      totalDistKm += directKm;
      final legMin = _estimateLegMinutes(
        from: curr,
        to: pt,
        clockMin: clockMin,
        travelMode: travelMode,
      );
      final rawArrive = clockMin + legMin;
      final stay = (durationsMin != null && idx < durationsMin.length)
          ? durationsMin[idx].clamp(15, 360)
          : 75;
      final stopId =
          (stopIds != null && idx < stopIds.length) ? stopIds[idx] : 'stop_$idx';
      final stopName =
          (names != null && idx < names.length) ? names[idx] : null;
      final stopCat = (categories != null && idx < categories.length)
          ? categories[idx]
          : null;

      var arrive = rawArrive;
      if (isClosedOnWeekday(stopId, weekday: tripWeekday, name: stopName)) {
        closedCount += 1;
      }
      if (hoursList != null && idx < hoursList.length) {
        final effectiveHours = resolveEffectiveHours(
          stopId,
          hoursList[idx],
          weekday: tripWeekday,
          name: stopName,
        );
        final win = parseHours(effectiveHours);
        if (win != null) {
          if (rawArrive < win.openMin) {
            final wait = win.openMin - rawArrive;
            preOpenCount += 1;
            totalWaitMin += wait;
            arrive = win.openMin;
          }
          final depart = arrive + stay;
          if (arrive >= win.closeMin) {
            closedCount += 1;
            closeOverrunMin += (depart - win.closeMin);
          } else if (depart > win.closeMin) {
            overrunCount += 1;
            closeOverrunMin += (depart - win.closeMin);
          }
        }
      }
      affinityPenalty += timeOfDayAffinityPenalty(
        id: stopId,
        arriveMin: arrive,
        name: stopName,
        category: stopCat,
      );
      var departClock = arrive + stay;

      // Mirror schedule lunch-break insertion inside loop optimization so
      // afternoon arrival & closing checks stay synced with final timeline.
      if (includeLunchBreak &&
          !lunchInserted &&
          lunchBreakDurationMin > 0 &&
          pos < order.length - 1 &&
          departClock >= 11 * 60 + 30 &&
          departClock <= 14 * 60 + 15) {
        final nextIdx = order[pos + 1];
        final nextId = (stopIds != null && nextIdx < stopIds.length)
            ? stopIds[nextIdx]
            : 'stop_$nextIdx';
        final nextName =
            (names != null && nextIdx < names.length) ? names[nextIdx] : null;
        OpeningWindow? nextWin;
        if (hoursList != null && nextIdx < hoursList.length) {
          final nextHours = resolveEffectiveHours(
            nextId,
            hoursList[nextIdx],
            weekday: tripWeekday,
            name: nextName,
          );
          nextWin = parseHours(nextHours);
        }
        final nextLeg = _estimateLegMinutes(
          from: pt,
          to: coords[nextIdx],
          clockMin: departClock + lunchBreakDurationMin,
          travelMode: travelMode,
        );
        final nextArrive = departClock + lunchBreakDurationMin + nextLeg;
        if (nextWin == null || nextArrive + 45 <= nextWin.closeMin) {
          lunchInserted = true;
          departClock += lunchBreakDurationMin;
        }
      }

      clockMin = departClock;
      curr = pt;
    }

    if (order.isNotEmpty) {
      totalDistKm += FuntaLocationService.haversineDistanceKm(
        curr.lat,
        curr.lng,
        targetEnd.lat,
        targetEnd.lng,
      );
    }

    return (
      closedCount: closedCount,
      overrunCount: overrunCount,
      closeOverrunMin: closeOverrunMin,
      totalWaitMin: totalWaitMin,
      preOpenCount: preOpenCount,
      affinityPenalty: affinityPenalty,
      totalDistKm: totalDistKm,
    );
  }

  /// Runs opening-hours-aware loop optimization (greedy seeding + 2-opt &
  /// relocation refinement preserving lunch break, pinned start/end stops,
  /// opening/closing time windows, and time-of-day category affinity).
  static List<int> optimizeLoopIndices({
    required GeoCoord origin,
    GeoCoord? endOrigin,
    required List<GeoCoord> coords,
    List<String>? hoursList,
    int? departureMin,
    String travelMode = 'transit',
    List<int>? durationsMin,
    List<String>? stopIds,
    List<String>? names,
    List<String>? categories,
    int? tripWeekday,
    bool includeLunchBreak = true,
    int lunchBreakDurationMin = 45,
    int? pinnedStartIndex,
    int? pinnedEndIndex,
  }) {
    final n = coords.length;
    if (n <= 1) return List<int>.generate(n, (i) => i);

    final validPinStart =
        (pinnedStartIndex != null && pinnedStartIndex >= 0 && pinnedStartIndex < n)
            ? pinnedStartIndex
            : null;
    final validPinEnd = (pinnedEndIndex != null &&
            pinnedEndIndex >= 0 &&
            pinnedEndIndex < n &&
            pinnedEndIndex != validPinStart)
        ? pinnedEndIndex
        : null;

    final mode = normalizeTravelMode(travelMode);
    final startMin = departureMin ?? (8 * 60);
    final targetEnd = endOrigin ?? origin;

    bool respectsPins(List<int> order) {
      if (validPinStart != null && order.first != validPinStart) return false;
      if (validPinEnd != null && order.last != validPinEnd) return false;
      return true;
    }

    double orderCost(List<int> order) {
      final m = _evaluateLoopOrder(
        origin: origin,
        endOrigin: targetEnd,
        coords: coords,
        order: order,
        hoursList: hoursList,
        durationsMin: durationsMin,
        stopIds: stopIds,
        names: names,
        categories: categories,
        tripWeekday: tripWeekday,
        travelMode: mode,
        departureMin: startMin,
        includeLunchBreak: includeLunchBreak,
        lunchBreakDurationMin: lunchBreakDurationMin,
      );
      return m.closedCount * 100000.0 +
          m.overrunCount * 10000.0 +
          m.closeOverrunMin * 50.0 +
          m.totalWaitMin * 12.0 +
          m.preOpenCount * 60.0 +
          m.affinityPenalty * 0.45 +
          m.totalDistKm;
    }

    // 1) Greedy construction considering pins, lunch break, opening times, & affinity.
    final remaining = List<int>.generate(n, (i) => i);
    final route = <int>[];
    var curr = origin;
    var clockMin = startMin;
    var greedyLunchDone = false;

    int advanceStop(int chosenIdx, {required bool hasMoreStops}) {
      final legMin = _estimateLegMinutes(
        from: curr,
        to: coords[chosenIdx],
        clockMin: clockMin,
        travelMode: mode,
      );
      final stay = (durationsMin != null && chosenIdx < durationsMin.length)
          ? durationsMin[chosenIdx].clamp(15, 360)
          : 75;
      var arrive = clockMin + legMin;
      final chosenId = (stopIds != null && chosenIdx < stopIds.length)
          ? stopIds[chosenIdx]
          : 'stop_$chosenIdx';
      final chosenName =
          (names != null && chosenIdx < names.length) ? names[chosenIdx] : null;
      if (hoursList != null && chosenIdx < hoursList.length) {
        final effectiveHours = resolveEffectiveHours(
          chosenId,
          hoursList[chosenIdx],
          weekday: tripWeekday,
          name: chosenName,
        );
        final win = parseHours(effectiveHours);
        if (win != null && arrive < win.openMin) {
          arrive = win.openMin;
        }
      }
      var nextClock = arrive + stay;
      if (includeLunchBreak &&
          !greedyLunchDone &&
          lunchBreakDurationMin > 0 &&
          hasMoreStops &&
          nextClock >= 11 * 60 + 30 &&
          nextClock <= 14 * 60 + 15) {
        greedyLunchDone = true;
        nextClock += lunchBreakDurationMin;
      }
      curr = coords[chosenIdx];
      return nextClock;
    }

    if (validPinStart != null) {
      remaining.remove(validPinStart);
      route.add(validPinStart);
      clockMin = advanceStop(validPinStart, hasMoreStops: remaining.isNotEmpty);
    }
    if (validPinEnd != null) {
      remaining.remove(validPinEnd);
    }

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
        final legMin = _estimateLegMinutes(
          from: curr,
          to: coords[idx],
          clockMin: clockMin,
          travelMode: mode,
        );
        final stay = (durationsMin != null && idx < durationsMin.length)
            ? durationsMin[idx].clamp(15, 360)
            : 75;
        final rawArrive = clockMin + legMin;
        final stopId = (stopIds != null && idx < stopIds.length)
            ? stopIds[idx]
            : 'stop_$idx';
        final stopName =
            (names != null && idx < names.length) ? names[idx] : null;
        final stopCat = (categories != null && idx < categories.length)
            ? categories[idx]
            : null;

        var penalty = 0.0;
        var effArrive = rawArrive;
        if (hoursList != null && idx < hoursList.length) {
          final effectiveHours = resolveEffectiveHours(
            stopId,
            hoursList[idx],
            weekday: tripWeekday,
            name: stopName,
          );
          final win = parseHours(effectiveHours);
          if (win != null) {
            if (rawArrive < win.openMin) {
              final waitMin = win.openMin - rawArrive;
              penalty += 8.0 + waitMin * 0.6;
            }
            effArrive = math.max(rawArrive, win.openMin);
            final estDepart = effArrive + stay;
            if (effArrive >= win.closeMin) {
              penalty += 5000.0 + (effArrive - win.closeMin) * 2.0;
            } else if (estDepart > win.closeMin) {
              penalty += 800.0 + (estDepart - win.closeMin) * 1.5;
            } else {
              final slack = win.closeMin - estDepart;
              if (slack <= 120) {
                penalty -= 2.5;
              } else if (win.closeMin <= 16 * 60 + 30) {
                penalty -= 1.4;
              }
            }
          }
        }
        penalty += timeOfDayAffinityPenalty(
              id: stopId,
              arriveMin: effArrive,
              name: stopName,
              category: stopCat,
            ) *
            0.35;
        // Favor stops closer to targetEnd when approaching the end of the sequence.
        final endBias = remaining.length == 1 && validPinEnd == null
            ? FuntaLocationService.haversineDistanceKm(
                  coords[idx].lat,
                  coords[idx].lng,
                  targetEnd.lat,
                  targetEnd.lng,
                ) *
                0.25
            : 0.0;
        final score = d + penalty + endBias;
        if (score < bestScore) {
          bestScore = score;
          bestPos = i;
        }
      }
      final chosen = remaining.removeAt(bestPos);
      route.add(chosen);
      clockMin = advanceStop(
        chosen,
        hasMoreStops: remaining.isNotEmpty || validPinEnd != null,
      );
    }

    if (validPinEnd != null) {
      route.add(validPinEnd);
    }

    // 2) Pin-preserving, window-preserving 2-opt + relocation refinement.
    final startEditable = validPinStart != null ? 1 : 0;
    final endEditable = validPinEnd != null ? route.length - 2 : route.length - 1;
    if (endEditable - startEditable >= 1) {
      var bestCost = orderCost(route);
      var improved = true;
      var passes = 0;
      while (improved && passes < 8) {
        improved = false;
        passes++;

        if (endEditable - startEditable >= 2) {
          for (int i = startEditable; i < endEditable; i++) {
            for (int k = i + 1; k <= endEditable; k++) {
              final candidate = <int>[
                ...route.sublist(0, i),
                ...route.sublist(i, k + 1).reversed,
                ...route.sublist(k + 1),
              ];
              if (!respectsPins(candidate)) continue;
              final candCost = orderCost(candidate);
              if (candCost + 0.05 < bestCost) {
                route
                  ..clear()
                  ..addAll(candidate);
                bestCost = candCost;
                improved = true;
              }
            }
          }
        }

        for (int i = startEditable; i <= endEditable; i++) {
          for (int j = startEditable; j <= endEditable; j++) {
            if (i == j) continue;
            final candidate = List<int>.of(route);
            final item = candidate.removeAt(i);
            candidate.insert(j, item);
            if (!respectsPins(candidate)) continue;
            final candCost = orderCost(candidate);
            if (candCost + 0.05 < bestCost) {
              route
                ..clear()
                ..addAll(candidate);
              bestCost = candCost;
              improved = true;
            }
          }
        }
      }
    }

    return route;
  }

  /// Synchronously estimates loop distance & travel time with road factor and
  /// traffic-aware speed. Supports optional point-to-point [endOrigin].
  static ({double distKm, int transitMin}) estimateLoopMetrics({
    required GeoCoord origin,
    GeoCoord? endOrigin,
    required List<GeoCoord> coords,
    required String travelMode,
    int departureMin = 9 * 60,
  }) {
    if (coords.isEmpty) return (distKm: 0.0, transitMin: 0);
    final targetEnd = endOrigin ?? origin;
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
          targetEnd.lat,
          targetEnd.lng,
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

  static SmartDaySchedule _simulateDaySchedule({
    required GeoCoord origin,
    GeoCoord? endOrigin,
    required List<
            ({
              String id,
              String name,
              GeoCoord coord,
              String hours,
              int durationMin,
            })>
        orderedStops,
    required String travelMode,
    required int requestedDepartureMin,
    required int effectiveDepartureMin,
    List<int>? legMinsOverride,
    int? tripWeekday,
    bool includeLunchBreak = true,
    int lunchBreakDurationMin = 45,
  }) {
    final mode = normalizeTravelMode(travelMode);
    final stopsOut = <SmartScheduledStop>[];
    final adjustments = <String>[];
    final warnings = <String>[];

    if (effectiveDepartureMin > requestedDepartureMin &&
        orderedStops.isNotEmpty) {
      final firstEffHours = resolveEffectiveHours(
        orderedStops.first.id,
        orderedStops.first.hours,
        weekday: tripWeekday,
        name: orderedStops.first.name,
      );
      final firstWin = parseHours(firstEffHours);
      final openTxt = firstWin != null
          ? ' when ${orderedStops.first.name} opens at ${formatMinutesAsTime(firstWin.openMin)}'
          : '';
      adjustments.add(
        'Departure adjusted ${formatMinutesAsTime(requestedDepartureMin)} → ${formatMinutesAsTime(effectiveDepartureMin)} so you arrive$openTxt',
      );
    } else if (effectiveDepartureMin < requestedDepartureMin) {
      adjustments.add(
        'Departure shifted earlier ${formatMinutesAsTime(requestedDepartureMin)} → ${formatMinutesAsTime(effectiveDepartureMin)} so you reach stops before closing',
      );
    }

    if (tripWeekday == DateTime.saturday || tripWeekday == DateTime.sunday) {
      for (final s in orderedStops) {
        final normBase = normalizeHoursLabel(s.hours);
        final eff = resolveEffectiveHours(
          s.id,
          s.hours,
          weekday: tripWeekday,
          name: s.name,
        );
        if (eff != normBase) {
          adjustments.add(
            'Weekend hours applied for ${s.name} ($eff)',
          );
          break;
        }
      }
    }

    var curr = origin;
    var clock = effectiveDepartureMin;
    int? lunchAfterIdx;
    int? lunchStartMin;
    var actualLunchMin = 0;
    String? lunchNote;

    for (int i = 0; i < orderedStops.length; i++) {
      final stop = orderedStops[i];
      final legMin = (legMinsOverride != null && i < legMinsOverride.length)
          ? legMinsOverride[i].clamp(3, 240)
          : _estimateLegMinutes(
              from: curr,
              to: stop.coord,
              clockMin: clock,
              travelMode: mode,
            );
      final rawArrive = clock + legMin;
      final effectiveHours = resolveEffectiveHours(
        stop.id,
        stop.hours,
        weekday: tripWeekday,
        name: stop.name,
      );
      final win = parseHours(effectiveHours);
      final closedToday = isClosedOnWeekday(
        stop.id,
        weekday: tripWeekday,
        name: stop.name,
      );

      var arrive = rawArrive;
      var waitMin = 0;
      var visitDur = stop.durationMin.clamp(15, 360);
      var arrivedClosed = false;
      String? stopNote;

      if (closedToday) {
        arrivedClosed = true;
        final ruleLbl = closedRuleLabel(stop.id, name: stop.name) ?? 'this day';
        warnings.add(
          '${stop.name} is typically closed on $ruleLbl — swap destination or move to another day',
        );
        stopNote = 'Closed on $ruleLbl · Swap or move day';
      } else if (win != null) {
        if (rawArrive < win.openMin) {
          waitMin = win.openMin - rawArrive;
          arrive = win.openMin;
          stopNote =
              'Opens at ${formatMinutesAsTime(win.openMin)} · ${formatDuration(waitMin)} buffer before entry';
          adjustments.add(
            'Added ${formatDuration(waitMin)} break before ${stop.name} opens at ${formatMinutesAsTime(win.openMin)}',
          );
        }

        if (arrive >= win.closeMin) {
          arrivedClosed = true;
          warnings.add(
            '${stop.name} closes at ${formatMinutesAsTime(win.closeMin)} (ETA ${formatMinutesAsTime(arrive)}) — consider starting earlier or moving to another day',
          );
        } else if (arrive + visitDur > win.closeMin) {
          final rem = win.closeMin - arrive;
          if (rem >= 30) {
            visitDur = rem;
            final closeStr = formatMinutesAsTime(win.closeMin);
            final durStr = formatDuration(visitDur);
            stopNote = stopNote == null
                ? 'Visit adjusted to $durStr to depart before $closeStr closing'
                : '$stopNote · Exit by $closeStr';
            adjustments.add(
              '${stop.name} visit tuned to $durStr so you exit before $closeStr closing',
            );
          } else {
            arrivedClosed = true;
            warnings.add(
              'Only ${rem}m left before ${stop.name} closes at ${formatMinutesAsTime(win.closeMin)} (ETA ${formatMinutesAsTime(arrive)})',
            );
          }
        }
      }

      var depart = arrive + visitDur;

      // Insert a realistic lunch break after the stop ending around midday (11:30–14:00)
      // when there are still stops remaining and it will not force the next stop past closing.
      if (includeLunchBreak &&
          lunchAfterIdx == null &&
          lunchBreakDurationMin > 0 &&
          i < orderedStops.length - 1 &&
          depart >= 11 * 60 + 30 &&
          depart <= 14 * 60 + 15) {
        final nextStop = orderedStops[i + 1];
        final nextHours = resolveEffectiveHours(
          nextStop.id,
          nextStop.hours,
          weekday: tripWeekday,
          name: nextStop.name,
        );
        final nextWin = parseHours(nextHours);
        final nextLeg = (legMinsOverride != null && i + 1 < legMinsOverride.length)
            ? legMinsOverride[i + 1].clamp(3, 240)
            : _estimateLegMinutes(
                from: stop.coord,
                to: nextStop.coord,
                clockMin: depart + lunchBreakDurationMin,
                travelMode: mode,
              );
        final nextArrive = depart + lunchBreakDurationMin + nextLeg;
        final fitsNext = nextWin == null ||
            (nextArrive + 45 <= nextWin.closeMin);
        if (fitsNext) {
          lunchAfterIdx = i;
          lunchStartMin = depart;
          actualLunchMin = lunchBreakDurationMin;
          final lunchEnd = depart + lunchBreakDurationMin;
          final shortName = stop.name.split('(').first.trim();
          lunchNote =
              'Lunch break ${formatMinutesAsTime(depart)}–${formatMinutesAsTime(lunchEnd)} near $shortName';
          adjustments.add(
            'Included ${lunchBreakDurationMin}m lunch break (${formatMinutesAsTime(depart)}–${formatMinutesAsTime(lunchEnd)}) after $shortName',
          );
          depart = lunchEnd;
        }
      }

      stopsOut.add(
        SmartScheduledStop(
          index: i,
          id: stop.id,
          name: stop.name,
          legMin: legMin,
          waitBeforeOpenMin: waitMin,
          arriveMin: arrive,
          departMin: depart - (lunchAfterIdx == i ? actualLunchMin : 0),
          visitDurationMin: visitDur,
          openMin: win?.openMin,
          closeMin: win?.closeMin,
          arrivedClosed: arrivedClosed,
          closedOnDate: closedToday,
          effectiveHours: effectiveHours,
          adjustmentNote: stopNote,
        ),
      );
      clock = depart;
      curr = stop.coord;
    }

    final targetEnd = endOrigin ?? origin;
    final returnIdx = orderedStops.length;
    final returnLegMin =
        (legMinsOverride != null && returnIdx < legMinsOverride.length)
            ? legMinsOverride[returnIdx].clamp(3, 240)
            : (orderedStops.isEmpty
                ? 0
                : _estimateLegMinutes(
                    from: curr,
                    to: targetEnd,
                    clockMin: clock,
                    travelMode: mode,
                  ));

    return SmartDaySchedule(
      requestedDepartureMin: requestedDepartureMin,
      effectiveDepartureMin: effectiveDepartureMin,
      returnLegMin: returnLegMin,
      returnArriveMin: clock + returnLegMin,
      stops: stopsOut,
      adjustmentNotes: adjustments,
      warnings: warnings,
      lunchAfterStopIndex: lunchAfterIdx,
      lunchStartMin: lunchStartMin,
      lunchDurationMin: actualLunchMin,
      lunchNote: lunchNote,
    );
  }

  /// Builds an opening-hours-aware schedule for [orderedStops]:
  /// 1. Checks weekly closed days ([tripWeekday]) and weekend hours.
  /// 2. Never lets you arrive before opening (shifts Stop 1 departure or adds
  ///    a clear pre-opening buffer mid-day).
  /// 3. Avoids arriving after closing (shifts departure earlier within reason
  ///    or trims overrun visit to exit before closing).
  /// 4. Reserves a midday lunch break when spanning lunch without breaking closing times.
  static SmartDaySchedule buildOpeningAwareSchedule({
    required GeoCoord origin,
    GeoCoord? endOrigin,
    required List<
            ({
              String id,
              String name,
              GeoCoord coord,
              String hours,
              int durationMin,
            })>
        orderedStops,
    required String travelMode,
    required int departureMin,
    List<int>? legMinsOverride,
    int? tripWeekday,
    bool includeLunchBreak = true,
    int lunchBreakDurationMin = 45,
    bool allowAutoShiftDeparture = true,
    int minEarliestDepartureMin = 7 * 60,
  }) {
    final mode = normalizeTravelMode(travelMode);
    if (orderedStops.isEmpty) {
      return SmartDaySchedule(
        requestedDepartureMin: departureMin,
        effectiveDepartureMin: departureMin,
        returnLegMin: 0,
        returnArriveMin: departureMin,
        stops: const [],
      );
    }

    var effectiveDep = departureMin;
    if (allowAutoShiftDeparture) {
      final first = orderedStops.first;
      final firstHours = resolveEffectiveHours(
        first.id,
        first.hours,
        weekday: tripWeekday,
        name: first.name,
      );
      final firstWin = parseHours(firstHours);
      if (firstWin != null) {
        final leg0 = (legMinsOverride != null && legMinsOverride.isNotEmpty)
            ? legMinsOverride.first.clamp(3, 240)
            : _estimateLegMinutes(
                from: origin,
                to: first.coord,
                clockMin: effectiveDep,
                travelMode: mode,
              );
        if (effectiveDep + leg0 < firstWin.openMin) {
          var candidate = math.max(departureMin, firstWin.openMin - leg0);
          final leg0Shifted =
              (legMinsOverride != null && legMinsOverride.isNotEmpty)
                  ? legMinsOverride.first.clamp(3, 240)
                  : _estimateLegMinutes(
                      from: origin,
                      to: first.coord,
                      clockMin: candidate,
                      travelMode: mode,
                    );
          candidate = math.max(departureMin, firstWin.openMin - leg0Shifted);
          if (candidate > effectiveDep && candidate <= firstWin.closeMin - 30) {
            effectiveDep = candidate;
          }
        }
      }

      final baseSim = _simulateDaySchedule(
        origin: origin,
        endOrigin: endOrigin,
        orderedStops: orderedStops,
        travelMode: mode,
        requestedDepartureMin: departureMin,
        effectiveDepartureMin: effectiveDep,
        legMinsOverride: legMinsOverride,
        tripWeekday: tripWeekday,
        includeLunchBreak: includeLunchBreak,
        lunchBreakDurationMin: lunchBreakDurationMin,
      );
      // Only shift earlier for time-of-day closing conflicts (not closed-day closures).
      final timeWarnCount = baseSim.stops
          .where((s) => s.arrivedClosed && !s.closedOnDate)
          .length;
      if (timeWarnCount > 0) {
        final firstLeg = (legMinsOverride != null && legMinsOverride.isNotEmpty)
            ? legMinsOverride.first.clamp(3, 240)
            : _estimateLegMinutes(
                from: origin,
                to: orderedStops.first.coord,
                clockMin: minEarliestDepartureMin,
                travelMode: mode,
              );
        final firstOpenDep = firstWin != null
            ? (firstWin.openMin - firstLeg)
            : minEarliestDepartureMin;
        final earliestAllowed = math.max(minEarliestDepartureMin, firstOpenDep);
        if (earliestAllowed < effectiveDep) {
          var bestDep = effectiveDep;
          var bestWarnCount = timeWarnCount;
          for (int cand = effectiveDep - 15; cand >= earliestAllowed; cand -= 15) {
            final sim = _simulateDaySchedule(
              origin: origin,
              endOrigin: endOrigin,
              orderedStops: orderedStops,
              travelMode: mode,
              requestedDepartureMin: departureMin,
              effectiveDepartureMin: cand,
              legMinsOverride: legMinsOverride,
              tripWeekday: tripWeekday,
              includeLunchBreak: includeLunchBreak,
              lunchBreakDurationMin: lunchBreakDurationMin,
            );
            final candWarns = sim.stops
                .where((s) => s.arrivedClosed && !s.closedOnDate)
                .length;
            if (candWarns < bestWarnCount) {
              bestWarnCount = candWarns;
              bestDep = cand;
              if (bestWarnCount == 0) break;
            }
          }
          effectiveDep = bestDep;
        }
      }
    }

    return _simulateDaySchedule(
      origin: origin,
      endOrigin: endOrigin,
      orderedStops: orderedStops,
      travelMode: mode,
      requestedDepartureMin: departureMin,
      effectiveDepartureMin: effectiveDep,
      legMinsOverride: legMinsOverride,
      tripWeekday: tripWeekday,
      includeLunchBreak: includeLunchBreak,
      lunchBreakDurationMin: lunchBreakDurationMin,
    );
  }

  /// Evaluates scheduled arrival/departure windows against each stop's opening
  /// hours and returns concise warning strings for unresolvable conflicts.
  static List<String> computeOpeningHoursWarnings({
    required GeoCoord origin,
    GeoCoord? endOrigin,
    required List<
            ({String name, GeoCoord coord, String hours, int durationMin})>
        orderedStops,
    required String travelMode,
    required int departureMin,
    int? tripWeekday,
  }) {
    final schedule = buildOpeningAwareSchedule(
      origin: origin,
      endOrigin: endOrigin,
      orderedStops: [
        for (int i = 0; i < orderedStops.length; i++)
          (
            id: 'stop_$i',
            name: orderedStops[i].name,
            coord: orderedStops[i].coord,
            hours: orderedStops[i].hours,
            durationMin: orderedStops[i].durationMin,
          ),
      ],
      travelMode: travelMode,
      departureMin: departureMin,
      tripWeekday: tripWeekday,
    );
    return schedule.warnings;
  }

  /// Automatically clusters multi-day stops into geographically tight, pace-balanced
  /// days using coordinate-based K-means clustering, load balancing, opening-hours
  /// & closed-day cross-day resolution (move + swap), and loop ordering.
  static List<SmartDayCluster<T>> clusterStopsIntoDays<T>({
    required List<T> stops,
    required int dayCount,
    required GeoCoord origin,
    GeoCoord? lastDayEndOrigin,
    required String travelMode,
    required String Function(T) idOf,
    required String Function(T) areaOf,
    required String Function(T) hoursOf,
    int Function(T)? durationOf,
    String Function(T)? nameOf,
    String Function(T)? categoryOf,
    int departureMin = 9 * 60,
    int? startWeekday,
    String? city,
    String? pace,
  }) {
    final targetDays = math.max(1, dayCount);
    if (stops.isEmpty) return const [];

    final actualDays = math.min(targetDays, stops.length);
    final coords = stops
        .map((s) => resolveStopCoords(idOf(s), area: areaOf(s), city: city))
        .toList();
    final durations = stops
        .map((s) => durationOf != null ? durationOf(s).clamp(15, 360) : 75)
        .toList();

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

    final buckets = List<List<int>>.generate(actualDays, (_) => <int>[]);
    for (int i = 0; i < stops.length; i++) {
      buckets[assignments[i]].add(i);
    }

    int bucketTotalVisitMin(List<int> bucket) =>
        bucket.fold<int>(0, (sum, i) => sum + durations[i]);

    GeoCoord bucketCenter(List<int> bucket) {
      if (bucket.isEmpty) return origin;
      final lat = bucket.fold<double>(0, (s, i) => s + coords[i].lat) /
          bucket.length;
      final lng = bucket.fold<double>(0, (s, i) => s + coords[i].lng) /
          bucket.length;
      return (lat: lat, lng: lng);
    }

    for (int c = 0; c < actualDays; c++) {
      if (buckets[c].isEmpty) {
        var donor = 0;
        for (int d = 1; d < actualDays; d++) {
          if (buckets[d].length > buckets[donor].length) donor = d;
        }
        if (buckets[donor].length > 1) {
          buckets[c].add(buckets[donor].removeLast());
        }
      }
    }

    buckets.removeWhere((b) => b.isEmpty);

    // Load-balance stop counts & visit duration across days while minimizing detour.
    final paceBudgetMin = paceMaxMinutes(pace);
    final maxIdealCount = (stops.length / buckets.length).ceil() +
        ((stops.length % buckets.length == 0) ? 0 : 1);
    if (buckets.length >= 2) {
      for (int pass = 0; pass < stops.length * 2; pass++) {
        int overloadedIdx = -1;
        int underloadedIdx = -1;
        var highestScore = -1.0;
        var lowestScore = double.infinity;

        for (int b = 0; b < buckets.length; b++) {
          final count = buckets[b].length;
          final durScore = bucketTotalVisitMin(buckets[b]) + count * 45.0;
          if ((count > maxIdealCount ||
                  bucketTotalVisitMin(buckets[b]) > paceBudgetMin - 60) &&
              count > 1 &&
              durScore > highestScore) {
            highestScore = durScore;
            overloadedIdx = b;
          }
          if (durScore < lowestScore) {
            lowestScore = durScore;
            underloadedIdx = b;
          }
        }

        if (overloadedIdx == -1 ||
            underloadedIdx == -1 ||
            overloadedIdx == underloadedIdx) {
          break;
        }
        if (buckets[overloadedIdx].length - buckets[underloadedIdx].length <= 1 &&
            bucketTotalVisitMin(buckets[overloadedIdx]) <= paceBudgetMin - 60) {
          break;
        }

        final targetCenter = bucketCenter(buckets[underloadedIdx]);
        var bestPos = 0;
        var bestMoveDist = double.infinity;
        for (int pos = 0; pos < buckets[overloadedIdx].length; pos++) {
          final stopIdx = buckets[overloadedIdx][pos];
          final dist = FuntaLocationService.haversineDistanceKm(
            coords[stopIdx].lat,
            coords[stopIdx].lng,
            targetCenter.lat,
            targetCenter.lng,
          );
          if (dist < bestMoveDist) {
            bestMoveDist = dist;
            bestPos = pos;
          }
        }
        final moved = buckets[overloadedIdx].removeAt(bestPos);
        buckets[underloadedIdx].add(moved);
      }
    }

    // Sort clusters closest-to-origin first so dayIdx -> weekday mapping matches final Day 1..N.
    buckets.sort((a, b) {
      final centA = bucketCenter(a);
      final centB = bucketCenter(b);
      final dA = FuntaLocationService.haversineDistanceKm(
          origin.lat, origin.lng, centA.lat, centA.lng);
      final dB = FuntaLocationService.haversineDistanceKm(
          origin.lat, origin.lng, centB.lat, centB.lng);
      return dA.compareTo(dB);
    });

    int? weekdayForDay(int d) =>
        startWeekday == null ? null : (((startWeekday - 1 + d) % 7) + 1);

    GeoCoord? endOriginForDay(int d) =>
        (d == buckets.length - 1) ? lastDayEndOrigin : null;

    // Cross-day feasibility pass: resolve closing-hour & weekly closed-day conflicts
    // via BOTH 1-way moves (to a lighter open day) AND 1-to-1 swaps.
    int bucketConflictCount(List<int> idxs, int dayIdx) {
      if (idxs.isEmpty) return 0;
      final wd = weekdayForDay(dayIdx);
      final bCoords = idxs.map((i) => coords[i]).toList();
      final bHours = idxs.map((i) => hoursOf(stops[i])).toList();
      final bDurs = idxs.map((i) => durations[i]).toList();
      final bIds = idxs.map((i) => idOf(stops[i])).toList();
      final bNames = idxs
          .map((i) => nameOf != null ? nameOf(stops[i]) : idOf(stops[i]))
          .toList();
      final bCats = categoryOf != null
          ? idxs.map((i) => categoryOf(stops[i])).toList()
          : null;
      final dayEnd = endOriginForDay(dayIdx);
      final order = optimizeLoopIndices(
        origin: origin,
        endOrigin: dayEnd,
        coords: bCoords,
        hoursList: bHours,
        durationsMin: bDurs,
        stopIds: bIds,
        names: bNames,
        categories: bCats,
        tripWeekday: wd,
        travelMode: travelMode,
        departureMin: departureMin,
      );
      final sched = buildOpeningAwareSchedule(
        origin: origin,
        endOrigin: dayEnd,
        orderedStops: [
          for (final k in order)
            (
              id: bIds[k],
              name: bNames[k],
              coord: bCoords[k],
              hours: bHours[k],
              durationMin: bDurs[k],
            ),
        ],
        travelMode: travelMode,
        departureMin: departureMin,
        tripWeekday: wd,
      );
      return sched.warnings.length;
    }

    if (buckets.length >= 2) {
      for (int a = 0; a < buckets.length; a++) {
        var aWarn = bucketConflictCount(buckets[a], a);
        if (aWarn == 0) continue;

        // First try moving a conflicting stop when Day A has > 1 stop and Day B is lighter.
        var resolvedByMove = false;
        if (buckets[a].length > 1) {
          for (int b = 0; b < buckets.length && !resolvedByMove; b++) {
            if (a == b || buckets[b].length >= maxIdealCount) continue;
            final bWarn = bucketConflictCount(buckets[b], b);
            for (int ia = 0; ia < buckets[a].length; ia++) {
              final candA = List<int>.of(buckets[a]);
              final movedStop = candA.removeAt(ia);
              final candB = List<int>.of(buckets[b])..add(movedStop);
              final newWarn =
                  bucketConflictCount(candA, a) + bucketConflictCount(candB, b);
              if (newWarn < aWarn + bWarn) {
                buckets[a] = candA;
                buckets[b] = candB;
                aWarn = bucketConflictCount(buckets[a], a);
                resolvedByMove = true;
                break;
              }
            }
          }
        }

        // Fallback: try 1-to-1 swap across days.
        for (int b = 0; b < buckets.length && aWarn > 0; b++) {
          if (a == b) continue;
          var bWarn = bucketConflictCount(buckets[b], b);
          var swapped = false;
          for (int ia = 0; ia < buckets[a].length && !swapped; ia++) {
            for (int ib = 0; ib < buckets[b].length && !swapped; ib++) {
              final candA = List<int>.of(buckets[a]);
              final candB = List<int>.of(buckets[b]);
              final tmp = candA[ia];
              candA[ia] = candB[ib];
              candB[ib] = tmp;
              final newWarn =
                  bucketConflictCount(candA, a) + bucketConflictCount(candB, b);
              if (newWarn < aWarn + bWarn) {
                buckets[a] = candA;
                buckets[b] = candB;
                aWarn = bucketConflictCount(buckets[a], a);
                bWarn = bucketConflictCount(buckets[b], b);
                swapped = true;
              }
            }
          }
        }
      }
    }

    final result = <SmartDayCluster<T>>[];
    for (int d = 0; d < buckets.length; d++) {
      final wd = weekdayForDay(d);
      final dayEnd = endOriginForDay(d);
      final bucket = buckets[d];
      final bucketCoords = bucket.map((i) => coords[i]).toList();
      final bucketHours = bucket.map((i) => hoursOf(stops[i])).toList();
      final bucketDurations = bucket.map((i) => durations[i]).toList();
      final bucketIds = bucket.map((i) => idOf(stops[i])).toList();
      final bucketNames = bucket
          .map((i) => nameOf != null ? nameOf(stops[i]) : idOf(stops[i]))
          .toList();
      final bucketCats = categoryOf != null
          ? bucket.map((i) => categoryOf(stops[i])).toList()
          : null;
      final localOrder = optimizeLoopIndices(
        origin: origin,
        endOrigin: dayEnd,
        coords: bucketCoords,
        hoursList: bucketHours,
        durationsMin: bucketDurations,
        stopIds: bucketIds,
        names: bucketNames,
        categories: bucketCats,
        tripWeekday: wd,
        travelMode: travelMode,
        departureMin: departureMin,
      );

      final orderedStops = localOrder.map((k) => stops[bucket[k]]).toList();
      final orderedCoords = localOrder.map((k) => bucketCoords[k]).toList();
      final metrics = estimateLoopMetrics(
        origin: origin,
        endOrigin: dayEnd,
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

  static int? closingMarginMinutes(String hours, int arrivalMin) {
    final parsed = parseHours(hours);
    if (parsed == null) return null;
    if (parsed.openMin == 0 && parsed.closeMin >= 23 * 60 + 50) {
      return 720;
    }
    var closeMin = parsed.closeMin;
    if (closeMin <= parsed.openMin) {
      closeMin += 24 * 60;
    }
    return closeMin - arrivalMin;
  }

  static ({
    String id,
    String name,
    String area,
    String hours,
    int durationMin,
    String imageAsset,
  })? suggestOpenAlternative({
    required String stopId,
    String city = 'Jakarta',
    String? preferredCategory,
    GeoCoord? nearCoord,
    int? tripWeekday,
    int arrivalMin = 15 * 60,
    Set<String> excludeIds = const <String>{},
  }) {
    final canonicalStopId = DestinationCoordinateRegistry.resolveCanonicalId(stopId);
    final normExcludes = {
      stopId.trim().toLowerCase(),
      canonicalStopId,
      for (final e in excludeIds) ...[
        e.trim().toLowerCase(),
        DestinationCoordinateRegistry.resolveCanonicalId(e),
      ],
    };
    final targetCat = (preferredCategory ??
            DestinationCoordinateRegistry.lookupCategory(stopId) ??
            '')
        .trim()
        .toLowerCase();
    final originRef = nearCoord ?? resolveStopCoords(stopId, city: city);

    // 1) Prefer live catalog entries from DestinationCoordinateRegistry sorted by
    //    category match + Haversine proximity + rating.
    final cityItems = DestinationCoordinateRegistry.lookupCityItems(city);
    if (cityItems.isNotEmpty) {
      final scored = <({RegistryCatalogItem item, double score})>[];
      for (final item in cityItems) {
        final itemNorm = item.id.trim().toLowerCase();
        if (normExcludes.contains(itemNorm)) continue;
        if (isClosedOnWeekday(item.id, weekday: tripWeekday, name: item.name)) {
          continue;
        }
        final effHours = resolveEffectiveHours(
          item.id,
          item.openHours,
          weekday: tripWeekday,
          name: item.name,
        );
        final parsed = parseHours(effHours);
        if (parsed != null) {
          final margin = closingMarginMinutes(effHours, arrivalMin) ?? 180;
          if (arrivalMin < parsed.openMin - 20 || margin < 60) {
            continue;
          }
        }
        final distKm = FuntaLocationService.haversineDistanceKm(
          originRef.lat,
          originRef.lng,
          item.lat,
          item.lng,
        );
        final sameCat = targetCat.isNotEmpty &&
            item.category.trim().toLowerCase() == targetCat;
        final score = distKm - (sameCat ? 3.0 : 0.0) - (item.rating - 4.0) * 0.5;
        scored.add((item: item, score: score));
      }
      if (scored.isNotEmpty) {
        scored.sort((a, b) => a.score.compareTo(b.score));
        final best = scored.first.item;
        return (
          id: best.id,
          name: best.name,
          area: best.district.isNotEmpty ? best.district : best.city,
          hours: normalizeHoursLabel(best.openHours),
          durationMin: best.estimatedVisitMins,
          imageAsset: best.imageUrl,
        );
      }
    }

    // 2) Fallback curated pool when catalog registry hasn't been loaded.
    final cityLow = city.trim().toLowerCase();
    final List<({
      String id,
      String name,
      String area,
      String hours,
      int durationMin,
      String imageAsset,
    })> pool;

    if (cityLow.contains('bandung')) {
      pool = const [
        (
          id: 'dest_bdg_05',
          name: 'Braga Street Heritage Walk',
          area: 'Central Bandung',
          hours: '00:00 – 23:59',
          durationMin: 90,
          imageAsset: 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg',
        ),
        (
          id: 'dest_bdg_06',
          name: 'Paris Van Java Lifestyle Mall',
          area: 'Sukajadi, Bandung',
          hours: '10:00 – 22:00',
          durationMin: 90,
          imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        ),
      ];
    } else if (cityLow.contains('yogyakarta') || cityLow.contains('jogja')) {
      pool = const [
        (
          id: 'dest_ygj_02',
          name: 'Malioboro Street Evening Walk',
          area: 'Central Yogyakarta',
          hours: '00:00 – 23:59',
          durationMin: 90,
          imageAsset: 'assets/images/dest_malioboro_yogyakarta_1797841321469.jpg',
        ),
        (
          id: 'dest_ygj_05',
          name: 'Alun-Alun Kidul Night Square',
          area: 'Kraton, Yogyakarta',
          hours: '00:00 – 23:59',
          durationMin: 75,
          imageAsset: 'assets/images/dest_taman_sari_yogya_1797695998173.jpg',
        ),
      ];
    } else if (cityLow.contains('bali') || cityLow.contains('denpasar')) {
      pool = const [
        (
          id: 'dest_dps_03',
          name: 'Sanur Beachfront Boardwalk',
          area: 'Sanur, Denpasar',
          hours: '00:00 – 23:59',
          durationMin: 90,
          imageAsset: 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg',
        ),
        (
          id: 'dest_dps_05',
          name: 'Sindhu Night Culinary Market',
          area: 'Sanur, Denpasar',
          hours: '16:00 – 23:00',
          durationMin: 75,
          imageAsset: 'assets/images/dest_sindhu_market_denpasar_1797841323290.jpg',
        ),
      ];
    } else if (cityLow.contains('surabaya')) {
      pool = const [
        (
          id: 'dest_sby_02',
          name: 'Jalan Tunjungan Heritage Strip',
          area: 'Genteng, Surabaya',
          hours: '00:00 – 23:59',
          durationMin: 90,
          imageAsset: 'assets/images/dest_jalan_tunjungan_surabaya_1797841412846.jpg',
        ),
        (
          id: 'dest_sby_03',
          name: 'Tunjungan Plaza Hub',
          area: 'Central Surabaya',
          hours: '10:00 – 22:00',
          durationMin: 90,
          imageAsset: 'assets/images/dest_tunjungan_plaza_surabaya_1797841268881.jpg',
        ),
      ];
    } else {
      pool = const [
        (
          id: 'grand-indo',
          name: 'Grand Indonesia & Bundaran HI',
          area: 'Thamrin · Central',
          hours: '10:00 – 22:00',
          durationMin: 90,
          imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        ),
        (
          id: 'scbd',
          name: 'SCBD Park & Ashta District',
          area: 'South Jakarta',
          hours: '10:00 – 23:00',
          durationMin: 90,
          imageAsset: 'assets/images/dest_hutan_kota_plataran_jakarta.jpg',
        ),
        (
          id: 'pik-cove',
          name: 'Cove at Batavia PIK',
          area: 'North Coast',
          hours: '10:00 – 23:00',
          durationMin: 90,
          imageAsset: 'assets/images/dest_cove_batavia_pik_jakarta.jpg',
        ),
        (
          id: 'glodok',
          name: 'Glodok & Petak Enam Culinary',
          area: 'West Jakarta',
          hours: '06:00 – 21:00',
          durationMin: 75,
          imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
        ),
        (
          id: 'istiqlal',
          name: 'Istiqlal Mosque Landmark',
          area: 'Central Jakarta',
          hours: '04:00 – 21:00',
          durationMin: 60,
          imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        ),
      ];
    }

    for (final alt in pool) {
      if (normExcludes.contains(alt.id.toLowerCase())) continue;
      if (isClosedOnWeekday(alt.id, weekday: tripWeekday, name: alt.name)) {
        continue;
      }
      final effHours = resolveEffectiveHours(
        alt.id,
        alt.hours,
        weekday: tripWeekday,
        name: alt.name,
      );
      final parsed = parseHours(effHours);
      if (parsed == null) return alt;
      final margin = closingMarginMinutes(effHours, arrivalMin) ?? 180;
      if (arrivalMin >= parsed.openMin - 20 && margin >= 60) {
        return alt;
      }
    }
    for (final alt in pool) {
      if (!normExcludes.contains(alt.id.toLowerCase()) &&
          !isClosedOnWeekday(alt.id, weekday: tripWeekday, name: alt.name)) {
        return alt;
      }
    }
    return null;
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
