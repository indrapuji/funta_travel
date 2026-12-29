import 'package:material_ui/material_ui.dart';
import '../data/picked_for_you_data.dart';
import '../models/user_profile_models.dart';
import '../services/active_trip_progress_service.dart';
import '../services/picked_for_you_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import 'active_multi_day_trip_screen.dart';
import 'active_single_day_trip_screen.dart';
import 'live_route_navigation_screen.dart';
import 'single_day_live_navigation_screen.dart';

class PickedForYouScreen extends StatefulWidget {
  final bool isMulti;
  final int totalDays;
  final String tripName;
  final String destination;
  final String hotel;
  final String transport;
  final String departureTime;
  final String returnTime;
  final String pace;
  final TravelPreferencesData? initialPreferences;
  final List<String>? initialStopIds;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final VoidCallback? onStartTrip;

  const PickedForYouScreen({
    super.key,
    this.isMulti = false,
    this.totalDays = 1,
    this.tripName = 'Jakarta Day Trip',
    this.destination = 'Jakarta, Indonesia',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.departureTime = '08:00',
    this.returnTime = '21:00',
    this.pace = 'Balanced',
    this.initialPreferences,
    this.initialStopIds,
    this.onBack,
    this.onClose,
    this.onStartTrip,
  });

  @override
  State<PickedForYouScreen> createState() => _PickedForYouScreenState();
}

class _PickedForYouScreenState extends State<PickedForYouScreen> {
  int _activeDayIdx = 0;
  final Set<String> _swappedKeys = <String>{};
  bool _isSaved = false;
  late String _departureTimeStr;

  int _loadVersion = 0;
  bool _isLoadingCityPlan = false;
  String? _cityLoadError;
  CuratedDayPlan? _citySingleDayPlan;
  List<CuratedDayPlan> _cityMultiDayPlans = const [];
  final Map<String, StopDetail> _cityStopDetails = {};
  final Map<String, DrivingLegGuide> _cityDrivingGuides = {};
  final Map<String, Offset> _cityStopCoords = {};
  final Map<String, CityStopMeta> _cityStopMetaByKey = {};
  String _cityHeroImageAsset = 'assets/images/jakarta_waterfront_loop.jpg';

  String get _cityShort {
    final trimmed = widget.destination.split(',').first.trim();
    return trimmed.isNotEmpty ? trimmed : 'Jakarta';
  }

  bool get _hasExplicitCatalogIds {
    final ids = widget.initialStopIds;
    return ids != null && ids.any((id) => id.startsWith('dest_'));
  }

  bool get _usesStaticJakartaData =>
      SmartLoopService.isJakartaContext(city: widget.destination) &&
      !_hasExplicitCatalogIds;

  List<CuratedDayPlan> get _activeMultiPlans =>
      _usesStaticJakartaData ? kMultiDayCurated : _cityMultiDayPlans;

  @override
  void initState() {
    super.initState();
    _departureTimeStr = widget.departureTime;
    if (!_usesStaticJakartaData) {
      _loadCityCuratedPlans();
    }
  }

