import 'package:material_ui/material_ui.dart';

import '../models/multi_day_models.dart';
import '../services/smart_loop_service.dart';

class MultiDayStopDetailMeta {
  final String area;
  final String fee;
  final String ticketNote;
  final String desc;
  final String tip;
  final List<String> highlights;

  const MultiDayStopDetailMeta({
    required this.area,
    required this.fee,
    required this.ticketNote,
    required this.desc,
    required this.tip,
    required this.highlights,
  });
}

class MultiDayTransitRide {
  final String line;
  final String route;
  final String fare;

  const MultiDayTransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class MultiDayTransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<MultiDayTransitRide>? rides;

  const MultiDayTransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

class MultiDayLegGuide {
  final String headline;
  final String detail;
  final String costBadge;
  final int costIdr;
  final int? legMin;

  const MultiDayLegGuide({
    required this.headline,
    required this.detail,
    required this.costBadge,
    required this.costIdr,
    this.legMin,
  });
}

const Map<String, Offset> kMultiDayNavCoords = {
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

const Map<String, String> kMultiDayStopFees = {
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

const Map<String, String> kMultiDayCustomStopFees = {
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

String resolveMultiDayStopFee(String id, {bool isCustomTrip = false}) {
  if (isCustomTrip && kMultiDayCustomStopFees.containsKey(id)) {
    return kMultiDayCustomStopFees[id]!;
  }
  return kMultiDayStopFees[id] ?? SmartLoopService.formattedTicketFeeForStop(id);
}

/// Canonical per-stop Driving parking fee (IDR) shared across Multi-Day
/// Itinerary, Active Trip, and Completed screens so estimates always match.
int resolveMultiDayParkingFeeIdr(
  String stopId, {
  required String city,
  required String travelMode,
}) {
  final isReturn = stopId == 'return' || stopId == 'hotel';
  if (isReturn) return 0;
  final isJakarta = SmartLoopService.isJakartaContext(city: city);
  if (isJakarta && kMultiDayDrivingLegGuides.containsKey(stopId)) {
    return kMultiDayDrivingLegGuides[stopId]!.costIdr;
  }
  return SmartLoopService.parkingFeeIdrForStop(
    stopId,
    city: city,
    travelMode: travelMode,
  );
}

const Map<String, MultiDayStopDetailMeta> kMultiDayStopDetails = {
  'monas': MultiDayStopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Rp 15.000',
    ticketNote:
        'Park & museum entry Rp 15.000 · Top deck (Pelataran Puncak) Rp 24.000.',
    desc:
        'Indonesia’s 132m independence monument at Merdeka Square with a history museum and panoramic observation deck.',
    tip: 'Cool morning breeze & clear skyline views',
    highlights: ['Skyline View', 'History Museum', 'Morning Breeze'],
  ),
  'istiqlal': MultiDayStopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry for all visitors · Modest attire & shoe bag provided at gate.',
    desc:
        'Southeast Asia’s largest mosque paired across the street with Neo-Gothic Jakarta Cathedral via the Tunnel of Friendship.',
    tip: 'Iconic landmark with free guided visitor tours',
    highlights: ['Twin Landmarks', 'Free Entry', 'Guided Tour'],
  ),
  'cathedral': MultiDayStopDetailMeta(
    area: 'Pasar Baru · Central',
    fee: 'Free',
    ticketNote:
        'Free entry outside service hours · Heritage museum inside courtyard.',
    desc:
        '1901 Neo-Gothic Roman Catholic cathedral connected to Istiqlal Mosque via the Tunnel of Friendship.',
    tip: 'Neo-Gothic twin spires across from Istiqlal',
    highlights: ['Architecture', 'Free Entry', 'Tunnel of Friendship'],
  ),
  'grand-indo': MultiDayStopDetailMeta(
    area: 'Thamrin · Central',
    fee: 'Free',
    ticketNote:
        'Free mall & Bundaran HI skybridge access · Dining & shopping pay-as-you-go.',
    desc:
        'Flagship lifestyle mall overlooking the iconic Bundaran HI fountain and MRT hub.',
    tip: 'Sunset city lights right next to your stay',
    highlights: ['Bundaran HI View', 'Dining Hub', 'MRT Direct'],
  ),
  'kota-tua': MultiDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Square is free · Fatahillah & Wayang Museums Rp 5.000–Rp 10.000.',
    desc:
        'Historic 17th-century Dutch colonial square surrounded by museums, vintage bikes, and Cafe Batavia.',
    tip: 'Colonial heritage walk & Cafe Batavia lunch',
    highlights: ['Colonial Square', 'Cafe Batavia', 'Museums'],
  ),
  'glodok': MultiDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry · Traditional snacks & kopi average Rp 20.000–Rp 50.000.',
    desc:
        'Jakarta’s oldest Chinatown famous for Petak Sembilan market, Kopi Es Tak Kie, and heritage temples.',
    tip: 'Authentic Kopi Es Tak Kie & street snacks',
    highlights: ['Kopi Es Tak Kie', 'Petak Enam', 'Culinary'],
  ),
  'museum-macan': MultiDayStopDetailMeta(
    area: 'West Jakarta',
    fee: 'Rp 70.000',
    ticketNote:
        'Weekday adult Rp 70.000 · Weekend Rp 90.000 (timed entry via QRIS/online).',
    desc:
        'Indonesia’s premier contemporary art museum featuring Yayoi Kusama’s Infinity Mirrored Room and rotating exhibitions.',
    tip: 'Air-conditioned modern art & Infinity Room',
    highlights: ['Contemporary Art', 'Air-Conditioned', 'Photo Spot'],
  ),
  'ancol': MultiDayStopDetailMeta(
    area: 'North Jakarta',
    fee: 'Rp 30.000',
    ticketNote:
        'Ancol gate ticket Rp 30.000 per person · Beachfront promenade included.',
    desc:
        'North Jakarta’s waterfront recreation bay with seaside boardwalks, sunset piers, and seafood dining.',
    tip: 'Golden hour sea breeze & beachfront dining',
    highlights: ['Sunset Pier', 'Sea Breeze', 'Waterfront Dining'],
  ),
  'taman-mini': MultiDayStopDetailMeta(
    area: 'East Jakarta',
    fee: 'Rp 35.000',
    ticketNote:
        'Gate ticket Rp 35.000 · Cable car & museum pavilions Rp 15.000–Rp 50.000.',
    desc:
        'Expansive cultural park showcasing traditional architecture and heritage from all 38 Indonesian provinces.',
    tip: 'See all 38 Indonesian provinces in one loop',
    highlights: ['38 Pavilions', 'Cable Car', 'Cultural Park'],
  ),
  'ragunan': MultiDayStopDetailMeta(
    area: 'South Jakarta',
    fee: 'Rp 4.000',
    ticketNote:
        'Park entry Rp 4.000 via JakCard · Schmutzer Primate Center Rp 7.500.',
    desc:
        '140-hectare tropical urban forest and wildlife park in South Jakarta.',
    tip: 'Lush rainforest canopy & morning wildlife',
    highlights: ['Rainforest Canopy', 'Family Friendly', 'Budget Entry'],
  ),
  'gbk-senayan': MultiDayStopDetailMeta(
    area: 'Senayan · South',
    fee: 'Free',
    ticketNote:
        'Free public park & jogging track · Adjacent to Senayan cafes & malls.',
    desc:
        'Jakarta’s iconic sports & green urban park surrounded by Senayan dining and MRT stations.',
    tip: 'Shaded city park & MRT-connected dining',
    highlights: ['Urban Park', 'MRT Direct', 'Sunset Walk'],
  ),
  'pik-cove': MultiDayStopDetailMeta(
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

const Map<String, MultiDayTransitGuide> kMultiDayPublicTransitGuides = {
  'monas': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'monas-alt': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'istiqlal-alt': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'cathedral': MultiDayTransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'grand-indo': MultiDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'grand-indo-alt': MultiDayTransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'kota-tua': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'kota-tua-alt': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok-alt': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Sunda Kelapa',
    price: 'Rp 3.500',
  ),
  'museum-macan': MultiDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'ancol': MultiDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Kota',
        fare: 'Rp 3.500',
      ),
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'ancol-alt': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Kemayoran',
    price: 'Rp 3.500',
  ),
  'taman-mini': MultiDayTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      MultiDayTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'tmii': MultiDayTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      MultiDayTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'tmii-alt': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'ragunan': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'gbk-senayan': MultiDayTransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': MultiDayTransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      MultiDayTransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'scbd': MultiDayTransitGuide(
    how: 'Take MRT Jakarta · Senayan → Istora Mandiri (SCBD)',
    price: 'Rp 5.000',
  ),
  'scbd-alt': MultiDayTransitGuide(
    how: 'Take MRT Jakarta · Istora → Bundaran HI',
    price: 'Rp 5.000',
  ),
  'lapangan-banteng': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'senayan-park': MultiDayTransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'sunda-kelapa': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Sunda Kelapa',
    price: 'Rp 3.500',
  ),
  'kemayoran': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 12 · Kota → Kemayoran',
    price: 'Rp 3.500',
  ),
  'bundaran-hi': MultiDayTransitGuide(
    how: 'Take MRT Jakarta · Istora → Bundaran HI',
    price: 'Rp 5.000',
  ),
  'return': MultiDayTransitGuide(
    how: 'Take TransJakarta Koridor 1 / MRT → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const Map<String, MultiDayTransitGuide> kMultiDayCustomNavTransitGuides = {
  'ancol': MultiDayTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      MultiDayTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'return': MultiDayTransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const Map<String, MultiDayLegGuide> kMultiDayDrivingLegGuides = {
  'monas': MultiDayLegGuide(
    headline: 'Via Jl. M. H. Thamrin',
    detail: 'Park at IRTI Monas',
    costBadge: 'Rp 10.000',
    costIdr: 10000,
    legMin: 9,
  ),
  'istiqlal': MultiDayLegGuide(
    headline: 'Via Jl. Medan Merdeka',
    detail: 'Istiqlal North Gate Parking',
    costBadge: 'Rp 10.000',
    costIdr: 10000,
    legMin: 13,
  ),
  'cathedral': MultiDayLegGuide(
    headline: 'Cross Jl. Katedral',
    detail: 'Cathedral Courtyard Parking',
    costBadge: 'Rp 5.000',
    costIdr: 5000,
    legMin: 9,
  ),
  'grand-indo': MultiDayLegGuide(
    headline: 'Via Jl. M. H. Thamrin',
    detail: 'Grand Indonesia B1 / Valet',
    costBadge: 'Rp 15.000',
    costIdr: 15000,
    legMin: 13,
  ),
  'kota-tua': MultiDayLegGuide(
    headline: 'Via Jl. Gajah Mada',
    detail: 'Fatahillah Public Lot',
    costBadge: 'Rp 10.000',
    costIdr: 10000,
    legMin: 16,
  ),
  'glodok': MultiDayLegGuide(
    headline: 'Via Jl. Pancoran',
    detail: 'Petak Enam Valet / Street Lot',
    costBadge: 'Rp 10.000',
    costIdr: 10000,
    legMin: 10,
  ),
  'museum-macan': MultiDayLegGuide(
    headline: 'Via Jl. Panjang Arteri',
    detail: 'AKR Tower Basement Parking',
    costBadge: 'Rp 15.000',
    costIdr: 15000,
    legMin: 18,
  ),
  'ancol': MultiDayLegGuide(
    headline: 'Via Tol Kemayoran / Ancol',
    detail: 'Ancol Gate & Bay Parking',
    costBadge: 'Rp 25.000',
    costIdr: 25000,
    legMin: 20,
  ),
  'taman-mini': MultiDayLegGuide(
    headline: 'Via Tol Jagorawi',
    detail: 'TMII Main Gate Parking',
    costBadge: 'Rp 25.000',
    costIdr: 25000,
    legMin: 26,
  ),
  'ragunan': MultiDayLegGuide(
    headline: 'Via TB Simatupang',
    detail: 'Ragunan North Gate Lot',
    costBadge: 'Rp 10.000',
    costIdr: 10000,
    legMin: 22,
  ),
  'gbk-senayan': MultiDayLegGuide(
    headline: 'Via Jl. Sudirman',
    detail: 'GBK Pintu 5 / Parkir Timur',
    costBadge: 'Rp 10.000',
    costIdr: 10000,
    legMin: 14,
  ),
  'pik-cove': MultiDayLegGuide(
    headline: 'Via Tol Sedyatmo',
    detail: 'Cove Batavia Open Lot',
    costBadge: 'Rp 15.000',
    costIdr: 15000,
    legMin: 24,
  ),
  'return': MultiDayLegGuide(
    headline: 'Via Jl. M. H. Thamrin',
    detail: 'Hotel Basement Parking',
    costBadge: 'Included',
    costIdr: 0,
    legMin: 13,
  ),
};

const Map<String, MultiDayLegGuide> kMultiDayCyclingLegGuides = {
  'monas': MultiDayLegGuide(
    headline: 'Thamrin Protected Bike Lane',
    detail: 'Bike racks at Monas North Gate · Flat +4m',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 14,
  ),
  'istiqlal': MultiDayLegGuide(
    headline: 'Medan Merdeka Bike Path',
    detail: 'Guarded bike rack near Al-Fattah Gate',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 20,
  ),
  'cathedral': MultiDayLegGuide(
    headline: 'Jl. Katedral Crossing',
    detail: '2 min roll across · Courtyard bike stand',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 14,
  ),
  'grand-indo': MultiDayLegGuide(
    headline: 'Sudirman–Thamrin Bike Lane',
    detail: 'East Mall lobby bike parking & water refill',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 20,
  ),
  'kota-tua': MultiDayLegGuide(
    headline: 'Hayam Wuruk Corridor',
    detail: 'Bike stand beside Museum Fatahillah',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 28,
  ),
  'glodok': MultiDayLegGuide(
    headline: 'Old Town Side Lane',
    detail: 'Compact rack at Petak Enam gate',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 12,
  ),
  'museum-macan': MultiDayLegGuide(
    headline: 'West Jakarta Outer Path',
    detail: 'AKR Tower bike cage near lobby',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 30,
  ),
  'ancol': MultiDayLegGuide(
    headline: 'North Coast Promenade',
    detail: 'Seafront bike path · Flat breeze',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 28,
  ),
  'taman-mini': MultiDayLegGuide(
    headline: 'East Loop Connector',
    detail: 'Bike rentals & racks at main plaza',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 38,
  ),
  'ragunan': MultiDayLegGuide(
    headline: 'South Green Boulevard',
    detail: 'Shaded park loop · Bike rack at entrance',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 34,
  ),
  'gbk-senayan': MultiDayLegGuide(
    headline: 'Sudirman Dedicated Lane',
    detail: 'GBK bike dock & water station',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 20,
  ),
  'pik-cove': MultiDayLegGuide(
    headline: 'PIK Coastal Track',
    detail: 'Waterfront bike stand at Cove Batavia',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 36,
  ),
  'return': MultiDayLegGuide(
    headline: 'Thamrin Protected Bike Lane',
    detail: 'Return to hotel lobby bike storage',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 20,
  ),
};

const Map<String, MultiDayLegGuide> kMultiDayWalkingLegGuides = {
  'monas': MultiDayLegGuide(
    headline: 'Thamrin Shaded Sidewalk',
    detail: '~2,400 steps · Wide pedestrian boulevard',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 25,
  ),
  'istiqlal': MultiDayLegGuide(
    headline: 'Merdeka Utara Walkway',
    detail: '~1,900 steps · Tree-lined park path',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 38,
  ),
  'cathedral': MultiDayLegGuide(
    headline: 'Tunnel of Friendship',
    detail: '~350 steps · Air-conditioned underpass',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 4,
  ),
  'grand-indo': MultiDayLegGuide(
    headline: 'Thamrin Skybridges',
    detail: '~3,200 steps · Covered pedestrian bridges',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 38,
  ),
  'kota-tua': MultiDayLegGuide(
    headline: 'Old Town Sidewalk Loop',
    detail: '~3,800 steps · Flat heritage avenue',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 42,
  ),
  'glodok': MultiDayLegGuide(
    headline: 'Pancoran Arcade Walk',
    detail: '~1,200 steps · Covered market alleys',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 16,
  ),
  'museum-macan': MultiDayLegGuide(
    headline: 'West Pedestrian Corridor',
    detail: '~3,500 steps · Shaded crossings',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 40,
  ),
  'ancol': MultiDayLegGuide(
    headline: 'Bayfront Boardwalk',
    detail: '~3,900 steps · Breezy coastal path',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 45,
  ),
  'taman-mini': MultiDayLegGuide(
    headline: 'Cultural Park Loop',
    detail: '~4,200 steps · Wide shaded lanes',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 48,
  ),
  'ragunan': MultiDayLegGuide(
    headline: 'Rainforest Canopy Trail',
    detail: '~3,600 steps · Lush tree shade',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 42,
  ),
  'gbk-senayan': MultiDayLegGuide(
    headline: 'Sudirman Pedestrian Deck',
    detail: '~2,600 steps · Wide green sidewalk',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 28,
  ),
  'pik-cove': MultiDayLegGuide(
    headline: 'Seaside Promenade',
    detail: '~3,400 steps · Flat oceanfront path',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 40,
  ),
  'return': MultiDayLegGuide(
    headline: 'Bundaran HI Sidewalk',
    detail: '~1,600 steps · Return to hotel lobby',
    costBadge: 'Free',
    costIdr: 0,
    legMin: 38,
  ),
};

MultiDayTransitGuide resolveMultiDayTransitGuide({
  required String toId,
  required String fromId,
  required String fromName,
  required String toName,
  required String hotel,
  required String city,
  bool isCustomTrip = false,
}) {
  final isJakarta = SmartLoopService.isJakartaContext(city: city);
  if (toId == 'return' || toId == 'hotel') {
    if (isJakarta) {
      return (isCustomTrip
              ? kMultiDayCustomNavTransitGuides['return']
              : kMultiDayPublicTransitGuides['return']) ??
          kMultiDayPublicTransitGuides['return']!;
    }
    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromId,
      toId: 'hotel',
      fromName: fromName,
      toName: hotel,
      city: city,
    );
    return MultiDayTransitGuide(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map(
            (r) => MultiDayTransitRide(
              line: r.line,
              route: r.route,
              fare: r.fare,
            ),
          )
          .toList(),
    );
  }

  if (isJakarta) {
    if (isCustomTrip && kMultiDayCustomNavTransitGuides.containsKey(toId)) {
      return kMultiDayCustomNavTransitGuides[toId]!;
    }
    if (kMultiDayPublicTransitGuides.containsKey(toId)) {
      return kMultiDayPublicTransitGuides[toId]!;
    }
  }

  final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
    fromId: fromId,
    toId: toId,
    fromName: fromName,
    toName: toName,
    city: city,
  );
  return MultiDayTransitGuide(
    how: dynamicGuide.how,
    price: dynamicGuide.price,
    transferNote: dynamicGuide.transferNote,
    rides: dynamicGuide.rides
        ?.map(
          (r) => MultiDayTransitRide(
            line: r.line,
            route: r.route,
            fare: r.fare,
          ),
        )
        .toList(),
  );
}

