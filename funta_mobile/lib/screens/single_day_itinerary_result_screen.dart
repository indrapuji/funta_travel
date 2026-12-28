import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../repositories/funta_api_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_single_day_trip_screen.dart';
import 'edit_single_day_trip_screen.dart';
import 'single_day_choose_destinations_screen.dart';
import 'single_day_create_trip_screen.dart';
import 'single_day_route_map_screen.dart';

const Color _kOnPrimaryFixed = Color(0xFF0E006A);
const Color _kSecondaryFixed = Color(0xFFE4DFFF);
const Color _kOnSecondaryFixedVariant = Color(0xFF3F2FAF);
const Color _kSurfaceContainerHigh = Color(0xFFE8E5FF);

class _SingleDayStopDetailMeta {
  final String area;
  final String fee;
  final String ticketNote;
  final String desc;
  final String tip;
  final List<String> highlights;

  const _SingleDayStopDetailMeta({
    required this.area,
    required this.fee,
    required this.ticketNote,
    required this.desc,
    required this.tip,
    required this.highlights,
  });
}

class _SingleDayTransitRide {
  final String line;
  final String route;
  final String fare;

  const _SingleDayTransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class _SingleDayTransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<_SingleDayTransitRide>? rides;

  const _SingleDayTransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

const Map<String, _SingleDayStopDetailMeta> _kSingleStopDetails = {
  'monas': _SingleDayStopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Rp 15.000',
    ticketNote:
        'Park & museum entry Rp 15.000 · Top deck (Pelataran Puncak) Rp 24.000.',
    desc:
        'Indonesia’s 132m independence monument at Merdeka Square with a history museum and panoramic observation deck.',
    tip: 'Cool morning breeze & clear skyline views',
    highlights: ['Skyline View', 'History Museum', 'Morning Breeze'],
  ),
  'istiqlal': _SingleDayStopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry for all visitors · Modest attire & shoe bag provided at gate.',
    desc:
        'Southeast Asia’s largest mosque paired across the street with Neo-Gothic Jakarta Cathedral via the Tunnel of Friendship.',
    tip: 'Iconic landmark with free guided visitor tours',
    highlights: ['Twin Landmarks', 'Free Entry', 'Guided Tour'],
  ),
  'cathedral': _SingleDayStopDetailMeta(
    area: 'Pasar Baru · Central',
    fee: 'Free',
    ticketNote:
        'Free entry outside service hours · Heritage museum inside courtyard.',
    desc:
        '1901 Neo-Gothic Roman Catholic cathedral connected to Istiqlal Mosque via the Tunnel of Friendship.',
    tip: 'Neo-Gothic twin spires across from Istiqlal',
    highlights: ['Architecture', 'Free Entry', 'Tunnel of Friendship'],
  ),
  'grand-indo': _SingleDayStopDetailMeta(
    area: 'Thamrin · Central',
    fee: 'Free',
    ticketNote:
        'Free mall & Bundaran HI skybridge access · Dining & shopping pay-as-you-go.',
    desc:
        'Flagship lifestyle mall overlooking the iconic Bundaran HI fountain and MRT hub.',
    tip: 'Sunset city lights right next to your stay',
    highlights: ['Bundaran HI View', 'Dining Hub', 'MRT Direct'],
  ),
  'kota-tua': _SingleDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Square is free · Fatahillah & Wayang Museums Rp 5.000–Rp 10.000.',
    desc:
        'Historic 17th-century Dutch colonial square surrounded by museums, vintage bikes, and Cafe Batavia.',
    tip: 'Colonial heritage walk & Cafe Batavia lunch',
    highlights: ['Colonial Square', 'Cafe Batavia', 'Museums'],
  ),
  'glodok': _SingleDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry · Traditional snacks & kopi average Rp 20.000–Rp 50.000.',
    desc:
        'Jakarta’s oldest Chinatown famous for Petak Sembilan market, Kopi Es Tak Kie, and heritage temples.',
    tip: 'Authentic Kopi Es Tak Kie & street snacks',
    highlights: ['Kopi Es Tak Kie', 'Petak Enam', 'Culinary'],
  ),
  'museum-macan': _SingleDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Rp 70.000',
    ticketNote:
        'Weekday adult Rp 70.000 · Weekend Rp 90.000 (timed entry via QRIS/online).',
    desc:
        'Indonesia’s premier contemporary art museum featuring Yayoi Kusama’s Infinity Mirrored Room and rotating exhibitions.',
    tip: 'Air-conditioned modern art & Infinity Room',
    highlights: ['Contemporary Art', 'Air-Conditioned', 'Photo Spot'],
  ),
  'ancol': _SingleDayStopDetailMeta(
    area: 'North Jakarta',
    fee: 'Rp 30.000',
    ticketNote:
        'Ancol gate ticket Rp 30.000 per person · Beachfront promenade included.',
    desc:
        'North Jakarta’s waterfront recreation bay with seaside boardwalks, sunset piers, and seafood dining.',
    tip: 'Golden hour sea breeze & beachfront dining',
    highlights: ['Sunset Pier', 'Sea Breeze', 'Waterfront Dining'],
  ),
  'taman-mini': _SingleDayStopDetailMeta(
    area: 'East Jakarta',
    fee: 'Rp 35.000',
    ticketNote:
        'Gate ticket Rp 35.000 · Cable car & museum pavilions Rp 15.000–Rp 50.000.',
    desc:
        'Expansive cultural park showcasing traditional architecture and heritage from all 38 Indonesian provinces.',
    tip: 'See all 38 Indonesian provinces in one loop',
    highlights: ['38 Pavilions', 'Cable Car', 'Cultural Park'],
  ),
  'ragunan': _SingleDayStopDetailMeta(
    area: 'South Jakarta',
    fee: 'Rp 4.000',
    ticketNote:
        'Park entry Rp 4.000 via JakCard · Schmutzer Primate Center Rp 7.500.',
    desc:
        '140-hectare tropical urban forest and wildlife park in South Jakarta.',
    tip: 'Lush rainforest canopy & morning wildlife',
    highlights: ['Rainforest Canopy', 'Family Friendly', 'Budget Entry'],
  ),
  'gbk-senayan': _SingleDayStopDetailMeta(
    area: 'Senayan · South',
    fee: 'Free',
    ticketNote:
        'Free public park & jogging track · Adjacent to Senayan cafes & malls.',
    desc:
        'Jakarta’s iconic sports & green urban park surrounded by Senayan dining and MRT stations.',
    tip: 'Shaded city park & MRT-connected dining',
    highlights: ['Urban Park', 'MRT Direct', 'Sunset Walk'],
  ),
  'pik-cove': _SingleDayStopDetailMeta(
    area: 'North Coast',
    fee: 'Free',
    ticketNote:
        'Free waterfront promenade · Dining & sunset decks pay-as-you-go.',
    desc:
        'Trendy seaside boardwalk in Pantai Indah Kapuk with oceanfront cafes and evening breeze.',
    tip: 'Seaside boardwalk & sunset dining spot',
    highlights: ['Waterfront', 'Evening Breeze', 'Cafes'],
  ),
};

