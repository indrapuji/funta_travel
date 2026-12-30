import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';
import '../common/funta_sticky_header.dart';

/// Shared sticky header used by Active Single-Day & Multi-Day Trip screens.
class ActiveTripHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final String backTooltip;
  final String badgeLabel;

  const ActiveTripHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.backTooltip = 'Back to Itinerary',
    this.badgeLabel = 'Live',
  });

  @override
  Widget build(BuildContext context) {
    return FuntaStickyHeader(
      title: title,
      subtitle: subtitle,
      onBack: onBack,
      backTooltip: backTooltip,
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: FuntaColors.primaryFixed,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badgeLabel,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onPrimaryFixedVariant,
            ),
          ),
        ),
      ],
    );
  }
}