/// Shared canonical curated fallback day plans used only if fake REST API
/// loading returns empty or before async hydration finishes when `dayPlans`
/// was not explicitly passed to a screen.
const List<ActiveTripDayPlan> kMultiDayCuratedFallbackPlans = [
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

/// Classic 3-stop/day fallback used when `isCustomTrip == false` and a trip
/// hasn't been hydrated yet.
const List<ActiveTripDayPlan> kMultiDayClassicFallbackPlans = [
  ActiveTripDayPlan(
    day: 1,
    theme: 'Central & Heritage',
    distKm: 12.4,
    transitMin: 35,
    stops: [
      ActiveTripStop(
        id: 'monas',
        name: 'Monas (National Monument)',
        area: 'Central Jakarta',
        durationMin: 120,
        hours: '08:00–16:00',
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

List<ActiveTripDayPlan> buildMultiDayFallbackPlans({
  required int dayCount,
  required String city,
  bool isCustomTrip = true,
}) {
  final source = isCustomTrip
      ? kMultiDayCuratedFallbackPlans
      : kMultiDayClassicFallbackPlans;
  final shortCity = city.split(',').first.trim();
  final safeDays = dayCount < 1 ? 1 : dayCount;
  if (SmartLoopService.isJakartaContext(city: city)) {
    return List<ActiveTripDayPlan>.generate(
      safeDays,
      (i) => source[i % source.length],
    );
  }
  return List<ActiveTripDayPlan>.generate(
    safeDays,
    (i) {
      final tmpl = source[i % source.length];
      return ActiveTripDayPlan(
        day: i + 1,
        theme: '$shortCity Day ${i + 1}',
        distKm: tmpl.distKm,
        transitMin: tmpl.transitMin,
        stops: tmpl.stops,
      );
    },
  );
}
