import 'package:material_ui/material_ui.dart';

class CuratedStop {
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

  const CuratedStop({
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

class CuratedDayPlan {
  final String dayTitle;
  final String distance;
  final String saved;
  final List<CuratedStop> stops;

  const CuratedDayPlan({
    required this.dayTitle,
    required this.distance,
    required this.saved,
    required this.stops,
  });
}

class TransitRide {
  final String line;
  final String route;
  final String fare;

  const TransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class TransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<TransitRide>? rides;

  const TransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

class StopDetail {
  final String fee;
  final String ticketNote;
  final String desc;
  final List<String> highlights;

  const StopDetail({
    required this.fee,
    required this.ticketNote,
    required this.desc,
    required this.highlights,
  });
}

const CuratedStop kMonasStop = CuratedStop(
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

const CuratedStop kIstiqlalStop = CuratedStop(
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

const CuratedStop kKotaTuaStop = CuratedStop(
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

const CuratedStop kGrandIndoStop = CuratedStop(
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

const List<CuratedStop> kSingleDayCurated = [
  kMonasStop,
  kIstiqlalStop,
  kKotaTuaStop,
  kGrandIndoStop,
];

const List<CuratedDayPlan> kMultiDayCurated = [
  CuratedDayPlan(
    dayTitle: 'Day 1 · Heart of Jakarta',
    distance: '12.4 km',
    saved: '32m Saved',
    stops: [kMonasStop, kIstiqlalStop, kGrandIndoStop],
  ),
  CuratedDayPlan(
    dayTitle: 'Day 2 · Old Town & Waterfront',
    distance: '18.2 km',
    saved: '44m Saved',
    stops: [
      CuratedStop(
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
        altImageAsset: 'assets/images/dest_museum_bank_indonesia_jakarta.jpg',
        altReason: 'Air-conditioned heritage galleries across the square',
      ),
      CuratedStop(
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
      CuratedStop(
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
  CuratedDayPlan(
    dayTitle: 'Day 3 · Culture & Modern Skyline',
    distance: '21.0 km',
    saved: '36m Saved',
    stops: [
      CuratedStop(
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
      CuratedStop(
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

const Map<String, TransitGuide> kPublicTransitGuides = {
  'monas': TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'monas-alt': TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': TransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'istiqlal-alt': TransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'grand-indo': TransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      TransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      TransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'grand-indo-alt': TransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'kota-tua': TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'kota-tua-alt': TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok': TransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok-alt': TransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Sunda Kelapa',
    price: 'Rp 3.500',
  ),
  'ancol': TransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      TransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Kota',
        fare: 'Rp 3.500',
      ),
      TransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'ancol-alt': TransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Kemayoran',
    price: 'Rp 3.500',
  ),
  'tmii': TransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      TransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      TransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'tmii-alt': TransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'scbd': TransitGuide(
    how: 'Take MRT Jakarta · Senayan → Istora Mandiri (SCBD)',
    price: 'Rp 5.000',
  ),
  'scbd-alt': TransitGuide(
    how: 'Take MRT Jakarta · Istora → Bundaran HI',
    price: 'Rp 5.000',
  ),
  'return': TransitGuide(
    how: 'Take TransJakarta Koridor 1 / MRT → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const TransitGuide kKotaTuaSingleDayGuide = TransitGuide(
  price: 'Rp 3.500',
  transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
  rides: [
    TransitRide(
      line: 'TransJakarta Koridor 2',
      route: 'Juanda → Harmoni',
      fare: 'Rp 3.500',
    ),
    TransitRide(
      line: 'TransJakarta Koridor 1',
      route: 'Harmoni → Kota Tua',
      fare: 'Included',
    ),
  ],
);

const Map<String, StopDetail> kStopDetails = {
  'monas': StopDetail(
    fee: 'Rp 15.000',
    ticketNote:
        'Park & museum entry Rp 15.000 · Top deck (Pelataran Puncak) Rp 24.000.',
    desc:
        'Indonesia’s 132m independence monument at Merdeka Square with a history museum and panoramic observation deck.',
    highlights: ['Skyline View', 'History Museum', 'Morning Breeze'],
  ),
  'monas-alt': StopDetail(
    fee: 'Rp 25.000',
    ticketNote:
        'Domestic adult Rp 25.000 · Foreign visitor Rp 50.000 (cashless QRIS).',
    desc:
        'Premier archaeological and cultural museum housing 140,000+ artifacts from across the archipelago.',
    highlights: ['Air-Conditioned', 'Heritage Galleries', 'QRIS Ready'],
  ),
  'istiqlal': StopDetail(
    fee: 'Free',
    ticketNote:
        'Free entry for all visitors · Modest attire & shoe bag provided at gate.',
    desc:
        'Southeast Asia’s largest mosque paired across the street with Neo-Gothic Jakarta Cathedral via the Tunnel of Friendship.',
    highlights: ['Twin Landmarks', 'Free Entry', 'Guided Tour'],
  ),
  'istiqlal-alt': StopDetail(
    fee: 'Free',
    ticketNote: 'Open public park · Evening fountain show free on weekends.',
    desc:
        'Spacious civic square anchored by the West Irian Liberation Monument and shaded walking paths.',
    highlights: ['Open Park', 'Fountain Plaza', 'Photo Spot'],
  ),
  'kota-tua': StopDetail(
    fee: 'Free',
    ticketNote:
        'Square is free · Fatahillah & Wayang Museums Rp 5.000–Rp 10.000.',
    desc:
        'Historic 17th-century Dutch colonial square surrounded by museums, vintage bikes, and Cafe Batavia.',
    highlights: ['Colonial Architecture', 'Cafe Batavia', 'Museums'],
  ),
  'kota-tua-alt': StopDetail(
    fee: 'Free',
    ticketNote:
        'Free to explore · Street food & coffee budget ~Rp 30.000–Rp 60.000.',
    desc:
        'Jakarta’s oldest Chinatown famous for Petak Sembilan market, Kopi Es Tak Kie, and heritage temples.',
    highlights: ['Street Food', 'Heritage Market', 'Morning Walk'],
  ),
  'grand-indo': StopDetail(
    fee: 'Free',
    ticketNote:
        'Free mall & Bundaran HI skybridge access · Dining & shopping pay-as-you-go.',
    desc:
        'Flagship lifestyle mall overlooking the iconic Bundaran HI fountain and MRT hub.',
    highlights: ['Bundaran HI View', 'Dining Hub', 'MRT Direct'],
  ),
  'grand-indo-alt': StopDetail(
    fee: 'Free',
    ticketNote:
        'Free public district · Rooftop cafes & Ashta District 8 open daily.',
    desc:
        'Modern financial and lifestyle enclave with shaded pedestrian walkways, galleries, and rooftop dining.',
    highlights: ['Urban Skyline', 'Specialty Coffee', 'Ashta District 8'],
  ),
  'glodok': StopDetail(
    fee: 'Free',
    ticketNote:
        'Free entry · Traditional snacks & kopi average Rp 20.000–Rp 50.000.',
    desc:
        'Bustling heritage Chinatown alleyways with centuries-old temples and legendary Jakarta street eats.',
    highlights: ['Kopi Es Tak Kie', 'Petak Enam', 'Culinary'],
  ),
  'glodok-alt': StopDetail(
    fee: 'Rp 2.500',
    ticketNote: 'Port entry ticket Rp 2.500 per person · Boat tour optional.',
    desc:
        'Historic spice-trade harbor lined with towering traditional wooden Phinisi schooners.',
    highlights: ['Phinisi Ships', 'Harbor Breeze', 'Photography'],
  ),
  'ancol': StopDetail(
    fee: 'Rp 30.000',
    ticketNote:
        'Ancol gate ticket Rp 30.000 per person · Beachfront promenade included.',
    desc:
        'North Jakarta’s waterfront recreation bay with seaside boardwalks, sunset piers, and seafood dining.',
    highlights: ['Sunset Pier', 'Sea Breeze', 'Waterfront Dining'],
  ),
  'ancol-alt': StopDetail(
    fee: 'Rp 50.000',
    ticketNote: 'Exhibition & night market entry varies Rp 35.000–Rp 50.000.',
    desc:
        'Major convention and festival ground hosting seasonal fairs, concerts, and night food bazaars.',
    highlights: ['Night Market', 'Live Events', 'Food Stalls'],
  ),
  'tmii': StopDetail(
    fee: 'Rp 35.000',
    ticketNote:
        'Gate ticket Rp 35.000 · Cable car & museum pavilions Rp 15.000–Rp 50.000.',
    desc:
        'Expansive cultural park showcasing traditional architecture and heritage from all 38 Indonesian provinces.',
    highlights: ['38 Pavilions', 'Cable Car', 'Cultural Park'],
  ),
  'tmii-alt': StopDetail(
    fee: 'Rp 4.000',
    ticketNote:
        'Park entry Rp 4.000 via JakCard · Schmutzer Primate Center Rp 7.500.',
    desc:
        '140-hectare tropical urban forest and wildlife park in South Jakarta.',
    highlights: ['Rainforest Canopy', 'Family Friendly', 'Budget Entry'],
  ),
  'scbd': StopDetail(
    fee: 'Free',
    ticketNote: 'Free public access · Specialty coffee & dining pay-as-you-go.',
    desc:
        'Trendy South Jakarta neighborhood blending tree-lined Senopati cafes with sleek SCBD skyscrapers.',
    highlights: ['Senopati Cafes', 'Art Spaces', 'Sunset Skyline'],
  ),
  'scbd-alt': StopDetail(
    fee: 'Free',
    ticketNote: 'Free entry · Direct pedestrian access to Thamrin hotels.',
    desc:
        'Convenient final stop for Indonesian souvenirs, local fashion, and dinner before returning.',
    highlights: ['Souvenirs', 'Near Hotel', 'Late Dining'],
  ),
};

const Map<String, Offset> kCuratedCoords = {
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

enum PickedTransportKey { transit, driving, cycling, walking }

class PickedTransportMeta {
  final PickedTransportKey key;
  final String headerLabel;
  final String footerLabel;
  final String shortLabel;
  final String costSubtitle;
  final IconData costTileIcon;
  final String costTileLabel;
  final IconData connectorIcon;

  const PickedTransportMeta({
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

const Map<PickedTransportKey, PickedTransportMeta> kPickedTransportMeta = {
  PickedTransportKey.transit: PickedTransportMeta(
    key: PickedTransportKey.transit,
    headerLabel: 'Transit',
    footerLabel: 'Public Transportation',
    shortLabel: 'Transit',
    costSubtitle: 'Entry tickets + public transit',
    costTileIcon: Icons.directions_transit_rounded,
    costTileLabel: 'Public Transit',
    connectorIcon: Icons.directions_transit_rounded,
  ),
  PickedTransportKey.driving: PickedTransportMeta(
    key: PickedTransportKey.driving,
    headerLabel: 'Drive',
    footerLabel: 'Private Car',
    shortLabel: 'Driving',
    costSubtitle: 'Entry tickets + est. parking',
    costTileIcon: Icons.local_parking_rounded,
    costTileLabel: 'Parking',
    connectorIcon: Icons.directions_car_rounded,
  ),
  PickedTransportKey.cycling: PickedTransportMeta(
    key: PickedTransportKey.cycling,
    headerLabel: 'Cycling',
    footerLabel: 'Cycling',
    shortLabel: 'Cycling',
    costSubtitle: 'Entry tickets · Rp 0 cycling',
    costTileIcon: Icons.directions_bike_rounded,
    costTileLabel: 'Cycling',
    connectorIcon: Icons.directions_bike_rounded,
  ),
  PickedTransportKey.walking: PickedTransportMeta(
    key: PickedTransportKey.walking,
    headerLabel: 'Walking',
    footerLabel: 'Walking',
    shortLabel: 'Walking',
    costSubtitle: 'Entry tickets · Rp 0 walking',
    costTileIcon: Icons.directions_walk_rounded,
    costTileLabel: 'Walking',
    connectorIcon: Icons.directions_walk_rounded,
  ),
};

class DrivingLegGuide {
  final String via;
  final String parking;
  final String price;
  final int minutes;

  const DrivingLegGuide({
    required this.via,
    required this.parking,
    required this.price,
    required this.minutes,
  });
}

const Map<String, DrivingLegGuide> kSingleDayDrivingGuides = {
  'monas': DrivingLegGuide(
    via: 'Via Jl. M. H. Thamrin',
    parking: 'Park at IRTI Monas',
    price: 'Rp 10.000',
    minutes: 9,
  ),
  'monas-alt': DrivingLegGuide(
    via: 'Via Jl. Medan Merdeka Barat',
    parking: 'Museum Nasional Parking Lot',
    price: 'Rp 10.000',
    minutes: 9,
  ),
  'istiqlal': DrivingLegGuide(
    via: 'Via Jl. Medan Merdeka',
    parking: 'Istiqlal North Gate Parking',
    price: 'Rp 10.000',
    minutes: 7,
  ),
  'istiqlal-alt': DrivingLegGuide(
    via: 'Via Jl. Pejambon',
    parking: 'Lapangan Banteng Parking',
    price: 'Rp 10.000',
    minutes: 8,
  ),
  'kota-tua': DrivingLegGuide(
    via: 'Via Jl. Gajah Mada',
    parking: 'Fatahillah Public Lot',
    price: 'Rp 10.000',
    minutes: 15,
  ),
  'kota-tua-alt': DrivingLegGuide(
    via: 'Via Jl. Hayam Wuruk',
    parking: 'Glodok Chinatown Parking',
    price: 'Rp 10.000',
    minutes: 14,
  ),
  'grand-indo': DrivingLegGuide(
    via: 'Via Jl. M. H. Thamrin',
    parking: 'Grand Indonesia B1 / Valet',
    price: 'Rp 15.000',
    minutes: 17,
  ),
  'grand-indo-alt': DrivingLegGuide(
    via: 'Via Jl. Jend. Sudirman',
    parking: 'Ashta District 8 Basement',
    price: 'Rp 15.000',
    minutes: 19,
  ),
  'return': DrivingLegGuide(
    via: 'Via Jl. M. H. Thamrin',
    parking: 'Hotel Basement Parking',
    price: 'Included',
    minutes: 13,
  ),
};
