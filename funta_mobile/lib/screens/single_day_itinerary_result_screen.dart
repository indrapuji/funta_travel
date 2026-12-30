import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../data/single_day_itinerary_data.dart';
import '../services/active_trip_progress_service.dart';
import '../services/single_day_itinerary_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_single_day_trip_screen.dart';
import 'edit_single_day_trip_screen.dart';
import 'single_day_choose_destinations_screen.dart';
import 'single_day_create_trip_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'single_day_route_map_screen.dart';

const Color _kOnPrimaryFixed = Color(0xFF0E006A);
const Color _kSecondaryFixed = Color(0xFFE4DFFF);
const Color _kOnSecondaryFixedVariant = Color(0xFF3F2FAF);
const Color _kSurfaceContainerHigh = Color(0xFFE8E5FF);

class SingleDayItineraryResultScreen extends StatefulWidget {
  final SingleDayTripDraft draft;
  final List<SingleDayDestinationItem>? selectedStops;
  final VoidCallback? onBack;
  final VoidCallback? onEditTrip;
  final VoidCallback? onCloseToMyTrips;

  const SingleDayItineraryResultScreen({
    super.key,
    required this.draft,
    this.selectedStops,
    this.onBack,
    this.onEditTrip,
    this.onCloseToMyTrips,
  });

  @override
  State<SingleDayItineraryResultScreen> createState() =>
      _SingleDayItineraryResultScreenState();
}

