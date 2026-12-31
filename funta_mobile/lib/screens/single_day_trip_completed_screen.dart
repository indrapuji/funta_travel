import 'package:material_ui/material_ui.dart';
import '../data/active_single_day_trip_data.dart';
import '../services/active_single_day_trip_service.dart';
import '../services/active_trip_progress_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/common/funta_sticky_header.dart';
import '../widgets/funta_smart_image.dart';
import '../widgets/itinerary_share_sheet.dart';
import '../widgets/stop_journal_sheet.dart';
import '../widgets/common/funta_card.dart';

class SingleDayCompletedStop {
  final String id;
  final String name;
  final String area;
  final String time;
  final String imageAsset;

  const SingleDayCompletedStop({
    required this.id,
    required this.name,
    required this.area,
    required this.time,
    required this.imageAsset,
  });
}

const List<SingleDayCompletedStop> _kFallbackSingleCompletedStops = [
  SingleDayCompletedStop(
    id: 'monas',
    name: 'Monas (National Monument)',
    area: 'Central Jakarta',
    time: '08:30 – 10:15',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
  ),
  SingleDayCompletedStop(
    id: 'istiqlal',
    name: 'Istiqlal Mosque & Cathedral',
    area: 'Lapangan Banteng',
    time: '10:30 – 12:15',
    imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
  ),
  SingleDayCompletedStop(
    id: 'kota-tua',
    name: 'Kota Tua & Cafe Batavia',
    area: 'West Jakarta',
    time: '13:00 – 16:00',
    imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
  ),
  SingleDayCompletedStop(
    id: 'grand-indo',
    name: 'Grand Indonesia & Bundaran HI',
    area: 'Thamrin · Central',
    time: '16:30 – 20:30',
    imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
  ),
];

enum _CompletedTransportKey { driving, walking, cycling, transit }

class _CompletedTransportMeta {
  final _CompletedTransportKey key;
  final String recapSubtitle;
  final IconData transportIcon;
  final String loopCompleteLabel;
  final String hotelReturnLead;
  final String modeStatLabel;
  final String timeSavedValue;
  final String timeSavedLabel;
  final String rateTitle;
  final List<String> highlightOptions;

  const _CompletedTransportMeta({
    required this.key,
    required this.recapSubtitle,
    required this.transportIcon,
    required this.loopCompleteLabel,
    required this.hotelReturnLead,
    required this.modeStatLabel,
    required this.timeSavedValue,
    required this.timeSavedLabel,
    required this.rateTitle,
    required this.highlightOptions,
  });
}

const Map<_CompletedTransportKey, _CompletedTransportMeta>
    _kCompletedTransportMeta = {
  _CompletedTransportKey.transit: _CompletedTransportMeta(
    key: _CompletedTransportKey.transit,
    recapSubtitle: 'Transit Recap',
    transportIcon: Icons.directions_transit_rounded,
    loopCompleteLabel: 'Transit Loop Complete',
    hotelReturnLead: 'Smooth transit return to',
    modeStatLabel: 'Single-Day Transit',
    timeSavedValue: '38 min',
    timeSavedLabel: 'Transit Time Saved',
    rateTitle: 'Rate Your Transit Route',
    highlightOptions: [
      'Zero Backtracking',
      'Great Timing',
      'Easy Transit',
      'Great Food Stops',
    ],
  ),
  _CompletedTransportKey.driving: _CompletedTransportMeta(
    key: _CompletedTransportKey.driving,
    recapSubtitle: 'Drive Recap',
    transportIcon: Icons.directions_car_rounded,
    loopCompleteLabel: 'Drive Loop Complete',
    hotelReturnLead: 'Safe drive back to',
    modeStatLabel: 'Single-Day Drive',
    timeSavedValue: '42 min',
    timeSavedLabel: 'Drive Time Saved',
    rateTitle: 'Rate Your Drive Route',
    highlightOptions: [
      'Zero Backtracking',
      'Great Timing',
      'Smooth Parking',
      'Great Food Stops',
    ],
  ),
  _CompletedTransportKey.cycling: _CompletedTransportMeta(
    key: _CompletedTransportKey.cycling,
    recapSubtitle: 'Cycling Recap',
    transportIcon: Icons.directions_bike_rounded,
    loopCompleteLabel: 'Cycling Loop Complete',
    hotelReturnLead: 'Scenic ride back to',
    modeStatLabel: 'Single-Day Cycling',
    timeSavedValue: '28 min',
    timeSavedLabel: 'Cycling Time Saved',
    rateTitle: 'Rate Your Cycling Route',
    highlightOptions: [
      'Zero Backtracking',
      'Great Timing',
      'Bike-Friendly Lanes',
      'Great Food Stops',
    ],
  ),
  _CompletedTransportKey.walking: _CompletedTransportMeta(
    key: _CompletedTransportKey.walking,
    recapSubtitle: 'Walking Recap',
    transportIcon: Icons.directions_walk_rounded,
    loopCompleteLabel: 'Walking Loop Complete',
    hotelReturnLead: 'Relaxed walk back to',
    modeStatLabel: 'Single-Day Walking',
    timeSavedValue: '22 min',
    timeSavedLabel: 'Walking Time Saved',
    rateTitle: 'Rate Your Walking Route',
    highlightOptions: [
      'Zero Backtracking',
      'Great Timing',
      'Walkable Paths',
      'Great Food Stops',
    ],
  ),
};