const Map<String, _SingleDayTransitGuide> _kSinglePublicTransitGuides = {
  'monas': _SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': _SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'cathedral': _SingleDayTransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'grand-indo': _SingleDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'kota-tua': _SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'glodok': _SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'museum-macan': _SingleDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'ancol': _SingleDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': _SingleDayTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _SingleDayTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'ragunan': _SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'gbk-senayan': _SingleDayTransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': _SingleDayTransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      _SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      _SingleDayTransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'return': _SingleDayTransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

String _fmtTimeMin(int min) {
  final h = (min ~/ 60) % 24;
  final m = min % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

String _fmtDurationMin(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  return m > 0 ? '${h}h ${m}m' : '${h}h';
}

int _parseIdrAmount(String? raw) {
  if (raw == null || raw.toLowerCase().contains('free')) return 0;
  final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
  return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
}

String _formatIdrAmount(int amount) {
  if (amount <= 0) return 'Free';
  final digits = amount.toString();
  final buf = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buf.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) {
      buf.write('.');
    }
  }
  return 'Rp $buf';
}

enum _ItineraryTransportKey { driving, transit, cycling, walking }

_ItineraryTransportKey _resolveItineraryTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') ||
      m.contains('foot') ||
      m.contains('jalan') ||
      m.contains('pedestrian')) {
    return _ItineraryTransportKey.walking;
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return _ItineraryTransportKey.cycling;
  }
  if (m.contains('transit') ||
      m.contains('public') ||
      m.contains('mrt') ||
      m.contains('transjakarta') ||
      m.contains('bus') ||
      m.contains('train') ||
      m.contains('rail') ||
      m.contains('krl') ||
      m.contains('lrt') ||
      m.contains('commuter') ||
      m.contains('shuttle')) {
    return _ItineraryTransportKey.transit;
  }
  if (m.contains('driv') ||
      RegExp(r'\bcar\b').hasMatch(m) ||
      m.contains('rental') ||
      m.contains('mobil') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek') ||
      m.contains('ride')) {
    return _ItineraryTransportKey.driving;
  }
  return _ItineraryTransportKey.transit;
}

class _SingleDayModeLegGuide {
  final String title;
  final String subtitle;
  final String price;
  final int priceAmount;
  final int minutes;
  final bool isWalk;

  const _SingleDayModeLegGuide({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.priceAmount,
    required this.minutes,
    this.isWalk = false,
  });
}

const Map<String, _SingleDayModeLegGuide> _kDrivingLegGuides = {
  'monas': _SingleDayModeLegGuide(
    title: 'Via Jl. M. H. Thamrin',
    subtitle: 'Park at IRTI Monas',
    price: 'Rp 10.000',
    priceAmount: 10000,
    minutes: 9,
  ),
  'istiqlal': _SingleDayModeLegGuide(
    title: 'Via Jl. Medan Merdeka',
    subtitle: 'Istiqlal East Gate Parking',
    price: 'Rp 10.000',
    priceAmount: 10000,
    minutes: 15,
  ),
  'cathedral': _SingleDayModeLegGuide(
    title: 'Cross Jl. Katedral',
    subtitle: 'Cathedral Courtyard Parking',
    price: 'Rp 5.000',
    priceAmount: 5000,
    minutes: 9,
  ),
  'grand-indo': _SingleDayModeLegGuide(
    title: 'Via Jl. Medan Merdeka',
    subtitle: 'Grand Indonesia B1 / Valet',
    price: 'Rp 15.000',
    priceAmount: 15000,
    minutes: 13,
  ),
  'return': _SingleDayModeLegGuide(
    title: 'Via Jl. M. H. Thamrin',
    subtitle: 'Hotel Basement Parking',
    price: 'Included',
    priceAmount: 0,
    minutes: 13,
  ),
};

const Map<String, _SingleDayModeLegGuide> _kCyclingLegGuides = {
  'monas': _SingleDayModeLegGuide(
    title: 'Thamrin Protected Bike Lane',
    subtitle: 'Bike racks at Monas North Gate · Flat +4m',
    price: 'Free',
    priceAmount: 0,
    minutes: 10,
  ),
  'istiqlal': _SingleDayModeLegGuide(
    title: 'Medan Merdeka Bike Path',
    subtitle: 'Shaded lane · Lock near Istiqlal Gate',
    price: 'Free',
    priceAmount: 0,
    minutes: 13,
  ),
  'cathedral': _SingleDayModeLegGuide(
    title: 'Jl. Katedral Bike Lane',
    subtitle: '2 min roll across · Courtyard bike stand',
    price: 'Free',
    priceAmount: 0,
    minutes: 10,
  ),
  'grand-indo': _SingleDayModeLegGuide(
    title: 'Sudirman–Thamrin Bike Lane',
    subtitle: 'East Mall lobby bike parking & water refill',
    price: 'Free',
    priceAmount: 0,
    minutes: 13,
  ),
  'return': _SingleDayModeLegGuide(
    title: 'Thamrin Protected Bike Lane',
    subtitle: 'Return to hotel lobby bike storage',
    price: 'Free',
    priceAmount: 0,
    minutes: 12,
  ),
};

const Map<String, _SingleDayModeLegGuide> _kWalkingLegGuides = {
  'monas': _SingleDayModeLegGuide(
    title: 'Thamrin Shaded Sidewalk',
    subtitle: '~2,400 steps · Wide pedestrian boulevard',
    price: 'Free',
    priceAmount: 0,
    minutes: 22,
    isWalk: true,
  ),
  'istiqlal': _SingleDayModeLegGuide(
    title: 'Merdeka Timur Walk',
    subtitle: '~2,800 steps · Shaded park crossing',
    price: 'Free',
    priceAmount: 0,
    minutes: 30,
    isWalk: true,
  ),
  'cathedral': _SingleDayModeLegGuide(
    title: 'Tunnel of Friendship',
    subtitle: '~350 steps · Air-conditioned underpass',
    price: 'Free',
    priceAmount: 0,
    minutes: 4,
    isWalk: true,
  ),
  'grand-indo': _SingleDayModeLegGuide(
    title: 'Thamrin Skybridge Walk',
    subtitle: '~3,200 steps · Covered pedestrian bridges',
    price: 'Free',
    priceAmount: 0,
    minutes: 30,
    isWalk: true,
  ),
  'return': _SingleDayModeLegGuide(
    title: 'Bundaran HI Promenade',
    subtitle: '~1,600 steps · Return to hotel lobby',
    price: 'Free',
    priceAmount: 0,
    minutes: 18,
    isWalk: true,
  ),
};

bool _isPublicTransitMode(String mode) =>
    _resolveItineraryTransport(mode) == _ItineraryTransportKey.transit;

IconData _modeTransportIcon(String mode) {
  switch (_resolveItineraryTransport(mode)) {
    case _ItineraryTransportKey.driving:
      return Icons.directions_car_rounded;
    case _ItineraryTransportKey.cycling:
      return Icons.directions_bike_rounded;
    case _ItineraryTransportKey.walking:
      return Icons.directions_walk_rounded;
    case _ItineraryTransportKey.transit:
      return Icons.directions_transit_rounded;
  }
}

class _ItineraryModeMeta {
  final _ItineraryTransportKey key;
  final String displayLabel;
  final String headerTitle;
  final String headerSubtitleSuffix;
  final IconData heroBadgeIcon;
  final String heroBadgeLabel;
  final String heroStopsSubtitle;
  final String heroTravelLabel;
  final double baseDistKm;
  final double distPerStopKm;
  final int heroTravelBaseMin;
  final int heroTravelPerStopMin;
  final String costSubtitle;
  final IconData costTileIcon;
  final String costTileLabel;
  final String readyLabel;

