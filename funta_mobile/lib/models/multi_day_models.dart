import 'package:material_ui/material_ui.dart';

class MultiDayTripDraft {
  final String tripName;
  final String city;
  final String hotel;
  final DateTime checkin;
  final DateTime checkout;
  final int days;
  final String transport;
  final String pace;
  final String departureTime;
  final String? endLocation;
  final double? originLat;
  final double? originLng;

  const MultiDayTripDraft({
    required this.tripName,
    required this.city,
    required this.hotel,
    required this.checkin,
    required this.checkout,
    required this.days,
    required this.transport,
    required this.pace,
    required this.departureTime,
    this.endLocation,
    this.originLat,
    this.originLng,
  });

  MultiDayTripDraft copyWith({
    String? tripName,
    String? city,
    String? hotel,
    DateTime? checkin,
    DateTime? checkout,
    int? days,
    String? transport,
    String? pace,
    String? departureTime,
    String? endLocation,
    bool clearEndLocation = false,
    double? originLat,
    double? originLng,
    bool clearOriginCoords = false,
  }) {
    return MultiDayTripDraft(
      tripName: tripName ?? this.tripName,
      city: city ?? this.city,
      hotel: hotel ?? this.hotel,
      checkin: checkin ?? this.checkin,
      checkout: checkout ?? this.checkout,
      days: days ?? this.days,
      transport: transport ?? this.transport,
      pace: pace ?? this.pace,
      departureTime: departureTime ?? this.departureTime,
      endLocation: clearEndLocation ? null : (endLocation ?? this.endLocation),
      originLat: clearOriginCoords ? null : (originLat ?? this.originLat),
      originLng: clearOriginCoords ? null : (originLng ?? this.originLng),
    );
  }

  Map<String, dynamic> toJson() => {
        'trip_name': tripName,
        'city': city,
        'hotel': hotel,
        'checkin_ms': checkin.millisecondsSinceEpoch,
        'checkout_ms': checkout.millisecondsSinceEpoch,
        'days': days,
        'transport': transport,
        'pace': pace,
        'departure_time': departureTime,
        if (endLocation != null && endLocation!.trim().isNotEmpty)
          'end_location': endLocation!.trim(),
        if (originLat != null) 'origin_lat': originLat,
        if (originLng != null) 'origin_lng': originLng,
      };

  factory MultiDayTripDraft.fromJson(Map<String, dynamic> json) {
    final checkinMs = (json['checkin_ms'] as num?)?.toInt();
    final checkoutMs = (json['checkout_ms'] as num?)?.toInt();
    final now = DateTime.now();
    final checkin = checkinMs != null
        ? DateTime.fromMillisecondsSinceEpoch(checkinMs)
        : now;
    final checkout = checkoutMs != null
        ? DateTime.fromMillisecondsSinceEpoch(checkoutMs)
        : checkin.add(const Duration(days: 2));
    return MultiDayTripDraft(
      tripName: (json['trip_name'] as String?) ?? '',
      city: (json['city'] as String?) ?? 'Jakarta, Indonesia',
      hotel: (json['hotel'] as String?) ?? '',
      checkin: checkin,
      checkout: checkout,
      days: (json['days'] as num?)?.toInt() ?? 3,
      transport: (json['transport'] as String?) ?? 'Public Transportation',
      pace: (json['pace'] as String?) ?? 'Balanced',
      departureTime: (json['departure_time'] as String?) ?? '08:00',
      endLocation: (json['end_location'] as String?)?.trim().isNotEmpty == true
          ? (json['end_location'] as String).trim()
          : null,
      originLat: (json['origin_lat'] as num?)?.toDouble(),
      originLng: (json['origin_lng'] as num?)?.toDouble(),
    );
  }
}

class ActiveTripStop {
  final String id;
  final String name;
  final String area;
  final int durationMin;
  final String hours;
  final String imageAsset;
  final Offset mapCoord;

  const ActiveTripStop({
    required this.id,
    required this.name,
    required this.area,
    required this.durationMin,
    required this.hours,
    required this.imageAsset,
    required this.mapCoord,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'area': area,
        'duration_min': durationMin,
        'hours': hours,
        'image_asset': imageAsset,
        'map_dx': mapCoord.dx,
        'map_dy': mapCoord.dy,
      };

  factory ActiveTripStop.fromJson(Map<String, dynamic> json) {
    return ActiveTripStop(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      area: (json['area'] as String?) ?? '',
      durationMin: (json['duration_min'] as num?)?.toInt() ?? 90,
      hours: (json['hours'] as String?) ?? '08:00 - 17:00',
      imageAsset: (json['image_asset'] as String?) ?? '',
      mapCoord: Offset(
        (json['map_dx'] as num?)?.toDouble() ?? 185.0,
        (json['map_dy'] as num?)?.toDouble() ?? 236.0,
      ),
    );
  }
}

class ActiveTripDayPlan {
  final int day;
  final String theme;
  final double distKm;
  final int transitMin;
  final List<ActiveTripStop> stops;

  const ActiveTripDayPlan({
    required this.day,
    required this.theme,
    required this.distKm,
    required this.transitMin,
    required this.stops,
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'theme': theme,
        'dist_km': distKm,
        'transit_min': transitMin,
        'stops': stops.map((s) => s.toJson()).toList(),
      };

  factory ActiveTripDayPlan.fromJson(Map<String, dynamic> json) {
    final rawStops = json['stops'];
    final stops = rawStops is List
        ? rawStops
            .whereType<Map<String, dynamic>>()
            .map(ActiveTripStop.fromJson)
            .toList()
        : <ActiveTripStop>[];
    return ActiveTripDayPlan(
      day: (json['day'] as num?)?.toInt() ?? 1,
      theme: (json['theme'] as String?) ?? 'City Highlights',
      distKm: (json['dist_km'] as num?)?.toDouble() ?? 0.0,
      transitMin: (json['transit_min'] as num?)?.toInt() ?? 0,
      stops: stops,
    );
  }
}

class EditMultiDayTripResult {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan> dayPlans;

  const EditMultiDayTripResult({
    required this.draft,
    required this.dayPlans,
  });
}
