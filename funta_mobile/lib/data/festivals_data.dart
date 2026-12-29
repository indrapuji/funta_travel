import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class FuntaFestivalItem {
  final String id;
  final String title;
  final String city;
  final String venue;

  /// ISO date (YYYY-MM-DD) used for ascending chronological sorting.
  final String startDate;
  final String dateLabel;
  final String summary;
  final String imageAsset;
  final String destinationId;
  final bool isFeatured;

  const FuntaFestivalItem({
    required this.id,
    required this.title,
    required this.city,
    required this.venue,
    required this.startDate,
    required this.dateLabel,
    required this.summary,
    required this.imageAsset,
    required this.destinationId,
    this.isFeatured = false,
  });

  factory FuntaFestivalItem.fromJson(Map<String, dynamic> json) {
    return FuntaFestivalItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      venue: (json['venue'] as String?) ?? '',
      startDate: (json['start_date'] as String?) ?? '',
      dateLabel: (json['date_label'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      imageAsset: (json['image_asset'] as String?) ?? '',
      destinationId: (json['destination_id'] as String?) ?? '',
      isFeatured: json['is_featured'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'city': city,
        'venue': venue,
        'start_date': startDate,
        'date_label': dateLabel,
        'summary': summary,
        'image_asset': imageAsset,
        'destination_id': destinationId,
        'is_featured': isFeatured,
      };
}

const List<String> _defaultCityFilters = [
  'All',
  'Jakarta',
  'Yogyakarta',
  'Bandung',
  'Surabaya',
  'Denpasar',
];

List<String> _loadedCityFilters = _defaultCityFilters;
List<FuntaFestivalItem> _loadedFestivals = const [];
bool _festivalsAssetPreloaded = false;

/// City filter chips backed by `assets/mock/festivals_db.json`.
List<String> get funtaFestivalCityFilters =>
    List.unmodifiable(_loadedCityFilters);

/// All festivals sorted chronologically ascending by [FuntaFestivalItem.startDate].
/// Populated from `assets/mock/festivals_db.json` via [preloadFuntaFestivalsFromAsset].
List<FuntaFestivalItem> get funtaFestivals2026 =>
    List.unmodifiable(_loadedFestivals);

/// Loads festival entries and city filter labels from `assets/mock/festivals_db.json`.
/// Safe to call multiple times; skips reloading once populated.
Future<void> preloadFuntaFestivalsFromAsset({
  String assetPath = 'assets/mock/festivals_db.json',
}) async {
  if (_festivalsAssetPreloaded) return;
  try {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      final rawFilters = decoded['city_filters'];
      if (rawFilters is List) {
        final parsedFilters = rawFilters
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (parsedFilters.isNotEmpty) {
          _loadedCityFilters = parsedFilters;
        }
      }
      final rawFestivals = decoded['festivals'];
      if (rawFestivals is List) {
        final parsed = rawFestivals
            .whereType<Map<String, dynamic>>()
            .map(FuntaFestivalItem.fromJson)
            .toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));
        _loadedFestivals = parsed;
      }
    }
    _festivalsAssetPreloaded = true;
  } catch (_) {
    // Keep default city filters and empty festival list on asset load failure.
  }
}
