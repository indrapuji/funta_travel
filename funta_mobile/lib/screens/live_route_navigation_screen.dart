import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/multi_day_guide_catalog.dart';
import '../models/multi_day_models.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import '../utils/multi_day_formatters.dart';
import '../widgets/live_loop_map_card.dart';

class _NavRouteNode {
  final String id;
  final String label;
  final String name;
  final Offset coord;

  const _NavRouteNode({
    required this.id,
    required this.label,
    required this.name,
    required this.coord,
  });
}

class _NavRouteLeg {
  final int idx;
  final _NavRouteNode from;
  final _NavRouteNode to;
  final int mins;
  final bool isReturn;

  const _NavRouteLeg({
    required this.idx,
    required this.from,
    required this.to,
    required this.mins,
    required this.isReturn,
  });
}

const Offset _kNavHotelCoord = Offset(175, 205);

class _NavTransportMeta {
  final FuntaTransportKey key;
  final String headerLoopLabel;
  final String displayLabel;
  final String legsHeaderLabel;
  final IconData icon;
  final double timeMultiplier;

  const _NavTransportMeta({
    required this.key,
    required this.headerLoopLabel,
    required this.displayLabel,
    required this.legsHeaderLabel,
    required this.icon,
    required this.timeMultiplier,
  });
}

const Map<FuntaTransportKey, _NavTransportMeta> _kNavTransportMeta = {
  FuntaTransportKey.transit: _NavTransportMeta(
    key: FuntaTransportKey.transit,
    headerLoopLabel: 'Transit',
    displayLabel: 'Transit',
    legsHeaderLabel: 'Public Transportation',
    icon: Icons.near_me_outlined,
    timeMultiplier: 1.0,
  ),
  FuntaTransportKey.driving: _NavTransportMeta(
    key: FuntaTransportKey.driving,
    headerLoopLabel: 'Driving',
    displayLabel: 'Private Car / Driving',
    legsHeaderLabel: 'Private Car / Driving',
    icon: Icons.directions_car_rounded,
    timeMultiplier: 0.85,
  ),
  FuntaTransportKey.walking: _NavTransportMeta(
    key: FuntaTransportKey.walking,
    headerLoopLabel: 'Walking',
    displayLabel: 'Walking',
    legsHeaderLabel: 'Walking',
    icon: Icons.directions_walk_rounded,
    timeMultiplier: 2.2,
  ),
  FuntaTransportKey.cycling: _NavTransportMeta(
    key: FuntaTransportKey.cycling,
    headerLoopLabel: 'Cycling',
    displayLabel: 'Cycling',
    legsHeaderLabel: 'Cycling',
    icon: Icons.directions_bike_rounded,
    timeMultiplier: 1.35,
  ),
};

_NavTransportMeta _getNavTransportMeta(String mode) {
  return _kNavTransportMeta[resolveMultiDayTransportKey(mode)]!;
}

MultiDayTransitGuide _getNavLegGuide(
  _NavRouteLeg leg, {
  bool isCustomTrip = false,
  String? city,
  String? hotelName,
}) {
  final resolvedCity = city ??
      SmartLoopService.inferCityFromContext(
        hotel: hotelName,
        stopIds: [leg.from.id, leg.to.id],
      );
  return resolveMultiDayTransitGuide(
    toId: leg.isReturn ? 'return' : leg.to.id,
    fromId: leg.from.id,
    fromName: leg.from.name,
    toName: leg.isReturn ? (hotelName ?? leg.to.name) : leg.to.name,
    hotel: hotelName ?? leg.to.name,
    city: resolvedCity,
    isCustomTrip: isCustomTrip,
  );
}

String _getNavLegSummaryText(MultiDayTransitGuide guide) {
  final rides = guide.rides;
  if (rides != null && rides.length > 1) {
    final chain =
        rides.map((r) => r.line.replaceAll('TransJakarta ', 'TJ ')).join(' → ');
    return '${rides.length} rides · $chain';
  }
  return guide.how ?? '';
}


class LiveRouteNavigationScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final List<ActiveTripDayPlan>? dayPlans;
  final int initialDayIdx;
  final int initialLegIdx;
  final bool isCustomTrip;
  final VoidCallback? onBack;
  final void Function(int dayIdx, String stopId)? onCheckInStop;
  final void Function(int dayIdx, int legIdx)? onSelectionChanged;
  final VoidCallback? onFinishTrip;

  const LiveRouteNavigationScreen({
    super.key,
    this.tripName = 'Jakarta Adventure',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.dayPlans,
    this.initialDayIdx = 0,
    this.initialLegIdx = 0,
    this.isCustomTrip = false,
    this.onBack,
    this.onCheckInStop,
    this.onSelectionChanged,
    this.onFinishTrip,
  });

  @override
  State<LiveRouteNavigationScreen> createState() =>
      _LiveRouteNavigationScreenState();
}

