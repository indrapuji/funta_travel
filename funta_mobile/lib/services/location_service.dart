import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../utils/funta_geo.dart';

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

class FuntaLivePosition {
  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime timestamp;

  const FuntaLivePosition({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.timestamp,
  });
}

class FuntaLocationService {
  FuntaLocationService._();

  static final FuntaLocationService instance = FuntaLocationService._();

  /// Radius in meters to auto-trigger check-in confirmation when near a stop.
  static const double checkInRadiusMeters = 250.0;

  /// Distance in meters to re-arm proximity popup after user walks away.
  static const double rearmRadiusMeters = 450.0;

  static const Map<String, ({double lat, double lng})> _supportedCities = {
    'Jakarta, Indonesia': (lat: -6.1944, lng: 106.8229),
    'Yogyakarta, Indonesia': (lat: -7.7956, lng: 110.3695),
    'Bandung, Indonesia': (lat: -6.9175, lng: 107.6191),
    'Surabaya, Indonesia': (lat: -7.2575, lng: 112.7521),
    'Denpasar, Indonesia': (lat: -8.6500, lng: 115.2167),
  };

  FuntaUserLocation? _lastLocation;
  FuntaLivePosition? _lastLivePosition;

  FuntaUserLocation? get lastLocation => _lastLocation;
  FuntaLivePosition? get lastLivePosition => _lastLivePosition;

  /// Checks whether GPS service is enabled and permission is already granted
  /// without triggering an OS permission dialog.
  Future<bool> hasActivePermission() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return false;
      final perm = await Geolocator.checkPermission();
      return perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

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
      _lastLivePosition = FuntaLivePosition(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
        timestamp: DateTime.now(),
      );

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

  /// Watches real-time GPS position updates while on an active trip or route.
  /// Gracefully emits nothing and closes if location permissions are unavailable.
  Stream<FuntaLivePosition> watchLivePosition({
    int distanceFilterMeters = 20,
    bool requestPermissionIfNeeded = false,
  }) {
    late StreamController<FuntaLivePosition> controller;
    StreamSubscription<Position>? sub;
    var disposed = false;

    void emitPosition(double lat, double lng, double accuracy) {
      if (disposed || controller.isClosed) return;
      final live = FuntaLivePosition(
        latitude: lat,
        longitude: lng,
        accuracyMeters: accuracy,
        timestamp: DateTime.now(),
      );
      _lastLivePosition = live;
      _lastLocation = _buildUserLocation(
        latitude: lat,
        longitude: lng,
        accuracyMeters: accuracy,
      );
      controller.add(live);
    }

    Future<void> start() async {
      try {
        final enabled = await Geolocator.isLocationServiceEnabled();
        if (!enabled || disposed) {
          if (!controller.isClosed) await controller.close();
          return;
        }
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied &&
            requestPermissionIfNeeded) {
          permission = await Geolocator.requestPermission();
        }
        final granted = permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse;
        if (!granted || disposed) {
          if (!controller.isClosed) await controller.close();
          return;
        }

        if (_lastLivePosition != null) {
          controller.add(_lastLivePosition!);
        } else if (_lastLocation != null) {
          emitPosition(
            _lastLocation!.latitude,
            _lastLocation!.longitude,
            _lastLocation!.accuracyMeters ?? 25.0,
          );
        }

        try {
          final lastKnown = await Geolocator.getLastKnownPosition();
          if (lastKnown != null && !disposed) {
            emitPosition(
              lastKnown.latitude,
              lastKnown.longitude,
              lastKnown.accuracy,
            );
          }
        } catch (_) {}

        try {
          final initial = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 8),
            ),
          );
          if (!disposed) {
            emitPosition(
              initial.latitude,
              initial.longitude,
              initial.accuracy,
            );
          }
        } catch (_) {}

        if (disposed) return;
        sub = Geolocator.getPositionStream(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: distanceFilterMeters,
          ),
        ).listen(
          (pos) => emitPosition(pos.latitude, pos.longitude, pos.accuracy),
          onError: (_) {
            // Keep previously known coordinates and stop silently on error.
          },
          cancelOnError: false,
        );
      } catch (_) {
        if (!controller.isClosed) await controller.close();
      }
    }

    controller = StreamController<FuntaLivePosition>(
      onListen: start,
      onCancel: () async {
        disposed = true;
        await sub?.cancel();
      },
    );
    return controller.stream;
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
  ) =>
      FuntaGeo.haversineKm(lat1, lng1, lat2, lng2);

  static double distanceMeters(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) =>
      FuntaGeo.haversineKm(fromLat, fromLng, toLat, toLng) * 1000.0;

  static String formatDistanceMeters(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
