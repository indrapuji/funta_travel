import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/destination_model.dart';

const List<String> funtaReviewTags = [
  'Great View',
  'Family Friendly',
  'Photo Spot',
  'Easy Access',
];

class FuntaDestinationReview {
  final String id;
  final String author;
  final String initials;
  final Color avatarBg;
  final Color avatarText;
  final String visitedLabel;
  final int rating;
  final String comment;
  final List<String> tags;
  final List<String> photoAssets;
  final int helpfulCount;
  final bool isUserSubmitted;

  const FuntaDestinationReview({
    required this.id,
    required this.author,
    required this.initials,
    required this.avatarBg,
    required this.avatarText,
    required this.visitedLabel,
    required this.rating,
    required this.comment,
    required this.tags,
    this.photoAssets = const [],
    required this.helpfulCount,
    this.isUserSubmitted = false,
  });
}

class FuntaBestTimeInfo {
  final String window;
  final String tip;

  const FuntaBestTimeInfo({
    required this.window,
    required this.tip,
  });
}

class FuntaReviewSummary {
  final double averageRating;
  final int totalReviews;
  final int totalPhotos;
  final Map<int, int> distribution;
  final List<String> photos;
  final List<FuntaDestinationReview> reviews;

  const FuntaReviewSummary({
    required this.averageRating,
    required this.totalReviews,
    required this.totalPhotos,
    required this.distribution,
    required this.photos,
    required this.reviews,
  });
}

class FuntaNearbyPlace {
  final FuntaDestinationItem destination;
  final double distanceKm;
  final String distanceLabel;
  final String travelLabel;
  final IconData icon;

  const FuntaNearbyPlace({
    required this.destination,
    required this.distanceKm,
    required this.distanceLabel,
    required this.travelLabel,
    required this.icon,
  });
}

/// Shared in-memory store so reviews and helpful votes stay in sync between
/// DestinationDetailsScreen and DestinationReviewsScreen during a session.
class FuntaReviewStore {
  FuntaReviewStore._();

  static final Map<String, List<FuntaDestinationReview>> _userReviews = {};
  static final Map<String, List<FuntaDestinationReview>> _apiReviews = {};
  static final Set<String> _helpfulVotes = {};

  static const List<({Color bg, Color text})> _avatarPalette = [
    (bg: Color(0xFFE6E4FF), text: Color(0xFF4F44EB)),
    (bg: Color(0xFFFFEAD2), text: Color(0xFFA85C00)),
    (bg: Color(0xFFE0F5EA), text: Color(0xFF1A6B43)),
    (bg: Color(0xFFFDE7EE), text: Color(0xFFA61B4D)),
  ];

  static List<FuntaDestinationReview> userReviewsFor(String destinationId) {
    return List.unmodifiable(_userReviews[destinationId] ?? const []);
  }

  static void mergeApiReviews(
    String destinationId,
    List<Map<String, dynamic>> rawReviews,
  ) {
    final parsed = <FuntaDestinationReview>[];
    for (int i = 0; i < rawReviews.length; i++) {
      final raw = rawReviews[i];
      final id = (raw['id'] as String?) ?? '';
      if (id.isEmpty) continue;
      final colors = _avatarPalette[i % _avatarPalette.length];
      final tags = raw['tags'] is List
          ? (raw['tags'] as List).whereType<String>().toList()
          : const <String>[];
      parsed.add(
        FuntaDestinationReview(
          id: id,
          author: (raw['author'] as String?) ?? 'Funta Explorer',
          initials: (raw['initials'] as String?) ?? 'FE',
          avatarBg: colors.bg,
          avatarText: colors.text,
          visitedLabel: (raw['visited_label'] as String?) ?? 'Visited recently',
          rating: ((raw['rating'] as num?)?.toInt() ?? 5).clamp(1, 5),
          comment: (raw['comment'] as String?) ?? '',
          tags: tags,
          helpfulCount: (raw['helpful_count'] as num?)?.toInt() ?? 0,
          isUserSubmitted: raw['is_user_submitted'] == true,
        ),
      );
    }
    _apiReviews[destinationId] = parsed;
  }