class _LiveRouteNavigationScreenState extends State<LiveRouteNavigationScreen> {
  late int _activeDayIdx;
  late int _activeLegIdx;

  List<ActiveTripDayPlan> get _plans => (widget.dayPlans != null &&
          widget.dayPlans!.isNotEmpty)
      ? widget.dayPlans!
      : (widget.isCustomTrip
          ? kMultiDayCuratedFallbackPlans
          : kMultiDayClassicFallbackPlans);

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        tripName: widget.tripName,
        stopIds: _plans.expand((p) => p.stops.map((s) => s.id)).toList(),
      );

  String _navStopFee(String id) =>
      resolveMultiDayStopFee(id, isCustomTrip: widget.isCustomTrip);

  @override
  void initState() {
    super.initState();
    _activeDayIdx = widget.initialDayIdx.clamp(0, _plans.length - 1);
    _activeLegIdx = math.max(0, widget.initialLegIdx);
  }

  Offset _resolveNavCoord(ActiveTripStop stop) {
    final def = kMultiDayNavCoords[stop.id];
    if (def != null) return def;
    final mappedX = ((stop.mapCoord.dx / 360) * 320 + 18).clamp(36.0, 324.0);
    final mappedY = ((stop.mapCoord.dy / 460) * 260 + 26).clamp(36.0, 286.0);
    return Offset(mappedX, mappedY);
  }

  List<_NavRouteNode> _buildNodes(ActiveTripDayPlan plan) {
    final nodes = <_NavRouteNode>[
      _NavRouteNode(
        id: 'hotel',
        label: 'Start',
        name: widget.hotel,
        coord: _kNavHotelCoord,
      ),
    ];
    for (int i = 0; i < plan.stops.length; i++) {
      final stop = plan.stops[i];
      nodes.add(
        _NavRouteNode(
          id: stop.id,
          label: '${i + 1}',
          name: stop.name,
          coord: _resolveNavCoord(stop),
        ),
      );
    }
    nodes.add(
      _NavRouteNode(
        id: 'hotel',
        label: 'End',
        name: widget.hotel,
        coord: _kNavHotelCoord,
      ),
    );
    return nodes;
  }

  _NavTransportMeta get _transportMeta =>
      _getNavTransportMeta(widget.transport);

  List<_NavRouteLeg> _buildLegs(
    List<_NavRouteNode> nodes,
    _NavTransportMeta modeMeta,
  ) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    final isDefaultDay1Custom = isJakarta &&
        widget.isCustomTrip &&
        nodes.length == 6 &&
        nodes[1].id == 'monas' &&
        nodes[2].id == 'istiqlal' &&
        nodes[3].id == 'cathedral' &&
        nodes[4].id == 'grand-indo';
    final originGeo = SmartLoopService.resolveOriginCoords(widget.hotel, city);
    final speedKmh = SmartLoopService.speedKmhForMode(widget.transport);
    final legs = <_NavRouteLeg>[];
    for (int i = 0; i < nodes.length - 1; i++) {
      final from = nodes[i];
      final to = nodes[i + 1];
      final int mins;
      if (isDefaultDay1Custom) {
        mins = switch (modeMeta.key) {
          FuntaTransportKey.driving => const [7, 5, 4, 10, 5][i],
          FuntaTransportKey.transit => const [8, 6, 4, 12, 6][i],
          FuntaTransportKey.cycling => const [10, 8, 5, 16, 8][i],
          FuntaTransportKey.walking => const [18, 13, 9, 26, 13][i],
        };
      } else {
        final fromExact = from.id == 'hotel'
            ? originGeo
            : SmartLoopService.exactCoordForId(from.id);
        final toExact = to.id == 'hotel'
            ? originGeo
            : SmartLoopService.exactCoordForId(to.id);
        if (fromExact != null && toExact != null) {
          final km = FuntaLocationService.haversineDistanceKm(
                fromExact.lat,
                fromExact.lng,
                toExact.lat,
                toExact.lng,
              ) *
              1.28;
          mins = ((km / speedKmh) * 60).round().clamp(4, 180);
        } else {
          final dx = to.coord.dx - from.coord.dx;
          final dy = to.coord.dy - from.coord.dy;
          final km = math.max(1.2, math.sqrt(dx * dx + dy * dy) / 28);
          final baseMins = math.max(6, (km * 3.2).round());
          mins = math.max(4, (baseMins * modeMeta.timeMultiplier).round());
        }
      }
      legs.add(
        _NavRouteLeg(
          idx: i,
          from: from,
          to: to,
          mins: mins,
          isReturn: i == nodes.length - 2,
        ),
      );
    }
    return legs;
  }

  void _selectDay(int idx) {
    setState(() {
      _activeDayIdx = idx;
      _activeLegIdx = 0;
    });
    widget.onSelectionChanged?.call(_activeDayIdx, 0);
  }

  void _selectLeg(int idx) {
    setState(() => _activeLegIdx = idx);
    widget.onSelectionChanged?.call(_activeDayIdx, idx);
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final plan = _plans[_activeDayIdx.clamp(0, _plans.length - 1)];
    final modeMeta = _transportMeta;
    final nodes = _buildNodes(plan);
    final legs = _buildLegs(nodes, modeMeta);
    final safeLegIdx =
        legs.isNotEmpty ? _activeLegIdx.clamp(0, legs.length - 1) : 0;
    final currentLeg = legs.isNotEmpty ? legs[safeLegIdx] : null;
    final showPublic = modeMeta.key == FuntaTransportKey.transit;
    final currentGuide = currentLeg != null
        ? _getNavLegGuide(
            currentLeg,
            isCustomTrip: widget.isCustomTrip,
            city: _inferredCity,
            hotelName: widget.hotel,
          )
        : kMultiDayPublicTransitGuides['return']!;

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
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _handleBack,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 22,
                            color: FuntaColors.onSurface,
                          ),
                          tooltip: 'Back to Active Trip',
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'Live Route & Nav',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                '${widget.tripName} · ${modeMeta.headerLoopLabel}',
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
                            'GPS On',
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
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 110 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Segmented Day Pill Bar
                      _buildDayTabs(),
                      const SizedBox(height: 16),

                      // Interactive Circular Route Map
                      FuntaLiveLoopMapCard(
                        badgeLabel: 'Day ${plan.day} · ${plan.distKm} km',
                        hotel: widget.hotel,
                        transport: widget.transport,
                        stops: plan.stops
                            .asMap()
                            .entries
                            .map(
                              (entry) => FuntaLiveLoopMapStop(
                                id: entry.value.id,
                                label: '${entry.key + 1}',
                                name: entry.value.name,
                              ),
                            )
                            .toList(),
                        activeLegIdx: safeLegIdx,
                        onSelectLeg: _selectLeg,
                        outerPadding: true,
                      ),
                      const SizedBox(height: 16),

                      // Active Leg Turn-by-Turn Guidance Card
                      if (currentLeg != null)
                        _buildActiveLegCard(
                          leg: currentLeg,
                          legIndex: safeLegIdx,
                          totalLegs: legs.length,
                          showPublic: showPublic,
                          modeMeta: modeMeta,
                          guide: currentGuide,
                        ),
                      const SizedBox(height: 16),

                      // Circular Route Legs Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Circular Route Legs',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${legs.length} legs · ${modeMeta.legsHeaderLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  if (currentLeg != null) ...[
                                    const SizedBox(width: 4),
                                    Tooltip(
                                      message: 'Open in Google Maps',
                                      child: InkWell(
                                        onTap: () => launchGoogleMapsLeg(
                                          context,
                                          fromId: currentLeg.from.id,
                                          fromName: currentLeg.from.name,
                                          toId: currentLeg.to.id,
                                          toName: currentLeg.to.name,
                                          transport: widget.transport,
                                          city: _inferredCity,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: const Padding(
                                          padding: EdgeInsets.all(2),
                                          child: Icon(
                                            Icons.directions_rounded,
                                            size: 16,
                                            color: FuntaColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Leg List
                      for (int i = 0; i < legs.length; i++) ...[
                        _buildLegRow(
                          leg: legs[i],
                          isCurrent: i == safeLegIdx,
                          showPublic: showPublic,
                        ),
                        if (i != legs.length - 1) const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating Bottom Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 18 + bottomInset),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: _handleBack,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.35),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1C202033),
                              blurRadius: 24,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 18,
                              color: FuntaColors.onSurface,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Checklist',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: FuntaColors.primary.withValues(alpha: 0.32),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          if (currentLeg != null && currentLeg.isReturn) {
                            if (widget.onFinishTrip != null) {
                              widget.onFinishTrip!();
                            } else {
                              _handleBack();
                            }
                            return;
                          }
                          if (currentLeg != null &&
                              currentLeg.to.id != 'hotel') {
                            widget.onCheckInStop?.call(
                              _activeDayIdx,
                              currentLeg.to.id,
                            );
                          }
                          _handleBack();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FuntaColors.primaryContainer,
                          foregroundColor: FuntaColors.onPrimaryContainer,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                currentLeg?.isReturn == true
                                    ? 'Finish Route ·\nView Recap'
                                    : 'Arrived at Stop ${currentLeg?.to.label ?? '1'} ·\nCheck In',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 20,
                            ),
                          ],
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

  Widget _buildDayTabs() {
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
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDay(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: i == _activeDayIdx
                        ? FuntaColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: i == _activeDayIdx
                        ? const [
                            BoxShadow(
                              color: Color(0x18202033),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    'Day ${_plans[i].day}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: i == _activeDayIdx
                          ? FuntaColors.onPrimary
                          : FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            if (i != _plans.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveLegCard({
    required _NavRouteLeg leg,
    required int legIndex,
    required int totalLegs,
    required bool showPublic,
    required _NavTransportMeta modeMeta,
    required MultiDayTransitGuide guide,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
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
                    Text(
                      'Leg ${legIndex + 1} of $totalLegs',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                showPublic
                    ? '${guide.price} · ${leg.mins} min'
                    : '${leg.mins} min',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${leg.from.name} → ${leg.to.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onPrimary,
                    height: 1.3,
                  ),
                ),
              ),
              if (!leg.isReturn && leg.to.id != 'hotel') ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Entry: ${_navStopFee(leg.to.id)}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          if (showPublic && guide.rides != null && guide.rides!.length > 1) ...[
            Text(
              '${guide.rides!.length}-step transit · ${guide.transferNote ?? 'Transfer along route'}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                height: 1.38,
              ),
            ),
            const SizedBox(height: 8),
            for (int rIdx = 0; rIdx < guide.rides!.length; rIdx++) ...[
              if (rIdx > 0) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 24, top: 2, bottom: 2),
                  child: Row(
                    children: [
                      Icon(
                        Icons.sync_alt_rounded,
                        size: 13,
                        color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          guide.transferNote ?? 'Transfer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary.withValues(alpha: 0.9),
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
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FuntaColors.onPrimary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${rIdx + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.primary,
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
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimary,
                            ),
                          ),
                          Text(
                            guide.rides![rIdx].route,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color:
                                  FuntaColors.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: guide.rides![rIdx].fare == 'Included'
                            ? FuntaColors.surfaceContainerLowest
                                .withValues(alpha: 0.2)
                            : FuntaColors.tertiaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        guide.rides![rIdx].fare,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: guide.rides![rIdx].fare == 'Included'
                              ? FuntaColors.onPrimary
                              : FuntaColors.onTertiaryFixed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (rIdx < guide.rides!.length - 1) const SizedBox(height: 4),
            ],
          ] else
            Text(
              showPublic
                  ? (guide.how ?? '')
                  : (leg.isReturn
                      ? 'Final circular leg back to ${widget.hotel} (${leg.mins} min via ${modeMeta.displayLabel}).'
                      : 'Head toward ${leg.to.name} (${leg.mins} min via ${modeMeta.displayLabel}).'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                height: 1.38,
              ),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Material(
                color: const Color(0x4D0E006A),
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () =>
                      _selectLeg((legIndex - 1 + totalLegs) % totalLegs),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 16,
                          color: FuntaColors.onPrimary,
                        ),
                        SizedBox(width: 2),
                        Text(
                          'Prev Leg',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Material(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => _selectLeg((legIndex + 1) % totalLegs),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Next Leg',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: FuntaColors.primary,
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
    );
  }

  Widget _buildLegRow({
    required _NavRouteLeg leg,
    required bool isCurrent,
    required bool showPublic,
  }) {
    final guide = _getNavLegGuide(
      leg,
      isCustomTrip: widget.isCustomTrip,
      city: _inferredCity,
      hotelName: widget.hotel,
    );
    return Material(
      color: isCurrent
          ? FuntaColors.primaryFixed.withValues(alpha: 0.5)
          : FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _selectLeg(leg.idx),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCurrent
                  ? FuntaColors.primary.withValues(alpha: 0.4)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? FuntaColors.primary
                      : FuntaColors.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${leg.idx + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isCurrent
                        ? FuntaColors.onPrimary
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${leg.from.name} → ${leg.to.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      showPublic
                          ? _getNavLegSummaryText(guide)
                          : (leg.isReturn
                              ? 'Return circular leg'
                              : 'Stop ${leg.to.label}'),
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
              if (showPublic) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.tertiaryFixed.withValues(alpha: 0.8),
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
              ],
              Text(
                '${leg.mins}m',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
