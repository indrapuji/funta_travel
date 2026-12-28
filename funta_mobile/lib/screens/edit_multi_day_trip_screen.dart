import 'dart:async';
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../data/multi_day_guide_catalog.dart';
import '../models/multi_day_models.dart';
import '../services/multi_day_api_loader.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/multi_day_formatters.dart';
import '../widgets/multi_day/multi_day_add_stops_sheet.dart';

export '../models/multi_day_models.dart' show EditMultiDayTripResult;

const Color _kInverseSurface = Color(0xFF2F2F42);
const int _kMinDurationMin = 30;
const int _kMaxDurationMin = 240;
const int _kDurationStep = 15;

class _TransportModeOption {
  final String value;
  final String shortLabel;
  final String label;
  final String hint;
  final IconData icon;

  const _TransportModeOption({
    required this.value,
    required this.shortLabel,
    required this.label,
    required this.hint,
    required this.icon,
  });
}

const List<_TransportModeOption> _kTransportOptions = [
  _TransportModeOption(
    value: 'Driving',
    shortLabel: 'Drive',
    label: 'Driving',
    hint: 'Parking & traffic-aware loops',
    icon: Icons.directions_car_rounded,
  ),
  _TransportModeOption(
    value: 'Public Transportation',
    shortLabel: 'Transit',
    label: 'Transit',
    hint: 'MRT & busway connections',
    icon: Icons.directions_transit_rounded,
  ),
  _TransportModeOption(
    value: 'Cycling',
    shortLabel: 'Cycling',
    label: 'Cycling',
    hint: 'Protected bike-lane loops',
    icon: Icons.directions_bike_rounded,
  ),
  _TransportModeOption(
    value: 'Walking',
    shortLabel: 'Walking',
    label: 'Walking',
    hint: 'Shaded pedestrian loops',
    icon: Icons.directions_walk_rounded,
  ),
];

class _EditableDayPlan {
  final int day;
  final String theme;
  double distKm;
  int transitMin;
  final List<ActiveTripStop> stops;

  _EditableDayPlan({
    required this.day,
    required this.theme,
    required this.distKm,
    required this.transitMin,
    required this.stops,
  });
}

class EditMultiDayTripScreen extends StatefulWidget {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan>? dayPlans;
  final ValueChanged<EditMultiDayTripResult>? onReoptimize;

  const EditMultiDayTripScreen({
    super.key,
    required this.draft,
    this.dayPlans,
    this.onReoptimize,
  });

  @override
  State<EditMultiDayTripScreen> createState() => _EditMultiDayTripScreenState();
}

class _EditMultiDayTripScreenState extends State<EditMultiDayTripScreen> {
  late String _departureTime;
  late String _transport;
  late List<_EditableDayPlan> _days;
  final Set<int> _reoptimizedDayIndices = <int>{};
  final Map<int, Timer> _doneTimers = <int, Timer>{};

  @override
  void initState() {
    super.initState();
    _departureTime = _normalizeTime(widget.draft.departureTime);
    _transport = _normalizeTransport(widget.draft.transport);
    if (widget.dayPlans != null && widget.dayPlans!.isNotEmpty) {
      _days = _wrapEditablePlans(widget.dayPlans!);
    } else {
      _days = const [];
      _loadDefaultPlansFromApi();
    }
  }

  List<_EditableDayPlan> _wrapEditablePlans(List<ActiveTripDayPlan> source) {
    return source
        .map(
          (dp) => _EditableDayPlan(
            day: dp.day,
            theme: dp.theme,
            distKm: dp.distKm,
            transitMin: dp.transitMin,
            stops: List<ActiveTripStop>.from(dp.stops),
          ),
        )
        .toList();
  }