  const _ItineraryModeMeta({
    required this.key,
    required this.displayLabel,
    required this.headerTitle,
    required this.headerSubtitleSuffix,
    required this.heroBadgeIcon,
    required this.heroBadgeLabel,
    required this.heroStopsSubtitle,
    required this.heroTravelLabel,
    required this.baseDistKm,
    required this.distPerStopKm,
    required this.heroTravelBaseMin,
    required this.heroTravelPerStopMin,
    required this.costSubtitle,
    required this.costTileIcon,
    required this.costTileLabel,
    required this.readyLabel,
  });
}

const Map<_ItineraryTransportKey, _ItineraryModeMeta> _kItineraryModeMeta = {
  _ItineraryTransportKey.driving: _ItineraryModeMeta(
    key: _ItineraryTransportKey.driving,
    displayLabel: 'Driving',
    headerTitle: 'Your 1-Day Custom Trip',
    headerSubtitleSuffix: 'Driving',
    heroBadgeIcon: Icons.directions_car_rounded,
    heroBadgeLabel: 'Driving 1-Day Loop',
    heroStopsSubtitle: 'Custom Route',
    heroTravelLabel: 'Est. Travel',
    baseDistKm: 4.8,
    distPerStopKm: 2.4,
    heroTravelBaseMin: 11,
    heroTravelPerStopMin: 7,
    costSubtitle: 'Entry tickets + est. parking',
    costTileIcon: Icons.local_parking_rounded,
    costTileLabel: 'Parking',
    readyLabel: 'Ready to go',
  ),
  _ItineraryTransportKey.transit: _ItineraryModeMeta(
    key: _ItineraryTransportKey.transit,
    displayLabel: 'Transit',
    headerTitle: 'Your 1-Day Transit Trip',
    headerSubtitleSuffix: '1 Day',
    heroBadgeIcon: Icons.verified_rounded,
    heroBadgeLabel: 'Transit 1-Day Loop',
    heroStopsSubtitle: 'Transit Route',
    heroTravelLabel: 'Est. Travel',
    baseDistKm: 4.8,
    distPerStopKm: 2.4,
    heroTravelBaseMin: 18,
    heroTravelPerStopMin: 7,
    costSubtitle: 'Entry tickets + public transit',
    costTileIcon: Icons.directions_transit_rounded,
    costTileLabel: 'Transit',
    readyLabel: 'Ready to go',
  ),
  _ItineraryTransportKey.cycling: _ItineraryModeMeta(
    key: _ItineraryTransportKey.cycling,
    displayLabel: 'Cycling',
    headerTitle: 'Your 1-Day Custom Trip',
    headerSubtitleSuffix: 'Cycling',
    heroBadgeIcon: Icons.directions_bike_rounded,
    heroBadgeLabel: 'Cycling 1-Day Loop',
    heroStopsSubtitle: 'Custom Route',
    heroTravelLabel: 'Est. Ride',
    baseDistKm: 4.4,
    distPerStopKm: 2.2,
    heroTravelBaseMin: 16,
    heroTravelPerStopMin: 9,
    costSubtitle: 'Entry tickets · Rp 0 cycling',
    costTileIcon: Icons.directions_bike_rounded,
    costTileLabel: 'Cycling',
    readyLabel: 'Ready to ride',
  ),
  _ItineraryTransportKey.walking: _ItineraryModeMeta(
    key: _ItineraryTransportKey.walking,
    displayLabel: 'Walking',
    headerTitle: 'Your 1-Day Custom Trip',
    headerSubtitleSuffix: 'Walking',
    heroBadgeIcon: Icons.directions_walk_rounded,
    heroBadgeLabel: 'Walking 1-Day Loop',
    heroStopsSubtitle: 'Custom Route',
    heroTravelLabel: 'Est. Walk',
    baseDistKm: 2.4,
    distPerStopKm: 1.8,
    heroTravelBaseMin: 15,
    heroTravelPerStopMin: 25,
    costSubtitle: 'Entry tickets · Rp 0 walking',
    costTileIcon: Icons.directions_walk_rounded,
    costTileLabel: 'Walking',
    readyLabel: 'Ready to walk',
  ),
};

class SingleDayItineraryResultScreen extends StatefulWidget {
  final SingleDayTripDraft draft;
  final List<SingleDayDestinationItem>? selectedStops;
  final VoidCallback? onBack;
  final VoidCallback? onEditTrip;
  final VoidCallback? onCloseToMyTrips;

  const SingleDayItineraryResultScreen({
    super.key,
    required this.draft,
    this.selectedStops,
    this.onBack,
    this.onEditTrip,
    this.onCloseToMyTrips,
  });

  @override
  State<SingleDayItineraryResultScreen> createState() =>
      _SingleDayItineraryResultScreenState();
}

