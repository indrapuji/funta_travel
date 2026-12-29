import 'package:material_ui/material_ui.dart';

enum TripMode { single, multi }

enum PlanStyle { picked, scratch }

class CityAreaPreset {
  final String chip;
  final String area;
  final double x;
  final double y;
  final double lat;
  final double lng;

  const CityAreaPreset({
    required this.chip,
    required this.area,
    required this.x,
    required this.y,
    required this.lat,
    required this.lng,
  });
}

class CityStayPreset {
  final String label;
  final String name;
  final String area;
  final double x;
  final double y;
  final double lat;
  final double lng;

  const CityStayPreset({
    required this.label,
    required this.name,
    required this.area,
    required this.x,
    required this.y,
    required this.lat,
    required this.lng,
  });
}

class CityPreset {
  final String id;
  final String city;
  final String shortName;
  final String subtitle;
  final String imageAsset;
  final double centerLat;
  final double centerLng;
  final String labelNorth;
  final String labelCenter;
  final String labelSouth;
  final List<CityAreaPreset> areas;
  final List<CityStayPreset> stays;

  const CityPreset({
    required this.id,
    required this.city,
    required this.shortName,
    required this.subtitle,
    required this.imageAsset,
    required this.centerLat,
    required this.centerLng,
    required this.labelNorth,
    required this.labelCenter,
    required this.labelSouth,
    required this.areas,
    required this.stays,
  });
}

class DraftPin {
  final String name;
  final String area;
  final double x;
  final double y;
  final double lat;
  final double lng;

  const DraftPin({
    required this.name,
    required this.area,
    required this.x,
    required this.y,
    required this.lat,
    required this.lng,
  });

