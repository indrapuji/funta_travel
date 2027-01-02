import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_skeleton.dart';
import '../widgets/home_bottom_nav.dart';
import 'active_multi_day_trip_screen.dart';
import 'active_single_day_trip_screen.dart';
import 'explore_destinations_screen.dart';
import 'login_screen.dart';
import 'multi_day_create_trip_screen.dart';
import 'picked_for_you_screen.dart';
import 'plan_first_trip_screen.dart';
import 'single_day_create_trip_screen.dart';
import 'multi_day_itinerary_result_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'single_day_itinerary_result_screen.dart';
import 'trip_completed_screen.dart';
import 'single_day_trip_completed_screen.dart';
import '../widgets/common/funta_toast.dart';
import '../utils/trip_display_helpers.dart';
import '../widgets/common/funta_card.dart';
import '../widgets/common/funta_popup_dialog.dart';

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

enum _SavedSortOption {
  newest,
  oldest,
  shortestDuration,
  longestDuration,
  nameAZ,
}

const Color _kIndigoAccent = Color(0xFF564CF7);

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

class _SavedPlanEntry {
  final String id;
  final String title;
  final String cityLabel;
  final int totalDays;
  final int stopsCount;
  final int sortTimestampMs;
  final SavedTripSnapshot? snapshot;
  final TripModel? repoTrip;

  const _SavedPlanEntry({
    required this.id,
    required this.title,
    required this.cityLabel,
    required this.totalDays,
    required this.stopsCount,
    required this.sortTimestampMs,
    this.snapshot,
    this.repoTrip,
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
  final String? destination;
  final String? hotelFull;
  final String? transport;
  final String? departureTime;
  final String? returnTime;
  final SavedTripSnapshot? savedSnapshot;
  final String? repoTripId;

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
    this.destination,
    this.hotelFull,
    this.transport,
    this.departureTime,
    this.returnTime,
    this.savedSnapshot,
    this.repoTripId,
  });
}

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
    imageAsset: 'assets/images/trips_saved_empty_state.png',
    kickerIcon: Icons.bookmark_rounded,
    kicker: 'Saved Plans',
    title: 'No saved trips yet',
    description:
        'Save your planned 1-day or multi-day circular routes so you can customize or start them anytime across devices.',
    primaryLabel: 'Create a New Trip',
    primaryIcon: Icons.add_circle_rounded,
    secondaryIcon: Icons.explore_outlined,
    secondaryLabel: 'Explore Destinations',
  ),
};

