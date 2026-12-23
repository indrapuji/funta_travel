import 'dart:async';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';

enum FuntaLocationStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

class FuntaUserLocation {
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final String nearestLocation;
  final double distanceToNearestCityKm;

  const FuntaUserLocation({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    required this.nearestLocation,
    required this.distanceToNearestCityKm,
  });

  String get nearestCity => nearestLocation.split(',').first.trim();
}

class FuntaLocationResult {
  final FuntaLocationStatus status;
  final FuntaUserLocation? location;
  final String message;

  const FuntaLocationResult({
    required this.status,
    this.location,
    required this.message,
  });

  bool get isSuccess =>
      status == FuntaLocationStatus.success && location != null;

  bool get canOpenSettings =>
      status == FuntaLocationStatus.serviceDisabled ||
      status == FuntaLocationStatus.permissionDeniedForever;
}

class FuntaLocationService {
  FuntaLocationService._();

  static final FuntaLocationService instance = FuntaLocationService._();

  static const Map<String, ({double lat, double lng})> _supportedCities = {
    'Jakarta, Indonesia': (lat: -6.1944, lng: 106.8229),
    'Yogyakarta, Indonesia': (lat: -7.7956, lng: 110.3695),
    'Bandung, Indonesia': (lat: -6.9175, lng: 107.6191),
    'Surabaya, Indonesia': (lat: -7.2575, lng: 112.7521),
    'Denpasar, Indonesia': (lat: -8.6500, lng: 115.2167),
  };

  FuntaUserLocation? _lastLocation;

  FuntaUserLocation? get lastLocation => _lastLocation;

  /// Requests permission if needed and returns the device's current GPS location.
  Future<FuntaLocationResult> getCurrentLocation({
    Duration timeout = const Duration(seconds: 12),
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const FuntaLocationResult(
          status: FuntaLocationStatus.serviceDisabled,
          message: 'Location service (GPS) is disabled. Please enable it.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const FuntaLocationResult(
            status: FuntaLocationStatus.permissionDenied,
            message: 'Location permission denied.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const FuntaLocationResult(
          status: FuntaLocationStatus.permissionDeniedForever,
          message:
              'Location permission is permanently denied. Enable it in Settings.',
        );
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: timeout,
          ),
        );
      } on TimeoutException {
        position = await Geolocator.getLastKnownPosition();
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) {
        return const FuntaLocationResult(
          status: FuntaLocationStatus.error,
          message: 'Unable to determine your current location right now.',
        );
      }

      final resolved = _buildUserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
      );
      _lastLocation = resolved;

      return FuntaLocationResult(
        status: FuntaLocationStatus.success,
        location: resolved,
        message: 'Current location detected near ${resolved.nearestCity}',
      );
    } catch (_) {
      return const FuntaLocationResult(
        status: FuntaLocationStatus.error,
        message: 'Failed to get current location. Please try again.',
      );
    }
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  FuntaUserLocation _buildUserLocation({
    required double latitude,
    required double longitude,
    double? accuracyMeters,
  }) {
    var nearestKey = _supportedCities.keys.first;
    var minDistanceKm = double.infinity;

    for (final entry in _supportedCities.entries) {
      final dist = haversineDistanceKm(
        latitude,
        longitude,
        entry.value.lat,
        entry.value.lng,
      );
      if (dist < minDistanceKm) {
        minDistanceKm = dist;
        nearestKey = entry.key;
      }
    }

    return FuntaUserLocation(
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracyMeters,
      nearestLocation: nearestKey,
      distanceToNearestCityKm: minDistanceKm,
    );
  }

  static double haversineDistanceKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLng = _degreesToRadians(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) => degrees * (math.pi / 180);
}
