import 'package:material_ui/material_ui.dart';

import '../data/multi_day_guide_catalog.dart';
import '../models/multi_day_models.dart';
import '../repositories/funta_api_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/multi_day_formatters.dart';
import '../widgets/multi_day/multi_day_shared_widgets.dart';
import '../widgets/multi_day/multi_day_stop_detail_sheet.dart';
import 'active_multi_day_trip_screen.dart';
import 'edit_multi_day_trip_screen.dart';
import 'multi_day_map_view_screen.dart';

const Color _kOnPrimaryFixed = Color(0xFF0E006A);
const Color _kSecondaryFixed = Color(0xFFE4DFFF);
const Color _kOnSecondaryFixedVariant = Color(0xFF3F2FAF);
const Color _kSurfaceContainerHigh = Color(0xFFE8E5FF);

class _DayCostBreakdown {
  final int tickets;
  final int transit;

  const _DayCostBreakdown({
    required this.tickets,
    required this.transit,
  });

  int get total => tickets + transit;
}

class _ResultModeMeta {
  final FuntaTransportKey key;
  final String shortLabel;
  final String heroPillLabel;
  final String estTravelLabel;
  final String costSubtitle;
  final String costTileLabel;
  final IconData icon;
  final bool useParkingMonogram;

  const _ResultModeMeta({
    required this.key,
    required this.shortLabel,
    required this.heroPillLabel,
    required this.estTravelLabel,
    required this.costSubtitle,
    required this.costTileLabel,
    required this.icon,
    this.useParkingMonogram = false,
  });
}

const Map<FuntaTransportKey, _ResultModeMeta> _kResultModeMeta = {
  FuntaTransportKey.driving: _ResultModeMeta(
    key: FuntaTransportKey.driving,
    shortLabel: 'Driving',
    heroPillLabel: 'Driving Circular Loops',
    estTravelLabel: 'Est. Drive',
    costSubtitle: 'Entry tickets + est. parking',
    costTileLabel: 'Parking',
    icon: Icons.directions_car_rounded,
    useParkingMonogram: true,
  ),
  FuntaTransportKey.cycling: _ResultModeMeta(
    key: FuntaTransportKey.cycling,
    shortLabel: 'Cycling',
    heroPillLabel: 'Cycling Circular Loops',
    estTravelLabel: 'Est. Ride',
    costSubtitle: 'Entry tickets · Rp 0 cycling',
    costTileLabel: 'Cycling',
    icon: Icons.directions_bike_rounded,
  ),
  FuntaTransportKey.walking: _ResultModeMeta(
    key: FuntaTransportKey.walking,
    shortLabel: 'Walking',
    heroPillLabel: 'Walking Circular Loops',
    estTravelLabel: 'Est. Walk',
    costSubtitle: 'Entry tickets · Rp 0 walking',
    costTileLabel: 'Walking',
    icon: Icons.directions_walk_rounded,
  ),
  FuntaTransportKey.transit: _ResultModeMeta(
    key: FuntaTransportKey.transit,
    shortLabel: 'Transit',
    heroPillLabel: 'Transit Circular Loops',
    estTravelLabel: 'Est. Transit',
    costSubtitle: 'Entry tickets + public transit',
    costTileLabel: 'Transit',
    icon: Icons.directions_transit_rounded,
  ),
};

_ResultModeMeta _resolveResultModeMeta(String rawTransport) =>
    _kResultModeMeta[resolveMultiDayTransportKey(rawTransport)]!;

class MultiDayItineraryResultScreen extends StatefulWidget {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan>? dayPlans;
  final VoidCallback? onBack;
  final VoidCallback? onEditTrip;

  const MultiDayItineraryResultScreen({
    super.key,
    required this.draft,
    this.dayPlans,
    this.onBack,
    this.onEditTrip,
  });

  @override
  State<MultiDayItineraryResultScreen> createState() =>
      _MultiDayItineraryResultScreenState();
}

