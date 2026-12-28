import 'package:material_ui/material_ui.dart';
import '../data/multi_day_guide_catalog.dart';
import '../models/multi_day_models.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import '../utils/multi_day_formatters.dart';
import '../widgets/multi_day/multi_day_shared_widgets.dart';
import 'live_route_navigation_screen.dart';
import 'plan_first_trip_screen.dart';
import 'trip_completed_screen.dart';

export '../models/multi_day_models.dart' show ActiveTripStop, ActiveTripDayPlan;

class _MultiActiveTransportMeta {
  final FuntaTransportKey key;
  final String headerLabel;
  final String costSubtitle;
  final String costLabel;
  final String connectorLabel;
  final IconData icon;
  final double timeMultiplier;
  final bool useParkingMonogram;

  const _MultiActiveTransportMeta({
    required this.key,
    required this.headerLabel,
    required this.costSubtitle,
    required this.costLabel,
    required this.connectorLabel,
    required this.icon,
    required this.timeMultiplier,
    this.useParkingMonogram = false,
  });
}

const Map<FuntaTransportKey, _MultiActiveTransportMeta>
    _kMultiActiveTransportMeta = {
  FuntaTransportKey.transit: _MultiActiveTransportMeta(
    key: FuntaTransportKey.transit,
    headerLabel: 'Transit',
    costSubtitle: 'Entry tickets + public transit',
    costLabel: 'Public Transit',
    connectorLabel: 'Public Transit',
    icon: Icons.directions_transit_rounded,
    timeMultiplier: 1.0,
  ),
  FuntaTransportKey.driving: _MultiActiveTransportMeta(
    key: FuntaTransportKey.driving,
    headerLabel: 'Driving',
    costSubtitle: 'Entry tickets + est. parking',
    costLabel: 'Parking',
    connectorLabel: 'Private Car / Driving',
    icon: Icons.directions_car_rounded,
    timeMultiplier: 0.85,
    useParkingMonogram: true,
  ),
  FuntaTransportKey.walking: _MultiActiveTransportMeta(
    key: FuntaTransportKey.walking,
    headerLabel: 'Walking',
    costSubtitle: 'Entry tickets · Free on foot',
    costLabel: 'Walking',
    connectorLabel: 'Walking',
    icon: Icons.directions_walk_rounded,
    timeMultiplier: 2.5,
  ),
  FuntaTransportKey.cycling: _MultiActiveTransportMeta(
    key: FuntaTransportKey.cycling,
    headerLabel: 'Cycling',
    costSubtitle: 'Entry tickets · Free by bike',
    costLabel: 'Cycling',
    connectorLabel: 'Cycling',
    icon: Icons.directions_bike_rounded,
    timeMultiplier: 1.5,
  ),
};

_MultiActiveTransportMeta _getTransportMeta(String mode) {
  return _kMultiActiveTransportMeta[resolveMultiDayTransportKey(mode)]!;
}

class ActiveMultiDayTripScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final String departureTime;
  final List<ActiveTripDayPlan>? dayPlans;
  final bool isCustomTrip;
  final int initialDayIdx;
  final Map<String, bool>? initialVisitedMap;
  final VoidCallback? onBack;
  final VoidCallback? onFinishTrip;
  final VoidCallback? onSaveExit;

  const ActiveMultiDayTripScreen({
    super.key,
    this.tripName = 'Jakarta Adventure',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.departureTime = '08:00',
    this.dayPlans,
    this.isCustomTrip = false,
    this.initialDayIdx = 0,
    this.initialVisitedMap,
    this.onBack,
    this.onFinishTrip,
    this.onSaveExit,
  });

  @override
  State<ActiveMultiDayTripScreen> createState() =>
      _ActiveMultiDayTripScreenState();
}

class _ActiveMultiDayTripScreenState extends State<ActiveMultiDayTripScreen> {
  int _activeDayIdx = 0;
  bool _hasSavedUpdate = false;
  final Map<String, bool> _visitedMap = <String, bool>{};