  @override
  void didUpdateWidget(covariant PickedForYouScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.departureTime != oldWidget.departureTime) {
      _departureTimeStr = widget.departureTime;
    }
    final idsChanged = (widget.initialStopIds ?? const []).join(',') !=
        (oldWidget.initialStopIds ?? const []).join(',');
    final cityConfigChanged = widget.destination != oldWidget.destination ||
        widget.hotel != oldWidget.hotel ||
        widget.isMulti != oldWidget.isMulti ||
        widget.totalDays != oldWidget.totalDays ||
        widget.transport != oldWidget.transport ||
        widget.pace != oldWidget.pace ||
        idsChanged;
    if (cityConfigChanged) {
      _activeDayIdx = 0;
      _swappedKeys.clear();
      if (!_usesStaticJakartaData) {
        _loadCityCuratedPlans();
      }
    }
  }

  Future<void> _loadCityCuratedPlans() async {
    final version = ++_loadVersion;
    setState(() {
      _isLoadingCityPlan = true;
      _cityLoadError = null;
    });

    final result = await PickedForYouService.loadCityCuratedPlans(
      cityShort: _cityShort,
      hotel: widget.hotel,
      transport: widget.transport,
      departureTimeStr: _departureTimeStr,
      pace: widget.pace,
      isMulti: widget.isMulti,
      effectiveDays: _effectiveDays,
      initialStopIds: widget.initialStopIds,
      initialPreferences: widget.initialPreferences,
    );
    if (!mounted || version != _loadVersion) return;

    if (result.errorMessage != null) {
      setState(() {
        _citySingleDayPlan = null;
        _cityMultiDayPlans = const [];
        _cityLoadError = result.errorMessage;
        _isLoadingCityPlan = false;
      });
      return;
    }

    setState(() {
      _cityStopDetails
        ..clear()
        ..addAll(result.stopDetails);
      _cityDrivingGuides
        ..clear()
        ..addAll(result.drivingGuides);
      _cityStopCoords
        ..clear()
        ..addAll(result.stopCoords);
      _cityStopMetaByKey
        ..clear()
        ..addAll(result.stopMetaByKey);
      _citySingleDayPlan = result.singleDayPlan;
      _cityMultiDayPlans = result.multiDayPlans;
      if (result.heroImageAsset != null && result.heroImageAsset!.isNotEmpty) {
        _cityHeroImageAsset = result.heroImageAsset!;
      }
      _isLoadingCityPlan = false;
    });
  }

  StopDetail? _stopDetailFor(String detailKey) {
    if (_usesStaticJakartaData) {
      return kStopDetails[detailKey];
    }
    return _cityStopDetails[detailKey] ?? kStopDetails[detailKey];
  }

  Offset _stopCoordFor(String detailKey) {
    if (_usesStaticJakartaData) {
      return kCuratedCoords[detailKey] ?? const Offset(185, 236);
    }
    return _cityStopCoords[detailKey] ??
        kCuratedCoords[detailKey] ??
        const Offset(185, 236);
  }

  int get _effectiveDays => widget.isMulti ? widget.totalDays.clamp(2, 7) : 1;

  int get _visibleDayCount {
    if (!widget.isMulti) return 1;
    final plans = _activeMultiPlans;
    if (plans.isEmpty) return 0;
    return _effectiveDays < plans.length ? _effectiveDays : plans.length;
  }

  CuratedDayPlan get _activeDayPlan {
    if (_usesStaticJakartaData) {
      return widget.isMulti
          ? kMultiDayCurated[_activeDayIdx % kMultiDayCurated.length]
          : const CuratedDayPlan(
              dayTitle: 'Day 1 · Heart of Jakarta',
              distance: '14.8 km',
              saved: '38m Saved',
              stops: kSingleDayCurated,
            );
    }
    if (widget.isMulti) {
      if (_cityMultiDayPlans.isNotEmpty) {
        return _cityMultiDayPlans[_activeDayIdx % _cityMultiDayPlans.length];
      }
      return CuratedDayPlan(
        dayTitle: 'Day 1 · $_cityShort',
        distance: '0.0 km',
        saved: '0m Saved',
        stops: const [],
      );
    }
    return _citySingleDayPlan ??
        CuratedDayPlan(
          dayTitle: 'Day 1 · Highlights of $_cityShort',
          distance: '0.0 km',
          saved: '0m Saved',
          stops: const [],
        );
  }

  Future<void> _pickDepartureTime() async {
    final currentMin =
        SmartLoopService.parseTimeMinutes(_departureTimeStr) ?? (8 * 60);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: currentMin ~/ 60,
        minute: currentMin % 60,
      ),
    );
    if (picked == null || !mounted) return;
    final nextTime =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (nextTime == _departureTimeStr) return;
    setState(() {
      _departureTimeStr = nextTime;
      _isSaved = false;
    });
  }

  String _formatDurationMin(int mins) =>
      PickedForYouService.formatDurationMin(mins);

  PickedStopMeta _resolvedStopMeta(int dayIdx, CuratedStop stop) =>
      PickedForYouService.resolveStopMeta(
        dayIdx: dayIdx,
        stop: stop,
        swappedKeys: _swappedKeys,
        usesStaticJakartaData: _usesStaticJakartaData,
        cityStopMetaByKey: _cityStopMetaByKey,
      );

  SmartDaySchedule _computeScheduleForDay(int dayIdx, CuratedDayPlan plan) =>
      PickedForYouService.computeScheduleForDay(
        dayIdx: dayIdx,
        plan: plan,
        modeKey: _modeKey,
        hotel: widget.hotel,
        destination: widget.destination,
        transport: widget.transport,
        departureTimeStr: _departureTimeStr,
        swappedKeys: _swappedKeys,
        usesStaticJakartaData: _usesStaticJakartaData,
        cityStopMetaByKey: _cityStopMetaByKey,
      );

  TransitGuide _getTransitGuide(
    String detailKey, {
    String? fromId,
    String? toId,
    String? fromName,
    String? toName,
  }) =>
      PickedForYouService.getTransitGuide(
        detailKey: detailKey,
        usesStaticJakartaData: _usesStaticJakartaData,
        isMulti: widget.isMulti,
        hotel: widget.hotel,
        cityShort: _cityShort,
        fromId: fromId,
        toId: toId,
        fromName: fromName,
        toName: toName,
      );

  PickedTransportKey get _modeKey =>
      PickedForYouService.resolvePickedTransport(widget.transport);

  PickedTransportMeta get _modeMeta => kPickedTransportMeta[_modeKey]!;

  DrivingLegGuide _getDrivingGuide(String detailKey) =>
      PickedForYouService.getDrivingGuide(
        detailKey: detailKey,
        usesStaticJakartaData: _usesStaticJakartaData,
        cityShort: _cityShort,
        transport: widget.transport,
        cityDrivingGuides: _cityDrivingGuides,
      );

  PickedDayCost _calcDayCost(List<CuratedStop> stops, int dayIdx) =>
      PickedForYouService.calculateDayCost(
        stops: stops,
        dayIdx: dayIdx,
        modeKey: _modeKey,
        hotel: widget.hotel,
        cityShort: _cityShort,
        transport: widget.transport,
        isMulti: widget.isMulti,
        usesStaticJakartaData: _usesStaticJakartaData,
        swappedKeys: _swappedKeys,
        cityStopMetaByKey: _cityStopMetaByKey,
        cityStopDetails: _cityStopDetails,
        cityDrivingGuides: _cityDrivingGuides,
      );

  int _calcGrandTotalCost() {
    if (!widget.isMulti) {
      return _calcDayCost(_activeDayPlan.stops, _activeDayIdx).total;
    }
    final plans = _activeMultiPlans;
    int sum = 0;
    for (int d = 0; d < _visibleDayCount; d++) {
      sum += _calcDayCost(plans[d].stops, d).total;
    }
    return sum;
  }

  PickedDisplayMetrics _computeDisplayMetrics(
    int dayIdx,
    CuratedDayPlan plan,
    SmartDaySchedule schedule,
  ) =>
      PickedForYouService.computeDisplayMetrics(
        dayIdx: dayIdx,
        plan: plan,
        schedule: schedule,
        swappedKeys: _swappedKeys,
        departureTimeStr: _departureTimeStr,
        initialDepartureTime: widget.departureTime,
        hotel: widget.hotel,
        destination: widget.destination,
        transport: widget.transport,
        usesStaticJakartaData: _usesStaticJakartaData,
        cityStopMetaByKey: _cityStopMetaByKey,
      );

  List<ActiveTripDayPlan> _buildActiveDayPlans() {
    final plans = _activeMultiPlans;
    if (plans.isEmpty) return const [];
    final count = _visibleDayCount;
    return List<ActiveTripDayPlan>.generate(count, (dIdx) {
      final plan = plans[dIdx % plans.length];
      final schedule = _computeScheduleForDay(dIdx, plan);
      final metrics = _computeDisplayMetrics(dIdx, plan, schedule);
      final parts = plan.dayTitle.split(' · ');
      final theme =
          parts.length > 1 ? parts.sublist(1).join(' · ') : plan.dayTitle;
      final distKm = metrics.distKm > 0 ? metrics.distKm : 12.4;
      final totalTransitMin = schedule.stops.fold<int>(
            0,
            (sum, s) => sum + s.legMin,
          ) +
          schedule.returnLegMin;
      final stops = List<ActiveTripStop>.generate(plan.stops.length, (i) {
        final stop = plan.stops[i];
        final meta = _resolvedStopMeta(dIdx, stop);
        final sched = i < schedule.stops.length ? schedule.stops[i] : null;
        return ActiveTripStop(
          id: meta.serviceId,
          name: meta.name,
          area: meta.area,
          durationMin: sched?.visitDurationMin ?? meta.durationMin,
          hours: (sched != null && sched.effectiveHours.isNotEmpty)
              ? sched.effectiveHours
              : meta.baseHours,
          imageAsset: meta.img,
          mapCoord: _stopCoordFor(meta.detailKey),
        );
      });
      return ActiveTripDayPlan(
        day: dIdx + 1,
        theme: theme,
        distKm: distKm,
        transitMin: totalTransitMin,
        stops: stops,
      );
    });
  }

  void _toggleSwap(int dayIdx, String stopId) {
    final key = '$dayIdx-$stopId';
    setState(() {
      if (_swappedKeys.contains(key)) {
        _swappedKeys.remove(key);
      } else {
        _swappedKeys.add(key);
      }
      _isSaved = false;
    });
  }

  void _openStopDetailSheet(int dayIdx, CuratedStop stop, int stopIndex) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final plans = _activeMultiPlans;
            final plan = widget.isMulti && plans.isNotEmpty
                ? plans[dayIdx % plans.length]
                : _activeDayPlan;
            final schedule = _computeScheduleForDay(dayIdx, plan);
            final schedStop = stopIndex < schedule.stops.length
                ? schedule.stops[stopIndex]
                : null;
            final meta = _resolvedStopMeta(dayIdx, stop);
            final detail = _stopDetailFor(meta.detailKey) ??
                const StopDetail(
                  fee: 'Free',
                  ticketNote: 'Standard public access.',
                  desc: '',
                  highlights: [],
                );
            final displayName = meta.name;
            final displayArea = meta.area;
            final displayImg = meta.img;
            final displayReason = meta.reason;
            final displayTime = schedStop?.timeRange ?? stop.time;
            final displayHours =
                (schedStop != null && schedStop.effectiveHours.isNotEmpty)
                    ? schedStop.effectiveHours
                    : meta.baseHours;
            final displayDuration = _formatDurationMin(
              schedStop?.visitDurationMin ?? meta.durationMin,
            );

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              decoration: const BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).padding.bottom + 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          child: Image.asset(
                            displayImg,
                            height: 176,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 176,
                              color: FuntaColors.surfaceContainer,
                              child: const Icon(
                                Icons.landscape_rounded,
                                size: 42,
                                color: FuntaColors.outline,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Material(
                            color: FuntaColors.surface.withValues(alpha: 0.9),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.of(sheetCtx).pop(),
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 36,
                                height: 36,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: FuntaColors.surface.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              displayArea,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                displayTime,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.primary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.tertiaryFixed
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.confirmation_number_outlined,
                                      size: 13,
                                      color: FuntaColors.onTertiaryFixed,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      detail.fee == 'Free'
                                          ? 'Free Entry'
                                          : 'Ticket ${detail.fee}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: FuntaColors.onTertiaryFixed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            detail.desc,
                            style: const TextStyle(
                              fontSize: 13,
                              color: FuntaColors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _buildSheetStat('ENTRY FEE', detail.fee),
                              const SizedBox(width: 8),
                              _buildSheetStat('OPEN HOURS', displayHours),
                              const SizedBox(width: 8),
                              _buildSheetStat('DURATION', displayDuration),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: FuntaColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: FuntaColors.outlineVariant
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: FuntaColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    detail.ticketNote,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: FuntaColors.onSurfaceVariant,
                                      height: 1.38,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: FuntaColors.tertiaryFixed
                                  .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 15,
                                  color: FuntaColors.onTertiaryFixed,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'WHY FUNTA PICKED THIS',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: FuntaColors.onTertiaryFixed,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        displayReason,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onTertiaryFixed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (detail.highlights.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: detail.highlights
                                  .map(
                                    (h) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FuntaColors.surfaceContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        h,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Material(
                                color: FuntaColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(999),
                                child: InkWell(
                                  onTap: () {
                                    _toggleSwap(dayIdx, stop.id);
                                    setModalState(() {});
                                  },
                                  borderRadius: BorderRadius.circular(999),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.swap_horiz_rounded,
                                          size: 18,
                                          color: FuntaColors.primary,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Swap Stop',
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
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => Navigator.of(sheetCtx).pop(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        FuntaColors.primaryContainer,
                                    foregroundColor:
                                        FuntaColors.onPrimaryContainer,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: const StadiumBorder(),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Done',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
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
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSheetStat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: FuntaColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openGoogleMapsLoop() async {
    if (_activeDayPlan.stops.isEmpty) return;
    final stops = _activeDayPlan.stops.map((stop) {
      final meta = _resolvedStopMeta(_activeDayIdx, stop);
      return (
        id: _usesStaticJakartaData ? meta.detailKey : meta.serviceId,
        name: meta.name,
      );
    }).toList();
    await launchGoogleMapsCircularRoute(
      context,
      hotel: widget.hotel,
      stops: stops,
      transport: widget.transport,
      activeLegIdx: 0,
      city: _cityShort,
    );
  }

  void _handleMapTap() {
    if (_activeDayPlan.stops.isEmpty) return;
    if (widget.isMulti) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (routeCtx) => LiveRouteNavigationScreen(
            tripName: widget.tripName,
            hotel: widget.hotel,
            transport: widget.transport,
            dayPlans: _buildActiveDayPlans(),
            initialDayIdx: _activeDayIdx,
            onBack: () => Navigator.of(routeCtx).pop(),
          ),
        ),
      );
      return;
    }
    final navStops = _activeDayPlan.stops.map((stop) {
      final meta = _resolvedStopMeta(0, stop);
      return SingleDayNavStop(
        id: meta.serviceId,
        guideKey: meta.detailKey,
        name: meta.name,
      );
    }).toList();
    final schedule = _computeScheduleForDay(0, _activeDayPlan);
    final liveDist =
        _computeDisplayMetrics(0, _activeDayPlan, schedule).distance;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => SingleDayLiveNavigationScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          distLabel: liveDist,
          stops: navStops,
          initialLegIdx: 0,
          onBack: () => Navigator.of(routeCtx).pop(),
          onFinishTrip: () {
            Navigator.of(routeCtx).pop();
            _handleStartTrip();
          },
        ),
      ),
    );
  }

  void _handleSaveOnly() {
    if (_activeDayPlan.stops.isEmpty) return;
    final plans = _activeMultiPlans;
    final days = widget.isMulti ? _visibleDayCount : 1;
    final stopsCount = widget.isMulti
        ? List<int>.generate(
            days,
            (i) => plans[i % plans.length].stops.length,
          ).fold<int>(0, (a, b) => a + b)
        : _activeDayPlan.stops.length;
    final activeSchedule =
        _computeScheduleForDay(_activeDayIdx, _activeDayPlan);
    final activeMetrics =
        _computeDisplayMetrics(_activeDayIdx, _activeDayPlan, activeSchedule);
    final totalDistKm = widget.isMulti
        ? List<double>.generate(
            days,
            (i) {
              final p = plans[i % plans.length];
              final s = _computeScheduleForDay(i, p);
              return _computeDisplayMetrics(i, p, s).distKm;
            },
          ).fold<double>(0.0, (a, b) => a + b)
        : 0.0;
    final distanceLabel = widget.isMulti
        ? '${totalDistKm.toStringAsFixed(1)} km'
        : activeMetrics.distance;
    final totalCost = _calcGrandTotalCost();
    final costLabel = totalCost >= 1000
        ? 'Rp ${(totalCost / 1000).round()}K'
        : PickedForYouService.formatRupiah(totalCost);
    final heroImg = widget.isMulti
        ? (_usesStaticJakartaData
            ? 'assets/images/jakarta_waterfront_loop.jpg'
            : _cityHeroImageAsset)
        : (_activeDayPlan.stops.isNotEmpty
            ? _resolvedStopMeta(0, _activeDayPlan.stops.first).img
            : _cityHeroImageAsset);

    final effectiveDep = activeSchedule.effectiveDepartureTime;
    final effectiveRet = activeSchedule.returnTime;

    ActiveTripProgressService.instance.saveTrip(
      SavedTripSnapshot(
        id: 'picked-${widget.tripName.toLowerCase()}-${widget.isMulti ? days : 1}',
        tripName: widget.tripName,
        destination: widget.destination,
        hotel: widget.hotel,
        transport: widget.transport,
        departureTime: effectiveDep,
        returnTime: effectiveRet,
        isMulti: widget.isMulti,
        totalDays: days,
        isCustom: false,
        stopsCount: stopsCount,
        distanceLabel: distanceLabel,
        costLabel: costLabel,
        imageAsset: heroImg,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        estimatedCostIdr: totalCost,
        dayPlans: widget.isMulti ? _buildActiveDayPlans() : null,
      ),
    );
    setState(() => _isSaved = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Saved "${widget.tripName}" to My Trips'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _handleStartTrip() {
    if (_activeDayPlan.stops.isEmpty) return;
    setState(() => _isSaved = true);
    final today = DateTime.now();
    if (widget.isMulti) {
      final plans = _activeMultiPlans;
      if (plans.isEmpty) return;
      final builtPlans = _buildActiveDayPlans();
      final day0Schedule = _computeScheduleForDay(0, plans.first);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (routeContext) => ActiveMultiDayTripScreen(
            tripName: widget.tripName,
            hotel: widget.hotel,
            transport: widget.transport,
            departureTime: day0Schedule.effectiveDepartureTime,
            dayPlans: builtPlans,
            startDate: today,
            onBack: () => Navigator.of(routeContext).pop(),
            onFinishTrip: () {
              Navigator.of(routeContext).pop();
              widget.onStartTrip?.call();
            },
          ),
        ),
      );
      return;
    }

    final schedule = _computeScheduleForDay(0, _activeDayPlan);
    final builtSingleStops = List<SingleDayStopItem>.generate(
      _activeDayPlan.stops.length,
      (i) {
        final stop = _activeDayPlan.stops[i];
        final meta = _resolvedStopMeta(0, stop);
        final sched = i < schedule.stops.length ? schedule.stops[i] : null;
        return SingleDayStopItem(
          id: meta.serviceId,
          guideKey: meta.detailKey,
          name: meta.name,
          area: meta.area,
          time: sched?.timeRange ?? stop.time,
          duration: _formatDurationMin(
            sched?.visitDurationMin ?? meta.durationMin,
          ),
          openHours: (sched != null && sched.effectiveHours.isNotEmpty)
              ? sched.effectiveHours
              : meta.baseHours,
          transit: sched != null
              ? '${sched.legMin} min · ${stop.transit.split('·').last.trim()}'
              : stop.transit,
          imageAsset: meta.img,
          mapCoord: _stopCoordFor(meta.detailKey),
        );
      },
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ActiveSingleDayTripScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          departureTime: schedule.effectiveDepartureTime,
          returnTime: schedule.returnTime,
          distLabel:
              _computeDisplayMetrics(0, _activeDayPlan, schedule).distance,
          stops: builtSingleStops,
          tripDate: today,
          onBack: () => Navigator.of(routeContext).pop(),
          onSaveExit: widget.onClose != null
              ? () {
                  Navigator.of(routeContext).pop();
                  widget.onClose!();
                }
              : null,
          onFinishTrip: () {
            Navigator.of(routeContext).pop();
            widget.onStartTrip?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final dayPlan = _activeDayPlan;
    final schedule = _computeScheduleForDay(_activeDayIdx, dayPlan);
    final dayCost = _calcDayCost(dayPlan.stops, _activeDayIdx);
    final grandTotal = _calcGrandTotalCost();
    final modeMeta = _modeMeta;
    final modeKey = modeMeta.key;
    final showPublic = modeKey == PickedTransportKey.transit;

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
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: widget.onBack ??
                              () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 22,
                            color: FuntaColors.onSurface,
                          ),
                          tooltip: 'Back to Create Trip',
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'FUNTA Picked For You',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                widget.isMulti
                                    ? '${widget.tripName} · Optimized'
                                    : '${widget.tripName} · ${modeMeta.headerLabel}',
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
                        IconButton(
                          onPressed: widget.onClose ??
                              widget.onBack ??
                              () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 22,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                          tooltip: 'Close to My Trips',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Scrollable Content
              Expanded(
                child: (!_usesStaticJakartaData && _isLoadingCityPlan)
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: FuntaColors.primary,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Curating best spots in $_cityShort...',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : (!_usesStaticJakartaData &&
                            _cityLoadError != null &&
                            dayPlan.stops.isEmpty)
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.map_outlined,
                                    size: 40,
                                    color: FuntaColors.outline,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _cityLoadError!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton(
                                    onPressed: _loadCityCuratedPlans,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                                20, 16, 20, 130 + bottomInset),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Hero Card
                                _buildHeroCard(dayPlan, schedule),
                                const SizedBox(height: 16),

                                // Estimated Trip Cost Summary Card
                                _buildCostSummaryCard(
                                  dayCost: dayCost,
                                  grandTotal: grandTotal,
                                  modeMeta: modeMeta,
                                ),
                                if (schedule.warnings.isNotEmpty ||
                                    schedule.wasDepartureAdjusted) ...[
                                  const SizedBox(height: 12),
                                  _buildOpeningSyncBanner(schedule),
                                ],
                                const SizedBox(height: 20),

                                // Multi-Day Tabs & Theme Strip
                                if (widget.isMulti && _visibleDayCount > 0) ...[
                                  _buildDayTabsSection(dayPlan),
                                  const SizedBox(height: 20),
                                ],

                                // Section Header
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      widget.isMulti
                                          ? 'Step-by-Step Route'
                                          : 'Recommended Stops',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                    if (widget.isMulti)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FuntaColors.surfaceContainer,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 6,
                                              height: 6,
                                              decoration: const BoxDecoration(
                                                color: FuntaColors.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            const Text(
                                              'Circular Flow',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: FuntaColors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      const Text(
                                        'Tap Swap to customize',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Start Anchor
                                _buildStartAnchor(schedule),

                                // Stops + Transit Connectors + Lunch Break
                                for (int i = 0;
                                    i < dayPlan.stops.length;
                                    i++) ...[
                                  const SizedBox(height: 10),
                                  Builder(
                                    builder: (_) {
                                      final stop = dayPlan.stops[i];
                                      final meta = _resolvedStopMeta(
                                          _activeDayIdx, stop);
                                      final prevMeta = i > 0
                                          ? _resolvedStopMeta(
                                              _activeDayIdx,
                                              dayPlan.stops[i - 1],
                                            )
                                          : null;
                                      final legMin = i < schedule.stops.length
                                          ? schedule.stops[i].legMin
                                          : PickedForYouService
                                              .legMinutesForPickedMode(
                                              modeKey: modeKey,
                                              detailKey: meta.detailKey,
                                              baseMinutes: PickedForYouService
                                                  .extractBaseLegMinutes(
                                                      stop.transit),
                                            );
                                      return _buildTransitConnector(
                                        labelText: i == 0
                                            ? 'Stay → Stop 1'
                                            : 'Stop $i → Stop ${i + 1}',
                                        timeText: '$legMin min',
                                        guide: _getTransitGuide(
                                          meta.detailKey,
                                          fromId:
                                              prevMeta?.serviceId ?? 'hotel',
                                          toId: meta.serviceId,
                                          fromName:
                                              prevMeta?.name ?? widget.hotel,
                                          toName: meta.name,
                                        ),
                                        drivingGuide:
                                            _getDrivingGuide(meta.detailKey),
                                        modeMeta: modeMeta,
                                        showPublic: showPublic,
                                      );
                                    },
                                  ),
                                  if (i < schedule.stops.length &&
                                      schedule.stops[i].adjustmentNote !=
                                          null) ...[
                                    const SizedBox(height: 8),
                                    _buildScheduleBufferNote(
                                      schedule.stops[i].adjustmentNote!,
                                      isWarning:
                                          schedule.stops[i].arrivedClosed ||
                                              schedule.stops[i].closedOnDate,
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  _buildStopCard(
                                    i,
                                    dayPlan.stops[i],
                                    i < schedule.stops.length
                                        ? schedule.stops[i]
                                        : null,
                                  ),
                                  if (schedule.lunchAfterStopIndex == i &&
                                      schedule.lunchStartMin != null) ...[
                                    const SizedBox(height: 10),
                                    _buildLunchBreakTimelineCard(schedule),
                                  ],
                                ],

                                // Return Connector
                                const SizedBox(height: 10),
                                Builder(
                                  builder: (_) {
                                    final lastMeta = dayPlan.stops.isNotEmpty
                                        ? _resolvedStopMeta(
                                            _activeDayIdx,
                                            dayPlan.stops.last,
                                          )
                                        : null;
                                    return _buildTransitConnector(
                                      labelText:
                                          'Stop ${dayPlan.stops.length} → Return',
                                      timeText: '${schedule.returnLegMin} min',
                                      guide: _getTransitGuide(
                                        'return',
                                        fromId: lastMeta?.serviceId ?? 'hotel',
                                        toId: 'hotel',
                                        fromName:
                                            lastMeta?.name ?? widget.hotel,
                                        toName: widget.hotel,
                                      ),
                                      drivingGuide: _getDrivingGuide('return'),
                                      modeMeta: modeMeta,
                                      showPublic: showPublic,
                                    );
                                  },
                                ),
                                const SizedBox(height: 10),

                                // Return Anchor
                                _buildReturnAnchor(schedule),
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
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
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
                          '${dayPlan.stops.length} stops · ${_computeDisplayMetrics(_activeDayIdx, dayPlan, schedule).distance} · ${widget.isMulti ? widget.transport : modeMeta.footerLabel}',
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
                      Text(
                        _isSaved ? 'Saved to My Trips' : 'Ready to go',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildFooterOutlineButton(
                        icon: Icons.map_outlined,
                        label: 'Map',
                        iconColor: FuntaColors.primary,
                        active: false,
                        onTap: _handleMapTap,
                      ),
                      const SizedBox(width: 8),
                      _buildFooterOutlineButton(
                        icon: _isSaved
                            ? Icons.bookmark_added_rounded
                            : Icons.bookmark_add_outlined,
                        label: _isSaved ? 'Saved' : 'Save',
                        iconColor: _isSaved
                            ? FuntaColors.onPrimaryFixedVariant
                            : FuntaColors.primary,
                        active: _isSaved,
                        onTap: _handleSaveOnly,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _handleStartTrip,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FuntaColors.primaryContainer,
                            foregroundColor: FuntaColors.onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            shape: const StadiumBorder(),
                            elevation: 4,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Save & Start',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.check_circle_rounded, size: 18),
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

  Widget _buildFooterOutlineButton({
    required IconData icon,
    required String label,
    required Color iconColor,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: active
          ? FuntaColors.primaryFixed
          : FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? FuntaColors.primary.withValues(alpha: 0.3)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.5),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F202033),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? FuntaColors.onPrimaryFixedVariant
                      : FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(CuratedDayPlan dayPlan, SmartDaySchedule schedule) {
    final hasWarning = schedule.warnings.isNotEmpty;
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
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.isMulti
                          ? '$_effectiveDays-Day Curated Loops'
                          : 'Curated Circular Route',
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
                  color: hasWarning
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.25)
                      : FuntaColors.surfaceContainerLowest
                          .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  hasWarning
                      ? '${schedule.warnings.length} Hours Alert'
                      : '100% Open Match',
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
            widget.isMulti
                ? "$_effectiveDays days of $_cityShort's best, auto-grouped"
                : 'Handpicked $_cityShort highlights, zero backtracking',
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
                  'Start & end at ${widget.hotel}',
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
            children: [
              _buildMetricTile('${dayPlan.stops.length} Stops', 'Top Picks'),
              const SizedBox(width: 8),
              _buildMetricTile(
                _computeDisplayMetrics(_activeDayIdx, dayPlan, schedule)
                    .distance,
                'Shortest Loop',
              ),
              const SizedBox(width: 8),
              _buildMetricTile(
                _computeDisplayMetrics(_activeDayIdx, dayPlan, schedule).saved,
                'vs. Unordered',
              ),
            ],
          ),
          if (dayPlan.stops.isNotEmpty) ...[
            const SizedBox(height: 12),
            Material(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: _openGoogleMapsLoop,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.directions_rounded,
                        size: 16,
                        color: FuntaColors.onPrimary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          googleMapsTravelMode(widget.transport) == 'transit'
                              ? 'Open First Leg in Google Maps'
                              : 'Open Full Loop in Google Maps',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.open_in_new_rounded,
                        size: 14,
                        color: FuntaColors.onPrimary,
                      ),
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

  Widget _buildCostSummaryCard({
    required ({int tickets, int transit, int total}) dayCost,
    required int grandTotal,
    required PickedTransportMeta modeMeta,
  }) {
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
                        fontSize: 15,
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
                    PickedForYouService.formatRupiah(dayCost.total),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  Text(
                    widget.isMulti
                        ? 'DAY ${_activeDayIdx + 1} EST.'
                        : 'TRIP EST.',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurfaceVariant,
                      letterSpacing: 0.3,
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
                  amount: PickedForYouService.formatRupiah(dayCost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCostMiniTile(
                  icon: modeMeta.costTileIcon,
                  label: modeMeta.costTileLabel,
                  amount: PickedForYouService.formatRupiah(dayCost.transit),
                ),
              ),
            ],
          ),
          if (widget.isMulti) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: FuntaColors.primaryFixed.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FuntaColors.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total ($_visibleDayCount Days Estimate)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onPrimaryFixedVariant,
                    ),
                  ),
                  Text(
                    PickedForYouService.formatRupiah(grandTotal),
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
        ],
      ),
    );
  }

  Widget _buildCostMiniTile({
    required IconData icon,
    required String label,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: FuntaColors.primary),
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
          const SizedBox(width: 4),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTabsSection(CuratedDayPlan dayPlan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daily Curated Loops',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Text(
              '$_effectiveDays Days · Auto-grouped by area',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: FuntaColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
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
              for (int i = 0; i < _visibleDayCount; i++) ...[
                Expanded(
                  child: Builder(
                    builder: (_) {
                      final plans = _activeMultiPlans;
                      final tabSchedule = i < plans.length
                          ? _computeScheduleForDay(i, plans[i])
                          : null;
                      final hasClosed =
                          tabSchedule?.stops.any((s) => s.closedOnDate) ??
                              false;
                      final hasAlert =
                          (tabSchedule?.warnings.isNotEmpty ?? false) ||
                              hasClosed;
                      final selected = i == _activeDayIdx;
                      final dotColor = hasClosed
                          ? const Color(0xFFEF4444)
                          : const Color(0xFFF59E0B);
                      return GestureDetector(
                        onTap: () => setState(() => _activeDayIdx = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? FuntaColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Day ${i + 1}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? FuntaColors.onPrimary
                                      : FuntaColors.onSurfaceVariant,
                                ),
                              ),
                              if (hasAlert) ...[
                                const SizedBox(width: 4),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFFFDE68A)
                                        : dotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (i != _visibleDayCount - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: FuntaColors.primaryFixed.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: FuntaColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      size: 16,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        dayPlan.dayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Tap Swap to adjust',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOpeningSyncBanner(SmartDaySchedule schedule) {
    final hasWarnings = schedule.warnings.isNotEmpty;
    final bg = hasWarnings
        ? const Color(0xFFFEF3C7)
        : FuntaColors.primaryFixed.withValues(alpha: 0.55);
    final fg = hasWarnings
        ? const Color(0xFF92400E)
        : FuntaColors.onPrimaryFixedVariant;
    final lines = <String>[
      if (schedule.wasDepartureAdjusted)
        'Departure tuned to ${schedule.effectiveDepartureTime} so you arrive at opening time.',
      ...schedule.warnings,
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < lines.length; i++) ...[
            if (i > 0) const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  hasWarnings
                      ? Icons.warning_amber_rounded
                      : Icons.schedule_rounded,
                  size: 15,
                  color: fg,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    lines[i],
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleBufferNote(String note, {bool isWarning = false}) {
    final bg = isWarning
        ? const Color(0xFFFEF3C7)
        : FuntaColors.primaryFixed.withValues(alpha: 0.55);
    final fg =
        isWarning ? const Color(0xFF92400E) : FuntaColors.onPrimaryFixedVariant;
    return Padding(
      padding: const EdgeInsets.only(left: 40),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fg.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(
              isWarning
                  ? Icons.schedule_rounded
                  : Icons.access_time_filled_rounded,
              size: 14,
              color: fg,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                note,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLunchBreakTimelineCard(SmartDaySchedule schedule) {
    final startMin = schedule.lunchStartMin ?? (12 * 60);
    final endMin = startMin + schedule.lunchDurationMin;
    final window =
        '${SmartLoopService.formatMinutesAsTime(startMin)} – ${SmartLoopService.formatMinutesAsTime(endMin)}';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3E0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    size: 13,
                    color: Color(0xFFB45309),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LUNCH BREAK · $window',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB45309),
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          schedule.lunchNote ??
                              'Flexible midday dining break near route',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${schedule.lunchDurationMin}m',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartAnchor(SmartDaySchedule schedule) {
    final depStr = schedule.effectiveDepartureTime;
    final prefix = widget.isMulti ? 'START' : 'DEPART';
    final badgeLabel = schedule.wasDepartureAdjusted
        ? '$prefix · $depStr (from $_departureTimeStr)'
        : '$prefix · $depStr';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: FuntaColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hotel_rounded,
                    size: 15,
                    color: FuntaColors.onPrimary,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.only(top: 6),
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badgeLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.primary,
                            letterSpacing: 0.3,
                            fontFeatures: [FontFeature.tabularFigures()],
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
                      onTap: _pickDepartureTime,
                      borderRadius: BorderRadius.circular(999),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Text(
                          'Change Time',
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnAnchor(SmartDaySchedule schedule) {
    final returnTime = schedule.returnTime;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 12,
                  margin: const EdgeInsets.only(bottom: 6),
                  color: FuntaColors.primary.withValues(alpha: 0.25),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: FuntaColors.tertiaryFixed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.flag_rounded,
                    size: 15,
                    color: FuntaColors.onTertiaryFixed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isMulti
                              ? 'FINISH · $returnTime'
                              : 'RETURN LOOP · $returnTime',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.onSurfaceVariant,
                            letterSpacing: 0.3,
                            fontFeatures: [FontFeature.tabularFigures()],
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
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
                ],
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
    required TransitGuide guide,
    required DrivingLegGuide drivingGuide,
    required PickedTransportMeta modeMeta,
    required bool showPublic,
  }) {
    final icon = modeMeta.connectorIcon;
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
                    _buildFareBadge(guide.price),
                    const SizedBox(width: 6),
                    _buildTimeBadge(timeText),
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
      final parts = (guide.how ?? '').split(' · ');
      final linePart = parts.isNotEmpty
          ? parts[0].replaceFirst(RegExp(r'^Take\s+'), '')
          : '';
      final routePart =
          parts.length > 1 ? parts.sublist(1).join(' · ') : (guide.how ?? '');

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
                Expanded(
                  child: Text(
                    linePart.isNotEmpty ? linePart : labelText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _buildFareBadge(guide.price),
                const SizedBox(width: 6),
                _buildTimeBadge(timeText),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              routePart,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    } else if (modeMeta.key == PickedTransportKey.driving) {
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
                Expanded(
                  child: Text(
                    '$labelText · ${drivingGuide.via}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _buildFareBadge(drivingGuide.price),
                const SizedBox(width: 6),
                _buildTimeBadge(timeText),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              drivingGuide.parking,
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
    } else {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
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
                      text: ' · ${modeMeta.shortLabel}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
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
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: const BoxDecoration(
                    color: FuntaColors.primaryFixed,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 12, color: FuntaColors.primary),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: card),
        ],
      ),
    );
  }

  Widget _buildFareBadge(String price) {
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

  Widget _buildTimeBadge(String time) {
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
    CuratedStop stop,
    SmartScheduledStop? scheduledStop,
  ) {
    final meta = _resolvedStopMeta(_activeDayIdx, stop);
    final displayName = meta.name;
    final displayArea = meta.area;
    final displayImg = meta.img;
    final displayReason = meta.reason;
    final detail = _stopDetailFor(meta.detailKey);
    final feeLabel = (detail == null || detail.fee == 'Free')
        ? 'Free Entry'
        : 'Entry ${detail.fee}';
    final displayTime = scheduledStop?.timeRange ?? stop.time;
    final displayDur = _formatDurationMin(
      scheduledStop?.visitDurationMin ?? meta.durationMin,
    );
    final displayHours =
        (scheduledStop != null && scheduledStop.effectiveHours.isNotEmpty)
            ? scheduledStop.effectiveHours
            : meta.baseHours;
    final isClosedRisk = (scheduledStop?.closedOnDate ?? false) ||
        (scheduledStop?.arrivedClosed ?? false);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 12,
                  color: FuntaColors.primary.withValues(alpha: 0.25),
                ),
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: FuntaColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    '${idx + 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.onPrimaryFixedVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.only(top: 4),
                    color: FuntaColors.primary.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => _openStopDetailSheet(_activeDayIdx, stop, idx),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isClosedRisk
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.55)
                        : FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  displayTime,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.primary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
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
                                  color: FuntaColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  displayDur,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _buildCardActionChip(
                          icon: Icons.info_outline_rounded,
                          label: 'Detail',
                          color: FuntaColors.onSurfaceVariant,
                          onTap: () =>
                              _openStopDetailSheet(_activeDayIdx, stop, idx),
                        ),
                        const SizedBox(width: 6),
                        _buildCardActionChip(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Swap',
                          color: FuntaColors.primary,
                          onTap: () => _toggleSwap(_activeDayIdx, stop.id),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            displayImg,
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.onSurface,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.isMulti
                                    ? '$displayArea · Open $displayHours'
                                    : '$displayArea · $displayDur',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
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
                                          color:
                                              FuntaColors.onPrimaryFixedVariant,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          feeLabel,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: FuntaColors
                                                .onPrimaryFixedVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!widget.isMulti)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isClosedRisk
                                            ? const Color(0xFFFEF3C7)
                                            : FuntaColors.surfaceContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        'Open $displayHours',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: isClosedRisk
                                              ? const Color(0xFF92400E)
                                              : FuntaColors.onSurfaceVariant,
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
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color:
                            FuntaColors.tertiaryFixed.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: FuntaColors.onTertiaryFixed,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              displayReason,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onTertiaryFixed,
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildCardActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
