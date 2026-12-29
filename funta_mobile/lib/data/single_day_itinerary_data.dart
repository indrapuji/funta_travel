import 'package:material_ui/material_ui.dart';

class SingleDayStopDetailMeta {
  final String area;
  final String fee;
  final String ticketNote;
  final String desc;
  final String tip;
  final List<String> highlights;

  const SingleDayStopDetailMeta({
    required this.area,
    required this.fee,
    required this.ticketNote,
    required this.desc,
    required this.tip,
    required this.highlights,
  });
}

class SingleDayTransitRide {
  final String line;
  final String route;
  final String fare;

  const SingleDayTransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class SingleDayTransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<SingleDayTransitRide>? rides;

  const SingleDayTransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

const Map<String, SingleDayStopDetailMeta> kSingleStopDetails = {
  'monas': SingleDayStopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Rp 15.000',
    ticketNote:
        'Park & museum entry Rp 15.000 · Top deck (Pelataran Puncak) Rp 24.000.',
    desc:
        'Indonesia’s 132m independence monument at Merdeka Square with a history museum and panoramic observation deck.',
    tip: 'Cool morning breeze & clear skyline views',
    highlights: ['Skyline View', 'History Museum', 'Morning Breeze'],
  ),
  'istiqlal': SingleDayStopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry for all visitors · Modest attire & shoe bag provided at gate.',
    desc:
        'Southeast Asia’s largest mosque paired across the street with Neo-Gothic Jakarta Cathedral via the Tunnel of Friendship.',
    tip: 'Iconic landmark with free guided visitor tours',
    highlights: ['Twin Landmarks', 'Free Entry', 'Guided Tour'],
  ),
  'cathedral': SingleDayStopDetailMeta(
    area: 'Pasar Baru · Central',
    fee: 'Free',
    ticketNote:
        'Free entry outside service hours · Heritage museum inside courtyard.',
    desc:
        '1901 Neo-Gothic Roman Catholic cathedral connected to Istiqlal Mosque via the Tunnel of Friendship.',
    tip: 'Neo-Gothic twin spires across from Istiqlal',
    highlights: ['Architecture', 'Free Entry', 'Tunnel of Friendship'],
  ),
  'grand-indo': SingleDayStopDetailMeta(
    area: 'Thamrin · Central',
    fee: 'Free',
    ticketNote:
        'Free mall & Bundaran HI skybridge access · Dining & shopping pay-as-you-go.',
    desc:
        'Flagship lifestyle mall overlooking the iconic Bundaran HI fountain and MRT hub.',
    tip: 'Sunset city lights right next to your stay',
    highlights: ['Bundaran HI View', 'Dining Hub', 'MRT Direct'],
  ),
  'kota-tua': SingleDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Square is free · Fatahillah & Wayang Museums Rp 5.000–Rp 10.000.',
    desc:
        'Historic 17th-century Dutch colonial square surrounded by museums, vintage bikes, and Cafe Batavia.',
    tip: 'Colonial heritage walk & Cafe Batavia lunch',
    highlights: ['Colonial Square', 'Cafe Batavia', 'Museums'],
  ),
  'glodok': SingleDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry · Traditional snacks & kopi average Rp 20.000–Rp 50.000.',
    desc:
        'Jakarta’s oldest Chinatown famous for Petak Sembilan market, Kopi Es Tak Kie, and heritage temples.',
    tip: 'Authentic Kopi Es Tak Kie & street snacks',
    highlights: ['Kopi Es Tak Kie', 'Petak Enam', 'Culinary'],
  ),
  'museum-macan': SingleDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Rp 70.000',
    ticketNote:
        'Weekday adult Rp 70.000 · Weekend Rp 90.000 (timed entry via QRIS/online).',
    desc:
        'Indonesia’s premier contemporary art museum featuring Yayoi Kusama’s Infinity Mirrored Room and rotating exhibitions.',
    tip: 'Air-conditioned modern art & Infinity Room',
    highlights: ['Contemporary Art', 'Air-Conditioned', 'Photo Spot'],
  ),
  'ancol': SingleDayStopDetailMeta(
    area: 'North Jakarta',
    fee: 'Rp 30.000',
    ticketNote:
        'Ancol gate ticket Rp 30.000 per person · Beachfront promenade included.',
    desc:
        'North Jakarta’s waterfront recreation bay with seaside boardwalks, sunset piers, and seafood dining.',
    tip: 'Golden hour sea breeze & beachfront dining',
    highlights: ['Sunset Pier', 'Sea Breeze', 'Waterfront Dining'],
  ),
  'taman-mini': SingleDayStopDetailMeta(
    area: 'East Jakarta',
    fee: 'Rp 35.000',
    ticketNote:
        'Gate ticket Rp 35.000 · Cable car & museum pavilions Rp 15.000–Rp 50.000.',
    desc:
        'Expansive cultural park showcasing traditional architecture and heritage from all 38 Indonesian provinces.',
    tip: 'See all 38 Indonesian provinces in one loop',
    highlights: ['38 Pavilions', 'Cable Car', 'Cultural Park'],
  ),
  'ragunan': SingleDayStopDetailMeta(
    area: 'South Jakarta',
    fee: 'Rp 4.000',
    ticketNote:
        'Park entry Rp 4.000 via JakCard · Schmutzer Primate Center Rp 7.500.',
    desc:
        '140-hectare tropical urban forest and wildlife park in South Jakarta.',
    tip: 'Lush rainforest canopy & morning wildlife',
    highlights: ['Rainforest Canopy', 'Family Friendly', 'Budget Entry'],
  ),
  'gbk-senayan': SingleDayStopDetailMeta(
    area: 'Senayan · South',
    fee: 'Free',
    ticketNote:
        'Free public park & jogging track · Adjacent to Senayan cafes & malls.',
    desc:
        'Jakarta’s iconic sports & green urban park surrounded by Senayan dining and MRT stations.',
    tip: 'Shaded city park & MRT-connected dining',
    highlights: ['Urban Park', 'MRT Direct', 'Sunset Walk'],
  ),
  'pik-cove': SingleDayStopDetailMeta(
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

const Map<String, SingleDayTransitGuide> kSinglePublicTransitGuides = {
  'monas': SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'cathedral': SingleDayTransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'grand-indo': SingleDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'kota-tua': SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'glodok': SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'museum-macan': SingleDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'ancol': SingleDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': SingleDayTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      SingleDayTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'ragunan': SingleDayTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'gbk-senayan': SingleDayTransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': SingleDayTransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      SingleDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      SingleDayTransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'return': SingleDayTransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

enum ItineraryTransportKey { driving, transit, cycling, walking }

class SingleDayModeLegGuide {
  final String title;
  final String subtitle;
  final String price;
  final int priceAmount;
  final int minutes;
  final bool isWalk;

  const SingleDayModeLegGuide({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.priceAmount,
    required this.minutes,
    this.isWalk = false,
  });
}

const Map<String, SingleDayModeLegGuide> kDrivingLegGuides = {
  'monas': SingleDayModeLegGuide(
    title: 'Via Jl. M. H. Thamrin',
    subtitle: 'Park at IRTI Monas',
    price: 'Rp 10.000',
    priceAmount: 10000,
    minutes: 9,
  ),
  'istiqlal': SingleDayModeLegGuide(
    title: 'Via Jl. Medan Merdeka',
    subtitle: 'Istiqlal East Gate Parking',
    price: 'Rp 10.000',
    priceAmount: 10000,
    minutes: 15,
  ),
  'cathedral': SingleDayModeLegGuide(
    title: 'Cross Jl. Katedral',
    subtitle: 'Cathedral Courtyard Parking',
    price: 'Rp 5.000',
    priceAmount: 5000,
    minutes: 9,
  ),
  'grand-indo': SingleDayModeLegGuide(
    title: 'Via Jl. Medan Merdeka',
    subtitle: 'Grand Indonesia B1 / Valet',
    price: 'Rp 15.000',
    priceAmount: 15000,
    minutes: 13,
  ),
  'return': SingleDayModeLegGuide(
    title: 'Via Jl. M. H. Thamrin',
    subtitle: 'Hotel Basement Parking',
    price: 'Included',
    priceAmount: 0,
    minutes: 13,
  ),
};

const Map<String, SingleDayModeLegGuide> kCyclingLegGuides = {
  'monas': SingleDayModeLegGuide(
    title: 'Thamrin Protected Bike Lane',
    subtitle: 'Bike racks at Monas North Gate · Flat +4m',
    price: 'Free',
    priceAmount: 0,
    minutes: 10,
  ),
  'istiqlal': SingleDayModeLegGuide(
    title: 'Medan Merdeka Bike Path',
    subtitle: 'Shaded lane · Lock near Istiqlal Gate',
    price: 'Free',
    priceAmount: 0,
    minutes: 13,
  ),
  'cathedral': SingleDayModeLegGuide(
    title: 'Jl. Katedral Bike Lane',
    subtitle: '2 min roll across · Courtyard bike stand',
    price: 'Free',
    priceAmount: 0,
    minutes: 10,
  ),
  'grand-indo': SingleDayModeLegGuide(
    title: 'Sudirman–Thamrin Bike Lane',
    subtitle: 'East Mall lobby bike parking & water refill',
    price: 'Free',
    priceAmount: 0,
    minutes: 13,
  ),
  'return': SingleDayModeLegGuide(
    title: 'Thamrin Protected Bike Lane',
    subtitle: 'Return to hotel lobby bike storage',
    price: 'Free',
    priceAmount: 0,
    minutes: 12,
  ),
};

const Map<String, SingleDayModeLegGuide> kWalkingLegGuides = {
  'monas': SingleDayModeLegGuide(
    title: 'Thamrin Shaded Sidewalk',
    subtitle: '~2,400 steps · Wide pedestrian boulevard',
    price: 'Free',
    priceAmount: 0,
    minutes: 22,
    isWalk: true,
  ),
  'istiqlal': SingleDayModeLegGuide(
    title: 'Merdeka Timur Walk',
    subtitle: '~2,800 steps · Shaded park crossing',
    price: 'Free',
    priceAmount: 0,
    minutes: 30,
    isWalk: true,
  ),
  'cathedral': SingleDayModeLegGuide(
    title: 'Tunnel of Friendship',
    subtitle: '~350 steps · Air-conditioned underpass',
    price: 'Free',
    priceAmount: 0,
    minutes: 4,
    isWalk: true,
  ),
  'grand-indo': SingleDayModeLegGuide(
    title: 'Thamrin Skybridge Walk',
    subtitle: '~3,200 steps · Covered pedestrian bridges',
    price: 'Free',
    priceAmount: 0,
    minutes: 30,
    isWalk: true,
  ),
  'return': SingleDayModeLegGuide(
    title: 'Bundaran HI Promenade',
    subtitle: '~1,600 steps · Return to hotel lobby',
    price: 'Free',
    priceAmount: 0,
    minutes: 18,
    isWalk: true,
  ),
};

class ItineraryModeMeta {
  final ItineraryTransportKey key;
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

  const ItineraryModeMeta({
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

const Map<ItineraryTransportKey, ItineraryModeMeta> kItineraryModeMeta = {
  ItineraryTransportKey.driving: ItineraryModeMeta(
    key: ItineraryTransportKey.driving,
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
  ItineraryTransportKey.transit: ItineraryModeMeta(
    key: ItineraryTransportKey.transit,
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
  ItineraryTransportKey.cycling: ItineraryModeMeta(
    key: ItineraryTransportKey.cycling,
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
  ItineraryTransportKey.walking: ItineraryModeMeta(
    key: ItineraryTransportKey.walking,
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
