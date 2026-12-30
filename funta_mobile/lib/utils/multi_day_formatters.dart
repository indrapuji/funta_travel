import 'package:material_ui/material_ui.dart';

import '../theme/funta_theme.dart';
import 'funta_formatters.dart';
import 'funta_transport.dart';

export 'funta_transport.dart' show FuntaTransportKey;

const List<Color> kMultiDayColors = [
  FuntaColors.primary,
  FuntaColors.tertiaryContainer,
  Color(0xFF0D9488),
];

FuntaTransportKey resolveMultiDayTransportKey(String rawTransport) =>
    resolveFuntaTransportKey(rawTransport);

abstract final class MultiDayFormatters {
  const MultiDayFormatters._();

  /// Returns `45m`, `1h 00m`, or `1h 30m`.
  static String formatDurationLong(int min) =>
      FuntaFormatters.formatDurationLong(min);

  /// Returns `45m`, `1h`, or `1h 30m`.
  static String formatDurationCompact(int min) =>
      FuntaFormatters.formatDurationCompact(min);

  /// Returns `0h 45m`, `1h`, or `1h 30m` (used in stop duration steppers).
  static String formatDurationHourMin(int min) =>
      FuntaFormatters.formatDurationHourMin(min);

  static int parseTimeMinutes(String hhmm, {int fallbackMin = 8 * 60}) =>
      FuntaFormatters.parseTimeMinutes(hhmm, fallbackMin: fallbackMin);

  static String formatTimeHHmm(int totalMin) =>
      FuntaFormatters.formatTimeHHmm(totalMin);

  static String computeReturnTime(
    String departureTime,
    int transitMin,
    int visitMin,
    int dayIdx,
  ) {
    final parts = departureTime.split(':');
    if (parts.length == 2) {
      final startH = int.tryParse(parts[0]);
      final startM = int.tryParse(parts[1]);
      if (startH != null && startM != null) {
        final totalMin =
            (startH * 60 + startM + transitMin + visitMin + 45) % (24 * 60);
        return formatTimeHHmm(totalMin);
      }
    }
    if (dayIdx == 0) return '18:30';
    if (dayIdx == 1) return '19:50';
    return '20:15';
  }

  static int parseRupiah(String? raw) => FuntaFormatters.parseRupiah(raw);

  static String formatRupiah(int amount, {String freeLabel = 'Free'}) =>
      FuntaFormatters.formatRupiah(amount, freeLabel: freeLabel);

  static String formatWithCommas(int value) =>
      FuntaFormatters.formatWithCommas(value);

  static String shortCityName(String city, {String fallback = 'Jakarta'}) {
    final first = city.split(',').first.trim();
    return first.isNotEmpty ? first : fallback;
  }

  static String shortHotelName(
    String hotel, {
    String fallback = 'Thamrin Skyline Hotel',
  }) {
    final raw = hotel.trim();
    if (raw.isEmpty) return fallback;
    final first = raw.split(',').first.trim();
    return first.isEmpty ? fallback : first;
  }

  static String hotelArea(String hotel, String fallbackCity) {
    final parts = hotel.split(',');
    if (parts.length > 1) {
      final area = parts.sublist(1).join(',').trim();
      if (area.isNotEmpty) return area;
    }
    return fallbackCity;
  }
}
