import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';

class _NavTransitRide {
  final String line;
  final String route;
  final String fare;

  const _NavTransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class _NavTransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<_NavTransitRide>? rides;

  const _NavTransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

class _NavRouteNode {
  final String id;
  final String label;
  final String name;
  final Offset coord;

  const _NavRouteNode({
    required this.id,
    required this.label,
    required this.name,
    required this.coord,
  });
}

class _NavRouteLeg {
  final int idx;
  final _NavRouteNode from;
  final _NavRouteNode to;
  final int mins;
  final bool isReturn;

  const _NavRouteLeg({
    required this.idx,
    required this.from,
    required this.to,
    required this.mins,
    required this.isReturn,
  });
}

const Offset _kNavHotelCoord = Offset(175, 205);

const Map<String, Offset> _kDefaultNavCoords = {
  'monas': Offset(185, 132),
  'monas-alt': Offset(162, 145),
  'istiqlal': Offset(222, 118),
  'istiqlal-alt': Offset(230, 142),
  'grand-indo': Offset(168, 220),
  'grand-indo-alt': Offset(138, 262),
  'kota-tua': Offset(118, 74),
  'kota-tua-alt': Offset(135, 98),
  'glodok': Offset(135, 98),
  'glodok-alt': Offset(115, 58),
  'ancol': Offset(235, 56),
  'ancol-alt': Offset(248, 94),
  'tmii': Offset(288, 264),
  'tmii-alt': Offset(188, 286),
  'scbd': Offset(128, 262),
  'scbd-alt': Offset(168, 220),
  'cathedral': Offset(234, 132),
  'museum-macan': Offset(78, 168),
  'taman-mini': Offset(288, 264),
  'ragunan': Offset(192, 286),
  'gbk-senayan': Offset(128, 256),
  'pik-cove': Offset(64, 54),
};

const Map<String, String> _kNavStopFees = {
  'monas': 'Rp 15.000',
  'monas-alt': 'Free',
  'istiqlal': 'Free',
  'istiqlal-alt': 'Free',
  'grand-indo': 'Free',
  'grand-indo-alt': 'Free',
  'kota-tua': 'Rp 5.000',
  'kota-tua-alt': 'Free',
  'glodok': 'Free',
  'glodok-alt': 'Free',
  'ancol': 'Rp 25.000',
  'ancol-alt': 'Rp 15.000',
  'tmii': 'Rp 25.000',
  'tmii-alt': 'Rp 15.000',
  'scbd': 'Free',
  'scbd-alt': 'Free',
  'cathedral': 'Free',
  'museum-macan': 'Rp 70.000',
  'taman-mini': 'Rp 35.000',
  'ragunan': 'Rp 4.000',
  'gbk-senayan': 'Free',
  'pik-cove': 'Free',
};

const Map<String, String> _kCustomNavStopFees = {
  'monas': 'Rp 15.000',
  'istiqlal': 'Free',
  'cathedral': 'Free',
  'grand-indo': 'Free',
  'kota-tua': 'Free',
  'glodok': 'Free',
  'museum-macan': 'Rp 70.000',
  'ancol': 'Rp 30.000',
  'taman-mini': 'Rp 35.000',
  'tmii': 'Rp 35.000',
  'ragunan': 'Rp 4.000',
  'gbk-senayan': 'Free',
  'pik-cove': 'Free',
  'scbd': 'Free',
};

const Map<String, _NavTransitGuide> _kNavPublicTransitGuides = {
  'monas': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'monas-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'istiqlal-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'grand-indo': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'grand-indo-alt': _NavTransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'kota-tua': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'kota-tua-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Sunda Kelapa',
    price: 'Rp 3.500',
  ),
  'ancol': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Kota',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'ancol-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Kemayoran',
    price: 'Rp 3.500',
  ),
  'tmii': _NavTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _NavTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'tmii-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'scbd': _NavTransitGuide(
    how: 'Take MRT Jakarta · Senayan → Istora Mandiri (SCBD)',
    price: 'Rp 5.000',
  ),
  'scbd-alt': _NavTransitGuide(
    how: 'Take MRT Jakarta · Istora → Bundaran HI',
    price: 'Rp 5.000',
  ),
  'cathedral': _NavTransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'museum-macan': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': _NavTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _NavTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'gbk-senayan': _NavTransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': _NavTransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'return': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 / MRT → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const Map<String, _NavTransitGuide> _kCustomNavTransitGuides = {
  'ancol': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'return': _NavTransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

enum _NavTransportKey {
  transit,
  driving,
  walking,
  cycling,
}

class _NavTransportMeta {
  final _NavTransportKey key;
  final String headerLoopLabel;
  final String displayLabel;
  final String legsHeaderLabel;
  final IconData icon;
  final double timeMultiplier;

  const _NavTransportMeta({
    required this.key,
    required this.headerLoopLabel,
    required this.displayLabel,
    required this.legsHeaderLabel,
    required this.icon,
    required this.timeMultiplier,
  });
}

const Map<_NavTransportKey, _NavTransportMeta> _kNavTransportMeta = {
  _NavTransportKey.transit: _NavTransportMeta(
    key: _NavTransportKey.transit,
    headerLoopLabel: 'Transit Loop',
    displayLabel: 'Transit',
    legsHeaderLabel: 'Public Transportation',
    icon: Icons.directions_transit_rounded,
    timeMultiplier: 1.0,
  ),
  _NavTransportKey.driving: _NavTransportMeta(
    key: _NavTransportKey.driving,
    headerLoopLabel: 'Drive Loop',
    displayLabel: 'Private Car',
    legsHeaderLabel: 'Private Car',
    icon: Icons.directions_car_rounded,
    timeMultiplier: 0.85,
  ),
  _NavTransportKey.walking: _NavTransportMeta(
    key: _NavTransportKey.walking,
    headerLoopLabel: 'Walking Loop',
    displayLabel: 'Walking',
    legsHeaderLabel: 'Walking',
    icon: Icons.directions_walk_rounded,
    timeMultiplier: 2.5,
  ),
  _NavTransportKey.cycling: _NavTransportMeta(
    key: _NavTransportKey.cycling,
    headerLoopLabel: 'Cycling Loop',
    displayLabel: 'Cycling',
    legsHeaderLabel: 'Cycling',
    icon: Icons.directions_bike_rounded,
    timeMultiplier: 1.35,
  ),
};

_NavTransportKey _resolveNavTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') || m.contains('foot')) {
    return _NavTransportKey.walking;
  }
  if (m.contains('cycl') || m.contains('bicycle') || m.contains('bike')) {
    return _NavTransportKey.cycling;
  }
  if (m.contains('driv') ||
      m.contains('car') ||
      m.contains('rental') ||
      m.contains('ride') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek')) {
    return _NavTransportKey.driving;
  }
  return _NavTransportKey.transit;
}