class _MultiDayItineraryResultScreenState
    extends State<MultiDayItineraryResultScreen> {
  late MultiDayTripDraft _draft;
  late List<ActiveTripDayPlan> _dayPlans;
  int _activeDayIdx = 0;
  bool _isSaved = false;
  final Map<int, Map<String, dynamic>> _computedByDay = {};

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    _dayPlans = List<ActiveTripDayPlan>.from(
      (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
          ? widget.dayPlans!
          : kMultiDayCuratedFallbackPlans,
    );
    _hydrateComputedDays();
  }

  bool get _hasCustomEnd => (_draft.endLocation ?? '').trim().isNotEmpty;

  String get _endShort =>
      _hasCustomEnd ? _draft.endLocation!.trim() : _draft.hotel;

  bool _isCustomEndDay(int? dayIdx) =>
      _hasCustomEnd &&
      _dayPlans.isNotEmpty &&
      dayIdx != null &&
      dayIdx == _dayPlans.length - 1;

  Future<void> _hydrateComputedDays() async {
    final origin = SmartLoopService.resolveOriginCoords(
      _draft.hotel,
      _draft.city,
    );
    final endCoord = _hasCustomEnd
        ? SmartLoopService.resolveEndpointCoords(
            endLocation: _draft.endLocation,
            hotel: _draft.hotel,
            city: _draft.city,
          )
        : origin;
    final hotelName = _draft.hotel.split(',').first.trim();
    final endName = _hasCustomEnd
        ? _draft.endLocation!.split(',').first.trim()
        : hotelName;
    final travelMode = SmartLoopService.normalizeTravelMode(_draft.transport);
    final updated = <int, Map<String, dynamic>>{};
    final updatedPlans = List<ActiveTripDayPlan>.from(_dayPlans);

    await Future.wait([
      for (int i = 0; i < _dayPlans.length; i++)
        () async {
          final dp = _dayPlans[i];
          if (dp.stops.isEmpty) return;
          final isCustomLast = _isCustomEndDay(i);
          final destCoord = isCustomLast ? endCoord : origin;
          final destName = isCustomLast ? endName : hotelName;
          try {
            final res = await FuntaApiRepository.instance.computeRoute(
              origin: {
                'name': hotelName,
                'latitude': origin.lat,
                'longitude': origin.lng,
              },
              destination: {
                'name': destName,
                'latitude': destCoord.lat,
                'longitude': destCoord.lng,
              },
              waypoints: dp.stops.map((s) {
                final c = SmartLoopService.resolveStopCoords(
                  s.id,
                  area: s.area,
                  city: _draft.city,
                );
                return {
                  'id': s.id,
                  'name': s.name,
                  'latitude': c.lat,
                  'longitude': c.lng,
                  'hours': s.hours,
                  'duration_min': s.durationMin,
                };
              }).toList(),
              travelMode: travelMode,
              optimizeWaypointOrder: false,
              departureTime: _draft.departureTime,
              tripWeekday: _draft.checkin.add(Duration(days: i)).weekday,
              pace: _draft.pace,
              city: _inferredCity,
            );
            updated[i] = res;
            final distKm = (res['distance_km'] as num?)?.toDouble();
            final sec = (res['duration_seconds'] as num?)?.toInt();
            updatedPlans[i] = ActiveTripDayPlan(
              day: dp.day,
              theme: dp.theme,
              distKm: distKm != null
                  ? double.parse(distKm.toStringAsFixed(1))
                  : dp.distKm,
              transitMin: (sec != null && sec > 0)
                  ? (sec / 60).round()
                  : dp.transitMin,
              stops: dp.stops,
            );
          } catch (_) {
            // Keep existing day plan numbers if API call fails.
          }
        }(),
    ]);
    if (!mounted) return;
    setState(() {
      _computedByDay
        ..clear()
        ..addAll(updated);
      _dayPlans = updatedPlans;
    });
  }

  String get _inferredCity {
    final first = _draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: _draft.hotel,
      tripName: _draft.tripName,
      stopIds: _dayPlans.expand((p) => p.stops.map((s) => s.id)).toList(),
    );
  }

  MultiDayTransitGuide _transitGuideForLeg({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) {
    return resolveMultiDayTransitGuide(
      toId: toId,
      fromId: fromId,
      fromName: fromName,
      toName: toName,
      hotel: _draft.hotel,
      city: _inferredCity,
      isCustomTrip: true,
    );
  }

  MultiDayLegGuide _nonTransitGuideForLeg({
    required FuntaTransportKey modeKey,
    required String toId,
    required String toName,
    required int legMin,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    final isReturn = toId == 'return' || toId == 'hotel';
    final lookupKey = isReturn ? 'return' : toId;

    if (modeKey == FuntaTransportKey.driving) {
      if (isJakarta && kMultiDayDrivingLegGuides.containsKey(lookupKey)) {
        return kMultiDayDrivingLegGuides[lookupKey]!;
      }
      final fee = resolveMultiDayParkingFeeIdr(
        toId,
        city: city,
        travelMode: _draft.transport,
      );
      return MultiDayLegGuide(
        headline: isReturn ? 'Main City Boulevard' : 'Direct Arterial Route',
        detail: isReturn
            ? 'Hotel Basement Parking'
            : '${toName.split('(').first.trim()} Parking Lot',
        costBadge: isReturn
            ? 'Included'
            : MultiDayFormatters.formatRupiah(fee),
        costIdr: fee,
      );
    }

    if (modeKey == FuntaTransportKey.cycling) {
      if (isJakarta && kMultiDayCyclingLegGuides.containsKey(lookupKey)) {
        return kMultiDayCyclingLegGuides[lookupKey]!;
      }
      return MultiDayLegGuide(
        headline: '$city Bike-Friendly Corridor',
        detail: isReturn
            ? 'Return to hotel lobby bike storage'
            : 'Bike rack parking near entrance',
        costBadge: 'Free',
        costIdr: 0,
      );
    }

    if (isJakarta && kMultiDayWalkingLegGuides.containsKey(lookupKey)) {
      return kMultiDayWalkingLegGuides[lookupKey]!;
    }
    final roundedSteps = ((legMin * 95 / 50).round() * 50).clamp(200, 99000);
    final estSteps = MultiDayFormatters.formatWithCommas(roundedSteps);
    return MultiDayLegGuide(
      headline: '$city Shaded Walkway',
      detail: isReturn
          ? '~$estSteps steps · Return to hotel lobby'
          : '~$estSteps steps · Pedestrian crossings',
      costBadge: 'Free',
      costIdr: 0,
    );
  }

  int _legMinutesForStop({
    required FuntaTransportKey modeKey,
    required String toId,
    required int index,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    final key = (toId == 'return' || toId == 'hotel') ? 'return' : toId;
    if (isJakarta) {
      if (modeKey == FuntaTransportKey.driving) {
        final g = kMultiDayDrivingLegGuides[key];
        if (g?.legMin != null) return g!.legMin!;
      } else if (modeKey == FuntaTransportKey.cycling) {
        final g = kMultiDayCyclingLegGuides[key];
        if (g?.legMin != null) return g!.legMin!;
      } else if (modeKey == FuntaTransportKey.walking) {
        final g = kMultiDayWalkingLegGuides[key];
        if (g?.legMin != null) return g!.legMin!;
      }
    }
    if (modeKey == FuntaTransportKey.driving) return 9 + (index % 2) * 4;
    if (modeKey == FuntaTransportKey.cycling) return 14 + (index % 2) * 6;
    if (modeKey == FuntaTransportKey.walking) return 25 + (index % 2) * 13;
    return 10 + (index % 2) * 5;
  }

  _DayCostBreakdown _calcDayCost(ActiveTripDayPlan dp) {
    final city = _inferredCity;
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    int tickets = 0;
    int transit = 0;
    for (int i = 0; i < dp.stops.length; i++) {
      final stop = dp.stops[i];
      final det = kMultiDayStopDetails[stop.id];
      tickets += det != null
          ? MultiDayFormatters.parseRupiah(det.fee)
          : SmartLoopService.ticketPriceIdrForStop(stop.id);
      if (modeMeta.key == FuntaTransportKey.transit) {
        final prev = i == 0 ? null : dp.stops[i - 1];
        final guide = _transitGuideForLeg(
          fromId: prev?.id ?? 'hotel',
          toId: stop.id,
          fromName: prev?.name ?? _draft.hotel,
          toName: stop.name,
        );
        transit += MultiDayFormatters.parseRupiah(guide.price);
      } else if (modeMeta.key == FuntaTransportKey.driving) {
        transit += resolveMultiDayParkingFeeIdr(
          stop.id,
          city: city,
          travelMode: _draft.transport,
        );
      }
    }
    if (modeMeta.key == FuntaTransportKey.transit && dp.stops.isNotEmpty) {
      final last = dp.stops.last;
      final returnGuide = _transitGuideForLeg(
        fromId: last.id,
        toId: 'return',
        fromName: last.name,
        toName: _draft.hotel,
      );
      transit += MultiDayFormatters.parseRupiah(returnGuide.price);
    }
    return _DayCostBreakdown(tickets: tickets, transit: transit);
  }

  SmartDaySchedule _computeDaySchedule(
    ActiveTripDayPlan dp, {
    int? dayIdx,
  }) {
    final city = _inferredCity;
    final origin = SmartLoopService.resolveOriginCoords(_draft.hotel, city);
    final modeKey = resolveMultiDayTransportKey(_draft.transport);
    final requestedDep =
        MultiDayFormatters.parseTimeMinutes(_draft.departureTime);

    List<int>? legOverrides;
    final computed = dayIdx != null ? _computedByDay[dayIdx] : null;
    final rawLegs = computed?['legs'];
    if (rawLegs is List && rawLegs.length > dp.stops.length) {
      legOverrides = [
        for (final leg in rawLegs)
          if (leg is Map<String, dynamic>)
            (((leg['duration_seconds'] as num?)?.toInt() ?? 600) / 60)
                .round()
                .clamp(3, 240),
      ];
    } else {
      legOverrides = [
        for (int i = 0; i < dp.stops.length; i++)
          _legMinutesForStop(
            modeKey: modeKey,
            toId: dp.stops[i].id,
            index: i,
          ),
        _legMinutesForStop(
          modeKey: modeKey,
          toId: 'return',
          index: dp.stops.length,
        ),
      ];
    }

    final isCustomLast = _isCustomEndDay(dayIdx);
    final endOrigin = isCustomLast
        ? SmartLoopService.resolveEndpointCoords(
            endLocation: _draft.endLocation,
            hotel: _draft.hotel,
            city: city,
          )
        : origin;

    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      endOrigin: endOrigin,
      orderedStops: dp.stops
          .map(
            (s) => (
              id: s.id,
              name: s.name,
              coord: SmartLoopService.resolveStopCoords(
                s.id,
                area: s.area,
                city: city,
              ),
              hours: s.hours,
              durationMin: s.durationMin,
            ),
          )
          .toList(),
      travelMode: _draft.transport,
      departureMin: requestedDep,
      legMinsOverride: legOverrides,
      tripWeekday: _draft.checkin
          .add(Duration(days: dayIdx ?? (dp.day - 1).clamp(0, 30)))
          .weekday,
    );
  }

  void _openActiveTrip() {
    final activeIdx = _activeDayIdx.clamp(0, _dayPlans.length - 1);
    final firstSched = _dayPlans.isNotEmpty
        ? _computeDaySchedule(_dayPlans[activeIdx], dayIdx: activeIdx)
        : null;
    final effectiveDepart =
        firstSched?.effectiveDepartureTime ?? _draft.departureTime;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActiveMultiDayTripScreen(
          tripName: _draft.tripName,
          hotel: _draft.hotel,
          transport: _draft.transport,
          departureTime: effectiveDepart,
          dayPlans: _dayPlans,
          isCustomTrip: true,
          startDate: _draft.checkin,
        ),
      ),
    );
  }

  void _applyEditedTrip(EditMultiDayTripResult result) {
    setState(() {
      _draft = result.draft;
      _dayPlans = List<ActiveTripDayPlan>.from(result.dayPlans);
      if (_dayPlans.isNotEmpty) {
        _activeDayIdx = _activeDayIdx.clamp(0, _dayPlans.length - 1);
      } else {
        _activeDayIdx = 0;
      }
      _isSaved = false;
    });
    _hydrateComputedDays();
  }

  void _openMapView() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiDayMapViewScreen(
          draft: _draft,
          dayPlans: _dayPlans,
          onTripUpdated: _applyEditedTrip,
        ),
      ),
    );
  }

  void _handleSaveTrip() {
    final firstSched = _dayPlans.isNotEmpty
        ? _computeDaySchedule(_dayPlans.first, dayIdx: 0)
        : null;
    final effectiveDepart =
        firstSched?.effectiveDepartureTime ?? _draft.departureTime;
    final returnTimeStr = firstSched?.returnTime ?? '19:30';
    final stopsCount =
        _dayPlans.fold<int>(0, (sum, dp) => sum + dp.stops.length);
    final totalDistKm =
        _dayPlans.fold<double>(0.0, (sum, dp) => sum + dp.distKm);
    final grandTotal = _dayPlans.fold<int>(
      0,
      (sum, p) => sum + _calcDayCost(p).total,
    );
    final costLabel = grandTotal <= 0
        ? 'Free'
        : (grandTotal >= 1000
            ? 'Rp ${(grandTotal / 1000).round()}K'
            : MultiDayFormatters.formatRupiah(grandTotal));
    final firstNonEmptyStop = _dayPlans
        .expand((dp) => dp.stops)
        .cast<ActiveTripStop?>()
        .firstWhere((s) => s != null && s.imageAsset.isNotEmpty,
            orElse: () => null);
    final heroImg = firstNonEmptyStop?.imageAsset ??
        'assets/images/dest_scbd_ashta_jakarta.jpg';

    ActiveTripProgressService.instance.saveTrip(
      SavedTripSnapshot(
        id: 'multi-custom-${_draft.tripName.toLowerCase()}-${_draft.days}-${_inferredCity.toLowerCase()}',
        tripName: _draft.tripName,
        destination: _draft.city,
        hotel: _draft.hotel,
        transport: _draft.transport,
        departureTime: effectiveDepart,
        returnTime: returnTimeStr,
        isMulti: true,
        totalDays: _draft.days,
        isCustom: true,
        stopsCount: stopsCount,
        distanceLabel: '${totalDistKm.toStringAsFixed(1)} km',
        costLabel: costLabel,
        imageAsset: heroImg,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        estimatedCostIdr: grandTotal,
        multiDraft: _draft,
        dayPlans: List<ActiveTripDayPlan>.unmodifiable(_dayPlans),
      ),
    );
    ActiveTripProgressService.instance.syncItinerary({
      'trip_name': _draft.tripName,
      'city': _draft.city,
      'hotel': _draft.hotel,
      'transport': _draft.transport,
      'departure_time': effectiveDepart,
      'distance_km': double.parse(totalDistKm.toStringAsFixed(1)),
      'estimated_cost_idr': grandTotal,
      'days': _dayPlans
          .map(
            (dp) => {
              'day': dp.day,
              'theme': dp.theme,
              'distance_km': dp.distKm,
              'transit_min': dp.transitMin,
              'stops': dp.stops
                  .map((s) => {
                        'id': s.id,
                        'name': s.name,
                        'area': s.area,
                        'duration_min': s.durationMin,
                        'hours': s.hours,
                        'image_asset': s.imageAsset,
                      })
                  .toList(),
            },
          )
          .toList(),
    });
    setState(() {
      _isSaved = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${_draft.tripName}" saved to your trips.'),
      ),
    );
  }

  Future<void> _handleEditTrip() async {
    if (widget.onEditTrip != null) {
      widget.onEditTrip!();
      return;
    }
    final result = await Navigator.of(context).push<EditMultiDayTripResult>(
      MaterialPageRoute(
        builder: (_) => EditMultiDayTripScreen(
          draft: _draft,
          dayPlans: _dayPlans,
        ),
      ),
    );
    if (result == null || !mounted) return;
    _applyEditedTrip(result);
  }

  void _openStopDetailModal(ActiveTripStop stop, String timeRange) {
    MultiDayStopDetailSheet.show(
      context: context,
      stop: stop,
      timeRange: timeRange,
      inferredCity: _inferredCity,
      onEditTrip: _handleEditTrip,
    );
  }

  @override
  Widget build(BuildContext context) {
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    final dp = _dayPlans[_activeDayIdx.clamp(0, _dayPlans.length - 1)];
    final totalStops = _dayPlans.fold<int>(0, (sum, p) => sum + p.stops.length);
    final totalDist = _dayPlans.fold<double>(0, (sum, p) => sum + p.distKm);
    final apiTotalTransit =
        _dayPlans.fold<int>(0, (sum, p) => sum + p.transitMin);
    final totalTransit = _computedByDay.isNotEmpty
        ? apiTotalTransit
        : switch (modeMeta.key) {
            FuntaTransportKey.driving =>
              (apiTotalTransit * 0.85).round().clamp(30, 9999),
            FuntaTransportKey.cycling =>
              (apiTotalTransit * 1.35).round().clamp(45, 9999),
            FuntaTransportKey.walking =>
              (apiTotalTransit * 2.5).round().clamp(60, 9999),
            FuntaTransportKey.transit => apiTotalTransit,
          };
    final dayCost = _calcDayCost(dp);
    final grandTotal = _dayPlans.fold<int>(
      0,
      (sum, p) => sum + _calcDayCost(p).total,
    );
    final transportBadge = modeMeta.shortLabel;

    // Compute opening-hours-aware timeline arrival/departure windows
    final dayIdx = _activeDayIdx.clamp(0, _dayPlans.length - 1);
    final daySchedule = _computeDaySchedule(dp, dayIdx: dayIdx);
    final legMins = <int>[
      for (int i = 0; i < dp.stops.length; i++)
        i < daySchedule.stops.length
            ? daySchedule.stops[i].legMin
            : _legMinutesForStop(
                modeKey: modeMeta.key,
                toId: dp.stops[i].id,
                index: i,
              ),
      daySchedule.returnLegMin,
    ];
    final stopWindows = <String>[
      for (int i = 0; i < dp.stops.length; i++)
        i < daySchedule.stops.length
            ? daySchedule.stops[i].timeRange
            : '${_draft.departureTime} – ${MultiDayFormatters.formatTimeHHmm(MultiDayFormatters.parseTimeMinutes(_draft.departureTime) + dp.stops[i].durationMin)}',
    ];
    final returnTimeStr = daySchedule.returnTime;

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
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Column(
                              children: [
                                const Text(
                                  'Your Custom Trip',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.3,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                Text(
                                  '${_draft.tripName} · ${_dayPlans.length} Day${_dayPlans.length == 1 ? '' : 's'} · $transportBadge',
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
                            onPressed: () => Navigator.of(context)
                                .popUntil((route) => route.isFirst),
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

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 156),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroCard(
                        transportBadge: transportBadge,
                        totalStops: totalStops,
                        totalDist: totalDist,
                        totalTransit: totalTransit,
                      ),
                      const SizedBox(height: 16),
                      _buildCostSummaryCard(
                        dayPlan: dp,
                        dayCost: dayCost,
                        grandTotal: grandTotal,
                      ),
                      const SizedBox(height: 20),
                      _buildDayTabsSection(
                        dayPlan: dp,
                        dayIdx: dayIdx,
                        returnTimeStr: returnTimeStr,
                      ),
                      if (_computedByDay[dayIdx] != null ||
                          daySchedule.adjustmentNotes.isNotEmpty ||
                          daySchedule.warnings.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildDaySmartLoopInsightsCard(
                          _computedByDay[dayIdx] ?? const {},
                          daySchedule: daySchedule,
                        ),
                      ],
                      const SizedBox(height: 20),
                      _buildTimelineSection(
                        dayPlan: dp,
                        dayIdx: dayIdx,
                        legMins: legMins,
                        stopWindows: stopWindows,
                        returnTimeStr: returnTimeStr,
                        daySchedule: daySchedule,
                      ),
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
            child: _buildBottomBar(dp),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySmartLoopInsightsCard(
    Map<String, dynamic> data, {
    required SmartDaySchedule daySchedule,
  }) {
    final legs = data['legs'];
    String? transitHint;
    if (legs is List) {
      for (final leg in legs) {
        if (leg is Map<String, dynamic> && leg['transit_hint'] is String) {
          transitHint = leg['transit_hint'] as String;
          break;
        }
      }
    }
    final note = transitHint ?? (data['traffic_note'] as String?);
    final lunch = data['lunch_break_note'] as String?;
    final paceWarn = data['pace_warning'] as String?;
    final closed = data['closed_day_warnings'] is List
        ? (data['closed_day_warnings'] as List).whereType<String>().toList()
        : const <String>[];
    final adjustments = daySchedule.adjustmentNotes.isNotEmpty
        ? daySchedule.adjustmentNotes
        : (data['schedule_adjustments'] is List
            ? (data['schedule_adjustments'] as List).whereType<String>().toList()
            : const <String>[]);
    final hours = daySchedule.warnings.isNotEmpty
        ? daySchedule.warnings
        : (data['opening_hour_warnings'] is List
            ? (data['opening_hour_warnings'] as List)
                .whereType<String>()
                .toList()
            : const <String>[]);
    final warnings = [...closed, ...hours];
    if (note == null &&
        lunch == null &&
        paceWarn == null &&
        adjustments.isEmpty &&
        warnings.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(
              note,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: FuntaColors.primary,
              ),
            ),
          ],
          for (final adj in adjustments) ...[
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
          if (lunch != null) ...[
            const SizedBox(height: 4),
            Text(
              lunch,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
          if (paceWarn != null) ...[
            const SizedBox(height: 4),
            Text(
              paceWarn,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB45309),
              ),
            ),
          ],
          for (final w in warnings) ...[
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
    );
  }

  Widget _buildHeroCard({
    required String transportBadge,
    required int totalStops,
    required double totalDist,
    required int totalTransit,
  }) {
    final modeMeta = _resolveResultModeMeta(_draft.transport);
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
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        modeMeta.icon,
                        size: 14,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          modeMeta.heroPillLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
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
                  _hasCustomEnd
                      ? 'Start ${_draft.hotel} · End Day ${_dayPlans.length} at $_endShort'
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
                child: _heroStatTile('$totalStops Stops', 'Total Route'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(
                  '${totalDist.toStringAsFixed(1)} km',
                  'Loop Distance',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroStatTile(
                  MultiDayFormatters.formatDurationHourMin(totalTransit),
                  modeMeta.estTravelLabel,
                ),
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

  Widget _buildCostSummaryCard({
    required ActiveTripDayPlan dayPlan,
    required _DayCostBreakdown dayCost,
    required int grandTotal,
  }) {
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    final subtitle = modeMeta.costSubtitle;
    final transportTileLabel = modeMeta.costTileLabel;
    final transportTileIcon = modeMeta.useParkingMonogram
        ? Icons.local_parking_rounded
        : modeMeta.icon;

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
                    MultiDayFormatters.formatRupiah(dayCost.total),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  Text(
                    'DAY ${dayPlan.day} EST.',
                    style: const TextStyle(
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
                  amount: MultiDayFormatters.formatRupiah(dayCost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _costMiniTile(
                  icon: transportTileIcon,
                  label: transportTileLabel,
                  amount: MultiDayFormatters.formatRupiah(dayCost.transit),
                  useParkingMonogram: modeMeta.useParkingMonogram,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                  'Total (${_dayPlans.length} Day${_dayPlans.length == 1 ? '' : 's'} Estimate)',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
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

  Widget _costMiniTile({
    required IconData icon,
    required String label,
    required String amount,
    bool useParkingMonogram = false,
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
                if (useParkingMonogram)
                  const MultiDayParkingMonogram(
                    size: 13,
                    color: FuntaColors.primary,
                  )
                else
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTabsSection({
    required ActiveTripDayPlan dayPlan,
    required int dayIdx,
    required String returnTimeStr,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daily Custom Loops',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Text(
              '${_dayPlans.length} Day${_dayPlans.length == 1 ? '' : 's'} · Custom Order',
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
              for (int idx = 0; idx < _dayPlans.length; idx++) ...[
                if (idx > 0) const SizedBox(width: 6),
                Expanded(
                  child: Material(
                    color: idx == _activeDayIdx
                        ? FuntaColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: () => setState(() => _activeDayIdx = idx),
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Day ${_dayPlans[idx].day}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: idx == _activeDayIdx
                                ? FuntaColors.onPrimary
                                : FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
            children: [
              const Icon(
                Icons.route_rounded,
                size: 16,
                color: FuntaColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Day ${dayPlan.day} · ${dayPlan.theme}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _isCustomEndDay(dayIdx)
                    ? 'Arrive $returnTimeStr'
                    : 'Return $returnTimeStr',
                style: const TextStyle(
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

  Widget _buildTimelineSection({
    required ActiveTripDayPlan dayPlan,
    required int dayIdx,
    required List<int> legMins,
    required List<String> stopWindows,
    required String returnTimeStr,
    required SmartDaySchedule daySchedule,
  }) {
    final stops = dayPlan.stops;
    final effectiveDepartStr = daySchedule.effectiveDepartureTime;
    final isCustomEnd = _isCustomEndDay(dayIdx);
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
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 6,
                    height: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: FuntaColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Circular Flow',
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
        ),
        const SizedBox(height: 12),

        // Start Anchor Card
        _buildAnchorCard(
          isStart: true,
          badgeText: daySchedule.wasDepartureAdjusted
              ? 'START · $effectiveDepartStr (from ${_draft.departureTime})'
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

        // Stops & Connectors
        for (int i = 0; i < stops.length; i++) ...[
          const SizedBox(height: 10),
          _buildTransitConnector(
            labelText: i == 0 ? 'Stay → Stop 1' : 'Stop $i → Stop ${i + 1}',
            timeText: '${legMins[i]} min',
            legMin: legMins[i],
            toId: stops[i].id,
            toName: stops[i].name,
            guide: _transitGuideForLeg(
              fromId: i == 0 ? 'hotel' : stops[i - 1].id,
              toId: stops[i].id,
              fromName: i == 0 ? _draft.hotel : stops[i - 1].name,
              toName: stops[i].name,
            ),
          ),
          if (i < daySchedule.stops.length &&
              daySchedule.stops[i].adjustmentNote != null) ...[
            const SizedBox(height: 8),
            _buildScheduleBufferNote(
              daySchedule.stops[i].adjustmentNote!,
              isWarning: daySchedule.stops[i].arrivedClosed,
            ),
          ],
          const SizedBox(height: 10),
          _buildStopCard(
            index: i,
            stop: stops[i],
            timeRange: stopWindows[i],
            scheduledStop:
                i < daySchedule.stops.length ? daySchedule.stops[i] : null,
          ),
          if (daySchedule.lunchAfterStopIndex == i &&
              daySchedule.lunchStartMin != null) ...[
            const SizedBox(height: 10),
            _buildLunchBreakTimelineCard(daySchedule),
          ],
        ],

        // Return Connector & Anchor
        const SizedBox(height: 10),
        _buildTransitConnector(
          labelText: isCustomEnd
              ? 'Stop ${stops.length} → Finish'
              : 'Stop ${stops.length} → Return',
          timeText:
              '${legMins.length > stops.length ? legMins.last : 15} min',
          legMin: legMins.length > stops.length ? legMins.last : 15,
          toId: 'return',
          toName: isCustomEnd ? _endShort : _draft.hotel,
          guide: _transitGuideForLeg(
            fromId: stops.isNotEmpty ? stops.last.id : 'return',
            toId: 'return',
            fromName: stops.isNotEmpty ? stops.last.name : 'Last Stop',
            toName: isCustomEnd ? _endShort : _draft.hotel,
          ),
        ),
        const SizedBox(height: 10),
        _buildAnchorCard(
          isStart: false,
          badgeText: 'FINISH · $returnTimeStr',
          title: isCustomEnd
              ? 'Arrive at $_endShort'
              : 'Back at ${_draft.hotel}',
          trailingWidget: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              isCustomEnd ? 'Point-to-Point' : 'Circular',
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
    required int legMin,
    required String toId,
    required String toName,
    required MultiDayTransitGuide guide,
  }) {
    final modeMeta = _resolveResultModeMeta(_draft.transport);
    final showPublic = modeMeta.key == FuntaTransportKey.transit;
    final isWalkUnderpass = showPublic &&
        guide.how != null &&
        guide.how!.trim().toLowerCase().startsWith('walk');
    final icon = isWalkUnderpass ? Icons.directions_walk_rounded : modeMeta.icon;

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
      final nonTransit = _nonTransitGuideForLeg(
        modeKey: modeMeta.key,
        toId: toId,
        toName: toName,
        legMin: legMin,
      );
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
                    '$labelText · ${nonTransit.headline}',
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
                  nonTransit.costBadge,
                  nonTransit.costBadge == 'Included'
                      ? FuntaColors.primaryFixed.withValues(alpha: 0.8)
                      : FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
                  nonTransit.costBadge == 'Included'
                      ? FuntaColors.onPrimaryFixedVariant
                      : FuntaColors.onTertiaryFixed,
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
              nonTransit.detail,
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
        ),
      ),
    );
  }

  Widget _buildLunchBreakTimelineCard(SmartDaySchedule schedule) {
    final startMin = schedule.lunchStartMin ?? (12 * 60);
    final endMin = startMin + schedule.lunchDurationMin;
    final window =
        '${MultiDayFormatters.formatTimeHHmm(startMin)} – ${MultiDayFormatters.formatTimeHHmm(endMin)}';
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
    required ActiveTripStop stop,
    required String timeRange,
    SmartScheduledStop? scheduledStop,
  }) {
    final cityLabel = _inferredCity;
    final dynamicFee = SmartLoopService.formattedTicketFeeForStop(stop.id);
    final det = kMultiDayStopDetails[stop.id] ??
        MultiDayStopDetailMeta(
          area: stop.area,
          fee: dynamicFee,
          ticketNote: 'Standard entry.',
          desc: 'Selected stop on your $cityLabel trip.',
          tip: 'Custom selected stop',
          highlights: const [],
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
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _miniBadge(
                                  MultiDayFormatters.formatDurationHourMin(
                                    displayDur,
                                  ),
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
                          MultiDayStopThumb(
                            imageAsset: stop.imageAsset,
                            size: 80,
                            borderRadius: 16,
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

  Widget _buildBottomBar(ActiveTripDayPlan dayPlan) {
    return Container(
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
                          '${dayPlan.stops.length} stops · ${dayPlan.distKm.toStringAsFixed(1)} km · ${_draft.transport}',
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
                        _isSaved ? 'Saved' : 'Ready to go',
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
                            onPressed: _openActiveTrip,
                            style: FilledButton.styleFrom(
                              backgroundColor: FuntaColors.primaryContainer,
                              foregroundColor: FuntaColors.onPrimaryContainer,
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

}
