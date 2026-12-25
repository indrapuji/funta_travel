import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';
import '../widgets/home_bottom_nav.dart';
import 'explore_destinations_screen.dart';
import 'login_screen.dart';
import 'plan_first_trip_screen.dart';

class MyTripsScreen extends StatefulWidget {
  final bool showBottomNav;
  final bool isGuest;
  final VoidCallback? onBackHome;
  final VoidCallback? onOpenExploreTab;
  final VoidCallback? onOpenProfileTab;

  const MyTripsScreen({
    super.key,
    this.showBottomNav = true,
    this.isGuest = true,
    this.onBackHome,
    this.onOpenExploreTab,
    this.onOpenProfileTab,
  });

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

enum _TripTab { upcoming, completed, saved }

class _TripEmptyCopy {
  final String imageAsset;
  final String badge;
  final IconData badgeIcon;
  final String title;
  final String description;
  final String primaryLabel;
  final IconData primaryIcon;
  final String secondaryLabel;
  final IconData secondaryIcon;

  const _TripEmptyCopy({
    required this.imageAsset,
    required this.badge,
    required this.badgeIcon,
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.secondaryLabel,
    required this.secondaryIcon,
  });
}

class _TripTemplate {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;

  const _TripTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });
}

const Map<_TripTab, _TripEmptyCopy> _emptyCopyByTab = {
  _TripTab.upcoming: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_empty_state.png',
    badge: 'Ready for Adventure',
    badgeIcon: Icons.auto_awesome_rounded,
    title: 'No trips planned yet',
    description:
        'Create your first smart route and let FUNTA organize your stops in the fastest order.',
    primaryLabel: 'Plan Your First Trip',
    primaryIcon: Icons.add_circle_outline_rounded,
    secondaryLabel: 'Explore Popular Destinations',
    secondaryIcon: Icons.explore_outlined,
  ),
  _TripTab.completed: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_completed_empty_state.png',
    badge: 'Your Travel History',
    badgeIcon: Icons.flag_rounded,
    title: 'No completed trips yet',
    description:
        'Once you finish an upcoming itinerary, your past journeys and memories will appear here.',
    primaryLabel: 'Plan Your First Trip',
    primaryIcon: Icons.add_circle_outline_rounded,
    secondaryLabel: 'View Upcoming Trips',
    secondaryIcon: Icons.event_outlined,
  ),
  _TripTab.saved: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_saved_empty_state.png',
    badge: 'Drafts & Inspiration',
    badgeIcon: Icons.bookmark_rounded,
    title: 'No saved trips yet',
    description:
        'Bookmark routes and draft itineraries while exploring so you can finalize them anytime.',
    primaryLabel: 'Explore Routes & Places',
    primaryIcon: Icons.explore_outlined,
    secondaryLabel: 'Create a New Trip',
    secondaryIcon: Icons.add_circle_outline_rounded,
  ),
};

const List<_TripTemplate> _starterTemplates = [
  _TripTemplate(
    id: 'jakarta-highlights',
    title: 'Jakarta 1-Day Highlights',
    subtitle: '4 Stops · Monas, Kota Tua & Kemang',
    imageUrl:
        'https://lh3.googleusercontent.com/aida/ALJJyrC7NabZQgYiMJs9AvD2dfPK9Er_ze3yTaPJD263hNejQKVvIhLHsLj6BTeQqSScr8Bgrm_KdsCDLYySLJueoN7VTnlsHdYW5CCNRRfWnmtyHBWIVbXtMu0jciniqa2HpMI6FZD-i4e2HRYiK7bstKos6NUouD9RbxCFXvwjtND5149AnMhZZkFMRcxrE-_FnPLbsHZ_RVLTfuRP9-x3e0oQLHC8mGN00j-IIpwKt7zfmFFKSg',
  ),
  _TripTemplate(
    id: 'bali-coastal-loop',
    title: 'Bali 2-Day Coastal Loop',
    subtitle: '6 Stops · Uluwatu & Melasti Beach',
    imageUrl:
        'https://lh3.googleusercontent.com/aida/ALJJyrBShWTTKXIyESejNjElv8Lyn3FIh-CWeP9jyp93NZxHlj648gO_PZczkea4Y1CGn17lPnxgLRX1nAyZ_cB90ROPm1ifpPe7kwlsNLCr094zoVq5WYGvy6gceAewV3E4DvqAqQ0YNYHzUO4YXJaGohp_qabHhNifuZnmt9SPMcUlACyVviOSfl2KMvQEh6axnS038f3yIgS_yp-S0PnbL6rWpPYoWfa5ddHpwF5kMNg1KN1ySw',
  ),
];