class _MyTripsScreenState extends State<MyTripsScreen> {
  _TripTab _activeTab = _TripTab.upcoming;
  List<TripModel> _trips = const [];
  String _selectedSavedCity = 'All Cities';
  _SavedSortOption _savedSortOption = _SavedSortOption.newest;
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
      ActiveTripProgressService.instance.syncSavedTripsFromServer();
    }
  }

  @override
  void didUpdateWidget(covariant MyTripsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isGuest != oldWidget.isGuest ||
        widget.authToken != oldWidget.authToken) {
      if (_hasActiveSession) {
        _loadTrips();
        ActiveTripProgressService.instance.syncSavedTripsFromServer();
      } else {
        setState(() {
          _trips = const [];
          _isLoading = false;
          _errorMessage = null;
        });
      }
    }
  }

  Future<void> _refreshAll({bool showSyncToast = false}) async {
    final futures = <Future<void>>[
      if (_hasActiveSession) _loadTrips(),
      if (_hasActiveSession)
        ActiveTripProgressService.instance
            .syncSavedTripsFromServer()
            .then((ok) {
          if (showSyncToast && mounted) {
            showFuntaToast(
              context,
              ok
                  ? 'Saved plans synced across devices.'
                  : 'Offline mode: saved changes will sync automatically.',
            );
          }
        }),
    ];
    if (futures.isNotEmpty) {
      await Future.wait(futures);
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
      final totalDistKm =
          multi.dayPlans.fold<double>(0.0, (sum, p) => sum + p.distKm);
      final distanceValue = totalDistKm > 0
          ? '${totalDistKm.toStringAsFixed(1)} km'
          : (isCustom ? '71.6 km' : '42.5 km');
      String multiImg = '';
      for (final p in multi.dayPlans) {
        if (p.stops.isNotEmpty && p.stops.first.imageAsset.trim().isNotEmpty) {
          multiImg = p.stops.first.imageAsset.trim();
          break;
        }
      }
      if (multiImg.isEmpty) {
        multiImg = funtaCoverAssetForCity(multi.hotel);
      }
      list.add(
        _CompletedSnapshotRecord(
          id: 'completed-multi',
          tripName: multi.tripName,
          hotel: multi.hotel,
          typeLabel: '${multi.dayCount}-Day Loop',
          stopsValue: '$stopsCount Stops',
          distanceValue: distanceValue,
          dateLabel: multi.savedAtMs > 0
              ? funtaFormatShortDate(multi.savedAtMs)
              : 'Recently Completed',
          imageAsset: multiImg,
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
      final singleImg = (single.stops.isNotEmpty &&
              single.stops.first.imageAsset.trim().isNotEmpty)
          ? single.stops.first.imageAsset.trim()
          : funtaCoverAssetForCity(single.hotel);
      list.add(
        _CompletedSnapshotRecord(
          id: 'completed-single',
          tripName: single.tripName,
          hotel: single.hotel,
          typeLabel: '1-Day Loop',
          stopsValue: '$stopsCount Stops',
          distanceValue: dist,
          dateLabel: single.savedAtMs > 0
              ? funtaFormatShortDate(single.savedAtMs)
              : 'Recently Completed',
          imageAsset: singleImg,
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

  TimeOfDay _parseTimeOfDay(String raw,
      {TimeOfDay fallback = const TimeOfDay(hour: 8, minute: 0)}) {
    final parts = raw.trim().split(':');
    if (parts.length == 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return TimeOfDay(hour: h, minute: m);
      }
    }
    return fallback;
  }

  void _openSavedSnapshot(SavedTripSnapshot snap) {
    if (snap.isMulti && snap.dayPlans != null && snap.dayPlans!.isNotEmpty) {
      final now = DateTime.now();
      final checkin = DateTime(now.year, now.month, now.day).add(
        const Duration(days: 1),
      );
      final draft = snap.multiDraft ??
          MultiDayTripDraft(
            tripName: snap.tripName,
            city: snap.destination,
            hotel: snap.hotel,
            checkin: checkin,
            checkout: checkin.add(Duration(days: snap.totalDays.clamp(1, 7))),
            days: snap.totalDays,
            transport: snap.transport,
            pace: 'Balanced',
            departureTime: snap.departureTime,
          );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MultiDayItineraryResultScreen(
            draft: draft,
            dayPlans: snap.dayPlans,
          ),
        ),
      );
      return;
    }

    if (!snap.isMulti &&
        snap.singleDayStops != null &&
        snap.singleDayStops!.isNotEmpty) {
      final now = DateTime.now();
      final tripDate = DateTime(now.year, now.month, now.day).add(
        const Duration(days: 1),
      );
      final draft = snap.singleDraft ??
          SingleDayTripDraft(
            tripName: snap.tripName,
            city: snap.destination,
            hotel: snap.hotel,
            tripDate: tripDate,
            departureTime: _parseTimeOfDay(snap.departureTime),
            returnTime: _parseTimeOfDay(
              snap.returnTime,
              fallback: const TimeOfDay(hour: 21, minute: 0),
            ),
            transport: snap.transport,
            pace: 'Balanced',
          );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SingleDayItineraryResultScreen(
            draft: draft,
            selectedStops: snap.singleDayStops,
          ),
        ),
      );
      return;
    }

    _openRoutePreview(
      isMulti: snap.isMulti,
      totalDays: snap.totalDays,
      tripName: snap.tripName,
      hotel: snap.hotel,
      destination: snap.destination,
      transport: snap.transport,
      departureTime: snap.departureTime,
      returnTime: snap.returnTime,
    );
  }

  void _openPresetOrDynamicRoute({
    required bool isMulti,
    required int totalDays,
    required String tripName,
    required String hotel,
    required String destination,
    required String transport,
    List<String> stopIds = const [],
    String departureTime = '08:00',
    String? returnTime,
  }) {
    _openRoutePreview(
      isMulti: isMulti,
      totalDays: totalDays,
      tripName: tripName,
      hotel: hotel,
      destination: destination,
      transport: transport,
      departureTime: departureTime,
      returnTime: returnTime,
      initialStopIds: stopIds.isNotEmpty ? stopIds : null,
    );
  }

  Future<void> _openRoutePreview({
    required bool isMulti,
    required int totalDays,
    required String tripName,
    required String hotel,
    String destination = 'Jakarta, Indonesia',
    String transport = 'Public Transportation',
    String departureTime = '08:00',
    String? returnTime,
    List<String>? initialStopIds,
  }) async {
    final active = ActiveTripProgressService.instance.latestInProgressTrip;
    if (active != null &&
        active.title.trim().toLowerCase() != tripName.trim().toLowerCase()) {
      final confirmed = await FuntaPopupDialog.showSwitchRoute(
        context,
        title: 'Start $tripName?',
        description:
            'Your ${active.title} progress (${active.progressPct}%) is auto-saved so you can resume anytime.',
        routePreview: FuntaPopupRoutePreview(
          icon: transport.toLowerCase().contains('walk')
              ? Icons.directions_walk_rounded
              : transport.toLowerCase().contains('car') ||
                      transport.toLowerCase().contains('drive')
                  ? Icons.directions_car_rounded
                  : Icons.directions_transit_rounded,
          modeLabel: '$transport Loop',
          durationLabel: isMulti ? '$totalDays Days' : '1 Day',
          stopsLabel: '${initialStopIds?.length ?? 4} Stops',
          distanceLabel: isMulti ? 'Multi-day loop' : '1-day loop',
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PickedForYouScreen(
          isMulti: isMulti,
          totalDays: totalDays,
          tripName: tripName,
          destination: destination,
          hotel: hotel,
          transport: transport,
          departureTime: departureTime,
          returnTime: returnTime ?? (isMulti ? '19:30' : '21:00'),
          initialStopIds: initialStopIds,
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
        final savedSnapshots = ActiveTripProgressService.instance.savedTrips;
        final upcomingRepoTrips = _tripsForTab(_TripTab.upcoming);
        final completedRepoTrips = _tripsForTab(_TripTab.completed);
        final savedRepoTrips = _tripsForTab(_TripTab.saved);

        return Scaffold(
          backgroundColor: FuntaColors.surface,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    _buildSegmentedTabs(),
                    Expanded(
                      child: RefreshIndicator(
                        color: FuntaColors.primaryContainer,
                        onRefresh: _refreshAll,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            20,
                            12,
                            20,
                            112 + bottomInset,
                          ),
                          child: _buildBody(
                            activeInProgress: activeInProgress,
                            completedSnapshots: completedSnapshots,
                            savedSnapshots: savedSnapshots,
                            upcomingRepoTrips: upcomingRepoTrips,
                            completedRepoTrips: completedRepoTrips,
                            savedRepoTrips: savedRepoTrips,
                          ),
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
                      onMyTrips: () =>
                          showFuntaToast(context, 'You are viewing My Trips.'),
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
    required List<SavedTripSnapshot> savedSnapshots,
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
            ],
            if (upcomingRepoTrips.isNotEmpty) ...[
              if (activeInProgress != null) const SizedBox(height: 26),
              _buildSectionHeading(
                title: 'Planned Trips',
                trailing:
                    '${upcomingRepoTrips.length} ${upcomingRepoTrips.length == 1 ? 'trip' : 'trips'}',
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
        final bool heroFromSnapshot = completedSnapshots.isNotEmpty;
        final _CompletedSnapshotRecord latestCompleted = heroFromSnapshot
            ? completedSnapshots.first
            : _recordFromApiTrip(completedRepoTrips.first);
        final List<TripModel> pastRepoTrips = heroFromSnapshot
            ? completedRepoTrips
            : completedRepoTrips.skip(1).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionHeading(
              title: 'Latest Completed',
              trailing: 'Circular Recap',
              trailingColor: _kIndigoAccent,
            ),
            const SizedBox(height: 12),
            _buildLatestCompletedCard(latestCompleted),
            if (pastRepoTrips.isNotEmpty) ...[
              const SizedBox(height: 26),
              _buildSectionHeading(
                title: 'Past Circular Trips',
                trailing:
                    '${pastRepoTrips.length} ${pastRepoTrips.length == 1 ? 'trip' : 'trips'}',
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < pastRepoTrips.length; i++) ...[
                _buildUserTripCard(pastRepoTrips[i]),
                if (i < pastRepoTrips.length - 1) const SizedBox(height: 12),
              ],
            ],
          ],
        );

      case _TripTab.saved:
        if (savedSnapshots.isEmpty && savedRepoTrips.isEmpty) {
          return _buildEmptyHeroCard(_emptyCopyByTab[_TripTab.saved]!);
        }

        final allEntries = <_SavedPlanEntry>[
          for (final snap in savedSnapshots)
            _SavedPlanEntry(
              id: snap.id,
              title: snap.tripName,
              cityLabel: _extractSavedCityLabel(snap.destination, snap.hotel),
              totalDays: snap.totalDays,
              stopsCount: snap.stopsCount,
              sortTimestampMs: snap.savedAtMs,
              snapshot: snap,
            ),
          for (int i = 0; i < savedRepoTrips.length; i++)
            _SavedPlanEntry(
              id: savedRepoTrips[i].id,
              title: savedRepoTrips[i].title,
              cityLabel: _extractSavedCityLabel(
                savedRepoTrips[i].city,
                savedRepoTrips[i].hotel,
              ),
              totalDays: savedRepoTrips[i].durationDays,
              stopsCount: savedRepoTrips[i].destinationCount,
              sortTimestampMs: savedRepoTrips[i].completedAtMs > 0
                  ? savedRepoTrips[i].completedAtMs
                  : (savedRepoTrips.length - i),
              repoTrip: savedRepoTrips[i],
            ),
        ];

        final availableCities = _collectUniqueCities(allEntries);
        final showCityFilter = availableCities.length > 1;
        final String effectiveCityFilter = (showCityFilter &&
                availableCities.any(
                  (c) => c.toLowerCase() == _selectedSavedCity.toLowerCase(),
                ))
            ? availableCities.firstWhere(
                (c) => c.toLowerCase() == _selectedSavedCity.toLowerCase(),
              )
            : 'All Cities';

        final filteredEntries = allEntries.where((entry) {
          if (effectiveCityFilter == 'All Cities') return true;
          return entry.cityLabel.toLowerCase() ==
              effectiveCityFilter.toLowerCase();
        }).toList();

        _sortSavedEntries(filteredEntries, _savedSortOption);

        final _SavedPlanEntry? heroEntry =
            filteredEntries.isNotEmpty ? filteredEntries.first : null;
        final List<_SavedCircularFlowData> flowItems = [
          for (final entry in filteredEntries.skip(heroEntry != null ? 1 : 0))
            if (entry.snapshot != null)
              _SavedCircularFlowData(
                id: entry.snapshot!.id,
                title: entry.snapshot!.tripName,
                origin: entry.snapshot!.hotel.split(',').first.trim(),
                durationShort: entry.snapshot!.totalDays == 1
                    ? '1 Day'
                    : '${entry.snapshot!.totalDays} Days',
                statsLabel:
                    '${entry.snapshot!.stopsCount} Stops · ${entry.snapshot!.distanceLabel}',
                metaLabel: _savedSnapshotMetaLabel(entry.snapshot!),
                imageAsset: entry.snapshot!.imageAsset,
                isCustom: entry.snapshot!.isCustom,
                isMulti: entry.snapshot!.isMulti,
                totalDays: entry.snapshot!.totalDays,
                destination: entry.snapshot!.destination,
                hotelFull: entry.snapshot!.hotel,
                transport: entry.snapshot!.transport,
                departureTime: entry.snapshot!.departureTime,
                returnTime: entry.snapshot!.returnTime,
                savedSnapshot: entry.snapshot!,
              )
            else if (entry.repoTrip != null)
              _SavedCircularFlowData(
                id: entry.repoTrip!.id,
                title: entry.repoTrip!.title,
                origin: entry.repoTrip!.city.split(',').first.trim(),
                durationShort: entry.repoTrip!.dateRange,
                statsLabel:
                    '${entry.repoTrip!.destinationCount} Stops · ${entry.repoTrip!.totalDistanceKm.toStringAsFixed(1)} km',
                metaLabel: 'Saved Draft · Ready to plan',
                imageAsset: funtaCoverAssetForCity(entry.repoTrip!.city),
                isCustom: entry.repoTrip!.isCustom,
                isMulti: entry.repoTrip!.isMultiDay,
                totalDays: entry.repoTrip!.durationDays,
                destination: entry.repoTrip!.city,
                hotelFull: entry.repoTrip!.hotel.trim().isNotEmpty
                    ? entry.repoTrip!.hotel
                    : entry.repoTrip!.city,
                repoTripId: entry.repoTrip!.id,
              ),
        ];

        final heroTitle = _savedSortOption == _SavedSortOption.newest
            ? 'Latest Saved Plan'
            : 'Top Saved Plan';
        final heroTrailing = _savedSortOption == _SavedSortOption.newest
            ? 'Saved Route'
            : _savedSortLabel(_savedSortOption);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSavedSortAndSyncRow(totalCount: filteredEntries.length),
            if (showCityFilter) ...[
              const SizedBox(height: 10),
              _buildSavedCityFilterRow(availableCities, effectiveCityFilter),
            ],
            const SizedBox(height: 16),
            if (heroEntry != null && heroEntry.snapshot != null) ...[
              _buildSectionHeading(
                title: heroTitle,
                trailing: heroTrailing,
                trailingColor: _kIndigoAccent,
              ),
              const SizedBox(height: 12),
              _buildSavedSnapshotHeroCard(heroEntry.snapshot!),
            ] else if (heroEntry != null && heroEntry.repoTrip != null) ...[
              _buildSectionHeading(
                title: heroTitle,
                trailing: heroTrailing,
                trailingColor: _kIndigoAccent,
              ),
              const SizedBox(height: 12),
              _buildSavedRepoHeroCard(heroEntry.repoTrip!),
            ],
            if (flowItems.isNotEmpty) ...[
              const SizedBox(height: 26),
              _buildSectionHeading(
                title: 'Saved Plans',
                trailing:
                    '${flowItems.length} ${flowItems.length == 1 ? 'plan' : 'plans'}',
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < flowItems.length; i++) ...[
                _buildSavedCircularFlowCard(flowItems[i]),
                if (i < flowItems.length - 1) const SizedBox(height: 12),
              ],
            ] else if (heroEntry == null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  'No saved plans for $effectiveCityFilter yet.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        );
    }
  }

  String _extractSavedCityLabel(String destination, String hotel) {
    final cleanDest = destination.trim();
    if (cleanDest.isNotEmpty) {
      final first = cleanDest.split(',').first.trim();
      if (first.isNotEmpty) return first;
    }
    final cleanHotel = hotel.trim();
    if (cleanHotel.isNotEmpty) {
      final parts = cleanHotel
          .split(',')
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .toList();
      if (parts.length >= 2) {
        final last = parts.last;
        if (last.toLowerCase() == 'indonesia' && parts.length >= 3) {
          return parts[parts.length - 2];
        }
        return last;
      }
      return parts.first;
    }
    return 'Other';
  }

  List<String> _collectUniqueCities(List<_SavedPlanEntry> entries) {
    final seen = <String>{};
    final cities = <String>[];
    for (final entry in entries) {
      final city = entry.cityLabel.trim();
      if (city.isEmpty) continue;
      final key = city.toLowerCase();
      if (seen.add(key)) {
        cities.add(city);
      }
    }
    return cities;
  }

  void _sortSavedEntries(List<_SavedPlanEntry> entries, _SavedSortOption sort) {
    entries.sort((a, b) {
      switch (sort) {
        case _SavedSortOption.newest:
          return b.sortTimestampMs.compareTo(a.sortTimestampMs);
        case _SavedSortOption.oldest:
          return a.sortTimestampMs.compareTo(b.sortTimestampMs);
        case _SavedSortOption.shortestDuration:
          final dayCmp = a.totalDays.compareTo(b.totalDays);
          if (dayCmp != 0) return dayCmp;
          final stopsCmp = a.stopsCount.compareTo(b.stopsCount);
          if (stopsCmp != 0) return stopsCmp;
          return b.sortTimestampMs.compareTo(a.sortTimestampMs);
        case _SavedSortOption.longestDuration:
          final dayCmp = b.totalDays.compareTo(a.totalDays);
          if (dayCmp != 0) return dayCmp;
          final stopsCmp = b.stopsCount.compareTo(a.stopsCount);
          if (stopsCmp != 0) return stopsCmp;
          return b.sortTimestampMs.compareTo(a.sortTimestampMs);
        case _SavedSortOption.nameAZ:
          final titleCmp =
              a.title.toLowerCase().compareTo(b.title.toLowerCase());
          if (titleCmp != 0) return titleCmp;
          return b.sortTimestampMs.compareTo(a.sortTimestampMs);
      }
    });
  }

  String _savedSortLabel(_SavedSortOption option) {
    return switch (option) {
      _SavedSortOption.newest => 'Newest',
      _SavedSortOption.oldest => 'Oldest',
      _SavedSortOption.shortestDuration => 'Shortest',
      _SavedSortOption.longestDuration => 'Longest',
      _SavedSortOption.nameAZ => 'Name A–Z',
    };
  }

  String _savedSortSubtitle(_SavedSortOption option) {
    return switch (option) {
      _SavedSortOption.newest => 'Most recently saved first',
      _SavedSortOption.oldest => 'Earliest saved first',
      _SavedSortOption.shortestDuration => 'Fewest days & stops first',
      _SavedSortOption.longestDuration => 'Longest multi-day loops first',
      _SavedSortOption.nameAZ => 'Alphabetical by plan title',
    };
  }

  IconData _savedSortIcon(_SavedSortOption option) {
    return switch (option) {
      _SavedSortOption.newest => Icons.schedule_rounded,
      _SavedSortOption.oldest => Icons.history_rounded,
      _SavedSortOption.shortestDuration => Icons.timelapse_rounded,
      _SavedSortOption.longestDuration => Icons.calendar_view_week_rounded,
      _SavedSortOption.nameAZ => Icons.sort_by_alpha_rounded,
    };
  }

  Future<void> _showSavedSortSheet() async {
    final chosen = await showModalBottomSheet<_SavedSortOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final bottomPad = MediaQuery.of(ctx).padding.bottom;
        return Container(
          decoration: const BoxDecoration(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomPad),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Sort Saved Plans',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                for (final option in _SavedSortOption.values) ...[
                  Material(
                    color: _savedSortOption == option
                        ? const Color(0xFFF2F0FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => Navigator.of(ctx).pop(option),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _savedSortIcon(option),
                              size: 20,
                              color: _savedSortOption == option
                                  ? _kIndigoAccent
                                  : FuntaColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _savedSortLabel(option),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _savedSortOption == option
                                          ? _kIndigoAccent
                                          : FuntaColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    _savedSortSubtitle(option),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_savedSortOption == option)
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 20,
                                color: _kIndigoAccent,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (option != _SavedSortOption.values.last)
                    const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        );
      },
    );
    if (chosen != null && chosen != _savedSortOption && mounted) {
      setState(() => _savedSortOption = chosen);
    }
  }

  Widget _buildSavedSortAndSyncRow({required int totalCount}) {
    final service = ActiveTripProgressService.instance;
    final isSyncing = service.isSyncingSavedTrips;

    return Row(
      children: [
        Expanded(
          child: Text(
            '$totalCount ${totalCount == 1 ? 'saved plan' : 'saved plans'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ),
        Material(
          color: FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: _showSavedSortSheet,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.sort_rounded,
                    size: 16,
                    color: _kIndigoAccent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Sort: ${_savedSortLabel(_savedSortOption)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: 'Sync saved plans across devices',
          child: Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: isSyncing ? null : () => _refreshAll(showSyncToast: true),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSyncing)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _kIndigoAccent,
                        ),
                      )
                    else
                      const Icon(
                        Icons.sync_rounded,
                        size: 16,
                        color: _kIndigoAccent,
                      ),
                    const SizedBox(width: 5),
                    Text(
                      isSyncing ? 'Syncing' : 'Sync',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _kIndigoAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _savedSnapshotMetaLabel(SavedTripSnapshot snap) {
    final cost = snap.costLabel.trim();
    final hasRealCost =
        cost.isNotEmpty && cost != 'Build From Scratch' && cost != 'Custom';
    final transportShort = _shortTransportLabel(snap.transport);
    if (hasRealCost) {
      return snap.isCustom
          ? 'Custom · Est. $cost · $transportShort'
          : 'Est. $cost · $transportShort';
    }
    return snap.isCustom
        ? 'Build From Scratch · $transportShort'
        : 'Est. $cost · $transportShort';
  }

  Future<void> _confirmAndDeleteSavedRoute({
    required String title,
    required String subtitle,
    SavedTripSnapshot? snapshot,
    String? repoTripId,
  }) async {
    final confirmed = await FuntaPopupDialog.showWarning(
      context,
      title: 'Delete Saved Trip?',
      description:
          'Remove "$title" from your Saved tab? You can always bookmark or save it again later.',
      headerBadgeText: 'Saved Trips',
      statusPillText: 'Remove from Saved',
      primaryButtonText: 'Yes, Delete',
      secondaryButtonText: 'Cancel',
      contextCard: FuntaPopupContextCard(
        icon: Icons.delete_outline_rounded,
        title: title,
        subtitle: subtitle,
      ),
    );
    if (confirmed != true || !mounted) return;

    if (snapshot != null) {
      ActiveTripProgressService.instance.removeSavedTrip(snapshot.id);
    }
    if (repoTripId != null && _trips.any((t) => t.id == repoTripId)) {
      setState(() {
        _trips = _trips.where((t) => t.id != repoTripId).toList();
      });
    }
    widget.onTripsChanged?.call();
    if (mounted) {
      showFuntaToast(context, 'Removed "$title" from Saved.');
    }
  }

  Widget _buildSavedCityFilterRow(
    List<String> availableCities,
    String effectiveCityFilter,
  ) {
    final filterItems = ['All Cities', ...availableCities];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filterItems.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final city = filterItems[idx];
          final active =
              effectiveCityFilter.toLowerCase() == city.toLowerCase();
          return Material(
            color: active ? _kIndigoAccent : FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () {
                if (effectiveCityFilter.toLowerCase() == city.toLowerCase()) {
                  return;
                }
                setState(() {
                  _selectedSavedCity = city;
                });
              },
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: active
                        ? _kIndigoAccent
                        : FuntaColors.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  city,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active
                        ? FuntaColors.onPrimary
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _shortTransportLabel(String transport) {
    final lower = transport.toLowerCase();
    if (lower.contains('car') || lower.contains('driv')) return 'Drive';
    if (lower.contains('cycl') || lower.contains('bike')) return 'Cycling';
    if (lower.contains('walk')) return 'Walking';
    return 'Transit';
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Text(
        'My Trips',
        style: TextStyle(
          fontSize: 24,
          height: 1.2,
          letterSpacing: -0.5,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onSurface,
        ),
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F1FC),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            _buildSegmentedTab(_TripTab.upcoming, 'Upcoming'),
            _buildSegmentedTab(_TripTab.completed, 'Completed'),
            _buildSegmentedTab(_TripTab.saved, 'Saved'),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedTab(_TripTab tab, String label) {
    final isActive = _activeTab == tab;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (_activeTab == tab) return;
            setState(() => _activeTab = tab);
          },
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isActive ? _kIndigoAccent : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive
                    ? FuntaColors.onPrimary
                    : FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeading({
    required String title,
    String? trailing,
    Color? trailingColor,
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
              fontSize: 17.5,
              height: 1.3,
              letterSpacing: -0.3,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          Text(
            trailing,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: trailingColor ?? FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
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
            Color(0xFF4236DF),
            Color(0xFF5348F5),
            Color(0xFF5E52FA),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.primary.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.play_circle_outline_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'In Progress · Auto-saved',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  loopLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCustom
                                ? Icons.tune_rounded
                                : Icons.auto_awesome_rounded,
                            size: 12.5,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isCustom ? 'Build From Scratch' : 'Picked For You',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      inProgress.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        height: 1.2,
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
                          color: Color(0xE6FFFFFF),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Start & end at $hotel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xE6FFFFFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: inProgress.progressRatio.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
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
              color: Color(0xF0FFFFFF),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),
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
                    color: Color(0xD9FFFFFF),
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
                    constraints: const BoxConstraints(minHeight: 40),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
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

  Widget _buildLatestCompletedCard(_CompletedSnapshotRecord record) {
    void onViewRecap() {
      if (record.multiDay != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TripCompletedScreen(
              tripName: record.multiDay!.tripName,
              hotel: record.multiDay!.hotel,
              transport: record.multiDay!.transport,
              dayPlans: record.multiDay!.dayPlans,
              visitedMap: record.multiDay!.visitedMap,
              isCustomTrip: record.multiDay!.isCustomTrip,
            ),
          ),
        );
      } else if (record.singleDay != null) {
        final s = record.singleDay!;
        final stops = s.stops
            .map((st) => SingleDayCompletedStop(
                  id: st.id,
                  name: st.name,
                  area: st.area,
                  time: st.time,
                  imageAsset: st.imageAsset,
                ))
            .toList();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SingleDayTripCompletedScreen(
              tripName: s.tripName,
              hotel: s.hotel,
              transport: s.transport,
              distLabel: s.distLabel,
              stops: stops,
              visitedIds: s.visitedIds,
              isCustom: s.isCustom,
            ),
          ),
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TripCompletedScreen(
              tripName: record.tripName,
              hotel: record.hotel,
            ),
          ),
        );
      }
    }

    return _buildHeroRouteCard(
      imageAsset: record.imageAsset,
      topLeftIcon: Icons.check_circle_outline_rounded,
      topLeftLabel: 'Completed',
      topRightLabel: record.typeLabel,
      title: record.tripName,
      subtitle: 'Start & end at ${record.hotel}',
      stat1Value: record.stopsValue,
      stat1Caption: 'Visited',
      stat2Value: record.distanceValue,
      stat2Caption: 'Loop Done',
      stat3Value: record.isCustom ? 'Custom' : 'Picked',
      stat3Caption: 'Plan Mode',
      footerIcon: Icons.calendar_today_rounded,
      footerLabel: record.dateLabel,
      ctaLabel: 'View Recap',
      onCtaTap: onViewRecap,
    );
  }

  Widget _buildSavedSnapshotHeroCard(SavedTripSnapshot snap) {
    final hotelShort = snap.hotel.split(',').first.trim();
    final loopLabel = '${snap.totalDays}-Day Loop';
    final cost = snap.costLabel.trim();
    final hasRealCost =
        cost.isNotEmpty && cost != 'Build From Scratch' && cost != 'Custom';
    return _buildHeroRouteCard(
      imageAsset: snap.imageAsset,
      topLeftIcon: Icons.bookmark_border_rounded,
      topLeftLabel: 'Saved Route',
      topRightLabel: loopLabel,
      title: snap.tripName,
      subtitle: 'Start & end at $hotelShort',
      stat1Value: '${snap.stopsCount} Stops',
      stat1Caption: snap.isCustom ? 'Custom Picks' : 'Top Picks',
      stat2Value: snap.distanceLabel,
      stat2Caption: 'Shortest Loop',
      stat3Value: hasRealCost ? cost : (snap.isCustom ? 'Custom' : cost),
      stat3Caption: hasRealCost
          ? 'Est. Cost'
          : (snap.isCustom ? 'Plan Mode' : 'Est. Cost'),
      footerIcon: Icons.directions_transit_rounded,
      footerLabel: '${snap.transport} · Ready',
      ctaLabel: 'Use Route',
      onDeleteTap: () => _confirmAndDeleteSavedRoute(
        title: snap.tripName,
        subtitle: '$loopLabel · $hotelShort',
        snapshot: snap,
      ),
      onCtaTap: () => _openSavedSnapshot(snap),
    );
  }

  Widget _buildSavedRepoHeroCard(TripModel trip) {
    final isMulti = trip.destinationCount > 4;
    final days = isMulti ? 3 : 1;
    final cityShort = trip.city.split(',').first.trim();
    return _buildHeroRouteCard(
      imageAsset: funtaCoverAssetForCity(trip.city),
      topLeftIcon: Icons.bookmark_border_rounded,
      topLeftLabel: 'Saved Route',
      topRightLabel: '$days-Day Loop',
      title: trip.title,
      subtitle: 'Start & end in $cityShort',
      stat1Value: '${trip.destinationCount} Stops',
      stat1Caption: 'Saved Stops',
      stat2Value: '${trip.totalDistanceKm.toStringAsFixed(1)} km',
      stat2Caption: 'Shortest Loop',
      stat3Value: trip.status,
      stat3Caption: 'Plan Status',
      footerIcon: Icons.calendar_today_rounded,
      footerLabel: trip.dateRange,
      ctaLabel: 'Use Route',
      onDeleteTap: () => _confirmAndDeleteSavedRoute(
        title: trip.title,
        subtitle: '$days-Day Loop · $cityShort',
        repoTripId: trip.id,
      ),
      onCtaTap: () => _openPresetOrDynamicRoute(
        isMulti: isMulti,
        totalDays: days,
        tripName: trip.title,
        hotel: trip.hotel.trim().isNotEmpty ? trip.hotel : trip.city,
        destination: trip.city,
        transport: trip.transport,
      ),
    );
  }

  Widget _buildHeroRouteCard({
    required String imageAsset,
    required IconData topLeftIcon,
    required String topLeftLabel,
    required String topRightLabel,
    required String title,
    required String subtitle,
    required String stat1Value,
    required String stat1Caption,
    required String stat2Value,
    required String stat2Caption,
    required String stat3Value,
    required String stat3Caption,
    required IconData footerIcon,
    required String footerLabel,
    required String ctaLabel,
    VoidCallback? onDeleteTap,
    required VoidCallback onCtaTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 186,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFF2F2F42),
                  child: FuntaSmartImage(
                    imageAsset,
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
                        Color(0x140F0F20),
                        Color(0x3D0F0F20),
                        Color(0xE60F0F20),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          topLeftIcon,
                          size: 13.5,
                          color: _kIndigoAccent,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          topLeftLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _kIndigoAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _kIndigoAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.loop_rounded,
                          size: 13.5,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          topRightLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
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
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20.5,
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
                            color: Color(0xE6FFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xE6FFFFFF),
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
                Row(
                  children: [
                    Expanded(
                      child: _buildStatBox(
                        value: stat1Value,
                        caption: stat1Caption,
                        valueColor: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatBox(
                        value: stat2Value,
                        caption: stat2Caption,
                        valueColor: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatBox(
                        value: stat3Value,
                        caption: stat3Caption,
                        valueColor: _kIndigoAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            footerIcon,
                            size: 17,
                            color: _kIndigoAccent,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              footerLabel,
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
                    const SizedBox(width: 8),
                    if (onDeleteTap != null) ...[
                      Tooltip(
                        message: 'Delete saved trip',
                        child: Material(
                          color: FuntaColors.errorContainer
                              .withValues(alpha: 0.45),
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: onDeleteTap,
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: FuntaColors.error,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Material(
                      color: _kIndigoAccent,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: onCtaTap,
                        borderRadius: BorderRadius.circular(999),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 42),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  ctaLabel,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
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

  Widget _buildStatBox({
    required String value,
    required String caption,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F5FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.25,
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
            textAlign: TextAlign.center,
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

  _CompletedSnapshotRecord _recordFromApiTrip(TripModel trip) {
    final hotelShort = trip.hotel.trim().isNotEmpty
        ? trip.hotel.split(',').first.trim()
        : trip.city.split(',').first.trim();
    return _CompletedSnapshotRecord(
      id: 'api-${trip.id}',
      tripName: trip.title,
      hotel: hotelShort,
      typeLabel: '${trip.durationShort} Loop',
      stopsValue: '${trip.destinationCount} Stops',
      distanceValue: '${trip.totalDistanceKm.toStringAsFixed(1)} km',
      dateLabel: trip.dateRange,
      imageAsset: trip.imageAsset ?? funtaCoverAssetForCity(trip.city),
      isCustom: trip.isCustom,
      isMulti: trip.isMultiDay,
      totalDays: trip.durationDays,
      completedAtMs: trip.completedAtMs,
    );
  }

  Widget _buildSavedCircularFlowCard(_SavedCircularFlowData flow) {
    return _buildCompactTripCard(
      imageAsset: flow.imageAsset,
      title: flow.title,
      isCustom: flow.isCustom,
      pickedBadgeIcon: Icons.auto_awesome_rounded,
      originLine: '${flow.origin} · ${flow.durationShort}',
      statsLine: flow.statsLabel,
      metaLine: flow.metaLabel,
      metaColor: flow.isCustom && flow.savedSnapshot == null
          ? FuntaColors.onSurfaceVariant
          : _kIndigoAccent,
      metaBold: !flow.isCustom || flow.savedSnapshot != null,
      onDeleteTap: () => _confirmAndDeleteSavedRoute(
        title: flow.title,
        subtitle: '${flow.origin} · ${flow.durationShort}',
        snapshot: flow.savedSnapshot,
        repoTripId: flow.repoTripId,
      ),
      onArrowTap: () {
        if (flow.savedSnapshot != null) {
          _openSavedSnapshot(flow.savedSnapshot!);
          return;
        }
        final fallbackCity =
            (flow.destination ?? 'Jakarta, Indonesia').split(',').first.trim();
        _openPresetOrDynamicRoute(
          isMulti: flow.isMulti,
          totalDays: flow.totalDays,
          tripName: flow.title,
          hotel: flow.hotelFull ??
              (fallbackCity.isNotEmpty
                  ? '${flow.origin}, $fallbackCity'
                  : flow.origin),
          destination: flow.destination ?? 'Jakarta, Indonesia',
          transport: flow.transport ?? 'Public Transportation',
          departureTime: flow.departureTime ?? '08:00',
          returnTime: flow.returnTime,
        );
      },
    );
  }

  Widget _buildCompactTripCard({
    required String imageAsset,
    required String title,
    required bool isCustom,
    required IconData pickedBadgeIcon,
    required String originLine,
    required String statsLine,
    required String metaLine,
    required Color metaColor,
    required bool metaBold,
    VoidCallback? onReplayTap,
    VoidCallback? onDeleteTap,
    required VoidCallback onArrowTap,
  }) {
    final badgeBg =
        isCustom ? const Color(0xFFFFE7BE) : const Color(0xFFECEAFF);
    final badgeFg = isCustom ? FuntaColors.tertiaryInk : _kIndigoAccent;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: FuntaShadows.soft,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 88,
              height: 88,
              child: ColoredBox(
                color: FuntaColors.surfaceContainerLow,
                child: FuntaSmartImage(
                  imageAsset,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCustom ? Icons.tune_rounded : pickedBadgeIcon,
                            size: 12.5,
                            color: badgeFg,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isCustom ? 'Custom' : 'Picked',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: badgeFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.trip_origin,
                      size: 13,
                      color: _kIndigoAccent,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        originLine,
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
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statsLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            metaLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  metaBold ? FontWeight.w600 : FontWeight.w500,
                              color: metaColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onReplayTap != null) ...[
                      const SizedBox(width: 8),
                      Material(
                        color: FuntaColors.surfaceContainerLow,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onReplayTap,
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.replay_rounded,
                              size: 18,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (onDeleteTap != null) ...[
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Delete saved trip',
                        child: Material(
                          color: FuntaColors.errorContainer
                              .withValues(alpha: 0.45),
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: onDeleteTap,
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: FuntaColors.error,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Material(
                      color: _kIndigoAccent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onArrowTap,
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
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
              child: FuntaSmartImage(
                copy.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.explore_outlined,
                    size: 40,
                    color: FuntaColors.primary,
                  ),
                ),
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
                onTap: _openPlanFirstTrip,
                borderRadius: BorderRadius.circular(999),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          copy.primaryIcon,
                          size: 20,
                          color: FuntaColors.onPrimary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            copy.primaryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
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
                onTap: _activeTab == _TripTab.completed
                    ? () => setState(() => _activeTab = _TripTab.upcoming)
                    : _openExplore,
                borderRadius: BorderRadius.circular(999),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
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
                        Flexible(
                          child: Text(
                            copy.secondaryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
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

  Widget _buildUserTripCard(TripModel trip) {
    final isCompleted = trip.status.toLowerCase() == 'completed';
    final hotelShort = trip.hotel.trim().isNotEmpty
        ? trip.hotel.split(',').first.trim()
        : trip.city;

    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
          ),
          boxShadow: FuntaShadows.soft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 88,
                height: 88,
                child: ColoredBox(
                  color: FuntaColors.surfaceContainerLow,
                  child: FuntaSmartImage(
                    trip.imageAsset ?? funtaCoverAssetForCity(trip.city),
                    fit: BoxFit.cover,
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
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECEAFF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Completed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _kIndigoAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$hotelShort · ${trip.durationLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openPresetOrDynamicRoute(
                            isMulti: trip.isMultiDay,
                            totalDays: trip.durationDays,
                            tripName: trip.title,
                            hotel: trip.hotel.trim().isNotEmpty
                                ? trip.hotel
                                : trip.city,
                            destination: trip.city,
                            transport: trip.transport,
                          ),
                          icon: const Icon(Icons.loop_rounded,
                              size: 14, color: _kIndigoAccent),
                          label: const Text('Loop',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _kIndigoAccent)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _kIndigoAccent),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => TripCompletedScreen(
                                  tripName: trip.title,
                                  hotel: trip.hotel.trim().isNotEmpty
                                      ? trip.hotel
                                      : trip.city,
                                  transport: trip.transport,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.arrow_forward_rounded,
                              size: 14, color: Colors.white),
                          label: const Text('Next',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _kIndigoAccent,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            minimumSize: Size.zero,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999)),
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

    return _buildCompactTripCard(
      imageAsset: trip.imageAsset ?? funtaCoverAssetForCity(trip.city),
      title: trip.title,
      isCustom: trip.isCustom,
      pickedBadgeIcon: Icons.route_rounded,
      originLine: '$hotelShort · ${trip.durationLabel}',
      statsLine:
          '${trip.destinationCount} Stops · ${trip.totalDistanceKm.toStringAsFixed(1)} km',
      metaLine: '${trip.status} · ${trip.dateRange}',
      metaColor: _kIndigoAccent,
      metaBold: true,
      onArrowTap: () => _openPresetOrDynamicRoute(
        isMulti: trip.isMultiDay,
        totalDays: trip.durationDays,
        tripName: trip.title,
        hotel: trip.hotel.trim().isNotEmpty ? trip.hotel : trip.city,
        destination: trip.city,
        transport: trip.transport,
      ),
    );
  }
}
