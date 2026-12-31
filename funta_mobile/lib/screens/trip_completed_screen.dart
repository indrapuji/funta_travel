import 'package:material_ui/material_ui.dart';

import '../data/multi_day_guide_catalog.dart';
import '../models/multi_day_models.dart';
import '../services/active_multi_day_trip_service.dart';
import '../services/active_trip_progress_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/multi_day_formatters.dart';
import '../widgets/common/funta_sticky_header.dart';
import '../widgets/funta_smart_image.dart';
import '../widgets/itinerary_share_sheet.dart';
import '../widgets/multi_day/multi_day_shared_widgets.dart';
import '../widgets/stop_journal_sheet.dart';
import '../widgets/common/funta_card.dart';

class _CompletedTransportMeta {
  final FuntaTransportKey key;
  final String shortLabel;
  final String recapLabel;
  final String heroBadge;
  final String statLabel;
  final IconData statIcon;
  final bool useParkingMonogram;
  final List<String> highlights;

  const _CompletedTransportMeta({
    required this.key,
    required this.shortLabel,
    required this.recapLabel,
    required this.heroBadge,
    required this.statLabel,
    required this.statIcon,
    this.useParkingMonogram = false,
    required this.highlights,
  });
}

const Map<FuntaTransportKey, _CompletedTransportMeta> _kCompletedTransportMeta =
    {
  FuntaTransportKey.transit: _CompletedTransportMeta(
    key: FuntaTransportKey.transit,
    shortLabel: 'Transit',
    recapLabel: 'Transit Recap',
    heroBadge: 'Transit Loop Complete',
    statLabel: 'Transit Time Saved',
    statIcon: Icons.bolt_rounded,
    highlights: [
      'Zero Backtracking',
      'Great Timing',
      'Easy Transit',
      'Great Food Stops',
    ],
  ),
  FuntaTransportKey.driving: _CompletedTransportMeta(
    key: FuntaTransportKey.driving,
    shortLabel: 'Drive',
    recapLabel: 'Driving Recap',
    heroBadge: 'Drive Loop Complete',
    statLabel: 'Est. Parking Fees',
    statIcon: Icons.local_parking_rounded,
    useParkingMonogram: true,
    highlights: [
      'Zero Backtracking',
      'Great Timing',
      'Smooth Parking',
      'Great Food Stops',
    ],
  ),
  FuntaTransportKey.walking: _CompletedTransportMeta(
    key: FuntaTransportKey.walking,
    shortLabel: 'Walking',
    recapLabel: 'Walking Recap',
    heroBadge: 'Walking Loop Complete',
    statLabel: 'Steps Walked',
    statIcon: Icons.directions_walk_rounded,
    highlights: [
      'Zero Backtracking',
      'Great Timing',
      'Walkable Loop',
      'Great Food Stops',
    ],
  ),
  FuntaTransportKey.cycling: _CompletedTransportMeta(
    key: FuntaTransportKey.cycling,
    shortLabel: 'Cycling',
    recapLabel: 'Cycling Recap',
    heroBadge: 'Cycling Loop Complete',
    statLabel: 'Cycling Calories',
    statIcon: Icons.directions_bike_rounded,
    highlights: [
      'Zero Backtracking',
      'Great Timing',
      'Scenic Bike Lanes',
      'Great Food Stops',
    ],
  ),
};

class TripCompletedScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final List<ActiveTripDayPlan>? dayPlans;
  final Map<String, bool>? visitedMap;
  final bool isCustomTrip;
  final VoidCallback? onBack;
  final VoidCallback? onMyTrips;
  final VoidCallback? onPlanNextTrip;

  const TripCompletedScreen({
    super.key,
    this.tripName = 'Jakarta Adventure',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.dayPlans,
    this.visitedMap,
    this.isCustomTrip = false,
    this.onBack,
    this.onMyTrips,
    this.onPlanNextTrip,
  });

  @override
  State<TripCompletedScreen> createState() => _TripCompletedScreenState();
}