class _MyTripsScreenState extends State<MyTripsScreen> {
  _TripTab _activeTab = _TripTab.upcoming;

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  void _openExplore() {
    if (widget.onOpenExploreTab != null) {
      widget.onOpenExploreTab!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreDestinationsScreen(isGuest: widget.isGuest),
      ),
    );
  }

  void _openPlanFirstTrip({bool isFirstTrip = true}) {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlanFirstTripScreen(isFirstTrip: isFirstTrip),
      ),
    );
  }

  void _openProfile() {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    widget.onOpenProfileTab?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isGuest) {
      return const LoginScreen();
    }
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final activeCopy = _emptyCopyByTab[_activeTab]!;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 4, 20, 112 + bottomInset),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSegmentedTabs(),
                        const SizedBox(height: 24),
                        _buildEmptyHeroCard(activeCopy),
                        if (_activeTab == _TripTab.upcoming) ...[
                          const SizedBox(height: 24),
                          _buildStarterTemplatesSection(),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (widget.showBottomNav)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FuntaHomeBottomNav(
                  bottomInset: bottomInset,
                  activeTab: 'trips',
                  onHome:
                      widget.onBackHome ?? () => Navigator.of(context).pop(),
                  onExplore: _openExplore,
                  onPlan: () => _openPlanFirstTrip(isFirstTrip: true),
                  onMyTrips: () => _showToast('You are viewing My Trips.'),
                  onProfile: _openProfile,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      color: FuntaColors.surface.withValues(alpha: 0.95),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'My Trips',
            style: TextStyle(
              fontSize: 24,
              height: 1.25,
              letterSpacing: -0.4,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          Material(
            color: FuntaColors.primaryContainer,
            borderRadius: BorderRadius.circular(999),
            elevation: 4,
            shadowColor: const Color(0x28202033),
            child: InkWell(
              onTap: () => _openPlanFirstTrip(isFirstTrip: true),
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: FuntaColors.onPrimaryContainer,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'New Trip',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _buildSegmentButton(_TripTab.upcoming, 'Upcoming'),
          const SizedBox(width: 4),
          _buildSegmentButton(_TripTab.completed, 'Completed'),
          const SizedBox(width: 4),
          _buildSegmentButton(_TripTab.saved, 'Saved'),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(_TripTab tab, String label) {
    final isActive = _activeTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_activeTab == tab) return;
          setState(() => _activeTab = tab);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: isActive ? FuntaColors.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color:
                          FuntaColors.primaryContainer.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isActive
                  ? FuntaColors.onPrimaryContainer
                  : FuntaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyHeroCard(_TripEmptyCopy copy) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FuntaColors.surfaceContainer),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14202033),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 176,
              height: 176,
              color: FuntaColors.surfaceContainerLow,
              child: Image.asset(
                copy.imageAsset,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  copy.badgeIcon,
                  size: 14,
                  color: FuntaColors.onPrimaryFixedVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  copy.badge,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            copy.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              height: 1.3,
              letterSpacing: -0.3,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              copy.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: FuntaColors.primaryContainer,
              borderRadius: BorderRadius.circular(16),
              elevation: 6,
              shadowColor: FuntaColors.primaryContainer.withValues(alpha: 0.35),
              child: InkWell(
                onTap: _activeTab == _TripTab.saved
                    ? _openExplore
                    : _openPlanFirstTrip,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        copy.primaryIcon,
                        size: 20,
                        color: FuntaColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        copy.primaryLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: switch (_activeTab) {
                  _TripTab.completed => () =>
                      setState(() => _activeTab = _TripTab.upcoming),
                  _TripTab.saved => () => _openPlanFirstTrip(isFirstTrip: true),
                  _TripTab.upcoming => _openExplore,
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        copy.secondaryIcon,
                        size: 18,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        copy.secondaryLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarterTemplatesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Start from a Template',
              style: TextStyle(
                fontSize: 17,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Text(
              'Quick setup',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (int i = 0; i < _starterTemplates.length; i++) ...[
          _buildTemplateCard(_starterTemplates[i]),
          if (i < _starterTemplates.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildTemplateCard(_TripTemplate template) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FuntaColors.surfaceContainer),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 64,
              height: 64,
              color: FuntaColors.surfaceContainerLow,
              child: Image.network(
                template.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.landscape_outlined,
                    size: 24,
                    color: FuntaColors.outline,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  template.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: FuntaColors.primaryFixed,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => _showToast(
                '"${template.title}" template ready — trip planner coming soon.',
              ),
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Text(
                  'Use',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimaryFixedVariant,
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
