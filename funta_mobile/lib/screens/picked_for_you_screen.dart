import 'package:material_ui/material_ui.dart';
import '../services/active_trip_progress_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'active_single_day_trip_screen.dart';
import 'live_route_navigation_screen.dart';
import 'single_day_live_navigation_screen.dart';

class _CuratedStop {
  final String id;
  final String name;
  final String area;
  final String time;
  final String duration;
  final String openHours;
  final String transit;
  final String reason;
  final String imageAsset;
  final String altName;
  final String altArea;
  final String altImageAsset;
  final String altReason;

  const _CuratedStop({
    required this.id,
    required this.name,
    required this.area,
    required this.time,
    required this.duration,
    required this.openHours,
    required this.transit,
    required this.reason,
    required this.imageAsset,
    required this.altName,
    required this.altArea,
    required this.altImageAsset,
    required this.altReason,
  });
}

class _CuratedDayPlan {
  final String dayTitle;
  final String distance;
  final String saved;
  final List<_CuratedStop> stops;

  const _CuratedDayPlan({
    required this.dayTitle,
    required this.distance,
    required this.saved,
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

class _StopDetail {
  final String fee;
  final String ticketNote;
  final String desc;
  final List<String> highlights;

  const _StopDetail({
    required this.fee,
    required this.ticketNote,
    required this.desc,
    required this.highlights,
  });
}

const _CuratedStop _kMonasStop = _CuratedStop(
  id: 'monas',
  name: 'Monas (National Monument)',
  area: 'Central Jakarta',
  time: '08:20 – 10:00',
  duration: '1h 40m',
  openHours: '08:00 – 16:00',
  transit: '10 min · 2.4 km from start',
  reason: 'Cool morning breeze & clear skyline views',
  imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
  altName: 'National Museum of Indonesia',
  altArea: 'Central Jakarta',
  altImageAsset: 'assets/images/dest_museum_nasional_jakarta.jpg',
  altReason: 'Air-conditioned heritage galleries nearby',
);

const _CuratedStop _kIstiqlalStop = _CuratedStop(
  id: 'istiqlal',
  name: 'Istiqlal Mosque & Cathedral',
  area: 'Central Jakarta',
  time: '10:15 – 11:45',
  duration: '1h 30m',
  openHours: '06:00 – 21:00',
  transit: '8 min · 1.6 km from Monas',
  reason: 'Iconic twin landmarks connected by Tunnel of Friendship',
  imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
  altName: 'Lapangan Banteng Park',
  altArea: 'Central Jakarta',
  altImageAsset: 'assets/images/dest_taman_suropati_jakarta.jpg',
  altReason: 'Open green plaza & iconic liberation monument',
);

const _CuratedStop _kKotaTuaStop = _CuratedStop(
  id: 'kota-tua',
  name: 'Kota Tua & Fatahillah Square',
  area: 'West Jakarta',
  time: '12:15 – 15:00',
  duration: '2h 45m',
  openHours: '08:00 – 20:00',
  transit: '18 min · 5.2 km north',
  reason: 'Lunch at Cafe Batavia + colonial heritage walk',
  imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
  altName: 'Glodok Chinatown Culinary',
  altArea: 'West Jakarta',
  altImageAsset: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
  altReason: 'Historic street food & Petak Sembilan market',
);

const _CuratedStop _kGrandIndoStop = _CuratedStop(
  id: 'grand-indo',
  name: 'Grand Indonesia & Bundaran HI',
  area: 'Thamrin · Central',
  time: '15:30 – 19:00',
  duration: '3h 30m',
  openHours: '10:00 – 22:00',
  transit: '20 min · 5.6 km south',
  reason: 'Sunset city lights right next to your stay',
  imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
  altName: 'SCBD District & Ashta',
  altArea: 'South Jakarta',
  altImageAsset: 'assets/images/dest_scbd_ashta_jakarta.jpg',
  altReason: 'Trendy rooftop dining & urban skyline',
);

const List<_CuratedStop> _kSingleDayCurated = [
  _kMonasStop,
  _kIstiqlalStop,
  _kKotaTuaStop,
  _kGrandIndoStop,
];

const List<_CuratedDayPlan> _kMultiDayCurated = [
  _CuratedDayPlan(
    dayTitle: 'Day 1 · Heart of Jakarta',
    distance: '12.4 km',
    saved: '32m Saved',
    stops: [_kMonasStop, _kIstiqlalStop, _kGrandIndoStop],
  ),
  _CuratedDayPlan(
    dayTitle: 'Day 2 · Old Town & Waterfront',
    distance: '18.2 km',
    saved: '44m Saved',
    stops: [
      _CuratedStop(
        id: 'kota-tua',
        name: 'Kota Tua & Fatahillah Square',
        area: 'West Jakarta',
        time: '08:30 – 11:15',
        duration: '2h 45m',
        openHours: '08:00 – 20:00',
        transit: '15 min · 4.8 km north',
        reason: 'Morning heritage walk & Cafe Batavia brunch',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        altName: 'Museum Bank Indonesia',
        altArea: 'West Jakarta',
        altImageAsset: 'assets/images/dest_museum_bank_indonesia.jpg',
        altReason: 'Air-conditioned heritage galleries across the square',
      ),
      _CuratedStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'West Jakarta',
        time: '11:45 – 13:30',
        duration: '1h 45m',
        openHours: '07:00 – 19:00',
        transit: '7 min · 1.1 km from Kota Tua',
        reason: 'Authentic Kopi Es Tak Kie & street snacks',
        imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
        altName: 'Sunda Kelapa Harbor',
        altArea: 'North Jakarta',
        altImageAsset: 'assets/images/dest_cove_batavia_pik_jakarta.jpg',
        altReason: 'Traditional wooden Phinisi schooners',
      ),
      _CuratedStop(
        id: 'ancol',
        name: 'Ancol Waterfront & Pier',
        area: 'North Jakarta',
        time: '14:15 – 18:30',
        duration: '4h 15m',
        openHours: '06:00 – 21:00',
        transit: '16 min · 4.8 km east',
        reason: 'Golden hour sea breeze & beachfront dining',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        altName: 'JIExpo Kemayoran',
        altArea: 'Central-North',
        altImageAsset: 'assets/images/dest_plaza_senayan_jakarta.jpg',
        altReason: 'Events & culinary night market',
      ),
    ],
  ),
  _CuratedDayPlan(
    dayTitle: 'Day 3 · Culture & Modern Skyline',
    distance: '21.0 km',
    saved: '36m Saved',
    stops: [
      _CuratedStop(
        id: 'tmii',
        name: 'Taman Mini Indonesia Indah',
        area: 'East Jakarta',
        time: '08:30 – 12:30',
        duration: '4h 00m',
        openHours: '08:00 – 17:00',
        transit: '28 min · 12.5 km southeast',
        reason: 'Beat midday heat & see all 38 provinces',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        altName: 'Ragunan Zoo & Park',
        altArea: 'South Jakarta',
        altImageAsset: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
        altReason: 'Lush rainforest canopy & primate center',
      ),
      _CuratedStop(
        id: 'scbd',
        name: 'SCBD & Senopati Dining',
        area: 'South Jakarta',
        time: '13:30 – 18:00',
        duration: '4h 30m',
        openHours: '10:00 – 23:00',
        transit: '22 min · 9.2 km west',
        reason: 'Specialty coffee, art spaces & sunset skyline',
        imageAsset: 'assets/images/dest_scbd_ashta_jakarta.jpg',
        altName: 'Grand Indonesia Mall',
        altArea: 'Thamrin · Central',
        altImageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        altReason: 'Last-minute souvenirs near your hotel',
      ),
    ],
  ),
];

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
  'return': _TransitGuide(
    how: 'Take TransJakarta Koridor 1 / MRT → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const _TransitGuide _kKotaTuaSingleDayGuide = _TransitGuide(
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
      route: 'Harmoni → Kota Tua',
      fare: 'Included',
    ),
  ],
);

