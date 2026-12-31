import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';
import '../common/funta_card.dart';
import '../funta_smart_image.dart';

/// Shared placeholder shown when a destination thumbnail or hero fails to load.
class FuntaDestinationImageFallback extends StatelessWidget {
  const FuntaDestinationImageFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: FuntaColors.surfaceContainer,
      child: const Icon(
        Icons.place_outlined,
        color: FuntaColors.primary,
      ),
    );
  }
}

/// Shared destination preview modal with full-bleed hero image, area pill,
/// rating badge, description, and three FuntaCard metric tiles.
Future<void> showDestinationPreviewModal({
  required BuildContext context,
  required String name,
  required String address,
  required String area,
  required String imageAsset,
  required double rating,
  required String description,
  required String feeLabel,
  required String hoursLabel,
  required String visitLabel,
  bool tabularFigures = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.6),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 448),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: FuntaColors.shadowInk.withValues(alpha: 0.14),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 176,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        FuntaSmartImage(
                          imageAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const FuntaDestinationImageFallback(),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Material(
                            color: FuntaColors.surfaceContainerLowest
                                .withValues(alpha: 0.9),
                            shape: const CircleBorder(),
                            elevation: 2,
                            child: InkWell(
                              onTap: () => Navigator.of(sheetContext).pop(),
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 36,
                                height: 36,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: FuntaColors.inverseSurface
                                  .withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              area,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.inverseOnSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      height: 1.33,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    address,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: FuntaColors.tertiaryFixed
                                    .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: FuntaColors.onTertiaryFixed,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    rating.toStringAsFixed(1),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onTertiaryFixed,
                                      fontFeatures: tabularFigures
                                          ? const [FontFeature.tabularFigures()]
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _PreviewMetricTile(
                                label: 'Entry Fee',
                                value: feeLabel,
                                valueColor: FuntaColors.primary,
                                tabularFigures: tabularFigures,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PreviewMetricTile(
                                label: 'Hours',
                                value: hoursLabel,
                                valueColor: FuntaColors.onSurface,
                                tabularFigures: tabularFigures,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PreviewMetricTile(
                                label: 'Visit',
                                value: visitLabel,
                                valueColor: FuntaColors.onSurface,
                                tabularFigures: tabularFigures,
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
          ),
        ),
      );
    },
  );
}

class _PreviewMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool tabularFigures;

  const _PreviewMetricTile({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.tabularFigures,
  });

  @override
  Widget build(BuildContext context) {
    return FuntaCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      borderRadius: 16,
      color: FuntaColors.surfaceContainerLow,
      borderAlpha: 0.2,
      boxShadow: const [],
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures:
                  tabularFigures ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        ],
      ),
    );
  }
}
