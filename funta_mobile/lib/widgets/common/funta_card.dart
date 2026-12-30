import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';

/// Shared elevation shadows aligned with the Funta visual language.
abstract final class FuntaShadows {
  const FuntaShadows._();

  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0A202033),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F202033),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> hero = [
    BoxShadow(
      color: Color(0x14202033),
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];
}

/// Reusable rounded surface card matching Funta's border, surface, and shadow tokens.
class FuntaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color color;
  final Color? borderColor;
  final double borderAlpha;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const FuntaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.color = FuntaColors.surfaceContainerLowest,
    this.borderColor,
    this.borderAlpha = 0.25,
    this.boxShadow = FuntaShadows.card,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      color: onTap == null ? color : null,
      borderRadius: radius,
      border: Border.all(
        color: (borderColor ?? FuntaColors.outlineVariant)
            .withValues(alpha: borderAlpha),
      ),
      boxShadow: boxShadow,
    );

    if (onTap == null) {
      return Container(
        padding: padding,
        decoration: decoration,
        child: child,
      );
    }

    return Material(
      color: color,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: padding,
          decoration: decoration,
          child: child,
        ),
      ),
    );
  }
}
