import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/active_single_day_trip_data.dart';
import '../services/active_single_day_trip_service.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import 'plan_first_trip_screen.dart';
import 'single_day_live_navigation_screen.dart';
import 'single_day_trip_completed_screen.dart';

import '../widgets/active_trip_tools_section.dart';
import '../widgets/funta_smart_image.dart';
import '../widgets/trip/active_trip_header.dart';
import '../widgets/trip/active_trip_stop_actions.dart';
import '../widgets/trip/proximity_checkin_dialog.dart';
import '../widgets/trip/trip_cost_summary_card.dart';
import '../widgets/common/funta_card.dart';
import '../widgets/common/funta_popup_dialog.dart';
import '../widgets/common/funta_toast.dart';
import '../widgets/itinerary_share_sheet.dart';
export '../data/active_single_day_trip_data.dart' show SingleDayStopItem;

class ActiveSingleDayTripScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final String departureTime;
  final String returnTime;
  final String distLabel;
  final bool isCustom;
  final List<SingleDayStopItem> stops;
  final Set<String>? initialVisitedIds;
  final DateTime? tripDate;
  final VoidCallback? onBack;
  final VoidCallback? onSaveExit;
  final VoidCallback? onFinishTrip;

  const ActiveSingleDayTripScreen({
    super.key,
    this.tripName = 'Jakarta Day Trip',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.departureTime = '08:00',
    this.returnTime = '21:00',
    this.distLabel = '14.8 km',
    this.isCustom = false,
    this.stops = kDefaultSingleStops,
    this.initialVisitedIds,
    this.tripDate,
    this.onBack,
    this.onSaveExit,
    this.onFinishTrip,
  });

  @override
  State<ActiveSingleDayTripScreen> createState() =>
      _ActiveSingleDayTripScreenState();
}

class _ActiveSingleDayTripScreenState extends State<ActiveSingleDayTripScreen> {
  final Set<String> _visitedIds = <String>{};
  late List<SingleDayStopItem> _activeStops;
  late String _distLabel;
  int _delayMin = 0;
  bool _justSaved = false;
  StreamSubscription<FuntaLivePosition>? _gpsSub;
  FuntaLivePosition? _livePosition;
  bool _isGpsActive = false;
  bool _isRequestingGps = false;
  bool _isShowingProximityDialog = false;
  final Set<String> _promptedProximityIds = <String>{};

