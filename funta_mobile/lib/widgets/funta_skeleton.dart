import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

/// Shared shimmer clock so all skeleton boxes inside a section sweep in sync.
class FuntaShimmerScope extends StatefulWidget {
  final Widget child;

  const FuntaShimmerScope({super.key, required this.child});

  static Animation<double>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShimmerScopeData>()
        ?.animation;
  }

  @override
  State<FuntaShimmerScope> createState() => _FuntaShimmerScopeState();
}

class _FuntaShimmerScopeState extends State<FuntaShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShimmerScopeData(
      animation: _controller,
      child: widget.child,
    );
  }
}

class _ShimmerScopeData extends InheritedWidget {
  final Animation<double> animation;

  const _ShimmerScopeData({
    required this.animation,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant _ShimmerScopeData oldWidget) =>
      oldWidget.animation != animation;
}

/// Rounded shimmering placeholder box used across FUNTA skeleton screens.
class FuntaSkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const FuntaSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final animation = FuntaShimmerScope.maybeOf(context);
    if (animation == null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFEFECFA),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final slide = -1.2 + (animation.value * 2.4);
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(slide - 0.6, -0.2),
              end: Alignment(slide + 0.6, 0.2),
              colors: const [
                Color(0xFFEFECFA),
                Color(0xFFF9F8FF),
                Color(0xFFEFECFA),
              ],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton matching the Explore screen (Trending hero + 2x2 Curated grid).
class FuntaExploreSkeleton extends StatelessWidget {
  const FuntaExploreSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const FuntaShimmerScope(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FuntaSkeletonBox(width: 170, height: 22, radius: 8),
              FuntaSkeletonBox(width: 56, height: 16, radius: 8),
            ],
          ),
          SizedBox(height: 12),
          _TrendingCardSkeleton(),
          SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FuntaSkeletonBox(width: 142, height: 22, radius: 8),
              FuntaSkeletonBox(width: 96, height: 15, radius: 8),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _ExploreGridCardSkeleton()),
              SizedBox(width: 14),
              Expanded(child: _ExploreGridCardSkeleton()),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _ExploreGridCardSkeleton()),
              SizedBox(width: 14),
              Expanded(child: _ExploreGridCardSkeleton()),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton row matching pagination load-more in Explore grid.
class FuntaExploreLoadMoreSkeleton extends StatelessWidget {
  const FuntaExploreLoadMoreSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const FuntaShimmerScope(
      child: Row(
        children: [
          Expanded(child: _ExploreGridCardSkeleton()),
          SizedBox(width: 14),
          Expanded(child: _ExploreGridCardSkeleton()),
        ],
      ),
    );
  }
}

class _TrendingCardSkeleton extends StatelessWidget {
  const _TrendingCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: FuntaColors.surfaceContainerSoft),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FuntaSkeletonBox(height: 184, radius: 0),
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FuntaSkeletonBox(width: 180, height: 18, radius: 7),
                      SizedBox(height: 8),
                      FuntaSkeletonBox(width: 150, height: 13, radius: 6),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                FuntaSkeletonBox(width: 74, height: 38, radius: 999),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreGridCardSkeleton extends StatelessWidget {
  const _ExploreGridCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: FuntaColors.surfaceContainerSoft),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FuntaSkeletonBox(height: 124, radius: 0),
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FuntaSkeletonBox(width: 62, height: 18, radius: 999),
                SizedBox(height: 9),
                FuntaSkeletonBox(height: 14, radius: 6),
                SizedBox(height: 6),
                FuntaSkeletonBox(width: 92, height: 14, radius: 6),
                SizedBox(height: 9),
                FuntaSkeletonBox(width: 78, height: 12, radius: 6),
                SizedBox(height: 14),
                FuntaSkeletonBox(height: 34, radius: 999),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton matching the horizontal Popular Destinations carousel on Home.
class FuntaHomeDestinationsSkeleton extends StatelessWidget {
  const FuntaHomeDestinationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return FuntaShimmerScope(
      child: SizedBox(
        height: 226,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => Container(
            width: 212,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: FuntaColors.surfaceContainerSoft),
            ),
            clipBehavior: Clip.antiAlias,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FuntaSkeletonBox(height: 126, radius: 0),
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FuntaSkeletonBox(width: 148, height: 16, radius: 6),
                      SizedBox(height: 7),
                      FuntaSkeletonBox(width: 112, height: 12, radius: 6),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          FuntaSkeletonBox(width: 44, height: 12, radius: 6),
                          SizedBox(width: 10),
                          FuntaSkeletonBox(width: 58, height: 12, radius: 6),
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
  }
}

/// Skeleton matching the horizontal My Trips cards carousel on Home.
class FuntaMyTripsSkeleton extends StatelessWidget {
  final double horizontalPadding;

  const FuntaMyTripsSkeleton({
    super.key,
    this.horizontalPadding = 0,
  });

  @override
  Widget build(BuildContext context) {
    return FuntaShimmerScope(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double cardGap = 12;
          const double rightPeek = 20;
          final double maxWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.of(context).size.width;
          final double cardWidth = (maxWidth - horizontalPadding - cardGap - rightPeek)
              .clamp(220.0, 440.0);

          return SizedBox(
            height: 192,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              itemCount: 2,
              separatorBuilder: (_, __) => const SizedBox(width: cardGap),
              itemBuilder: (_, __) => Container(
                width: cardWidth,
                height: 192,
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: FuntaColors.surfaceContainer),
                ),
                padding: const EdgeInsets.all(14),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        FuntaSkeletonBox(width: 92, height: 24, radius: 999),
                        FuntaSkeletonBox(width: 96, height: 24, radius: 999),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FuntaSkeletonBox(
                                width: 156,
                                height: 18,
                                radius: 6,
                              ),
                              SizedBox(height: 6),
                              FuntaSkeletonBox(
                                width: 196,
                                height: 12,
                                radius: 6,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10),
                        FuntaSkeletonBox(width: 68, height: 32, radius: 999),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Skeleton matching the Favorite Places vertical list.
class FuntaFavoritePlacesSkeleton extends StatelessWidget {
  const FuntaFavoritePlacesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return FuntaShimmerScope(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: FuntaColors.surfaceTintHigh),
          ),
          clipBehavior: Clip.antiAlias,
          child: const Column(
            children: [
              FuntaSkeletonBox(height: 168, radius: 0),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FuntaSkeletonBox(height: 14, radius: 6),
                    ),
                    SizedBox(width: 16),
                    FuntaSkeletonBox(width: 112, height: 36, radius: 999),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
