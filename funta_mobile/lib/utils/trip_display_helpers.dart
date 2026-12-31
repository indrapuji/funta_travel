const List<String> _kShortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a Unix millisecond timestamp as e.g. `Dec 30`.
/// Returns [fallback] when [timestampMs] is non-positive.
String funtaFormatShortDate(int timestampMs, {String fallback = 'Recent'}) {
  if (timestampMs <= 0) return fallback;
  final dt = DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final month = _kShortMonths[(dt.month - 1).clamp(0, 11)];
  return '$month ${dt.day}';
}

/// Returns the default local cover asset matching a Indonesian city name.
String funtaCoverAssetForCity(String city) {
  final lower = city.toLowerCase();
  if (lower.contains('denpasar')) {
    return 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg';
  }
  if (lower.contains('surabaya')) {
    return 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg';
  }
  if (lower.contains('bandung')) {
    return 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg';
  }
  if (lower.contains('yogyakarta')) {
    return 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg';
  }
  return 'assets/images/dest_monas_jakarta_1797582601392.jpg';
}