const Map<String, _StopDetail> _kStopDetails = {
  'monas': _StopDetail(
    fee: 'Rp 15.000',
    ticketNote:
        'Park & museum entry Rp 15.000 · Top deck (Pelataran Puncak) Rp 24.000.',
    desc:
        'Indonesia’s 132m independence monument at Merdeka Square with a history museum and panoramic observation deck.',
    highlights: ['Skyline View', 'History Museum', 'Morning Breeze'],
  ),
  'monas-alt': _StopDetail(
    fee: 'Rp 25.000',
    ticketNote:
        'Domestic adult Rp 25.000 · Foreign visitor Rp 50.000 (cashless QRIS).',
    desc:
        'Premier archaeological and cultural museum housing 140,000+ artifacts from across the archipelago.',
    highlights: ['Air-Conditioned', 'Heritage Galleries', 'QRIS Ready'],
  ),
  'istiqlal': _StopDetail(
    fee: 'Free',
    ticketNote:
        'Free entry for all visitors · Modest attire & shoe bag provided at gate.',
    desc:
        'Southeast Asia’s largest mosque paired across the street with Neo-Gothic Jakarta Cathedral via the Tunnel of Friendship.',
    highlights: ['Twin Landmarks', 'Free Entry', 'Guided Tour'],
  ),
  'istiqlal-alt': _StopDetail(
    fee: 'Free',
    ticketNote: 'Open public park · Evening fountain show free on weekends.',
    desc:
        'Spacious civic square anchored by the West Irian Liberation Monument and shaded walking paths.',
    highlights: ['Open Park', 'Fountain Plaza', 'Photo Spot'],
  ),
  'kota-tua': _StopDetail(
    fee: 'Free',
    ticketNote:
        'Square is free · Fatahillah & Wayang Museums Rp 5.000–Rp 10.000.',
    desc:
        'Historic 17th-century Dutch colonial square surrounded by museums, vintage bikes, and Cafe Batavia.',
    highlights: ['Colonial Architecture', 'Cafe Batavia', 'Museums'],
  ),
  'kota-tua-alt': _StopDetail(
    fee: 'Free',
    ticketNote:
        'Free to explore · Street food & coffee budget ~Rp 30.000–Rp 60.000.',
    desc:
        'Jakarta’s oldest Chinatown famous for Petak Sembilan market, Kopi Es Tak Kie, and heritage temples.',
    highlights: ['Street Food', 'Heritage Market', 'Morning Walk'],
  ),
  'grand-indo': _StopDetail(
    fee: 'Free',
    ticketNote:
        'Free mall & Bundaran HI skybridge access · Dining & shopping pay-as-you-go.',
    desc:
        'Flagship lifestyle mall overlooking the iconic Bundaran HI fountain and MRT hub.',
    highlights: ['Bundaran HI View', 'Dining Hub', 'MRT Direct'],
  ),
  'grand-indo-alt': _StopDetail(
    fee: 'Free',
    ticketNote:
        'Free public district · Rooftop cafes & Ashta District 8 open daily.',
    desc:
        'Modern financial and lifestyle enclave with shaded pedestrian walkways, galleries, and rooftop dining.',
    highlights: ['Urban Skyline', 'Specialty Coffee', 'Ashta District 8'],
  ),
  'glodok': _StopDetail(
    fee: 'Free',
    ticketNote:
        'Free entry · Traditional snacks & kopi average Rp 20.000–Rp 50.000.',
    desc:
        'Bustling heritage Chinatown alleyways with centuries-old temples and legendary Jakarta street eats.',
    highlights: ['Kopi Es Tak Kie', 'Petak Enam', 'Culinary'],
  ),
  'glodok-alt': _StopDetail(
    fee: 'Rp 2.500',
    ticketNote: 'Port entry ticket Rp 2.500 per person · Boat tour optional.',
    desc:
        'Historic spice-trade harbor lined with towering traditional wooden Phinisi schooners.',
    highlights: ['Phinisi Ships', 'Harbor Breeze', 'Photography'],
  ),
  'ancol': _StopDetail(
    fee: 'Rp 30.000',
    ticketNote:
        'Ancol gate ticket Rp 30.000 per person · Beachfront promenade included.',
    desc:
        'North Jakarta’s waterfront recreation bay with seaside boardwalks, sunset piers, and seafood dining.',
    highlights: ['Sunset Pier', 'Sea Breeze', 'Waterfront Dining'],
  ),
  'ancol-alt': _StopDetail(
    fee: 'Rp 50.000',
    ticketNote: 'Exhibition & night market entry varies Rp 35.000–Rp 50.000.',
    desc:
        'Major convention and festival ground hosting seasonal fairs, concerts, and night food bazaars.',
    highlights: ['Night Market', 'Live Events', 'Food Stalls'],
  ),
  'tmii': _StopDetail(
    fee: 'Rp 35.000',
    ticketNote:
        'Gate ticket Rp 35.000 · Cable car & museum pavilions Rp 15.000–Rp 50.000.',
    desc:
        'Expansive cultural park showcasing traditional architecture and heritage from all 38 Indonesian provinces.',
    highlights: ['38 Pavilions', 'Cable Car', 'Cultural Park'],
  ),
  'tmii-alt': _StopDetail(
    fee: 'Rp 4.000',
    ticketNote:
        'Park entry Rp 4.000 via JakCard · Schmutzer Primate Center Rp 7.500.',
    desc:
        '140-hectare tropical urban forest and wildlife park in South Jakarta.',
    highlights: ['Rainforest Canopy', 'Family Friendly', 'Budget Entry'],
  ),
  'scbd': _StopDetail(
    fee: 'Free',
    ticketNote: 'Free public access · Specialty coffee & dining pay-as-you-go.',
    desc:
        'Trendy South Jakarta neighborhood blending tree-lined Senopati cafes with sleek SCBD skyscrapers.',
    highlights: ['Senopati Cafes', 'Art Spaces', 'Sunset Skyline'],
  ),
  'scbd-alt': _StopDetail(
    fee: 'Free',
    ticketNote: 'Free entry · Direct pedestrian access to Thamrin hotels.',
    desc:
        'Convenient final stop for Indonesian souvenirs, local fashion, and dinner before returning.',
    highlights: ['Souvenirs', 'Near Hotel', 'Late Dining'],
  ),
};

