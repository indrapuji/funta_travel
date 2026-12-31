import 'dart:math' as math;

/// Centralized formatting utilities for currency (IDR), durations, numbers,
/// hotel/place labels, and clock timestamps across Funta.
abstract final class FuntaFormatters {
  const FuntaFormatters._();

  /// Parses an IDR string like `'Rp 25.000'` or `'Free'` into an integer.
  static int parseRupiah(String? raw) {
    if (raw == null) return 0;
    final lower = raw.toLowerCase();
    if (lower.contains('free') || lower.contains('gratis')) return 0;
    final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
  }

  /// Formats an integer Rupiah amount as `'Rp 25.000'` or [freeLabel] if `<= 0`.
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

  /// Formats an integer using comma thousands separators (`1,420`).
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

  /// Returns `0h 45m`, `1h`, or `1h 30m` for stop duration steppers.
  static String formatDurationHourMin(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  /// Returns `45m`, `2h`, or `1.5h` for catalog cards.
  static String formatDurationSmart(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes / 60.0;
    if (minutes % 60 == 0) {
      return '${hours.toInt()}h';
    }
    return '${hours.toStringAsFixed(1)}h';
  }

  /// Returns `45m`, `1h 05m`, or `2h 00m` with zero-padded minutes when `>= 1h`.
  static String formatDurationPadded(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h <= 0) return '${m}m';
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  /// Returns `12 min`, `1h`, or `1h 20m` from a duration in seconds.
  static String formatSecondsShort(int totalSeconds) {
    final totalMins = math.max(1, (totalSeconds / 60).round());
    if (totalMins < 60) return '$totalMins min';
    final hours = totalMins ~/ 60;
    final mins = totalMins % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}m';
  }

  /// Extracts the primary hotel name before any comma-separated district/city suffix.
  static String shortHotelName(
    String hotel, {
    String fallback = 'Thamrin Skyline Hotel',
  }) {
    final raw = hotel.trim();
    if (raw.isEmpty) return fallback;
    final first = raw.split(',').first.trim();
    return first.isEmpty ? fallback : first;
  }

  /// Parses `HH:mm` into total minutes since midnight.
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

  /// Formats total minutes since midnight as `HH:mm`.
  static String formatTimeHHmm(int totalMin) {
    final h = (totalMin ~/ 60) % 24;
    final m = totalMin % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  /// Formats an epoch millisecond timestamp as local `HH:mm`.
  static String formatClockFromMs(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}