  DraftPin copyWith({
    String? name,
    String? area,
    double? x,
    double? y,
    double? lat,
    double? lng,
  }) {
    return DraftPin(
      name: name ?? this.name,
      area: area ?? this.area,
      x: x ?? this.x,
      y: y ?? this.y,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

class TransportOption {
  final String value;
  final String label;
  final IconData icon;

  const TransportOption({
    required this.value,
    required this.label,
    required this.icon,
  });
}

class PaceOption {
  final String value;
  final String label;
  final String sub;

  const PaceOption({
    required this.value,
    required this.label,
    required this.sub,
  });
}

const List<CityPreset> kCityPresets = [
  CityPreset(
    id: 'jakarta',
    city: 'Jakarta, Indonesia',
    shortName: 'Jakarta',
    subtitle: 'Capital',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    centerLat: -6.1950,
    centerLng: 106.8230,
    labelNorth: 'KOTA TUA',
    labelCenter: 'MONAS · THAMRIN',
    labelSouth: 'SUDIRMAN · SCBD',
    areas: [
      CityAreaPreset(
        chip: 'Thamrin',
        area: 'Central Jakarta',
        x: 50,
        y: 44,
        lat: -6.1944,
        lng: 106.8229,
      ),
      CityAreaPreset(
        chip: 'SCBD',
        area: 'South Jakarta',
        x: 54,
        y: 68,
        lat: -6.2250,
        lng: 106.8096,
      ),
      CityAreaPreset(
        chip: 'Kota Tua',
        area: 'West Jakarta',
        x: 45,
        y: 24,
        lat: -6.1352,
        lng: 106.8133,
      ),
    ],
    stays: [
      CityStayPreset(
        label: 'Thamrin Skyline',
        name: 'Thamrin Skyline Hotel, Jakarta',
        area: 'Central Jakarta',
        x: 50,
        y: 44,
        lat: -6.1950,
        lng: 106.8230,
      ),
      CityStayPreset(
        label: 'SCBD Suites',
        name: 'SCBD Suites, South Jakarta',
        area: 'South Jakarta',
        x: 56,
        y: 68,
        lat: -6.2250,
        lng: 106.8096,
      ),
      CityStayPreset(
        label: 'Kota Tua Stay',
        name: 'Kota Tua Heritage Stay, Jakarta',
        area: 'West Jakarta',
        x: 42,
        y: 25,
        lat: -6.1352,
        lng: 106.8133,
      ),
    ],
  ),
  CityPreset(
    id: 'yogyakarta',
    city: 'Yogyakarta, Indonesia',
    shortName: 'Yogyakarta',
    subtitle: 'Temples',
    imageAsset: 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg',
    centerLat: -7.7956,
    centerLng: 110.3695,
    labelNorth: 'TUGU · UGM',
    labelCenter: 'MALIOBORO · KRATON',
    labelSouth: 'PRAWIROTAMAN',
    areas: [
      CityAreaPreset(
        chip: 'Malioboro',
        area: 'Central Jogja',
        x: 50,
        y: 44,
        lat: -7.7926,
        lng: 110.3658,
      ),
      CityAreaPreset(
        chip: 'Prawirotaman',
        area: 'South Jogja',
        x: 55,
        y: 68,
        lat: -7.8190,
        lng: 110.3688,
      ),
      CityAreaPreset(
        chip: 'Tugu Station',
        area: 'North Jogja',
        x: 44,
        y: 25,
        lat: -7.7829,
        lng: 110.3670,
      ),
    ],
    stays: [
      CityStayPreset(
        label: 'Malioboro Stay',
        name: 'Malioboro Heritage Hotel, Yogyakarta',
        area: 'Central Jogja',
        x: 50,
        y: 44,
        lat: -7.7926,
        lng: 110.3658,
      ),
      CityStayPreset(
        label: 'Prawirotaman',
        name: 'Prawirotaman Boutique Villa, Yogyakarta',
        area: 'South Jogja',
        x: 55,
        y: 68,
        lat: -7.8190,
        lng: 110.3688,
      ),
      CityStayPreset(
        label: 'Tugu Suites',
        name: 'Tugu Station Suites, Yogyakarta',
        area: 'North Jogja',
        x: 44,
        y: 25,
        lat: -7.7829,
        lng: 110.3670,
      ),
    ],
  ),
  CityPreset(
    id: 'bandung',
    city: 'Bandung, Indonesia',
    shortName: 'Bandung',
    subtitle: 'Highlands',
    imageAsset: 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg',
    centerLat: -6.9175,
    centerLng: 107.6191,
    labelNorth: 'DAGO · LEMBANG',
    labelCenter: 'BRAGA · ALUN-ALUN',
    labelSouth: 'PASKAL · CIBADUYUT',
    areas: [
      CityAreaPreset(
        chip: 'Braga',
        area: 'Braga Center',
        x: 50,
        y: 44,
        lat: -6.9175,
        lng: 107.6095,
      ),
      CityAreaPreset(
        chip: 'Dago',
        area: 'North Dago',
        x: 44,
        y: 25,
        lat: -6.8686,
        lng: 107.6186,
      ),
      CityAreaPreset(
        chip: 'Pasir Kaliki',
        area: 'Pasir Kaliki',
        x: 56,
        y: 68,
        lat: -6.9147,
        lng: 107.5944,
      ),
    ],
    stays: [
      CityStayPreset(
        label: 'Braga Heritage',
        name: 'Braga Heritage Hotel, Bandung',
        area: 'Braga Center',
        x: 50,
        y: 44,
        lat: -6.9175,
        lng: 107.6095,
      ),
      CityStayPreset(
        label: 'Dago Highland',
        name: 'Dago Highland Resort, Bandung',
        area: 'North Dago',
        x: 44,
        y: 25,
        lat: -6.8686,
        lng: 107.6186,
      ),
      CityStayPreset(
        label: 'Paskal Suites',
        name: 'Pasir Kaliki Suites, Bandung',
        area: 'Pasir Kaliki',
        x: 56,
        y: 68,
        lat: -6.9147,
        lng: 107.5944,
      ),
    ],
  ),
  CityPreset(
    id: 'surabaya',
    city: 'Surabaya, Indonesia',
    shortName: 'Surabaya',
    subtitle: 'East Java',
    imageAsset: 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg',
    centerLat: -7.2575,
    centerLng: 112.7521,
    labelNorth: 'KOTA LAMA · AMPEL',
    labelCenter: 'TUNJUNGAN · BALAI KOTA',
    labelSouth: 'GUBENG · DARMO',
    areas: [
      CityAreaPreset(
        chip: 'Tunjungan',
        area: 'Central Surabaya',
        x: 50,
        y: 44,
        lat: -7.2620,
        lng: 112.7383,
      ),
      CityAreaPreset(
        chip: 'Gubeng',
        area: 'Gubeng · Darmo',
        x: 56,
        y: 68,
        lat: -7.2654,
        lng: 112.7519,
      ),
      CityAreaPreset(
        chip: 'Kota Lama',
        area: 'North Surabaya',
        x: 42,
        y: 25,
        lat: -7.2371,
        lng: 112.7381,
      ),
    ],
    stays: [
      CityStayPreset(
        label: 'Tunjungan Stay',
        name: 'Tunjungan Plaza Hotel, Surabaya',
        area: 'Central Surabaya',
        x: 50,
        y: 44,
        lat: -7.2620,
        lng: 112.7383,
      ),
      CityStayPreset(
        label: 'Gubeng Suites',
        name: 'Gubeng Station Suites, Surabaya',
        area: 'Gubeng · Darmo',
        x: 56,
        y: 68,
        lat: -7.2654,
        lng: 112.7519,
      ),
      CityStayPreset(
        label: 'Kota Lama Stay',
        name: 'Kota Lama Heritage Stay, Surabaya',
        area: 'North Surabaya',
        x: 42,
        y: 25,
        lat: -7.2371,
        lng: 112.7381,
      ),
    ],
  ),
  CityPreset(
    id: 'denpasar',
    city: 'Denpasar, Indonesia',
    shortName: 'Denpasar',
    subtitle: 'Bali',
    imageAsset: 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg',
    centerLat: -8.6705,
    centerLng: 115.2126,
    labelNorth: 'UBUD CORRIDOR',
    labelCenter: 'RENON · PUPUTAN',
    labelSouth: 'SANUR · COAST',
    areas: [
      CityAreaPreset(
        chip: 'Renon',
        area: 'Central Denpasar',
        x: 50,
        y: 44,
        lat: -8.6716,
        lng: 115.2335,
      ),
      CityAreaPreset(
        chip: 'Sanur',
        area: 'Sanur Coast',
        x: 56,
        y: 68,
        lat: -8.6939,
        lng: 115.2623,
      ),
      CityAreaPreset(
        chip: 'Seminyak Edge',
        area: 'West Denpasar',
        x: 42,
        y: 25,
        lat: -8.6815,
        lng: 115.1740,
      ),
    ],
    stays: [
      CityStayPreset(
        label: 'Sanur Resort',
        name: 'Sanur Beachfront Resort, Denpasar',
        area: 'Sanur Coast',
        x: 56,
        y: 68,
        lat: -8.6939,
        lng: 115.2623,
      ),
      CityStayPreset(
        label: 'Renon Suites',
        name: 'Renon Civic Suites, Denpasar',
        area: 'Central Denpasar',
        x: 50,
        y: 44,
        lat: -8.6716,
        lng: 115.2335,
      ),
      CityStayPreset(
        label: 'Seminyak Edge',
        name: 'Seminyak Border Villa, Denpasar',
        area: 'West Denpasar',
        x: 42,
        y: 25,
        lat: -8.6815,
        lng: 115.1740,
      ),
    ],
  ),
];

const List<TransportOption> kTransportOptions = [
  TransportOption(
    value: 'Public Transportation',
    label: 'Transit',
    icon: Icons.directions_transit_outlined,
  ),
  TransportOption(
    value: 'Driving',
    label: 'Car',
    icon: Icons.directions_car_outlined,
  ),
  TransportOption(
    value: 'Walking',
    label: 'Walk',
    icon: Icons.directions_walk_rounded,
  ),
  TransportOption(
    value: 'Cycling',
    label: 'Bike',
    icon: Icons.directions_bike_rounded,
  ),
];

const List<PaceOption> kPaceOptions = [
  PaceOption(value: 'Relaxed', label: 'Relaxed', sub: '2–3 stops'),
  PaceOption(value: 'Balanced', label: 'Balanced', sub: '4 stops'),
  PaceOption(value: 'Packed', label: 'Packed', sub: '5–6 stops'),
];
