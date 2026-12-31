import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';

/// Rounded hero banner that translates, subtly zooms, and darkens its
/// [background] in response to [scrollController] offset.
class FuntaParallaxHero extends StatefulWidget {
  final double height;
  final ScrollController scrollController;
  final Widget background;
  final double scrollExtent;
  final double parallaxDistance;
  final double maxScaleDelta;
  final double scrimOpacity;
  final BorderRadius borderRadius;
  final Color backgroundColor;
  final List<Widget> overlays;

  const FuntaParallaxHero({
    super.key,
    required this.height,
    required this.scrollController,
    required this.background,
    this.scrollExtent = 260.0,
    this.parallaxDistance = 64.0,
    this.maxScaleDelta = 0.08,
    this.scrimOpacity = 0.22,
    this.borderRadius = const BorderRadius.vertical(bottom: Radius.circular(28)),
    this.backgroundColor = FuntaColors.surfaceContainerLow,
    this.overlays = const [],
  });

  @override
  State<FuntaParallaxHero> createState() => _FuntaParallaxHeroState();
}

class _FuntaParallaxHeroState extends State<FuntaParallaxHero> {
  final ValueNotifier<double> _progress = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    _syncProgress();
  }

  @override
  void didUpdateWidget(covariant FuntaParallaxHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
      _syncProgress();
    } else if (oldWidget.scrollExtent != widget.scrollExtent) {
      _syncProgress();
    }
  }

  void _onScroll() {
    _syncProgress();
  }

  void _syncProgress() {
    if (!widget.scrollController.hasClients) return;
    final extent = widget.scrollExtent <= 0 ? 1.0 : widget.scrollExtent;
    final next = (widget.scrollController.offset / extent).clamp(0.0, 1.0);
    if ((next - _progress.value).abs() > 0.001) {
      _progress.value = next;
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: widget.borderRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, progress, heroChild) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Transform.translate(
                    offset: Offset(0, widget.parallaxDistance * progress),
                    child: Transform.scale(
                      scale: 1.0 + (widget.maxScaleDelta * progress),
                      alignment: Alignment.center,
                      child: heroChild,
                    ),
                  ),
                  if (progress > 0 && widget.scrimOpacity > 0)
                    ColoredBox(
                      color: Colors.black
                          .withValues(alpha: widget.scrimOpacity * progress),
                    ),
                ],
              );
            },
            child: widget.background,
          ),
          ...widget.overlays,
        ],
      ),
    );
  }
}
