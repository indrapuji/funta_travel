import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';
import '../funta_smart_image.dart';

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
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.96),
            border: Border(
              bottom: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: padding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Transform.translate(
                            offset: const Offset(-6, 0),
                            child: Tooltip(
                              message: backTooltip,
                              child: Material(
                                color: Colors.transparent,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: onBack,
                                  customBorder: const CircleBorder(),
                                  hoverColor: FuntaColors.surfaceContainerLow,
                                  child: const SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      size: 22,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 22 / 16,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    height: 15 / 11.5,
                                    letterSpacing: 0.15,
                                    fontWeight: FontWeight.w600,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (trailing != null)
                            trailing!
                          else
                            const SizedBox(width: 40),
                        ],
                      ),
                      if (bottom != null) ...[
                        const SizedBox(height: 10),
                        bottom!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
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
          errorBuilder: (_, __, ___) => Container(
            color: FuntaColors.surfaceContainer,
            child: const Icon(
              Icons.place_outlined,
              color: FuntaColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
