import 'package:material_ui/material_ui.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import 'live_route_navigation_screen.dart';
import 'plan_first_trip_screen.dart';
import 'trip_completed_screen.dart';

class ActiveTripStop {
  final String id;
  final String name;
  final String area;
  final int durationMin;
  final String hours;
  final String imageAsset;
  final Offset mapCoord;

  const ActiveTripStop({
    required this.id,
    required this.name,
    required this.area,
    required this.durationMin,
    required this.hours,
    required this.imageAsset,
    required this.mapCoord,
  });
}

class ActiveTripDayPlan {
  final int day;
  final String theme;
  final double distKm;
  final int transitMin;
  final List<ActiveTripStop> stops;

  const ActiveTripDayPlan({
    required this.day,
    required this.theme,
    required this.distKm,
    required this.transitMin,
    required this.stops,
  });
}

class _TransitRide {
  final String line;
  final String route;
  final String fare;

  const _TransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class _TransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<_TransitRide>? rides;

  const _TransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

const Offset _kHotelCoord = Offset(185, 236);

const Map<String, String> _kStopFees = {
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

const Map<String, String> _kCustomStopFees = {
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

const Map<String, _TransitGuide> _kPublicTransitGuides = {
  'monas': _TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'monas-alt': _TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': _TransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'istiqlal-alt': _TransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'grand-indo': _TransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _TransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _TransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'grand-indo-alt': _TransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'kota-tua': _TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'kota-tua-alt': _TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok': _TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok-alt': _TransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Sunda Kelapa',
    price: 'Rp 3.500',
  ),
  'ancol': _TransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _TransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Kota',
        fare: 'Rp 3.500',
      ),
      _TransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'ancol-alt': _TransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Kemayoran',
    price: 'Rp 3.500',
  ),
  'tmii': _TransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _TransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _TransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'tmii-alt': _TransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'scbd': _TransitGuide(
    how: 'Take MRT Jakarta · Senayan → Istora Mandiri (SCBD)',
    price: 'Rp 5.000',
  ),
  'scbd-alt': _TransitGuide(
    how: 'Take MRT Jakarta · Istora → Bundaran HI',
    price: 'Rp 5.000',
  ),
  'lapangan-banteng': _TransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'senayan-park': _TransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'sunda-kelapa': _TransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Sunda Kelapa',
    price: 'Rp 3.500',
  ),
  'kemayoran': _TransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Kemayoran',
    price: 'Rp 3.500',
  ),
  'ragunan': _TransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'bundaran-hi': _TransitGuide(
    how: 'Take MRT Jakarta · Istora → Bundaran HI',
    price: 'Rp 5.000',
  ),
  'cathedral': _TransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'museum-macan': _TransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      _TransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      _TransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': _TransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _TransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _TransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'gbk-senayan': _TransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': _TransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      _TransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      _TransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'return': _TransitGuide(
    how: 'Take TransJakarta Koridor 1 / MRT → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const Map<String, _TransitGuide> _kCustomTransitGuides = {
  'ancol': _TransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _TransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      _TransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'return': _TransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const List<ActiveTripDayPlan> _kDefaultPlans = [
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
        durationMin: 100,
        hours: '08:00–22:00',
        imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        mapCoord: Offset(188, 182),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque & Cathedral',
        area: 'Central Jakarta',
        durationMin: 90,
        hours: '06:00–21:00',
        imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        mapCoord: Offset(215, 162),
      ),
      ActiveTripStop(
        id: 'grand-indo',
        name: 'Grand Indonesia & Bundaran HI',
        area: 'Thamrin · Central',
        durationMin: 210,
        hours: '10:00–22:00',
        imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        mapCoord: Offset(172, 262),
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
        durationMin: 165,
        hours: '08:00–20:00',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        mapCoord: Offset(158, 108),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'West Jakarta',
        durationMin: 105,
        hours: '07:00–19:00',
        imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
        mapCoord: Offset(164, 138),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Waterfront & Pier',
        area: 'North Jakarta',
        durationMin: 255,
        hours: '06:00–21:00',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        mapCoord: Offset(235, 82),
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
        hours: '08:00–17:00',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        mapCoord: Offset(305, 385),
      ),
      ActiveTripStop(
        id: 'scbd',
        name: 'SCBD & Senopati Dining',
        area: 'South Jakarta',
        durationMin: 270,
        hours: '10:00–23:00',
        imageAsset: 'assets/images/dest_scbd_ashta_jakarta.jpg',
        mapCoord: Offset(145, 312),
      ),
    ],
  ),
];