const Map<String, Offset> _kCuratedCoords = {
  'monas': Offset(188, 182),
  'monas-alt': Offset(176, 194),
  'istiqlal': Offset(215, 162),
  'istiqlal-alt': Offset(224, 190),
  'kota-tua': Offset(158, 108),
  'kota-tua-alt': Offset(164, 138),
  'grand-indo': Offset(172, 262),
  'grand-indo-alt': Offset(152, 318),
  'glodok': Offset(164, 138),
  'glodok-alt': Offset(145, 88),
  'ancol': Offset(235, 82),
  'ancol-alt': Offset(245, 132),
  'tmii': Offset(305, 385),
  'tmii-alt': Offset(195, 425),
  'scbd': Offset(145, 312),
  'scbd-alt': Offset(172, 262),
};

enum _PickedTransportKey { transit, driving, cycling, walking }

class _PickedTransportMeta {
  final _PickedTransportKey key;
  final String headerLabel;
  final String footerLabel;
  final String shortLabel;
  final String costSubtitle;
  final IconData costTileIcon;
  final String costTileLabel;
  final IconData connectorIcon;

  const _PickedTransportMeta({
    required this.key,
    required this.headerLabel,
    required this.footerLabel,
    required this.shortLabel,
    required this.costSubtitle,
    required this.costTileIcon,
    required this.costTileLabel,
    required this.connectorIcon,
  });
}

const Map<_PickedTransportKey, _PickedTransportMeta> _kPickedTransportMeta = {
  _PickedTransportKey.transit: _PickedTransportMeta(
    key: _PickedTransportKey.transit,
    headerLabel: 'Transit',
    footerLabel: 'Public Transportation',
    shortLabel: 'Transit',
    costSubtitle: 'Entry tickets + public transit',
    costTileIcon: Icons.directions_transit_rounded,
    costTileLabel: 'Public Transit',
    connectorIcon: Icons.directions_transit_rounded,
  ),
  _PickedTransportKey.driving: _PickedTransportMeta(
    key: _PickedTransportKey.driving,
    headerLabel: 'Drive',
    footerLabel: 'Private Car',
    shortLabel: 'Driving',
    costSubtitle: 'Entry tickets + est. parking',
    costTileIcon: Icons.local_parking_rounded,
    costTileLabel: 'Parking',
    connectorIcon: Icons.directions_car_rounded,
  ),
  _PickedTransportKey.cycling: _PickedTransportMeta(
    key: _PickedTransportKey.cycling,
    headerLabel: 'Cycling',
    footerLabel: 'Cycling',
    shortLabel: 'Cycling',
    costSubtitle: 'Entry tickets · Rp 0 cycling',
    costTileIcon: Icons.directions_bike_rounded,
    costTileLabel: 'Cycling',
    connectorIcon: Icons.directions_bike_rounded,
  ),
  _PickedTransportKey.walking: _PickedTransportMeta(
    key: _PickedTransportKey.walking,
    headerLabel: 'Walking',
    footerLabel: 'Walking',
    shortLabel: 'Walking',
    costSubtitle: 'Entry tickets · Rp 0 walking',
    costTileIcon: Icons.directions_walk_rounded,
    costTileLabel: 'Walking',
    connectorIcon: Icons.directions_walk_rounded,
  ),
};

class _DrivingLegGuide {
  final String via;
  final String parking;
  final String price;
  final int minutes;

  const _DrivingLegGuide({
    required this.via,
    required this.parking,
    required this.price,
    required this.minutes,
  });
}

const Map<String, _DrivingLegGuide> _kSingleDayDrivingGuides = {
  'monas': _DrivingLegGuide(
    via: 'Via Jl. M. H. Thamrin',
    parking: 'Park at IRTI Monas',
    price: 'Rp 10.000',
    minutes: 9,
  ),
  'monas-alt': _DrivingLegGuide(
    via: 'Via Jl. Medan Merdeka Barat',
    parking: 'Museum Nasional Parking Lot',
    price: 'Rp 10.000',
    minutes: 9,
  ),
  'istiqlal': _DrivingLegGuide(
    via: 'Via Jl. Medan Merdeka',
    parking: 'Istiqlal North Gate Parking',
    price: 'Rp 10.000',
    minutes: 7,
  ),
  'istiqlal-alt': _DrivingLegGuide(
    via: 'Via Jl. Pejambon',
    parking: 'Lapangan Banteng Parking',
    price: 'Rp 10.000',
    minutes: 8,
  ),
  'kota-tua': _DrivingLegGuide(
    via: 'Via Jl. Gajah Mada',
    parking: 'Fatahillah Public Lot',
    price: 'Rp 10.000',
    minutes: 15,
  ),
  'kota-tua-alt': _DrivingLegGuide(
    via: 'Via Jl. Hayam Wuruk',
    parking: 'Glodok Chinatown Parking',
    price: 'Rp 10.000',
    minutes: 14,
  ),
  'grand-indo': _DrivingLegGuide(
    via: 'Via Jl. M. H. Thamrin',
    parking: 'Grand Indonesia B1 / Valet',
    price: 'Rp 15.000',
    minutes: 17,
  ),
  'grand-indo-alt': _DrivingLegGuide(
    via: 'Via Jl. Jend. Sudirman',
    parking: 'Ashta District 8 Basement',
    price: 'Rp 15.000',
    minutes: 19,
  ),
  'return': _DrivingLegGuide(
    via: 'Via Jl. M. H. Thamrin',
    parking: 'Hotel Basement Parking',
    price: 'Included',
    minutes: 13,
  ),
};

_PickedTransportKey _resolvePickedTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') ||
      m.contains('foot') ||
      m.contains('jalan') ||
      m.contains('pedestrian')) {
    return _PickedTransportKey.walking;
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return _PickedTransportKey.cycling;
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
    return _PickedTransportKey.transit;
  }
  if (m.contains('driv') ||
      RegExp(r'\bcar\b').hasMatch(m) ||
      m.contains('rental') ||
      m.contains('mobil') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek') ||
      m.contains('ride')) {
    return _PickedTransportKey.driving;
  }
  return _PickedTransportKey.transit;
}

int _extractBaseLegMinutes(String transitStr) {
  final match =
      RegExp(r'(\d+)\s*min', caseSensitive: false).firstMatch(transitStr);
  return int.tryParse(match?.group(1) ?? '') ?? 12;
}

int _legMinutesForPickedMode({
  required _PickedTransportKey modeKey,
  required String detailKey,
  required int baseMinutes,
}) {
  switch (modeKey) {
    case _PickedTransportKey.driving:
      final mapped = _kSingleDayDrivingGuides[detailKey]?.minutes;
      return mapped ?? (baseMinutes * 0.85).round();
    case _PickedTransportKey.cycling:
      return (baseMinutes * 1.35).round();
    case _PickedTransportKey.walking:
      return (baseMinutes * 2.5).round();
    case _PickedTransportKey.transit:
      return baseMinutes;
  }
}

int _parseRupiah(String? value) {
  if (value == null || RegExp(r'free', caseSensitive: false).hasMatch(value)) {
    return 0;
  }
  final digits = value.replaceAll(RegExp(r'[^\d]'), '');
  return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
}

String _formatRupiah(int amount) {
  if (amount <= 0) return 'Free';
  final s = amount.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final posFromRight = s.length - i;
    buf.write(s[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buf.write('.');
    }
  }
  return 'Rp $buf';
}