  Future<void> _loadDefaultPlansFromApi() async {
    try {
      final fetched = await MultiDayApiLoader.fetchDefaultDayPlans(
        draft: widget.draft,
      );
      if (!mounted || fetched.isEmpty) return;
      setState(() {
        _days = _wrapEditablePlans(fetched);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _days = _wrapEditablePlans(
          buildMultiDayFallbackPlans(
            dayCount: widget.draft.days,
            city: _inferredCity,
            isCustomTrip: true,
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    for (final timer in _doneTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  String _normalizeTime(String raw) =>
      MultiDayFormatters.formatTimeHHmm(MultiDayFormatters.parseTimeMinutes(raw));

  String _normalizeTransport(String raw) {
    return switch (resolveMultiDayTransportKey(raw)) {
      FuntaTransportKey.driving => 'Driving',
      FuntaTransportKey.walking => 'Walking',
      FuntaTransportKey.cycling => 'Cycling',
      FuntaTransportKey.transit => 'Public Transportation',
    };
  }

  String get _inferredCity {
    final first = widget.draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: widget.draft.hotel,
      tripName: widget.draft.tripName,
      stopIds: _days.expand((d) => d.stops.map((s) => s.id)).toList(),
    );
  }

  String get _shortHotelName =>
      MultiDayFormatters.shortHotelName(widget.draft.hotel);

  _TransportModeOption get _currentTransportOption {
    for (final option in _kTransportOptions) {
      if (option.value == _transport) return option;
    }
    return _kTransportOptions[1];
  }

  int _departureMinutes() =>
      MultiDayFormatters.parseTimeMinutes(_departureTime);

  void _optimizeDayPlan(_EditableDayPlan dayPlan) {
    if (dayPlan.stops.isEmpty) {
      dayPlan.distKm = 0.0;
      dayPlan.transitMin = 0;
      return;
    }

    final city = _inferredCity;
    final origin = SmartLoopService.resolveOriginCoords(
      widget.draft.hotel,
      city,
    );
    final travelMode = SmartLoopService.normalizeTravelMode(_transport);
    final depMin = _departureMinutes();

    final coords = dayPlan.stops
        .map(
          (s) => SmartLoopService.resolveStopCoords(
            s.id,
            area: s.area,
            city: city,
          ),
        )
        .toList();
    final hoursList = dayPlan.stops.map((s) => s.hours).toList();
    final order = SmartLoopService.optimizeLoopIndices(
      origin: origin,
      coords: coords,
      hoursList: hoursList,
      departureMin: depMin,
      travelMode: travelMode,
      durationsMin: dayPlan.stops.map((s) => s.durationMin).toList(),
      stopIds: dayPlan.stops.map((s) => s.id).toList(),
      names: dayPlan.stops.map((s) => s.name).toList(),
      tripWeekday: widget.draft.checkin
          .add(Duration(days: (dayPlan.day - 1).clamp(0, 30)))
          .weekday,
    );

    final orderedStops = order.map((idx) => dayPlan.stops[idx]).toList();
    final orderedCoords = order.map((idx) => coords[idx]).toList();
    dayPlan.stops
      ..clear()
      ..addAll(orderedStops);

    final metrics = SmartLoopService.estimateLoopMetrics(
      origin: origin,
      coords: orderedCoords,
      travelMode: travelMode,
      departureMin: depMin,
    );
    dayPlan.distKm = metrics.distKm;
    dayPlan.transitMin = metrics.transitMin;
  }

  Future<void> _pickDepartureTime({VoidCallback? onUpdated}) async {
    final parts = _departureTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _departureTime =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    });
    onUpdated?.call();
  }

  Future<void> _openTripSettingsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: _kInverseSurface.withValues(alpha: 0.45),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              top: false,
              child: Center(
                heightFactor: 1.0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainerLowest,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border(
                        top: BorderSide(
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: FuntaColors.outlineVariant
                                    .withValues(alpha: 0.50),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Trip Settings',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    Navigator.of(sheetContext).pop(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Daily Departure',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.22,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Material(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: () => _pickDepartureTime(
                                onUpdated: () => setSheetState(() {}),
                              ),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                height: 46,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: FuntaColors.outlineVariant
                                        .withValues(alpha: 0.30),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule_rounded,
                                      size: 18,
                                      color: FuntaColors.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _departureTime,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      'Change',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Transport Mode',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.22,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 2.35,
                            children: [
                              for (final opt in _kTransportOptions)
                                _buildModeChoiceTile(
                                  option: opt,
                                  selected: _transport == opt.value,
                                  onTap: () {
                                    setState(() {
                                      _transport = opt.value;
                                      _reoptimizedDayIndices.clear();
                                    });
                                    setSheetState(() {});
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Add Destinations',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.22,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (int i = 0; i < _days.length; i++) ...[
                            Material(
                              color: FuntaColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                onTap: () async {
                                  Navigator.of(sheetContext).pop();
                                  await _openAddStopsSheet(i);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FuntaColors.primary
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'Day ${_days[i].day}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _days[i].theme,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${_days[i].stops.length} stops',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 18,
                                        color: FuntaColors.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (i < _days.length - 1) const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              onPressed: () => Navigator.of(sheetContext).pop(),
                              style: FilledButton.styleFrom(
                                backgroundColor: FuntaColors.primary,
                                foregroundColor: FuntaColors.onPrimary,
                                shape: const StadiumBorder(),
                              ),
                              child: const Text(
                                'Done',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModeChoiceTile({
    required _TransportModeOption option,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected
          ? FuntaColors.primaryFixed.withValues(alpha: 0.75)
          : FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? FuntaColors.primary
                  : FuntaColors.outlineVariant.withValues(alpha: 0.25),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? FuntaColors.primary
                      : FuntaColors.surfaceContainerLowest,
                ),
                child: Icon(
                  option.icon,
                  size: 16,
                  color: selected
                      ? FuntaColors.onPrimary
                      : FuntaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.shortLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? FuntaColors.primary
                            : FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      option.hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openMoveStopSheet(int dayIdx, int stopIdx) async {
    if (_days.length <= 1) return;
    final stop = _days[dayIdx].stops[stopIdx];
    final targetDayIdx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: _kInverseSurface.withValues(alpha: 0.45),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                decoration: const BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Move "${stop.name}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (int d = 0; d < _days.length; d++)
                      if (d != dayIdx) ...[
                        Material(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: () => Navigator.of(sheetContext).pop(d),
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.drive_file_move_outlined,
                                    size: 18,
                                    color: FuntaColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Move to Day ${_days[d].day} · ${_days[d].theme}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (targetDayIdx == null || !mounted) return;
    _moveStopToDay(dayIdx, stopIdx, targetDayIdx);
  }

  void _adjustStopDuration(int dayIdx, int stopIdx, int delta) {
    final stop = _days[dayIdx].stops[stopIdx];
    final nextMin = (stop.durationMin + delta).clamp(
      _kMinDurationMin,
      _kMaxDurationMin,
    );
    if (nextMin == stop.durationMin) return;

    setState(() {
      _days[dayIdx].stops[stopIdx] = ActiveTripStop(
        id: stop.id,
        name: stop.name,
        area: stop.area,
        durationMin: nextMin,
        hours: stop.hours,
        imageAsset: stop.imageAsset,
        mapCoord: stop.mapCoord,
      );
      _reoptimizedDayIndices.remove(dayIdx);
    });
  }

  void _removeStop(int dayIdx, int stopIdx) {
    setState(() {
      _days[dayIdx].stops.removeAt(stopIdx);
      _reoptimizedDayIndices.remove(dayIdx);
    });
  }

  void _moveStopToDay(int fromDayIdx, int stopIdx, int toDayIdx) {
    if (fromDayIdx == toDayIdx) return;
    if (fromDayIdx < 0 ||
        fromDayIdx >= _days.length ||
        toDayIdx < 0 ||
        toDayIdx >= _days.length) {
      return;
    }
    if (stopIdx < 0 || stopIdx >= _days[fromDayIdx].stops.length) return;

    final movedStop = _days[fromDayIdx].stops[stopIdx];
    setState(() {
      _days[fromDayIdx].stops.removeAt(stopIdx);
      final alreadyInTarget =
          _days[toDayIdx].stops.any((s) => s.id == movedStop.id);
      if (!alreadyInTarget) {
        _days[toDayIdx].stops.add(movedStop);
      }
      _reoptimizedDayIndices.remove(fromDayIdx);
      _reoptimizedDayIndices.remove(toDayIdx);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Moved "${movedStop.name}" to Day ${_days[toDayIdx].day}.',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openAddStopsSheet(int dayIdx) async {
    if (dayIdx < 0 || dayIdx >= _days.length) return;
    final dayPlan = _days[dayIdx];
    final currentStops = List<ActiveTripStop>.from(dayPlan.stops);
    final selectedIds = currentStops.map((s) => s.id).toSet();

    final scheduledElsewhere = <String, int>{};
    for (int d = 0; d < _days.length; d++) {
      if (d == dayIdx) continue;
      for (final s in _days[d].stops) {
        scheduledElsewhere[s.id] = _days[d].day;
      }
    }

    final legacyCatalog = <ActiveTripStop>[
      for (final dp in kMultiDayCuratedFallbackPlans) ...dp.stops,
    ];

    final updatedStops = await MultiDayAddStopsSheet.show(
      context,
      city: _inferredCity,
      dayNumber: dayPlan.day,
      currentDayStops: currentStops,
      selectedIds: selectedIds,
      scheduledElsewhere: scheduledElsewhere,
      legacyJakartaStops: legacyCatalog,
    );

    if (updatedStops == null || !mounted) return;
    setState(() {
      dayPlan.stops
        ..clear()
        ..addAll(updatedStops);
      _reoptimizedDayIndices.remove(dayIdx);
    });
  }

  void _handleReoptimizeDay(int dayIdx) {
    _doneTimers[dayIdx]?.cancel();
    setState(() {
      _optimizeDayPlan(_days[dayIdx]);
      _reoptimizedDayIndices.add(dayIdx);
    });
    _doneTimers[dayIdx] = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _reoptimizedDayIndices.remove(dayIdx);
      });
    });
  }

  Future<void> _openConfirmDialog() async {
    final totalStops = _days.fold<int>(0, (sum, d) => sum + d.stops.length);
    if (totalStops == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please keep at least 1 destination in your multi-day trip.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: _kInverseSurface.withValues(alpha: 0.60),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: FuntaColors.primaryFixed,
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          size: 22,
                          color: FuntaColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Re-optimize Entire Trip?',
                              style: TextStyle(
                                fontSize: 18,
                                height: 24 / 18,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'FUNTA will recalculate the fastest ${_currentTransportOption.shortLabel.toLowerCase()} circular routes from $_shortHotelName across all days.',
                              style: const TextStyle(
                                fontSize: 13,
                                height: 18 / 13,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => Navigator.of(dialogContext).pop(false),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 16,
                              ),
                              child: Text(
                                'Cancel',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 18 / 13,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Material(
                          color: FuntaColors.primary,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => Navigator.of(dialogContext).pop(true),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 16,
                              ),
                              child: Text(
                                'Re-optimize',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 18 / 13,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onPrimary,
                                ),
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
          ),
        );
      },
    );

    if (confirmed != true || !mounted) return;

    for (final day in _days) {
      _optimizeDayPlan(day);
    }

    final updatedDraft = widget.draft.copyWith(
      departureTime: _departureTime,
      transport: _transport,
    );
    final updatedPlans = _days
        .map(
          (dp) => ActiveTripDayPlan(
            day: dp.day,
            theme: dp.theme,
            distKm: dp.distKm,
            transitMin: dp.transitMin,
            stops: List<ActiveTripStop>.unmodifiable(dp.stops),
          ),
        )
        .toList();

    final result = EditMultiDayTripResult(
      draft: updatedDraft,
      dayPlans: updatedPlans,
    );

    if (widget.onReoptimize != null) {
      widget.onReoptimize!(result);
      return;
    }

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              _buildStickyHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < _days.length; i++) ...[
                            _buildDayCard(i, _days[i]),
                            if (i < _days.length - 1)
                              const SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildFloatingBottomCta(),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Transform.translate(
                        offset: const Offset(-8, 0),
                        child: Tooltip(
                          message: 'Back to Itinerary',
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.of(context).maybePop(),
                              customBorder: const CircleBorder(),
                              hoverColor: FuntaColors.surfaceContainerLow,
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 22,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Edit Trip',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                height: 22 / 16,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            Text(
                              '${widget.draft.tripName} · ${_currentTransportOption.shortLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                height: 14 / 11,
                                letterSpacing: 0.22,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(8, 0),
                        child: Tooltip(
                          message: 'Trip Settings',
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: _openTripSettingsSheet,
                              customBorder: const CircleBorder(),
                              hoverColor: FuntaColors.surfaceContainerLow,
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.tune_rounded,
                                  size: 20,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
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
      ),
    );
  }

  Widget _buildDayCard(int dayIdx, _EditableDayPlan dayPlan) {
    final isDone = _reoptimizedDayIndices.contains(dayIdx);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.20),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Day ${dayPlan.day}',
                        style: const TextStyle(
                          fontSize: 11,
                          height: 14 / 11,
                          letterSpacing: 0.22,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dayPlan.theme,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 22 / 16,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: FuntaColors.primaryFixed,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => _handleReoptimizeDay(dayIdx),
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDone ? Icons.check_rounded : Icons.bolt_rounded,
                          size: 14,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isDone ? 'Done' : 'Re-optimize',
                          style: const TextStyle(
                            fontSize: 11,
                            height: 14 / 11,
                            letterSpacing: 0.22,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimaryFixedVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (dayPlan.stops.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'No stops left for this day.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            )
          else
            Column(
              children: [
                for (int sIdx = 0; sIdx < dayPlan.stops.length; sIdx++) ...[
                  _buildStopRow(dayIdx, sIdx, dayPlan.stops[sIdx]),
                  if (sIdx < dayPlan.stops.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStopRow(int dayIdx, int stopIdx, ActiveTripStop stop) {
    final canDecrease = stop.durationMin > _kMinDurationMin;
    final canIncrease = stop.durationMin < _kMaxDurationMin;

    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onLongPress: _days.length > 1
            ? () => _openMoveStopSheet(dayIdx, stopIdx)
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Open ${stop.hours}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 14 / 11,
                        letterSpacing: 0.22,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _durationStepButton(
                icon: Icons.remove_rounded,
                tooltip: 'Decrease duration',
                enabled: canDecrease,
                onTap: () =>
                    _adjustStopDuration(dayIdx, stopIdx, -_kDurationStep),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 52,
                child: Text(
                  MultiDayFormatters.formatDurationHourMin(stop.durationMin),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 15 / 12,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _durationStepButton(
                icon: Icons.add_rounded,
                tooltip: 'Increase duration',
                enabled: canIncrease,
                onTap: () =>
                    _adjustStopDuration(dayIdx, stopIdx, _kDurationStep),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'Remove ${stop.name}',
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => _removeStop(dayIdx, stopIdx),
                    customBorder: const CircleBorder(),
                    hoverColor: FuntaColors.errorContainer,
                    splashColor: FuntaColors.errorContainer,
                    child: const SizedBox(
                      width: 28,
                      height: 28,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: FuntaColors.onSurfaceVariant,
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

  Widget _durationStepButton({
    required IconData icon,
    required String tooltip,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: FuntaColors.surfaceContainerLowest,
        shape: CircleBorder(
          side: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.30),
          ),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              icon,
              size: 15,
              color: enabled
                  ? FuntaColors.onSurface
                  : FuntaColors.onSurfaceVariant.withValues(alpha: 0.40),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingBottomCta() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: FuntaColors.primary.withValues(alpha: 0.34),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: _openConfirmDialog,
                style: FilledButton.styleFrom(
                  backgroundColor: FuntaColors.primary,
                  foregroundColor: FuntaColors.onPrimary,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bolt_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Re-optimize Entire Trip',
                      style: TextStyle(
                        fontSize: 16,
                        height: 20 / 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
