import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/multi_day_guide_catalog.dart';
import '../models/multi_day_models.dart';
import '../services/active_multi_day_trip_service.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import '../utils/multi_day_formatters.dart';
import '../widgets/active_trip_tools_section.dart';
import '../widgets/multi_day/multi_day_shared_widgets.dart';
import '../widgets/trip/active_trip_header.dart';
import '../widgets/trip/active_trip_stop_actions.dart';
import '../widgets/trip/proximity_checkin_dialog.dart';
import '../widgets/trip/trip_cost_summary_card.dart';
import 'live_route_navigation_screen.dart';
import 'plan_first_trip_screen.dart';
import 'trip_completed_screen.dart';
import '../widgets/common/funta_card.dart';
import '../widgets/common/funta_popup_dialog.dart';
import '../widgets/common/funta_toast.dart';

export '../models/multi_day_models.dart' show ActiveTripStop, ActiveTripDayPlan;

class ActiveMultiDayTripScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final String departureTime;
  final List<ActiveTripDayPlan>? dayPlans;
  final bool isCustomTrip;
  final int initialDayIdx;
  final Map<String, bool>? initialVisitedMap;
  final DateTime? startDate;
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
    this.startDate,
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
  final Map<int, int> _delayByDay = <int, int>{};
  late List<ActiveTripDayPlan> _activePlans;
  StreamSubscription<FuntaLivePosition>? _gpsSub;
  FuntaLivePosition? _livePosition;
  bool _isGpsActive = false;
  bool _isRequestingGps = false;
  bool _isShowingProximityDialog = false;
  final Set<String> _promptedProximityKeys = <String>{};

  @override
  void initState() {
    super.initState();
    final source = (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
        ? widget.dayPlans!
        : (widget.isCustomTrip
            ? kMultiDayCuratedFallbackPlans
            : kMultiDayClassicFallbackPlans);
    _activePlans = source
        .map(
          (p) => ActiveTripDayPlan(
            day: p.day,
            theme: p.theme,
            distKm: p.distKm,
            transitMin: p.transitMin,
            stops: List<ActiveTripStop>.from(p.stops),
          ),
        )
        .toList();
    if (_activePlans.isNotEmpty) {
      _activeDayIdx = widget.initialDayIdx.clamp(0, _activePlans.length - 1);
    }
    if (widget.initialVisitedMap != null) {
      _visitedMap.addAll(widget.initialVisitedMap!);
    }
    _initLiveGpsIfPermitted();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _persistProgress();
      }
    });
  }

  @override
  void dispose() {
    _gpsSub?.cancel();
    super.dispose();
  }

  Future<void> _initLiveGpsIfPermitted() async {
    final granted = await FuntaLocationService.instance.hasActivePermission();
    if (!mounted || !granted) return;
    _startLiveGpsStream(requestPermission: false);
  }

  void _startLiveGpsStream({required bool requestPermission}) {
    _gpsSub?.cancel();
    if (mounted) {
      setState(() => _isGpsActive = true);
    }
    _gpsSub = FuntaLocationService.instance
        .watchLivePosition(
          distanceFilterMeters: 20,
          requestPermissionIfNeeded: requestPermission,
        )
        .listen(
          (pos) {
            if (!mounted) return;
            setState(() {
              _livePosition = pos;
              _isGpsActive = true;
            });
            _evaluateProximity(pos);
          },
          onDone: () {
            if (!mounted) return;
            setState(() {
              _isGpsActive = _livePosition != null;
            });
          },
        );
  }

  Future<void> _enableOrRefreshGps() async {
    if (_isRequestingGps) return;
    setState(() => _isRequestingGps = true);
    final result = await FuntaLocationService.instance.getCurrentLocation();
    if (!mounted) return;
    setState(() => _isRequestingGps = false);
    if (result.isSuccess && result.location != null) {
      final live = FuntaLocationService.instance.lastLivePosition ??
          FuntaLivePosition(
            latitude: result.location!.latitude,
            longitude: result.location!.longitude,
            accuracyMeters: result.location!.accuracyMeters ?? 25.0,
            timestamp: DateTime.now(),
          );
      setState(() {
        _livePosition = live;
        _isGpsActive = true;
      });
      _startLiveGpsStream(requestPermission: false);
      _evaluateProximity(live);
    } else {
      final isPermissionOrService =
          result.status == FuntaLocationStatus.permissionDenied ||
              result.status == FuntaLocationStatus.permissionDeniedForever ||
              result.status == FuntaLocationStatus.serviceDisabled;
      if (isPermissionOrService) {
        final isServiceDisabled =
            result.status == FuntaLocationStatus.serviceDisabled;
        final isForever =
            result.status == FuntaLocationStatus.permissionDeniedForever;
        await FuntaPopupDialog.showPermission(
          context,
          title: isServiceDisabled
              ? 'Turn on location services?'
              : 'Enable location access?',
          description: result.message,
          primaryButtonText: (isServiceDisabled || isForever)
              ? 'Open Settings'
              : 'Allow Location',
          onGrant: () {
            if (isServiceDisabled) {
              FuntaLocationService.instance.openLocationSettings();
            } else if (isForever) {
              FuntaLocationService.instance.openAppSettings();
            } else {
              unawaited(_enableOrRefreshGps());
            }
          },
        );
      } else {
        await FuntaPopupDialog.showOffline(
          context,
          title: 'Unable to detect location',
          description: result.message.isNotEmpty
              ? result.message
              : 'Live GPS signal is unavailable right now. Your saved itinerary is still viewable offline.',
          onRetry: () {
            unawaited(_enableOrRefreshGps());
          },
        );
      }
    }
  }

  double? _distanceMetersToStop(ActiveTripStop stop) {
    final pos = _livePosition;
    if (pos == null) return null;
    final coord = SmartLoopService.resolveStopCoords(
      stop.id,
      area: stop.area,
      city: _inferredCity,
    );
    return FuntaLocationService.distanceMeters(
      pos.latitude,
      pos.longitude,
      coord.lat,
      coord.lng,
    );
  }

  ({int dayIdx, ActiveTripStop stop, double distanceMeters})?
      _nearestUnvisitedStop() {
    if (_livePosition == null || _plans.isEmpty) return null;
    final activeIdx = _activeDayIdx.clamp(0, _plans.length - 1);
    final activeStops = _plans[activeIdx].stops;

    ActiveTripStop? bestStop;
    int bestDayIdx = activeIdx;
    double bestMeters = double.infinity;

    for (final stop in activeStops) {
      if (_visitedMap['$activeIdx-${stop.id}'] == true) continue;
      final dist = _distanceMetersToStop(stop);
      if (dist != null && dist < bestMeters) {
        bestMeters = dist;
        bestStop = stop;
        bestDayIdx = activeIdx;
      }
    }

    if (bestStop == null) {
      for (int d = 0; d < _plans.length; d++) {
        for (final stop in _plans[d].stops) {
          if (_visitedMap['$d-${stop.id}'] == true) continue;
          final dist = _distanceMetersToStop(stop);
          if (dist != null && dist < bestMeters) {
            bestMeters = dist;
            bestStop = stop;
            bestDayIdx = d;
          }
        }
      }
    }

    if (bestStop == null || !bestMeters.isFinite) return null;
    return (dayIdx: bestDayIdx, stop: bestStop, distanceMeters: bestMeters);
  }

  void _evaluateProximity(FuntaLivePosition pos) {
    final city = _inferredCity;
    for (int d = 0; d < _plans.length; d++) {
      for (final stop in _plans[d].stops) {
        final key = '$d-${stop.id}';
        final coord = SmartLoopService.resolveStopCoords(
          stop.id,
          area: stop.area,
          city: city,
        );
        final meters = FuntaLocationService.distanceMeters(
          pos.latitude,
          pos.longitude,
          coord.lat,
          coord.lng,
        );
        if (meters > FuntaLocationService.rearmRadiusMeters) {
          _promptedProximityKeys.remove(key);
        }
      }
    }

    final nearest = _nearestUnvisitedStop();
    if (nearest == null) return;
    final key = '${nearest.dayIdx}-${nearest.stop.id}';
    if (nearest.distanceMeters <= FuntaLocationService.checkInRadiusMeters &&
        !_isShowingProximityDialog &&
        !_promptedProximityKeys.contains(key)) {
      unawaited(
        _promptProximityCheckIn(
          nearest.dayIdx,
          nearest.stop,
          nearest.distanceMeters,
        ),
      );
    }
  }

  Future<void> _promptProximityCheckIn(
    int dayIdx,
    ActiveTripStop stop,
    double distMeters,
  ) async {
    final key = '$dayIdx-${stop.id}';
    if (!mounted ||
        _isShowingProximityDialog ||
        _visitedMap[key] == true) {
      return;
    }
    _isShowingProximityDialog = true;
    _promptedProximityKeys.add(key);
    final dayStops = _plans[dayIdx].stops;
    final stopIdx = dayStops.indexWhere((s) => s.id == stop.id);
    final confirmed = await showFuntaProximityCheckInDialog(
      context,
      stopName: stop.name,
      area: stop.area,
      distanceMeters: distMeters,
      imageAsset: stop.imageAsset,
      durationLabel: MultiDayFormatters.formatDurationCompact(stop.durationMin),
      stopNumber: stopIdx >= 0 ? stopIdx + 1 : null,
      totalStops: dayStops.length,
      dayNumber: _plans[dayIdx].day,
    );
    _isShowingProximityDialog = false;
    if (!mounted || !confirmed) return;
    setState(() {
      _visitedMap[key] = true;
      _hasSavedUpdate = true;
    });
    _persistProgress();
    showFuntaToast(context, 'Check-in berhasil di ${stop.name}!');
  }

  int get _activeDelayMin => _delayByDay[_activeDayIdx] ?? 0;

  int _weekdayForDay(int dayIdx) =>
      (widget.startDate ?? DateTime.now()).add(Duration(days: dayIdx)).weekday;

  SmartDaySchedule _computeLiveDaySchedule(int dayIdx) {
    final safeIdx = dayIdx.clamp(0, _activePlans.length - 1);
    return ActiveMultiDayTripService.computeLiveDaySchedule(
      plan: _activePlans[safeIdx],
      city: _inferredCity,
      hotel: widget.hotel,
      transport: widget.transport,
      departureTime: widget.departureTime,
      delayMin: _delayByDay[safeIdx] ?? 0,
      tripWeekday: _weekdayForDay(safeIdx),
      transportMeta: _transportMeta,
      isCustomTrip: widget.isCustomTrip,
    );
  }

  void _shiftDaySchedule(int deltaMin) {
    setState(() {
      _delayByDay[_activeDayIdx] = (_activeDelayMin + deltaMin).clamp(-60, 240);
      _hasSavedUpdate = true;
    });
  }

  void _resetDayScheduleShift() {
    if (_activeDelayMin == 0) return;
    setState(() {
      _delayByDay[_activeDayIdx] = 0;
    });
  }

  ({double distKm, int transitMin}) _recalcDayMetrics(
    List<ActiveTripStop> stops,
  ) =>
      ActiveMultiDayTripService.recalcDayMetrics(
        stops: stops,
        city: _inferredCity,
        hotel: widget.hotel,
        transport: widget.transport,
        departureTime: widget.departureTime,
      );

  void _skipDayStopAt(int idx) {
    final dayIdx = _activeDayIdx;
    final plan = _activePlans[dayIdx];
    if (idx < 0 || idx >= plan.stops.length) return;
    final nextStops = List<ActiveTripStop>.from(plan.stops);
    final removed = nextStops.removeAt(idx);
    final visitedKey = '$dayIdx-${removed.id}';
    final wasVisited = _visitedMap[visitedKey] == true;
    final metrics = _recalcDayMetrics(nextStops);
    setState(() {
      _activePlans[dayIdx] = ActiveTripDayPlan(
        day: plan.day,
        theme: plan.theme,
        distKm: metrics.distKm,
        transitMin: metrics.transitMin,
        stops: nextStops,
      );
      _visitedMap.remove(visitedKey);
      _hasSavedUpdate = true;
    });
    _persistProgress();
    showFuntaToast(
      context,
      'Skipped ${removed.name}. Day ${plan.day} updated live.',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (!mounted) return;
          final cur = _activePlans[dayIdx];
          final restored = List<ActiveTripStop>.from(cur.stops);
          restored.insert(idx.clamp(0, restored.length), removed);
          final restoredMetrics = _recalcDayMetrics(restored);
          setState(() {
            _activePlans[dayIdx] = ActiveTripDayPlan(
              day: cur.day,
              theme: cur.theme,
              distKm: restoredMetrics.distKm,
              transitMin: restoredMetrics.transitMin,
              stops: restored,
            );
            if (wasVisited) {
              _visitedMap[visitedKey] = true;
            }
          });
          _persistProgress();
        },
      ),
    );
  }

  void _swapDayStopWithOpenAlt(int idx, SmartScheduledStop? scheduledStop) {
    final dayIdx = _activeDayIdx;
    final plan = _activePlans[dayIdx];
    if (idx < 0 || idx >= plan.stops.length) return;
    final oldStop = plan.stops[idx];
    final visitedKey = '$dayIdx-${oldStop.id}';
    final wasVisited = _visitedMap[visitedKey] == true;
    final exclude = plan.stops.map((s) => s.id).toSet();
    final wd = _weekdayForDay(dayIdx);
    final alt = SmartLoopService.suggestOpenAlternative(
      stopId: oldStop.id,
      city: _inferredCity,
      tripWeekday: wd,
      arrivalMin: scheduledStop?.arriveMin ?? (14 * 60),
      excludeIds: exclude,
    );
    if (alt == null) {
      _skipDayStopAt(idx);
      return;
    }
    final canvasPt = SmartLoopService.resolveStopCanvasPoint(
      alt.id,
      area: alt.area,
      city: _inferredCity,
    );
    final replacement = ActiveTripStop(
      id: alt.id,
      name: alt.name,
      area: alt.area,
      durationMin: alt.durationMin,
      hours: SmartLoopService.resolveEffectiveHours(
        alt.id,
        alt.hours,
        weekday: wd,
        name: alt.name,
      ),
      imageAsset: alt.imageAsset,
      mapCoord: Offset(canvasPt.dx, canvasPt.dy),
    );
    final nextStops = List<ActiveTripStop>.from(plan.stops);
    nextStops[idx] = replacement;
    final metrics = _recalcDayMetrics(nextStops);
    setState(() {
      _activePlans[dayIdx] = ActiveTripDayPlan(
        day: plan.day,
        theme: plan.theme,
        distKm: metrics.distKm,
        transitMin: metrics.transitMin,
        stops: nextStops,
      );
      _visitedMap.remove(visitedKey);
      _hasSavedUpdate = true;
    });
    _persistProgress();
    showFuntaToast(
      context,
      'Swapped ${oldStop.name} → ${alt.name} (open live).',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (!mounted) return;
          final cur = _activePlans[dayIdx];
          final restored = List<ActiveTripStop>.from(cur.stops);
          final replaceIdx = restored.indexWhere((s) => s.id == alt.id);
          if (replaceIdx >= 0) {
            restored[replaceIdx] = oldStop;
          } else {
            restored.insert(idx.clamp(0, restored.length), oldStop);
          }
          setState(() {
            _activePlans[dayIdx] = ActiveTripDayPlan(
              day: cur.day,
              theme: cur.theme,
              distKm: plan.distKm,
              transitMin: plan.transitMin,
              stops: restored,
            );
            _visitedMap.remove('$dayIdx-${alt.id}');
            if (wasVisited) {
              _visitedMap[visitedKey] = true;
            }
          });
          _persistProgress();
        },
      ),
    );
  }

  void _persistProgress() {
    ActiveTripProgressService.instance.saveMultiDayProgress(
      tripName: widget.tripName,
      hotel: widget.hotel,
      transport: widget.transport,
      departureTime: widget.departureTime,
      dayPlans: _activePlans,
      isCustomTrip: widget.isCustomTrip,
      activeDayIdx: _activeDayIdx,
      visitedMap: _visitedMap,
    );
    unawaited(_saveOfflineBundle(silent: true));
  }

  Future<void> _saveOfflineBundle({bool silent = false}) async {
    final city = _inferredCity;
    final tripKey = ActiveTripProgressService.tripToolKey(
      tripName: widget.tripName,
      isMulti: true,
    );
    int totalEstimatedCost = 0;
    final stopsPayload = <Map<String, dynamic>>[];
    for (final p in _plans) {
      totalEstimatedCost += _calcPlanCost(p).total;
      for (int i = 0; i < p.stops.length; i++) {
        final stop = p.stops[i];
        final coord = SmartLoopService.resolveStopCoords(
          stop.id,
          area: stop.area,
          city: city,
        );
        final guide = _transitGuideForLeg(
          fromId: i == 0 ? 'hotel' : p.stops[i - 1].id,
          toId: stop.id,
          fromName: i == 0 ? widget.hotel : p.stops[i - 1].name,
          toName: stop.name,
        );
        stopsPayload.add({
          'day': p.day,
          'theme': p.theme,
          'id': stop.id,
          'name': stop.name,
          'area': stop.area,
          'duration_min': stop.durationMin,
          'open_hours': stop.hours,
          'entry_fee': _stopFee(stop.id),
          'guide_summary': guide.how,
          'lat': coord.lat,
          'lng': coord.lng,
        });
      }
    }
    try {
      await ActiveTripProgressService.instance.saveOfflineTripBundle(
        tripKey: tripKey,
        tripName: widget.tripName,
        city: city,
        hotel: widget.hotel,
        transport: widget.transport,
        isMulti: true,
        distLabel: '${_totalDist.toStringAsFixed(1)} km',
        totalEstimatedIdr: totalEstimatedCost,
        departureTime: widget.departureTime,
        stops: stopsPayload,
      );
      if (!silent && mounted) {
        showFuntaToast(
          context,
          'Multi-day route saved offline. Ready to use without signal.',
        );
      }
    } catch (_) {
      if (!silent && mounted) {
        await FuntaPopupDialog.showOffline(
          context,
          title: 'Offline save failed',
          description:
              'We could not cache this itinerary for offline use. Check your connection and try again.',
          onRetry: () {
            unawaited(_saveOfflineBundle(silent: false));
          },
        );
      }
    }
  }

  List<ActiveTripDayPlan> get _plans => _activePlans;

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

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _toggleStop(ActiveTripStop stop) async {
    final key = '$_activeDayIdx-${stop.id}';
    final nextDone = !(_visitedMap[key] ?? false);
    if (!nextDone) {
      setState(() {
        _visitedMap[key] = false;
        _hasSavedUpdate = true;
      });
      _persistProgress();
      showFuntaToast(
        context,
        'Marked ${stop.name} upcoming',
        duration: const Duration(milliseconds: 2000),
      );
      return;
    }

    final stopIdx = _activePlan.stops.indexWhere((s) => s.id == stop.id);
    final res = await showFuntaManualCheckInDialog(
      context,
      stopName: stop.name,
      area: stop.area,
      imageAsset: stop.imageAsset,
      durationLabel: MultiDayFormatters.formatDurationCompact(stop.durationMin),
      stopNumber: stopIdx >= 0 ? stopIdx + 1 : null,
      totalStops: _activePlan.stops.length,
      dayNumber: _activePlan.day,
    );
    if (res?.confirmed != true || !mounted) return;

    setState(() {
      _visitedMap[key] = true;
      _hasSavedUpdate = true;
    });
    _persistProgress();
    final note = res!.note.trim();
    if (note.isNotEmpty) {
      ActiveTripProgressService.instance.saveStopJournal(
        ActiveTripProgressService.tripToolKey(
          tripName: widget.tripName,
          isMulti: true,
        ),
        StopJournalEntry(
          stopKey: ActiveTripProgressService.stopJournalKey(
            stopId: stop.id,
            dayIndex: _activeDayIdx,
          ),
          stopName: stop.name,
          area: stop.area,
          imageAsset: stop.imageAsset,
          dayNumber: _activePlan.day,
          note: note,
          updatedAtMs: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }
    showFuntaToast(
      context,
      note.isNotEmpty
          ? 'Checked in at ${stop.name} · Note saved'
          : 'Checked in at ${stop.name}',
      duration: const Duration(milliseconds: 2000),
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
    showFuntaToast(
      context,
      allDone
          ? 'Reset Day ${_activePlan.day} stops'
          : 'Completed all Day ${_activePlan.day} stops!',
      duration: const Duration(milliseconds: 2000),
    );
  }

  MultiActiveTransportMeta get _transportMeta =>
      ActiveMultiDayTripService.getTransportMeta(widget.transport);

  int _legMinutesForLeg(
    ActiveTripDayPlan plan,
    int legIdx,
    bool isReturn,
  ) =>
      ActiveMultiDayTripService.legMinutesForLeg(
        plan: plan,
        legIdx: legIdx,
        isReturn: isReturn,
        city: _inferredCity,
        hotel: widget.hotel,
        transport: widget.transport,
        transportMeta: _transportMeta,
        isCustomTrip: widget.isCustomTrip,
      );

  ({int tickets, int transit, int total}) _calcPlanCost(
    ActiveTripDayPlan plan,
  ) =>
      ActiveMultiDayTripService.calcPlanCost(
        plan: plan,
        city: _inferredCity,
        hotel: widget.hotel,
        transport: widget.transport,
        modeKey: _transportMeta.key,
        isCustomTrip: widget.isCustomTrip,
      );

  void _handleSaveAndExit() {
    setState(() => _hasSavedUpdate = true);
    _persistProgress();
    if (widget.onSaveExit != null) {
      widget.onSaveExit!();
    } else {
      showFuntaToast(
        context,
        'Progress saved! Resume anytime from Home or My Trips.',
        duration: const Duration(milliseconds: 2000),
      );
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
          initialVisitedMap: Map<String, bool>.from(_visitedMap),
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
            showFuntaToast(
              context,
              'Checked in stop!',
              duration: const Duration(milliseconds: 2000),
            );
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
    final summaryCard = FuntaPopupContextCard(
      icon: _progressPct == 100
          ? Icons.emoji_events_rounded
          : Icons.flag_rounded,
      title: widget.tripName,
      subtitle: '$_doneStops / $_totalStops Stops · ${_plans.length} Days',
      pillText: '${_totalDist.toStringAsFixed(1)} km',
    );

    if (_progressPct == 100) {
      FuntaPopupDialog.showSuccess(
        context,
        title: 'Trip Completed!',
        description:
            'You visited $_doneStops of $_totalStops stops across ${_plans.length} days (${_totalDist.toStringAsFixed(1)} km total loop).',
        headerBadgeText: 'Trip Complete',
        statusPillText: 'Success',
        contextCard: summaryCard,
        secondaryButtonText: 'Keep Going',
        primaryButtonText: 'Done & Save',
        onPressed: _openTripCompleted,
      );
    } else {
      FuntaPopupDialog.showConfirm(
        context,
        title: 'Wrap Up Your Trip?',
        description:
            'You visited $_doneStops of $_totalStops stops across ${_plans.length} days (${_totalDist.toStringAsFixed(1)} km total loop).',
        headerBadgeText: 'FUNTA',
        statusPillText: '$_progressPct% Completed',
        contextCard: summaryCard,
        secondaryButtonText: 'Keep Going',
        primaryButtonText: 'Done & Save',
        onConfirmed: _openTripCompleted,
      );
    }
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
    final liveSchedule = _computeLiveDaySchedule(_activeDayIdx);
    int totalEstimatedTickets = 0;
    int totalEstimatedTransit = 0;
    int totalEstimatedCost = 0;
    for (final p in _plans) {
      final c = _calcPlanCost(p);
      totalEstimatedTickets += c.tickets;
      totalEstimatedTransit += c.transit;
      totalEstimatedCost += c.total;
    }

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              ActiveTripHeader(
                title: widget.isCustomTrip
                    ? 'Active Custom Trip'
                    : 'Active Multi-Day Trip',
                subtitle: '${widget.tripName} · ${modeMeta.headerLabel}',
                onBack: _handleBack,
                backTooltip: widget.isCustomTrip
                    ? 'Back to Itinerary'
                    : 'Back to Picked For You',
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
                      const SizedBox(height: 12),
                      ActiveTripToolsSection(
                        tripName: widget.tripName,
                        transport: widget.transport,
                        isMulti: true,
                        estimatedTotalIdr: totalEstimatedCost,
                        estimatedTicketsIdr: totalEstimatedTickets,
                        estimatedTransportIdr: totalEstimatedTransit,
                        dayCount: _plans.length,
                        activeDayNumber: plan.day,
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final nearest = _nearestUnvisitedStop();
                          final tripKey = ActiveTripProgressService.tripToolKey(
                            tripName: widget.tripName,
                            isMulti: true,
                          );
                          return ListenableBuilder(
                            listenable: ActiveTripProgressService.instance,
                            builder: (context, _) {
                              final progressService =
                                  ActiveTripProgressService.instance;
                              return FuntaLiveGpsOfflineBar(
                                isGpsActive: _isGpsActive,
                                isRequestingGps: _isRequestingGps,
                                nearestStopName: nearest?.stop.name,
                                nearestDistanceMeters: nearest?.distanceMeters,
                                isOfflineCached:
                                    progressService.isTripOfflineCached(tripKey),
                                offlineCachedAt:
                                    progressService.offlineCachedAt(tripKey),
                                onEnableOrRefreshGps: _enableOrRefreshGps,
                                onPromptNearbyCheckIn: nearest != null &&
                                        nearest.distanceMeters <=
                                            FuntaLocationService
                                                .checkInRadiusMeters
                                    ? () => _promptProximityCheckIn(
                                          nearest.dayIdx,
                                          nearest.stop,
                                          nearest.distanceMeters,
                                        )
                                    : null,
                                onSaveOffline: () =>
                                    _saveOfflineBundle(silent: false),
                              );
                            },
                          );
                        },
                      ),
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
                      _buildStartAnchorCard(liveSchedule),
                      const SizedBox(height: 12),
                      _buildLiveShiftBar(liveSchedule),
                      const SizedBox(height: 18),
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
                        _buildStopCheckInCard(
                          plan.stops[i],
                          i,
                          i < liveSchedule.stops.length
                              ? liveSchedule.stops[i]
                              : null,
                        ),
                        if (liveSchedule.lunchAfterStopIndex == i &&
                            liveSchedule.lunchStartMin != null) ...[
                          const SizedBox(height: 12),
                          _buildLiveLunchCard(liveSchedule),
                        ],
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
                      _buildReturnAnchorCard(liveSchedule),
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
        boxShadow: FuntaShadows.hero,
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

    return TripCostSummaryCard(
      subtitle: modeMeta.costSubtitle,
      totalIdr: dayCost.total,
      totalCaption: 'DAY ${plan.day} EST.',
      ticketsIdr: dayCost.tickets,
      transportIdr: dayCost.transit,
      transportLabel: modeMeta.costLabel,
      transportIcon: modeMeta.icon,
      customTransportIcon: modeMeta.useParkingMonogram
          ? const MultiDayParkingMonogram(
              size: 13,
              color: FuntaColors.primary,
            )
          : null,
      grandTotalIdr: grandTotal,
      grandTotalLabel: 'Total (${_plans.length} Days Estimate)',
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

  Widget _buildStartAnchorCard(SmartDaySchedule liveSchedule) {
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
                  _activeDelayMin == 0
                      ? 'DEPART ${liveSchedule.effectiveDepartureTime}'
                      : 'DEPART ${liveSchedule.effectiveDepartureTime} (${_activeDelayMin > 0 ? '+$_activeDelayMin' : _activeDelayMin}m)',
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

  Widget _buildLiveShiftBar(SmartDaySchedule liveSchedule) {
    final stops = _activePlan.stops;
    int riskCount = 0;
    for (int i = 0; i < stops.length && i < liveSchedule.stops.length; i++) {
      if (_visitedMap['$_activeDayIdx-${stops[i].id}'] == true) continue;
      final st = liveSchedule.stops[i];
      final margin = SmartLoopService.closingMarginMinutes(
        st.effectiveHours,
        st.arriveMin,
      );
      if (st.closedOnDate ||
          st.arrivedClosed ||
          (margin != null && margin < 45)) {
        riskCount++;
      }
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: riskCount > 0
            ? const Color(0xFFFFFBEB)
            : FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: riskCount > 0
              ? FuntaColors.amberBorder.withValues(alpha: 0.45)
              : FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                riskCount > 0
                    ? Icons.warning_amber_rounded
                    : Icons.update_rounded,
                size: 16,
                color: riskCount > 0
                    ? FuntaColors.amberInk
                    : FuntaColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  riskCount > 0
                      ? '$riskCount upcoming stop(s) near closing or closed — swap or skip below'
                      : (_activeDelayMin == 0
                          ? 'Live ETA Sync · On time (Return ${liveSchedule.returnTime})'
                          : 'Day ${_activePlan.day} Shifted ${_activeDelayMin > 0 ? '+$_activeDelayMin' : _activeDelayMin}m · Return ${liveSchedule.returnTime}'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: riskCount > 0
                        ? FuntaColors.amberDarkInk
                        : FuntaColors.onSurface,
                  ),
                ),
              ),
              if (_activeDelayMin != 0)
                GestureDetector(
                  onTap: _resetDayScheduleShift,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _shiftChip('-15m', () => _shiftDaySchedule(-15)),
              const SizedBox(width: 6),
              _shiftChip('+15m Delay', () => _shiftDaySchedule(15)),
              const SizedBox(width: 6),
              _shiftChip('+30m Delay', () => _shiftDaySchedule(30)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shiftChip(String label, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveLunchCard(SmartDaySchedule schedule) {
    final startMin = schedule.lunchStartMin ?? (12 * 60);
    final endMin = startMin + schedule.lunchDurationMin;
    final window =
        '${SmartLoopService.formatMinutesAsTime(startMin)} – ${SmartLoopService.formatMinutesAsTime(endMin)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FuntaColors.amberBorder.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: FuntaColors.amberSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              size: 16,
              color: FuntaColors.amberInk,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LUNCH BREAK · $window',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.amberInk,
                  ),
                ),
                Text(
                  schedule.lunchNote ??
                      'Flexible midday dining break near route',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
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

  Widget _buildStopCheckInCard(
    ActiveTripStop stop,
    int idx,
    SmartScheduledStop? scheduledStop,
  ) {
    final isDone = _visitedMap['$_activeDayIdx-${stop.id}'] == true;
    final liveHours =
        (scheduledStop != null && scheduledStop.effectiveHours.isNotEmpty)
            ? scheduledStop.effectiveHours
            : stop.hours;
    final margin = scheduledStop != null
        ? SmartLoopService.closingMarginMinutes(
            liveHours,
            scheduledStop.arriveMin,
          )
        : null;
    final isClosedOrLate = !isDone &&
        scheduledStop != null &&
        (scheduledStop.closedOnDate || scheduledStop.arrivedClosed);
    final isTightClosing = !isDone &&
        !isClosedOrLate &&
        margin != null &&
        margin >= 0 &&
        margin < 45;
    final hasTimingAlert = isClosedOrLate || isTightClosing;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDone
            ? FuntaColors.surfaceContainerLow
            : FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: hasTimingAlert
              ? FuntaColors.amberBorder.withValues(alpha: 0.6)
              : (isDone
                  ? FuntaColors.primary.withValues(alpha: 0.3)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.2)),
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
              Expanded(
                child: Text(
                  scheduledStop != null
                      ? '${scheduledStop.timeRange} · ${MultiDayFormatters.formatDurationCompact(stop.durationMin)}'
                      : 'Stop ${idx + 1} · ${MultiDayFormatters.formatDurationCompact(stop.durationMin)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: hasTimingAlert
                        ? FuntaColors.amberInk
                        : (isDone
                            ? FuntaColors.primary
                            : FuntaColors.onSurface),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDone
                      ? FuntaColors.primaryFixed
                      : (hasTimingAlert
                          ? FuntaColors.amberSurface
                          : FuntaColors.surfaceContainer),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isDone
                      ? 'Visited'
                      : (isClosedOrLate
                          ? (scheduledStop.closedOnDate
                              ? 'Closed Today'
                              : 'Closed at ETA')
                          : (isTightClosing ? 'Closing Soon' : 'Upcoming')),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isDone
                        ? FuntaColors.onPrimaryFixedVariant
                        : (hasTimingAlert
                            ? FuntaColors.amberDarkInk
                            : FuntaColors.onSurfaceVariant),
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
                      '${stop.area} · Open $liveHours',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Builder(
                      builder: (context) {
                        final liveDistMeters =
                            !isDone ? _distanceMetersToStop(stop) : null;
                        final isNearby = liveDistMeters != null &&
                            liveDistMeters <=
                                FuntaLocationService.checkInRadiusMeters;
                        return Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: FuntaColors.primaryFixed
                                    .withValues(alpha: 0.75),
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
                            if (liveDistMeters != null)
                              GestureDetector(
                                onTap: isNearby
                                    ? () => _promptProximityCheckIn(
                                          _activeDayIdx,
                                          stop,
                                          liveDistMeters,
                                        )
                                    : null,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isNearby
                                        ? FuntaColors.emeraldSurface
                                        : FuntaColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isNearby
                                            ? Icons.where_to_vote_rounded
                                            : Icons.near_me_rounded,
                                        size: 11,
                                        color: isNearby
                                            ? FuntaColors.emeraldInk
                                            : FuntaColors.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isNearby
                                            ? 'Near (~${FuntaLocationService.formatDistanceMeters(liveDistMeters)}) · Check In'
                                            : FuntaLocationService
                                                .formatDistanceMeters(
                                                liveDistMeters,
                                              ),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: isNearby
                                              ? FuntaColors.emeraldInk
                                              : FuntaColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    ActiveTripStopActions(
                      isDone: isDone,
                      onToggleDone: () => _toggleStop(stop),
                      onDirections: () => _openGoogleMapsLeg(idx),
                      onSkip: () => _skipDayStopAt(idx),
                      tripKey: ActiveTripProgressService.tripToolKey(
                        tripName: widget.tripName,
                        isMulti: true,
                      ),
                      stopKey: ActiveTripProgressService.stopJournalKey(
                        stopId: stop.id,
                        dayIndex: _activeDayIdx,
                      ),
                      stopName: stop.name,
                      area: stop.area,
                      imageAsset: stop.imageAsset,
                      dayNumber: _activePlan.day,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasTimingAlert) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: FuntaColors.amberSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: FuntaColors.amberDarkInk,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      scheduledStop?.adjustmentNote ??
                          'Only ${margin ?? 0}m left before closing ($liveHours).',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.amberDarkInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: () =>
                        _swapDayStopWithOpenAlt(idx, scheduledStop),
                    style: FilledButton.styleFrom(
                      backgroundColor: FuntaColors.amberInk,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Swap Open Alt',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReturnAnchorCard(SmartDaySchedule liveSchedule) {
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
                  'RETURN LOOP · ${liveSchedule.returnTime}',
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