class _SingleDayItineraryResultScreenState
    extends State<SingleDayItineraryResultScreen> {
  late SingleDayTripDraft _draft;
  late List<SingleDayDestinationItem> _stops;
  bool _isSaved = false;
  double? _apiDistKm;
  int? _apiTransitMin;
  List<int>? _apiLegMins;
  String? _smartTransitOrTrafficNote;
  String? _lunchBreakNote;
  String? _paceWarning;
  List<String> _scheduleAdjustments = const [];
  List<String> _scheduleWarnings = const [];

  String get _inferredCity {
    final first = _draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: _draft.hotel,
      tripName: _draft.tripName,
      stopIds: _stops.map((s) => s.id).toList(),
    );
  }

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    _stops = (widget.selectedStops != null && widget.selectedStops!.isNotEmpty)
        ? List<SingleDayDestinationItem>.from(widget.selectedStops!)
        : kSingleDayJakartaCatalog.take(4).toList();
    _hydrateComputedRoute();
  }

  @override
  void didUpdateWidget(covariant SingleDayItineraryResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.draft != widget.draft ||
        oldWidget.selectedStops != widget.selectedStops) {
      setState(() {
        _draft = widget.draft;
        _stops =
            (widget.selectedStops != null && widget.selectedStops!.isNotEmpty)
                ? List<SingleDayDestinationItem>.from(widget.selectedStops!)
                : kSingleDayJakartaCatalog.take(4).toList();
      });
      _hydrateComputedRoute();
    }
  }

  Future<void> _hydrateComputedRoute() async {
    if (_stops.isEmpty) return;
    final origin = SmartLoopService.resolveOriginCoords(
      _draft.hotel,
      _draft.city,
    );
    final travelMode = SmartLoopService.normalizeTravelMode(_draft.transport);
    final departStr = _fmtTimeMin(_departStartMin);
    try {
      final result = await FuntaApiRepository.instance.computeRoute(
        origin: {
          'name': _draft.hotel.split(',').first.trim(),
          'latitude': origin.lat,
          'longitude': origin.lng,
        },
        destination: {
          'name': _draft.hotel.split(',').first.trim(),
          'latitude': origin.lat,
          'longitude': origin.lng,
        },
        waypoints: _stops.map((s) {
          final c = SmartLoopService.resolveStopCoords(
            s.id,
            area: s.area,
            city: _draft.city,
          );
          return {
            'id': s.id,
            'name': s.name,
            'category': s.cat,
            'latitude': c.lat,
            'longitude': c.lng,
            'hours': s.hours,
            'duration_min': s.durationMin,
          };
        }).toList(),
        travelMode: travelMode,
        optimizeWaypointOrder: false,
        departureTime: departStr,
        tripWeekday: _draft.tripDate.weekday,
        pace: _draft.pace,
      );
      if (!mounted) return;

      final legMins = <int>[];
      String? transitHint;
      final legs = result['legs'];
      if (legs is List) {
        for (final leg in legs) {
          if (leg is Map<String, dynamic>) {
            final sec = (leg['duration_seconds'] as num?)?.toInt() ?? 600;
            legMins.add((sec / 60).round().clamp(3, 180));
            transitHint ??= leg['transit_hint'] as String?;
          }
        }
      }

      final closed = result['closed_day_warnings'] is List
          ? (result['closed_day_warnings'] as List).whereType<String>().toList()
          : const <String>[];
      final hours = result['opening_hour_warnings'] is List
          ? (result['opening_hour_warnings'] as List)
              .whereType<String>()
              .toList()
          : const <String>[];
      final adjustments = result['schedule_adjustments'] is List
          ? (result['schedule_adjustments'] as List)
              .whereType<String>()
              .toList()
          : const <String>[];

      setState(() {
        _apiDistKm = (result['distance_km'] as num?)?.toDouble();
        final totalSec = (result['duration_seconds'] as num?)?.toInt();
        if (totalSec != null && totalSec > 0) {
          _apiTransitMin = (totalSec / 60).round();
        }
        if (legMins.length >= _stops.length) {
          _apiLegMins = legMins;
        }
        _smartTransitOrTrafficNote =
            transitHint ?? (result['traffic_note'] as String?);
        _lunchBreakNote = result['lunch_break_note'] as String?;
        _paceWarning = result['pace_warning'] as String?;
        _scheduleAdjustments = adjustments;
        _scheduleWarnings = [...closed, ...hours];
      });
    } catch (_) {
      // Keep fallback calculations on transient error.
    }
  }

  SmartDaySchedule _computeSchedule() {
    final city = _inferredCity;
    final origin = SmartLoopService.resolveOriginCoords(_draft.hotel, city);
    final legOverrides = <int>[
      for (int i = 0; i < _stops.length; i++) _legMinutesForIndex(i),
      _returnLegMinutes(),
    ];
    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      orderedStops: _stops
          .map(
            (s) => (
              id: s.id,
              name: s.name,
              coord: SmartLoopService.resolveStopCoords(
                s.id,
                area: s.area,
                city: city,
              ),
              hours: s.hours,
              durationMin: s.durationMin,
            ),
          )
          .toList(),
      travelMode: _draft.transport,
      departureMin: _departStartMin,
      legMinsOverride: legOverrides,
      tripWeekday: _draft.tripDate.weekday,
    );
  }

  int _legMinutesForIndex(int index) {
    if (_apiLegMins != null && index >= 0 && index < _apiLegMins!.length) {
      return _apiLegMins![index];
    }
    if (index >= 0 && index < _stops.length) {
      final stop = _stops[index];
      final city = _inferredCity;
      if (!SmartLoopService.isJakartaContext(stopId: stop.id, city: city)) {
        final fromCoord = index == 0
            ? SmartLoopService.resolveOriginCoords(_draft.hotel, city)
            : SmartLoopService.resolveStopCoords(
                _stops[index - 1].id,
                area: _stops[index - 1].area,
                city: city,
              );
        final toCoord = SmartLoopService.resolveStopCoords(
          stop.id,
          area: stop.area,
          city: city,
        );
        final km = FuntaLocationService.haversineDistanceKm(
              fromCoord.lat,
              fromCoord.lng,
              toCoord.lat,
              toCoord.lng,
            ) *
            1.28;
        final speed = SmartLoopService.speedKmhForMode(_draft.transport);
        return ((km / speed) * 60).round().clamp(5, 95);
      }
    }
    if (_modeKey == _ItineraryTransportKey.transit) {
      return 10 + (index % 2) * 5;
    }
    return _nonTransitGuideForStop(_stops[index].id).minutes;
  }

  int _returnLegMinutes() {
    if (_apiLegMins != null && _apiLegMins!.length > _stops.length) {
      return _apiLegMins!.last;
    }
    final city = _inferredCity;
    if (_stops.isNotEmpty &&
        !SmartLoopService.isJakartaContext(
            stopId: _stops.last.id, city: city)) {
      final last = _stops.last;
      final fromCoord = SmartLoopService.resolveStopCoords(
        last.id,
        area: last.area,
        city: city,
      );
      final toCoord = SmartLoopService.resolveOriginCoords(_draft.hotel, city);
      final km = FuntaLocationService.haversineDistanceKm(
            fromCoord.lat,
            fromCoord.lng,
            toCoord.lat,
            toCoord.lng,
          ) *
          1.28;
      final speed = SmartLoopService.speedKmhForMode(_draft.transport);
      return ((km / speed) * 60).round().clamp(5, 95);
    }
    return _modeKey == _ItineraryTransportKey.transit
        ? 15
        : _nonTransitGuideForStop('return').minutes;
  }

  _ItineraryTransportKey get _modeKey =>
      _resolveItineraryTransport(_draft.transport);

  _ItineraryModeMeta get _modeMeta => _kItineraryModeMeta[_modeKey]!;

  double get _totalDistKm =>
      _apiDistKm ??
      (_modeMeta.baseDistKm + _stops.length * _modeMeta.distPerStopKm);

  int get _totalTransitMin =>
      _apiTransitMin ??
      (_modeMeta.heroTravelBaseMin +
          _stops.length * _modeMeta.heroTravelPerStopMin);

  int get _departStartMin =>
      _draft.departureTime.hour * 60 + _draft.departureTime.minute;

  String get _departStr => _fmtTimeMin(_departStartMin);

  _SingleDayTransitGuide _transitGuideForLeg({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    if (toId == 'return' || toId == 'hotel') {
      if (isJakarta) {
        return _kSinglePublicTransitGuides['return']!;
      }
      final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
        fromId: fromId,
        toId: 'hotel',
        fromName: fromName,
        toName: _draft.hotel,
        city: city,
      );
      return _SingleDayTransitGuide(
        how: dynamicGuide.how,
        price: dynamicGuide.price,
        transferNote: dynamicGuide.transferNote,
        rides: dynamicGuide.rides
            ?.map(
              (r) => _SingleDayTransitRide(
                line: r.line,
                route: r.route,
                fare: r.fare,
              ),
            )
            .toList(),
      );
    }
    if (isJakarta && _kSinglePublicTransitGuides.containsKey(toId)) {
      return _kSinglePublicTransitGuides[toId]!;
    }
    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromId,
      toId: toId,
      fromName: fromName,
      toName: toName,
      city: city,
    );
    return _SingleDayTransitGuide(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map(
            (r) => _SingleDayTransitRide(
              line: r.line,
              route: r.route,
              fare: r.fare,
            ),
          )
          .toList(),
    );
  }

  _SingleDayModeLegGuide _nonTransitGuideForStop(String stopId) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    switch (_modeKey) {
      case _ItineraryTransportKey.driving:
        if (isJakarta && _kDrivingLegGuides.containsKey(stopId)) {
          return _kDrivingLegGuides[stopId]!;
        }
        if (stopId == 'return' || stopId == 'hotel') {
          return const _SingleDayModeLegGuide(
            title: 'Return to Hotel',
            subtitle: 'Hotel drop-off · Valet / self parking',
            price: 'No parking',
            priceAmount: 0,
            minutes: 12,
          );
        }
        final parkFee = SmartLoopService.parkingFeeIdrForStop(
          stopId,
          city: city,
          travelMode: _draft.transport,
        );
        return _SingleDayModeLegGuide(
          title: '$city City Arterial Route',
          subtitle: 'Designated stop parking',
          price: parkFee <= 0
              ? 'No parking'
              : SmartLoopService.formatRupiah(parkFee),
          priceAmount: parkFee,
          minutes: 12,
        );
      case _ItineraryTransportKey.cycling:
        if (isJakarta && _kCyclingLegGuides.containsKey(stopId)) {
          return _kCyclingLegGuides[stopId]!;
        }
        return _SingleDayModeLegGuide(
          title: '$city Bike-Friendly Route',
          subtitle: 'Secure bike parking at stop',
          price: 'Free',
          priceAmount: 0,
          minutes: 11,
        );
      case _ItineraryTransportKey.walking:
        if (isJakarta && _kWalkingLegGuides.containsKey(stopId)) {
          return _kWalkingLegGuides[stopId]!;
        }
        return _SingleDayModeLegGuide(
          title: '$city Pedestrian Walk',
          subtitle: '~1,800 steps · Sidewalk route',
          price: 'Free',
          priceAmount: 0,
          minutes: 18,
          isWalk: true,
        );
      case _ItineraryTransportKey.transit:
        final dynamicGuide = SmartLoopService.cityTransitLegGuide(
          fromId: 'hotel',
          toId: stopId,
          fromName: _draft.hotel,
          toName: stopId,
          city: city,
        );
        return _SingleDayModeLegGuide(
          title: dynamicGuide.line,
          subtitle: dynamicGuide.route,
          price: dynamicGuide.price,
          priceAmount: _parseIdrAmount(dynamicGuide.price),
          minutes: 12,
          isWalk: dynamicGuide.isWalk,
        );
    }
  }

  ({int tickets, int transit}) _calcCostBreakdown() {
    final city = _inferredCity;
    final travelMode = SmartLoopService.normalizeTravelMode(_draft.transport);
    int tickets = 0;
    int transit = 0;
    for (int i = 0; i < _stops.length; i++) {
      final s = _stops[i];
      final det = _kSingleStopDetails[s.id];
      if (det != null) {
        tickets += _parseIdrAmount(det.fee);
      } else if (s.fee.trim().isNotEmpty) {
        tickets += _parseIdrAmount(s.fee);
      } else {
        tickets += SmartLoopService.ticketPriceIdrForStop(s.id);
      }

      if (travelMode == 'transit') {
        final prev = i == 0 ? null : _stops[i - 1];
        final guide = _transitGuideForLeg(
          fromId: prev?.id ?? 'hotel',
          toId: s.id,
          fromName: prev?.name ?? _draft.hotel,
          toName: s.name,
        );
        transit += _parseIdrAmount(guide.price);
      } else if (travelMode == 'driving') {
        transit += (SmartLoopService.isJakartaContext(city: city) &&
                _kDrivingLegGuides.containsKey(s.id))
            ? _kDrivingLegGuides[s.id]!.priceAmount
            : SmartLoopService.parkingFeeIdrForStop(
                s.id,
                city: city,
                travelMode: _draft.transport,
              );
      }
    }
    if (travelMode == 'transit' && _stops.isNotEmpty) {
      final last = _stops.last;
      final returnGuide = _transitGuideForLeg(
        fromId: last.id,
        toId: 'return',
        fromName: last.name,
        toName: _draft.hotel,
      );
      transit += _parseIdrAmount(returnGuide.price);
    }
    return (tickets: tickets, transit: transit);
  }

  List<SingleDayStopItem> _buildActiveStops([SmartDaySchedule? precomputed]) {
    final schedule = precomputed ?? _computeSchedule();
    final result = <SingleDayStopItem>[];
    for (int i = 0; i < _stops.length; i++) {
      final s = _stops[i];
      final sched = i < schedule.stops.length ? schedule.stops[i] : null;
      final legMin = sched?.legMin ?? _legMinutesForIndex(i);
      final legKm = (1.8 + (i % 3) * 0.9).toStringAsFixed(1);
      final timeWindow = sched != null
          ? sched.timeRange
          : '${_fmtTimeMin(_departStartMin)} – ${_fmtTimeMin(_departStartMin + s.durationMin)}';
      final durMin = sched?.visitDurationMin ?? s.durationMin;
      final det = _kSingleStopDetails[s.id];
      final canvasPt = SmartLoopService.resolveStopCanvasPoint(
        s.id,
        area: s.area,
        city: _inferredCity,
      );
      final coord =
          kSingleDayMapCoords[s.id]?.pos ?? Offset(canvasPt.dx, canvasPt.dy);
      result.add(
        SingleDayStopItem(
          id: s.id,
          guideKey: s.id,
          name: s.name,
          area: det?.area ?? s.address,
          time: timeWindow,
          duration: _fmtDurationMin(durMin),
          openHours: s.hours,
          transit: '$legMin min · $legKm km',
          imageAsset: s.img,
          mapCoord: coord,
        ),
      );
    }
    return result;
  }

  void _applyEditedTrip(EditSingleDayTripResult result) {
    setState(() {
      _draft = result.draft;
      _stops = List<SingleDayDestinationItem>.from(result.stops);
      _apiDistKm = null;
      _apiTransitMin = null;
      _apiLegMins = null;
      _isSaved = false;
    });
    _hydrateComputedRoute();
  }

  void _openMapView() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SingleDayRouteMapScreen(
          draft: _draft,
          stops: _stops,
          onStopsUpdated: (updated) {
            setState(() {
              _stops = List<SingleDayDestinationItem>.from(updated);
              _apiDistKm = null;
              _apiTransitMin = null;
              _apiLegMins = null;
              _isSaved = false;
            });
            _hydrateComputedRoute();
          },
          onTripUpdated: _applyEditedTrip,
        ),
      ),
    );
  }

  void _handleSaveTrip() {
    final schedule = _computeSchedule();
    final effectiveDepartStr = schedule.effectiveDepartureTime;
    final returnTimeStr = schedule.returnTime;
    final cost = _calcCostBreakdown();
    final totalCost = cost.tickets + cost.transit;
    final costLabel = totalCost <= 0
        ? 'Free'
        : (totalCost >= 1000
            ? 'Rp ${(totalCost / 1000).round()}K'
            : _formatIdrAmount(totalCost));
    final heroImg = _stops.isNotEmpty
        ? _stops.first.img
        : 'assets/images/dest_monas_jakarta_1797582601392.jpg';

    ActiveTripProgressService.instance.saveTrip(
      SavedTripSnapshot(
        id: 'single-custom-${_draft.tripName.toLowerCase()}-${_inferredCity.toLowerCase()}',
        tripName: _draft.tripName,
        destination: _draft.city,
        hotel: _draft.hotel,
        transport: _draft.transport,
        departureTime: effectiveDepartStr,
        returnTime: returnTimeStr,
        isMulti: false,
        totalDays: 1,
        isCustom: true,
        stopsCount: _stops.length,
        distanceLabel: '${_totalDistKm.toStringAsFixed(1)} km',
        costLabel: costLabel,
        imageAsset: heroImg,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        estimatedCostIdr: totalCost,
        singleDraft: _draft,
        singleDayStops: List<SingleDayDestinationItem>.unmodifiable(_stops),
      ),
    );
    ActiveTripProgressService.instance.syncItinerary({
      'trip_name': _draft.tripName,
      'city': _draft.city,
      'hotel': _draft.hotel,
      'transport': _draft.transport,
      'departure_time': effectiveDepartStr,
      'return_time': returnTimeStr,
      'distance_km': double.parse(_totalDistKm.toStringAsFixed(1)),
      'estimated_cost_idr': totalCost,
      'stops': _stops
          .map((s) => {
                'id': s.id,
                'name': s.name,
                'hours': s.hours,
                'duration_min': s.durationMin,
                'fee': s.fee,
                'address': s.address,
                'image_asset': s.img,
              })
          .toList(),
    });
    setState(() {
      _isSaved = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${_draft.tripName}" saved to your trips.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleSaveAndStart(String returnTimeStr) {
    final schedule = _computeSchedule();
    final activeStops = _buildActiveStops(schedule);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActiveSingleDayTripScreen(
          tripName: _draft.tripName,
          hotel: _draft.hotel,
          transport: _draft.transport,
          departureTime: schedule.effectiveDepartureTime,
          returnTime: schedule.returnTime,
          distLabel: '${_totalDistKm.toStringAsFixed(1)} km',
          isCustom: true,
          stops: activeStops,
          tripDate: _draft.tripDate,
        ),
      ),
    );
  }

  Future<void> _handleEditTrip() async {
    if (widget.onEditTrip != null) {
      widget.onEditTrip!();
      return;
    }
    final result = await Navigator.of(context).push<EditSingleDayTripResult>(
      MaterialPageRoute(
        builder: (_) => EditSingleDayTripScreen(
          draft: _draft,
          stops: _stops,
        ),
      ),
    );
    if (result == null || !mounted) return;
    _applyEditedTrip(result);
  }

  void _handleClose() {
    if (widget.onCloseToMyTrips != null) {
      widget.onCloseToMyTrips!();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openStopDetailModal(
    SingleDayDestinationItem stop,
    String timeRange,
  ) {
    final cityLabel = _draft.city.split(',').first.trim().isNotEmpty
        ? _draft.city.split(',').first.trim()
        : 'Jakarta';
    final det = _kSingleStopDetails[stop.id] ??
        _SingleDayStopDetailMeta(
          area: stop.area.isNotEmpty ? stop.area : cityLabel,
          fee: SmartLoopService.formattedTicketFeeForStop(
            stop.id,
            fallbackFeeText: stop.fee,
          ),
          ticketNote: 'Standard public entry.',
          desc: stop.desc.isNotEmpty
              ? stop.desc
              : 'Custom selected destination on your 1-day $cityLabel route.',
          tip: 'Custom selected stop',
          highlights: const ['Custom Pick'],
        );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: FuntaColors.onSurface.withValues(alpha: 0.45),
      builder: (sheetContext) {
        final maxSheetHeight = MediaQuery.of(sheetContext).size.height * 0.85;
        return SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 448,
                maxHeight: maxSheetHeight,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 176,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              stop.img,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _imageFallback(),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Material(
                                color:
                                    FuntaColors.surface.withValues(alpha: 0.9),
                                shape: const CircleBorder(),
                                elevation: 2,
                                child: InkWell(
                                  onTap: () => Navigator.of(sheetContext).pop(),
                                  customBorder: const CircleBorder(),
                                  child: const SizedBox(
                                    width: 36,
                                    height: 36,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 20,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.surface
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  det.area,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  timeRange,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.primary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FuntaColors.tertiaryFixed
                                        .withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.confirmation_number_rounded,
                                        size: 13,
                                        color: FuntaColors.onTertiaryFixed,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        det.fee == 'Free'
                                            ? 'Free Entry'
                                            : 'Ticket ${det.fee}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: FuntaColors.onTertiaryFixed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              stop.name,
                              style: const TextStyle(
                                fontSize: 20,
                                height: 1.3,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              det.desc,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _modalMetricTile('ENTRY FEE', det.fee),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _modalMetricTile(
                                    'OPEN HOURS',
                                    stop.hours,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _modalMetricTile(
                                    'DURATION',
                                    _fmtDurationMin(stop.durationMin),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: FuntaColors.outlineVariant
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_rounded,
                                    size: 16,
                                    color: FuntaColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      det.ticketNote,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        height: 1.35,
                                        fontWeight: FontWeight.w500,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final h in det.highlights)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FuntaColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      h,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Material(
                                  color: FuntaColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(999),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.of(sheetContext).pop();
                                      _handleEditTrip();
                                    },
                                    borderRadius: BorderRadius.circular(999),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.tune_rounded,
                                            size: 18,
                                            color: FuntaColors.primary,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Edit Order',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: FuntaColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SizedBox(
                                    height: 44,
                                    child: FilledButton(
                                      onPressed: () =>
                                          Navigator.of(sheetContext).pop(),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            FuntaColors.primaryContainer,
                                        foregroundColor:
                                            FuntaColors.onPrimaryContainer,
                                        shape: const StadiumBorder(),
                                      ),
                                      child: const Text(
                                        'Done',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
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
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _modalMetricTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cost = _calcCostBreakdown();
    final schedule = _computeSchedule();
    final effectiveDepartStr = schedule.effectiveDepartureTime;
    final legMins = [
      for (int i = 0; i < _stops.length; i++)
        i < schedule.stops.length
            ? schedule.stops[i].legMin
            : _legMinutesForIndex(i),
    ];
    final stopWindows = [
      for (int i = 0; i < _stops.length; i++)
        i < schedule.stops.length
            ? schedule.stops[i].timeRange
            : '${_fmtTimeMin(_departStartMin)} – ${_fmtTimeMin(_departStartMin + _stops[i].durationMin)}',
    ];
    final returnLegMin = schedule.returnLegMin;
    final returnTimeStr = schedule.returnTime;
    final localAdjustments = schedule.adjustmentNotes;
    final localWarnings = schedule.warnings;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Frosted Header
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: FuntaColors.surface.withValues(alpha: 0.95),
                      border: Border(
                        bottom: BorderSide(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 448),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: widget.onBack ??
                                        () => Navigator.of(context).maybePop(),
                                    icon: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: FuntaColors.onSurface,
                                      size: 22,
                                    ),
                                    tooltip: 'Back to Optimize',
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6),
                                    child: Column(
                                      children: [
                                        Text(
                                          _modeMeta.headerTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            height: 1.3,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          '${_draft.tripName} · ${_modeMeta.headerSubtitleSuffix}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: FuntaColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: _handleEditTrip,
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      color: FuntaColors.primary,
                                      size: 20,
                                    ),
                                    tooltip: 'Edit Trip',
                                  ),
                                ),
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: _handleClose,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: FuntaColors.onSurfaceVariant,
                                      size: 22,
                                    ),
                                    tooltip: 'Close to My Trips',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 156),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeroCard(_modeMeta.displayLabel),
                          const SizedBox(height: 16),
                          _buildCostSummaryCard(cost),
                          if (_smartTransitOrTrafficNote != null ||
                              _lunchBreakNote != null ||
                              _paceWarning != null ||
                              localAdjustments.isNotEmpty ||
                              _scheduleAdjustments.isNotEmpty ||
                              localWarnings.isNotEmpty ||
                              _scheduleWarnings.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: FuntaColors.outlineVariant
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Smart Loop Insights',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                  if (_smartTransitOrTrafficNote != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _smartTransitOrTrafficNote!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: FuntaColors.primary,
                                      ),
                                    ),
                                  ],
                                  for (final adj in (localAdjustments.isNotEmpty
                                      ? localAdjustments
                                      : _scheduleAdjustments)) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Opening-hours sync: $adj',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0F766E),
                                      ),
                                    ),
                                  ],
                                  if (_lunchBreakNote != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _lunchBreakNote!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w500,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                  if (_paceWarning != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _paceWarning!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                  for (final w in (localWarnings.isNotEmpty
                                      ? localWarnings
                                      : _scheduleWarnings)) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Heads-up: $w',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          _buildTimelineSection(
                            legMins: legMins,
                            returnLegMin: returnLegMin,
                            stopWindows: stopWindows,
                            returnTimeStr: returnTimeStr,
                            effectiveDepartStr: effectiveDepartStr,
                            schedule: schedule,
                          ),
                        ],
                      ),
                    ),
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
            child: _buildBottomBar(returnTimeStr),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(String transportBadge) {
    final transitValue = _totalTransitMin < 60
        ? '${_totalTransitMin}m'
        : _fmtDurationMin(_totalTransitMin);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.14),
            blurRadius: 32,
            offset: const Offset(0, 12),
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _modeMeta.heroBadgeIcon,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _modeMeta.heroBadgeLabel,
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  transportBadge,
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
            _draft.tripName,
            style: const TextStyle(
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 4),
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
                  'Start & end at ${_draft.hotel}',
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _heroStatTile(
                  '${_stops.length} Stops',
                  _modeMeta.heroStopsSubtitle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(
                  '${_totalDistKm.toStringAsFixed(1)} km',
                  'Loop Distance',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(transitValue, _modeMeta.heroTravelLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStatTile(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: _kOnPrimaryFixed.withValues(alpha: 0.25),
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
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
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

  Widget _buildCostSummaryCard(({int tickets, int transit}) cost) {
    final subtitle = _modeMeta.costSubtitle;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      subtitle,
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
                    _formatIdrAmount(cost.tickets + cost.transit),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Text(
                    'TRIP EST.',
                    style: TextStyle(
                      fontSize: 10,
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
                child: _costMiniTile(
                  icon: Icons.confirmation_number_rounded,
                  label: 'Tickets',
                  amount: _formatIdrAmount(cost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _costMiniTile(
                  icon: _modeMeta.costTileIcon,
                  label: _modeMeta.costTileLabel,
                  amount: _formatIdrAmount(cost.transit),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _costMiniTile({
    required IconData icon,
    required String label,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: FuntaColors.primary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection({
    required List<int> legMins,
    required int returnLegMin,
    required List<String> stopWindows,
    required String returnTimeStr,
    required String effectiveDepartStr,
    required SmartDaySchedule schedule,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Step-by-Step Route',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Return $returnTimeStr',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Start Anchor Card
        _buildAnchorCard(
          isStart: true,
          badgeText: schedule.wasDepartureAdjusted
              ? 'START · $effectiveDepartStr (from $_departStr)'
              : 'START · $effectiveDepartStr',
          title: _draft.hotel,
          trailingWidget: Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: _handleEditTrip,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Timeline Connectors & Numbered Stops
        for (int i = 0; i < _stops.length; i++) ...[
          const SizedBox(height: 10),
          _buildTransitConnector(
            labelText: i == 0 ? 'Stay → Stop 1' : 'Stop $i → Stop ${i + 1}',
            timeText: '${legMins[i]} min',
            guide: _transitGuideForLeg(
              fromId: i == 0 ? 'hotel' : _stops[i - 1].id,
              toId: _stops[i].id,
              fromName: i == 0 ? _draft.hotel : _stops[i - 1].name,
              toName: _stops[i].name,
            ),
            modeGuide: _nonTransitGuideForStop(_stops[i].id),
          ),
          if (i < schedule.stops.length &&
              schedule.stops[i].adjustmentNote != null) ...[
            const SizedBox(height: 8),
            _buildScheduleBufferNote(
              schedule.stops[i].adjustmentNote!,
              isWarning: schedule.stops[i].arrivedClosed,
            ),
          ],
          const SizedBox(height: 10),
          _buildStopCard(
            index: i,
            stop: _stops[i],
            timeRange: stopWindows[i],
            scheduledStop: i < schedule.stops.length ? schedule.stops[i] : null,
          ),
          if (schedule.lunchAfterStopIndex == i &&
              schedule.lunchStartMin != null) ...[
            const SizedBox(height: 10),
            _buildLunchBreakTimelineCard(schedule),
          ],
        ],

        // Return Connector & Anchor
        const SizedBox(height: 10),
        _buildTransitConnector(
          labelText: 'Stop ${_stops.length} → Return',
          timeText: '$returnLegMin min',
          guide: _transitGuideForLeg(
            fromId: _stops.isNotEmpty ? _stops.last.id : 'hotel',
            toId: 'return',
            fromName: _stops.isNotEmpty ? _stops.last.name : _draft.hotel,
            toName: _draft.hotel,
          ),
          modeGuide: _nonTransitGuideForStop('return'),
        ),
        const SizedBox(height: 10),
        _buildAnchorCard(
          isStart: false,
          badgeText: 'FINISH · $returnTimeStr',
          title: 'Back at ${_draft.hotel}',
          trailingWidget: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Circular',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnchorCard({
    required bool isStart,
    required String badgeText,
    required String title,
    required Widget trailingWidget,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                if (!isStart)
                  Container(
                    width: 2,
                    height: 12,
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: FuntaColors.primary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                if (isStart) const SizedBox(height: 12),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isStart
                        ? FuntaColors.primary
                        : FuntaColors.tertiaryFixed,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isStart ? Icons.hotel_rounded : Icons.flag_rounded,
                    size: 15,
                    color: isStart
                        ? FuntaColors.onPrimary
                        : FuntaColors.onTertiaryFixed,
                  ),
                ),
                if (isStart)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: FuntaColors.primary.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isStart
                                ? FuntaColors.primary
                                : FuntaColors.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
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
                  const SizedBox(width: 8),
                  trailingWidget,
                ],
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
    required _SingleDayTransitGuide guide,
    required _SingleDayModeLegGuide modeGuide,
  }) {
    final mode = _draft.transport;
    final showPublic = _isPublicTransitMode(mode);
    final isWalkTransitLeg = showPublic &&
        guide.how != null &&
        guide.how!.toLowerCase().startsWith('walk');
    final icon = (isWalkTransitLeg || modeGuide.isWalk)
        ? Icons.directions_walk_rounded
        : _modeTransportIcon(mode);

    Widget content;
    if (showPublic && guide.rides != null && guide.rides!.length > 1) {
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _kSecondaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.swap_calls_rounded,
                        size: 12,
                        color: _kOnSecondaryFixedVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${guide.rides!.length} Rides · ${guide.rides!.length - 1} Transfer',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: _kOnSecondaryFixedVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _miniBadge(
                      guide.price,
                      FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                      FuntaColors.onTertiaryFixed,
                    ),
                    const SizedBox(width: 4),
                    _miniBadge(
                      timeText,
                      FuntaColors.primaryFixed,
                      FuntaColors.onPrimaryFixedVariant,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (int rIdx = 0; rIdx < guide.rides!.length; rIdx++) ...[
              if (rIdx > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 22, top: 3, bottom: 3),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sync_alt_rounded,
                        size: 13,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          guide.transferNote ?? 'Transfer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest
                      .withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      alignment: Alignment.center,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: const BoxDecoration(
                        color: FuntaColors.primaryFixed,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${rIdx + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimaryFixedVariant,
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
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            guide.rides![rIdx].route,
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
                    const SizedBox(width: 6),
                    _miniBadge(
                      guide.rides![rIdx].fare,
                      guide.rides![rIdx].fare == 'Included'
                          ? FuntaColors.primaryFixed.withValues(alpha: 0.8)
                          : FuntaColors.tertiaryFixed.withValues(alpha: 0.7),
                      guide.rides![rIdx].fare == 'Included'
                          ? FuntaColors.onPrimaryFixedVariant
                          : FuntaColors.onTertiaryFixed,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    } else if (showPublic && guide.how != null) {
      final parts = guide.how!.split(' · ');
      final linePart = parts.first
          .replaceFirst(RegExp(r'^Take\s+', caseSensitive: false), '');
      final routePart =
          parts.length > 1 ? parts.sublist(1).join(' · ') : guide.how!;
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    linePart.isNotEmpty ? linePart : labelText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _miniBadge(
                  guide.price,
                  FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                  FuntaColors.onTertiaryFixed,
                ),
                const SizedBox(width: 4),
                _miniBadge(
                  timeText,
                  FuntaColors.primaryFixed,
                  FuntaColors.onPrimaryFixedVariant,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              routePart,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    } else {
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$labelText · ${modeGuide.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _miniBadge(
                  modeGuide.price,
                  FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                  FuntaColors.onTertiaryFixed,
                ),
                const SizedBox(width: 4),
                _miniBadge(
                  timeText,
                  FuntaColors.primaryFixed,
                  FuntaColors.onPrimaryFixedVariant,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              modeGuide.subtitle,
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
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    color: showPublic && guide.rides != null
                        ? FuntaColors.primaryFixed
                        : _kSurfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 12, color: FuntaColors.primary),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: content),
        ],
      ),
    );
  }

  Widget _miniBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _buildLunchBreakTimelineCard(SmartDaySchedule schedule) {
    final startMin = schedule.lunchStartMin ?? (12 * 60);
    final endMin = startMin + schedule.lunchDurationMin;
    String formatLunchMinutes(int minutes) {
      final hour = (minutes ~/ 60) % 24;
      final minute = minutes % 60;
      final suffix = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
    }

    final window =
        '${formatLunchMinutes(startMin)} – ${formatLunchMinutes(endMin)}';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3E0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    size: 13,
                    color: Color(0xFFB45309),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LUNCH BREAK · $window',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB45309),
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          schedule.lunchNote ??
                              'Flexible midday dining break near route',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _miniBadge(
                    '${schedule.lunchDurationMin}m',
                    const Color(0xFFFEF3C7),
                    const Color(0xFF92400E),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleBufferNote(String note, {bool isWarning = false}) {
    final bg = isWarning
        ? const Color(0xFFFEF3C7)
        : FuntaColors.primaryFixed.withValues(alpha: 0.55);
    final fg = isWarning
        ? const Color(0xFF92400E)
        : FuntaColors.onPrimaryFixedVariant;
    return Padding(
      padding: const EdgeInsets.only(left: 40),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fg.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(
              isWarning ? Icons.schedule_rounded : Icons.access_time_filled_rounded,
              size: 14,
              color: fg,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                note,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopCard({
    required int index,
    required SingleDayDestinationItem stop,
    required String timeRange,
    SmartScheduledStop? scheduledStop,
  }) {
    final cityLabel = _draft.city.split(',').first.trim().isNotEmpty
        ? _draft.city.split(',').first.trim()
        : 'Jakarta';
    final det = _kSingleStopDetails[stop.id] ??
        _SingleDayStopDetailMeta(
          area: stop.area.isNotEmpty ? stop.area : cityLabel,
          fee: SmartLoopService.formattedTicketFeeForStop(
            stop.id,
            fallbackFeeText: stop.fee,
          ),
          ticketNote: 'Standard public entry.',
          desc: stop.desc,
          tip: 'Custom selected stop',
          highlights: const ['Custom Pick'],
        );
    final feeLabel = det.fee == 'Free' ? 'Free Entry' : 'Entry ${det.fee}';
    final displayDur = scheduledStop?.visitDurationMin ?? stop.durationMin;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 12,
                  color: FuntaColors.primary.withValues(alpha: 0.25),
                ),
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: FuntaColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.onPrimaryFixedVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.only(top: 4),
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Material(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: () => _openStopDetailModal(stop, timeRange),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF202033).withValues(alpha: 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    timeRange,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: FuntaColors.primary,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _miniBadge(
                                  _fmtDurationMin(displayDur),
                                  FuntaColors.surfaceContainer,
                                  FuntaColors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: () =>
                                  _openStopDetailModal(stop, timeRange),
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 13,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Detail',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SizedBox(
                              width: 80,
                              height: 80,
                              child: Image.asset(
                                stop.img,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _imageFallback(),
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
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.25,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${det.area} · Open ${(scheduledStop != null && scheduledStop.effectiveHours.isNotEmpty) ? scheduledStop.effectiveHours : stop.hours}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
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
                                    color: FuntaColors.primaryFixed
                                        .withValues(alpha: 0.75),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.confirmation_number_rounded,
                                        size: 12,
                                        color:
                                            FuntaColors.onPrimaryFixedVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        feeLabel,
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
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color:
                              FuntaColors.tertiaryFixed.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.tips_and_updates_rounded,
                              size: 14,
                              color: FuntaColors.onTertiaryFixed,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                det.tip,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.3,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onTertiaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(String returnTimeStr) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: FuntaColors.surface.withValues(alpha: 0.95),
            border: Border(
              top: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_stops.length} stops · ${_totalDistKm.toStringAsFixed(1)} km · ${_draft.transport}',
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
                          Text(
                            _isSaved ? 'Saved' : _modeMeta.readyLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _outlinedFooterPill(
                            icon: Icons.map_rounded,
                            label: 'Map',
                            onTap: _openMapView,
                          ),
                          const SizedBox(width: 8),
                          _outlinedFooterPill(
                            icon: _isSaved
                                ? Icons.bookmark_added_rounded
                                : Icons.bookmark_add_rounded,
                            label: _isSaved ? 'Saved' : 'Save',
                            onTap: _handleSaveTrip,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: () =>
                                    _handleSaveAndStart(returnTimeStr),
                                style: FilledButton.styleFrom(
                                  backgroundColor: FuntaColors.primaryContainer,
                                  foregroundColor:
                                      FuntaColors.onPrimaryContainer,
                                  shape: const StadiumBorder(),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Save & Start',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(Icons.check_circle_rounded, size: 19),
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _outlinedFooterPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: FuntaColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: FuntaColors.primary),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: FuntaColors.surfaceContainer,
      child: const Icon(
        Icons.place_outlined,
        color: FuntaColors.primary,
      ),
    );
  }
}
