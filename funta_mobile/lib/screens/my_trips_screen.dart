import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_skeleton.dart';
import '../widgets/home_bottom_nav.dart';
import 'active_multi_day_trip_screen.dart';
import 'active_single_day_trip_screen.dart';
import 'add_trip_screen.dart';
import 'explore_destinations_screen.dart';
import 'login_screen.dart';
import 'picked_for_you_screen.dart';
import 'plan_first_trip_screen.dart';

class MyTripsScreen extends StatefulWidget {
  final bool showBottomNav;
  final bool isGuest;
  final String? authToken;
  final AuthTripRepository? repository;
  final VoidCallback? onTripsChanged;
  final VoidCallback? onBackHome;
  final VoidCallback? onOpenExploreTab;
  final VoidCallback? onOpenProfileTab;

  const MyTripsScreen({
    super.key,
    this.showBottomNav = true,
    this.isGuest = true,
    this.authToken,
    this.repository,
    this.onTripsChanged,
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
  final IconData? kickerIcon;
  final String kicker;
  final String title;
  final String description;
  final String primaryLabel;
  final IconData primaryIcon;
  final IconData? secondaryIcon;
  final String secondaryLabel;

  const _TripEmptyCopy({
    required this.imageAsset,
    this.kickerIcon,
    required this.kicker,
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.primaryIcon,
    this.secondaryIcon,
    required this.secondaryLabel,
  });
}

class _FeaturedRouteData {
  final String id;
  final String title;
  final String origin;
  final String kicker;
  final String durationLabel;
  final String stopsValue;
  final String stopsCaption;
  final String distanceValue;
  final String distanceCaption;
  final String costValue;
  final String costCaption;
  final String transitLabel;
  final String imageAsset;

  const _FeaturedRouteData({
    required this.id,
    required this.title,
    required this.origin,
    required this.kicker,
    required this.durationLabel,
    required this.stopsValue,
    required this.stopsCaption,
    required this.distanceValue,
    required this.distanceCaption,
    required this.costValue,
    required this.costCaption,
    required this.transitLabel,
    required this.imageAsset,
  });
}

class _CompletedSnapshotRecord {
  final String id;
  final String tripName;
  final String hotel;
  final String typeLabel;
  final String stopsValue;
  final String distanceValue;
  final String dateLabel;
  final String imageAsset;
  final bool isCustom;
  final bool isMulti;
  final int totalDays;
  final int completedAtMs;
  final MultiDayProgressSnapshot? multiDay;
  final SingleDayProgressSnapshot? singleDay;

  const _CompletedSnapshotRecord({
    required this.id,
    required this.tripName,
    required this.hotel,
    required this.typeLabel,
    required this.stopsValue,
    required this.distanceValue,
    required this.dateLabel,
    required this.imageAsset,
    required this.isCustom,
    required this.isMulti,
    required this.totalDays,
    required this.completedAtMs,
    this.multiDay,
    this.singleDay,
  });
}

class _PastCompletedTripData {
  final String id;
  final String title;
  final String origin;
  final String durationShort;
  final String stopsLabel;
  final String distanceLabel;
  final String imageAsset;
  final bool isCustom;
  final bool isMulti;
  final int totalDays;

  const _PastCompletedTripData({
    required this.id,
    required this.title,
    required this.origin,
    required this.durationShort,
    required this.stopsLabel,
    required this.distanceLabel,
    required this.imageAsset,
    required this.isCustom,
    required this.isMulti,
    required this.totalDays,
  });
}

const _FeaturedRouteData _featuredRoute = _FeaturedRouteData(
  id: 'jakarta-adventure-3day',
  title: 'Jakarta Adventure',
  origin: 'Thamrin Skyline Hotel',
  kicker: 'Picked For You',
  durationLabel: '3-Day Loop',
  stopsValue: '8 Stops',
  stopsCaption: 'Top Picks',
  distanceValue: '42.5 km',
  distanceCaption: 'Shortest Loop',
  costValue: 'Rp 285K',
  costCaption: 'Est. Cost',
  transitLabel: 'Public Transit · Ready',
  imageAsset: 'assets/images/jakarta_adventure_trip.jpg',
);

const _CompletedSnapshotRecord _defaultLatestCompleted =
    _CompletedSnapshotRecord(
  id: 'default-completed-jakarta-adventure',
  tripName: 'Jakarta Adventure',
  hotel: 'Thamrin Skyline Hotel',
  typeLabel: '3-Day Loop',
  stopsValue: '8 Stops',
  distanceValue: '42.5 km',
  dateLabel: 'Recently Completed',
  imageAsset: 'assets/images/jakarta_adventure_trip.jpg',
  isCustom: false,
  isMulti: true,
  totalDays: 3,
  completedAtMs: 0,
);

const List<_PastCompletedTripData> _pastCompletedTrips = [
  _PastCompletedTripData(
    id: 'past-jakarta-day-trip',
    title: 'Jakarta Day Trip',
    origin: 'Thamrin Skyline Hotel',
    durationShort: '1 Day',
    stopsLabel: '4 Stops',
    distanceLabel: '14.8 km',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    isCustom: false,
    isMulti: false,
    totalDays: 1,
  ),
  _PastCompletedTripData(
    id: 'past-custom-3-day',
    title: 'Custom 3-Day',
    origin: 'Thamrin Skyline Hotel',
    durationShort: '3 Days',
    stopsLabel: '12 Stops',
    distanceLabel: '71.6 km',
    imageAsset: 'assets/images/dest_scbd_ashta_jakarta.jpg',
    isCustom: true,
    isMulti: true,
    totalDays: 3,
  ),
  _PastCompletedTripData(
    id: 'past-custom-1-day',
    title: 'Custom 1-Day',
    origin: 'Thamrin Skyline Hotel',
    durationShort: '1 Day',
    stopsLabel: '4 Stops',
    distanceLabel: '14.2 km',
    imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
    isCustom: true,
    isMulti: false,
    totalDays: 1,
  ),
];

class _SavedCircularFlowData {
  final String id;
  final String title;
  final String origin;
  final String durationShort;
  final String statsLabel;
  final String metaLabel;
  final String imageAsset;
  final bool isCustom;
  final bool isMulti;
  final int totalDays;

  const _SavedCircularFlowData({
    required this.id,
    required this.title,
    required this.origin,
    required this.durationShort,
    required this.statsLabel,
    required this.metaLabel,
    required this.imageAsset,
    required this.isCustom,
    required this.isMulti,
    required this.totalDays,
  });
}

const _FeaturedRouteData _savedFeaturedRoute = _FeaturedRouteData(
  id: 'jakarta-waterfront-loop',
  title: 'Jakarta Waterfront Loop',
  origin: 'Thamrin Skyline Hotel',
  kicker: 'Saved Route',
  durationLabel: '3-Day Loop',
  stopsValue: '8 Stops',
  stopsCaption: 'Top Picks',
  distanceValue: '42.5 km',
  distanceCaption: 'Shortest Loop',
  costValue: 'Rp 285K',
  costCaption: 'Est. Cost',
  transitLabel: 'Public Transit · Ready',
  imageAsset: 'assets/images/jakarta_waterfront_loop.jpg',
);

const List<_SavedCircularFlowData> _savedCircularFlows = [
  _SavedCircularFlowData(
    id: 'saved-jakarta-heritage-1d',
    title: 'Jakarta Heritage 1D',
    origin: 'Thamrin Skyline Hotel',
    durationShort: '1 Day',
    statsLabel: '4 Stops · 14.8 km',
    metaLabel: 'Est. Rp 110K · Transit',
    imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
    isCustom: false,
    isMulti: false,
    totalDays: 1,
  ),
  _SavedCircularFlowData(
    id: 'saved-custom-3-day',
    title: 'Custom 3-Day',
    origin: 'Thamrin Skyline Hotel',
    durationShort: '3 Days',
    statsLabel: '12 Stops · 71.6 km',
    metaLabel: 'Build From Scratch · Transit',
    imageAsset: 'assets/images/dest_scbd_ashta_jakarta.jpg',
    isCustom: true,
    isMulti: true,
    totalDays: 3,
  ),
];

const Map<_TripTab, _TripEmptyCopy> _emptyCopyByTab = {
  _TripTab.upcoming: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_empty_state.png',
    kicker: 'Ready for Adventure',
    title: 'No trips planned yet',
    description:
        'Plan a 1-day or multi-day circular route starting and ending at your hotel — Picked For You or built from scratch.',
    primaryLabel: 'Plan Your First Trip',
    primaryIcon: Icons.add_circle_rounded,
    secondaryIcon: Icons.explore_outlined,
    secondaryLabel: 'Explore Popular Destinations',
  ),
  _TripTab.completed: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_completed_empty_state.png',
    kickerIcon: Icons.flag_rounded,
    kicker: 'Your Travel History',
    title: 'No completed trips yet',
    description:
        'Once you finish an upcoming circular route, your completed stops and trip summary will appear here.',
    primaryLabel: 'Plan Your First Trip',
    primaryIcon: Icons.add_circle_rounded,
    secondaryIcon: Icons.event_available_rounded,
    secondaryLabel: 'View Upcoming Trips',
  ),
  _TripTab.saved: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_saved_empty_state_hero.png',
    kickerIcon: Icons.bookmark_rounded,
    kicker: 'Drafts & Inspiration',
    title: 'No saved trips yet',
    description:
        'Bookmark circular routes and draft itineraries while exploring so you can customize or start them anytime.',
    primaryLabel: 'Explore Routes & Places',
    primaryIcon: Icons.explore_outlined,
    secondaryIcon: Icons.add_circle_rounded,
    secondaryLabel: 'Create a New Trip',
  ),
};