_NavTransportMeta _getNavTransportMeta(String mode) {
  return _kNavTransportMeta[_resolveNavTransport(mode)]!;
}

_NavTransitGuide _getNavLegGuide(
  _NavRouteLeg leg, {
  bool isCustomTrip = false,
}) {
  if (leg.isReturn) {
    return isCustomTrip
        ? _kCustomNavTransitGuides['return']!
        : _kNavPublicTransitGuides['return']!;
  }
  if (isCustomTrip && _kCustomNavTransitGuides.containsKey(leg.to.id)) {
    return _kCustomNavTransitGuides[leg.to.id]!;
  }
  return _kNavPublicTransitGuides[leg.to.id] ??
      (isCustomTrip
          ? _kCustomNavTransitGuides['return']!
          : _kNavPublicTransitGuides['return']!);
}

String _getNavLegSummaryText(_NavTransitGuide guide) {
  final rides = guide.rides;
  if (rides != null && rides.length > 1) {
    final chain =
        rides.map((r) => r.line.replaceAll('TransJakarta ', 'TJ ')).join(' → ');
    return '${rides.length} rides · $chain';
  }
  return guide.how ?? '';
}

const List<ActiveTripDayPlan> _kFallbackNavPlans = [
  ActiveTripDayPlan(
    day: 1,
    theme: 'Heart of Jakarta',
    distKm: 12.4,
    transitMin: 32,
    stops: [
      ActiveTripStop(
        id: 'monas',
        name: 'Monas (National Monument)',
        area: 'Central Jakarta',
        durationMin: 120,
        hours: '08:00 – 22:00',
        imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        mapCoord: Offset(185, 132),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque & Cathedral',
        area: 'Central Jakarta',
        durationMin: 90,
        hours: '06:00 – 21:00',
        imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        mapCoord: Offset(222, 118),
      ),
      ActiveTripStop(
        id: 'grand-indo',
        name: 'Grand Indonesia & Bundaran HI',
        area: 'Thamrin',
        durationMin: 150,
        hours: '10:00 – 22:00',
        imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        mapCoord: Offset(168, 220),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 2,
    theme: 'Old Town & Waterfront',
    distKm: 18.2,
    transitMin: 47,
    stops: [
      ActiveTripStop(
        id: 'kota-tua',
        name: 'Kota Tua & Fatahillah Square',
        area: 'West Jakarta',
        durationMin: 150,
        hours: '08:00 – 20:00',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        mapCoord: Offset(118, 74),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'West Jakarta',
        durationMin: 105,
        hours: '07:00 – 19:00',
        imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
        mapCoord: Offset(135, 98),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Waterfront & Pier',
        area: 'North Jakarta',
        durationMin: 255,
        hours: '06:00 – 21:00',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        mapCoord: Offset(235, 56),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 3,
    theme: 'Culture & Modern Skyline',
    distKm: 21.0,
    transitMin: 55,
    stops: [
      ActiveTripStop(
        id: 'tmii',
        name: 'Taman Mini Indonesia Indah',
        area: 'East Jakarta',
        durationMin: 240,
        hours: '08:00 – 17:00',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        mapCoord: Offset(288, 264),
      ),
      ActiveTripStop(
        id: 'scbd',
        name: 'SCBD & Senopati Dining',
        area: 'South Jakarta',
        durationMin: 270,
        hours: '10:00 – 23:00',
        imageAsset: 'assets/images/dest_scbd_ashta_jakarta.jpg',
        mapCoord: Offset(128, 262),
      ),
    ],
  ),
];

const List<ActiveTripDayPlan> _kCustomFallbackNavPlans = [
  ActiveTripDayPlan(
    day: 1,
    theme: 'Central & Heritage',
    distKm: 14.2,
    transitMin: 44,
    stops: [
      ActiveTripStop(
        id: 'monas',
        name: 'Monas (National Monument)',
        area: 'Central Jakarta',
        durationMin: 90,
        hours: '08:00–16:00',
        imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        mapCoord: Offset(185, 132),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque',
        area: 'Central Jakarta',
        durationMin: 60,
        hours: '04:00–22:00',
        imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        mapCoord: Offset(222, 118),
      ),
      ActiveTripStop(
        id: 'cathedral',
        name: 'Jakarta Cathedral',
        area: 'Pasar Baru · Central',
        durationMin: 45,
        hours: '06:00–18:00',
        imageAsset:
            'assets/images/dest_gereja_katedral_jakarta_1797754545237.jpg',
        mapCoord: Offset(234, 132),
      ),
      ActiveTripStop(
        id: 'grand-indo',
        name: 'Grand Indonesia',
        area: 'Thamrin · Central',
        durationMin: 120,
        hours: '10:00–22:00',
        imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        mapCoord: Offset(168, 220),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 2,
    theme: 'Old Town & North Coast',
    distKm: 24.6,
    transitMin: 64,
    stops: [
      ActiveTripStop(
        id: 'kota-tua',
        name: 'Kota Tua (Old Town)',
        area: 'West Jakarta',
        durationMin: 120,
        hours: '08:00–21:00',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        mapCoord: Offset(118, 74),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'West Jakarta',
        durationMin: 90,
        hours: '09:00–21:00',
        imageAsset:
            'assets/images/dest_kuliner_blok_m_jakarta_1797754548990.jpg',
        mapCoord: Offset(135, 98),
      ),
      ActiveTripStop(
        id: 'museum-macan',
        name: 'Museum MACAN',
        area: 'West Jakarta',
        durationMin: 90,
        hours: '10:00–18:00',
        imageAsset: 'assets/images/dest_museum_macan_jakarta_1797754545183.jpg',
        mapCoord: Offset(78, 168),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Dreamland',
        area: 'North Jakarta',
        durationMin: 150,
        hours: '06:00–22:00',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        mapCoord: Offset(235, 56),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 3,
    theme: 'South & Culture',
    distKm: 32.8,
    transitMin: 78,
    stops: [
      ActiveTripStop(
        id: 'taman-mini',
        name: 'Taman Mini Indonesia',
        area: 'East Jakarta',
        durationMin: 150,
        hours: '06:00–18:00',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        mapCoord: Offset(288, 264),
      ),
      ActiveTripStop(
        id: 'ragunan',
        name: 'Ragunan Zoo & Park',
        area: 'South Jakarta',
        durationMin: 120,
        hours: '07:00–16:00',
        imageAsset: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
        mapCoord: Offset(192, 286),
      ),
      ActiveTripStop(
        id: 'gbk-senayan',
        name: 'Senayan & GBK Park',
        area: 'Senayan · South',
        durationMin: 90,
        hours: '06:00–22:00',
        imageAsset:
            'assets/images/dest_hutan_kota_plataran_jakarta_1797754546790.jpg',
        mapCoord: Offset(128, 256),
      ),
      ActiveTripStop(
        id: 'pik-cove',
        name: 'PIK Avenue & Cove',
        area: 'North Coast',
        durationMin: 90,
        hours: '10:00–22:00',
        imageAsset:
            'assets/images/dest_cove_batavia_pik_jakarta_1797754573345.jpg',
        mapCoord: Offset(64, 54),
      ),
    ],
  ),
];

class LiveRouteNavigationScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final List<ActiveTripDayPlan>? dayPlans;
  final int initialDayIdx;
  final int initialLegIdx;
  final bool isCustomTrip;
  final VoidCallback? onBack;
  final void Function(int dayIdx, String stopId)? onCheckInStop;
  final void Function(int dayIdx, int legIdx)? onSelectionChanged;
  final VoidCallback? onFinishTrip;

  const LiveRouteNavigationScreen({
    super.key,
    this.tripName = 'Jakarta Adventure',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.dayPlans,
    this.initialDayIdx = 0,
    this.initialLegIdx = 0,
    this.isCustomTrip = false,
    this.onBack,
    this.onCheckInStop,
    this.onSelectionChanged,
    this.onFinishTrip,
  });

  @override
  State<LiveRouteNavigationScreen> createState() =>
      _LiveRouteNavigationScreenState();
}

class _LiveRouteNavigationScreenState extends State<LiveRouteNavigationScreen> {
  late int _activeDayIdx;
  late int _activeLegIdx;

  List<ActiveTripDayPlan> get _plans => (widget.dayPlans != null &&
          widget.dayPlans!.isNotEmpty)
      ? widget.dayPlans!
      : (widget.isCustomTrip ? _kCustomFallbackNavPlans : _kFallbackNavPlans);

  String _navStopFee(String id) {
    if (widget.isCustomTrip && _kCustomNavStopFees.containsKey(id)) {
      return _kCustomNavStopFees[id]!;
    }
    return _kNavStopFees[id] ?? 'Free';
  }

  @override
  void initState() {
    super.initState();
    _activeDayIdx = widget.initialDayIdx.clamp(0, _plans.length - 1);
    _activeLegIdx = math.max(0, widget.initialLegIdx);
  }

  Offset _resolveNavCoord(ActiveTripStop stop) {
    final def = _kDefaultNavCoords[stop.id];
    if (def != null) return def;
    final mappedX = ((stop.mapCoord.dx / 360) * 320 + 18).clamp(36.0, 324.0);
    final mappedY = ((stop.mapCoord.dy / 460) * 260 + 26).clamp(36.0, 286.0);
    return Offset(mappedX, mappedY);
  }

  List<_NavRouteNode> _buildNodes(ActiveTripDayPlan plan) {
    final nodes = <_NavRouteNode>[
      _NavRouteNode(
        id: 'hotel',
        label: 'Start',
        name: widget.hotel,
        coord: _kNavHotelCoord,
      ),
    ];
    for (int i = 0; i < plan.stops.length; i++) {
      final stop = plan.stops[i];
      nodes.add(
        _NavRouteNode(
          id: stop.id,
          label: '${i + 1}',
          name: stop.name,
          coord: _resolveNavCoord(stop),
        ),
      );
    }
    nodes.add(
      _NavRouteNode(
        id: 'hotel',
        label: 'End',
        name: widget.hotel,
        coord: _kNavHotelCoord,
      ),
    );
    return nodes;
  }

  _NavTransportMeta get _transportMeta =>
      _getNavTransportMeta(widget.transport);

  List<_NavRouteLeg> _buildLegs(
    List<_NavRouteNode> nodes,
    _NavTransportMeta modeMeta,
  ) {
    final legs = <_NavRouteLeg>[];
    for (int i = 0; i < nodes.length - 1; i++) {
      final from = nodes[i];
      final to = nodes[i + 1];
      final dx = to.coord.dx - from.coord.dx;
      final dy = to.coord.dy - from.coord.dy;
      final km = math.max(1.2, math.sqrt(dx * dx + dy * dy) / 28);
      final baseMins = math.max(6, (km * 3.2).round());
      final mins = math.max(4, (baseMins * modeMeta.timeMultiplier).round());
      legs.add(
        _NavRouteLeg(
          idx: i,
          from: from,
          to: to,
          mins: mins,
          isReturn: i == nodes.length - 2,
        ),
      );
    }
    return legs;
  }

  void _selectDay(int idx) {
    setState(() {
      _activeDayIdx = idx;
      _activeLegIdx = 0;
    });
    widget.onSelectionChanged?.call(_activeDayIdx, 0);
  }

  void _selectLeg(int idx) {
    setState(() => _activeLegIdx = idx);
    widget.onSelectionChanged?.call(_activeDayIdx, idx);
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleMapTap(
    Offset localPos,
    Size boxSize,
    List<_NavRouteNode> nodes,
  ) {
    final sx = 360.0 / boxSize.width;
    final sy = 320.0 / boxSize.height;
    final svgPt = Offset(localPos.dx * sx, localPos.dy * sy);
    for (int i = 1; i < nodes.length - 1; i++) {
      final dist = (nodes[i].coord - svgPt).distance;
      if (dist <= 24) {
        _selectLeg(i - 1);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final plan = _plans[_activeDayIdx.clamp(0, _plans.length - 1)];
    final modeMeta = _transportMeta;
    final nodes = _buildNodes(plan);
    final legs = _buildLegs(nodes, modeMeta);
    final safeLegIdx =
        legs.isNotEmpty ? _activeLegIdx.clamp(0, legs.length - 1) : 0;
    final currentLeg = legs.isNotEmpty ? legs[safeLegIdx] : null;
    final showPublic = modeMeta.key == _NavTransportKey.transit;
    final currentGuide = currentLeg != null
        ? _getNavLegGuide(currentLeg, isCustomTrip: widget.isCustomTrip)
        : _kNavPublicTransitGuides['return']!;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Header
              Container(
                decoration: BoxDecoration(
                  color: FuntaColors.surface.withValues(alpha: 0.95),
                  border: Border(
                    bottom: BorderSide(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _handleBack,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 22,
                            color: FuntaColors.onSurface,
                          ),
                          tooltip: 'Back to Active Trip',
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'Live Route & Nav',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                widget.isCustomTrip
                                    ? '${widget.tripName} · Custom Loop'
                                    : '${widget.tripName} · ${modeMeta.headerLoopLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'GPS On',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 110 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Segmented Day Pill Bar
                      _buildDayTabs(),
                      const SizedBox(height: 16),

                      // Interactive Circular Route Map
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.25),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0F202033),
                              blurRadius: 24,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            height: 270,
                            decoration: BoxDecoration(
                              color: FuntaColors.surfaceContainerLow,
                              border: Border.all(
                                color: FuntaColors.outlineVariant
                                    .withValues(alpha: 0.2),
                              ),
                            ),
                            child: LayoutBuilder(
                              builder: (ctx, constraints) {
                                final boxSize = Size(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                );
                                return Stack(
                                  children: [
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTapUp: (details) => _handleMapTap(
                                        details.localPosition,
                                        boxSize,
                                        nodes,
                                      ),
                                      child: CustomPaint(
                                        size: boxSize,
                                        painter: _LiveRouteNavMapPainter(
                                          nodes: nodes,
                                          legs: legs,
                                          activeLegIdx: safeLegIdx,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FuntaColors
                                              .surfaceContainerLowest
                                              .withValues(alpha: 0.95),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: FuntaColors.outlineVariant
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: FuntaColors.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Day ${plan.day} · ${plan.distKm} km',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: FuntaColors.onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FuntaColors
                                              .surfaceContainerLowest
                                              .withValues(alpha: 0.95),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: FuntaColors.outlineVariant
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: const Text(
                                          'Tap any pin for leg guidance',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: FuntaColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Active Leg Turn-by-Turn Guidance Card
                      if (currentLeg != null)
                        _buildActiveLegCard(
                          leg: currentLeg,
                          legIndex: safeLegIdx,
                          totalLegs: legs.length,
                          showPublic: showPublic,
                          modeMeta: modeMeta,
                          guide: currentGuide,
                        ),
                      const SizedBox(height: 16),

                      // Circular Route Legs Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Circular Route Legs',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                '${legs.length} legs · ${modeMeta.legsHeaderLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Leg List
                      for (int i = 0; i < legs.length; i++) ...[
                        _buildLegRow(
                          leg: legs[i],
                          isCurrent: i == safeLegIdx,
                          showPublic: showPublic,
                        ),
                        if (i != legs.length - 1) const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
              decoration: BoxDecoration(
                color: FuntaColors.surface.withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Material(
                    color: FuntaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: _handleBack,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.5),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0F202033),
                              blurRadius: 24,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 18,
                              color: FuntaColors.onSurface,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Checklist',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (currentLeg != null && currentLeg.isReturn) {
                          if (widget.onFinishTrip != null) {
                            widget.onFinishTrip!();
                          } else {
                            _handleBack();
                          }
                          return;
                        }
                        if (currentLeg != null && currentLeg.to.id != 'hotel') {
                          widget.onCheckInStop?.call(
                            _activeDayIdx,
                            currentLeg.to.id,
                          );
                        }
                        _handleBack();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FuntaColors.primaryContainer,
                        foregroundColor: FuntaColors.onPrimaryContainer,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: const StadiumBorder(),
                        elevation: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              currentLeg?.isReturn == true
                                  ? 'Finish Route · View Recap'
                                  : 'Arrived at Stop ${currentLeg?.to.label ?? '1'} · Check In',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.check_circle_rounded, size: 19),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _plans.length; i++) ...[
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDay(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: i == _activeDayIdx
                        ? FuntaColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: i == _activeDayIdx
                        ? const [
                            BoxShadow(
                              color: Color(0x18202033),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    'Day ${_plans[i].day}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: i == _activeDayIdx
                          ? FuntaColors.onPrimary
                          : FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            if (i != _plans.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveLegCard({
    required _NavRouteLeg leg,
    required int legIndex,
    required int totalLegs,
    required bool showPublic,
    required _NavTransportMeta modeMeta,
    required _NavTransitGuide guide,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14202033),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      modeMeta.icon,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Leg ${legIndex + 1} of $totalLegs',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                showPublic
                    ? '${guide.price} · ${leg.mins} min'
                    : '${leg.mins} min · ${modeMeta.displayLabel}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${leg.from.name} → ${leg.to.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onPrimary,
                    height: 1.3,
                  ),
                ),
              ),
              if (!leg.isReturn && leg.to.id != 'hotel') ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Entry: ${_navStopFee(leg.to.id)}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          if (showPublic && guide.rides != null && guide.rides!.length > 1) ...[
            Text(
              '${guide.rides!.length}-step transit · ${guide.transferNote ?? 'Transfer along route'}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                height: 1.38,
              ),
            ),
            const SizedBox(height: 8),
            for (int rIdx = 0; rIdx < guide.rides!.length; rIdx++) ...[
              if (rIdx > 0) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 24, top: 2, bottom: 2),
                  child: Row(
                    children: [
                      Icon(
                        Icons.sync_alt_rounded,
                        size: 13,
                        color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          guide.transferNote ?? 'Transfer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FuntaColors.onPrimary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${rIdx + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            guide.rides![rIdx].line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimary,
                            ),
                          ),
                          Text(
                            guide.rides![rIdx].route,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color:
                                  FuntaColors.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: guide.rides![rIdx].fare == 'Included'
                            ? FuntaColors.surfaceContainerLowest
                                .withValues(alpha: 0.2)
                            : FuntaColors.tertiaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        guide.rides![rIdx].fare,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: guide.rides![rIdx].fare == 'Included'
                              ? FuntaColors.onPrimary
                              : FuntaColors.onTertiaryFixed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (rIdx < guide.rides!.length - 1) const SizedBox(height: 4),
            ],
          ] else
            Text(
              showPublic
                  ? (guide.how ?? '')
                  : (leg.isReturn
                      ? 'Final circular leg back to ${widget.hotel} (${leg.mins} min via ${modeMeta.displayLabel}).'
                      : 'Head toward ${leg.to.name} (${leg.mins} min via ${modeMeta.displayLabel}).'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                height: 1.38,
              ),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Material(
                color: const Color(0x4D0E006A),
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () =>
                      _selectLeg((legIndex - 1 + totalLegs) % totalLegs),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 16,
                          color: FuntaColors.onPrimary,
                        ),
                        SizedBox(width: 2),
                        Text(
                          'Prev Leg',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Material(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => _selectLeg((legIndex + 1) % totalLegs),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Next Leg',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: FuntaColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegRow({
    required _NavRouteLeg leg,
    required bool isCurrent,
    required bool showPublic,
  }) {
    final guide = _getNavLegGuide(leg, isCustomTrip: widget.isCustomTrip);
    return Material(
      color: isCurrent
          ? FuntaColors.primaryFixed.withValues(alpha: 0.5)
          : FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _selectLeg(leg.idx),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCurrent
                  ? FuntaColors.primary.withValues(alpha: 0.4)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? FuntaColors.primary
                      : FuntaColors.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${leg.idx + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isCurrent
                        ? FuntaColors.onPrimary
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${leg.from.name} → ${leg.to.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      showPublic
                          ? _getNavLegSummaryText(guide)
                          : (leg.isReturn
                              ? 'Return circular leg'
                              : 'Stop ${leg.to.label}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (showPublic) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.tertiaryFixed.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    guide.price,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.onTertiaryFixed,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                '${leg.mins}m',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveRouteNavMapPainter extends CustomPainter {
  final List<_NavRouteNode> nodes;
  final List<_NavRouteLeg> legs;
  final int activeLegIdx;

  const _LiveRouteNavMapPainter({
    required this.nodes,
    required this.legs,
    required this.activeLegIdx,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 360.0;
    final sy = size.height / 320.0;
    Offset pt(double x, double y) => Offset(x * sx, y * sy);
    Offset mapCoord(Offset c) => Offset(c.dx * sx, c.dy * sy);

    // Background
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = FuntaColors.surfaceContainerLow,
    );

    // Grid
    final gridPaint = Paint()
      ..color = FuntaColors.outlineVariant.withValues(alpha: 0.28)
      ..strokeWidth = 0.7;
    for (double x = 24; x < 360; x += 24) {
      canvas.drawLine(pt(x, 0), pt(x, 320), gridPaint);
    }
    for (double y = 24; y < 320; y += 24) {
      canvas.drawLine(pt(0, y), pt(360, y), gridPaint);
    }

    // Watermarks
    void drawLabel(String text, double x, double y) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: FuntaColors.outline.withValues(alpha: 0.38),
            fontSize: 8.5 * math.min(sx, sy),
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pt(x, y));
    }

    drawLabel('NORTH JAKARTA · ANCOL', 148, 32);
    drawLabel('KOTA TUA', 64, 80);
    drawLabel('CENTRAL JAKARTA', 140, 148);
    drawLabel('THAMRIN · STAY', 130, 210);
    drawLabel('SCBD SOUTH', 88, 266);
    drawLabel('TMII EAST', 242, 278);

    // Route legs
    for (int i = 0; i < legs.length; i++) {
      final leg = legs[i];
      final isCurrent = i == activeLegIdx;
      final p1 = mapCoord(leg.from.coord);
      final p2 = mapCoord(leg.to.coord);
      final paint = Paint()
        ..color = isCurrent
            ? FuntaColors.primary
            : const Color(0xFF8B80FF).withValues(alpha: 0.55)
        ..strokeWidth = isCurrent ? 4.0 : 2.2
        ..strokeCap = StrokeCap.round;

      if (leg.isReturn) {
        _drawDashedLine(canvas, p1, p2, paint, 5.0 * sx, 4.0 * sx);
      } else {
        canvas.drawLine(p1, p2, paint);
      }
    }

    // Stop pins (skip final duplicate hotel)
    final targetName = (activeLegIdx >= 0 && activeLegIdx < legs.length)
        ? legs[activeLegIdx].to.name
        : '';

    for (int i = 0; i < nodes.length - 1; i++) {
      final node = nodes[i];
      final center = mapCoord(node.coord);
      final isHotel = node.id == 'hotel';
      final isTarget = targetName == node.name;

      if (isTarget) {
        canvas.drawCircle(
          center,
          18 * math.min(sx, sy),
          Paint()..color = FuntaColors.primary.withValues(alpha: 0.18),
        );
      }

      final r = (isHotel ? 12.0 : 11.0) * math.min(sx, sy);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = isHotel
              ? const Color(0xFF2F2F42)
              : (isTarget
                  ? FuntaColors.primary
                  : FuntaColors.surfaceContainerLowest),
      );
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = isHotel
              ? FuntaColors.surfaceContainerLowest
              : FuntaColors.primary,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: isHotel ? 'H' : node.label,
          style: TextStyle(
            fontSize: (isHotel ? 9.0 : 10.0) * math.min(sx, sy),
            fontWeight: FontWeight.w800,
            color: (isHotel || isTarget)
                ? FuntaColors.onPrimary
                : FuntaColors.primary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
      );
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint,
    double dashLen,
    double gapLen,
  ) {
    final total = (p2 - p1).distance;
    if (total <= 0) return;
    final dir = (p2 - p1) / total;
    double dist = 0;
    while (dist < total) {
      final end = math.min(dist + dashLen, total);
      canvas.drawLine(p1 + dir * dist, p1 + dir * end, paint);
      dist += dashLen + gapLen;
    }
  }

  @override
  bool shouldRepaint(covariant _LiveRouteNavMapPainter oldDelegate) {
    return oldDelegate.activeLegIdx != activeLegIdx ||
        oldDelegate.nodes != nodes ||
        oldDelegate.legs != legs;
  }
}