class PickedForYouScreen extends StatefulWidget {
  final bool isMulti;
  final int totalDays;
  final String tripName;
  final String destination;
  final String hotel;
  final String transport;
  final String departureTime;
  final String returnTime;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final VoidCallback? onStartTrip;

  const PickedForYouScreen({
    super.key,
    this.isMulti = false,
    this.totalDays = 1,
    this.tripName = 'Jakarta Day Trip',
    this.destination = 'Jakarta, Indonesia',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.departureTime = '08:00',
    this.returnTime = '21:00',
    this.onBack,
    this.onClose,
    this.onStartTrip,
  });

  @override
  State<PickedForYouScreen> createState() => _PickedForYouScreenState();
}

class _PickedForYouScreenState extends State<PickedForYouScreen> {
  int _activeDayIdx = 0;
  final Set<String> _swappedKeys = <String>{};
  bool _isSaved = false;
  late String _departureTimeStr;

  @override
  void initState() {
    super.initState();
    _departureTimeStr = widget.departureTime;
  }

  @override
  void didUpdateWidget(covariant PickedForYouScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.departureTime != oldWidget.departureTime) {
      _departureTimeStr = widget.departureTime;
    }
  }

  int get _effectiveDays => widget.isMulti ? widget.totalDays.clamp(2, 7) : 1;

  int get _visibleDayCount => widget.isMulti
      ? (_effectiveDays < _kMultiDayCurated.length
          ? _effectiveDays
          : _kMultiDayCurated.length)
      : 1;

  _CuratedDayPlan get _activeDayPlan => widget.isMulti
      ? _kMultiDayCurated[_activeDayIdx % _kMultiDayCurated.length]
      : const _CuratedDayPlan(
          dayTitle: 'Day 1 · Heart of Jakarta',
          distance: '14.8 km',
          saved: '38m Saved',
          stops: _kSingleDayCurated,
        );

  Future<void> _pickDepartureTime() async {
    final currentMin =
        SmartLoopService.parseTimeMinutes(_departureTimeStr) ?? (8 * 60);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: currentMin ~/ 60,
        minute: currentMin % 60,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _departureTimeStr =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    });
  }

  int _parseDurationMinutes(String text) {
    final hoursMatch = RegExp(r'(\d+)\s*h').firstMatch(text);
    final minsMatch = RegExp(r'(\d+)\s*m').firstMatch(text);
    final h = hoursMatch != null ? int.tryParse(hoursMatch.group(1)!) ?? 0 : 0;
    final m = minsMatch != null ? int.tryParse(minsMatch.group(1)!) ?? 0 : 0;
    final total = h * 60 + m;
    return total > 0 ? total : 90;
  }

  String _formatDurationMin(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h <= 0) return '${m}m';
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  ({
    String detailKey,
    String serviceId,
    String name,
    String area,
    String img,
    String reason,
    String baseHours,
    int durationMin,
  }) _resolvedStopMeta(int dayIdx, _CuratedStop stop) {
    final isSwapped = _swappedKeys.contains('$dayIdx-${stop.id}');
    final detailKey = isSwapped ? '${stop.id}-alt' : stop.id;
    final name = isSwapped ? stop.altName : stop.name;
    final area = isSwapped ? stop.altArea : stop.area;
    final img = isSwapped ? stop.altImageAsset : stop.imageAsset;
    final reason = isSwapped ? stop.altReason : stop.reason;
    final lower = name.toLowerCase();

    String serviceId = detailKey;
    String baseHours = stop.openHours;
    int durationMin = _parseDurationMinutes(stop.duration);

    if (isSwapped) {
      if (lower.contains('national museum')) {
        serviceId = 'monas-alt';
        baseHours = '08:00 – 16:00';
        durationMin = 90;
      } else if (lower.contains('lapangan banteng')) {
        serviceId = 'istiqlal-alt';
        baseHours = '06:00 – 21:00';
        durationMin = 75;
      } else if (lower.contains('bank indonesia')) {
        serviceId = 'museum-bi';
        baseHours = '08:00 – 15:30';
        durationMin = 90;
      } else if (lower.contains('glodok')) {
        serviceId = 'glodok';
        baseHours = '07:00 – 19:00';
        durationMin = 105;
      } else if (lower.contains('scbd') || lower.contains('ashta')) {
        serviceId = 'grand-indo-alt';
        baseHours = '10:00 – 23:00';
        durationMin = 150;
      } else if (lower.contains('sunda kelapa')) {
        serviceId = 'glodok-alt';
        baseHours = '06:00 – 18:00';
        durationMin = 90;
      } else if (lower.contains('jiexpo') || lower.contains('kemayoran')) {
        serviceId = 'ancol-alt';
        baseHours = '10:00 – 22:00';
        durationMin = 120;
      } else if (lower.contains('ragunan')) {
        serviceId = 'ragunan';
        baseHours = '07:00 – 16:00';
        durationMin = 150;
      } else if (lower.contains('grand indonesia')) {
        serviceId = 'grand-indo';
        baseHours = '10:00 – 22:00';
        durationMin = 150;
      }
    }

    return (
      detailKey: detailKey,
      serviceId: serviceId,
      name: name,
      area: area,
      img: img,
      reason: reason,
      baseHours: baseHours,
      durationMin: durationMin,
    );
  }

  SmartDaySchedule _computeScheduleForDay(int dayIdx, _CuratedDayPlan plan) {
    final modeKey = _modeKey;
    final origin = SmartLoopService.resolveOriginCoords(
      widget.hotel,
      widget.destination,
    );
    final dayDate = DateTime.now().add(Duration(days: dayIdx));
    final legMins = <int>[];
    final orderedStops = <({
      String id,
      String name,
      GeoCoord coord,
      String hours,
      int durationMin,
    })>[];

    for (final stop in plan.stops) {
      final meta = _resolvedStopMeta(dayIdx, stop);
      legMins.add(
        _legMinutesForPickedMode(
          modeKey: modeKey,
          detailKey: meta.detailKey,
          baseMinutes: _extractBaseLegMinutes(stop.transit),
        ),
      );
      orderedStops.add((
        id: meta.serviceId,
        name: meta.name,
        coord: SmartLoopService.resolveStopCoords(
          meta.serviceId,
          area: meta.area,
          city: widget.destination,
        ),
        hours: meta.baseHours,
        durationMin: meta.durationMin,
      ));
    }
    legMins.add(
      _legMinutesForPickedMode(
        modeKey: modeKey,
        detailKey: 'return',
        baseMinutes: 15,
      ),
    );

    final depMin =
        SmartLoopService.parseTimeMinutes(_departureTimeStr) ?? (8 * 60);
    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      orderedStops: orderedStops,
      travelMode: widget.transport,
      departureMin: depMin,
      legMinsOverride: legMins,
      tripWeekday: dayDate.weekday,
      includeLunchBreak: true,
    );
  }

  _TransitGuide _getTransitGuide(String detailKey) {
    if (!widget.isMulti && detailKey == 'kota-tua') {
      return _kKotaTuaSingleDayGuide;
    }
    return _kPublicTransitGuides[detailKey] ?? _kPublicTransitGuides['return']!;
  }

  _PickedTransportKey get _modeKey => _resolvePickedTransport(widget.transport);

  _PickedTransportMeta get _modeMeta => _kPickedTransportMeta[_modeKey]!;

  _DrivingLegGuide _getDrivingGuide(String detailKey) {
    return _kSingleDayDrivingGuides[detailKey] ??
        const _DrivingLegGuide(
          via: 'City Arterial Route',
          parking: 'Designated Stop Parking',
          price: 'Rp 10.000',
          minutes: 12,
        );
  }

  ({int tickets, int transit, int total}) _calcDayCost(
    List<_CuratedStop> stops,
    int dayIdx,
  ) {
    final modeKey = _modeKey;
    int tickets = 0;
    int transit = 0;
    for (final stop in stops) {
      final isSwapped = _swappedKeys.contains('$dayIdx-${stop.id}');
      final key = isSwapped ? '${stop.id}-alt' : stop.id;
      final detail = _kStopDetails[key];
      tickets += _parseRupiah(detail?.fee);
      if (modeKey == _PickedTransportKey.transit) {
        final guide = _getTransitGuide(key);
        transit += _parseRupiah(guide.price);
      } else if (modeKey == _PickedTransportKey.driving) {
        transit += _parseRupiah(_getDrivingGuide(key).price);
      }
    }
    if (modeKey == _PickedTransportKey.transit) {
      transit += _parseRupiah(_kPublicTransitGuides['return']?.price);
    }
    return (tickets: tickets, transit: transit, total: tickets + transit);
  }

  int _calcGrandTotalCost() {
    if (!widget.isMulti) {
      return _calcDayCost(_activeDayPlan.stops, _activeDayIdx).total;
    }
    int sum = 0;
    for (int d = 0; d < _visibleDayCount; d++) {
      sum += _calcDayCost(_kMultiDayCurated[d].stops, d).total;
    }
    return sum;
  }

  List<ActiveTripDayPlan> _buildActiveDayPlans() {
    final count = _visibleDayCount;
    return List<ActiveTripDayPlan>.generate(count, (dIdx) {
      final plan = _kMultiDayCurated[dIdx % _kMultiDayCurated.length];
      final schedule = _computeScheduleForDay(dIdx, plan);
      final parts = plan.dayTitle.split(' · ');
      final theme =
          parts.length > 1 ? parts.sublist(1).join(' · ') : plan.dayTitle;
      final distKm =
          double.tryParse(plan.distance.replaceAll(RegExp(r'[^0-9.]'), '')) ??
              12.4;
      final totalTransitMin = schedule.stops.fold<int>(
            0,
            (sum, s) => sum + s.legMin,
          ) +
          schedule.returnLegMin;
      final stops = List<ActiveTripStop>.generate(plan.stops.length, (i) {
        final stop = plan.stops[i];
        final meta = _resolvedStopMeta(dIdx, stop);
        final sched = i < schedule.stops.length ? schedule.stops[i] : null;
        return ActiveTripStop(
          id: meta.serviceId,
          name: meta.name,
          area: meta.area,
          durationMin: sched?.visitDurationMin ?? meta.durationMin,
          hours: (sched != null && sched.effectiveHours.isNotEmpty)
              ? sched.effectiveHours
              : meta.baseHours,
          imageAsset: meta.img,
          mapCoord: _kCuratedCoords[meta.detailKey] ?? const Offset(185, 236),
        );
      });
      return ActiveTripDayPlan(
        day: dIdx + 1,
        theme: theme,
        distKm: distKm,
        transitMin: totalTransitMin,
        stops: stops,
      );
    });
  }

  void _toggleSwap(int dayIdx, String stopId) {
    final key = '$dayIdx-$stopId';
    setState(() {
      if (_swappedKeys.contains(key)) {
        _swappedKeys.remove(key);
      } else {
        _swappedKeys.add(key);
      }
    });
  }

  void _openStopDetailSheet(int dayIdx, _CuratedStop stop, int stopIndex) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final plan = widget.isMulti
                ? _kMultiDayCurated[dayIdx % _kMultiDayCurated.length]
                : _activeDayPlan;
            final schedule = _computeScheduleForDay(dayIdx, plan);
            final schedStop = stopIndex < schedule.stops.length
                ? schedule.stops[stopIndex]
                : null;
            final meta = _resolvedStopMeta(dayIdx, stop);
            final detail = _kStopDetails[meta.detailKey] ??
                const _StopDetail(
                  fee: 'Free',
                  ticketNote: 'Standard public access.',
                  desc: '',
                  highlights: [],
                );
            final displayName = meta.name;
            final displayArea = meta.area;
            final displayImg = meta.img;
            final displayReason = meta.reason;
            final displayTime = schedStop?.timeRange ?? stop.time;
            final displayHours =
                (schedStop != null && schedStop.effectiveHours.isNotEmpty)
                    ? schedStop.effectiveHours
                    : meta.baseHours;
            final displayDuration = _formatDurationMin(
              schedStop?.visitDurationMin ?? meta.durationMin,
            );

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              decoration: const BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).padding.bottom + 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          child: Image.asset(
                            displayImg,
                            height: 176,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 176,
                              color: FuntaColors.surfaceContainer,
                              child: const Icon(
                                Icons.landscape_rounded,
                                size: 42,
                                color: FuntaColors.outline,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Material(
                            color: FuntaColors.surface.withValues(alpha: 0.9),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.of(sheetCtx).pop(),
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
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: FuntaColors.surface.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              displayArea,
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                displayTime,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.primary,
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
                                      Icons.confirmation_number_outlined,
                                      size: 13,
                                      color: FuntaColors.onTertiaryFixed,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      detail.fee == 'Free'
                                          ? 'Free Entry'
                                          : 'Ticket ${detail.fee}',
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
                            displayName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            detail.desc,
                            style: const TextStyle(
                              fontSize: 13,
                              color: FuntaColors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _buildSheetStat('ENTRY FEE', detail.fee),
                              const SizedBox(width: 8),
                              _buildSheetStat('OPEN HOURS', displayHours),
                              const SizedBox(width: 8),
                              _buildSheetStat('DURATION', displayDuration),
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
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: FuntaColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    detail.ticketNote,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: FuntaColors.onSurfaceVariant,
                                      height: 1.38,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: FuntaColors.tertiaryFixed
                                  .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 15,
                                  color: FuntaColors.onTertiaryFixed,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'WHY FUNTA PICKED THIS',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: FuntaColors.onTertiaryFixed,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        displayReason,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onTertiaryFixed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (detail.highlights.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: detail.highlights
                                  .map(
                                    (h) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FuntaColors.surfaceContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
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
                                  )
                                  .toList(),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Material(
                                color: FuntaColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(999),
                                child: InkWell(
                                  onTap: () {
                                    _toggleSwap(dayIdx, stop.id);
                                    setModalState(() {});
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
                                          Icons.swap_horiz_rounded,
                                          size: 18,
                                          color: FuntaColors.primary,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Swap Stop',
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
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => Navigator.of(sheetCtx).pop(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        FuntaColors.primaryContainer,
                                    foregroundColor:
                                        FuntaColors.onPrimaryContainer,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: const StadiumBorder(),
                                    elevation: 0,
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
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSheetStat(String label, String value) {
    return Expanded(
      child: Container(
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
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: FuntaColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMapTap() {
    if (widget.isMulti) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (routeCtx) => LiveRouteNavigationScreen(
            tripName: widget.tripName,
            hotel: widget.hotel,
            transport: widget.transport,
            dayPlans: _buildActiveDayPlans(),
            initialDayIdx: _activeDayIdx,
            onBack: () => Navigator.of(routeCtx).pop(),
          ),
        ),
      );
      return;
    }
    final navStops = _activeDayPlan.stops.map((stop) {
      final isSwapped = _swappedKeys.contains('0-${stop.id}');
      final resolvedKey = isSwapped ? '${stop.id}-alt' : stop.id;
      return SingleDayNavStop(
        id: stop.id,
        guideKey: resolvedKey,
        name: isSwapped ? stop.altName : stop.name,
      );
    }).toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => SingleDayLiveNavigationScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          distLabel: _activeDayPlan.distance,
          stops: navStops,
          initialLegIdx: 0,
          onBack: () => Navigator.of(routeCtx).pop(),
          onFinishTrip: () {
            Navigator.of(routeCtx).pop();
            _handleStartTrip();
          },
        ),
      ),
    );
  }

  void _handleSaveOnly() {
    final days = widget.isMulti ? _visibleDayCount : 1;
    final stopsCount = widget.isMulti
        ? List<int>.generate(
            days,
            (i) => _kMultiDayCurated[i % _kMultiDayCurated.length].stops.length,
          ).fold<int>(0, (a, b) => a + b)
        : _activeDayPlan.stops.length;
    final totalCost = _calcGrandTotalCost();
    final costLabel = totalCost >= 1000
        ? 'Rp ${(totalCost / 1000).round()}K'
        : _formatRupiah(totalCost);
    final heroImg = widget.isMulti
        ? 'assets/images/jakarta_waterfront_loop.jpg'
        : (_activeDayPlan.stops.isNotEmpty
            ? _activeDayPlan.stops.first.imageAsset
            : 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg');

    final activeSchedule = _computeScheduleForDay(_activeDayIdx, _activeDayPlan);
    final effectiveDep = activeSchedule.effectiveDepartureTime;
    final effectiveRet = activeSchedule.returnTime;

    ActiveTripProgressService.instance.saveTrip(
      SavedTripSnapshot(
        id: 'picked-${widget.tripName.toLowerCase()}-${widget.isMulti ? days : 1}',
        tripName: widget.tripName,
        destination: widget.destination,
        hotel: widget.hotel,
        transport: widget.transport,
        departureTime: effectiveDep,
        returnTime: effectiveRet,
        isMulti: widget.isMulti,
        totalDays: days,
        isCustom: false,
        stopsCount: stopsCount,
        distanceLabel: widget.isMulti ? '42.5 km' : _activeDayPlan.distance,
        costLabel: costLabel,
        imageAsset: heroImg,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        estimatedCostIdr: totalCost,
        dayPlans: widget.isMulti ? _buildActiveDayPlans() : null,
      ),
    );
    setState(() => _isSaved = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Saved "${widget.tripName}" to My Trips'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _handleStartTrip() {
    setState(() => _isSaved = true);
    final today = DateTime.now();
    if (widget.isMulti) {
      final builtPlans = _buildActiveDayPlans();
      final day0Schedule = _computeScheduleForDay(0, _kMultiDayCurated.first);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (routeContext) => ActiveMultiDayTripScreen(
            tripName: widget.tripName,
            hotel: widget.hotel,
            transport: widget.transport,
            departureTime: day0Schedule.effectiveDepartureTime,
            dayPlans: builtPlans,
            startDate: today,
            onBack: () => Navigator.of(routeContext).pop(),
            onFinishTrip: () {
              Navigator.of(routeContext).pop();
              widget.onStartTrip?.call();
            },
          ),
        ),
      );
      return;
    }

    final schedule = _computeScheduleForDay(0, _activeDayPlan);
    final builtSingleStops = List<SingleDayStopItem>.generate(
      _activeDayPlan.stops.length,
      (i) {
        final stop = _activeDayPlan.stops[i];
        final meta = _resolvedStopMeta(0, stop);
        final sched = i < schedule.stops.length ? schedule.stops[i] : null;
        return SingleDayStopItem(
          id: meta.serviceId,
          guideKey: meta.detailKey,
          name: meta.name,
          area: meta.area,
          time: sched?.timeRange ?? stop.time,
          duration: _formatDurationMin(
            sched?.visitDurationMin ?? meta.durationMin,
          ),
          openHours: (sched != null && sched.effectiveHours.isNotEmpty)
              ? sched.effectiveHours
              : meta.baseHours,
          transit: sched != null
              ? '${sched.legMin} min · ${stop.transit.split('·').last.trim()}'
              : stop.transit,
          imageAsset: meta.img,
          mapCoord: _kCuratedCoords[meta.detailKey] ?? const Offset(185, 236),
        );
      },
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ActiveSingleDayTripScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          departureTime: schedule.effectiveDepartureTime,
          returnTime: schedule.returnTime,
          distLabel: _activeDayPlan.distance,
          stops: builtSingleStops,
          tripDate: today,
          onBack: () => Navigator.of(routeContext).pop(),
          onSaveExit: widget.onClose != null
              ? () {
                  Navigator.of(routeContext).pop();
                  widget.onClose!();
                }
              : null,
          onFinishTrip: () {
            Navigator.of(routeContext).pop();
            widget.onStartTrip?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final dayPlan = _activeDayPlan;
    final schedule = _computeScheduleForDay(_activeDayIdx, dayPlan);
    final dayCost = _calcDayCost(dayPlan.stops, _activeDayIdx);
    final grandTotal = _calcGrandTotalCost();
    final modeMeta = _modeMeta;
    final modeKey = modeMeta.key;
    final showPublic = modeKey == _PickedTransportKey.transit;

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
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: widget.onBack ??
                              () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 22,
                            color: FuntaColors.onSurface,
                          ),
                          tooltip: 'Back to Create Trip',
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'FUNTA Picked For You',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                widget.isMulti
                                    ? '${widget.tripName} · Optimized'
                                    : '${widget.tripName} · ${modeMeta.headerLabel}',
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
                        IconButton(
                          onPressed: widget.onClose ??
                              widget.onBack ??
                              () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 22,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                          tooltip: 'Close to My Trips',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 130 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Hero Card
                      _buildHeroCard(dayPlan, schedule),
                      const SizedBox(height: 16),

                      // Estimated Trip Cost Summary Card
                      _buildCostSummaryCard(
                        dayCost: dayCost,
                        grandTotal: grandTotal,
                        modeMeta: modeMeta,
                      ),
                      if (schedule.warnings.isNotEmpty ||
                          schedule.wasDepartureAdjusted) ...[
                        const SizedBox(height: 12),
                        _buildOpeningSyncBanner(schedule),
                      ],
                      const SizedBox(height: 20),

                      // Multi-Day Tabs & Theme Strip
                      if (widget.isMulti) ...[
                        _buildDayTabsSection(dayPlan),
                        const SizedBox(height: 20),
                      ],

                      // Section Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.isMulti
                                ? 'Step-by-Step Route'
                                : 'Recommended Stops',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          if (widget.isMulti)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: FuntaColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Text(
                                    'Circular Flow',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            const Text(
                              'Tap Swap to customize',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Start Anchor
                      _buildStartAnchor(schedule),

                      // Stops + Transit Connectors + Lunch Break
                      for (int i = 0; i < dayPlan.stops.length; i++) ...[
                        const SizedBox(height: 10),
                        Builder(
                          builder: (_) {
                            final stop = dayPlan.stops[i];
                            final meta = _resolvedStopMeta(_activeDayIdx, stop);
                            final legMin = i < schedule.stops.length
                                ? schedule.stops[i].legMin
                                : _legMinutesForPickedMode(
                                    modeKey: modeKey,
                                    detailKey: meta.detailKey,
                                    baseMinutes:
                                        _extractBaseLegMinutes(stop.transit),
                                  );
                            return _buildTransitConnector(
                              labelText: i == 0
                                  ? 'Stay → Stop 1'
                                  : 'Stop $i → Stop ${i + 1}',
                              timeText: '$legMin min',
                              guide: _getTransitGuide(meta.detailKey),
                              drivingGuide: _getDrivingGuide(meta.detailKey),
                              modeMeta: modeMeta,
                              showPublic: showPublic,
                            );
                          },
                        ),
                        if (i < schedule.stops.length &&
                            schedule.stops[i].adjustmentNote != null) ...[
                          const SizedBox(height: 8),
                          _buildScheduleBufferNote(
                            schedule.stops[i].adjustmentNote!,
                            isWarning: schedule.stops[i].arrivedClosed ||
                                schedule.stops[i].closedOnDate,
                          ),
                        ],
                        const SizedBox(height: 10),
                        _buildStopCard(
                          i,
                          dayPlan.stops[i],
                          i < schedule.stops.length ? schedule.stops[i] : null,
                        ),
                        if (schedule.lunchAfterStopIndex == i &&
                            schedule.lunchStartMin != null) ...[
                          const SizedBox(height: 10),
                          _buildLunchBreakTimelineCard(schedule),
                        ],
                      ],

                      // Return Connector
                      const SizedBox(height: 10),
                      _buildTransitConnector(
                        labelText: 'Stop ${dayPlan.stops.length} → Return',
                        timeText: '${schedule.returnLegMin} min',
                        guide: _kPublicTransitGuides['return']!,
                        drivingGuide: _getDrivingGuide('return'),
                        modeMeta: modeMeta,
                        showPublic: showPublic,
                      ),
                      const SizedBox(height: 10),

                      // Return Anchor
                      _buildReturnAnchor(schedule),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${dayPlan.stops.length} stops · ${dayPlan.distance} · ${widget.isMulti ? widget.transport : modeMeta.footerLabel}',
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
                        _isSaved ? 'Saved to My Trips' : 'Ready to go',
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
                      _buildFooterOutlineButton(
                        icon: Icons.map_outlined,
                        label: 'Map',
                        iconColor: FuntaColors.primary,
                        active: false,
                        onTap: _handleMapTap,
                      ),
                      const SizedBox(width: 8),
                      _buildFooterOutlineButton(
                        icon: _isSaved
                            ? Icons.bookmark_added_rounded
                            : Icons.bookmark_add_outlined,
                        label: _isSaved ? 'Saved' : 'Save',
                        iconColor: _isSaved
                            ? FuntaColors.onPrimaryFixedVariant
                            : FuntaColors.primary,
                        active: _isSaved,
                        onTap: _handleSaveOnly,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _handleStartTrip,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FuntaColors.primaryContainer,
                            foregroundColor: FuntaColors.onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            shape: const StadiumBorder(),
                            elevation: 4,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Save & Start',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.check_circle_rounded, size: 18),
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

  Widget _buildFooterOutlineButton({
    required IconData icon,
    required String label,
    required Color iconColor,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: active
          ? FuntaColors.primaryFixed
          : FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? FuntaColors.primary.withValues(alpha: 0.3)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.5),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F202033),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? FuntaColors.onPrimaryFixedVariant
                      : FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(_CuratedDayPlan dayPlan, SmartDaySchedule schedule) {
    final hasWarning = schedule.warnings.isNotEmpty;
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
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.isMulti
                          ? '$_effectiveDays-Day Curated Loops'
                          : 'Curated Circular Route',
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
                  color: hasWarning
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.25)
                      : FuntaColors.surfaceContainerLowest
                          .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  hasWarning
                      ? '${schedule.warnings.length} Hours Alert'
                      : '100% Open Match',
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
            widget.isMulti
                ? "$_effectiveDays days of Jakarta's best, auto-grouped"
                : 'Handpicked Jakarta highlights, zero backtracking',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
              height: 1.25,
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
                  'Start & end at ${widget.hotel}',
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
            children: [
              _buildMetricTile('${dayPlan.stops.length} Stops', 'Top Picks'),
              const SizedBox(width: 8),
              _buildMetricTile(dayPlan.distance, 'Shortest Loop'),
              const SizedBox(width: 8),
              _buildMetricTile(dayPlan.saved, 'vs. Unordered'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String value, String label) {
    return Expanded(
      child: Container(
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
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: FuntaColors.onPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummaryCard({
    required ({int tickets, int transit, int total}) dayCost,
    required int grandTotal,
    required _PickedTransportMeta modeMeta,
  }) {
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
                        fontSize: 15,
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
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  Text(
                    widget.isMulti
                        ? 'DAY ${_activeDayIdx + 1} EST.'
                        : 'TRIP EST.',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurfaceVariant,
                      letterSpacing: 0.3,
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
                child: _buildCostMiniTile(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Tickets',
                  amount: _formatRupiah(dayCost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCostMiniTile(
                  icon: modeMeta.costTileIcon,
                  label: modeMeta.costTileLabel,
                  amount: _formatRupiah(dayCost.transit),
                ),
              ),
            ],
          ),
          if (widget.isMulti) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: FuntaColors.primaryFixed.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FuntaColors.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total ($_visibleDayCount Days Estimate)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onPrimaryFixedVariant,
                    ),
                  ),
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
        ],
      ),
    );
  }

  Widget _buildCostMiniTile({
    required IconData icon,
    required String label,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: FuntaColors.primary),
          const SizedBox(width: 5),
          Expanded(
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
          const SizedBox(width: 4),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTabsSection(_CuratedDayPlan dayPlan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daily Curated Loops',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Text(
              '$_effectiveDays Days · Auto-grouped by area',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: FuntaColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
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
              for (int i = 0; i < _visibleDayCount; i++) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _activeDayIdx = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: i == _activeDayIdx
                            ? FuntaColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Day ${i + 1}',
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
                if (i != _visibleDayCount - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: FuntaColors.primaryFixed.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: FuntaColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      size: 16,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        dayPlan.dayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Tap Swap to adjust',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOpeningSyncBanner(SmartDaySchedule schedule) {
    final hasWarnings = schedule.warnings.isNotEmpty;
    final bg = hasWarnings
        ? const Color(0xFFFEF3C7)
        : FuntaColors.primaryFixed.withValues(alpha: 0.55);
    final fg = hasWarnings
        ? const Color(0xFF92400E)
        : FuntaColors.onPrimaryFixedVariant;
    final lines = <String>[
      if (schedule.wasDepartureAdjusted)
        'Departure tuned to ${schedule.effectiveDepartureTime} so you arrive at opening time.',
      ...schedule.warnings,
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < lines.length; i++) ...[
            if (i > 0) const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  hasWarnings
                      ? Icons.warning_amber_rounded
                      : Icons.schedule_rounded,
                  size: 15,
                  color: fg,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    lines[i],
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ],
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
              isWarning
                  ? Icons.schedule_rounded
                  : Icons.access_time_filled_rounded,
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

  Widget _buildLunchBreakTimelineCard(SmartDaySchedule schedule) {
    final startMin = schedule.lunchStartMin ?? (12 * 60);
    final endMin = startMin + schedule.lunchDurationMin;
    final window =
        '${SmartLoopService.formatMinutesAsTime(startMin)} – ${SmartLoopService.formatMinutesAsTime(endMin)}';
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
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${schedule.lunchDurationMin}m',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF92400E),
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

  Widget _buildStartAnchor(SmartDaySchedule schedule) {
    final depStr = schedule.effectiveDepartureTime;
    final prefix = widget.isMulti ? 'START' : 'DEPART';
    final badgeLabel = schedule.wasDepartureAdjusted
        ? '$prefix · $depStr (from $_departureTimeStr)'
        : '$prefix · $depStr';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: FuntaColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hotel_rounded,
                    size: 15,
                    color: FuntaColors.onPrimary,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.only(top: 6),
                    color: FuntaColors.primary.withValues(alpha: 0.25),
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
                          badgeLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.primary,
                            letterSpacing: 0.3,
                            fontFeatures: [FontFeature.tabularFigures()],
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
                      onTap: _pickDepartureTime,
                      borderRadius: BorderRadius.circular(999),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Text(
                          'Change Time',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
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

  Widget _buildReturnAnchor(SmartDaySchedule schedule) {
    final returnTime = schedule.returnTime;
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
                  margin: const EdgeInsets.only(bottom: 6),
                  color: FuntaColors.primary.withValues(alpha: 0.25),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: FuntaColors.tertiaryFixed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.flag_rounded,
                    size: 15,
                    color: FuntaColors.onTertiaryFixed,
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
                          widget.isMulti
                              ? 'FINISH · $returnTime'
                              : 'RETURN LOOP · $returnTime',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.onSurfaceVariant,
                            letterSpacing: 0.3,
                            fontFeatures: [FontFeature.tabularFigures()],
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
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
    required _TransitGuide guide,
    required _DrivingLegGuide drivingGuide,
    required _PickedTransportMeta modeMeta,
    required bool showPublic,
  }) {
    final icon = modeMeta.connectorIcon;
    final rides = guide.rides;

    Widget card;
    if (showPublic && rides != null && rides.length > 1) {
      card = Container(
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
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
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
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFareBadge(guide.price),
                    const SizedBox(width: 6),
                    _buildTimeBadge(timeText),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (int rIdx = 0; rIdx < rides.length; rIdx++) ...[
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.8),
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
                            rides[rIdx].line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            rides[rIdx].route,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: rides[rIdx].fare == 'Included'
                            ? FuntaColors.primaryFixed.withValues(alpha: 0.8)
                            : FuntaColors.tertiaryFixed.withValues(alpha: 0.7),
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
      );
    } else if (showPublic) {
      final parts = (guide.how ?? '').split(' · ');
      final linePart = parts.isNotEmpty
          ? parts[0].replaceFirst(RegExp(r'^Take\s+'), '')
          : '';
      final routePart =
          parts.length > 1 ? parts.sublist(1).join(' · ') : (guide.how ?? '');

      card = Container(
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
                _buildFareBadge(guide.price),
                const SizedBox(width: 6),
                _buildTimeBadge(timeText),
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
    } else if (modeMeta.key == _PickedTransportKey.driving) {
      card = Container(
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
                    '$labelText · ${drivingGuide.via}',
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
                _buildFareBadge(drivingGuide.price),
                const SizedBox(width: 6),
                _buildTimeBadge(timeText),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              drivingGuide.parking,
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
    } else {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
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
                      text: ' · ${modeMeta.shortLabel}',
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
            const SizedBox(width: 8),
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
                  decoration: const BoxDecoration(
                    color: FuntaColors.primaryFixed,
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
          Expanded(child: card),
        ],
      ),
    );
  }

  Widget _buildFareBadge(String price) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        price,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onTertiaryFixed,
        ),
      ),
    );
  }

  Widget _buildTimeBadge(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FuntaColors.primaryFixed,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        time,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onPrimaryFixedVariant,
        ),
      ),
    );
  }

  Widget _buildStopCard(
    int idx,
    _CuratedStop stop,
    SmartScheduledStop? scheduledStop,
  ) {
    final meta = _resolvedStopMeta(_activeDayIdx, stop);
    final displayName = meta.name;
    final displayArea = meta.area;
    final displayImg = meta.img;
    final displayReason = meta.reason;
    final detail = _kStopDetails[meta.detailKey];
    final feeLabel = (detail == null || detail.fee == 'Free')
        ? 'Free Entry'
        : 'Entry ${detail.fee}';
    final displayTime = scheduledStop?.timeRange ?? stop.time;
    final displayDur = _formatDurationMin(
      scheduledStop?.visitDurationMin ?? meta.durationMin,
    );
    final displayHours =
        (scheduledStop != null && scheduledStop.effectiveHours.isNotEmpty)
            ? scheduledStop.effectiveHours
            : meta.baseHours;
    final isClosedRisk = (scheduledStop?.closedOnDate ?? false) ||
        (scheduledStop?.arrivedClosed ?? false);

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
                    '${idx + 1}',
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
            child: GestureDetector(
              onTap: () => _openStopDetailSheet(_activeDayIdx, stop, idx),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isClosedRisk
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.55)
                        : FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  displayTime,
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  displayDur,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _buildCardActionChip(
                          icon: Icons.info_outline_rounded,
                          label: 'Detail',
                          color: FuntaColors.onSurfaceVariant,
                          onTap: () =>
                              _openStopDetailSheet(_activeDayIdx, stop, idx),
                        ),
                        const SizedBox(width: 6),
                        _buildCardActionChip(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Swap',
                          color: FuntaColors.primary,
                          onTap: () => _toggleSwap(_activeDayIdx, stop.id),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            displayImg,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 80,
                              height: 80,
                              color: FuntaColors.surfaceContainer,
                              child: const Icon(
                                Icons.place_rounded,
                                color: FuntaColors.primary,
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
                                displayName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.onSurface,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.isMulti
                                    ? '$displayArea · Open $displayHours'
                                    : '$displayArea · $displayDur',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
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
                                          Icons.confirmation_number_outlined,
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
                                            color: FuntaColors
                                                .onPrimaryFixedVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!widget.isMulti)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isClosedRisk
                                            ? const Color(0xFFFEF3C7)
                                            : FuntaColors.surfaceContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        'Open $displayHours',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: isClosedRisk
                                              ? const Color(0xFF92400E)
                                              : FuntaColors.onSurfaceVariant,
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
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color:
                            FuntaColors.tertiaryFixed.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: FuntaColors.onTertiaryFixed,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              displayReason,
                              style: const TextStyle(
                                fontSize: 11,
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
        ],
      ),
    );
  }

  Widget _buildCardActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
