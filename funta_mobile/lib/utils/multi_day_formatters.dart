import 'package:material_ui/material_ui.dart';

import '../theme/funta_theme.dart';

/// Canonical 4 transport modes supported across the Multi-Day trip flow.
enum FuntaTransportKey {
  driving,
  transit,
  cycling,
  walking,
}

const List<Color> kMultiDayColors = [
  FuntaColors.primary,
  FuntaColors.tertiaryContainer,
  Color(0xFF0D9488),
];

FuntaTransportKey resolveMultiDayTransportKey(String rawTransport) {
  final m = rawTransport.trim().toLowerCase();
  if (m.contains('walk') || m.contains('foot') || m.contains('jalan')) {
    return FuntaTransportKey.walking;
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return FuntaTransportKey.cycling;
  }
  if (m.contains('driv') ||
      m.contains('car') ||
      m.contains('mobil') ||
      m.contains('private') ||
      m.contains('rental') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek')) {
    return FuntaTransportKey.driving;
  }
  return FuntaTransportKey.transit;
}

abstract final class MultiDayFormatters {
  const MultiDayFormatters._();

  /// Returns `45m`, `1h 00m`, or `1h 30m`.
  static String formatDurationLong(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    if (h == 0) return '${m}m';
    return m > 0 ? '${h}h ${m}m' : '${h}h 00m';
  }

  /// Returns `45m`, `1h`, or `1h 30m`.
  static String formatDurationCompact(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    if (h == 0) return '${m}m';
    return m > 0 ? '${h}h ${m}m' : '${h}h';
  }

  /// Returns `0h 45m`, `1h`, or `1h 30m` (used in stop duration steppers).
  static String formatDurationHourMin(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  static int parseTimeMinutes(String hhmm, {int fallbackMin = 8 * 60}) {
    final parts = hhmm.trim().split(':');
    if (parts.length != 2) return fallbackMin;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return fallbackMin;
    }
    return h * 60 + m;
  }

  static String formatTimeHHmm(int totalMin) {
    final h = (totalMin ~/ 60) % 24;
    final m = totalMin % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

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

  static int parseRupiah(String? raw) {
    if (raw == null || raw.toLowerCase().contains('free')) return 0;
    final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
  }

  static String formatRupiah(int amount, {String freeLabel = 'Free'}) {
    if (amount <= 0) return freeLabel;
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp $buffer';
  }

  static String formatWithCommas(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(s[i]);
    }
    return buf.toString();
  }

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