class _SingleDayItineraryResultScreenState
    extends State<SingleDayItineraryResultScreen> {
  late SingleDayTripDraft _draft;
  late List<SingleDayDestinationItem> _stops;
  bool _isSaved = false;
  double? _apiDistKm;
  int? _apiTransitMin;
  List<int>? _apiLegMins;
  String? _smartTransitOrTrafficNote;
  String? _lunchBreakNote;
  String? _paceWarning;
  List<String> _scheduleAdjustments = const [];
  List<String> _scheduleWarnings = const [];

  String get _inferredCity {
    final first = _draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: _draft.hotel,
      tripName: _draft.tripName,
      stopIds: _stops.map((s) => s.id).toList(),
    );
  }

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    _stops = (widget.selectedStops != null && widget.selectedStops!.isNotEmpty)
        ? List<SingleDayDestinationItem>.from(widget.selectedStops!)
        : kSingleDayJakartaCatalog.take(4).toList();
    _hydrateComputedRoute();
  }

  @override
  void didUpdateWidget(covariant SingleDayItineraryResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.draft != widget.draft ||
        oldWidget.selectedStops != widget.selectedStops) {
      setState(() {
        _draft = widget.draft;
        _stops =
            (widget.selectedStops != null && widget.selectedStops!.isNotEmpty)
                ? List<SingleDayDestinationItem>.from(widget.selectedStops!)
                : kSingleDayJakartaCatalog.take(4).toList();
      });
      _hydrateComputedRoute();
    }
  }

  Future<void> _hydrateComputedRoute() async {
    final hydrated = await SingleDayItineraryService.hydrateComputedRoute(
      draft: _draft,
      stops: _stops,
      departStartMin: _departStartMin,
    );
    if (!mounted || hydrated == null) return;
    setState(() {
      _apiDistKm = hydrated.distanceKm;
      if (hydrated.transitMinutes != null) {
        _apiTransitMin = hydrated.transitMinutes;
      }
      if (hydrated.legMinutes != null) {
        _apiLegMins = hydrated.legMinutes;
      }
      _smartTransitOrTrafficNote = hydrated.smartTransitOrTrafficNote;
      _lunchBreakNote = hydrated.lunchBreakNote;
      _paceWarning = hydrated.paceWarning;
      _scheduleAdjustments = hydrated.scheduleAdjustments;
      _scheduleWarnings = hydrated.scheduleWarnings;
    });
  }

  SmartDaySchedule _computeSchedule() => SingleDayItineraryService.computeSchedule(
        draft: _draft,
        stops: _stops,
        city: _inferredCity,
        departStartMin: _departStartMin,
        modeKey: _modeKey,
        apiLegMins: _apiLegMins,
      );

  int _legMinutesForIndex(int index) =>
      SingleDayItineraryService.legMinutesForIndex(
        index: index,
        stops: _stops,
        city: _inferredCity,
        hotel: _draft.hotel,
        transport: _draft.transport,
        modeKey: _modeKey,
        apiLegMins: _apiLegMins,
      );

  ItineraryTransportKey get _modeKey =>
      SingleDayItineraryService.resolveItineraryTransport(_draft.transport);

  ItineraryModeMeta get _modeMeta => kItineraryModeMeta[_modeKey]!;

  double get _totalDistKm =>
      _apiDistKm ??
      (_modeMeta.baseDistKm + _stops.length * _modeMeta.distPerStopKm);

  int get _totalTransitMin =>
      _apiTransitMin ??
      (_modeMeta.heroTravelBaseMin +
          _stops.length * _modeMeta.heroTravelPerStopMin);

  int get _departStartMin =>
      _draft.departureTime.hour * 60 + _draft.departureTime.minute;

  String get _departStr => SingleDayItineraryService.fmtTimeMin(_departStartMin);

  SingleDayTransitGuide _transitGuideForLeg({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) =>
      SingleDayItineraryService.transitGuideForLeg(
        fromId: fromId,
        toId: toId,
        fromName: fromName,
        toName: toName,
        city: _inferredCity,
        hotel: _draft.hotel,
      );

  SingleDayModeLegGuide _nonTransitGuideForStop(String stopId) =>
      SingleDayItineraryService.nonTransitGuideForStop(
        stopId: stopId,
        city: _inferredCity,
        hotel: _draft.hotel,
        transport: _draft.transport,
        modeKey: _modeKey,
      );

  ({int tickets, int transit}) _calcCostBreakdown() =>
      SingleDayItineraryService.calculateCostBreakdown(
        stops: _stops,
        city: _inferredCity,
        hotel: _draft.hotel,
        transport: _draft.transport,
      );

  List<SingleDayStopItem> _buildActiveStops([SmartDaySchedule? precomputed]) =>
      SingleDayItineraryService.buildActiveStops(
        draft: _draft,
        stops: _stops,
        city: _inferredCity,
        departStartMin: _departStartMin,
        modeKey: _modeKey,
        apiLegMins: _apiLegMins,
        precomputed: precomputed,
      );

  void _applyEditedTrip(EditSingleDayTripResult result) {
    setState(() {
      _draft = result.draft;
      _stops = List<SingleDayDestinationItem>.from(result.stops);
      _apiDistKm = null;
      _apiTransitMin = null;
      _apiLegMins = null;
      _isSaved = false;
    });
    _hydrateComputedRoute();
  }

  void _openMapView() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SingleDayRouteMapScreen(
          draft: _draft,
          stops: _stops,
          onStopsUpdated: (updated) {
            setState(() {
              _stops = List<SingleDayDestinationItem>.from(updated);
              _apiDistKm = null;
              _apiTransitMin = null;
              _apiLegMins = null;
              _isSaved = false;
            });
            _hydrateComputedRoute();
          },
          onTripUpdated: _applyEditedTrip,
        ),
      ),
    );
  }

  void _handleSaveTrip() {
    final schedule = _computeSchedule();
    final effectiveDepartStr = schedule.effectiveDepartureTime;
    final returnTimeStr = schedule.returnTime;
    final cost = _calcCostBreakdown();
    final totalCost = cost.tickets + cost.transit;
    final costLabel = totalCost <= 0
        ? 'Free'
        : (totalCost >= 1000
            ? 'Rp ${(totalCost / 1000).round()}K'
            : SingleDayItineraryService.formatIdrAmount(totalCost));
    final heroImg = _stops.isNotEmpty
        ? _stops.first.img
        : 'assets/images/dest_monas_jakarta_1797582601392.jpg';

    ActiveTripProgressService.instance.saveTrip(
      SavedTripSnapshot(
        id: 'single-custom-${_draft.tripName.toLowerCase()}-${_inferredCity.toLowerCase()}',
        tripName: _draft.tripName,
        destination: _draft.city,
        hotel: _draft.hotel,
        transport: _draft.transport,
        departureTime: effectiveDepartStr,
        returnTime: returnTimeStr,
        isMulti: false,
        totalDays: 1,
        isCustom: true,
        stopsCount: _stops.length,
        distanceLabel: '${_totalDistKm.toStringAsFixed(1)} km',
        costLabel: costLabel,
        imageAsset: heroImg,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        estimatedCostIdr: totalCost,
        singleDraft: _draft,
        singleDayStops: List<SingleDayDestinationItem>.unmodifiable(_stops),
      ),
    );
    ActiveTripProgressService.instance.syncItinerary({
      'trip_name': _draft.tripName,
      'city': _draft.city,
      'hotel': _draft.hotel,
      'transport': _draft.transport,
      'departure_time': effectiveDepartStr,
      'return_time': returnTimeStr,
      'distance_km': double.parse(_totalDistKm.toStringAsFixed(1)),
      'estimated_cost_idr': totalCost,
      'stops': _stops
          .map((s) => {
                'id': s.id,
                'name': s.name,
                'hours': s.hours,
                'duration_min': s.durationMin,
                'fee': s.fee,
                'address': s.address,
                'image_asset': s.img,
              })
          .toList(),
    });
    setState(() {
      _isSaved = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${_draft.tripName}" saved to your trips.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleSaveAndStart(String returnTimeStr) {
    final schedule = _computeSchedule();
    final activeStops = _buildActiveStops(schedule);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActiveSingleDayTripScreen(
          tripName: _draft.tripName,
          hotel: _draft.hotel,
          transport: _draft.transport,
          departureTime: schedule.effectiveDepartureTime,
          returnTime: schedule.returnTime,
          distLabel: '${_totalDistKm.toStringAsFixed(1)} km',
          isCustom: true,
          stops: activeStops,
          tripDate: _draft.tripDate,
        ),
      ),
    );
  }

  Future<void> _handleEditTrip() async {
    if (widget.onEditTrip != null) {
      widget.onEditTrip!();
      return;
    }
    final result = await Navigator.of(context).push<EditSingleDayTripResult>(
      MaterialPageRoute(
        builder: (_) => EditSingleDayTripScreen(
          draft: _draft,
          stops: _stops,
        ),
      ),
    );
    if (result == null || !mounted) return;
    _applyEditedTrip(result);
  }

  void _handleClose() {
    if (widget.onCloseToMyTrips != null) {
      widget.onCloseToMyTrips!();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openStopDetailModal(
    SingleDayDestinationItem stop,
    String timeRange,
  ) {
    final cityLabel = _draft.city.split(',').first.trim().isNotEmpty
        ? _draft.city.split(',').first.trim()
        : 'Jakarta';
    final det = kSingleStopDetails[stop.id] ??
        SingleDayStopDetailMeta(
          area: stop.area.isNotEmpty ? stop.area : cityLabel,
          fee: SmartLoopService.formattedTicketFeeForStop(
            stop.id,
            fallbackFeeText: stop.fee,
          ),
          ticketNote: 'Standard public entry.',
          desc: stop.desc.isNotEmpty
              ? stop.desc
              : 'Custom selected destination on your 1-day $cityLabel route.',
          tip: 'Custom selected stop',
          highlights: const ['Custom Pick'],
        );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: FuntaColors.onSurface.withValues(alpha: 0.45),
      builder: (sheetContext) {
        final maxSheetHeight = MediaQuery.of(sheetContext).size.height * 0.85;
        return SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 448,
                maxHeight: maxSheetHeight,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 176,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            FuntaSmartImage(
                              stop.img,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _imageFallback(),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Material(
                                color:
                                    FuntaColors.surface.withValues(alpha: 0.9),
                                shape: const CircleBorder(),
                                elevation: 2,
                                child: InkWell(
                                  onTap: () => Navigator.of(sheetContext).pop(),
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
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.surface
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  det.area,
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
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  timeRange,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.primary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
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
                                        Icons.confirmation_number_rounded,
                                        size: 13,
                                        color: FuntaColors.onTertiaryFixed,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        det.fee == 'Free'
                                            ? 'Free Entry'
                                            : 'Ticket ${det.fee}',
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
                              stop.name,
                              style: const TextStyle(
                                fontSize: 20,
                                height: 1.3,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              det.desc,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _modalMetricTile('ENTRY FEE', det.fee),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _modalMetricTile(
                                    'OPEN HOURS',
                                    stop.hours,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _modalMetricTile(
                                    'DURATION',
                                    SingleDayItineraryService.fmtDurationMin(stop.durationMin),
                                  ),
                                ),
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
                                    Icons.info_rounded,
                                    size: 16,
                                    color: FuntaColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      det.ticketNote,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        height: 1.35,
                                        fontWeight: FontWeight.w500,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final h in det.highlights)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FuntaColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(999),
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
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Material(
                                  color: FuntaColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(999),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.of(sheetContext).pop();
                                      _handleEditTrip();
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
                                            Icons.tune_rounded,
                                            size: 18,
                                            color: FuntaColors.primary,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Edit Order',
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
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SizedBox(
                                    height: 44,
                                    child: FilledButton(
                                      onPressed: () =>
                                          Navigator.of(sheetContext).pop(),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            FuntaColors.primaryContainer,
                                        foregroundColor:
                                            FuntaColors.onPrimaryContainer,
                                        shape: const StadiumBorder(),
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
                                ),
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
          ),
        );
      },
    );
  }

  Widget _modalMetricTile(String label, String value) {
    return Container(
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cost = _calcCostBreakdown();
    final schedule = _computeSchedule();
    final effectiveDepartStr = schedule.effectiveDepartureTime;
    final legMins = [
      for (int i = 0; i < _stops.length; i++)
        i < schedule.stops.length
            ? schedule.stops[i].legMin
            : _legMinutesForIndex(i),
    ];
    final stopWindows = [
      for (int i = 0; i < _stops.length; i++)
        i < schedule.stops.length
            ? schedule.stops[i].timeRange
            : '${SingleDayItineraryService.fmtTimeMin(_departStartMin)} – ${SingleDayItineraryService.fmtTimeMin(_departStartMin + _stops[i].durationMin)}',
    ];
    final returnLegMin = schedule.returnLegMin;
    final returnTimeStr = schedule.returnTime;
    final localAdjustments = schedule.adjustmentNotes;
    final localWarnings = schedule.warnings;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Frosted Header
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: FuntaColors.surface.withValues(alpha: 0.95),
                      border: Border(
                        bottom: BorderSide(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.25),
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
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: widget.onBack ??
                                        () => Navigator.of(context).maybePop(),
                                    icon: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: FuntaColors.onSurface,
                                      size: 22,
                                    ),
                                    tooltip: 'Back to Optimize',
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6),
                                    child: Column(
                                      children: [
                                        Text(
                                          _modeMeta.headerTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            height: 1.3,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          '${_draft.tripName} · ${_modeMeta.headerSubtitleSuffix}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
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
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: _handleEditTrip,
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      color: FuntaColors.primary,
                                      size: 20,
                                    ),
                                    tooltip: 'Edit Trip',
                                  ),
                                ),
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: _handleClose,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: FuntaColors.onSurfaceVariant,
                                      size: 22,
                                    ),
                                    tooltip: 'Close to My Trips',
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
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 156),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeroCard(_modeMeta.displayLabel),
                          const SizedBox(height: 16),
                          _buildCostSummaryCard(cost),
                          if (_smartTransitOrTrafficNote != null ||
                              _lunchBreakNote != null ||
                              _paceWarning != null ||
                              localAdjustments.isNotEmpty ||
                              _scheduleAdjustments.isNotEmpty ||
                              localWarnings.isNotEmpty ||
                              _scheduleWarnings.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: FuntaColors.outlineVariant
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Smart Loop Insights',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                  if (_smartTransitOrTrafficNote != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _smartTransitOrTrafficNote!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: FuntaColors.primary,
                                      ),
                                    ),
                                  ],
                                  for (final adj in (localAdjustments.isNotEmpty
                                      ? localAdjustments
                                      : _scheduleAdjustments)) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Opening-hours sync: $adj',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0F766E),
                                      ),
                                    ),
                                  ],
                                  if (_lunchBreakNote != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _lunchBreakNote!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w500,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                  if (_paceWarning != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _paceWarning!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                  for (final w in (localWarnings.isNotEmpty
                                      ? localWarnings
                                      : _scheduleWarnings)) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Heads-up: $w',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          _buildTimelineSection(
                            legMins: legMins,
                            returnLegMin: returnLegMin,
                            stopWindows: stopWindows,
                            returnTimeStr: returnTimeStr,
                            effectiveDepartStr: effectiveDepartStr,
                            schedule: schedule,
                          ),
                        ],
                      ),
                    ),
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
            child: _buildBottomBar(returnTimeStr),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(String transportBadge) {
    final transitValue = _totalTransitMin < 60
        ? '${_totalTransitMin}m'
        : SingleDayItineraryService.fmtDurationMin(_totalTransitMin);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.14),
            blurRadius: 32,
            offset: const Offset(0, 12),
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _modeMeta.heroBadgeIcon,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _modeMeta.heroBadgeLabel,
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  transportBadge,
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
            _draft.tripName,
            style: const TextStyle(
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 4),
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
                  (_draft.endLocation ?? '').trim().isNotEmpty
                      ? '${_draft.hotel} → ${_draft.endLocation!.trim()}'
                      : 'Start & end at ${_draft.hotel}',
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _heroStatTile(
                  '${_stops.length} Stops',
                  _modeMeta.heroStopsSubtitle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(
                  '${_totalDistKm.toStringAsFixed(1)} km',
                  'Loop Distance',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(transitValue, _modeMeta.heroTravelLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStatTile(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: _kOnPrimaryFixed.withValues(alpha: 0.25),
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
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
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

  Widget _buildCostSummaryCard(({int tickets, int transit}) cost) {
    final subtitle = _modeMeta.costSubtitle;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
                      subtitle,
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
                    SingleDayItineraryService.formatIdrAmount(cost.tickets + cost.transit),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Text(
                    'TRIP EST.',
                    style: TextStyle(
                      fontSize: 10,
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
                child: _costMiniTile(
                  icon: Icons.confirmation_number_rounded,
                  label: 'Tickets',
                  amount: SingleDayItineraryService.formatIdrAmount(cost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _costMiniTile(
                  icon: _modeMeta.costTileIcon,
                  label: _modeMeta.costTileLabel,
                  amount: SingleDayItineraryService.formatIdrAmount(cost.transit),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _costMiniTile({
    required IconData icon,
    required String label,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: FuntaColors.primary),
                const SizedBox(width: 4),
                Flexible(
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
          ),
          const SizedBox(width: 4),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection({
    required List<int> legMins,
    required int returnLegMin,
    required List<String> stopWindows,
    required String returnTimeStr,
    required String effectiveDepartStr,
    required SmartDaySchedule schedule,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Step-by-Step Route',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                (_draft.endLocation ?? '').trim().isNotEmpty
                    ? 'Arrive $returnTimeStr'
                    : 'Return $returnTimeStr',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Start Anchor Card
        _buildAnchorCard(
          isStart: true,
          badgeText: schedule.wasDepartureAdjusted
              ? 'START · $effectiveDepartStr (from $_departStr)'
              : 'START · $effectiveDepartStr',
          title: _draft.hotel,
          trailingWidget: Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: _handleEditTrip,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Timeline Connectors & Numbered Stops
        for (int i = 0; i < _stops.length; i++) ...[
          const SizedBox(height: 10),
          _buildTransitConnector(
            labelText: i == 0 ? 'Stay → Stop 1' : 'Stop $i → Stop ${i + 1}',
            timeText: '${legMins[i]} min',
            guide: _transitGuideForLeg(
              fromId: i == 0 ? 'hotel' : _stops[i - 1].id,
              toId: _stops[i].id,
              fromName: i == 0 ? _draft.hotel : _stops[i - 1].name,
              toName: _stops[i].name,
            ),
            modeGuide: _nonTransitGuideForStop(_stops[i].id),
          ),
          if (i < schedule.stops.length &&
              schedule.stops[i].adjustmentNote != null) ...[
            const SizedBox(height: 8),
            _buildScheduleBufferNote(
              schedule.stops[i].adjustmentNote!,
              isWarning: schedule.stops[i].arrivedClosed,
            ),
          ],
          const SizedBox(height: 10),
          _buildStopCard(
            index: i,
            stop: _stops[i],
            timeRange: stopWindows[i],
            scheduledStop: i < schedule.stops.length ? schedule.stops[i] : null,
          ),
          if (schedule.lunchAfterStopIndex == i &&
              schedule.lunchStartMin != null) ...[
            const SizedBox(height: 10),
            _buildLunchBreakTimelineCard(schedule),
          ],
        ],

        // Return Connector & Anchor
        const SizedBox(height: 10),
        _buildTransitConnector(
          labelText: (_draft.endLocation ?? '').trim().isNotEmpty
              ? 'Stop ${_stops.length} → Finish'
              : 'Stop ${_stops.length} → Return',
          timeText: '$returnLegMin min',
          guide: _transitGuideForLeg(
            fromId: _stops.isNotEmpty ? _stops.last.id : 'hotel',
            toId: 'return',
            fromName: _stops.isNotEmpty ? _stops.last.name : _draft.hotel,
            toName: (_draft.endLocation ?? '').trim().isNotEmpty
                ? _draft.endLocation!.trim()
                : _draft.hotel,
          ),
          modeGuide: _nonTransitGuideForStop('return'),
        ),
        const SizedBox(height: 10),
        _buildAnchorCard(
          isStart: false,
          badgeText: 'FINISH · $returnTimeStr',
          title: (_draft.endLocation ?? '').trim().isNotEmpty
              ? 'Arrive at ${_draft.endLocation!.trim()}'
              : 'Back at ${_draft.hotel}',
          trailingWidget: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              (_draft.endLocation ?? '').trim().isNotEmpty
                  ? 'Point-to-Point'
                  : 'Circular',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnchorCard({
    required bool isStart,
    required String badgeText,
    required String title,
    required Widget trailingWidget,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                if (!isStart)
                  Container(
                    width: 2,
                    height: 12,
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: FuntaColors.primary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                if (isStart) const SizedBox(height: 12),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isStart
                        ? FuntaColors.primary
                        : FuntaColors.tertiaryFixed,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isStart ? Icons.hotel_rounded : Icons.flag_rounded,
                    size: 15,
                    color: isStart
                        ? FuntaColors.onPrimary
                        : FuntaColors.onTertiaryFixed,
                  ),
                ),
                if (isStart)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: FuntaColors.primary.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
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
                          badgeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isStart
                                ? FuntaColors.primary
                                : FuntaColors.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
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
                  const SizedBox(width: 8),
                  trailingWidget,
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
    required SingleDayTransitGuide guide,
    required SingleDayModeLegGuide modeGuide,
  }) {
    final mode = _draft.transport;
    final showPublic = SingleDayItineraryService.isPublicTransitMode(mode);
    final isWalkTransitLeg = showPublic &&
        guide.how != null &&
        guide.how!.toLowerCase().startsWith('walk');
    final icon = (isWalkTransitLeg || modeGuide.isWalk)
        ? Icons.directions_walk_rounded
        : SingleDayItineraryService.modeTransportIcon(mode);

    Widget content;
    if (showPublic && guide.rides != null && guide.rides!.length > 1) {
      content = Container(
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
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _kSecondaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.swap_calls_rounded,
                        size: 12,
                        color: _kOnSecondaryFixedVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${guide.rides!.length} Rides · ${guide.rides!.length - 1} Transfer',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: _kOnSecondaryFixedVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _miniBadge(
                      guide.price,
                      FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                      FuntaColors.onTertiaryFixed,
                    ),
                    const SizedBox(width: 4),
                    _miniBadge(
                      timeText,
                      FuntaColors.primaryFixed,
                      FuntaColors.onPrimaryFixedVariant,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (int rIdx = 0; rIdx < guide.rides!.length; rIdx++) ...[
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest
                      .withValues(alpha: 0.85),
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
                      alignment: Alignment.center,
                      margin: const EdgeInsets.only(top: 1),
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
                            guide.rides![rIdx].line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            guide.rides![rIdx].route,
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
                    const SizedBox(width: 6),
                    _miniBadge(
                      guide.rides![rIdx].fare,
                      guide.rides![rIdx].fare == 'Included'
                          ? FuntaColors.primaryFixed.withValues(alpha: 0.8)
                          : FuntaColors.tertiaryFixed.withValues(alpha: 0.7),
                      guide.rides![rIdx].fare == 'Included'
                          ? FuntaColors.onPrimaryFixedVariant
                          : FuntaColors.onTertiaryFixed,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    } else if (showPublic && guide.how != null) {
      final parts = guide.how!.split(' · ');
      final linePart = parts.first
          .replaceFirst(RegExp(r'^Take\s+', caseSensitive: false), '');
      final routePart =
          parts.length > 1 ? parts.sublist(1).join(' · ') : guide.how!;
      content = Container(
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
                _miniBadge(
                  guide.price,
                  FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                  FuntaColors.onTertiaryFixed,
                ),
                const SizedBox(width: 4),
                _miniBadge(
                  timeText,
                  FuntaColors.primaryFixed,
                  FuntaColors.onPrimaryFixedVariant,
                ),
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
    } else {
      content = Container(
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
                    '$labelText · ${modeGuide.title}',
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
                _miniBadge(
                  modeGuide.price,
                  FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                  FuntaColors.onTertiaryFixed,
                ),
                const SizedBox(width: 4),
                _miniBadge(
                  timeText,
                  FuntaColors.primaryFixed,
                  FuntaColors.onPrimaryFixedVariant,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              modeGuide.subtitle,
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
                  decoration: BoxDecoration(
                    color: showPublic && guide.rides != null
                        ? FuntaColors.primaryFixed
                        : _kSurfaceContainerHigh,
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
          Expanded(child: content),
        ],
      ),
    );
  }

  Widget _miniBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _buildLunchBreakTimelineCard(SmartDaySchedule schedule) {
    final startMin = schedule.lunchStartMin ?? (12 * 60);
    final endMin = startMin + schedule.lunchDurationMin;
    String formatLunchMinutes(int minutes) {
      final hour = (minutes ~/ 60) % 24;
      final minute = minutes % 60;
      final suffix = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
    }

    final window =
        '${formatLunchMinutes(startMin)} – ${formatLunchMinutes(endMin)}';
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
                  _miniBadge(
                    '${schedule.lunchDurationMin}m',
                    const Color(0xFFFEF3C7),
                    const Color(0xFF92400E),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleBufferNote(String note, {bool isWarning = false}) {
    final bg = isWarning
        ? const Color(0xFFFEF3C7)
        : FuntaColors.primaryFixed.withValues(alpha: 0.55);
    final fg = isWarning
        ? const Color(0xFF92400E)
        : FuntaColors.onPrimaryFixedVariant;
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
              isWarning ? Icons.schedule_rounded : Icons.access_time_filled_rounded,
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

  Widget _buildStopCard({
    required int index,
    required SingleDayDestinationItem stop,
    required String timeRange,
    SmartScheduledStop? scheduledStop,
  }) {
    final cityLabel = _draft.city.split(',').first.trim().isNotEmpty
        ? _draft.city.split(',').first.trim()
        : 'Jakarta';
    final det = kSingleStopDetails[stop.id] ??
        SingleDayStopDetailMeta(
          area: stop.area.isNotEmpty ? stop.area : cityLabel,
          fee: SmartLoopService.formattedTicketFeeForStop(
            stop.id,
            fallbackFeeText: stop.fee,
          ),
          ticketNote: 'Standard public entry.',
          desc: stop.desc,
          tip: 'Custom selected stop',
          highlights: const ['Custom Pick'],
        );
    final feeLabel = det.fee == 'Free' ? 'Free Entry' : 'Entry ${det.fee}';
    final displayDur = scheduledStop?.visitDurationMin ?? stop.durationMin;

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
                    '${index + 1}',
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
            child: Material(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: () => _openStopDetailModal(stop, timeRange),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
                                Flexible(
                                  child: Text(
                                    timeRange,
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
                                _miniBadge(
                                  SingleDayItineraryService.fmtDurationMin(displayDur),
                                  FuntaColors.surfaceContainer,
                                  FuntaColors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: () =>
                                  _openStopDetailModal(stop, timeRange),
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 13,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Detail',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SizedBox(
                              width: 80,
                              height: 80,
                              child: FuntaSmartImage(
                                stop.img,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _imageFallback(),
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
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.25,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${det.area} · Open ${(scheduledStop != null && scheduledStop.effectiveHours.isNotEmpty) ? scheduledStop.effectiveHours : stop.hours}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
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
                                    color: FuntaColors.primaryFixed
                                        .withValues(alpha: 0.75),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.confirmation_number_rounded,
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
                                          color:
                                              FuntaColors.onPrimaryFixedVariant,
                                        ),
                                      ),
                                    ],
                                  ),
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
                              FuntaColors.tertiaryFixed.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.tips_and_updates_rounded,
                              size: 14,
                              color: FuntaColors.onTertiaryFixed,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                det.tip,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.3,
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
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(String returnTimeStr) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: FuntaColors.surface.withValues(alpha: 0.95),
            border: Border(
              top: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_stops.length} stops · ${_totalDistKm.toStringAsFixed(1)} km · ${_draft.transport}',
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
                            _isSaved ? 'Saved' : _modeMeta.readyLabel,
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
                          _outlinedFooterPill(
                            icon: Icons.map_rounded,
                            label: 'Map',
                            onTap: _openMapView,
                          ),
                          const SizedBox(width: 8),
                          _outlinedFooterPill(
                            icon: _isSaved
                                ? Icons.bookmark_added_rounded
                                : Icons.bookmark_add_rounded,
                            label: _isSaved ? 'Saved' : 'Save',
                            onTap: _handleSaveTrip,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: () =>
                                    _handleSaveAndStart(returnTimeStr),
                                style: FilledButton.styleFrom(
                                  backgroundColor: FuntaColors.primaryContainer,
                                  foregroundColor:
                                      FuntaColors.onPrimaryContainer,
                                  shape: const StadiumBorder(),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Save & Start',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(Icons.check_circle_rounded, size: 19),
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _outlinedFooterPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: FuntaColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: FuntaColors.primary),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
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

  Widget _imageFallback() {
    return Container(
      color: FuntaColors.surfaceContainer,
      child: const Icon(
        Icons.place_outlined,
        color: FuntaColors.primary,
      ),
    );
  }
}
