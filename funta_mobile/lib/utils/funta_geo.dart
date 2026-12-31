import 'dart:math' as math;

/// Pure-Dart geographic distance utilities shared across models, repositories,
/// mock networking, and trip services.
abstract final class FuntaGeo {
  const FuntaGeo._();

  static const double _earthRadiusKm = 6371.0;

  /// Great-circle distance in kilometers between two WGS84 coordinates.
  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  static double _toRad(double degrees) => degrees * (math.pi / 180.0);
}
