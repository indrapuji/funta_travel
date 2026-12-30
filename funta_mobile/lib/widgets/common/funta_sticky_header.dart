import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';

/// Standard sticky top header with SafeArea, back button, centered title and
/// optional subtitle, trailing action widgets, and hairline bottom border.
class FuntaStickyHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final String? backTooltip;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  const FuntaStickyHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backTooltip,
    this.actions = const [],
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surface.withValues(alpha: 0.95),
        border: Border(
          bottom: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding,
          child: Row(
            children: [
              IconButton(
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 22,
                  color: FuntaColors.onSurface,
                ),
                tooltip: backTooltip,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    if (subtitle != null && subtitle!.trim().isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