const List<ActiveTripDayPlan> _kCustomDefaultPlans = [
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
        mapCoord: Offset(188, 182),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque',
        area: 'Central Jakarta',
        durationMin: 60,
        hours: '04:00–22:00',
        imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        mapCoord: Offset(215, 162),
      ),
      ActiveTripStop(
        id: 'cathedral',
        name: 'Jakarta Cathedral',
        area: 'Pasar Baru · Central',
        durationMin: 45,
        hours: '06:00–18:00',
        imageAsset:
            'assets/images/dest_gereja_katedral_jakarta_1797754545237.jpg',
        mapCoord: Offset(228, 178),
      ),
      ActiveTripStop(
        id: 'grand-indo',
        name: 'Grand Indonesia',
        area: 'Thamrin · Central',
        durationMin: 120,
        hours: '10:00–22:00',
        imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        mapCoord: Offset(172, 262),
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
        mapCoord: Offset(158, 108),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'West Jakarta',
        durationMin: 90,
        hours: '09:00–21:00',
        imageAsset:
            'assets/images/dest_kuliner_blok_m_jakarta_1797754548990.jpg',
        mapCoord: Offset(164, 138),
      ),
      ActiveTripStop(
        id: 'museum-macan',
        name: 'Museum MACAN',
        area: 'West Jakarta',
        durationMin: 90,
        hours: '10:00–18:00',
        imageAsset: 'assets/images/dest_museum_macan_jakarta_1797754545183.jpg',
        mapCoord: Offset(82, 218),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Dreamland',
        area: 'North Jakarta',
        durationMin: 150,
        hours: '06:00–22:00',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        mapCoord: Offset(235, 82),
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
        mapCoord: Offset(305, 385),
      ),
      ActiveTripStop(
        id: 'ragunan',
        name: 'Ragunan Zoo & Park',
        area: 'South Jakarta',
        durationMin: 120,
        hours: '07:00–16:00',
        imageAsset: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
        mapCoord: Offset(195, 425),
      ),
      ActiveTripStop(
        id: 'gbk-senayan',
        name: 'Senayan & GBK Park',
        area: 'Senayan · South',
        durationMin: 90,
        hours: '06:00–22:00',
        imageAsset:
            'assets/images/dest_hutan_kota_plataran_jakarta_1797754546790.jpg',
        mapCoord: Offset(145, 312),
      ),
      ActiveTripStop(
        id: 'pik-cove',
        name: 'PIK Avenue & Cove',
        area: 'North Coast',
        durationMin: 90,
        hours: '10:00–22:00',
        imageAsset:
            'assets/images/dest_cove_batavia_pik_jakarta_1797754573345.jpg',
        mapCoord: Offset(75, 74),
      ),
    ],
  ),
];

enum _MultiActiveTransportKey {
  transit,
  driving,
  walking,
  cycling,
}

class _MultiActiveTransportMeta {
  final _MultiActiveTransportKey key;
  final String headerLabel;
  final String costSubtitle;
  final String costLabel;
  final String connectorLabel;
  final IconData icon;
  final double timeMultiplier;

  const _MultiActiveTransportMeta({
    required this.key,
    required this.headerLabel,
    required this.costSubtitle,
    required this.costLabel,
    required this.connectorLabel,
    required this.icon,
    required this.timeMultiplier,
  });
}

const Map<_MultiActiveTransportKey, _MultiActiveTransportMeta>
    _kMultiActiveTransportMeta = {
  _MultiActiveTransportKey.transit: _MultiActiveTransportMeta(
    key: _MultiActiveTransportKey.transit,
    headerLabel: 'Transit',
    costSubtitle: 'Entry tickets + public transit',
    costLabel: 'Public Transit',
    connectorLabel: 'Public Transit',
    icon: Icons.directions_transit_rounded,
    timeMultiplier: 1.0,
  ),
  _MultiActiveTransportKey.driving: _MultiActiveTransportMeta(
    key: _MultiActiveTransportKey.driving,
    headerLabel: 'Drive',
    costSubtitle: 'Entry tickets + est. fuel & parking',
    costLabel: 'Fuel & Parking',
    connectorLabel: 'Private Car',
    icon: Icons.directions_car_rounded,
    timeMultiplier: 0.85,
  ),
  _MultiActiveTransportKey.walking: _MultiActiveTransportMeta(
    key: _MultiActiveTransportKey.walking,
    headerLabel: 'Walking',
    costSubtitle: 'Entry tickets · Rp 0 walking',
    costLabel: 'Walking',
    connectorLabel: 'Walking',
    icon: Icons.directions_walk_rounded,
    timeMultiplier: 2.5,
  ),
  _MultiActiveTransportKey.cycling: _MultiActiveTransportMeta(
    key: _MultiActiveTransportKey.cycling,
    headerLabel: 'Cycling',
    costSubtitle: 'Entry tickets · Rp 0 cycling',
    costLabel: 'Cycling',
    connectorLabel: 'Cycling',
    icon: Icons.directions_bike_rounded,
    timeMultiplier: 1.35,
  ),
};

_MultiActiveTransportKey _resolveMultiActiveTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') || m.contains('foot')) {
    return _MultiActiveTransportKey.walking;
  }
  if (m.contains('cycl') || m.contains('bicycle') || m.contains('bike')) {
    return _MultiActiveTransportKey.cycling;
  }
  if (m.contains('driv') ||
      m.contains('car') ||
      m.contains('scooter') ||
      m.contains('motor') ||
      m.contains('rental') ||
      m.contains('ride') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek')) {
    return _MultiActiveTransportKey.driving;
  }
  return _MultiActiveTransportKey.transit;
}

