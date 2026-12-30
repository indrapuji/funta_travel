import 'package:material_ui/material_ui.dart';

class SingleDayStopItem {
  final String id;
  final String? guideKey;
  final String name;
  final String area;
  final String time;
  final String duration;
  final String openHours;
  final String transit;
  final String imageAsset;
  final Offset mapCoord;

  const SingleDayStopItem({
    required this.id,
    this.guideKey,
    required this.name,
    required this.area,
    required this.time,
    required this.duration,
    required this.openHours,
    required this.transit,
    required this.imageAsset,
    this.mapCoord = const Offset(185, 236),
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        if (guideKey != null) 'guide_key': guideKey,
        'name': name,
        'area': area,
        'time': time,
        'duration': duration,
        'open_hours': openHours,
        'transit': transit,
        'image_asset': imageAsset,
        'map_dx': mapCoord.dx,
        'map_dy': mapCoord.dy,
      };

  factory SingleDayStopItem.fromJson(Map<String, dynamic> json) {
    return SingleDayStopItem(
      id: (json['id'] as String?) ?? '',
      guideKey: json['guide_key'] as String?,
      name: (json['name'] as String?) ?? '',
      area: (json['area'] as String?) ?? '',
      time: (json['time'] as String?) ?? '',
      duration: (json['duration'] as String?) ?? '90m',
      openHours: (json['open_hours'] as String?) ?? '08:00 - 17:00',
      transit: (json['transit'] as String?) ?? '',
      imageAsset: (json['image_asset'] as String?) ?? '',
      mapCoord: Offset(
        (json['map_dx'] as num?)?.toDouble() ?? 185.0,
        (json['map_dy'] as num?)?.toDouble() ?? 236.0,
      ),
    );
  }
}

class SingleTransitRide {
  final String line;
  final String route;
  final String fare;

  const SingleTransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class SingleTransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<SingleTransitRide>? rides;

  const SingleTransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

const Map<String, String> kSingleStopFees = {
  'monas': 'Rp 15.000',
  'monas-alt': 'Free',
  'istiqlal': 'Free',
  'istiqlal-alt': 'Free',
  'cathedral': 'Free',
  'kota-tua': 'Rp 5.000',
  'kota-tua-alt': 'Free',
  'glodok': 'Free',
  'museum-macan': 'Rp 70.000',
  'ancol': 'Rp 30.000',
  'taman-mini': 'Rp 35.000',
  'ragunan': 'Rp 4.000',
  'gbk-senayan': 'Free',
  'pik-cove': 'Free',
  'grand-indo': 'Free',
  'grand-indo-alt': 'Free',
};

const Map<String, SingleTransitGuide> kSingleTransitGuides = {
  'monas': SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'monas-alt': SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': SingleTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'istiqlal-alt': SingleTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'cathedral': SingleTransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'kota-tua': SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      SingleTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota Tua',
        fare: 'Included',
      ),
    ],
  ),
  'kota-tua-alt': SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Juanda → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok': SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'museum-macan': SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      SingleTransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'ancol': SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      SingleTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': SingleTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      SingleTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      SingleTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'ragunan': SingleTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'gbk-senayan': SingleTransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': SingleTransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      SingleTransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'grand-indo': SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      SingleTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'grand-indo-alt': SingleTransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'return': SingleTransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const Map<String, int> kDrivingParkingFees = {
  'monas': 10000,
  'istiqlal': 10000,
  'cathedral': 5000,
  'grand-indo': 15000,
  'return': 0,
};

const Map<String, int> kDrivingLegMinutes = {
  'monas': 9,
  'istiqlal': 15,
  'cathedral': 9,
  'grand-indo': 13,
  'return': 13,
};

