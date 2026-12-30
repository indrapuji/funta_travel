import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';
import '../stop_journal_sheet.dart';

/// Shared check-in action pills row used on stop cards in Active Single-Day &
/// Active Multi-Day Trip screens (Check In / Visited, Directions, Journal, Skip).
class ActiveTripStopActions extends StatelessWidget {
  final bool isDone;
  final VoidCallback onToggleDone;
  final VoidCallback onDirections;
  final VoidCallback? onSkip;
  final String tripKey;
  final String stopKey;
  final String stopName;
  final String area;
  final String imageAsset;
  final int? dayNumber;

  const ActiveTripStopActions({
    super.key,
    required this.isDone,
    required this.onToggleDone,
    required this.onDirections,
    this.onSkip,
    required this.tripKey,
    required this.stopKey,
    required this.stopName,
    this.area = '',
    this.imageAsset = '',
    this.dayNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        Material(
          color: isDone ? FuntaColors.primary : FuntaColors.primaryFixed,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: onToggleDone,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDone
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 14,
                    color: isDone
                        ? FuntaColors.onPrimary
                        : FuntaColors.onPrimaryFixedVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isDone ? 'Visited' : 'Check In',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDone
                          ? FuntaColors.onPrimary
                          : FuntaColors.onPrimaryFixedVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Material(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: onDirections,
            borderRadius: BorderRadius.circular(999),
            child: const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.directions_rounded,
                    size: 14,
                    color: FuntaColors.primary,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Directions',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        StopJournalButton(
          tripKey: tripKey,
          stopKey: stopKey,
          stopName: stopName,
          area: area,
          imageAsset: imageAsset,
          dayNumber: dayNumber,
        ),
        if (!isDone && onSkip != null)
          Material(
            color: FuntaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: onSkip,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
