import 'package:material_ui/material_ui.dart';

/// Canonical 4 transport modes supported across Funta.
enum FuntaTransportKey {
  driving,
  transit,
  cycling,
  walking,
}

/// Shared UI/domain metadata for each canonical transport mode.
class FuntaTransportInfo {
  final FuntaTransportKey key;
  final String apiMode;
  final String labelEn;
  final String labelId;
  final IconData icon;

  const FuntaTransportInfo({
    required this.key,
    required this.apiMode,
    required this.labelEn,
    required this.labelId,
    required this.icon,
  });
}

const Map<FuntaTransportKey, FuntaTransportInfo> kFuntaTransportCatalog = {
  FuntaTransportKey.driving: FuntaTransportInfo(
    key: FuntaTransportKey.driving,
    apiMode: 'driving',
    labelEn: 'Driving',
    labelId: 'Mobil',
    icon: Icons.directions_car_rounded,
  ),
  FuntaTransportKey.transit: FuntaTransportInfo(
    key: FuntaTransportKey.transit,
    apiMode: 'transit',
    labelEn: 'Transit',
    labelId: 'Transit',
    icon: Icons.directions_transit_rounded,
  ),
  FuntaTransportKey.cycling: FuntaTransportInfo(
    key: FuntaTransportKey.cycling,
    apiMode: 'cycling',
    labelEn: 'Cycling',
    labelId: 'Sepeda',
    icon: Icons.directions_bike_rounded,
  ),
  FuntaTransportKey.walking: FuntaTransportInfo(
    key: FuntaTransportKey.walking,
    apiMode: 'walking',
    labelEn: 'Walking',
    labelId: 'Jalan Kaki',
    icon: Icons.directions_walk_rounded,
  ),
};

/// Resolves any free-text transport string into a canonical [FuntaTransportKey].
FuntaTransportKey resolveFuntaTransportKey(String rawTransport) {
  final m = rawTransport.trim().toLowerCase();
  if (m.contains('walk') ||
      m.contains('foot') ||
      m.contains('jalan') ||
      m.contains('pedestrian')) {
    return FuntaTransportKey.walking;
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return FuntaTransportKey.cycling;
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
    return FuntaTransportKey.transit;
  }
  if (m.contains('driv') ||
      m.contains('car') ||
      m.contains('mobil') ||
      m.contains('private') ||
      m.contains('rental') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek') ||
      m.contains('ride')) {
    return FuntaTransportKey.driving;
  }
  return FuntaTransportKey.transit;
}

/// Returns shared [FuntaTransportInfo] for a raw transport label.
FuntaTransportInfo funtaTransportInfoFor(String rawTransport) =>
    kFuntaTransportCatalog[resolveFuntaTransportKey(rawTransport)]!;