_CompletedTransportKey _resolveCompletedTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') ||
      m.contains('foot') ||
      m.contains('jalan') ||
      m.contains('pedestrian')) {
    return _CompletedTransportKey.walking;
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return _CompletedTransportKey.cycling;
  }
  if (m.contains('transit') ||
      m.contains('public') ||
      m.contains('mrt') ||
      m.contains('transjakarta') ||
      m.contains('bus') ||
      m.contains('train') ||
      m.contains('rail') ||
      m.contains('krl') ||
      m.contains('lrt') ||
      m.contains('commuter') ||
      m.contains('shuttle')) {
    return _CompletedTransportKey.transit;
  }
  if (m.contains('driv') ||
      RegExp(r'\bcar\b').hasMatch(m) ||
      m.contains('rental') ||
      m.contains('mobil') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek') ||
      m.contains('ride')) {
    return _CompletedTransportKey.driving;
  }
  return _CompletedTransportKey.transit;
}

class SingleDayTripCompletedScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final String distLabel;
  final List<SingleDayCompletedStop>? stops;
  final Set<String>? visitedIds;
  final bool isCustom;
  final VoidCallback? onBack;
  final VoidCallback? onMyTrips;
  final VoidCallback? onPlanNextTrip;

  const SingleDayTripCompletedScreen({
    super.key,
    this.tripName = 'Jakarta Day Trip',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.distLabel = '14.8 km',
    this.stops,
    this.visitedIds,
    this.isCustom = false,
    this.onBack,
    this.onMyTrips,
    this.onPlanNextTrip,
  });

  @override
  State<SingleDayTripCompletedScreen> createState() =>
      _SingleDayTripCompletedScreenState();
}

