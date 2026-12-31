import 'package:material_ui/material_ui.dart';
import '../models/destination_model.dart';
import '../theme/funta_theme.dart';
import 'funta_smart_image.dart';

Widget _buildCategoryFallback(List<String> categories,
    {required double height, required double iconSize}) {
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
    height: height,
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
        Icon(icon, size: iconSize, color: FuntaColors.primaryContainer),
        const SizedBox(height: 6),
        Text(
          (categories.isNotEmpty ? categories.first : 'Culture').toUpperCase(),
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: FuntaColors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class FuntaExploreTrendingCard extends StatelessWidget {
  final FuntaDestinationItem destination;
  final bool isAddedToTrip;
  final String? travelTimeLabel;
  final VoidCallback onToggleAddToTrip;
  final VoidCallback onTap;

  const FuntaExploreTrendingCard({
    super.key,
    required this.destination,
    required this.isAddedToTrip,
    this.travelTimeLabel,
    required this.onToggleAddToTrip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryCategory = destination.categories.isNotEmpty
        ? destination.categories.first
        : 'Culture';

    return Material(
      color: FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: FuntaColors.surfaceContainerSoft),
            boxShadow: [
              BoxShadow(
                color: FuntaColors.onSurface.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(21)),
                child: Stack(
                  children: [
                    if (destination.imageAsset != null)
                      FuntaSmartImage(
                        destination.imageAsset!,
                        width: double.infinity,
                        height: 184,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildCategoryFallback(
                          destination.categories,
                          height: 184,
                          iconSize: 46,
                        ),
                      )
                    else
                      _buildCategoryFallback(
                        destination.categories,
                        height: 184,
                        iconSize: 46,
                      ),
                    if (destination.rating != null)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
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
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              FuntaColors.surfaceContainer.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          primaryCategory,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF311ED2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            destination.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: FuntaColors.primaryContainer,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  travelTimeLabel != null
                                      ? '${destination.location} · ${destination.duration} · ${destination.distance} · $travelTimeLabel'
                                      : '${destination.location} · ${destination.duration} · ${destination.distance}',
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
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: onToggleAddToTrip,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 9),
                        decoration: BoxDecoration(
                          color: isAddedToTrip
                              ? FuntaColors.surfaceContainer
                              : FuntaColors.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                          border: isAddedToTrip
                              ? Border.all(
                                  color: FuntaColors.primaryContainer
                                      .withValues(alpha: 0.35))
                              : null,
                          boxShadow: isAddedToTrip
                              ? null
                              : [
                                  BoxShadow(
                                    color: FuntaColors.primaryContainer
                                        .withValues(alpha: 0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isAddedToTrip
                                  ? Icons.check_rounded
                                  : Icons.add_rounded,
                              size: 15,
                              color: isAddedToTrip
                                  ? FuntaColors.primaryContainer
                                  : Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isAddedToTrip ? 'Added' : 'Add',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isAddedToTrip
                                    ? FuntaColors.primaryContainer
                                    : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FuntaExploreDestinationCard extends StatelessWidget {
  final FuntaDestinationItem destination;
  final bool isFavorite;
  final bool isAddedToTrip;
  final String? travelTimeLabel;
  final VoidCallback onToggleFavorite;
  final VoidCallback onToggleAddToTrip;
  final VoidCallback onTap;

  const FuntaExploreDestinationCard({
    super.key,
    required this.destination,
    required this.isFavorite,
    required this.isAddedToTrip,
    this.travelTimeLabel,
    required this.onToggleFavorite,
    required this.onToggleAddToTrip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryCategory = destination.categories.isNotEmpty
        ? destination.categories.first
        : 'Culture';

    return Material(
      color: FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: FuntaColors.surfaceContainerSoft),
            boxShadow: [
              BoxShadow(
                color: FuntaColors.onSurface.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(17)),
                child: Stack(
                  children: [
                    if (destination.imageAsset != null)
                      FuntaSmartImage(
                        destination.imageAsset!,
                        width: double.infinity,
                        height: 122,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildCategoryFallback(
                          destination.categories,
                          height: 122,
                          iconSize: 32,
                        ),
                      )
                    else
                      _buildCategoryFallback(
                        destination.categories,
                        height: 122,
                        iconSize: 32,
                      ),
                    if (destination.rating != null)
                      Positioned(
                        top: 8,
                        left: 8,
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
                                size: 12,
                                color: FuntaColors.tertiaryFixedDim,
                              ),
                              const SizedBox(width: 2.5),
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
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.95),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onToggleFavorite,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 16,
                              color: isFavorite
                                  ? const Color(0xFFE5484D)
                                  : FuntaColors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          primaryCategory,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        destination.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${destination.duration} · ${travelTimeLabel ?? destination.distance}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: onToggleAddToTrip,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: double.infinity,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isAddedToTrip
                                ? FuntaColors.primaryContainer
                                : FuntaColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isAddedToTrip
                                  ? FuntaColors.primaryContainer
                                  : const Color(0xFFE7E4F8),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isAddedToTrip
                                    ? Icons.check_rounded
                                    : Icons.add_rounded,
                                size: 14,
                                color: isAddedToTrip
                                    ? Colors.white
                                    : FuntaColors.onSurface,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isAddedToTrip ? 'Added' : 'Add',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isAddedToTrip
                                      ? Colors.white
                                      : FuntaColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
