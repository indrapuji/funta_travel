import 'package:material_ui/material_ui.dart';
import '../repositories/funta_api_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'edit_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';
import 'multi_day_map_view_screen.dart';

const Color _kOnPrimaryFixed = Color(0xFF0E006A);
const Color _kSecondaryFixed = Color(0xFFE4DFFF);
const Color _kOnSecondaryFixedVariant = Color(0xFF3F2FAF);
const Color _kSurfaceContainerHigh = Color(0xFFE8E5FF);

class _StopDetailMeta {
  final String area;
  final String fee;
  final String ticketNote;
  final String desc;
  final String tip;
  final List<String> highlights;

  const _StopDetailMeta({
    required this.area,
    required this.fee,
    required this.ticketNote,
    required this.desc,
    required this.tip,
    required this.highlights,
  });
}

class _TransitRideInfo {
  final String line;
  final String route;
  final String fare;

  const _TransitRideInfo({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class _TransitGuideInfo {
  final String? how;
  final String price;
  final String? transferNote;
  final List<_TransitRideInfo>? rides;

  const _TransitGuideInfo({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

const Map<String, _StopDetailMeta> _kStopDetails = {
  'monas': _StopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Rp 15.000',
    ticketNote:
        'Park & museum entry Rp 15.000 · Top deck (Pelataran Puncak) Rp 24.000.',
    desc:
        'Indonesia’s 132m independence monument at Merdeka Square with a history museum and panoramic observation deck.',
    tip: 'Cool morning breeze & clear skyline views',
    highlights: ['Skyline View', 'History Museum', 'Morning Breeze'],
  ),
  'istiqlal': _StopDetailMeta(
    area: 'Central Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry for all visitors · Modest attire & shoe bag provided at gate.',
    desc:
        'Southeast Asia’s largest mosque paired across the street with Neo-Gothic Jakarta Cathedral via the Tunnel of Friendship.',
    tip: 'Iconic landmark with free guided visitor tours',
    highlights: ['Twin Landmarks', 'Free Entry', 'Guided Tour'],
  ),
  'cathedral': _StopDetailMeta(
    area: 'Pasar Baru · Central',
    fee: 'Free',
    ticketNote:
        'Free entry outside service hours · Heritage museum inside courtyard.',
    desc:
        '1901 Neo-Gothic Roman Catholic cathedral connected to Istiqlal Mosque via the Tunnel of Friendship.',
    tip: 'Neo-Gothic twin spires across from Istiqlal',
    highlights: ['Architecture', 'Free Entry', 'Tunnel of Friendship'],
  ),
  'grand-indo': _StopDetailMeta(
    area: 'Thamrin · Central',
    fee: 'Free',
    ticketNote:
        'Free mall & Bundaran HI skybridge access · Dining & shopping pay-as-you-go.',
    desc:
        'Flagship lifestyle mall overlooking the iconic Bundaran HI fountain and MRT hub.',
    tip: 'Sunset city lights right next to your stay',
    highlights: ['Bundaran HI View', 'Dining Hub', 'MRT Direct'],
  ),
  'kota-tua': _StopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Square is free · Fatahillah & Wayang Museums Rp 5.000–Rp 10.000.',
    desc:
        'Historic 17th-century Dutch colonial square surrounded by museums, vintage bikes, and Cafe Batavia.',
    tip: 'Colonial heritage walk & Cafe Batavia lunch',
    highlights: ['Colonial Square', 'Cafe Batavia', 'Museums'],
  ),
  'glodok': _StopDetailMeta(
    area: 'West Jakarta',
    fee: 'Free',
    ticketNote:
        'Free entry · Traditional snacks & kopi average Rp 20.000–Rp 50.000.',
    desc:
        'Jakarta’s oldest Chinatown famous for Petak Sembilan market, Kopi Es Tak Kie, and heritage temples.',
    tip: 'Authentic Kopi Es Tak Kie & street snacks',
    highlights: ['Kopi Es Tak Kie', 'Petak Enam', 'Culinary'],
  ),
  'museum-macan': _StopDetailMeta(
    area: 'West Jakarta',
    fee: 'Rp 70.000',
    ticketNote:
        'Weekday adult Rp 70.000 · Weekend Rp 90.000 (timed entry via QRIS/online).',
    desc:
        'Indonesia’s premier contemporary art museum featuring Yayoi Kusama’s Infinity Mirrored Room and rotating exhibitions.',
    tip: 'Air-conditioned modern art & Infinity Room',
    highlights: ['Contemporary Art', 'Air-Conditioned', 'Photo Spot'],
  ),
  'ancol': _StopDetailMeta(
    area: 'North Jakarta',
    fee: 'Rp 30.000',
    ticketNote:
        'Ancol gate ticket Rp 30.000 per person · Beachfront promenade included.',
    desc:
        'North Jakarta’s waterfront recreation bay with seaside boardwalks, sunset piers, and seafood dining.',
    tip: 'Golden hour sea breeze & beachfront dining',
    highlights: ['Sunset Pier', 'Sea Breeze', 'Waterfront Dining'],
  ),
  'taman-mini': _StopDetailMeta(
    area: 'East Jakarta',
    fee: 'Rp 35.000',
    ticketNote:
        'Gate ticket Rp 35.000 · Cable car & museum pavilions Rp 15.000–Rp 50.000.',
    desc:
        'Expansive cultural park showcasing traditional architecture and heritage from all 38 Indonesian provinces.',
    tip: 'See all 38 Indonesian provinces in one loop',
    highlights: ['38 Pavilions', 'Cable Car', 'Cultural Park'],
  ),
  'ragunan': _StopDetailMeta(
    area: 'South Jakarta',
    fee: 'Rp 4.000',
    ticketNote:
        'Park entry Rp 4.000 via JakCard · Schmutzer Primate Center Rp 7.500.',
    desc:
        '140-hectare tropical urban forest and wildlife park in South Jakarta.',
    tip: 'Lush rainforest canopy & morning wildlife',
    highlights: ['Rainforest Canopy', 'Family Friendly', 'Budget Entry'],
  ),
  'gbk-senayan': _StopDetailMeta(
    area: 'Senayan · South',
    fee: 'Free',
    ticketNote:
        'Free public park & jogging track · Adjacent to Senayan cafes & malls.',
    desc:
        'Jakarta’s iconic sports & green urban park surrounded by Senayan dining and MRT stations.',
    tip: 'Shaded city park & MRT-connected dining',
    highlights: ['Urban Park', 'MRT Direct', 'Sunset Walk'],
  ),
  'pik-cove': _StopDetailMeta(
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

const Map<String, _TransitGuideInfo> _kPublicTransitGuides = {
  'monas': _TransitGuideInfo(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': _TransitGuideInfo(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'cathedral': _TransitGuideInfo(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'grand-indo': _TransitGuideInfo(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _TransitRideInfo(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _TransitRideInfo(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'kota-tua': _TransitGuideInfo(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'glodok': _TransitGuideInfo(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'museum-macan': _TransitGuideInfo(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      _TransitRideInfo(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      _TransitRideInfo(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'ancol': _TransitGuideInfo(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _TransitRideInfo(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      _TransitRideInfo(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': _TransitGuideInfo(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _TransitRideInfo(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _TransitRideInfo(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'ragunan': _TransitGuideInfo(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'gbk-senayan': _TransitGuideInfo(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': _TransitGuideInfo(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      _TransitRideInfo(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      _TransitRideInfo(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'return': _TransitGuideInfo(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

class _NonTransitLegGuide {
  final String routeTitle;
  final String detailNote;
  final String feeLabel;
  final int parkingFeeIdr;
  final int? legMin;

  const _NonTransitLegGuide({
    required this.routeTitle,
    required this.detailNote,
    required this.feeLabel,
    this.parkingFeeIdr = 0,
    this.legMin,
  });
}

const Map<String, _NonTransitLegGuide> _kDrivingLegGuides = {
  'monas': _NonTransitLegGuide(
    routeTitle: 'Via Jl. M. H. Thamrin',
    detailNote: 'Park at IRTI Monas',
    feeLabel: 'Rp 10.000',
    parkingFeeIdr: 10000,
    legMin: 9,
  ),
  'istiqlal': _NonTransitLegGuide(
    routeTitle: 'Via Jl. Medan Merdeka',
    detailNote: 'Istiqlal North Gate Parking',
    feeLabel: 'Rp 10.000',
    parkingFeeIdr: 10000,
    legMin: 13,
  ),
  'cathedral': _NonTransitLegGuide(
    routeTitle: 'Cross Jl. Katedral',
    detailNote: 'Cathedral Courtyard Parking',
    feeLabel: 'Rp 5.000',
    parkingFeeIdr: 5000,
    legMin: 9,
  ),
  'grand-indo': _NonTransitLegGuide(
    routeTitle: 'Via Jl. M. H. Thamrin',
    detailNote: 'Grand Indonesia B1 / Valet',
    feeLabel: 'Rp 15.000',
    parkingFeeIdr: 15000,
    legMin: 13,
  ),
  'kota-tua': _NonTransitLegGuide(
    routeTitle: 'Via Jl. Gajah Mada',
    detailNote: 'Fatahillah Public Lot',
    feeLabel: 'Rp 10.000',
    parkingFeeIdr: 10000,
    legMin: 16,
  ),
  'glodok': _NonTransitLegGuide(
    routeTitle: 'Via Jl. Pancoran',
    detailNote: 'Petak Enam Valet / Street Lot',
    feeLabel: 'Rp 10.000',
    parkingFeeIdr: 10000,
    legMin: 10,
  ),
  'museum-macan': _NonTransitLegGuide(
    routeTitle: 'Via Jl. Panjang Arteri',
    detailNote: 'AKR Tower Basement Parking',
    feeLabel: 'Rp 15.000',
    parkingFeeIdr: 15000,
    legMin: 18,
  ),
  'ancol': _NonTransitLegGuide(
    routeTitle: 'Via Tol Kemayoran / Ancol',
    detailNote: 'Ancol Gate & Bay Parking',
    feeLabel: 'Rp 25.000',
    parkingFeeIdr: 25000,
    legMin: 20,
  ),
  'taman-mini': _NonTransitLegGuide(
    routeTitle: 'Via Tol Jagorawi',
    detailNote: 'TMII Main Gate Parking',
    feeLabel: 'Rp 25.000',
    parkingFeeIdr: 25000,
    legMin: 26,
  ),
  'ragunan': _NonTransitLegGuide(
    routeTitle: 'Via TB Simatupang',
    detailNote: 'Ragunan North Gate Lot',
    feeLabel: 'Rp 10.000',
    parkingFeeIdr: 10000,
    legMin: 22,
  ),
  'gbk-senayan': _NonTransitLegGuide(
    routeTitle: 'Via Jl. Sudirman',
    detailNote: 'GBK Pintu 5 / Parkir Timur',
    feeLabel: 'Rp 10.000',
    parkingFeeIdr: 10000,
    legMin: 14,
  ),
  'pik-cove': _NonTransitLegGuide(
    routeTitle: 'Via Tol Sedyatmo',
    detailNote: 'Cove Batavia Open Lot',
    feeLabel: 'Rp 15.000',
    parkingFeeIdr: 15000,
    legMin: 24,
  ),
  'return': _NonTransitLegGuide(
    routeTitle: 'Via Jl. M. H. Thamrin',
    detailNote: 'Hotel Basement Parking',
    feeLabel: 'Included',
    parkingFeeIdr: 0,
    legMin: 13,
  ),
};

const Map<String, _NonTransitLegGuide> _kCyclingLegGuides = {
  'monas': _NonTransitLegGuide(
    routeTitle: 'Thamrin Protected Bike Lane',
    detailNote: 'Bike racks at Monas North Gate · Flat +4m',
    feeLabel: 'Free',
    legMin: 14,
  ),
  'istiqlal': _NonTransitLegGuide(
    routeTitle: 'Medan Merdeka Bike Path',
    detailNote: 'Guarded bike rack near Al-Fattah Gate',
    feeLabel: 'Free',
    legMin: 20,
  ),
  'cathedral': _NonTransitLegGuide(
    routeTitle: 'Jl. Katedral Crossing',
    detailNote: '2 min roll across · Courtyard bike stand',
    feeLabel: 'Free',
    legMin: 14,
  ),
  'grand-indo': _NonTransitLegGuide(
    routeTitle: 'Sudirman–Thamrin Bike Lane',
    detailNote: 'East Mall lobby bike parking & water refill',
    feeLabel: 'Free',
    legMin: 20,
  ),
  'kota-tua': _NonTransitLegGuide(
    routeTitle: 'Hayam Wuruk Corridor',
    detailNote: 'Bike stand beside Museum Fatahillah',
    feeLabel: 'Free',
    legMin: 28,
  ),
  'glodok': _NonTransitLegGuide(
    routeTitle: 'Old Town Side Lane',
    detailNote: 'Compact rack at Petak Enam gate',
    feeLabel: 'Free',
    legMin: 12,
  ),
  'museum-macan': _NonTransitLegGuide(
    routeTitle: 'West Jakarta Outer Path',
    detailNote: 'AKR Tower bike cage near lobby',
    feeLabel: 'Free',
    legMin: 30,
  ),
  'ancol': _NonTransitLegGuide(
    routeTitle: 'North Coast Promenade',
    detailNote: 'Seafront bike path · Flat breeze',
    feeLabel: 'Free',
    legMin: 28,
  ),
  'taman-mini': _NonTransitLegGuide(
    routeTitle: 'East Loop Connector',
    detailNote: 'Bike rentals & racks at main plaza',
    feeLabel: 'Free',
    legMin: 38,
  ),
  'ragunan': _NonTransitLegGuide(
    routeTitle: 'South Green Boulevard',
    detailNote: 'Shaded park loop · Bike rack at entrance',
    feeLabel: 'Free',
    legMin: 34,
  ),
  'gbk-senayan': _NonTransitLegGuide(
    routeTitle: 'Sudirman Dedicated Lane',
    detailNote: 'GBK bike dock & water station',
    feeLabel: 'Free',
    legMin: 20,
  ),
  'pik-cove': _NonTransitLegGuide(
    routeTitle: 'PIK Coastal Track',
    detailNote: 'Waterfront bike stand at Cove Batavia',
    feeLabel: 'Free',
    legMin: 36,
  ),
  'return': _NonTransitLegGuide(
    routeTitle: 'Thamrin Protected Bike Lane',
    detailNote: 'Return to hotel lobby bike storage',
    feeLabel: 'Free',
    legMin: 20,
  ),
};

const Map<String, _NonTransitLegGuide> _kWalkingLegGuides = {
  'monas': _NonTransitLegGuide(
    routeTitle: 'Thamrin Shaded Sidewalk',
    detailNote: '~2,400 steps · Wide pedestrian boulevard',
    feeLabel: 'Free',
    legMin: 25,
  ),
  'istiqlal': _NonTransitLegGuide(
    routeTitle: 'Merdeka Utara Walkway',
    detailNote: '~1,900 steps · Tree-lined park path',
    feeLabel: 'Free',
    legMin: 38,
  ),
  'cathedral': _NonTransitLegGuide(
    routeTitle: 'Tunnel of Friendship',
    detailNote: '~350 steps · Air-conditioned underpass',
    feeLabel: 'Free',
    legMin: 4,
  ),
  'grand-indo': _NonTransitLegGuide(
    routeTitle: 'Thamrin Skybridges',
    detailNote: '~3,200 steps · Covered pedestrian bridges',
    feeLabel: 'Free',
    legMin: 38,
  ),
  'kota-tua': _NonTransitLegGuide(
    routeTitle: 'Old Town Sidewalk Loop',
    detailNote: '~3,800 steps · Flat heritage avenue',
    feeLabel: 'Free',
    legMin: 42,
  ),
  'glodok': _NonTransitLegGuide(
    routeTitle: 'Pancoran Arcade Walk',
    detailNote: '~1,200 steps · Covered market alleys',
    feeLabel: 'Free',
    legMin: 16,
  ),
  'museum-macan': _NonTransitLegGuide(
    routeTitle: 'West Pedestrian Corridor',
    detailNote: '~3,500 steps · Shaded crossings',
    feeLabel: 'Free',
    legMin: 40,
  ),
  'ancol': _NonTransitLegGuide(
    routeTitle: 'Bayfront Boardwalk',
    detailNote: '~3,900 steps · Breezy coastal path',
    feeLabel: 'Free',
    legMin: 45,
  ),
  'taman-mini': _NonTransitLegGuide(
    routeTitle: 'Cultural Park Loop',
    detailNote: '~4,200 steps · Wide shaded lanes',
    feeLabel: 'Free',
    legMin: 48,
  ),
  'ragunan': _NonTransitLegGuide(
    routeTitle: 'Rainforest Canopy Trail',
    detailNote: '~3,600 steps · Lush tree shade',
    feeLabel: 'Free',
    legMin: 42,
  ),
  'gbk-senayan': _NonTransitLegGuide(
    routeTitle: 'Sudirman Pedestrian Deck',
    detailNote: '~2,600 steps · Wide green sidewalk',
    feeLabel: 'Free',
    legMin: 28,
  ),
  'pik-cove': _NonTransitLegGuide(
    routeTitle: 'Seaside Promenade',
    detailNote: '~3,400 steps · Flat oceanfront path',
    feeLabel: 'Free',
    legMin: 40,
  ),
  'return': _NonTransitLegGuide(
    routeTitle: 'Bundaran HI Sidewalk',
    detailNote: '~1,600 steps · Return to hotel lobby',
    feeLabel: 'Free',
    legMin: 38,
  ),
};

String _formatStepsCount(int raw) {
  final rounded = ((raw / 50).round() * 50).clamp(200, 99000);
  final s = rounded.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(s[i]);
  }
  return buf.toString();
}

const List<ActiveTripDayPlan> _kDefaultResultDayPlans = [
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

class _DayCostBreakdown {
  final int tickets;
  final int transit;

  const _DayCostBreakdown({
    required this.tickets,
    required this.transit,
  });

  int get total => tickets + transit;
}

int _toMin(String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return 8 * 60;
  final h = int.tryParse(parts[0]) ?? 8;
  final m = int.tryParse(parts[1]) ?? 0;
  return h * 60 + m;
}

String _fmtTime(int min) {
  final h = (min ~/ 60) % 24;
  final m = min % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

String _fmtDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  return m > 0 ? '${h}h ${m}m' : '${h}h';
}

int _parseRupiah(String? raw) {
  if (raw == null || raw.toLowerCase().contains('free')) return 0;
  final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
  return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
}

String _formatRupiah(int amount) {
  if (amount <= 0) return 'Free';
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (posFromEnd > 1 && posFromEnd % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'Rp $buffer';
}

class _ResultModeMeta {
  final String key;
  final String shortLabel;
  final String heroPillLabel;
  final String estTravelLabel;
  final String costSubtitle;
  final String costTileLabel;
  final IconData icon;
  final bool useParkingMonogram;

  const _ResultModeMeta({
    required this.key,
    required this.shortLabel,
    required this.heroPillLabel,
    required this.estTravelLabel,
    required this.costSubtitle,
    required this.costTileLabel,
    required this.icon,
    this.useParkingMonogram = false,
  });
}

_ResultModeMeta _resolveResultModeMeta(String rawTransport) {
  final m = rawTransport.trim().toLowerCase();
  if (m.contains('driv') || m.contains('car') || m.contains('mobil')) {
    return const _ResultModeMeta(
      key: 'driving',
      shortLabel: 'Driving',
      heroPillLabel: 'Driving Circular Loops',
      estTravelLabel: 'Est. Drive',
      costSubtitle: 'Entry tickets + est. parking',
      costTileLabel: 'Parking',
      icon: Icons.directions_car_rounded,
      useParkingMonogram: true,
    );
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return const _ResultModeMeta(
      key: 'cycling',
      shortLabel: 'Cycling',
      heroPillLabel: 'Cycling Circular Loops',
      estTravelLabel: 'Est. Ride',
      costSubtitle: 'Entry tickets · Rp 0 cycling',
      costTileLabel: 'Cycling',
      icon: Icons.directions_bike_rounded,
    );
  }
  if (m.contains('walk') || m.contains('foot') || m.contains('jalan')) {
    return const _ResultModeMeta(
      key: 'walking',
      shortLabel: 'Walking',
      heroPillLabel: 'Walking Circular Loops',
      estTravelLabel: 'Est. Walk',
      costSubtitle: 'Entry tickets · Rp 0 walking',
      costTileLabel: 'Walking',
      icon: Icons.directions_walk_rounded,
    );
  }
  return const _ResultModeMeta(
    key: 'transit',
    shortLabel: 'Transit',
    heroPillLabel: 'Transit Circular Loops',
    estTravelLabel: 'Est. Transit',
    costSubtitle: 'Entry tickets + public transit',
    costTileLabel: 'Transit',
    icon: Icons.directions_transit_rounded,
  );
}

class MultiDayItineraryResultScreen extends StatefulWidget {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan>? dayPlans;
  final VoidCallback? onBack;
  final VoidCallback? onEditTrip;

  const MultiDayItineraryResultScreen({
    super.key,
    required this.draft,
    this.dayPlans,
    this.onBack,
    this.onEditTrip,
  });

  @override
  State<MultiDayItineraryResultScreen> createState() =>
      _MultiDayItineraryResultScreenState();
}

class _MultiDayItineraryResultScreenState
    extends State<MultiDayItineraryResultScreen> {
  late MultiDayTripDraft _draft;
  late List<ActiveTripDayPlan> _dayPlans;
  int _activeDayIdx = 0;
  bool _isSaved = false;
  final Map<int, Map<String, dynamic>> _computedByDay = {};

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    _dayPlans = List<ActiveTripDayPlan>.from(
      (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
          ? widget.dayPlans!
          : _kDefaultResultDayPlans,
    );
    _hydrateComputedDays();
  }

  Future<void> _hydrateComputedDays() async {
    final origin = SmartLoopService.resolveOriginCoords(
      _draft.hotel,
      _draft.city,
    );
    final travelMode = SmartLoopService.normalizeTravelMode(_draft.transport);
    final updated = <int, Map<String, dynamic>>{};
    final updatedPlans = List<ActiveTripDayPlan>.from(_dayPlans);

    await Future.wait([
      for (int i = 0; i < _dayPlans.length; i++)
        () async {
          final dp = _dayPlans[i];
          if (dp.stops.isEmpty) return;
          try {
            final res = await FuntaApiRepository.instance.computeRoute(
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
              waypoints: dp.stops.map((s) {
                final c = SmartLoopService.resolveStopCoords(
                  s.id,
                  area: s.area,
                  city: _draft.city,
                );
                return {
                  'id': s.id,
                  'name': s.name,
                  'latitude': c.lat,
                  'longitude': c.lng,
                  'hours': s.hours,
                  'duration_min': s.durationMin,
                };
              }).toList(),
              travelMode: travelMode,
              optimizeWaypointOrder: false,
              departureTime: _draft.departureTime,
              tripWeekday: _draft.checkin.add(Duration(days: i)).weekday,
              pace: _draft.pace,
            );
            updated[i] = res;
            final distKm = (res['distance_km'] as num?)?.toDouble();
            final sec = (res['duration_seconds'] as num?)?.toInt();
            updatedPlans[i] = ActiveTripDayPlan(
              day: dp.day,
              theme: dp.theme,
              distKm: distKm != null
                  ? double.parse(distKm.toStringAsFixed(1))
                  : dp.distKm,
              transitMin:
                  (sec != null && sec > 0) ? (sec / 60).round() : dp.transitMin,
              stops: dp.stops,
            );
          } catch (_) {
            // Keep existing day plan numbers if API call fails.
          }
        }(),
    ]);
    if (!mounted) return;
    setState(() {
      _computedByDay
        ..clear()
        ..addAll(updated);
      _dayPlans = updatedPlans;
    });
  }

  String get _inferredCity {
    final first = _draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: _draft.hotel,
      tripName: _draft.tripName,
      stopIds: _dayPlans.expand((p) => p.stops.map((s) => s.id)).toList(),
    );
  }

  _TransitGuideInfo _transitGuideForLeg({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    if (toId == 'return' || toId == 'hotel') {
      if (isJakarta) {
        return _kPublicTransitGuides['return']!;
      }
      final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
        fromId: fromId,
        toId: 'hotel',
        fromName: fromName,
        toName: _draft.hotel,
        city: city,
      );
      return _TransitGuideInfo(
        how: dynamicGuide.how,
        price: dynamicGuide.price,
        transferNote: dynamicGuide.transferNote,
        rides: dynamicGuide.rides
            ?.map(
              (r) =>
                  _TransitRideInfo(line: r.line, route: r.route, fare: r.fare),
            )
            .toList(),
      );
    }
    if (isJakarta && _kPublicTransitGuides.containsKey(toId)) {
      return _kPublicTransitGuides[toId]!;
    }
    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromId,
      toId: toId,
      fromName: fromName,
      toName: toName,
      city: city,
    );
    return _TransitGuideInfo(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map(
            (r) => _TransitRideInfo(line: r.line, route: r.route, fare: r.fare),
          )
          .toList(),
    );
  }

  _NonTransitLegGuide _nonTransitGuideForLeg({
    required String modeKey,
    required String toId,
    required String toName,
    required int legMin,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    final isReturn = toId == 'return' || toId == 'hotel';
    final lookupKey = isReturn ? 'return' : toId;

    if (modeKey == 'driving') {
      if (isJakarta && _kDrivingLegGuides.containsKey(lookupKey)) {
        return _kDrivingLegGuides[lookupKey]!;
      }
      final fee = isReturn
          ? 0
          : SmartLoopService.parkingFeeIdrForStop(
              toId,
              city: city,
              travelMode: _draft.transport,
            );
      return _NonTransitLegGuide(
        routeTitle: isReturn ? 'Main City Boulevard' : 'Direct Arterial Route',
        detailNote: isReturn
            ? 'Hotel Basement Parking'
            : '${toName.split('(').first.trim()} Parking Lot',
        feeLabel:
            isReturn ? 'Included' : (fee <= 0 ? 'Free' : _formatRupiah(fee)),
        parkingFeeIdr: fee,
      );
    }

    if (modeKey == 'cycling') {
      if (isJakarta && _kCyclingLegGuides.containsKey(lookupKey)) {
        return _kCyclingLegGuides[lookupKey]!;
      }
      return _NonTransitLegGuide(
        routeTitle: '$city Bike-Friendly Corridor',
        detailNote: isReturn
            ? 'Return to hotel lobby bike storage'
            : 'Bike rack parking near entrance',
        feeLabel: 'Free',
      );
    }

    if (isJakarta && _kWalkingLegGuides.containsKey(lookupKey)) {
      return _kWalkingLegGuides[lookupKey]!;
    }
    final estSteps = _formatStepsCount(legMin * 95);
    return _NonTransitLegGuide(
      routeTitle: '$city Shaded Walkway',
      detailNote: isReturn
          ? '~$estSteps steps · Return to hotel lobby'
          : '~$estSteps steps · Pedestrian crossings',
      feeLabel: 'Free',
    );
  }

  int _legMinutesForStop({
    required String modeKey,
    required String toId,
    required int index,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    final key = (toId == 'return' || toId == 'hotel') ? 'return' : toId;
    if (isJakarta) {
      if (modeKey == 'driving') {
        final g = _kDrivingLegGuides[key];
        if (g?.legMin != null) return g!.legMin!;
      } else if (modeKey == 'cycling') {
        final g = _kCyclingLegGuides[key];
        if (g?.legMin != null) return g!.legMin!;
      } else if (modeKey == 'walking') {
        final g = _kWalkingLegGuides[key];
        if (g?.legMin != null) return g!.legMin!;
      }
    }
    if (modeKey == 'driving') return 9 + (index % 2) * 4;
    if (modeKey == 'cycling') return 14 + (index % 2) * 6;
    if (modeKey == 'walking') return 25 + (index % 2) * 13;
    return 10 + (index % 2) * 5;
  }

  _DayCostBreakdown _calcDayCost(ActiveTripDayPlan dp) {
    final city = _inferredCity;
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    int tickets = 0;
    int transit = 0;
    for (int i = 0; i < dp.stops.length; i++) {
      final stop = dp.stops[i];
      final det = _kStopDetails[stop.id];
      tickets += det != null
          ? _parseRupiah(det.fee)
          : SmartLoopService.ticketPriceIdrForStop(stop.id);
      if (modeMeta.key == 'transit') {
        final prev = i == 0 ? null : dp.stops[i - 1];
        final guide = _transitGuideForLeg(
          fromId: prev?.id ?? 'hotel',
          toId: stop.id,
          fromName: prev?.name ?? _draft.hotel,
          toName: stop.name,
        );
        transit += _parseRupiah(guide.price);
      } else if (modeMeta.key == 'driving') {
        final isJakarta = SmartLoopService.isJakartaContext(city: city);
        if (isJakarta && _kDrivingLegGuides.containsKey(stop.id)) {
          transit += _kDrivingLegGuides[stop.id]!.parkingFeeIdr;
        } else {
          transit += SmartLoopService.parkingFeeIdrForStop(
            stop.id,
            city: city,
            travelMode: _draft.transport,
          );
        }
      }
    }
    if (modeMeta.key == 'transit' && dp.stops.isNotEmpty) {
      final last = dp.stops.last;
      final returnGuide = _transitGuideForLeg(
        fromId: last.id,
        toId: 'return',
        fromName: last.name,
        toName: _draft.hotel,
      );
      transit += _parseRupiah(returnGuide.price);
    }
    return _DayCostBreakdown(tickets: tickets, transit: transit);
  }

  void _openActiveTrip() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActiveMultiDayTripScreen(
          tripName: _draft.tripName,
          hotel: _draft.hotel,
          transport: _draft.transport,
          departureTime: _draft.departureTime,
          dayPlans: _dayPlans,
          isCustomTrip: true,
        ),
      ),
    );
  }

  void _applyEditedTrip(EditMultiDayTripResult result) {
    setState(() {
      _draft = result.draft;
      _dayPlans = List<ActiveTripDayPlan>.from(result.dayPlans);
      if (_dayPlans.isNotEmpty) {
        _activeDayIdx = _activeDayIdx.clamp(0, _dayPlans.length - 1);
      } else {
        _activeDayIdx = 0;
      }
      _isSaved = false;
    });
    _hydrateComputedDays();
  }

  void _openMapView() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiDayMapViewScreen(
          draft: _draft,
          dayPlans: _dayPlans,
          onTripUpdated: _applyEditedTrip,
        ),
      ),
    );
  }

  void _handleSaveTrip() {
    final stopsCount =
        _dayPlans.fold<int>(0, (sum, dp) => sum + dp.stops.length);
    final totalDistKm =
        _dayPlans.fold<double>(0.0, (sum, dp) => sum + dp.distKm);
    final grandTotal = _dayPlans.fold<int>(
      0,
      (sum, p) => sum + _calcDayCost(p).total,
    );
    final costLabel = grandTotal <= 0
        ? 'Free'
        : (grandTotal >= 1000
            ? 'Rp ${(grandTotal / 1000).round()}K'
            : _formatRupiah(grandTotal));
    final firstNonEmptyStop = _dayPlans
        .expand((dp) => dp.stops)
        .cast<ActiveTripStop?>()
        .firstWhere((s) => s != null && s.imageAsset.isNotEmpty,
            orElse: () => null);
    final heroImg = firstNonEmptyStop?.imageAsset ??
        'assets/images/dest_scbd_ashta_jakarta.jpg';

    ActiveTripProgressService.instance.saveTrip(
      SavedTripSnapshot(
        id: 'multi-custom-${_draft.tripName.toLowerCase()}-${_draft.days}-${_inferredCity.toLowerCase()}',
        tripName: _draft.tripName,
        destination: _draft.city,
        hotel: _draft.hotel,
        transport: _draft.transport,
        departureTime: _draft.departureTime,
        returnTime: '19:30',
        isMulti: true,
        totalDays: _draft.days,
        isCustom: true,
        stopsCount: stopsCount,
        distanceLabel: '${totalDistKm.toStringAsFixed(1)} km',
        costLabel: costLabel,
        imageAsset: heroImg,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        estimatedCostIdr: grandTotal,
        multiDraft: _draft,
        dayPlans: List<ActiveTripDayPlan>.unmodifiable(_dayPlans),
      ),
    );
    ActiveTripProgressService.instance.syncItinerary({
      'trip_name': _draft.tripName,
      'city': _draft.city,
      'hotel': _draft.hotel,
      'transport': _draft.transport,
      'departure_time': _draft.departureTime,
      'distance_km': double.parse(totalDistKm.toStringAsFixed(1)),
      'estimated_cost_idr': grandTotal,
      'days': _dayPlans
          .map(
            (dp) => {
              'day': dp.day,
              'theme': dp.theme,
              'distance_km': dp.distKm,
              'transit_min': dp.transitMin,
              'stops': dp.stops
                  .map((s) => {
                        'id': s.id,
                        'name': s.name,
                        'area': s.area,
                        'duration_min': s.durationMin,
                        'hours': s.hours,
                        'image_asset': s.imageAsset,
                      })
                  .toList(),
            },
          )
          .toList(),
    });
    setState(() {
      _isSaved = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${_draft.tripName}" saved to your trips.'),
      ),
    );
  }

  Future<void> _handleEditTrip() async {
    if (widget.onEditTrip != null) {
      widget.onEditTrip!();
      return;
    }
    final result = await Navigator.of(context).push<EditMultiDayTripResult>(
      MaterialPageRoute(
        builder: (_) => EditMultiDayTripScreen(
          draft: _draft,
          dayPlans: _dayPlans,
        ),
      ),
    );
    if (result == null || !mounted) return;
    _applyEditedTrip(result);
  }

  void _openStopDetailModal(ActiveTripStop stop, String timeRange) {
    final cityLabel = _inferredCity;
    final dynamicFee = SmartLoopService.formattedTicketFeeForStop(stop.id);
    final det = _kStopDetails[stop.id] ??
        _StopDetailMeta(
          area: stop.area,
          fee: dynamicFee,
          ticketNote: 'Standard public entry.',
          desc: 'Custom selected destination on your $cityLabel route.',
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
                            stop.imageAsset,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imageFallback(),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Material(
                              color: FuntaColors.surface.withValues(alpha: 0.9),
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
                                color:
                                    FuntaColors.surface.withValues(alpha: 0.9),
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
                                  _fmtDur(stop.durationMin),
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
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    final dp = _dayPlans[_activeDayIdx.clamp(0, _dayPlans.length - 1)];
    final totalStops = _dayPlans.fold<int>(0, (sum, p) => sum + p.stops.length);
    final totalDist = _dayPlans.fold<double>(0, (sum, p) => sum + p.distKm);
    final apiTotalTransit =
        _dayPlans.fold<int>(0, (sum, p) => sum + p.transitMin);
    final totalTransit = _computedByDay.isNotEmpty
        ? apiTotalTransit
        : switch (modeMeta.key) {
            'driving' => (apiTotalTransit * 0.85).round().clamp(30, 9999),
            'cycling' => (apiTotalTransit * 1.35).round().clamp(45, 9999),
            'walking' => (apiTotalTransit * 2.5).round().clamp(60, 9999),
            _ => apiTotalTransit,
          };
    final dayCost = _calcDayCost(dp);
    final grandTotal = _dayPlans.fold<int>(
      0,
      (sum, p) => sum + _calcDayCost(p).total,
    );
    final transportBadge = modeMeta.shortLabel;

    // Compute timeline stop arrival/departure windows
    int curMin = _toMin(_draft.departureTime);
    final stopWindows = <String>[];
    final legMins = <int>[];
    for (int i = 0; i < dp.stops.length; i++) {
      final leg = _legMinutesForStop(
        modeKey: modeMeta.key,
        toId: dp.stops[i].id,
        index: i,
      );
      legMins.add(leg);
      curMin += leg;
      final arr = curMin;
      final dep = curMin + dp.stops[i].durationMin;
      curMin = dep;
      stopWindows.add('${_fmtTime(arr)} – ${_fmtTime(dep)}');
    }
    final returnLegMin = _legMinutesForStop(
      modeKey: modeMeta.key,
      toId: 'return',
      index: dp.stops.length,
    );
    legMins.add(returnLegMin);
    final returnTimeStr = _fmtTime(curMin + returnLegMin);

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
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Column(
                              children: [
                                const Text(
                                  'Your Custom Trip',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.3,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                Text(
                                  '${_draft.tripName} · ${_dayPlans.length} Day${_dayPlans.length == 1 ? '' : 's'} · $transportBadge',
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
                            onPressed: () => Navigator.of(context)
                                .popUntil((route) => route.isFirst),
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

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 156),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroCard(
                        transportBadge: transportBadge,
                        totalStops: totalStops,
                        totalDist: totalDist,
                        totalTransit: totalTransit,
                      ),
                      const SizedBox(height: 16),
                      _buildCostSummaryCard(
                        dayPlan: dp,
                        dayCost: dayCost,
                        grandTotal: grandTotal,
                      ),
                      const SizedBox(height: 20),
                      _buildDayTabsSection(
                        dayPlan: dp,
                        returnTimeStr: returnTimeStr,
                      ),
                      if (_computedByDay[_activeDayIdx] != null) ...[
                        const SizedBox(height: 12),
                        _buildDaySmartLoopInsightsCard(
                          _computedByDay[_activeDayIdx]!,
                        ),
                      ],
                      const SizedBox(height: 20),
                      _buildTimelineSection(
                        dayPlan: dp,
                        legMins: legMins,
                        stopWindows: stopWindows,
                        returnTimeStr: returnTimeStr,
                      ),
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
            child: _buildBottomBar(dp),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySmartLoopInsightsCard(Map<String, dynamic> data) {
    final legs = data['legs'];
    String? transitHint;
    if (legs is List) {
      for (final leg in legs) {
        if (leg is Map<String, dynamic> && leg['transit_hint'] is String) {
          transitHint = leg['transit_hint'] as String;
          break;
        }
      }
    }
    final note = transitHint ?? (data['traffic_note'] as String?);
    final lunch = data['lunch_break_note'] as String?;
    final paceWarn = data['pace_warning'] as String?;
    final closed = data['closed_day_warnings'] is List
        ? (data['closed_day_warnings'] as List).whereType<String>().toList()
        : const <String>[];
    final hours = data['opening_hour_warnings'] is List
        ? (data['opening_hour_warnings'] as List).whereType<String>().toList()
        : const <String>[];
    final warnings = [...closed, ...hours];
    if (note == null && lunch == null && paceWarn == null && warnings.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(
              note,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: FuntaColors.primary,
              ),
            ),
          ],
          if (lunch != null) ...[
            const SizedBox(height: 4),
            Text(
              lunch,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
          if (paceWarn != null) ...[
            const SizedBox(height: 4),
            Text(
              paceWarn,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB45309),
              ),
            ),
          ],
          for (final w in warnings) ...[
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
    );
  }

  Widget _buildHeroCard({
    required String transportBadge,
    required int totalStops,
    required double totalDist,
    required int totalTransit,
  }) {
    final modeMeta = _resolveResultModeMeta(_draft.transport);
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
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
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
                      Flexible(
                        child: Text(
                          modeMeta.heroPillLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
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
                child: _heroStatTile('$totalStops Stops', 'Total Route'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(
                  '${totalDist.toStringAsFixed(1)} km',
                  'Loop Distance',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(
                  _fmtDur(totalTransit),
                  modeMeta.estTravelLabel,
                ),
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

  Widget _buildCostSummaryCard({
    required ActiveTripDayPlan dayPlan,
    required _DayCostBreakdown dayCost,
    required int grandTotal,
  }) {
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    final subtitle = modeMeta.costSubtitle;
    final transportTileLabel = modeMeta.costTileLabel;
    final transportTileIcon = modeMeta.useParkingMonogram
        ? Icons.local_parking_rounded
        : modeMeta.icon;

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
                    _formatRupiah(dayCost.total),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  Text(
                    'DAY ${dayPlan.day} EST.',
                    style: const TextStyle(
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
                  amount: _formatRupiah(dayCost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _costMiniTile(
                  icon: transportTileIcon,
                  label: transportTileLabel,
                  amount: _formatRupiah(dayCost.transit),
                  useParkingMonogram: modeMeta.useParkingMonogram,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                  'Total (${_dayPlans.length} Day${_dayPlans.length == 1 ? '' : 's'} Estimate)',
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
      ),
    );
  }

  Widget _costMiniTile({
    required IconData icon,
    required String label,
    required String amount,
    bool useParkingMonogram = false,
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
                if (useParkingMonogram)
                  const Text(
                    'P',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: FuntaColors.primary,
                      height: 1.0,
                    ),
                  )
                else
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTabsSection({
    required ActiveTripDayPlan dayPlan,
    required String returnTimeStr,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daily Custom Loops',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Text(
              '${_dayPlans.length} Day${_dayPlans.length == 1 ? '' : 's'} · Custom Order',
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
              for (int idx = 0; idx < _dayPlans.length; idx++) ...[
                if (idx > 0) const SizedBox(width: 6),
                Expanded(
                  child: Material(
                    color: idx == _activeDayIdx
                        ? FuntaColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: () => setState(() => _activeDayIdx = idx),
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Day ${_dayPlans[idx].day}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: idx == _activeDayIdx
                                ? FuntaColors.onPrimary
                                : FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
            children: [
              const Icon(
                Icons.route_rounded,
                size: 16,
                color: FuntaColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Day ${dayPlan.day} · ${dayPlan.theme}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Return $returnTimeStr',
                style: const TextStyle(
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

  Widget _buildTimelineSection({
    required ActiveTripDayPlan dayPlan,
    required List<int> legMins,
    required List<String> stopWindows,
    required String returnTimeStr,
  }) {
    final stops = dayPlan.stops;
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
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 6,
                    height: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: FuntaColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Circular Flow',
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
        ),
        const SizedBox(height: 12),

        // Start Anchor Card
        _buildAnchorCard(
          isStart: true,
          badgeText: 'START · ${_draft.departureTime}',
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

        // Stops & Connectors
        for (int i = 0; i < stops.length; i++) ...[
          const SizedBox(height: 10),
          _buildTransitConnector(
            labelText: i == 0 ? 'Stay → Stop 1' : 'Stop $i → Stop ${i + 1}',
            timeText: '${legMins[i]} min',
            legMin: legMins[i],
            toId: stops[i].id,
            toName: stops[i].name,
            guide: _transitGuideForLeg(
              fromId: i == 0 ? 'hotel' : stops[i - 1].id,
              toId: stops[i].id,
              fromName: i == 0 ? _draft.hotel : stops[i - 1].name,
              toName: stops[i].name,
            ),
          ),
          const SizedBox(height: 10),
          _buildStopCard(
            index: i,
            stop: stops[i],
            timeRange: stopWindows[i],
          ),
        ],

        // Return Connector & Anchor
        const SizedBox(height: 10),
        _buildTransitConnector(
          labelText: 'Stop ${stops.length} → Return',
          timeText: '${legMins.length > stops.length ? legMins.last : 15} min',
          legMin: legMins.length > stops.length ? legMins.last : 15,
          toId: 'return',
          toName: _draft.hotel,
          guide: _transitGuideForLeg(
            fromId: stops.isNotEmpty ? stops.last.id : 'return',
            toId: 'return',
            fromName: stops.isNotEmpty ? stops.last.name : 'Last Stop',
            toName: _draft.hotel,
          ),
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
    required int legMin,
    required String toId,
    required String toName,
    required _TransitGuideInfo guide,
  }) {
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    final showPublic = modeMeta.key == 'transit';
    final isWalkUnderpass = showPublic &&
        guide.how != null &&
        guide.how!.trim().toLowerCase().startsWith('walk');
    final icon =
        isWalkUnderpass ? Icons.directions_walk_rounded : modeMeta.icon;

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
      final nonTransit = _nonTransitGuideForLeg(
        modeKey: modeMeta.key,
        toId: toId,
        toName: toName,
        legMin: legMin,
      );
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
                    '$labelText · ${nonTransit.routeTitle}',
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
                  nonTransit.feeLabel,
                  nonTransit.feeLabel == 'Included'
                      ? FuntaColors.primaryFixed.withValues(alpha: 0.8)
                      : FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                  nonTransit.feeLabel == 'Included'
                      ? FuntaColors.onPrimaryFixedVariant
                      : FuntaColors.onTertiaryFixed,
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
              nonTransit.detailNote,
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
        ),
      ),
    );
  }

  Widget _buildStopCard({
    required int index,
    required ActiveTripStop stop,
    required String timeRange,
  }) {
    final cityLabel = _inferredCity;
    final dynamicFee = SmartLoopService.formattedTicketFeeForStop(stop.id);
    final det = _kStopDetails[stop.id] ??
        _StopDetailMeta(
          area: stop.area,
          fee: dynamicFee,
          ticketNote: 'Standard entry.',
          desc: 'Selected stop on your $cityLabel trip.',
          tip: 'Custom selected stop',
          highlights: const [],
        );
    final feeLabel = det.fee == 'Free' ? 'Free Entry' : 'Entry ${det.fee}';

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
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _miniBadge(
                                  _fmtDur(stop.durationMin),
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
                                stop.imageAsset,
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
                                  '${det.area} · Open ${stop.hours}',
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

  Widget _buildBottomBar(ActiveTripDayPlan dayPlan) {
    return Container(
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
                          '${dayPlan.stops.length} stops · ${dayPlan.distKm.toStringAsFixed(1)} km · ${_draft.transport}',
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
                        _isSaved ? 'Saved' : 'Ready to go',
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
                            onPressed: _openActiveTrip,
                            style: FilledButton.styleFrom(
                              backgroundColor: FuntaColors.primaryContainer,
                              foregroundColor: FuntaColors.onPrimaryContainer,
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