_MultiActiveTransportMeta _getTransportMeta(String mode) {
  return _kMultiActiveTransportMeta[_resolveMultiActiveTransport(mode)]!;
}

String _formatDuration(int mins) {
  final h = mins ~/ 60;
  final r = mins % 60;
  if (h > 0) return r > 0 ? '${h}h ${r}m' : '${h}h';
  return '${r}m';
}

int _parseRupiah(String? str) {
  if (str == null || str.toLowerCase().contains('free')) return 0;
  final digits = str.replaceAll(RegExp(r'[^\d]'), '');
  return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
}

String _formatRupiah(int amount) {
  if (amount <= 0) return 'Free';
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return 'Rp $buffer';
}

class ActiveMultiDayTripScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final String departureTime;
  final List<ActiveTripDayPlan>? dayPlans;
  final bool isCustomTrip;
  final int initialDayIdx;
  final Map<String, bool>? initialVisitedMap;
  final VoidCallback? onBack;
  final VoidCallback? onFinishTrip;
  final VoidCallback? onSaveExit;

  const ActiveMultiDayTripScreen({
    super.key,
    this.tripName = 'Jakarta Adventure',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.departureTime = '08:00',
    this.dayPlans,
    this.isCustomTrip = false,
    this.initialDayIdx = 0,
    this.initialVisitedMap,
    this.onBack,
    this.onFinishTrip,
    this.onSaveExit,
  });

  @override
  State<ActiveMultiDayTripScreen> createState() =>
      _ActiveMultiDayTripScreenState();
}

class _ActiveMultiDayTripScreenState extends State<ActiveMultiDayTripScreen> {
  int _activeDayIdx = 0;
  int _focusedLegIdx = 0;
  bool _hasSavedUpdate = false;
  final Map<String, bool> _visitedMap = <String, bool>{};