const List<String> _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatShortDate(int timestampMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final month = _shortMonths[(dt.month - 1).clamp(0, 11)];
  return '$month ${dt.day}';
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  _TripTab _activeTab = _TripTab.upcoming;
  List<TripModel> _trips = const [];
  final Set<String> _savedRouteIds = <String>{
    'jakarta-waterfront-loop',
    'saved-jakarta-heritage-1d',
    'saved-custom-3-day',
  };
  bool _isLoading = false;
  String? _errorMessage;

  AuthTripRepository get _repository =>
      widget.repository ?? AuthTripRepository.instance;

  bool get _hasActiveSession =>
      !widget.isGuest &&
      widget.authToken != null &&
      widget.authToken!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_hasActiveSession) {
      _loadTrips();
    }
  }

  @override
  void didUpdateWidget(covariant MyTripsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isGuest != oldWidget.isGuest ||
        widget.authToken != oldWidget.authToken) {
      if (_hasActiveSession) {
        _loadTrips();
      } else {
        setState(() {
          _trips = const [];
          _isLoading = false;
          _errorMessage = null;
        });
      }
    }
  }

  Future<void> _loadTrips() async {
    final token = widget.authToken;
    if (token == null || token.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await _repository.fetchMyTrips(token: token);
      if (!mounted) return;
      setState(() {
        _trips = fetched;
        _isLoading = false;
      });
    } on AuthTripApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load trips from server.';
        _isLoading = false;
      });
    }
  }

  List<TripModel> _tripsForTab(_TripTab tab) {
    return _trips.where((t) {
      final s = t.status.toLowerCase();
      return switch (tab) {
        _TripTab.completed => s == 'completed',
        _TripTab.saved => s == 'draft' || s == 'saved',
        _TripTab.upcoming => s != 'completed' && s != 'draft' && s != 'saved',
      };
    }).toList();
  }

  List<_CompletedSnapshotRecord> _completedSnapshotsFromService() {
    final service = ActiveTripProgressService.instance;
    final list = <_CompletedSnapshotRecord>[];
    final multi = service.multiDaySnapshot;
    if (multi != null && multi.isCompleted) {
      final isCustom = multi.isCustomTrip;
      final stopsCount =
          multi.totalStops > 0 ? multi.totalStops : (isCustom ? 12 : 8);
      list.add(
        _CompletedSnapshotRecord(
          id: 'completed-multi',
          tripName: multi.tripName,
          hotel: multi.hotel,
          typeLabel: '${multi.dayCount}-Day Loop',
          stopsValue: '$stopsCount Stops',
          distanceValue: isCustom ? '71.6 km' : '42.5 km',
          dateLabel: multi.savedAtMs > 0
              ? _formatShortDate(multi.savedAtMs)
              : 'Recently Completed',
          imageAsset: isCustom
              ? 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg'
              : 'assets/images/jakarta_adventure_trip.jpg',
          isCustom: isCustom,
          isMulti: true,
          totalDays: multi.dayCount > 0 ? multi.dayCount : 3,
          completedAtMs: multi.savedAtMs,
          multiDay: multi,
        ),
      );
    }
    final single = service.singleDaySnapshot;
    if (single != null && single.isCompleted) {
      final isCustom = single.isCustom;
      final stopsCount = single.totalStops > 0 ? single.totalStops : 4;
      final dist = single.distLabel.trim().isNotEmpty
          ? single.distLabel.trim()
          : (isCustom ? '14.2 km' : '14.8 km');
      list.add(
        _CompletedSnapshotRecord(
          id: 'completed-single',
          tripName: single.tripName,
          hotel: single.hotel,
          typeLabel: '1-Day Loop',
          stopsValue: '$stopsCount Stops',
          distanceValue: dist,
          dateLabel: single.savedAtMs > 0
              ? _formatShortDate(single.savedAtMs)
              : 'Recently Completed',
          imageAsset: isCustom
              ? 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg'
              : 'assets/images/dest_monas_jakarta_1797582601392.jpg',
          isCustom: isCustom,
          isMulti: false,
          totalDays: 1,
          completedAtMs: single.savedAtMs,
          singleDay: single,
        ),
      );
    }
    list.sort((a, b) => b.completedAtMs.compareTo(a.completedAtMs));
    return list;
  }

  bool get _isFeaturedSaved => _savedRouteIds.contains(_featuredRoute.id);
  bool get _isSavedFeaturedVisible =>
      _savedRouteIds.contains(_savedFeaturedRoute.id);

  void _toggleSaveRoute(String routeId, String routeTitle) {
    setState(() {
      if (_savedRouteIds.contains(routeId)) {
        _savedRouteIds.remove(routeId);
        _showToast('Removed $routeTitle from Saved.');
      } else {
        _savedRouteIds.add(routeId);
        _showToast('Saved $routeTitle for later.');
      }
    });
  }

  void _toggleSaveFeaturedRoute() {
    _toggleSaveRoute(_featuredRoute.id, _featuredRoute.title);
  }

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

  void _openFeaturedRoute() {
    _openCompletedRoutePreview(
      isMulti: true,
      totalDays: 3,
      tripName: 'Jakarta Adventure',
      hotel: 'Thamrin Skyline Hotel, Jakarta',
    );
  }

  void _openCompletedRoutePreview({
    required bool isMulti,
    required int totalDays,
    required String tripName,
    required String hotel,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PickedForYouScreen(
          isMulti: isMulti,
          totalDays: totalDays,
          tripName: tripName,
          destination: 'Jakarta, Indonesia',
          hotel: hotel,
          transport: 'Public Transportation',
          departureTime: '08:00',
          returnTime: isMulti ? '19:30' : '21:00',
        ),
      ),
    );
  }

  void _openAddTrip() {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    Navigator.of(context).push<TripModel>(
      MaterialPageRoute(
        builder: (_) => AddTripScreen(
          authToken: widget.authToken,
          isGuest: widget.isGuest,
          repository: _repository,
          onSave: (created) {
            if (!mounted) return;
            final s = created.status.toLowerCase();
            final nextTab = s == 'completed'
                ? _TripTab.completed
                : (s == 'draft' || s == 'saved')
                    ? _TripTab.saved
                    : _TripTab.upcoming;
            setState(() {
              _trips = [created, ..._trips];
              _activeTab = nextTab;
            });
            widget.onTripsChanged?.call();
            _showToast('Trip "${created.title}" added.');
          },
        ),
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

  void _openActiveSnapshot({
    MultiDayProgressSnapshot? multi,
    SingleDayProgressSnapshot? single,
  }) {
    if (multi != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ActiveMultiDayTripScreen(
            tripName: multi.tripName,
            hotel: multi.hotel,
            transport: multi.transport,
            departureTime: multi.departureTime,
            dayPlans: multi.dayPlans,
            isCustomTrip: multi.isCustomTrip,
            initialDayIdx: multi.activeDayIdx,
            initialVisitedMap: multi.visitedMap,
          ),
        ),
      );
    } else if (single != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ActiveSingleDayTripScreen(
            tripName: single.tripName,
            hotel: single.hotel,
            transport: single.transport,
            departureTime: single.departureTime,
            returnTime: single.returnTime,
            distLabel: single.distLabel,
            isCustom: single.isCustom,
            stops: single.stops,
            initialVisitedIds: single.visitedIds,
          ),
        ),
      );
    }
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

    return AnimatedBuilder(
      animation: ActiveTripProgressService.instance,
      builder: (context, _) {
        final activeInProgress =
            ActiveTripProgressService.instance.latestInProgressTrip;
        final completedSnapshots = _completedSnapshotsFromService();
        final upcomingRepoTrips = _tripsForTab(_TripTab.upcoming);
        final completedRepoTrips = _tripsForTab(_TripTab.completed);
        final savedRepoTrips = _tripsForTab(_TripTab.saved);

        final upcomingCount = activeInProgress != null
            ? 2 + upcomingRepoTrips.length
            : upcomingRepoTrips.length;
        final completedCount =
            completedSnapshots.length + completedRepoTrips.length;
        final visibleSavedFlows = _savedCircularFlows
            .where((flow) => _savedRouteIds.contains(flow.id))
            .toList();
        final savedCount = (_isSavedFeaturedVisible ? 1 : 0) +
            visibleSavedFlows.length +
            (_isFeaturedSaved ? 1 : 0) +
            savedRepoTrips.length;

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
                        padding:
                            EdgeInsets.fromLTRB(0, 0, 0, 112 + bottomInset),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildUnderlineTabs(
                              upcomingCount: upcomingCount,
                              completedCount: completedCount,
                              savedCount: savedCount,
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                              child: _buildBody(
                                activeInProgress: activeInProgress,
                                completedSnapshots: completedSnapshots,
                                upcomingRepoTrips: upcomingRepoTrips,
                                completedRepoTrips: completedRepoTrips,
                                savedRepoTrips: savedRepoTrips,
                              ),
                            ),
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
                      onHome: widget.onBackHome ??
                          () => Navigator.of(context).pop(),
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
      },
    );
  }

  Widget _buildBody({
    required ActiveInProgressTrip? activeInProgress,
    required List<_CompletedSnapshotRecord> completedSnapshots,
    required List<TripModel> upcomingRepoTrips,
    required List<TripModel> completedRepoTrips,
    required List<TripModel> savedRepoTrips,
  }) {
    if (_isLoading) {
      return const FuntaMyTripsSkeleton();
    }
    if (_errorMessage != null) {
      return _buildErrorCard();
    }

    switch (_activeTab) {
      case _TripTab.upcoming:
        if (activeInProgress == null && upcomingRepoTrips.isEmpty) {
          return _buildEmptyHeroCard(_emptyCopyByTab[_TripTab.upcoming]!);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (activeInProgress != null) ...[
              _buildContinueActiveTripCard(activeInProgress),
              const SizedBox(height: 28),
              _buildSectionHeading(
                title: 'Ready Circular Routes',
                trailing: 'Latest plan',
              ),
              const SizedBox(height: 12),
              _buildFeaturedRouteCard(isSavedVariant: false),
            ],
            if (upcomingRepoTrips.isNotEmpty) ...[
              if (activeInProgress != null) const SizedBox(height: 28),
              _buildSectionHeading(
                title: 'Planned Trips',
                trailing: '${upcomingRepoTrips.length} saved',
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < upcomingRepoTrips.length; i++) ...[
                _buildUserTripCard(upcomingRepoTrips[i]),
                if (i < upcomingRepoTrips.length - 1)
                  const SizedBox(height: 14),
              ],
            ],
          ],
        );

      case _TripTab.completed:
        if (completedSnapshots.isEmpty && completedRepoTrips.isEmpty) {
          return _buildEmptyHeroCard(_emptyCopyByTab[_TripTab.completed]!);
        }
        final latestCompleted = completedSnapshots.isNotEmpty
            ? completedSnapshots.first
            : _defaultLatestCompleted;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionHeading(
              title: 'Latest Completed',
              trailing: 'Circular Recap',
              trailingColor: FuntaColors.primary,
            ),
            const SizedBox(height: 12),
            _buildLatestCompletedCard(latestCompleted),
            const SizedBox(height: 28),
            _buildSectionHeading(
              title: 'Past Circular Trips',
              trailing:
                  '${_pastCompletedTrips.length + completedRepoTrips.length} trips',
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < _pastCompletedTrips.length; i++) ...[
              _buildPastCompletedTripCard(_pastCompletedTrips[i]),
              if (i < _pastCompletedTrips.length - 1 ||
                  completedRepoTrips.isNotEmpty)
                const SizedBox(height: 12),
            ],
            for (int i = 0; i < completedRepoTrips.length; i++) ...[
              _buildUserTripCard(completedRepoTrips[i]),
              if (i < completedRepoTrips.length - 1) const SizedBox(height: 14),
            ],
          ],
        );

      case _TripTab.saved:
        final visibleSavedFlows = _savedCircularFlows
            .where((flow) => _savedRouteIds.contains(flow.id))
            .toList();
        if (!_isSavedFeaturedVisible &&
            visibleSavedFlows.isEmpty &&
            !_isFeaturedSaved &&
            savedRepoTrips.isEmpty) {
          return _buildEmptyHeroCard(_emptyCopyByTab[_TripTab.saved]!);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isSavedFeaturedVisible) ...[
              _buildSectionHeading(
                title: 'Featured Template',
                trailing: 'Circular Loop',
                trailingColor: FuntaColors.primary,
              ),
              const SizedBox(height: 12),
              _buildSavedFeaturedCard(),
              if (visibleSavedFlows.isNotEmpty ||
                  _isFeaturedSaved ||
                  savedRepoTrips.isNotEmpty)
                const SizedBox(height: 28),
            ],
            if (visibleSavedFlows.isNotEmpty) ...[
              _buildSectionHeading(
                title: 'Saved Circular Flows',
                trailing:
                    '${visibleSavedFlows.length} ${visibleSavedFlows.length == 1 ? 'route' : 'routes'}',
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < visibleSavedFlows.length; i++) ...[
                _buildSavedCircularFlowCard(visibleSavedFlows[i]),
                if (i < visibleSavedFlows.length - 1)
                  const SizedBox(height: 12),
              ],
              if (_isFeaturedSaved || savedRepoTrips.isNotEmpty)
                const SizedBox(height: 28),
            ],
            if (_isFeaturedSaved) ...[
              _buildSectionHeading(
                title: 'Bookmarked Route',
                actionLabel: 'Remove',
                onAction: _toggleSaveFeaturedRoute,
                isDestructiveAction: true,
              ),
              const SizedBox(height: 12),
              _buildFeaturedRouteCard(isSavedVariant: true),
              if (savedRepoTrips.isNotEmpty) const SizedBox(height: 28),
            ],
            if (savedRepoTrips.isNotEmpty) ...[
              _buildSectionHeading(title: 'Saved Drafts'),
              const SizedBox(height: 12),
              for (int i = 0; i < savedRepoTrips.length; i++) ...[
                _buildUserTripCard(savedRepoTrips[i]),
                if (i < savedRepoTrips.length - 1) const SizedBox(height: 14),
              ],
            ],
          ],
        );
    }
  }

  Widget _buildHeader() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: FuntaColors.surface.withValues(alpha: 0.95),
        border: Border(
          bottom: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'My Trips',
            style: TextStyle(
              fontSize: 22,
              height: 1.25,
              letterSpacing: -0.5,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          Material(
            color: FuntaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: _openAddTrip,
              borderRadius: BorderRadius.circular(999),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: FuntaColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'New Trip',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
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

  Widget _buildUnderlineTabs({
    required int upcomingCount,
    required int completedCount,
    required int savedCount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: FuntaColors.surface,
        border: Border(
          bottom: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.28),
          ),
        ),
      ),
      child: Row(
        children: [
          _buildUnderlineTab(_TripTab.upcoming, 'Upcoming', upcomingCount),
          _buildUnderlineTab(_TripTab.completed, 'Completed', completedCount),
          _buildUnderlineTab(_TripTab.saved, 'Saved', savedCount),
        ],
      ),
    );
  }

  Widget _buildUnderlineTab(_TripTab tab, String label, int count) {
    final isActive = _activeTab == tab;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (_activeTab == tab) return;
          setState(() => _activeTab = tab);
        },
        child: SizedBox(
          height: 46,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isActive ? FontWeight.w700 : FontWeight.w500,
                        color: isActive
                            ? FuntaColors.onSurface
                            : FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: 5),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isActive ? FontWeight.w700 : FontWeight.w500,
                        color: isActive
                            ? FuntaColors.primary
                            : FuntaColors.onSurfaceVariant
                                .withValues(alpha: 0.72),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: isActive ? 1.0 : 0.0,
                  child: Container(
                    height: 2.5,
                    decoration: const BoxDecoration(
                      color: FuntaColors.primary,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeading({
    required String title,
    String? trailing,
    Color? trailingColor,
    String? actionLabel,
    VoidCallback? onAction,
    bool isDestructiveAction = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              height: 1.3,
              letterSpacing: -0.25,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Center(
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isDestructiveAction
                          ? FuntaColors.onSurfaceVariant
                          : FuntaColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          )
        else if (trailing != null)
          Text(
            trailing,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: trailingColor ?? FuntaColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget _buildContinueActiveTripCard(ActiveInProgressTrip inProgress) {
    final multi = inProgress.multiDay;
    final single = inProgress.singleDay;
    final isCustom = multi?.isCustomTrip ?? single?.isCustom ?? false;
    final hotel = multi?.hotel ?? single?.hotel ?? 'Thamrin Skyline Hotel';
    final pct = inProgress.progressPct.clamp(0, 100);
    final loopLabel =
        multi != null ? '${multi.dayCount}-Day Loop' : '1-Day Loop';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF372CC4),
            FuntaColors.primary,
            Color(0xFF5A50F2),
          ],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'In progress · Auto-saved',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xD9FFFFFF),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                loopLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xE6FFFFFF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCustom ? 'Build From Scratch' : 'Picked For You',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xCCFFFFFF),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      inProgress.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.22,
                        letterSpacing: -0.4,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.trip_origin,
                          size: 14,
                          color: Color(0xD9FFFFFF),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Start & end at $hotel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xD9FFFFFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              _ProgressRing(pct: pct),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: inProgress.progressRatio.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            inProgress.metaLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Color(0xE6FFFFFF),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.white.withValues(alpha: 0.16),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Resume anytime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => _openActiveSnapshot(
                    multi: multi,
                    single: single,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Continue Trip',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.primary,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                            color: FuntaColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedRouteCard({required bool isSavedVariant}) {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 192,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFF2F2F42),
                  child: Image.asset(
                    _featuredRoute.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.landscape_outlined,
                        size: 32,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x1A0F0F20),
                        Color(0x4D0F0F20),
                        Color(0xE60F0F20),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: ClipOval(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Material(
                        color: const Color(0x730F0F20),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: _toggleSaveFeaturedRoute,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              _isFeaturedSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 21,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_featuredRoute.kicker} · ${_featuredRoute.durationLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xE6FFFFFF),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _featuredRoute.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 21,
                          height: 1.24,
                          letterSpacing: -0.4,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.trip_origin,
                            size: 14,
                            color: Color(0xD9FFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Start & end at ${_featuredRoute.origin}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xD9FFFFFF),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCell(
                          value: _featuredRoute.stopsValue,
                          caption: _featuredRoute.stopsCaption,
                          valueColor: FuntaColors.onSurface,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.35),
                      ),
                      Expanded(
                        child: _buildStatCell(
                          value: _featuredRoute.distanceValue,
                          caption: _featuredRoute.distanceCaption,
                          valueColor: FuntaColors.onSurface,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.35),
                      ),
                      Expanded(
                        child: _buildStatCell(
                          value: _featuredRoute.costValue,
                          caption: _featuredRoute.costCaption,
                          valueColor: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.directions_transit_rounded,
                            size: 17,
                            color: FuntaColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              isSavedVariant
                                  ? 'Saved · Ready to launch'
                                  : _featuredRoute.transitLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: FuntaColors.primary,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: _openFeaturedRoute,
                        borderRadius: BorderRadius.circular(999),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View Route',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 17,
                                  color: FuntaColors.onPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCell({
    required String value,
    required String caption,
    required Color valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestCompletedCard(_CompletedSnapshotRecord record) {
    final onViewRecap = (record.multiDay != null || record.singleDay != null)
        ? () => _openActiveSnapshot(
              multi: record.multiDay,
              single: record.singleDay,
            )
        : () => _openCompletedRoutePreview(
              isMulti: record.isMulti,
              totalDays: record.totalDays,
              tripName: record.tripName,
              hotel: record.hotel,
            );

    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 192,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFF2F2F42),
                  child: Image.asset(
                    record.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.landscape_outlined,
                        size: 32,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x1A0F0F20),
                        Color(0x4D0F0F20),
                        Color(0xE60F0F20),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: Color(0xE6FFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Completed · ${record.typeLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xE6FFFFFF),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        record.tripName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 21,
                          height: 1.24,
                          letterSpacing: -0.4,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.trip_origin,
                            size: 14,
                            color: Color(0xD9FFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Start & end at ${record.hotel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xD9FFFFFF),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCell(
                          value: record.stopsValue,
                          caption: 'Visited',
                          valueColor: FuntaColors.onSurface,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.35),
                      ),
                      Expanded(
                        child: _buildStatCell(
                          value: record.distanceValue,
                          caption: 'Loop Done',
                          valueColor: FuntaColors.onSurface,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.35),
                      ),
                      Expanded(
                        child: _buildStatCell(
                          value: record.isCustom ? 'Custom' : 'Picked',
                          caption: 'Plan Mode',
                          valueColor: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: FuntaColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              record.dateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: FuntaColors.primary,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: onViewRecap,
                        borderRadius: BorderRadius.circular(999),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View Recap',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 17,
                                  color: FuntaColors.onPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPastCompletedTripCard(_PastCompletedTripData trip) {
    final modeColor =
        trip.isCustom ? const Color(0xFF7E5200) : FuntaColors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 96,
              height: 96,
              child: ColoredBox(
                color: FuntaColors.surfaceContainerLow,
                child: Image.asset(
                  trip.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.landscape_outlined,
                      size: 24,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trip.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          trip.isCustom
                              ? Icons.tune_rounded
                              : Icons.check_circle_rounded,
                          size: 13,
                          color: modeColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          trip.isCustom ? 'Custom' : 'Picked',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: modeColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.trip_origin,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${trip.origin} · ${trip.durationShort}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.28),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${trip.stopsLabel} · ${trip.distanceLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            'Completed · ${trip.durationShort}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: FuntaColors.surfaceContainerLow,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => _openPlanFirstTrip(isFirstTrip: false),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.replay_rounded,
                            size: 18,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Material(
                      color: FuntaColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => _openCompletedRoutePreview(
                          isMulti: trip.isMulti,
                          totalDays: trip.totalDays,
                          tripName: trip.title,
                          hotel: '${trip.origin}, Jakarta',
                        ),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedFeaturedCard() {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 192,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFF2F2F42),
                  child: Image.asset(
                    _savedFeaturedRoute.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.landscape_outlined,
                        size: 32,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x260F0F20),
                        Color(0x4D0F0F20),
                        Color(0xE60F0F20),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: ClipOval(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Material(
                        color: const Color(0x730F0F20),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => _toggleSaveRoute(
                            _savedFeaturedRoute.id,
                            _savedFeaturedRoute.title,
                          ),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.bookmark_rounded,
                              size: 21,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.bookmark_rounded,
                            size: 14,
                            color: Color(0xE6FFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${_savedFeaturedRoute.kicker} · ${_savedFeaturedRoute.durationLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xE6FFFFFF),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _savedFeaturedRoute.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 21,
                          height: 1.24,
                          letterSpacing: -0.4,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.trip_origin,
                            size: 14,
                            color: Color(0xD9FFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Start & end at ${_savedFeaturedRoute.origin}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xD9FFFFFF),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCell(
                          value: _savedFeaturedRoute.stopsValue,
                          caption: _savedFeaturedRoute.stopsCaption,
                          valueColor: FuntaColors.onSurface,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.35),
                      ),
                      Expanded(
                        child: _buildStatCell(
                          value: _savedFeaturedRoute.distanceValue,
                          caption: _savedFeaturedRoute.distanceCaption,
                          valueColor: FuntaColors.onSurface,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.35),
                      ),
                      Expanded(
                        child: _buildStatCell(
                          value: _savedFeaturedRoute.costValue,
                          caption: _savedFeaturedRoute.costCaption,
                          valueColor: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.directions_transit_rounded,
                            size: 17,
                            color: FuntaColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _savedFeaturedRoute.transitLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: FuntaColors.primary,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: () => _openCompletedRoutePreview(
                          isMulti: true,
                          totalDays: 3,
                          tripName: _savedFeaturedRoute.title,
                          hotel: '${_savedFeaturedRoute.origin}, Jakarta',
                        ),
                        borderRadius: BorderRadius.circular(999),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Use Route',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 17,
                                  color: FuntaColors.onPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedCircularFlowCard(_SavedCircularFlowData flow) {
    final modeColor =
        flow.isCustom ? const Color(0xFF7E5200) : FuntaColors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 96,
              height: 96,
              child: ColoredBox(
                color: FuntaColors.surfaceContainerLow,
                child: Image.asset(
                  flow.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.landscape_outlined,
                      size: 24,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        flow.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          flow.isCustom
                              ? Icons.tune_rounded
                              : Icons.auto_awesome_rounded,
                          size: 13,
                          color: modeColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          flow.isCustom ? 'Custom' : 'Picked',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: modeColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.trip_origin,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${flow.origin} · ${flow.durationShort}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.28),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            flow.statsLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            flow.metaLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: flow.isCustom
                                  ? FontWeight.w500
                                  : FontWeight.w600,
                              color: flow.isCustom
                                  ? FuntaColors.onSurfaceVariant
                                  : FuntaColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: FuntaColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => _openCompletedRoutePreview(
                          isMulti: flow.isMulti,
                          totalDays: flow.totalDays,
                          tripName: flow.title,
                          hotel: '${flow.origin}, Jakarta',
                        ),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHeroCard(_TripEmptyCopy copy) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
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
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (copy.kickerIcon != null) ...[
                Icon(
                  copy.kickerIcon,
                  size: 14,
                  color: FuntaColors.primary,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                copy.kicker,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            copy.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              height: 1.3,
              letterSpacing: -0.35,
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
                fontSize: 13.5,
                height: 1.48,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: FuntaColors.primary,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: _activeTab == _TripTab.saved
                    ? _openExplore
                    : _openPlanFirstTrip,
                borderRadius: BorderRadius.circular(999),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        copy.primaryIcon,
                        size: 20,
                        color: FuntaColors.onPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        copy.primaryLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimary,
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
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: _activeTab == _TripTab.upcoming
                    ? _openExplore
                    : _activeTab == _TripTab.saved
                        ? _openPlanFirstTrip
                        : () => setState(() => _activeTab = _TripTab.upcoming),
                borderRadius: BorderRadius.circular(999),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (copy.secondaryIcon != null) ...[
                        Icon(
                          copy.secondaryIcon,
                          size: 18,
                          color: FuntaColors.primary,
                        ),
                        const SizedBox(width: 6),
                      ],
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

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loadTrips,
            child: const Text(
              'Try Again',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _coverAssetForCity(String city) {
    final lower = city.toLowerCase();
    if (lower.contains('denpasar')) {
      return 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg';
    }
    if (lower.contains('surabaya')) {
      return 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg';
    }
    if (lower.contains('bandung')) {
      return 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg';
    }
    if (lower.contains('yogyakarta')) {
      return 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg';
    }
    return 'assets/images/dest_monas_jakarta_1797582601392.jpg';
  }

  Widget _buildUserTripCard(TripModel trip) {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 144,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFF2F2F42),
                  child: Image.asset(
                    _coverAssetForCity(trip.city),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.landscape_outlined,
                        size: 28,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x000F0F20),
                        Color(0x400F0F20),
                        Color(0xDD0F0F20),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${trip.status} · ${trip.dateRange}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xE0FFFFFF),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        trip.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        trip.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${trip.destinationCount} Stops · ${trip.totalDistanceKm.toStringAsFixed(1)} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurfaceVariant,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: FuntaColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    onTap: () => _openPlanFirstTrip(isFirstTrip: false),
                    borderRadius: BorderRadius.circular(999),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Center(
                          child: Text(
                            'Plan Route',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final int pct;

  const _ProgressRing({required this.pct});

  @override
  Widget build(BuildContext context) {
    final clamped = pct.clamp(0, 100);
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(56, 56),
            painter: _ProgressRingPainter(ratio: clamped / 100.0),
          ),
          Text(
            '$clamped%',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double ratio;

  const _ProgressRingPainter({required this.ratio});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * ratio.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.ratio != ratio;
  }
}
