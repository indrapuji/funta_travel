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
}

class EditMultiDayTripResult {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan> dayPlans;

  const EditMultiDayTripResult({
    required this.draft,
    required this.dayPlans,
  });
}