  @override
  void initState() {
    super.initState();
    if (_plans.isNotEmpty) {
      _activeDayIdx = widget.initialDayIdx.clamp(0, _plans.length - 1);
    }
    if (widget.initialVisitedMap != null) {
      _visitedMap.addAll(widget.initialVisitedMap!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _persistProgress();
      }
    });
  }

  void _persistProgress() {
    ActiveTripProgressService.instance.saveMultiDayProgress(
      tripName: widget.tripName,
      hotel: widget.hotel,
      transport: widget.transport,
      departureTime: widget.departureTime,
      dayPlans: _plans,
      isCustomTrip: widget.isCustomTrip,
      activeDayIdx: _activeDayIdx,
      visitedMap: _visitedMap,
    );
  }

  List<ActiveTripDayPlan> get _plans =>
      (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
          ? widget.dayPlans!
          : (widget.isCustomTrip ? _kCustomDefaultPlans : _kDefaultPlans);

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        tripName: widget.tripName,
        stopIds: _plans.expand((p) => p.stops.map((s) => s.id)).toList(),
      );

  String _stopFee(String id) {
    if (widget.isCustomTrip && _kCustomStopFees.containsKey(id)) {
      return _kCustomStopFees[id]!;
    }
    return _kStopFees[id] ?? SmartLoopService.formattedTicketFeeForStop(id);
  }

  _TransitGuide _transitGuideForLeg({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);

    if (toId == 'return' || toId == 'hotel') {
      if (isJakarta) {
        return widget.isCustomTrip
            ? _kCustomTransitGuides['return']!
            : _kPublicTransitGuides['return']!;
      }
      final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
        fromId: fromId,
        toId: 'hotel',
        fromName: fromName,
        toName: widget.hotel,
        city: city,
      );
      return _TransitGuide(
        how: dynamicGuide.how,
        price: dynamicGuide.price,
        transferNote: dynamicGuide.transferNote,
        rides: dynamicGuide.rides
            ?.map(
                (r) => _TransitRide(line: r.line, route: r.route, fare: r.fare))
            .toList(),
      );
    }

    if (isJakarta) {
      if (widget.isCustomTrip && _kCustomTransitGuides.containsKey(toId)) {
        return _kCustomTransitGuides[toId]!;
      }
      if (_kPublicTransitGuides.containsKey(toId)) {
        return _kPublicTransitGuides[toId]!;
      }
    }

    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromId,
      toId: toId,
      fromName: fromName,
      toName: toName,
      city: city,
    );
    return _TransitGuide(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map((r) => _TransitRide(line: r.line, route: r.route, fare: r.fare))
          .toList(),
    );
  }

  ActiveTripDayPlan get _activePlan =>
      _plans[_activeDayIdx.clamp(0, _plans.length - 1)];

  int get _totalStops {
    int count = 0;
    for (final p in _plans) {
      count += p.stops.length;
    }
    return count;
  }

  int get _doneStops {
    int done = 0;
    for (int d = 0; d < _plans.length; d++) {
      for (final s in _plans[d].stops) {
        if (_visitedMap['$d-${s.id}'] == true) done++;
      }
    }
    return done;
  }

  int get _progressPct {
    final total = _totalStops;
    if (total == 0) return 0;
    return ((_doneStops / total) * 100).round();
  }

  double get _totalDist => _plans.fold(0.0, (sum, plan) => sum + plan.distKm);

  bool _isDayComplete(int dayIdx) {
    final stops = _plans[dayIdx].stops;
    if (stops.isEmpty) return false;
    return stops.every((s) => _visitedMap['$dayIdx-${s.id}'] == true);
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(milliseconds: 2000),
        ),
      );
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _toggleStop(ActiveTripStop stop) {
    final key = '$_activeDayIdx-${stop.id}';
    final nextDone = !(_visitedMap[key] ?? false);
    setState(() {
      _visitedMap[key] = nextDone;
      _hasSavedUpdate = true;
    });
    _persistProgress();
    _showToast(
      nextDone ? 'Checked in at ${stop.name}' : 'Marked ${stop.name} upcoming',
    );
  }

  void _toggleCompleteDay() {
    final allDone = _isDayComplete(_activeDayIdx);
    final stops = _activePlan.stops;
    setState(() {
      for (final s in stops) {
        _visitedMap['$_activeDayIdx-${s.id}'] = !allDone;
      }
      _hasSavedUpdate = true;
    });
    _persistProgress();
    _showToast(
      allDone
          ? 'Reset Day ${_activePlan.day} stops'
          : 'Completed all Day ${_activePlan.day} stops!',
    );
  }

  _MultiActiveTransportMeta get _transportMeta =>
      _getTransportMeta(widget.transport);

  int _scaleLegMinutes(int baseMins) =>
      (baseMins * _transportMeta.timeMultiplier).round().clamp(4, 180);

  int _legMinutesForLeg(
    ActiveTripDayPlan plan,
    int legIdx,
    bool isReturn,
  ) {
    final city = _inferredCity;
    if (SmartLoopService.isJakartaContext(city: city) || plan.stops.isEmpty) {
      if (isReturn) return _scaleLegMinutes(14);
      final baseLegMins =
          (plan.transitMin ~/ (plan.stops.length + 1)).clamp(7, 90);
      return _scaleLegMinutes(baseLegMins);
    }
    final origin = SmartLoopService.resolveOriginCoords(widget.hotel, city);
    final fromCoord = legIdx <= 0
        ? origin
        : SmartLoopService.resolveStopCoords(
            plan.stops[legIdx - 1].id,
            area: plan.stops[legIdx - 1].area,
            city: city,
          );
    final toCoord = isReturn
        ? origin
        : SmartLoopService.resolveStopCoords(
            plan.stops[legIdx].id,
            area: plan.stops[legIdx].area,
            city: city,
          );
    final km = FuntaLocationService.haversineDistanceKm(
          fromCoord.lat,
          fromCoord.lng,
          toCoord.lat,
          toCoord.lng,
        ) *
        1.28;
    final speed = SmartLoopService.speedKmhForMode(widget.transport);
    return ((km / speed) * 60).round().clamp(5, 180);
  }

  ({int tickets, int transit, int total}) _calcPlanCost(
    ActiveTripDayPlan plan,
  ) {
    final city = _inferredCity;
    final modeKey = _transportMeta.key;
    int tickets = 0;
    int transit = 0;
    for (int i = 0; i < plan.stops.length; i++) {
      final s = plan.stops[i];
      tickets += _parseRupiah(_stopFee(s.id));
      if (modeKey == _MultiActiveTransportKey.transit) {
        final prev = i == 0 ? null : plan.stops[i - 1];
        final guide = _transitGuideForLeg(
          fromId: prev?.id ?? 'hotel',
          toId: s.id,
          fromName: prev?.name ?? widget.hotel,
          toName: s.name,
        );
        transit += _parseRupiah(guide.price);
      } else if (modeKey == _MultiActiveTransportKey.driving) {
        transit += SmartLoopService.parkingFeeIdrForStop(
          s.id,
          city: city,
          travelMode: widget.transport,
        );
      }
    }
    if (modeKey == _MultiActiveTransportKey.transit && plan.stops.isNotEmpty) {
      final last = plan.stops.last;
      final returnGuide = _transitGuideForLeg(
        fromId: last.id,
        toId: 'return',
        fromName: last.name,
        toName: widget.hotel,
      );
      transit += _parseRupiah(returnGuide.price);
    }
    return (tickets: tickets, transit: transit, total: tickets + transit);
  }

  void _handleSaveAndExit() {
    setState(() => _hasSavedUpdate = true);
    _persistProgress();
    if (widget.onSaveExit != null) {
      widget.onSaveExit!();
    } else {
      _showToast('Progress saved! Resume anytime from Home or My Trips.');
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _openLiveRoute({int focusedLeg = 0}) {
    setState(() => _focusedLegIdx = focusedLeg);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => LiveRouteNavigationScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          dayPlans: _plans,
          initialDayIdx: _activeDayIdx,
          initialLegIdx: focusedLeg,
          isCustomTrip: widget.isCustomTrip,
          onSelectionChanged: (dayIdx, legIdx) {
            if (!mounted) return;
            setState(() {
              _activeDayIdx = dayIdx;
              _focusedLegIdx = legIdx;
            });
            _persistProgress();
          },
          onCheckInStop: (dayIdx, stopId) {
            if (!mounted) return;
            setState(() {
              _visitedMap['$dayIdx-$stopId'] = true;
              _hasSavedUpdate = true;
            });
            _persistProgress();
            _showToast('Checked in stop!');
          },
          onBack: () => Navigator.of(routeCtx).pop(),
          onFinishTrip: () {
            Navigator.of(routeCtx).pop();
            _openTripCompleted();
          },
        ),
      ),
    );
  }

  void _openTripCompleted() {
    ActiveTripProgressService.instance.markMultiDayCompleted();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (completedCtx) => TripCompletedScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          dayPlans: _plans,
          visitedMap: Map<String, bool>.from(_visitedMap),
          isCustomTrip: widget.isCustomTrip,
          onBack: () {
            Navigator.of(completedCtx).pop();
            if (mounted) {
              _persistProgress();
            }
          },
          onMyTrips: () {
            Navigator.of(completedCtx).pop();
            if (widget.onFinishTrip != null) {
              widget.onFinishTrip!();
            } else {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
          onPlanNextTrip: () {
            Navigator.of(completedCtx).push(
              MaterialPageRoute<void>(
                builder: (_) => const PlanFirstTripScreen(
                  isFirstTrip: false,
                  initialTripName: 'My Next Adventure',
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openLiveMap({int focusedLeg = 0}) {
    _openLiveRoute(focusedLeg: focusedLeg);
  }

  int _nextUnvisitedDayLegIdx() {
    final stops = _activePlan.stops;
    for (int i = 0; i < stops.length; i++) {
      if (_visitedMap['$_activeDayIdx-${stops[i].id}'] != true) return i;
    }
    return stops.length;
  }

  Future<void> _openGoogleMapsDayRoute() async {
    final stops = _activePlan.stops;
    await launchGoogleMapsCircularRoute(
      context,
      hotel: widget.hotel,
      stops: stops.map((s) => (id: s.id, name: s.name)).toList(),
      transport: widget.transport,
      activeLegIdx: _nextUnvisitedDayLegIdx(),
      city: _inferredCity,
    );
  }

  Future<void> _openGoogleMapsLeg(int legIdx) async {
    final stops = _activePlan.stops;
    if (stops.isEmpty) {
      await _openGoogleMapsDayRoute();
      return;
    }
    final isReturn = legIdx >= stops.length;
    final fromStop = legIdx <= 0 ? null : stops[legIdx - 1];
    final toStop = isReturn ? null : stops[legIdx];

    await launchGoogleMapsLeg(
      context,
      fromId: fromStop == null ? 'hotel' : fromStop.id,
      fromName: fromStop == null ? widget.hotel : fromStop.name,
      toId: toStop == null ? 'hotel' : toStop.id,
      toName: toStop == null ? widget.hotel : toStop.name,
      transport: widget.transport,
      city: _inferredCity,
    );
  }

  // ignore: unused_element
  void _showLiveMapSheet({int focusedLeg = 0}) {
    setState(() => _focusedLegIdx = focusedLeg);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final plan = _activePlan;
            final dayDone = plan.stops
                .where((s) => _visitedMap['$_activeDayIdx-${s.id}'] == true)
                .length;

            return Container(
              decoration: const BoxDecoration(
                color: FuntaColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.of(ctx).padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Day ${plan.day} · ${plan.theme}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            Text(
                              '$dayDone of ${plan.stops.length} visited · ${plan.distKm.toStringAsFixed(1)} km · ${widget.transport}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: FuntaColors.onSurface,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: FuntaColors.surfaceContainerLow,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSegmentedDayBar(
                    onTap: (idx) {
                      setState(() => _activeDayIdx = idx);
                      setModalState(() {});
                    },
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 260,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.3),
                        ),
                      ),
                      child: CustomPaint(
                        painter: _ActiveRouteMapPainter(
                          hotelCoord: _kHotelCoord,
                          stops: plan.stops,
                          visitedIds: {
                            for (final s in plan.stops)
                              if (_visitedMap['$_activeDayIdx-${s.id}'] == true)
                                s.id,
                          },
                          focusedIdx: _focusedLegIdx,
                          drawBay: SmartLoopService.isJakartaContext(
                            city: _inferredCity,
                          ),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 132),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: plan.stops.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (_, idx) {
                        final s = plan.stops[idx];
                        final isDone =
                            _visitedMap['$_activeDayIdx-${s.id}'] == true;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? const Color(0xFF1F8A52)
                                      : FuntaColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  isDone ? '✓' : '${idx + 1}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isDone ? 'Visited' : 'Upcoming',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.primary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openFinishDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: FuntaColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: FuntaColors.primaryFixed,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.task_alt_rounded,
              size: 28,
              color: FuntaColors.primary,
            ),
          ),
          title: Text(
            _progressPct == 100 ? 'Trip Completed!' : 'Wrap Up Your Trip?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          content: Text(
            'You visited $_doneStops of $_totalStops stops across ${_plans.length} days (${_totalDist.toStringAsFixed(1)} km total loop).',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Keep Going'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                _openTripCompleted();
              },
              style: FilledButton.styleFrom(
                backgroundColor: FuntaColors.primaryContainer,
                foregroundColor: FuntaColors.onPrimaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Done & Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final plan = _activePlan;
    final dayDone = plan.stops
        .where((s) => _visitedMap['$_activeDayIdx-${s.id}'] == true)
        .length;
    final allDayDone = _isDayComplete(_activeDayIdx);
    final modeMeta = _transportMeta;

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
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _handleBack,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: FuntaColors.onSurface,
                            size: 22,
                          ),
                          tooltip: widget.isCustomTrip
                              ? 'Back to Itinerary'
                              : 'Back to Picked For You',
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                widget.isCustomTrip
                                    ? 'Active Custom Trip'
                                    : 'Active Multi-Day Trip',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                '${widget.tripName} · ${modeMeta.headerLabel} · Live',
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
                            'Live',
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
                  padding: EdgeInsets.fromLTRB(24, 16, 24, 148 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroProgressCard(),
                      const SizedBox(height: 16),
                      _buildCostSummaryCard(plan),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Day ${plan.day} · ${plan.theme}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _toggleCompleteDay,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              allDayDone ? 'Reset Day' : 'Mark Day Done',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildSegmentedDayBar(
                        onTap: (idx) {
                          setState(() {
                            _activeDayIdx = idx;
                            _hasSavedUpdate = true;
                          });
                          _persistProgress();
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildStartAnchorCard(),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Today's Check-In Stops",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            '$dayDone of ${plan.stops.length} visited',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (int i = 0; i < plan.stops.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _buildTransitConnector(
                          labelText: i == 0
                              ? 'Stay → Stop 1'
                              : 'Stop $i → Stop ${i + 1}',
                          timeText: '${_legMinutesForLeg(plan, i, false)} min',
                          guide: _transitGuideForLeg(
                            fromId: i == 0 ? 'hotel' : plan.stops[i - 1].id,
                            toId: plan.stops[i].id,
                            fromName:
                                i == 0 ? widget.hotel : plan.stops[i - 1].name,
                            toName: plan.stops[i].name,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildStopCheckInCard(plan.stops[i], i),
                      ],
                      const SizedBox(height: 12),
                      _buildTransitConnector(
                        labelText: 'Stop ${plan.stops.length} → Return',
                        timeText:
                            '${_legMinutesForLeg(plan, plan.stops.length, true)} min',
                        guide: _transitGuideForLeg(
                          fromId: plan.stops.isNotEmpty
                              ? plan.stops.last.id
                              : 'return',
                          toId: 'return',
                          fromName: plan.stops.isNotEmpty
                              ? plan.stops.last.name
                              : 'Last Stop',
                          toName: widget.hotel,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildReturnAnchorCard(),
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
              decoration: BoxDecoration(
                color: FuntaColors.surface.withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
              ),
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Day ${_activeDayIdx + 1} of ${_plans.length} · $_doneStops of $_totalStops stops visited',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.cloud_done_rounded,
                        size: 14,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _hasSavedUpdate
                            ? 'Saved · Resume anytime'
                            : (_doneStops == _totalStops && _totalStops > 0
                                ? 'All done · Auto-saved'
                                : 'Auto-saved'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _handleSaveAndExit,
                        icon: const Icon(
                          Icons.pause_circle_outline_rounded,
                          size: 17,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                        label: const Text(
                          'Save & Exit',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: FuntaColors.surfaceContainerLow,
                          side: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => _openLiveMap(),
                        icon: const Icon(
                          Icons.navigation_rounded,
                          size: 17,
                          color: FuntaColors.primary,
                        ),
                        label: const Text(
                          'Live Map',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: FuntaColors.surfaceContainerLowest,
                          side: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _openFinishDialog,
                          style: FilledButton.styleFrom(
                            backgroundColor: FuntaColors.primaryContainer,
                            foregroundColor: FuntaColors.onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            elevation: 4,
                            shadowColor: const Color(0x28202033),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  'Finish Trip',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.task_alt_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroProgressCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.isCustomTrip
                          ? '${_plans.length}-Day Custom Loop'
                          : '${_plans.length}-Day Circular Loop',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$_doneStops / $_totalStops Visited',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Enjoy your ${widget.tripName}',
            style: const TextStyle(
              fontSize: 20,
              height: 1.25,
              letterSpacing: -0.2,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.trip_origin_rounded,
                size: 16,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Circular from ${widget.hotel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overall Trip Progress',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                ),
              ),
              Text(
                '$_progressPct%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: _totalStops > 0 ? _doneStops / _totalStops : 0,
              minHeight: 8,
              backgroundColor: const Color(0x4D0E006A),
              valueColor: const AlwaysStoppedAnimation<Color>(
                FuntaColors.tertiaryFixedDim,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile('${_plans.length} Days', 'Itinerary'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                    '$_doneStops / $_totalStops', 'Stops Done'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  '${_totalDist.toStringAsFixed(1)} km',
                  'Total Loop',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x400E006A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostSummaryCard(ActiveTripDayPlan plan) {
    final dayCost = _calcPlanCost(plan);
    final grandTotal = _plans.fold<int>(
      0,
      (sum, p) => sum + _calcPlanCost(p).total,
    );
    final modeMeta = _transportMeta;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 19,
                  color: FuntaColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estimated Trip Cost',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      modeMeta.costSubtitle,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatRupiah(dayCost.total),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  Text(
                    'DAY ${plan.day} EST.',
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.confirmation_number_outlined,
                        size: 14,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 4),
                      const Expanded(
                        child: Text(
                          'Tickets',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatRupiah(dayCost.tickets),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        modeMeta.icon,
                        size: 14,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          modeMeta.costLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatRupiah(dayCost.transit),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: FuntaColors.primary.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total (${_plans.length} Days Estimate)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onPrimaryFixedVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatRupiah(grandTotal),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedDayBar({required ValueChanged<int> onTap}) {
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
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == _activeDayIdx
                        ? FuntaColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: i == _activeDayIdx
                        ? const [
                            BoxShadow(
                              color: Color(0x18202033),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Day ${_plans[i].day}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: i == _activeDayIdx
                              ? FuntaColors.onPrimary
                              : FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      if (_isDayComplete(i)) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: i == _activeDayIdx
                              ? FuntaColors.onPrimary
                              : FuntaColors.primary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStartAnchorCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.hotel_rounded,
              size: 19,
              color: FuntaColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEPART ${widget.departureTime}',
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
                Text(
                  widget.hotel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: _openGoogleMapsDayRoute,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Google Maps',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransitConnector({
    required String labelText,
    required String timeText,
    required _TransitGuide guide,
  }) {
    final modeMeta = _transportMeta;
    final icon = modeMeta.icon;
    final showPublicDetails = modeMeta.key == _MultiActiveTransportKey.transit;
    final rides = guide.rides;
    final hasMultiRides =
        showPublicDetails && rides != null && rides.length > 1;

    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 2,
              margin: EdgeInsets.symmetric(vertical: showPublicDetails ? 2 : 0),
              decoration: BoxDecoration(
                color: FuntaColors.primary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: hasMultiRides
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.swap_calls_rounded,
                                      size: 12,
                                      color: FuntaColors.onPrimaryFixedVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${rides.length} Rides · ${rides.length - 1} Transfer',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            FuntaColors.onPrimaryFixedVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.tertiaryFixed
                                      .withValues(alpha: 0.85),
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.primaryFixed,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  timeText,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onPrimaryFixedVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          for (int rIdx = 0; rIdx < rides.length; rIdx++) ...[
                            if (rIdx > 0) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 24,
                                  top: 2,
                                  bottom: 2,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.sync_alt_rounded,
                                      size: 13,
                                      color: FuntaColors.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        guide.transferNote ?? 'Transfer',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.primary,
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
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainerLowest
                                    .withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: FuntaColors.outlineVariant
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    margin: const EdgeInsets.only(top: 1),
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      color: FuntaColors.primaryFixed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${rIdx + 1}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            FuntaColors.onPrimaryFixedVariant,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rides[rIdx].line,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            height: 1.2,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          rides[rIdx].route,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            height: 1.2,
                                            fontWeight: FontWeight.w500,
                                            color: FuntaColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: rides[rIdx].fare == 'Included'
                                          ? FuntaColors.primaryFixed
                                              .withValues(alpha: 0.8)
                                          : FuntaColors.tertiaryFixed
                                              .withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      rides[rIdx].fare,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: rides[rIdx].fare == 'Included'
                                            ? FuntaColors.onPrimaryFixedVariant
                                            : FuntaColors.onTertiaryFixed,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  : showPublicDetails
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: FuntaColors.outlineVariant
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 15,
                                    color: FuntaColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      labelText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FuntaColors.tertiaryFixed
                                          .withValues(alpha: 0.8),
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
                                  Text(
                                    timeText,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                guide.how ?? '',
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.35,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: FuntaColors.outlineVariant
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(icon, size: 15, color: FuntaColors.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: labelText,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' · ${modeMeta.connectorLabel}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: FuntaColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                timeText,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopCheckInCard(ActiveTripStop stop, int idx) {
    final isDone = _visitedMap['$_activeDayIdx-${stop.id}'] == true;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDone
            ? FuntaColors.surfaceContainerLow
            : FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDone
              ? FuntaColors.primary.withValues(alpha: 0.3)
              : FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: isDone
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F202033),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isDone ? FuntaColors.primary : FuntaColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  isDone ? '✓' : '${idx + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isDone
                        ? FuntaColors.onPrimary
                        : FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Stop ${idx + 1} · ${_formatDuration(stop.durationMin)}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDone ? FuntaColors.primary : FuntaColors.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDone
                      ? FuntaColors.primaryFixed
                      : FuntaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isDone ? 'Visited' : 'Upcoming',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isDone
                        ? FuntaColors.onPrimaryFixedVariant
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(
                opacity: isDone ? 0.8 : 1.0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 80,
                    height: 80,
                    color: FuntaColors.surfaceContainer,
                    child: Image.asset(
                      stop.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.landscape_outlined,
                          color: FuntaColors.outline,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        decorationColor:
                            FuntaColors.primary.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${stop.area} · Open ${stop.hours}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 12,
                            color: FuntaColors.onPrimaryFixedVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _stopFee(stop.id) == 'Free'
                                ? 'Free Entry'
                                : 'Entry ${_stopFee(stop.id)}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Material(
                          color: isDone
                              ? FuntaColors.primary
                              : FuntaColors.primaryFixed,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => _toggleStop(stop),
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 14,
                                    color: isDone
                                        ? FuntaColors.onPrimary
                                        : FuntaColors.onPrimaryFixedVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isDone ? 'Visited' : 'Check In',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDone
                                          ? FuntaColors.onPrimary
                                          : FuntaColors.onPrimaryFixedVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Material(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => _openGoogleMapsLeg(idx),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.directions_rounded,
                                    size: 14,
                                    color: FuntaColors.primary,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Directions',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReturnAnchorCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FuntaColors.tertiaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.flag_rounded,
              size: 19,
              color: FuntaColors.onTertiaryFixed,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isCustomTrip
                      ? 'RETURN LOOP · 18:30'
                      : 'RETURN LOOP · 19:30',
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Back at ${widget.hotel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => _openGoogleMapsLeg(_activePlan.stops.length),
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Directions',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveRouteMapPainter extends CustomPainter {
  final Offset hotelCoord;
  final List<ActiveTripStop> stops;
  final Set<String> visitedIds;
  final int focusedIdx;
  final bool drawBay;

  const _ActiveRouteMapPainter({
    required this.hotelCoord,
    required this.stops,
    required this.visitedIds,
    required this.focusedIdx,
    this.drawBay = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 380;
    final sy = size.height / 460;
    Offset mapPt(Offset p) => Offset(p.dx * sx, p.dy * sy);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFECE8FF),
    );

    if (drawBay) {
      final bayPath = Path()
        ..moveTo(0, 45 * sy)
        ..quadraticBezierTo(120 * sx, 62 * sy, 240 * sx, 38 * sy)
        ..quadraticBezierTo(310 * sx, 26 * sy, 380 * sx, 52 * sy)
        ..lineTo(380 * sx, 0)
        ..lineTo(0, 0)
        ..close();
      canvas.drawPath(bayPath, Paint()..color = const Color(0xFFD7D2FF));
    }

    final roadPaint = Paint()
      ..color = FuntaColors.onPrimary.withValues(alpha: 0.65)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
        mapPt(const Offset(40, 0)), mapPt(const Offset(65, 460)), roadPaint);
    canvas.drawLine(
        mapPt(const Offset(140, 0)), mapPt(const Offset(165, 460)), roadPaint);
    canvas.drawLine(
        mapPt(const Offset(240, 0)), mapPt(const Offset(265, 460)), roadPaint);
    canvas.drawLine(
        mapPt(const Offset(330, 0)), mapPt(const Offset(345, 460)), roadPaint);
    canvas.drawLine(
        mapPt(const Offset(0, 120)), mapPt(const Offset(380, 108)), roadPaint);
    canvas.drawLine(
        mapPt(const Offset(0, 220)), mapPt(const Offset(380, 210)), roadPaint);
    canvas.drawLine(
        mapPt(const Offset(0, 320)), mapPt(const Offset(380, 305)), roadPaint);
    canvas.drawLine(
        mapPt(const Offset(0, 405)), mapPt(const Offset(380, 398)), roadPaint);

    final routePoints = <Offset>[
      mapPt(hotelCoord),
      ...stops.map((s) => mapPt(s.mapCoord)),
      mapPt(hotelCoord),
    ];
    final loopPath = Path()..addPolygon(routePoints, true);
    canvas.drawPath(
      loopPath,
      Paint()
        ..color = FuntaColors.primary.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      loopPath,
      Paint()
        ..color = FuntaColors.primary
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    final hPt = mapPt(hotelCoord);
    canvas.drawCircle(hPt, 13, Paint()..color = FuntaColors.tertiaryFixed);
    canvas.drawCircle(
      hPt,
      13,
      Paint()
        ..color = FuntaColors.onPrimary
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke,
    );
    _drawCenteredText(canvas, hPt, 'H', FuntaColors.onTertiaryFixed, 11);

    for (int i = 0; i < stops.length; i++) {
      final s = stops[i];
      final pt = mapPt(s.mapCoord);
      final isDone = visitedIds.contains(s.id);
      if (i == focusedIdx) {
        canvas.drawCircle(
          pt,
          19,
          Paint()..color = FuntaColors.primary.withValues(alpha: 0.2),
        );
      }
      canvas.drawCircle(
        pt,
        12,
        Paint()..color = isDone ? const Color(0xFF1F8A52) : FuntaColors.primary,
      );
      canvas.drawCircle(
        pt,
        12,
        Paint()
          ..color = FuntaColors.onPrimary
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke,
      );
      _drawCenteredText(
        canvas,
        pt,
        isDone ? '✓' : '${i + 1}',
        FuntaColors.onPrimary,
        11,
      );
    }
  }

  void _drawCenteredText(
    Canvas canvas,
    Offset center,
    String text,
    Color color,
    double fontSize,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _ActiveRouteMapPainter oldDelegate) {
    return oldDelegate.stops != stops ||
        oldDelegate.visitedIds != visitedIds ||
        oldDelegate.focusedIdx != focusedIdx;
  }
}
