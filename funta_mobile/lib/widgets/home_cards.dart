import 'package:material_ui/material_ui.dart';
import '../models/destination_model.dart';
import '../theme/funta_theme.dart';
import 'funta_buttons.dart';

export '../models/destination_model.dart';

class FuntaTripCard extends StatelessWidget {
  final FuntaTripItem trip;
  final VoidCallback onViewItinerary;

  const FuntaTripCard({
    super.key,
    required this.trip,
    required this.onViewItinerary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 268,
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEECFA)),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Image.asset(
                trip.imageAsset,
                width: double.infinity,
                height: 124,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFECFF).withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 3,
                        backgroundColor: FuntaColors.primaryContainer,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Optimized',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: FuntaColors.outline,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        trip.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.only(top: 9),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFFF1EFFA)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${trip.destinationsCount} Destinations · ${trip.days} Days',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FuntaPillButton(
                        label: 'View Itinerary',
                        onTap: onViewItinerary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        fontSize: 11.5,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FuntaDestinationCard extends StatelessWidget {
  final FuntaDestinationItem destination;
  final VoidCallback onTap;

  const FuntaDestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 212,
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEEECFA)),
          boxShadow: [
            BoxShadow(
              color: FuntaColors.onSurface.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (destination.imageAsset != null)
                  Image.asset(
                    destination.imageAsset!,
                    width: double.infinity,
                    height: 124,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _DestinationFallbackCover(
                        categories: destination.categories),
                  )
                else
                  _DestinationFallbackCover(categories: destination.categories),
                if (destination.rating != null)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: FuntaColors.tertiaryFixedDim,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            destination.rating!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    destination.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: FuntaColors.outline,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        destination.duration,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '·',
                          style: TextStyle(color: FuntaColors.outline),
                        ),
                      ),
                      const Icon(
                        Icons.near_me_outlined,
                        size: 13,
                        color: FuntaColors.outline,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          destination.distance,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationFallbackCover extends StatelessWidget {
  final List<String> categories;

  const _DestinationFallbackCover({required this.categories});

  @override
  Widget build(BuildContext context) {
    final primaryCategory =
        categories.isNotEmpty ? categories.first : 'Culture';
    IconData icon = Icons.account_balance_rounded;
    List<Color> colors = const [Color(0xFFF2EFFF), Color(0xFFE6E0FF)];

    if (categories.contains('Entertainment')) {
      icon = Icons.attractions_rounded;
      colors = const [Color(0xFFFEEFF5), Color(0xFFFCDCE9)];
    } else if (categories.contains('Family')) {
      icon = Icons.family_restroom_rounded;
      colors = const [Color(0xFFE5F4FF), Color(0xFFD9E4FF)];
    } else if (categories.contains('Wellness')) {
      icon = Icons.spa_rounded;
      colors = const [Color(0xFFE6FAF5), Color(0xFFD2F2EA)];
    } else if (categories.contains('Nightlife')) {
      icon = Icons.nightlife_rounded;
      colors = const [Color(0xFFEDE9FE), Color(0xFFDDD6FE)];
    } else if (categories.contains('Food')) {
      icon = Icons.restaurant_rounded;
      colors = const [Color(0xFFFFF4E5), Color(0xFFFFE5CC)];
    } else if (categories.contains('Shopping')) {
      icon = Icons.shopping_bag_rounded;
      colors = const [Color(0xFFEDF2FF), Color(0xFFDDE6FF)];
    } else if (categories.contains('Nature')) {
      icon = Icons.park_rounded;
      colors = const [Color(0xFFEAF6F0), Color(0xFFD8F3E3)];
    }

    return Container(
      width: double.infinity,
      height: 124,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34, color: FuntaColors.primaryContainer),
          const SizedBox(height: 6),
          Text(
            primaryCategory.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class FuntaSmartTipCard extends StatelessWidget {
  final VoidCallback onLearnMore;

  const FuntaSmartTipCard({super.key, required this.onLearnMore});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE6E2FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              size: 21,
              color: FuntaColors.primaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart Travel Tip',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Visit nearby destinations together to reduce travel time and avoid unnecessary backtracking.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'Save time. Explore more.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onLearnMore,
                      child: const Text(
                        'Learn More',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