const List<SingleDayStopItem> kDefaultSingleStops = [
  SingleDayStopItem(
    id: 'monas',
    name: 'Monas (National Monument)',
    area: 'Central Jakarta',
    time: '08:30 – 10:15',
    duration: '1h 45m',
    openHours: '08:00 – 16:00',
    transit: '10 min · 2.4 km',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    mapCoord: Offset(188, 182),
  ),
  SingleDayStopItem(
    id: 'istiqlal',
    name: 'Istiqlal Mosque & Cathedral',
    area: 'Lapangan Banteng',
    time: '10:30 – 12:15',
    duration: '1h 45m',
    openHours: '04:00 – 21:00',
    transit: '6 min · 1.4 km',
    imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
    mapCoord: Offset(215, 162),
  ),
  SingleDayStopItem(
    id: 'kota-tua',
    name: 'Kota Tua & Cafe Batavia',
    area: 'West Jakarta',
    time: '13:00 – 16:00',
    duration: '3h 00m',
    openHours: '08:00 – 21:00',
    transit: '18 min · 6.2 km',
    imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
    mapCoord: Offset(158, 108),
  ),
  SingleDayStopItem(
    id: 'grand-indo',
    name: 'Grand Indonesia & Bundaran HI',
    area: 'Thamrin · Central',
    time: '16:30 – 20:30',
    duration: '4h 00m',
    openHours: '10:00 – 22:00',
    transit: '16 min · 4.8 km',
    imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
    mapCoord: Offset(172, 262),
  ),
];

enum ActiveTransportKey { walking, cycling, transit, driving }

class ActiveTransportMeta {
  final ActiveTransportKey key;
  final String headerTitle;
  final String heroLoopLabel;
  final String costSubtitle;
  final String costTileLabel;
  final IconData costTileIcon;
  final String connectorLabel;
  final IconData connectorIcon;

  const ActiveTransportMeta({
    required this.key,
    required this.headerTitle,
    required this.heroLoopLabel,
    required this.costSubtitle,
    required this.costTileLabel,
    required this.costTileIcon,
    required this.connectorLabel,
    required this.connectorIcon,
  });
}

const Map<ActiveTransportKey, ActiveTransportMeta> kActiveTransportMeta = {
  ActiveTransportKey.walking: ActiveTransportMeta(
    key: ActiveTransportKey.walking,
    headerTitle: 'Active Walking Trip',
    heroLoopLabel: '1-Day Walking Loop',
    costSubtitle: 'Entry tickets · Free on foot',
    costTileLabel: 'Walking',
    costTileIcon: Icons.directions_walk_rounded,
    connectorLabel: 'Walking',
    connectorIcon: Icons.directions_walk_rounded,
  ),
  ActiveTransportKey.cycling: ActiveTransportMeta(
    key: ActiveTransportKey.cycling,
    headerTitle: 'Active Cycling Trip',
    heroLoopLabel: '1-Day Cycling Loop',
    costSubtitle: 'Entry tickets · Free by bike',
    costTileLabel: 'Cycling',
    costTileIcon: Icons.directions_bike_rounded,
    connectorLabel: 'Cycling',
    connectorIcon: Icons.directions_bike_rounded,
  ),
  ActiveTransportKey.transit: ActiveTransportMeta(
    key: ActiveTransportKey.transit,
    headerTitle: 'Active Transit Trip',
    heroLoopLabel: '1-Day Transit Loop',
    costSubtitle: 'Entry tickets + public transit',
    costTileLabel: 'Transit',
    costTileIcon: Icons.directions_transit_rounded,
    connectorLabel: 'Transit',
    connectorIcon: Icons.directions_transit_rounded,
  ),
  ActiveTransportKey.driving: ActiveTransportMeta(
    key: ActiveTransportKey.driving,
    headerTitle: 'Active Drive Trip',
    heroLoopLabel: '1-Day Drive Loop',
    costSubtitle: 'Entry tickets + est. parking',
    costTileLabel: 'Parking',
    costTileIcon: Icons.local_parking_rounded,
    connectorLabel: 'Driving',
    connectorIcon: Icons.directions_car_rounded,
  ),
};
