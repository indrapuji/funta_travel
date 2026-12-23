import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

class FuntaHomeBottomNav extends StatelessWidget {
  final double bottomInset;
  final String activeTab;
  final VoidCallback onHome;
  final VoidCallback onExplore;
  final VoidCallback onPlan;
  final VoidCallback onMyTrips;
  final VoidCallback onProfile;

  const FuntaHomeBottomNav({
    super.key,
    required this.bottomInset,
    this.activeTab = 'home',
    required this.onHome,
    required this.onExplore,
    required this.onPlan,
    required this.onMyTrips,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final isHome = activeTab == 'home';
    final isExplore = activeTab == 'explore';
    final isTrips = activeTab == 'trips';
    final isProfile = activeTab == 'profile';

    return Container(
      height: 70 + bottomInset,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding:
                      EdgeInsets.only(bottom: bottomInset, left: 8, right: 8),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.94),
                    border: const Border(
                      top: BorderSide(color: FuntaColors.surfaceContainer),
                    ),
                  ),
                  child: Row(
                    children: [
                      _BottomNavTab(
                        icon: isHome ? Icons.home_rounded : Icons.home_outlined,
                        label: 'Home',
                        active: isHome,
                        onTap: onHome,
                      ),
                      _BottomNavTab(
                        icon: isExplore
                            ? Icons.explore_rounded
                            : Icons.explore_outlined,
                        label: 'Explore',
                        active: isExplore,
                        onTap: onExplore,
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onPlan,
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SizedBox(height: 24),
                              Text(
                                'Plan',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                              SizedBox(height: 9),
                            ],
                          ),
                        ),
                      ),
                      _BottomNavTab(
                        icon: isTrips ? Icons.map_rounded : Icons.map_outlined,
                        label: 'My Trips',
                        active: isTrips,
                        onTap: onMyTrips,
                      ),
                      _BottomNavTab(
                        icon: isProfile
                            ? Icons.person_rounded
                            : Icons.person_outline_rounded,
                        label: 'Profile',
                        active: isProfile,
                        onTap: onProfile,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: -18,
            left: 0,
            right: 0,
            child: Center(
              child: Material(
                color: FuntaColors.primaryContainer,
                shape: const CircleBorder(),
                elevation: 6,
                shadowColor:
                    FuntaColors.primaryContainer.withValues(alpha: 0.38),
                child: InkWell(
                  onTap: onPlan,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child:
                        Icon(Icons.add_rounded, color: Colors.white, size: 28),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _BottomNavTab({
    required this.icon,
    required this.label,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        active ? FuntaColors.primaryContainer : FuntaColors.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: active ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: Icon(
                  icon,
                  key: ValueKey<String>('$label-$active'),
                  size: 22,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
