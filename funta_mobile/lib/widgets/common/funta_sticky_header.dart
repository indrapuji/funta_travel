import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';

/// Standard sticky top header with optional backdrop blur, SafeArea,
/// back button, centered title and optional subtitle, trailing action widgets,
/// optional bottom accessory, and hairline bottom border.
class FuntaStickyHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final String? backTooltip;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;
  final bool enableBlur;
  final double? maxWidth;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? subtitleColor;
  final TextStyle? titleStyle;
  final double subtitleFontSize;
  final TextAlign textAlign;
  final CrossAxisAlignment titleCrossAxisAlignment;
  final Widget? bottom;
  final double titleBottomSpacing;
  final double backLeadingOffsetX;

  const FuntaStickyHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backTooltip,
    this.actions = const [],
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    this.enableBlur = false,
    this.maxWidth,
    this.backgroundColor,
    this.borderColor,
    this.subtitleColor,
    this.titleStyle,
    this.subtitleFontSize = 11,
    this.textAlign = TextAlign.center,
    this.titleCrossAxisAlignment = CrossAxisAlignment.center,
    this.bottom,
    this.titleBottomSpacing = 0,
    this.backLeadingOffsetX = 0,
  });

  @override
  Widget build(BuildContext context) {
    final backButton = SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
        icon: const Icon(
          Icons.arrow_back_rounded,
          size: 22,
          color: FuntaColors.onSurface,
        ),
        tooltip: backTooltip,
      ),
    );

    Widget innerContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (backLeadingOffsetX != 0)
              Transform.translate(
                offset: Offset(backLeadingOffsetX, 0),
                child: backButton,
              )
            else
              backButton,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: titleCrossAxisAlignment,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: textAlign,
                      style: titleStyle ??
                          const TextStyle(
                            fontSize: 16,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                    ),
                    if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                      if (titleBottomSpacing > 0)
                        SizedBox(height: titleBottomSpacing),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: textAlign,
                        style: TextStyle(
                          fontSize: subtitleFontSize,
                          height: 14 / 11,
                          letterSpacing: 0.22,
                          fontWeight: FontWeight.w600,
                          color: subtitleColor ?? FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ...actions,
          ],
        ),
        if (bottom != null) bottom!,
      ],
    );

    innerContent = Padding(
      padding: padding,
      child: innerContent,
    );

    if (maxWidth != null) {
      innerContent = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: innerContent,
        ),
      );
    }

    final bar = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ?? FuntaColors.surface.withValues(alpha: 0.95),
        border: Border(
          bottom: BorderSide(
            color:
                borderColor ?? FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: innerContent,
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
