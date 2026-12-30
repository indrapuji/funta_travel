import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class DestinationModel {
  final String id;
  final String name;
  final String city;
  final String district;
  final String category;
  final double latitude;
  final double longitude;
  final double rating;
  final int ticketPriceIdr;
  final int estimatedVisitMins;
  final String openHours;
  final String description;
  final String imageUrl;
  final double? distanceKm;

  const DestinationModel({
    required this.id,
    required this.name,
    required this.city,
    required this.district,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.ticketPriceIdr,
    required this.estimatedVisitMins,
    required this.openHours,
    required this.description,
    required this.imageUrl,
    this.distanceKm,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    return DestinationModel(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      district: (json['district'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Culture',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      ticketPriceIdr: (json['ticket_price_idr'] as num?)?.toInt() ?? 0,
      estimatedVisitMins:
          (json['estimated_visit_mins'] as num?)?.toInt() ?? 120,
      openHours: (json['open_hours'] as String?) ?? '08:00 - 17:00 WIB',
      description: (json['description'] as String?) ?? '',
      imageUrl: (json['image_url'] as String?) ?? '',
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'city': city,
        'district': district,
        'category': category,
        'latitude': latitude,
        'longitude': longitude,
        'rating': rating,
        'ticket_price_idr': ticketPriceIdr,
        'estimated_visit_mins': estimatedVisitMins,
        'open_hours': openHours,
        'description': description,
        'image_url': imageUrl,
        if (distanceKm != null) 'distance_km': distanceKm,
      };

  String get formattedDuration {
    if (estimatedVisitMins < 60) return '${estimatedVisitMins}m';
    final hours = estimatedVisitMins / 60.0;
    if (estimatedVisitMins % 60 == 0) return '${hours.toInt()}h';
    return '${hours.toStringAsFixed(1)}h';
  }

  String get formattedTicketPrice {
    if (ticketPriceIdr <= 0) return 'Free';
    final digits = ticketPriceIdr.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString()}';
  }

  String get formattedDistance {
    if (distanceKm != null) {
      return '${distanceKm!.toStringAsFixed(1)} km';
    }
    return '$district, $city';
  }

  FuntaDestinationItem toFuntaDestinationItem() {
    final mappedCategories = <String>[category];
    final theme =
        (category == 'Nature' || category == 'Wellness' || category == 'Family')
            ? FuntaMapTheme.park
            : FuntaMapTheme.urban;

    return FuntaDestinationItem(
      id: id,
      title: name,
      categoryLabel: category,
      location: '$city, Indonesia',
      duration: formattedDuration,
      distance: distanceKm != null
          ? '${distanceKm!.toStringAsFixed(1)} km'
          : district,
      hours: openHours.replaceAll(RegExp(r'\s+(WIB|WITA|WIT)$'), '').trim(),
      entryFee: formattedTicketPrice,
      address: '$district, $city',
      latitude: latitude,
      longitude: longitude,
      mapTheme: theme,
      about: description,
      highlights: [
        FuntaDestinationHighlight(
          label: category,
          icon: _highlightIconForCategory(category),
        ),
        FuntaDestinationHighlight(
          label: district,
          icon: Icons.location_on_outlined,
        ),
        FuntaDestinationHighlight(
          label: ticketPriceIdr == 0 ? 'Free Entry' : formattedTicketPrice,
          icon: Icons.confirmation_number_outlined,
        ),
        const FuntaDestinationHighlight(
          label: 'Photo Spot',
          icon: Icons.photo_camera_outlined,
        ),
      ],
      rating: rating.toStringAsFixed(1),
      categories: mappedCategories,
      tags: [category, district, city],
      imageAsset: imageUrl.isNotEmpty ? imageUrl : null,
    );
  }

  static IconData _highlightIconForCategory(String cat) {
    switch (cat) {
      case 'Nature':
        return Icons.park_outlined;
      case 'Culture':
        return Icons.account_balance_outlined;
      case 'Food':
        return Icons.restaurant_outlined;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      case 'Entertainment':
        return Icons.attractions_outlined;
      case 'Family':
        return Icons.family_restroom_outlined;
      case 'Wellness':
        return Icons.spa_outlined;
      case 'Nightlife':
        return Icons.nightlife_outlined;
      default:
        return Icons.place_outlined;
    }
  }
}

class DestinationPaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const DestinationPaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory DestinationPaginationMeta.fromJson(Map<String, dynamic> json) {
    return DestinationPaginationMeta(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'page': page,
        'limit': limit,
        'total_pages': totalPages,
      };
}

class PaginatedDestinationsResponse {
  final List<DestinationModel> destinations;
  final DestinationPaginationMeta meta;

  const PaginatedDestinationsResponse({
    required this.destinations,
    required this.meta,
  });
}

enum FuntaMapTheme { park, urban, coastal }

class FuntaDestinationHighlight {
  final String label;
  final IconData icon;

  const FuntaDestinationHighlight({
    required this.label,
    required this.icon,
  });

  factory FuntaDestinationHighlight.fromJson(Map<String, dynamic> json) {
    return FuntaDestinationHighlight(
      label: (json['label'] as String?) ?? '',
      icon: _iconFromKey((json['icon'] as String?) ?? ''),
    );
  }

  static IconData _iconFromKey(String key) {
    switch (key) {
      case 'visibility':
        return Icons.visibility_outlined;
      case 'museum':
        return Icons.museum_outlined;
      case 'park':
        return Icons.park_outlined;
      case 'camera':
        return Icons.photo_camera_outlined;
      case 'bike':
        return Icons.pedal_bike_outlined;
      case 'cafe':
        return Icons.local_cafe_outlined;
      case 'palette':
        return Icons.palette_outlined;
      case 'village':
        return Icons.holiday_village_outlined;
      case 'tram':
        return Icons.tram_outlined;
      case 'deck':
        return Icons.deck_outlined;
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'twilight':
        return Icons.wb_twilight_rounded;
      case 'tour':
        return Icons.tour_outlined;
      case 'mosque':
        return Icons.mosque_outlined;
      case 'water':
        return Icons.water_outlined;
      case 'account_balance':
        return Icons.account_balance_outlined;
      case 'theater':
        return Icons.theater_comedy_outlined;
      case 'landscape':
        return Icons.landscape_outlined;
      case 'surfing':
        return Icons.surfing_rounded;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'temple_hindu':
        return Icons.temple_hindu_outlined;
      case 'temple_buddhist':
        return Icons.temple_buddhist_outlined;
      case 'terrain':
        return Icons.terrain_outlined;
      case 'beach':
        return Icons.beach_access_outlined;
      case 'storefront':
        return Icons.storefront_outlined;
      case 'pool':
        return Icons.pool_outlined;
      case 'music':
        return Icons.music_note_outlined;
      default:
        return Icons.place_outlined;
    }
  }
}

class FuntaTripItem {
  final String id;
  final String title;
  final String location;
  final int destinationsCount;
  final int days;
  final String imageAsset;

  const FuntaTripItem({
    required this.id,
    required this.title,
    required this.location,
    required this.destinationsCount,
    required this.days,
    required this.imageAsset,
  });

  factory FuntaTripItem.fromJson(Map<String, dynamic> json) {
    return FuntaTripItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      location: (json['location'] as String?) ?? '',
      destinationsCount: (json['destinations_count'] as num?)?.toInt() ?? 0,
      days: (json['days'] as num?)?.toInt() ?? 1,
      imageAsset: (json['image_url'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'location': location,
        'destinations_count': destinationsCount,
        'days': days,
        'image_url': imageAsset,
      };
}

class FuntaDestinationItem {
  final String id;
  final String title;
  final String categoryLabel;
  final String location;
  final String duration;
  final String distance;
  final String hours;
  final String entryFee;
  final String address;
  final double? latitude;
  final double? longitude;
  final FuntaMapTheme mapTheme;
  final String about;
  final List<FuntaDestinationHighlight> highlights;
  final String? rating;
  final List<String> categories;
  final List<String> tags;
  final String? imageAsset;

  const FuntaDestinationItem({
    required this.id,
    required this.title,
    required this.categoryLabel,
    required this.location,
    required this.duration,
    required this.distance,
    required this.hours,
    required this.entryFee,
    required this.address,
    this.latitude,
    this.longitude,
    required this.mapTheme,
    required this.about,
    required this.highlights,
    this.rating,
    required this.categories,
    this.tags = const [],
    this.imageAsset,
  });

  factory FuntaDestinationItem.fromJson(
    Map<String, dynamic> json, {
    String fallbackLocation = 'Jakarta, Indonesia',
  }) {
    final rawTags =
        ((json['tags'] as List?) ?? const []).map((e) => e.toString()).toList();

    final categoryText = (json['category'] as String?) ?? 'Culture';
    final locationText = (json['location'] as String?) ??
        _inferLocation((json['address'] as String?) ?? '', fallbackLocation);

    final rawCategories = ((json['categories'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final resolvedCategories = rawCategories.isNotEmpty
        ? rawCategories
        : _inferFilterCategories(categoryText, rawTags);

    final visitMins = (json['estimated_visit_mins'] as num?)?.toInt() ?? 120;
    final lat = (json['latitude'] as num?)?.toDouble();
    final lng = (json['longitude'] as num?)?.toDouble();
    final explicitDistKm = (json['distance_km'] as num?)?.toDouble();
    final resolvedDistKm = explicitDistKm ??
        (lat != null && lng != null
            ? _haversineKm(-6.2015, 106.8160, lat, lng)
            : 3.5);

    final ticketPriceIdr = (json['ticket_price_idr'] as num?)?.toInt() ?? 0;
    final rawRating = (json['rating'] as num?)?.toDouble();
    final rawHours = (json['open_hours'] as String?) ?? '08:00 - 17:00';
    final normalizedHours = rawHours.replaceAll(' WIB', '').trim();

    final rawHighlights = json['highlights'];
    final List<FuntaDestinationHighlight> parsedHighlights;
    if (rawHighlights is List && rawHighlights.isNotEmpty) {
      parsedHighlights = rawHighlights
          .whereType<Map<String, dynamic>>()
          .map(FuntaDestinationHighlight.fromJson)
          .toList();
    } else {
      parsedHighlights = _highlightsFromTags(rawTags, resolvedCategories);
    }

    return FuntaDestinationItem(
      id: (json['id'] as String?) ?? '',
      title: (json['name'] as String?) ?? (json['title'] as String?) ?? '',
      categoryLabel: categoryText,
      location: locationText,
      duration: _formatDuration(visitMins),
      distance: '${resolvedDistKm.toStringAsFixed(1)} km',
      hours: normalizedHours,
      entryFee: _formatIdrPrice(ticketPriceIdr),
      address: (json['address'] as String?) ?? locationText,
      latitude: lat,
      longitude: lng,
      mapTheme: _parseMapTheme(
        json['map_theme'] as String?,
        resolvedCategories,
        rawTags,
      ),
      about: (json['description'] as String?) ?? '',
      highlights: parsedHighlights,
      rating: rawRating?.toStringAsFixed(1),
      categories: resolvedCategories,
      tags: rawTags,
      imageAsset: json['image_url'] as String?,
    );
  }

  static String _inferLocation(String address, String fallbackLocation) {
    final lower = address.toLowerCase();
    if (lower.contains('denpasar')) return 'Denpasar, Indonesia';
    if (lower.contains('surabaya')) return 'Surabaya, Indonesia';
    if (lower.contains('bandung')) return 'Bandung, Indonesia';
    if (lower.contains('yogyakarta') || lower.contains('magelang')) {
      return 'Yogyakarta, Indonesia';
    }
    if (lower.contains('jakarta')) return 'Jakarta, Indonesia';
    return fallbackLocation;
  }

  static List<String> _inferFilterCategories(
    String categoryText,
    List<String> tags,
  ) {
    final combined =
        '${categoryText.toLowerCase()} ${tags.join(' ').toLowerCase()}';
    final result = <String>{};

    if (combined.contains('kuliner') || combined.contains('food')) {
      result.add('Food');
    }
    if (combined.contains('shopping') || combined.contains('mall')) {
      result.add('Shopping');
    }
    if (combined.contains('entertainment') ||
        combined.contains('theme park') ||
        combined.contains('atraksi')) {
      result.add('Entertainment');
    }
    if (combined.contains('family') || combined.contains('keluarga')) {
      result.add('Family');
    }
    if (combined.contains('wellness') ||
        combined.contains('spa') ||
        combined.contains('relax')) {
      result.add('Wellness');
    }
    if (combined.contains('nightlife') ||
        combined.contains('night') ||
        combined.contains('sunset')) {
      result.add('Nightlife');
    }
    if (combined.contains('outdoor') ||
        combined.contains('taman') ||
        combined.contains('alam') ||
        combined.contains('pantai') ||
        combined.contains('beach') ||
        combined.contains('nature')) {
      result.add('Nature');
    }
    if (combined.contains('budaya') ||
        combined.contains('sejarah') ||
        combined.contains('religi') ||
        combined.contains('heritage') ||
        combined.contains('culture') ||
        combined.contains('arsitektur')) {
      result.add('Culture');
    }

    if (result.isEmpty) {
      result.add('Culture');
    }
    return result.toList();
  }

  static FuntaMapTheme _parseMapTheme(
    String? rawTheme,
    List<String> categories,
    List<String> tags,
  ) {
    if (rawTheme == 'park') return FuntaMapTheme.park;
    if (rawTheme == 'coastal') return FuntaMapTheme.coastal;
    if (rawTheme == 'urban') return FuntaMapTheme.urban;

    final tagText = tags.join(' ').toLowerCase();
    if (tagText.contains('pantai') || tagText.contains('beach')) {
      return FuntaMapTheme.coastal;
    }
    if (categories.contains('Nature') ||
        categories.contains('Wellness') ||
        categories.contains('Family') ||
        tagText.contains('outdoor')) {
      return FuntaMapTheme.park;
    }
    return FuntaMapTheme.urban;
  }

  static List<FuntaDestinationHighlight> _highlightsFromTags(
    List<String> tags,
    List<String> categories,
  ) {
    if (tags.isEmpty) {
      return const [
        FuntaDestinationHighlight(
          label: 'Popular Spot',
          icon: Icons.place_outlined,
        ),
        FuntaDestinationHighlight(
          label: 'Photo Spot',
          icon: Icons.photo_camera_outlined,
        ),
      ];
    }

    return tags.take(4).map((tag) {
      final lower = tag.toLowerCase();
      IconData icon = Icons.place_outlined;
      if (lower.contains('sejarah') || lower.contains('heritage')) {
        icon = Icons.museum_outlined;
      } else if (lower.contains('pantai') || lower.contains('beach')) {
        icon = Icons.beach_access_outlined;
      } else if (lower.contains('kuliner') || lower.contains('food')) {
        icon = Icons.restaurant_outlined;
      } else if (lower.contains('outdoor') || lower.contains('keluarga')) {
        icon = Icons.park_outlined;
      } else if (lower.contains('foto')) {
        icon = Icons.photo_camera_outlined;
      } else if (lower.contains('religi')) {
        icon = Icons.mosque_outlined;
      } else if (lower.contains('arsitektur') || lower.contains('budaya')) {
        icon = Icons.account_balance_outlined;
      } else if (lower.contains('gratis')) {
        icon = Icons.confirmation_number_outlined;
      } else if (categories.contains('Nature')) {
        icon = Icons.park_outlined;
      }
      return FuntaDestinationHighlight(label: tag, icon: icon);
    }).toList();
  }

  static String _formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes / 60.0;
    if (minutes % 60 == 0) {
      return '${hours.toInt()}h';
    }
    return '${hours.toStringAsFixed(1)}h';
  }

  static String _formatIdrPrice(int amount) {
    if (amount <= 0) return 'Free';
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString()}';
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double degrees) => degrees * (math.pi / 180.0);
}

class FuntaExploreCatalog {
  final List<String> categories;
  final List<String> locations;
  final List<FuntaTripItem> trips;
  final List<FuntaDestinationItem> destinations;

  const FuntaExploreCatalog({
    required this.categories,
    required this.locations,
    required this.trips,
    required this.destinations,
  });
}