  @override
  void initState() {
    super.initState();
    _activeStops = List<SingleDayStopItem>.from(widget.stops);
    _distLabel = widget.distLabel;
    if (widget.initialVisitedIds != null) {
      _visitedIds.addAll(widget.initialVisitedIds!);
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

  double? _distanceMetersToStop(SingleDayStopItem stop) {
    final pos = _livePosition;
    if (pos == null) return null;
    final coord = SmartLoopService.resolveStopCoords(
      stop.guideKey ?? stop.id,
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

  ({SingleDayStopItem stop, double distanceMeters})? _nearestUnvisitedStop() {
    if (_livePosition == null) return null;
    SingleDayStopItem? bestStop;
    double bestMeters = double.infinity;
    for (final stop in _activeStops) {
      if (_visitedIds.contains(stop.id)) continue;
      final dist = _distanceMetersToStop(stop);
      if (dist != null && dist < bestMeters) {
        bestMeters = dist;
        bestStop = stop;
      }
    }
    if (bestStop == null || !bestMeters.isFinite) return null;
    return (stop: bestStop, distanceMeters: bestMeters);
  }

  void _evaluateProximity(FuntaLivePosition pos) {
    final city = _inferredCity;
    for (final stop in _activeStops) {
      final coord = SmartLoopService.resolveStopCoords(
        stop.guideKey ?? stop.id,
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
        _promptedProximityIds.remove(stop.id);
      }
    }

    final nearest = _nearestUnvisitedStop();
    if (nearest == null) return;
    if (nearest.distanceMeters <= FuntaLocationService.checkInRadiusMeters &&
        !_isShowingProximityDialog &&
        !_promptedProximityIds.contains(nearest.stop.id)) {
      unawaited(
        _promptProximityCheckIn(nearest.stop, nearest.distanceMeters),
      );
    }
  }

  Future<void> _promptProximityCheckIn(
    SingleDayStopItem stop,
    double distMeters,
  ) async {
    if (!mounted ||
        _isShowingProximityDialog ||
        _visitedIds.contains(stop.id)) {
      return;
    }
    _isShowingProximityDialog = true;
    _promptedProximityIds.add(stop.id);
    final stopIdx = _activeStops.indexWhere((s) => s.id == stop.id);
    final confirmed = await showFuntaProximityCheckInDialog(
      context,
      stopName: stop.name,
      area: stop.area,
      distanceMeters: distMeters,
      imageAsset: stop.imageAsset,
      durationLabel: stop.duration,
      stopNumber: stopIdx >= 0 ? stopIdx + 1 : null,
      totalStops: _activeStops.length,
      dayNumber: 1,
    );
    _isShowingProximityDialog = false;
    if (!mounted || !confirmed) return;
    setState(() {
      _visitedIds.add(stop.id);
      _justSaved = true;
    });
    _persistProgress();
    showFuntaToast(context, 'Check-in berhasil di ${stop.name}!');
  }

  int get _effectiveWeekday =>
      widget.tripDate?.weekday ?? DateTime.now().weekday;

  SmartDaySchedule _computeLiveSchedule() =>
      ActiveSingleDayTripService.computeLiveSchedule(
        activeStops: _activeStops,
        city: _inferredCity,
        hotel: widget.hotel,
        transport: widget.transport,
        departureTime: widget.departureTime,
        delayMin: _delayMin,
        modeKey: _modeKey,
        effectiveWeekday: _effectiveWeekday,
      );

  void _shiftSchedule(int deltaMin) {
    setState(() {
      _delayMin = (_delayMin + deltaMin).clamp(-60, 240);
      _justSaved = true;
    });
  }

  void _resetScheduleShift() {
    if (_delayMin == 0) return;
    setState(() {
      _delayMin = 0;
    });
  }

  String _recalcDistLabel(List<SingleDayStopItem> stops) =>
      ActiveSingleDayTripService.recalcDistLabel(
        stops: stops,
        city: _inferredCity,
        hotel: widget.hotel,
        transport: widget.transport,
        departureTime: widget.departureTime,
      );

  void _skipStopAt(int idx) {
    if (idx < 0 || idx >= _activeStops.length) return;
    final removed = _activeStops[idx];
    final wasVisited = _visitedIds.contains(removed.id);
    final prevDistLabel = _distLabel;
    setState(() {
      _activeStops.removeAt(idx);
      _visitedIds.remove(removed.id);
      _distLabel = _recalcDistLabel(_activeStops);
      _justSaved = true;
    });
    _persistProgress();
    showFuntaToast(
      context,
      'Skipped ${removed.name}. Schedule updated live.',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (!mounted) return;
          setState(() {
            final targetIdx = idx.clamp(0, _activeStops.length);
            _activeStops.insert(targetIdx, removed);
            if (wasVisited) {
              _visitedIds.add(removed.id);
            }
            _distLabel = prevDistLabel;
          });
          _persistProgress();
        },
      ),
    );
  }

  void _swapStopWithOpenAlt(int idx, SmartScheduledStop? scheduledStop) {
    if (idx < 0 || idx >= _activeStops.length) return;
    final oldStop = _activeStops[idx];
    final wasVisited = _visitedIds.contains(oldStop.id);
    final prevDistLabel = _distLabel;
    final exclude = _activeStops.map((s) => s.id).toSet();
    final alt = SmartLoopService.suggestOpenAlternative(
      stopId: oldStop.id,
      city: _inferredCity,
      tripWeekday: _effectiveWeekday,
      arrivalMin: scheduledStop?.arriveMin ?? (14 * 60),
      excludeIds: exclude,
    );
    if (alt == null) {
      _skipStopAt(idx);
      return;
    }
    final canvasPt = SmartLoopService.resolveStopCanvasPoint(
      alt.id,
      area: alt.area,
      city: _inferredCity,
    );
    final prevId = idx == 0 ? 'hotel' : _activeStops[idx - 1].id;
    final prevName = idx == 0 ? widget.hotel : _activeStops[idx - 1].name;
    final legMin = scheduledStop?.legMin ?? 14;
    final transitGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: prevId,
      toId: alt.id,
      fromName: prevName,
      toName: alt.name,
      city: _inferredCity,
    );
    final transitLabel =
        transitGuide.rides != null && transitGuide.rides!.isNotEmpty
            ? '$legMin min · ${transitGuide.rides!.first.line}'
            : (transitGuide.isWalk
                ? '$legMin min · Walk'
                : '$legMin min · Public Transit');
    final replacement = SingleDayStopItem(
      id: alt.id,
      guideKey: alt.id,
      name: alt.name,
      area: alt.area,
      time: scheduledStop?.timeRange ?? oldStop.time,
      duration: SmartLoopService.formatDuration(alt.durationMin),
      openHours: SmartLoopService.resolveEffectiveHours(
        alt.id,
        alt.hours,
        weekday: _effectiveWeekday,
        name: alt.name,
      ),
      transit: transitLabel,
      imageAsset: alt.imageAsset,
      mapCoord: Offset(canvasPt.dx, canvasPt.dy),
    );
    setState(() {
      _activeStops[idx] = replacement;
      _visitedIds.remove(oldStop.id);
      _distLabel = _recalcDistLabel(_activeStops);
      _justSaved = true;
    });
    _persistProgress();
    showFuntaToast(
      context,
      'Swapped ${oldStop.name} → ${alt.name} (open live).',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (!mounted) return;
          setState(() {
            final replaceIdx = _activeStops.indexWhere((s) => s.id == alt.id);
            if (replaceIdx >= 0) {
              _activeStops[replaceIdx] = oldStop;
            } else {
              _activeStops.insert(idx.clamp(0, _activeStops.length), oldStop);
            }
            _visitedIds.remove(alt.id);
            if (wasVisited) {
              _visitedIds.add(oldStop.id);
            }
            _distLabel = prevDistLabel;
          });
          _persistProgress();
        },
      ),
    );
  }

  void _persistProgress() {
    final liveSched = _computeLiveSchedule();
    ActiveTripProgressService.instance.saveSingleDayProgress(
      tripName: widget.tripName,
      hotel: widget.hotel,
      transport: widget.transport,
      departureTime: liveSched.effectiveDepartureTime,
      returnTime: liveSched.returnTime,
      distLabel: _distLabel,
      isCustom: widget.isCustom,
      stops: _activeStops,
      visitedIds: _visitedIds,
    );
    unawaited(_saveOfflineBundle(silent: true));
  }

  Future<void> _saveOfflineBundle({bool silent = false}) async {
    final city = _inferredCity;
    final tripKey = ActiveTripProgressService.tripToolKey(
      tripName: widget.tripName,
      isMulti: false,
    );
    final cost = _calcCost();
    final stopsPayload = [
      for (int i = 0; i < _activeStops.length; i++)
        () {
          final stop = _activeStops[i];
          final coord = SmartLoopService.resolveStopCoords(
            stop.guideKey ?? stop.id,
            area: stop.area,
            city: city,
          );
          final guide = _guideForLeg(legIdx: i, isReturn: false);
          return <String, dynamic>{
            'id': stop.id,
            'name': stop.name,
            'area': stop.area,
            'time': stop.time,
            'duration': stop.duration,
            'open_hours': stop.openHours,
            'transit': stop.transit,
            'entry_fee': _stopFee(stop),
            'guide_summary': guide.how,
            'lat': coord.lat,
            'lng': coord.lng,
          };
        }(),
    ];
    try {
      await ActiveTripProgressService.instance.saveOfflineTripBundle(
        tripKey: tripKey,
        tripName: widget.tripName,
        city: city,
        hotel: widget.hotel,
        transport: widget.transport,
        isMulti: false,
        distLabel: _distLabel,
        totalEstimatedIdr: cost.total,
        departureTime: widget.departureTime,
        returnTime: widget.returnTime,
        stops: stopsPayload,
      );
      if (!silent && mounted) {
        showFuntaToast(
          context,
          'Route & guide saved offline. Ready to use without signal.',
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

  int get _doneCount =>
      _activeStops.where((s) => _visitedIds.contains(s.id)).length;

  bool get _allDone =>
      _activeStops.isNotEmpty && _doneCount == _activeStops.length;

  double get _progressRatio =>
      _activeStops.isEmpty ? 0 : _doneCount / _activeStops.length;

  int get _progressPct => (_progressRatio * 100).round();

  ActiveTransportKey get _modeKey =>
      ActiveSingleDayTripService.resolveActiveTransport(widget.transport);

  ActiveTransportMeta get _modeMeta => kActiveTransportMeta[_modeKey]!;

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        tripName: widget.tripName,
        stopIds: _activeStops.map((s) => s.guideKey ?? s.id).toList(),
      );

  String _stopFee(SingleDayStopItem stop) =>
      ActiveSingleDayTripService.stopFee(stop);

  SingleTransitGuide _guideForLeg({
    required int legIdx,
    required bool isReturn,
  }) =>
      ActiveSingleDayTripService.guideForLeg(
        activeStops: _activeStops,
        legIdx: legIdx,
        isReturn: isReturn,
        city: _inferredCity,
        hotel: widget.hotel,
      );

  String _legTimeForStop(int legIdx, bool isReturn) =>
      ActiveSingleDayTripService.legTimeForStop(
        activeStops: _activeStops,
        legIdx: legIdx,
        isReturn: isReturn,
        city: _inferredCity,
        hotel: widget.hotel,
        transport: widget.transport,
        modeKey: _modeKey,
      );

  ({int tickets, int transport, int total}) _calcCost() =>
      ActiveSingleDayTripService.calcCost(
        activeStops: _activeStops,
        city: _inferredCity,
        hotel: widget.hotel,
        transport: widget.transport,
        modeKey: _modeKey,
      );

  void _openLiveRoute([int initialLegIdx = 0]) {
    final navStops = _activeStops
        .map(
          (s) => SingleDayNavStop(
            id: s.id,
            guideKey: s.guideKey ?? s.id,
            name: s.name,
            area: s.area,
            imageAsset: s.imageAsset,
            duration: s.duration,
          ),
        )
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => SingleDayLiveNavigationScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          distLabel: _distLabel,
          stops: navStops,
          initialLegIdx: initialLegIdx,
          initialVisitedIds: Set<String>.from(_visitedIds),
          isCustom: widget.isCustom,
          onBack: () => Navigator.of(routeCtx).pop(),
          onCheckInStop: (stopId) {
            setState(() {
              _visitedIds.add(stopId);
              _justSaved = true;
            });
            _persistProgress();
          },
          onFinishTrip: () {
            Navigator.of(routeCtx).pop();
            _handleFinishTrip();
          },
        ),
      ),
    );
  }

  int _nextUnvisitedLegIdx() {
    for (int i = 0; i < _activeStops.length; i++) {
      if (!_visitedIds.contains(_activeStops[i].id)) return i;
    }
    return _activeStops.length;
  }

  Future<void> _openGoogleMapsFullRoute() async {
    await launchGoogleMapsCircularRoute(
      context,
      hotel: widget.hotel,
      stops: _activeStops
          .map((s) => (id: s.guideKey ?? s.id, name: s.name))
          .toList(),
      transport: widget.transport,
      activeLegIdx: _nextUnvisitedLegIdx(),
      city: _inferredCity,
    );
  }

  Future<void> _openGoogleMapsLeg(int legIdx) async {
    if (_activeStops.isEmpty) {
      await _openGoogleMapsFullRoute();
      return;
    }
    final isReturn = legIdx >= _activeStops.length;
    final fromStop = legIdx <= 0 ? null : _activeStops[legIdx - 1];
    final toStop = isReturn ? null : _activeStops[legIdx];

    await launchGoogleMapsLeg(
      context,
      fromId: fromStop == null ? 'hotel' : (fromStop.guideKey ?? fromStop.id),
      fromName: fromStop == null ? widget.hotel : fromStop.name,
      toId: toStop == null ? 'hotel' : (toStop.guideKey ?? toStop.id),
      toName: toStop == null ? widget.hotel : toStop.name,
      transport: widget.transport,
      city: _inferredCity,
    );
  }

  void _handleSaveExit() {
    setState(() => _justSaved = true);
    _persistProgress();
    showFuntaToast(
      context,
      'Progress saved. Resume anytime from Home or My Trips.',
    );
    if (widget.onSaveExit != null) {
      widget.onSaveExit!();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _handleFinishTrip() {
    setState(() => _justSaved = true);
    ActiveTripProgressService.instance.markSingleDayCompleted();
    final liveSched = _computeLiveSchedule();
    final completedStops = [
      for (int i = 0; i < _activeStops.length; i++)
        SingleDayCompletedStop(
          id: _activeStops[i].id,
          name: _activeStops[i].name,
          area: _activeStops[i].area,
          time: i < liveSched.stops.length
              ? liveSched.stops[i].timeRange
              : _activeStops[i].time,
          imageAsset: _activeStops[i].imageAsset,
        ),
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => SingleDayTripCompletedScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          distLabel: _distLabel,
          stops: completedStops,
          visitedIds: _visitedIds,
          isCustom: widget.isCustom,
          onBack: () {
            Navigator.of(routeCtx).pop();
            if (mounted) {
              _persistProgress();
            }
          },
          onMyTrips: () {
            Navigator.of(routeCtx).pop();
            if (widget.onFinishTrip != null) {
              widget.onFinishTrip!();
            } else {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
          onPlanNextTrip: () {
            if (widget.onFinishTrip != null) {
              Navigator.of(routeCtx).pop();
              widget.onFinishTrip!();
            } else {
              Navigator.of(routeCtx).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PlanFirstTripScreen(
                    isFirstTrip: false,
                    initialTripName: 'My Next Adventure',
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final cost = _calcCost();
    final modeMeta = _modeMeta;
    final showPublic = _modeKey == ActiveTransportKey.transit;
    final liveSchedule = _computeLiveSchedule();
    final statusText = _justSaved
        ? 'Saved · Resume anytime'
        : _allDone
            ? 'All done · Auto-saved'
            : 'Auto-saved';

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              ActiveTripHeader(
                title: modeMeta.headerTitle,
                subtitle: '${widget.tripName} · Live',
                onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
                backTooltip: 'Back to Itinerary',
              ),

              // Main Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 132 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroCard(modeMeta),
                      const SizedBox(height: 16),
                      _buildCostSummaryCard(cost, modeMeta),
                      const SizedBox(height: 12),
                      ActiveTripToolsSection(
                        tripName: widget.tripName,
                        transport: widget.transport,
                        isMulti: false,
                        estimatedTotalIdr: cost.total,
                        estimatedTicketsIdr: cost.tickets,
                        estimatedTransportIdr: cost.transport,
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final nearest = _nearestUnvisitedStop();
                          final tripKey = ActiveTripProgressService.tripToolKey(
                            tripName: widget.tripName,
                            isMulti: false,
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
                                isOfflineCached: progressService
                                    .isTripOfflineCached(tripKey),
                                offlineCachedAt:
                                    progressService.offlineCachedAt(tripKey),
                                onEnableOrRefreshGps: _enableOrRefreshGps,
                                onPromptNearbyCheckIn: nearest != null &&
                                        nearest.distanceMeters <=
                                            FuntaLocationService
                                                .checkInRadiusMeters
                                    ? () => _promptProximityCheckIn(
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
                      const SizedBox(height: 16),
                      _buildStartAnchor(liveSchedule),
                      const SizedBox(height: 12),
                      _buildLiveShiftBar(liveSchedule),
                      const SizedBox(height: 18),

                      // Section Header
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
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_allDone) {
                                  _visitedIds.clear();
                                } else {
                                  for (final s in _activeStops) {
                                    _visitedIds.add(s.id);
                                  }
                                }
                                _justSaved = true;
                              });
                              _persistProgress();
                            },
                            child: Text(
                              _allDone ? 'Reset All' : 'Mark All Done',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Checklist Stops + Connectors
                      for (int i = 0; i < _activeStops.length; i++) ...[
                        _buildTransitConnector(
                          labelText: i == 0
                              ? 'Stay → Stop 1'
                              : 'Stop $i → Stop ${i + 1}',
                          timeText: _legTimeForStop(i, false),
                          guide: _guideForLeg(legIdx: i, isReturn: false),
                          isWalkLeg: showPublic &&
                              ((_activeStops[i].guideKey ??
                                          _activeStops[i].id) ==
                                      'cathedral' ||
                                  (_activeStops[i].id == 'dest_jkt_13')),
                          showPublic: showPublic,
                          modeMeta: modeMeta,
                        ),
                        const SizedBox(height: 10),
                        _buildStopCard(
                          i,
                          _activeStops[i],
                          i < liveSchedule.stops.length
                              ? liveSchedule.stops[i]
                              : null,
                        ),
                        if (liveSchedule.lunchAfterStopIndex == i &&
                            liveSchedule.lunchStartMin != null) ...[
                          const SizedBox(height: 10),
                          _buildLiveLunchCard(liveSchedule),
                        ],
                        const SizedBox(height: 10),
                      ],

                      _buildTransitConnector(
                        labelText: 'Stop ${_activeStops.length} → Return',
                        timeText: _legTimeForStop(_activeStops.length, true),
                        guide: _guideForLeg(
                          legIdx: _activeStops.length,
                          isReturn: true,
                        ),
                        isWalkLeg: false,
                        showPublic: showPublic,
                        modeMeta: modeMeta,
                      ),
                      const SizedBox(height: 12),
                      _buildReturnAnchor(liveSchedule),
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
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottomInset),
              decoration: BoxDecoration(
                color: FuntaColors.surface.withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '$_doneCount of ${_activeStops.length} stops visited',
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_done_rounded,
                            size: 14,
                            color: FuntaColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statusText,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildFooterChipButton(
                        icon: Icons.pause_circle_outline_rounded,
                        label: 'Save & Exit',
                        bgColor: FuntaColors.surfaceContainerLow,
                        iconColor: FuntaColors.onSurfaceVariant,
                        onTap: _handleSaveExit,
                      ),
                      const SizedBox(width: 6),
                      _buildFooterChipButton(
                        icon: Icons.share_rounded,
                        label: 'Share',
                        bgColor: FuntaColors.surfaceContainerLowest,
                        iconColor: FuntaColors.primary,
                        onTap: () {
                          final schedule = _computeLiveSchedule();
                          final cost = _calcCost();
                          showItineraryShareSheet(
                            context,
                            tripName: widget.tripName,
                            hotel: widget.hotel,
                            transport: widget.transport,
                            isMulti: false,
                            totalDistanceLabel: widget.distLabel,
                            estimatedTicketsIdr: cost.tickets,
                            estimatedTransportIdr: cost.transport,
                            departureTime: widget.departureTime,
                            returnTime: widget.returnTime,
                            days: [
                              ShareItineraryDay(
                                dayNumber: 1,
                                distLabel: widget.distLabel,
                                estimatedTicketsIdr: cost.tickets,
                                estimatedTransportIdr: cost.transport,
                                stops: [
                                  for (int i = 0; i < _activeStops.length; i++)
                                    ShareItineraryStop(
                                      name: _activeStops[i].name,
                                      area: _activeStops[i].area,
                                      timeRange: i < schedule.stops.length
                                          ? schedule.stops[i].timeRange
                                          : _activeStops[i].time,
                                      costLabel: _stopFee(_activeStops[i]),
                                    ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _buildFooterChipButton(
                        icon: Icons.map_outlined,
                        label: 'Route Map',
                        bgColor: FuntaColors.surfaceContainerLowest,
                        iconColor: FuntaColors.primary,
                        onTap: () => _openLiveRoute(),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _handleFinishTrip,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FuntaColors.primaryContainer,
                            foregroundColor: FuntaColors.onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 11,
                            ),
                            shape: const StadiumBorder(),
                            elevation: 4,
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
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.check_circle_rounded, size: 17),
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

  Widget _buildHeroCard(ActiveTransportMeta modeMeta) {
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
                      modeMeta.heroLoopLabel,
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
                  '$_doneCount / ${_activeStops.length} Visited',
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
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
              height: 1.25,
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
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Route Progress',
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
              value: _progressRatio,
              minHeight: 8,
              backgroundColor: const Color(0x4D0E006A),
              valueColor: const AlwaysStoppedAnimation<Color>(
                FuntaColors.tertiaryFixedDim,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMetricTile('${_activeStops.length} Stops', '1-Day Loop'),
              const SizedBox(width: 8),
              _buildMetricTile(
                '$_doneCount / ${_activeStops.length}',
                'Stops Done',
              ),
              const SizedBox(width: 8),
              _buildMetricTile(_distLabel, 'Total Loop'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String value, String label) {
    return Expanded(
      child: Container(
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
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: FuntaColors.onPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummaryCard(
    ({int tickets, int transport, int total}) cost,
    ActiveTransportMeta modeMeta,
  ) {
    return TripCostSummaryCard(
      subtitle: modeMeta.costSubtitle,
      totalIdr: cost.total,
      totalCaption: 'TRIP EST.',
      ticketsIdr: cost.tickets,
      transportIdr: cost.transport,
      transportLabel: modeMeta.costTileLabel,
      transportIcon: modeMeta.costTileIcon,
    );
  }

  Widget _buildStartAnchor(SmartDaySchedule liveSchedule) {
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
                  _delayMin == 0
                      ? 'DEPART ${liveSchedule.effectiveDepartureTime}'
                      : 'DEPART ${liveSchedule.effectiveDepartureTime} (${_delayMin > 0 ? '+$_delayMin' : _delayMin}m)',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                    letterSpacing: 0.3,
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
              onTap: _openGoogleMapsFullRoute,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                      'Google Maps',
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
    int riskCount = 0;
    for (int i = 0;
        i < _activeStops.length && i < liveSchedule.stops.length;
        i++) {
      if (_visitedIds.contains(_activeStops[i].id)) continue;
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
                color:
                    riskCount > 0 ? FuntaColors.amberInk : FuntaColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  riskCount > 0
                      ? '$riskCount upcoming stop(s) near closing or closed — swap or skip below'
                      : (_delayMin == 0
                          ? 'Live ETA Sync · Running on time (Return ${liveSchedule.returnTime})'
                          : 'Live ETA Shifted ${_delayMin > 0 ? '+$_delayMin' : _delayMin}m · Return ${liveSchedule.returnTime}'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: riskCount > 0
                        ? FuntaColors.amberDarkInk
                        : FuntaColors.onSurface,
                  ),
                ),
              ),
              if (_delayMin != 0)
                GestureDetector(
                  onTap: _resetScheduleShift,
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
              _shiftChip('-15m', () => _shiftSchedule(-15)),
              const SizedBox(width: 6),
              _shiftChip('+15m Delay', () => _shiftSchedule(15)),
              const SizedBox(width: 6),
              _shiftChip('+30m Delay', () => _shiftSchedule(30)),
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

  Widget _buildReturnAnchor(SmartDaySchedule liveSchedule) {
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
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.tertiaryContainer,
                    letterSpacing: 0.3,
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
              onTap: () => _openGoogleMapsLeg(_activeStops.length),
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
    required SingleTransitGuide guide,
    required bool isWalkLeg,
    required bool showPublic,
    required ActiveTransportMeta modeMeta,
  }) {
    final icon =
        isWalkLeg ? Icons.directions_walk_rounded : modeMeta.connectorIcon;
    final rides = guide.rides;

    Widget card;
    if (showPublic && rides != null && rides.length > 1) {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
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
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFarePill(guide.price),
                    const SizedBox(width: 6),
                    _buildTimePill(timeText),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (int rIdx = 0; rIdx < rides.length; rIdx++) ...[
              if (rIdx > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 22, top: 3, bottom: 3),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sync_alt_rounded,
                        size: 13,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          guide.transferNote ?? 'Transfer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rides[rIdx].line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            rides[rIdx].route,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: rides[rIdx].fare == 'Included'
                            ? FuntaColors.primaryFixed.withValues(alpha: 0.8)
                            : FuntaColors.tertiaryFixed.withValues(alpha: 0.7),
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
      );
    } else if (showPublic) {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: FuntaColors.primary),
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
                _buildFarePill(guide.price),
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
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    } else {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: FuntaColors.primary),
            const SizedBox(width: 6),
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                  children: [
                    TextSpan(text: labelText),
                    TextSpan(
                      text: ' · ${modeMeta.connectorLabel}',
                      style: const TextStyle(color: FuntaColors.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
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
      );
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 2,
              margin: const EdgeInsets.symmetric(vertical: 2),
              color: FuntaColors.primary.withValues(alpha: 0.3),
            ),
            const SizedBox(width: 10),
            Expanded(child: card),
          ],
        ),
      ),
    );
  }

  Widget _buildFarePill(String price) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        price,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onTertiaryFixed,
        ),
      ),
    );
  }

  Widget _buildTimePill(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FuntaColors.primaryFixed,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        time,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onPrimaryFixedVariant,
        ),
      ),
    );
  }

  Widget _buildStopCard(
    int idx,
    SingleDayStopItem stop,
    SmartScheduledStop? scheduledStop,
  ) {
    final isDone = _visitedIds.contains(stop.id);
    final feeStr = _stopFee(stop);
    final feeLabel = feeStr == 'Free' ? 'Free Entry' : 'Entry $feeStr';
    final liveTime = scheduledStop?.timeRange ?? stop.time;
    final liveHours =
        (scheduledStop != null && scheduledStop.effectiveHours.isNotEmpty)
            ? scheduledStop.effectiveHours
            : stop.openHours;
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  '$liveTime · ${stop.duration}',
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
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: FuntaSmartImage(
                    stop.imageAsset,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 80,
                      height: 80,
                      color: FuntaColors.surfaceContainer,
                      child: const Icon(
                        Icons.place_rounded,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ),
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
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                        height: 1.25,
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor:
                            FuntaColors.primary.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stop.area} · Open $liveHours',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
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
                                    feeLabel,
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
                      onToggleDone: () async {
                        if (isDone) {
                          setState(() {
                            _visitedIds.remove(stop.id);
                            _justSaved = true;
                          });
                          _persistProgress();
                          showFuntaToast(
                            context,
                            'Marked ${stop.name} upcoming',
                            duration: const Duration(milliseconds: 2000),
                          );
                          return;
                        }
                        final res = await showFuntaManualCheckInDialog(
                          context,
                          stopName: stop.name,
                          area: stop.area,
                          imageAsset: stop.imageAsset,
                          durationLabel: stop.duration,
                          stopNumber: idx + 1,
                          totalStops: _activeStops.length,
                          dayNumber: 1,
                        );
                        if (res?.confirmed != true || !mounted) return;
                        setState(() {
                          _visitedIds.add(stop.id);
                          _justSaved = true;
                        });
                        _persistProgress();
                        final note = res!.note.trim();
                        if (note.isNotEmpty) {
                          ActiveTripProgressService.instance.saveStopJournal(
                            ActiveTripProgressService.tripToolKey(
                              tripName: widget.tripName,
                              isMulti: false,
                            ),
                            StopJournalEntry(
                              stopKey: ActiveTripProgressService.stopJournalKey(
                                stopId: stop.id,
                              ),
                              stopName: stop.name,
                              area: stop.area,
                              imageAsset: stop.imageAsset,
                              dayNumber: 1,
                              note: note,
                              updatedAtMs:
                                  DateTime.now().millisecondsSinceEpoch,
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
                      },
                      onDirections: () => _openGoogleMapsLeg(idx),
                      onSkip: () => _skipStopAt(idx),
                      tripKey: ActiveTripProgressService.tripToolKey(
                        tripName: widget.tripName,
                        isMulti: false,
                      ),
                      stopKey: ActiveTripProgressService.stopJournalKey(
                        stopId: stop.id,
                      ),
                      stopName: stop.name,
                      area: stop.area,
                      imageAsset: stop.imageAsset,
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
                    onPressed: () => _swapStopWithOpenAlt(idx, scheduledStop),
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

  Widget _buildFooterChipButton({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: FuntaColors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