class _SingleDayTripCompletedScreenState
    extends State<SingleDayTripCompletedScreen> {
  int _rating = 5;
  final Set<String> _selectedHighlights = <String>{
    'Zero Backtracking',
    'Great Timing',
  };

  _CompletedTransportKey get _modeKey =>
      _resolveCompletedTransport(widget.transport);

  _CompletedTransportMeta get _modeMeta => _kCompletedTransportMeta[_modeKey]!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ActiveTripProgressService.instance.markSingleDayCompleted();
      }
    });
  }

  List<SingleDayCompletedStop> get _stops =>
      (widget.stops != null && widget.stops!.isNotEmpty)
          ? widget.stops!
          : _kFallbackSingleCompletedStops;

  int get _visitedCount {
    final ids = widget.visitedIds;
    if (ids == null || ids.isEmpty) return _stops.length;
    final count = _stops.where((s) => ids.contains(s.id)).length;
    return count == 0 ? _stops.length : count;
  }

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

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final modeMeta = _modeMeta;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              FuntaStickyHeader(
                title: 'Trip Completed',
                subtitle: '${widget.tripName} · ${modeMeta.recapSubtitle}',
                onBack: _handleBack,
                backTooltip: 'Back to Active Trip',
                actions: [
                  IconButton(
                    onPressed: () {
                      final activeStops = _stops
                          .map(
                            (s) => SingleDayStopItem(
                              id: s.id,
                              name: s.name,
                              area: s.area,
                              time: s.time,
                              duration: '90m',
                              openHours: '08:00 - 17:00',
                              transit: '',
                              imageAsset: s.imageAsset,
                            ),
                          )
                          .toList();
                      final city = SmartLoopService.inferCityFromContext(
                        hotel: widget.hotel,
                        tripName: widget.tripName,
                        stopIds: _stops.map((s) => s.id).toList(),
                      );
                      final cost = ActiveSingleDayTripService.calcCost(
                        activeStops: activeStops,
                        city: city,
                        hotel: widget.hotel,
                        transport: widget.transport,
                        modeKey:
                            ActiveSingleDayTripService.resolveActiveTransport(
                          widget.transport,
                        ),
                      );
                      showItineraryShareSheet(
                        context,
                        tripName: widget.tripName,
                        hotel: widget.hotel,
                        transport: widget.transport,
                        isMulti: false,
                        totalDistanceLabel: widget.distLabel,
                        estimatedTicketsIdr: cost.tickets,
                        estimatedTransportIdr: cost.transport,
                        days: [
                          ShareItineraryDay(
                            dayNumber: 1,
                            distLabel: widget.distLabel,
                            estimatedTicketsIdr: cost.tickets,
                            estimatedTransportIdr: cost.transport,
                            stops: [
                              for (int i = 0; i < _stops.length; i++)
                                ShareItineraryStop(
                                  name: _stops[i].name,
                                  area: _stops[i].area,
                                  timeRange: _stops[i].time,
                                  costLabel: ActiveSingleDayTripService.stopFee(
                                    activeStops[i],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                    icon: const Icon(
                      Icons.share_rounded,
                      size: 20,
                      color: FuntaColors.primary,
                    ),
                    tooltip: 'Bagikan Ringkasan Trip',
                  ),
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
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        modeMeta.transportIcon,
                                        size: 13,
                                        color: FuntaColors.onPrimary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        modeMeta.loopCompleteLabel,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onPrimary,
                                        ),
                                      ),
                                    ],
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
                              '${modeMeta.hotelReturnLead} ${widget.hotel} with zero backtracking.',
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
                              icon: modeMeta.transportIcon,
                              iconColor: FuntaColors.primary,
                              value: '1 Day',
                              label: modeMeta.modeStatLabel,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.where_to_vote_rounded,
                              iconColor: FuntaColors.primary,
                              value: '$_visitedCount / ${_stops.length}',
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
                              value: widget.distLabel,
                              label: 'Total Distance',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.bolt_rounded,
                              iconColor: FuntaColors.tertiaryContainer,
                              value: modeMeta.timeSavedValue,
                              label: modeMeta.timeSavedLabel,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Stop-by-Stop Recap Header
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stops Recap',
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

                      for (int i = 0; i < _stops.length; i++) ...[
                        _buildStopRecapCard(i, _stops[i]),
                        if (i != _stops.length - 1) const SizedBox(height: 10),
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
                                Expanded(
                                  child: Text(
                                    modeMeta.rateTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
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
                              children: modeMeta.highlightOptions.map((label) {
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
                        isMulti: false,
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
              child: Row(
                children: [
                  Material(
                    color: FuntaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: _handleMyTrips,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.5),
                          ),
                          boxShadow: FuntaShadows.card,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.luggage_rounded,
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FuntaColors.primaryContainer,
                        foregroundColor: FuntaColors.onPrimaryContainer,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: const StadiumBorder(),
                        elevation: 4,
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

  Widget _buildStopRecapCard(int idx, SingleDayCompletedStop stop) {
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
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: FuntaSmartImage(
              stop.imageAsset,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 48,
                height: 48,
                color: FuntaColors.surfaceContainer,
                child: const Icon(
                  Icons.place_rounded,
                  size: 18,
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
                  '${idx + 1}. ${stop.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${stop.area}${stop.time.isNotEmpty ? ' · ${stop.time}' : ''}',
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Visited',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onPrimaryFixedVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
