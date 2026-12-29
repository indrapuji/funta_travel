import 'package:material_ui/material_ui.dart';

import '../data/plan_first_trip_data.dart';

/// Pure preset lookup and date/time formatting helpers
/// extracted from `PlanFirstTripScreen`.
class PlanFirstTripService {
  const PlanFirstTripService._();

  static CityPreset? matchCityPreset(String rawCity) {
    final q = rawCity.trim().toLowerCase();
    if (q.isEmpty) return null;
    for (final p in kCityPresets) {
      if (p.city.toLowerCase() == q) return p;
    }
    for (final p in kCityPresets) {
      if (q.contains(p.shortName.toLowerCase()) ||
          p.city.toLowerCase().contains(q)) {
        return p;
      }
    }
    return null;
  }

  static CityPreset getActivePreset(String cityVal) {
    return matchCityPreset(cityVal) ?? kCityPresets.first;
  }

  static String getDefaultTripName(String cityVal, TripMode targetMode) {
    final short = cityVal.trim().split(',').first.trim();
    final safeShort = short.isEmpty ? 'Jakarta' : short;
    return targetMode == TripMode.single
        ? '$safeShort Day Trip'
        : '$safeShort Adventure';
  }

  static bool isAnyDefaultTripName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return true;
    for (final p in kCityPresets) {
      if (trimmed == getDefaultTripName(p.city, TripMode.single) ||
          trimmed == getDefaultTripName(p.city, TripMode.multi)) {
        return true;
      }
    }
    return false;
  }

  static int toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  static TimeOfDay fromMinutes(int total) {
    final clamped = total.clamp(0, 23 * 60 + 59);
    return TimeOfDay(hour: clamped ~/ 60, minute: clamped % 60);
  }

  static String formatHours(double value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toStringAsFixed(1);
  }

  static String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