  @override
  void initState() {
    super.initState();
    if (_plans.isNotEmpty) {
      _activeDayIdx = widget.initialDayIdx.clamp(0, _plans.length - 1);
    }
    if (widget.initialVisitedMap != null) {
      _visitedMap.addAll(widget.initialVisitedMap!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _persistProgress();
      }
    });
  }

  void _persistProgress() {
    ActiveTripProgressService.instance.saveMultiDayProgress(
      tripName: widget.tripName,
      hotel: widget.hotel,
      transport: widget.transport,
      departureTime: widget.departureTime,
      dayPlans: _plans,
      isCustomTrip: widget.isCustomTrip,
      activeDayIdx: _activeDayIdx,
      visitedMap: _visitedMap,
    );
  }

  List<ActiveTripDayPlan> get _plans =>
      (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
          ? widget.dayPlans!
          : (widget.isCustomTrip
              ? kMultiDayCuratedFallbackPlans
              : kMultiDayClassicFallbackPlans);

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        tripName: widget.tripName,
        stopIds: _plans.expand((p) => p.stops.map((s) => s.id)).toList(),
      );

  String _stopFee(String id) =>
      resolveMultiDayStopFee(id, isCustomTrip: widget.isCustomTrip);

  MultiDayTransitGuide _transitGuideForLeg({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) =>
      resolveMultiDayTransitGuide(
        toId: toId,
        fromId: fromId,
        fromName: fromName,
        toName: toName,
        hotel: widget.hotel,
        city: _inferredCity,
        isCustomTrip: widget.isCustomTrip,
      );

  ActiveTripDayPlan get _activePlan =>
      _plans[_activeDayIdx.clamp(0, _plans.length - 1)];

  int get _totalStops {
    int count = 0;
    for (final p in _plans) {
      count += p.stops.length;
    }
    return count;
  }

  int get _doneStops {
    int done = 0;
    for (int d = 0; d < _plans.length; d++) {
      for (final s in _plans[d].stops) {
        if (_visitedMap['$d-${s.id}'] == true) done++;
      }
    }
    return done;
  }

  int get _progressPct {
    final total = _totalStops;
    if (total == 0) return 0;
    return ((_doneStops / total) * 100).round();
  }

  double get _totalDist => _plans.fold(0.0, (sum, plan) => sum + plan.distKm);

  bool _isDayComplete(int dayIdx) {
    final stops = _plans[dayIdx].stops;
    if (stops.isEmpty) return false;
    return stops.every((s) => _visitedMap['$dayIdx-${s.id}'] == true);
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(milliseconds: 2000),
        ),
      );
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _toggleStop(ActiveTripStop stop) {
    final key = '$_activeDayIdx-${stop.id}';
    final nextDone = !(_visitedMap[key] ?? false);
    setState(() {
      _visitedMap[key] = nextDone;
      _hasSavedUpdate = true;
    });
    _persistProgress();
    _showToast(
      nextDone ? 'Checked in at ${stop.name}' : 'Marked ${stop.name} upcoming',
    );
  }

  void _toggleCompleteDay() {
    final allDone = _isDayComplete(_activeDayIdx);
    final stops = _activePlan.stops;
    setState(() {
      for (final s in stops) {
        _visitedMap['$_activeDayIdx-${s.id}'] = !allDone;
      }
      _hasSavedUpdate = true;
    });
    _persistProgress();
    _showToast(
      allDone
          ? 'Reset Day ${_activePlan.day} stops'
          : 'Completed all Day ${_activePlan.day} stops!',
    );
  }

  _MultiActiveTransportMeta get _transportMeta =>
      _getTransportMeta(widget.transport);

  int _scaleLegMinutes(int baseMins) =>
      (baseMins * _transportMeta.timeMultiplier).round().clamp(4, 180);

  int _legMinutesForLeg(
    ActiveTripDayPlan plan,
    int legIdx,
    bool isReturn,
  ) {
    final city = _inferredCity;
    if (SmartLoopService.isJakartaContext(city: city) || plan.stops.isEmpty) {
      final modeKey = _transportMeta.key;
      if (isReturn) {
        return switch (modeKey) {
          FuntaTransportKey.walking => 31,
          FuntaTransportKey.cycling => 18,
          FuntaTransportKey.transit => 14,
          FuntaTransportKey.driving => 12,
        };
      }
      final baseLegMins =
          (plan.transitMin ~/ (plan.stops.length + 1)).clamp(7, 90);
      if (widget.isCustomTrip && plan.day == 1 && plan.stops.length == 4) {
        return switch (modeKey) {
          FuntaTransportKey.walking => 20,
          FuntaTransportKey.cycling => 12,
          FuntaTransportKey.transit => 9,
          FuntaTransportKey.driving => 8,
        };
      }
      return _scaleLegMinutes(baseLegMins);
    }
    final origin = SmartLoopService.resolveOriginCoords(widget.hotel, city);
    final fromCoord = legIdx <= 0
        ? origin
        : SmartLoopService.resolveStopCoords(
            plan.stops[legIdx - 1].id,
            area: plan.stops[legIdx - 1].area,
            city: city,
          );
    final toCoord = isReturn
        ? origin
        : SmartLoopService.resolveStopCoords(
            plan.stops[legIdx].id,
            area: plan.stops[legIdx].area,
            city: city,
          );
    final km = FuntaLocationService.haversineDistanceKm(
          fromCoord.lat,
          fromCoord.lng,
          toCoord.lat,
          toCoord.lng,
        ) *
        1.28;
    final speed = SmartLoopService.speedKmhForMode(widget.transport);
    return ((km / speed) * 60).round().clamp(5, 180);
  }

  ({int tickets, int transit, int total}) _calcPlanCost(
    ActiveTripDayPlan plan,
  ) {
    final city = _inferredCity;
    final modeKey = _transportMeta.key;
    int tickets = 0;
    int transit = 0;
    for (int i = 0; i < plan.stops.length; i++) {
      final s = plan.stops[i];
      tickets += MultiDayFormatters.parseRupiah(_stopFee(s.id));
      if (modeKey == FuntaTransportKey.transit) {
        final prev = i == 0 ? null : plan.stops[i - 1];
        final guide = _transitGuideForLeg(
          fromId: prev?.id ?? 'hotel',
          toId: s.id,
          fromName: prev?.name ?? widget.hotel,
          toName: s.name,
        );
        transit += MultiDayFormatters.parseRupiah(guide.price);
      } else if (modeKey == FuntaTransportKey.driving) {
        transit += resolveMultiDayParkingFeeIdr(
          s.id,
          city: city,
          travelMode: widget.transport,
        );
      }
    }
    if (modeKey == FuntaTransportKey.transit && plan.stops.isNotEmpty) {
      final last = plan.stops.last;
      final returnGuide = _transitGuideForLeg(
        fromId: last.id,
        toId: 'return',
        fromName: last.name,
        toName: widget.hotel,
      );
      transit += MultiDayFormatters.parseRupiah(returnGuide.price);
    }
    return (tickets: tickets, transit: transit, total: tickets + transit);
  }

  void _handleSaveAndExit() {
    setState(() => _hasSavedUpdate = true);
    _persistProgress();
    if (widget.onSaveExit != null) {
      widget.onSaveExit!();
    } else {
      _showToast('Progress saved! Resume anytime from Home or My Trips.');
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _openLiveRoute({int focusedLeg = 0}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => LiveRouteNavigationScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          dayPlans: _plans,
          initialDayIdx: _activeDayIdx,
          initialLegIdx: focusedLeg,
          isCustomTrip: widget.isCustomTrip,
          onSelectionChanged: (dayIdx, legIdx) {
            if (!mounted) return;
            setState(() {
              _activeDayIdx = dayIdx;
            });
            _persistProgress();
          },
          onCheckInStop: (dayIdx, stopId) {
            if (!mounted) return;
            setState(() {
              _visitedMap['$dayIdx-$stopId'] = true;
              _hasSavedUpdate = true;
            });
            _persistProgress();
            _showToast('Checked in stop!');
          },
          onBack: () => Navigator.of(routeCtx).pop(),
          onFinishTrip: () {
            Navigator.of(routeCtx).pop();
            _openTripCompleted();
          },
        ),
      ),
    );
  }

  void _openTripCompleted() {
    ActiveTripProgressService.instance.markMultiDayCompleted();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (completedCtx) => TripCompletedScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          dayPlans: _plans,
          visitedMap: Map<String, bool>.from(_visitedMap),
          isCustomTrip: widget.isCustomTrip,
          onBack: () {
            Navigator.of(completedCtx).pop();
            if (mounted) {
              _persistProgress();
            }
          },
          onMyTrips: () {
            Navigator.of(completedCtx).pop();
            if (widget.onFinishTrip != null) {
              widget.onFinishTrip!();
            } else {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
          onPlanNextTrip: () {
            Navigator.of(completedCtx).push(
              MaterialPageRoute<void>(
                builder: (_) => const PlanFirstTripScreen(
                  isFirstTrip: false,
                  initialTripName: 'My Next Adventure',
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openLiveMap({int focusedLeg = 0}) {
    _openLiveRoute(focusedLeg: focusedLeg);
  }

  int _nextUnvisitedDayLegIdx() {
    final stops = _activePlan.stops;
    for (int i = 0; i < stops.length; i++) {
      if (_visitedMap['$_activeDayIdx-${stops[i].id}'] != true) return i;
    }
    return stops.length;
  }

  Future<void> _openGoogleMapsDayRoute() async {
    final stops = _activePlan.stops;
    await launchGoogleMapsCircularRoute(
      context,
      hotel: widget.hotel,
      stops: stops.map((s) => (id: s.id, name: s.name)).toList(),
      transport: widget.transport,
      activeLegIdx: _nextUnvisitedDayLegIdx(),
      city: _inferredCity,
    );
  }

  Future<void> _openGoogleMapsLeg(int legIdx) async {
    final stops = _activePlan.stops;
    if (stops.isEmpty) {
      await _openGoogleMapsDayRoute();
      return;
    }
    final isReturn = legIdx >= stops.length;
    final fromStop = legIdx <= 0 ? null : stops[legIdx - 1];
    final toStop = isReturn ? null : stops[legIdx];

    await launchGoogleMapsLeg(
      context,
      fromId: fromStop == null ? 'hotel' : fromStop.id,
      fromName: fromStop == null ? widget.hotel : fromStop.name,
      toId: toStop == null ? 'hotel' : toStop.id,
      toName: toStop == null ? widget.hotel : toStop.name,
      transport: widget.transport,
      city: _inferredCity,
    );
  }

  void _openFinishDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: FuntaColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: FuntaColors.primaryFixed,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.task_alt_rounded,
              size: 28,
              color: FuntaColors.primary,
            ),
          ),
          title: Text(
            _progressPct == 100 ? 'Trip Completed!' : 'Wrap Up Your Trip?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          content: Text(
            'You visited $_doneStops of $_totalStops stops across ${_plans.length} days (${_totalDist.toStringAsFixed(1)} km total loop).',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Keep Going'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                _openTripCompleted();
              },
              style: FilledButton.styleFrom(
                backgroundColor: FuntaColors.primaryContainer,
                foregroundColor: FuntaColors.onPrimaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Done & Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final plan = _activePlan;
    final dayDone = plan.stops
        .where((s) => _visitedMap['$_activeDayIdx-${s.id}'] == true)
        .length;
    final allDayDone = _isDayComplete(_activeDayIdx);
    final modeMeta = _transportMeta;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Header
              Container(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _handleBack,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: FuntaColors.onSurface,
                            size: 22,
                          ),
                          tooltip: widget.isCustomTrip
                              ? 'Back to Itinerary'
                              : 'Back to Picked For You',
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                widget.isCustomTrip
                                    ? 'Active Custom Trip'
                                    : 'Active Multi-Day Trip',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                '${widget.tripName} · ${modeMeta.headerLabel}',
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Live',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24, 16, 24, 148 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroProgressCard(),
                      const SizedBox(height: 16),
                      _buildCostSummaryCard(plan),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Day ${plan.day} · ${plan.theme}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _toggleCompleteDay,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              allDayDone ? 'Reset Day' : 'Mark Day Done',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildSegmentedDayBar(
                        onTap: (idx) {
                          setState(() {
                            _activeDayIdx = idx;
                            _hasSavedUpdate = true;
                          });
                          _persistProgress();
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildStartAnchorCard(),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Today's Check-In Stops",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            '$dayDone of ${plan.stops.length} visited',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (int i = 0; i < plan.stops.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _buildTransitConnector(
                          labelText: i == 0
                              ? 'Stay → Stop 1'
                              : 'Stop $i → Stop ${i + 1}',
                          timeText: '${_legMinutesForLeg(plan, i, false)} min',
                          guide: _transitGuideForLeg(
                            fromId: i == 0 ? 'hotel' : plan.stops[i - 1].id,
                            toId: plan.stops[i].id,
                            fromName:
                                i == 0 ? widget.hotel : plan.stops[i - 1].name,
                            toName: plan.stops[i].name,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildStopCheckInCard(plan.stops[i], i),
                      ],
                      const SizedBox(height: 12),
                      _buildTransitConnector(
                        labelText: 'Stop ${plan.stops.length} → Return',
                        timeText:
                            '${_legMinutesForLeg(plan, plan.stops.length, true)} min',
                        guide: _transitGuideForLeg(
                          fromId: plan.stops.isNotEmpty
                              ? plan.stops.last.id
                              : 'return',
                          toId: 'return',
                          fromName: plan.stops.isNotEmpty
                              ? plan.stops.last.name
                              : 'Last Stop',
                          toName: widget.hotel,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildReturnAnchorCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: FuntaColors.surface.withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
              ),
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Day ${_activeDayIdx + 1} of ${_plans.length} · $_doneStops of $_totalStops stops visited',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.cloud_done_rounded,
                        size: 14,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _hasSavedUpdate
                            ? 'Saved · Resume anytime'
                            : (_doneStops == _totalStops && _totalStops > 0
                                ? 'All done · Auto-saved'
                                : 'Auto-saved'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _handleSaveAndExit,
                        icon: const Icon(
                          Icons.pause_circle_outline_rounded,
                          size: 17,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                        label: const Text(
                          'Save & Exit',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: FuntaColors.surfaceContainerLow,
                          side: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => _openLiveMap(),
                        icon: const Icon(
                          Icons.navigation_rounded,
                          size: 17,
                          color: FuntaColors.primary,
                        ),
                        label: const Text(
                          'Live Map',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: FuntaColors.surfaceContainerLowest,
                          side: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _openFinishDialog,
                          style: FilledButton.styleFrom(
                            backgroundColor: FuntaColors.primaryContainer,
                            foregroundColor: FuntaColors.onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            elevation: 4,
                            shadowColor: const Color(0x28202033),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  'Finish Trip',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.task_alt_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroProgressCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14202033),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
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
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.isCustomTrip
                          ? '${_plans.length}-Day Custom Loop'
                          : '${_plans.length}-Day Circular Loop',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$_doneStops / $_totalStops Visited',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Enjoy your ${widget.tripName}',
            style: const TextStyle(
              fontSize: 20,
              height: 1.25,
              letterSpacing: -0.2,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.trip_origin_rounded,
                size: 16,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Circular from ${widget.hotel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overall Trip Progress',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                ),
              ),
              Text(
                '$_progressPct%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: _totalStops > 0 ? _doneStops / _totalStops : 0,
              minHeight: 8,
              backgroundColor: const Color(0x4D0E006A),
              valueColor: const AlwaysStoppedAnimation<Color>(
                FuntaColors.tertiaryFixedDim,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile('${_plans.length} Days', 'Itinerary'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                    '$_doneStops / $_totalStops', 'Stops Done'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  '${_totalDist.toStringAsFixed(1)} km',
                  'Total Loop',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x400E006A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostSummaryCard(ActiveTripDayPlan plan) {
    final dayCost = _calcPlanCost(plan);
    final grandTotal = _plans.fold<int>(
      0,
      (sum, p) => sum + _calcPlanCost(p).total,
    );
    final modeMeta = _transportMeta;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 19,
                  color: FuntaColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estimated Trip Cost',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      modeMeta.costSubtitle,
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
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MultiDayFormatters.formatRupiah(dayCost.total),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  Text(
                    'DAY ${plan.day} EST.',
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildCostMiniTile(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Tickets',
                  value: MultiDayFormatters.formatRupiah(dayCost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCostMiniTile(
                  icon: modeMeta.icon,
                  useParkingMonogram: modeMeta.useParkingMonogram,
                  label: modeMeta.costLabel,
                  value: MultiDayFormatters.formatRupiah(dayCost.transit),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: FuntaColors.primary.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total (${_plans.length} Days Estimate)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onPrimaryFixedVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  MultiDayFormatters.formatRupiah(grandTotal),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostMiniTile({
    required IconData icon,
    required String label,
    required String value,
    bool useParkingMonogram = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (useParkingMonogram)
                const MultiDayParkingMonogram(
                  size: 13,
                  color: FuntaColors.primary,
                )
              else
                Icon(
                  icon,
                  size: 14,
                  color: FuntaColors.primary,
                ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedDayBar({required ValueChanged<int> onTap}) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _plans.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == _activeDayIdx
                        ? FuntaColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: i == _activeDayIdx
                        ? const [
                            BoxShadow(
                              color: Color(0x18202033),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Day ${_plans[i].day}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: i == _activeDayIdx
                              ? FuntaColors.onPrimary
                              : FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      if (_isDayComplete(i)) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: i == _activeDayIdx
                              ? FuntaColors.onPrimary
                              : FuntaColors.primary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStartAnchorCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.hotel_rounded,
              size: 19,
              color: FuntaColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEPART ${widget.departureTime}',
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
                Text(
                  widget.hotel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: _openGoogleMapsDayRoute,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.navigation_outlined,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Route',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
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

  Widget _buildTransitConnector({
    required String labelText,
    required String timeText,
    required MultiDayTransitGuide guide,
  }) {
    final modeMeta = _transportMeta;
    final icon = modeMeta.icon;
    final showPublicDetails = modeMeta.key == FuntaTransportKey.transit;
    final rides = guide.rides;
    final hasMultiRides =
        showPublicDetails && rides != null && rides.length > 1;

    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 2,
              margin: EdgeInsets.symmetric(vertical: showPublicDetails ? 2 : 0),
              decoration: BoxDecoration(
                color: FuntaColors.primary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: hasMultiRides
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.swap_calls_rounded,
                                      size: 12,
                                      color: FuntaColors.onPrimaryFixedVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${rides.length} Rides · ${rides.length - 1} Transfer',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            FuntaColors.onPrimaryFixedVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.tertiaryFixed
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  guide.price,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onTertiaryFixed,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.primaryFixed,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  timeText,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onPrimaryFixedVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          for (int rIdx = 0; rIdx < rides.length; rIdx++) ...[
                            if (rIdx > 0) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 24,
                                  top: 2,
                                  bottom: 2,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.sync_alt_rounded,
                                      size: 13,
                                      color: FuntaColors.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        guide.transferNote ?? 'Transfer',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainerLowest
                                    .withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: FuntaColors.outlineVariant
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    margin: const EdgeInsets.only(top: 1),
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      color: FuntaColors.primaryFixed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${rIdx + 1}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            FuntaColors.onPrimaryFixedVariant,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rides[rIdx].line,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            height: 1.2,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          rides[rIdx].route,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            height: 1.2,
                                            fontWeight: FontWeight.w500,
                                            color: FuntaColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: rides[rIdx].fare == 'Included'
                                          ? FuntaColors.primaryFixed
                                              .withValues(alpha: 0.8)
                                          : FuntaColors.tertiaryFixed
                                              .withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      rides[rIdx].fare,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: rides[rIdx].fare == 'Included'
                                            ? FuntaColors.onPrimaryFixedVariant
                                            : FuntaColors.onTertiaryFixed,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  : showPublicDetails
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: FuntaColors.outlineVariant
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 15,
                                    color: FuntaColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      labelText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FuntaColors.tertiaryFixed
                                          .withValues(alpha: 0.8),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      guide.price,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: FuntaColors.onTertiaryFixed,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    timeText,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                guide.how ?? '',
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.35,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: FuntaColors.outlineVariant
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(icon, size: 15, color: FuntaColors.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: labelText,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' · ${modeMeta.connectorLabel}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: FuntaColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                timeText,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopCheckInCard(ActiveTripStop stop, int idx) {
    final isDone = _visitedMap['$_activeDayIdx-${stop.id}'] == true;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDone
            ? FuntaColors.surfaceContainerLow
            : FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDone
              ? FuntaColors.primary.withValues(alpha: 0.3)
              : FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: isDone
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F202033),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isDone ? FuntaColors.primary : FuntaColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  isDone ? '✓' : '${idx + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isDone
                        ? FuntaColors.onPrimary
                        : FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Stop ${idx + 1} · ${MultiDayFormatters.formatDurationCompact(stop.durationMin)}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDone ? FuntaColors.primary : FuntaColors.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDone
                      ? FuntaColors.primaryFixed
                      : FuntaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isDone ? 'Visited' : 'Upcoming',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isDone
                        ? FuntaColors.onPrimaryFixedVariant
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(
                opacity: isDone ? 0.8 : 1.0,
                child: MultiDayStopThumb(
                  imageAsset: stop.imageAsset,
                  size: 80,
                  borderRadius: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        decorationColor:
                            FuntaColors.primary.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${stop.area} · Open ${stop.hours}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 12,
                            color: FuntaColors.onPrimaryFixedVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _stopFee(stop.id) == 'Free'
                                ? 'Free Entry'
                                : 'Entry ${_stopFee(stop.id)}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Material(
                          color: isDone
                              ? FuntaColors.primary
                              : FuntaColors.primaryFixed,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => _toggleStop(stop),
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 14,
                                    color: isDone
                                        ? FuntaColors.onPrimary
                                        : FuntaColors.onPrimaryFixedVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isDone ? 'Visited' : 'Check In',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDone
                                          ? FuntaColors.onPrimary
                                          : FuntaColors.onPrimaryFixedVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Material(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => _openGoogleMapsLeg(idx),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.directions_rounded,
                                    size: 14,
                                    color: FuntaColors.primary,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Directions',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                ],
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
        ],
      ),
    );
  }

  Widget _buildReturnAnchorCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FuntaColors.tertiaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.flag_rounded,
              size: 19,
              color: FuntaColors.onTertiaryFixed,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isCustomTrip
                      ? 'RETURN LOOP · 18:30'
                      : 'RETURN LOOP · 19:30',
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Back at ${widget.hotel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => _openGoogleMapsLeg(_activePlan.stops.length),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: FuntaColors.primary.withValues(alpha: 0.18),
                  ),
                ),
                child: const Text(
                  'Circular',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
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