  static void addReview(String destinationId, FuntaDestinationReview review) {
    final list = _userReviews.putIfAbsent(destinationId, () => []);
    list.insert(0, review);
  }

  static bool isHelpful(String reviewId) => _helpfulVotes.contains(reviewId);

  static bool toggleHelpful(String reviewId) {
    if (_helpfulVotes.contains(reviewId)) {
      _helpfulVotes.remove(reviewId);
      return false;
    }
    _helpfulVotes.add(reviewId);
    return true;
  }

  static String formatCompactCount(int count) {
    if (count >= 1000) {
      final rounded = (count / 100).floor() / 10.0;
      return '${rounded.toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  static String formatCommaNumber(int count) {
    final digits = count.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final rev = digits.length - i;
      buffer.write(digits[i]);
      if (rev > 1 && rev % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  static FuntaBestTimeInfo bestTimeFor(FuntaDestinationItem destination) {
    if (destination.id == 'dest_jkt_01') {
      return const FuntaBestTimeInfo(
        window: '07:00 – 09:30 AM',
        tip:
            'Arrive early for cooler air, shorter observation deck queues, and clear skyline views. Closed on Mondays for maintenance.',
      );
    }
    if (destination.categories.contains('Nightlife')) {
      return const FuntaBestTimeInfo(
        window: '05:30 – 08:30 PM',
        tip:
            'Golden hour brings soft light and cooler breezes before the evening crowd peaks. Ideal for relaxed walks and dinner nearby.',
      );
    }
    if (destination.categories.contains('Food')) {
      return const FuntaBestTimeInfo(
        window: '11:00 AM – 01:00 PM',
        tip:
            'Visit just before peak meal hours for fresher dishes and shorter waiting lines at the most popular stalls.',
      );
    }
    if (destination.categories.contains('Shopping')) {
      return const FuntaBestTimeInfo(
        window: '10:00 AM – 12:30 PM',
        tip:
            'Weekday mornings offer quieter aisles and easier parking before afternoon foot traffic picks up.',
      );
    }
    if (destination.categories.contains('Nature') ||
        destination.mapTheme == FuntaMapTheme.coastal) {
      return const FuntaBestTimeInfo(
        window: '06:30 – 09:00 AM',
        tip:
            'Early mornings give softer light, cooler temperatures, and quieter trails or waterfront viewpoints for photos.',
      );
    }
    return const FuntaBestTimeInfo(
      window: '08:00 – 10:30 AM',
      tip:
          'Morning visits let you explore comfortably with shorter lines, softer lighting, and plenty of time for nearby stops.',
    );
  }

  static Map<int, int> _distributionFor(double rating, int total) {
    if (rating >= 4.8) {
      final c5 = (total * 0.81).round();
      final c4 = (total * 0.14).round();
      final c3 = (total * 0.03).round();
      final c2 = (total * 0.01).round();
      return {5: c5, 4: c4, 3: c3, 2: c2, 1: math.max(1, total - c5 - c4 - c3 - c2)};
    }
    if (rating >= 4.6) {
      final c5 = (total * 0.72).round();
      final c4 = (total * 0.20).round();
      final c3 = (total * 0.05).round();
      final c2 = (total * 0.02).round();
      return {5: c5, 4: c4, 3: c3, 2: c2, 1: math.max(1, total - c5 - c4 - c3 - c2)};
    }
    final c5 = (total * 0.60).round();
    final c4 = (total * 0.26).round();
    final c3 = (total * 0.09).round();
    final c2 = (total * 0.03).round();
    return {5: c5, 4: c4, 3: c3, 2: c2, 1: math.max(1, total - c5 - c4 - c3 - c2)};
  }

  static FuntaReviewSummary buildSummary(FuntaDestinationItem destination) {
    final shortName = destination.title.split('(').first.trim();
    final mainAsset = destination.imageAsset ?? '';
    final gallery = mainAsset.isNotEmpty
        ? <String>[mainAsset, mainAsset, mainAsset, mainAsset]
        : const <String>[];

    final int baseCount;
    final int basePhotoCount;
    final List<FuntaDestinationReview> seededReviews;

    if (destination.id == 'dest_jkt_01') {
      baseCount = 1248;
      basePhotoCount = 28;
      seededReviews = [
        FuntaDestinationReview(
          id: 'rev_jkt_01_1',
          author: 'Alya Rahma',
          initials: 'AR',
          avatarBg: const Color(0xFFE6E4FF),
          avatarText: const Color(0xFF4F44EB),
          visitedLabel: 'Visited Dec 2026',
          rating: 5,
          comment:
              'Arrived at 08:30 AM before the queues built up. The observation deck view over Central Jakarta is unbeatable, and the museum downstairs is super informative.',
          tags: const ['Great View', 'Photo Spot'],
          photoAssets: mainAsset.isNotEmpty ? [mainAsset] : const [],
          helpfulCount: 24,
        ),
        const FuntaDestinationReview(
          id: 'rev_jkt_01_2',
          author: 'Bima Pratama',
          initials: 'BP',
          avatarBg: Color(0xFFFFEAD2),
          avatarText: Color(0xFFA85C00),
          visitedLabel: 'Visited Nov 2026',
          rating: 4,
          comment:
              'Great park for a morning walk with family. Bring water and sunscreen if you plan to explore Merdeka Square around midday.',
          tags: ['Family Friendly'],
          helpfulCount: 11,
        ),
        FuntaDestinationReview(
          id: 'rev_jkt_01_3',
          author: 'Raka Wijaya',
          initials: 'RW',
          avatarBg: const Color(0xFFE0F5EA),
          avatarText: const Color(0xFF1A6B43),
          visitedLabel: 'Visited Nov 2026',
          rating: 5,
          comment:
              'Clean pathways, easy access from TransJakarta, and amazing skyline angles right after sunrise.',
          tags: const ['Easy Access', 'Great View'],
          photoAssets: mainAsset.isNotEmpty ? [mainAsset] : const [],
          helpfulCount: 9,
        ),
        const FuntaDestinationReview(
          id: 'rev_jkt_01_4',
          author: 'Nadia Putri',
          initials: 'NP',
          avatarBg: Color(0xFFFDE6F0),
          avatarText: Color(0xFF9D2D5E),
          visitedLabel: 'Visited Oct 2026',
          rating: 5,
          comment:
              'One of the easiest landmarks to pair with National Museum and Istiqlal Mosque in a single morning itinerary.',
          tags: ['Photo Spot', 'Easy Access'],
          helpfulCount: 7,
        ),
      ];
    } else {
      final seed =
          destination.id.codeUnits.fold<int>(0, (sum, ch) => sum + ch);
      final cityName = destination.location.split(',').first.trim();
      baseCount = 320 + (seed % 780);
      basePhotoCount = 14 + (seed % 20);
      seededReviews = [
        FuntaDestinationReview(
          id: 'rev_${destination.id}_1',
          author: 'Alya Rahma',
          initials: 'AR',
          avatarBg: const Color(0xFFE6E4FF),
          avatarText: const Color(0xFF4F44EB),
          visitedLabel: 'Visited Dec 2026',
          rating: 5,
          comment:
              'Visited $shortName early in the morning and loved the atmosphere. Easy to fit into a relaxed $cityName day trip with plenty of photo spots.',
          tags: const ['Great View', 'Photo Spot'],
          photoAssets: mainAsset.isNotEmpty ? [mainAsset] : const [],
          helpfulCount: 12 + (seed % 14),
        ),
        FuntaDestinationReview(
          id: 'rev_${destination.id}_2',
          author: 'Bima Pratama',
          initials: 'BP',
          avatarBg: const Color(0xFFFFEAD2),
          avatarText: const Color(0xFFA85C00),
          visitedLabel: 'Visited Nov 2026',
          rating: 4,
          comment:
              'Very enjoyable stop for families and first-time visitors to $cityName. Bring comfortable shoes and plan around ${destination.duration} here.',
          tags: const ['Family Friendly'],
          helpfulCount: 6 + (seed % 9),
        ),
        FuntaDestinationReview(
          id: 'rev_${destination.id}_3',
          author: 'Nadia Putri',
          initials: 'NP',
          avatarBg: const Color(0xFFE0F5EA),
          avatarText: const Color(0xFF1A6B43),
          visitedLabel: 'Visited Oct 2026',
          rating: 5,
          comment:
              'Smooth entry and well-maintained grounds around $shortName. Worth pairing with nearby spots in the same area.',
          tags: const ['Easy Access', 'Photo Spot'],
          photoAssets: mainAsset.isNotEmpty ? [mainAsset] : const [],
          helpfulCount: 4 + (seed % 7),
        ),
      ];
    }

    final userRevs = userReviewsFor(destination.id);
    final apiRevs = _apiReviews[destination.id] ?? const [];
    final seenIds = <String>{};
    final combinedDynamic = <FuntaDestinationReview>[];
    for (final rev in [...userRevs, ...apiRevs]) {
      if (seenIds.add(rev.id)) combinedDynamic.add(rev);
    }
    final dedupedSeeded =
        seededReviews.where((rev) => seenIds.add(rev.id)).toList();

    final baseRating = double.tryParse(destination.rating ?? '4.8') ?? 4.8;
    final distribution = Map<int, int>.from(_distributionFor(baseRating, baseCount));
    final userPhotos = <String>[];
    for (final rev in combinedDynamic) {
      final star = rev.rating.clamp(1, 5);
      distribution[star] = (distribution[star] ?? 0) + 1;
      userPhotos.addAll(rev.photoAssets);
    }

    final totalReviews = baseCount + combinedDynamic.length;
    final weightedSum = combinedDynamic.isEmpty
        ? baseRating * baseCount
        : baseRating * baseCount +
            combinedDynamic.fold<double>(0, (sum, r) => sum + r.rating);
    final avgRating = ((weightedSum / math.max(1, totalReviews)) * 10).round() / 10.0;

    return FuntaReviewSummary(
      averageRating: avgRating,
      totalReviews: totalReviews,
      totalPhotos: basePhotoCount + userPhotos.length,
      distribution: distribution,
      photos: [...userPhotos, ...gallery],
      reviews: [...combinedDynamic, ...dedupedSeeded],
    );
  }

  static List<FuntaNearbyPlace> buildNearbyPlaces(
    FuntaDestinationItem target,
    List<FuntaDestinationItem> candidates, {
    int limit = 4,
  }) {
    final filtered = candidates.where((d) => d.id != target.id).toList();
    final ranked = filtered.map((dest) {
      final distKm = (target.latitude != null &&
              target.longitude != null &&
              dest.latitude != null &&
              dest.longitude != null)
          ? _haversineKm(
              target.latitude!,
              target.longitude!,
              dest.latitude!,
              dest.longitude!,
            )
          : 1.4;
      return (dest: dest, distKm: distKm);
    }).toList()
      ..sort((a, b) => a.distKm.compareTo(b.distKm));

    return ranked.take(limit).map((entry) {
      final km = entry.distKm;
      final dest = entry.dest;
      final distLabel = km < 1.0
          ? '${math.max(150, ((km * 1000) / 50).round() * 50)} m'
          : '${km.toStringAsFixed(1)} km';
      final catLabel = dest.categories.isNotEmpty ? dest.categories.first : 'Place';
      final travelLabel = km < 1.1
          ? '${math.max(3, (km * 12).round())} min walk · $catLabel'
          : '${math.max(5, (km * 4).round())} min drive · $catLabel';

      return FuntaNearbyPlace(
        destination: dest,
        distanceKm: km,
        distanceLabel: distLabel,
        travelLabel: travelLabel,
        icon: _nearbyIcon(dest.categories),
      );
    }).toList();
  }

  static IconData _nearbyIcon(List<String> categories) {
    if (categories.contains('Nature')) return Icons.park_outlined;
    if (categories.contains('Food')) return Icons.restaurant_outlined;
    if (categories.contains('Shopping')) return Icons.shopping_bag_outlined;
    if (categories.contains('Entertainment')) return Icons.attractions_outlined;
    if (categories.contains('Family')) return Icons.family_restroom_outlined;
    if (categories.contains('Wellness')) return Icons.spa_outlined;
    if (categories.contains('Nightlife')) return Icons.nightlife_outlined;
    return Icons.account_balance_outlined;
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

  static double _toRad(double deg) => deg * (math.pi / 180.0);
}
