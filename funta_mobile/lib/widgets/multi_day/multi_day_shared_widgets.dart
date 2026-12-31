import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';
import '../common/funta_sticky_header.dart';
import '../funta_smart_image.dart';
import '../trip/destination_detail_modal.dart';

/// Shared blurred sticky top bar used across Multi-Day screens.
class MultiDayStickyHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final String backTooltip;
  final Widget? trailing;
  final Widget? bottom;
  final double maxWidth;
  final EdgeInsets padding;

  const MultiDayStickyHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.backTooltip = 'Back',
    this.trailing,
    this.bottom,
    this.maxWidth = 448,
    this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 12),
  });

  @override
  Widget build(BuildContext context) {
    return FuntaStickyHeader(
      title: title,
      subtitle: subtitle,
      onBack: onBack,
      backTooltip: backTooltip,
      enableBlur: true,
      maxWidth: maxWidth,
      padding: padding,
      backLeadingOffsetX: -6,
      titleBottomSpacing: 1,
      subtitleFontSize: 11.5,
      backgroundColor: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.96),
      actions: [trailing ?? const SizedBox(width: 40)],
      bottom: bottom != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                bottom!,
              ],
            )
          : null,
    );
  }
}

/// Reusable segmented day switcher (`All Days`, `Day 1`, `Day 2`, ...).
class MultiDaySegmentedTabs extends StatelessWidget {
  final int dayCount;
  final List<int>? dayNumbers;
  final bool includeAllDays;
  final int? selectedDayIndex;
  final ValueChanged<int?> onSelect;

  const MultiDaySegmentedTabs({
    super.key,
    required this.dayCount,
    this.dayNumbers,
    this.includeAllDays = false,
    required this.selectedDayIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final totalTabs = dayCount + (includeAllDays ? 1 : 0);
    final bool useEqualWidth = totalTabs <= 4;

    final tabs = <Widget>[
      if (includeAllDays)
        _tabPill(
          label: 'All Days',
          active: selectedDayIndex == null,
          onTap: () => onSelect(null),
        ),
      for (int i = 0; i < dayCount; i++)
        _tabPill(
          label: 'Day ${dayNumbers != null && i < dayNumbers!.length ? dayNumbers![i] : i + 1}',
          active: selectedDayIndex == i,
          onTap: () => onSelect(i),
        ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: useEqualWidth
          ? Row(
              children: [
                for (final tab in tabs) Expanded(child: tab),
              ],
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < tabs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    tabs[i],
                  ],
                ],
              ),
            ),
    );
  }

  Widget _tabPill({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: active ? FuntaColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: active ? FuntaColors.onPrimary : FuntaColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared bold amber `P` monogram shown for Driving parking costs/insights.
class MultiDayParkingMonogram extends StatelessWidget {
  final double size;
  final Color color;

  const MultiDayParkingMonogram({
    super.key,
    this.size = 15,
    this.color = FuntaColors.tertiaryContainer,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      'P',
      style: TextStyle(
        fontSize: size,
        height: 1.0,
        fontWeight: FontWeight.w900,
        color: color,
      ),
    );
  }
}

/// Shared rounded thumbnail image with safe fallback icon.
class MultiDayStopThumb extends StatelessWidget {
  final String imageAsset;
  final double size;
  final double borderRadius;

  const MultiDayStopThumb({
    super.key,
    required this.imageAsset,
    this.size = 64,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: FuntaSmartImage(
          imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const FuntaDestinationImageFallback(),
        ),
      ),
    );
  }
}