class _TripCompletedScreenState extends State<TripCompletedScreen> {
  int _rating = 5;
  final Set<String> _selectedHighlights = <String>{
    'Zero Backtracking',
    'Great Timing',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ActiveTripProgressService.instance.markMultiDayCompleted();
      }
    });
  }

  List<ActiveTripDayPlan> get _plans =>
      (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
          ? widget.dayPlans!
          : (widget.isCustomTrip
              ? kMultiDayCuratedFallbackPlans
              : kMultiDayClassicFallbackPlans);

  int get _totalStops => _plans.fold<int>(0, (acc, p) => acc + p.stops.length);

  int get _visitedStops {
    final map = widget.visitedMap;
    if (map == null || map.isEmpty) return _totalStops;
    int count = 0;
    for (int d = 0; d < _plans.length; d++) {
      for (final stop in _plans[d].stops) {
        if (map['$d-${stop.id}'] == true) count++;
      }
    }
    return count == 0 ? _totalStops : count;
  }

  double get _totalDistance =>
      _plans.fold<double>(0, (acc, p) => acc + p.distKm);

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleMyTrips() {
    if (widget.onMyTrips != null) {
      widget.onMyTrips!();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  _CompletedTransportMeta get _transportMeta =>
      _kCompletedTransportMeta[resolveMultiDayTransportKey(widget.transport)]!;

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        tripName: widget.tripName,
        stopIds: _plans.expand((p) => p.stops.map((s) => s.id)).toList(),
      );

  int _computeTotalParkingFeeIdr() {
    final city = _inferredCity;
    int total = 0;
    for (final plan in _plans) {
      for (final stop in plan.stops) {
        total += resolveMultiDayParkingFeeIdr(
          stop.id,
          city: city,
          travelMode: widget.transport,
        );
      }
    }
    return total;
  }

  String _highlightStatValue(_CompletedTransportMeta modeMeta) {
    final isDefaultJakarta3Day =
        _plans.length == 3 && (_totalDistance - 71.6).abs() < 0.2;
    return switch (modeMeta.key) {
      FuntaTransportKey.driving =>
        MultiDayFormatters.formatRupiah(_computeTotalParkingFeeIdr()),
      FuntaTransportKey.cycling => isDefaultJakarta3Day
          ? '1,420 kcal'
          : '${MultiDayFormatters.formatWithCommas((_totalDistance * 19.83).round())} kcal',
      FuntaTransportKey.walking => isDefaultJakarta3Day
          ? '28,400'
          : MultiDayFormatters.formatWithCommas(
              (_totalDistance * 396.65).round()),
      FuntaTransportKey.transit => isDefaultJakarta3Day
          ? '1h 52m'
          : MultiDayFormatters.formatDurationCompact(_plans.length * 37),
    };
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final modeMeta = _transportMeta;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              FuntaStickyHeader(
                title: 'Trip Completed',
                subtitle: '${widget.tripName} · ${modeMeta.recapLabel}',
                onBack: _handleBack,
                backTooltip: 'Back to Active Trip',
                actions: [
                  IconButton(
                    onPressed: () {
                      int totalTickets = 0;
                      int totalTransit = 0;
                      final shareDays = <ShareItineraryDay>[];
                      for (final p in _plans) {
                        final c = ActiveMultiDayTripService.calcPlanCost(
                          plan: p,
                          city: _inferredCity,
                          hotel: widget.hotel,
                          transport: widget.transport,
                          modeKey: modeMeta.key,
                          isCustomTrip: widget.isCustomTrip,
                        );
                        totalTickets += c.tickets;
                        totalTransit += c.transit;
                        shareDays.add(
                          ShareItineraryDay(
                            dayNumber: p.day,
                            theme: p.theme,
                            distLabel: '${p.distKm.toStringAsFixed(1)} km',
                            estimatedTicketsIdr: c.tickets,
                            estimatedTransportIdr: c.transit,
                            stops: [
                              for (final s in p.stops)
                                ShareItineraryStop(
                                  name: s.name,
                                  area: s.area,
                                  costLabel: resolveMultiDayStopFee(
                                    s.id,
                                    isCustomTrip: widget.isCustomTrip,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }
                      showItineraryShareSheet(
                        context,
                        tripName: widget.tripName,
                        hotel: widget.hotel,
                        transport: widget.transport,
                        isMulti: true,
                        totalDistanceLabel:
                            '${_totalDistance.toStringAsFixed(1)} km',
                        estimatedTicketsIdr: totalTickets,
                        estimatedTransportIdr: totalTransit,
                        days: shareDays,
                      );
                    },
                    icon: const Icon(
                      Icons.share_rounded,
                      size: 20,
                      color: FuntaColors.primary,
                    ),
                    tooltip: 'Bagikan Ringkasan Trip',
                    style: IconButton.styleFrom(
                      backgroundColor: FuntaColors.surfaceContainerLow,
                      minimumSize: const Size(40, 40),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: FuntaColors.onSurface,
                    ),
                    tooltip: 'Back to Home',
                    style: IconButton.styleFrom(
                      backgroundColor: FuntaColors.surfaceContainerLow,
                      minimumSize: const Size(40, 40),
                    ),
                  ),
                ],
              ),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 110 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Celebration Hero Card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: FuntaColors.primary,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: FuntaShadows.hero,
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: FuntaColors.tertiaryFixed,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x14202033),
                                    blurRadius: 20,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.emoji_events_rounded,
                                size: 30,
                                color: FuntaColors.onTertiaryFixed,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FuntaColors.surfaceContainerLowest
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    modeMeta.heroBadge,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onPrimary,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FuntaColors.tertiaryFixed,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle_rounded,
                                        size: 13,
                                        color: FuntaColors.onTertiaryFixed,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Done',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onTertiaryFixed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${widget.tripName} Complete!',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onPrimary,
                                letterSpacing: -0.35,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Safe return to ${widget.hotel} with zero backtracking.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onPrimary
                                    .withValues(alpha: 0.9),
                                height: 1.38,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 2x2 Trip Stats Grid
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.calendar_month_rounded,
                              iconColor: FuntaColors.primary,
                              value: '${_plans.length} Days',
                              label: '${modeMeta.shortLabel} · Multi-Day',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.where_to_vote_rounded,
                              iconColor: FuntaColors.primary,
                              value: '$_visitedStops / $_totalStops',
                              label: 'Stops Visited',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.route_rounded,
                              iconColor: FuntaColors.primary,
                              value: '${_totalDistance.toStringAsFixed(1)} km',
                              label: 'Total Distance',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: modeMeta.statIcon,
                              iconColor: const Color(0xFF9E6B00),
                              useParkingMonogram: modeMeta.useParkingMonogram,
                              value: _highlightStatValue(modeMeta),
                              label: modeMeta.statLabel,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Day-by-Day Recap Header
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Day-by-Day Recap',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            Text(
                              'Saved to History',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      for (int i = 0; i < _plans.length; i++) ...[
                        _buildRecapDayCard(_plans[i]),
                        if (i != _plans.length - 1) const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 20),

                      // Quick Trip Rating & Highlights
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.2),
                          ),
                          boxShadow: FuntaShadows.card,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  widget.isCustomTrip
                                      ? 'Rate Your Custom Route'
                                      : 'Rate This Curated Route',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                Text(
                                  '$_rating / 5 Stars',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                for (int star = 1; star <= 5; star++)
                                  IconButton(
                                    onPressed: () =>
                                        setState(() => _rating = star),
                                    padding: const EdgeInsets.all(6),
                                    constraints: const BoxConstraints(),
                                    icon: Icon(
                                      star <= _rating
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      size: 28,
                                      color: star <= _rating
                                          ? FuntaColors.tertiaryFixedDim
                                          : FuntaColors.outlineVariant,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: modeMeta.highlights.map((label) {
                                final active =
                                    _selectedHighlights.contains(label);
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (active) {
                                        _selectedHighlights.remove(label);
                                      } else {
                                        _selectedHighlights.add(label);
                                      }
                                    });
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? FuntaColors.primary
                                          : FuntaColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? FuntaColors.onPrimary
                                            : FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TripJournalRecapSection(
                        tripName: widget.tripName,
                        isMulti: true,
                      ),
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
                      onTap: _handleMyTrips,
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
                              Icons.luggage_outlined,
                              size: 18,
                              color: FuntaColors.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'My Trips',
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
                          Navigator.of(context, rootNavigator: true)
                              .popUntil((route) => route.isFirst);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FuntaColors.primaryContainer,
                          foregroundColor: FuntaColors.onPrimaryContainer,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Exit',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.exit_to_app_rounded, size: 20),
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

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    bool useParkingMonogram = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: FuntaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (useParkingMonogram)
            MultiDayParkingMonogram(size: 19, color: iconColor)
          else
            Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecapDayCard(ActiveTripDayPlan plan) {
    final stops = plan.stops;
    final stackWidth = stops.isEmpty ? 36.0 : 36.0 + (stops.length - 1) * 26.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: FuntaShadows.card,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day ${plan.day} · ${plan.theme}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${stops.length} stops · ${plan.distKm} km',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: stackWidth,
            height: 36,
            child: Stack(
              children: [
                for (int i = 0; i < stops.length; i++)
                  Positioned(
                    left: i * 26.0,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: FuntaColors.surfaceContainerLowest,
                          width: 2,
                        ),
                        color: FuntaColors.surfaceContainer,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: FuntaSmartImage(
                          stops[i].imageAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.place_rounded,
                            size: 16,
                            color: FuntaColors.primary,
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
