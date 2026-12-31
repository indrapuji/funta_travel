import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';

/// Standard sticky bottom CTA / summary bar with optional backdrop blur,
/// top hairline border, SafeArea(top: false), and optional maxWidth constraint.
class FuntaFloatingBottomBar extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? maxWidth;
  final bool enableBlur;
  final Color? backgroundColor;
  final Color? borderColor;

  const FuntaFloatingBottomBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.maxWidth = 448,
    this.enableBlur = true,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(
      padding: padding,
      child: child,
    );

    if (maxWidth != null) {
      content = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: content,
        ),
      );
    }

    final bar = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ?? FuntaColors.surface.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color:
                borderColor ?? FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: content,
      ),
    );

    if (!enableBlur) return bar;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: bar,
      ),
    );
  }
}
