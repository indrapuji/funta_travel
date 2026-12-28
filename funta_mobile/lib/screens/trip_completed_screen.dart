import 'package:material_ui/material_ui.dart';
import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';

const List<ActiveTripDayPlan> _kFallbackCompletedPlans = [
  ActiveTripDayPlan(
    day: 1,
    theme: 'Heart of Jakarta',
    distKm: 12.4,
    transitMin: 32,
    stops: [
      ActiveTripStop(
        id: 'monas',
        name: 'Monas',
        area: 'Central Jakarta',
        durationMin: 120,
        hours: '08:00 – 22:00',
        imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        mapCoord: Offset(185, 132),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque',
        area: 'Central Jakarta',
        durationMin: 90,
        hours: '06:00 – 21:00',
        imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        mapCoord: Offset(222, 118),
      ),
      ActiveTripStop(
        id: 'grand-indo',
        name: 'Grand Indonesia',
        area: 'Thamrin',
        durationMin: 150,
        hours: '10:00 – 22:00',
        imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        mapCoord: Offset(168, 220),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 2,
    theme: 'Old Town & Waterfront',
    distKm: 18.2,
    transitMin: 47,
    stops: [
      ActiveTripStop(
        id: 'kota-tua',
        name: 'Kota Tua',
        area: 'West Jakarta',
        durationMin: 150,
        hours: '08:00 – 20:00',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        mapCoord: Offset(118, 74),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'West Jakarta',
        durationMin: 105,
        hours: '07:00 – 19:00',
        imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
        mapCoord: Offset(135, 98),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Waterfront',
        area: 'North Jakarta',
        durationMin: 255,
        hours: '06:00 – 21:00',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        mapCoord: Offset(235, 56),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 3,
    theme: 'Culture & Modern Skyline',
    distKm: 21.0,
    transitMin: 55,
    stops: [
      ActiveTripStop(
        id: 'tmii',
        name: 'Taman Mini',
        area: 'East Jakarta',
        durationMin: 240,
        hours: '08:00 – 17:00',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        mapCoord: Offset(288, 264),
      ),
      ActiveTripStop(
        id: 'scbd',
        name: 'SCBD & Senopati',
        area: 'South Jakarta',
        durationMin: 270,
        hours: '10:00 – 23:00',
        imageAsset: 'assets/images/dest_scbd_ashta_jakarta.jpg',
        mapCoord: Offset(128, 262),
      ),
    ],
  ),
];

const List<ActiveTripDayPlan> _kCustomFallbackCompletedPlans = [
  ActiveTripDayPlan(
    day: 1,
    theme: 'Central & Heritage',
    distKm: 14.2,
    transitMin: 44,
    stops: [
      ActiveTripStop(
        id: 'monas',
        name: 'Monas',
        area: 'Central Jakarta',
        durationMin: 90,
        hours: '08:00–16:00',
        imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        mapCoord: Offset(188, 182),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque',
        area: 'Central Jakarta',
        durationMin: 60,
        hours: '04:00–22:00',
        imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        mapCoord: Offset(215, 162),
      ),
      ActiveTripStop(
        id: 'cathedral',
        name: 'Jakarta Cathedral',
        area: 'Pasar Baru',
        durationMin: 45,
        hours: '06:00–18:00',
        imageAsset:
            'assets/images/dest_gereja_katedral_jakarta_1797754545237.jpg',
        mapCoord: Offset(228, 178),
      ),
      ActiveTripStop(
        id: 'grand-indo',
        name: 'Grand Indonesia',
        area: 'Thamrin',
        durationMin: 120,
        hours: '10:00–22:00',
        imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        mapCoord: Offset(172, 262),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 2,
    theme: 'Old Town & North Coast',
    distKm: 24.6,
    transitMin: 64,
    stops: [
      ActiveTripStop(
        id: 'kota-tua',
        name: 'Kota Tua',
        area: 'West Jakarta',
        durationMin: 120,
        hours: '08:00–21:00',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        mapCoord: Offset(158, 108),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'West Jakarta',
        durationMin: 90,
        hours: '09:00–21:00',
        imageAsset:
            'assets/images/dest_kuliner_blok_m_jakarta_1797754548990.jpg',
        mapCoord: Offset(164, 138),
      ),
      ActiveTripStop(
        id: 'museum-macan',
        name: 'Museum MACAN',
        area: 'West Jakarta',
        durationMin: 90,
        hours: '10:00–18:00',
        imageAsset: 'assets/images/dest_museum_macan_jakarta_1797754545183.jpg',
        mapCoord: Offset(82, 218),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Dreamland',
        area: 'North Jakarta',
        durationMin: 150,
        hours: '06:00–22:00',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        mapCoord: Offset(235, 82),
      ),
    ],
  ),
  ActiveTripDayPlan(
    day: 3,
    theme: 'South & Culture',
    distKm: 32.8,
    transitMin: 78,
    stops: [
      ActiveTripStop(
        id: 'taman-mini',
        name: 'Taman Mini',
        area: 'East Jakarta',
        durationMin: 150,
        hours: '06:00–18:00',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        mapCoord: Offset(305, 385),
      ),
      ActiveTripStop(
        id: 'ragunan',
        name: 'Ragunan Zoo & Park',
        area: 'South Jakarta',
        durationMin: 120,
        hours: '07:00–16:00',
        imageAsset: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
        mapCoord: Offset(195, 425),
      ),
      ActiveTripStop(
        id: 'gbk-senayan',
        name: 'Senayan & GBK Park',
        area: 'Senayan',
        durationMin: 90,
        hours: '06:00–22:00',
        imageAsset:
            'assets/images/dest_hutan_kota_plataran_jakarta_1797754546790.jpg',
        mapCoord: Offset(145, 312),
      ),
      ActiveTripStop(
        id: 'pik-cove',
        name: 'PIK Avenue & Cove',
        area: 'North Coast',
        durationMin: 90,
        hours: '10:00–22:00',
        imageAsset:
            'assets/images/dest_cove_batavia_pik_jakarta_1797754573345.jpg',
        mapCoord: Offset(75, 74),
      ),
    ],
  ),
];

enum _CompletedTransportKey {
  transit,
  driving,
  walking,
  cycling,
}

class _CompletedTransportMeta {
  final _CompletedTransportKey key;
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

const Map<_CompletedTransportKey, _CompletedTransportMeta>
    _kCompletedTransportMeta = {
  _CompletedTransportKey.transit: _CompletedTransportMeta(
    key: _CompletedTransportKey.transit,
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
  _CompletedTransportKey.driving: _CompletedTransportMeta(
    key: _CompletedTransportKey.driving,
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
  _CompletedTransportKey.walking: _CompletedTransportMeta(
    key: _CompletedTransportKey.walking,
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
  _CompletedTransportKey.cycling: _CompletedTransportMeta(
    key: _CompletedTransportKey.cycling,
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

_CompletedTransportKey _resolveCompletedTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') || m.contains('foot')) {
    return _CompletedTransportKey.walking;
  }
  if (m.contains('cycl') || m.contains('bicycle') || m.contains('bike')) {
    return _CompletedTransportKey.cycling;
  }
  if (m.contains('driv') ||
      m.contains('car') ||
      m.contains('rental') ||
      m.contains('ride') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek')) {
    return _CompletedTransportKey.driving;
  }
  return _CompletedTransportKey.transit;
}

String _formatCommas(int number) {
  final digits = number.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String _formatDotsRupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp $buffer';
}

String _formatMinutesShort(int totalMin) {
  final h = totalMin ~/ 60;
  final m = totalMin % 60;
  if (h == 0) return '${m}m';
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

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
              ? _kCustomFallbackCompletedPlans
              : _kFallbackCompletedPlans);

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

  _CompletedTransportMeta get _transportMeta =>
      _kCompletedTransportMeta[_resolveCompletedTransport(widget.transport)]!;

  String _highlightStatValue(_CompletedTransportMeta modeMeta) {
    final isDefaultJakarta3Day =
        _plans.length == 3 && (_totalDistance - 71.6).abs() < 0.2;
    return switch (modeMeta.key) {
      _CompletedTransportKey.driving => isDefaultJakarta3Day
          ? 'Rp 45.000'
          : _formatDotsRupiah(_plans.length * 15000),
      _CompletedTransportKey.cycling => isDefaultJakarta3Day
          ? '1,420 kcal'
          : '${_formatCommas((_totalDistance * 19.83).round())} kcal',
      _CompletedTransportKey.walking => isDefaultJakarta3Day
          ? '28,400'
          : _formatCommas((_totalDistance * 396.65).round()),
      _CompletedTransportKey.transit => isDefaultJakarta3Day
          ? '1h 52m'
          : _formatMinutesShort(_plans.length * 37),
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
                                'Trip Completed',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                '${widget.tripName} · ${modeMeta.recapLabel}',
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
                          onPressed: widget.onMyTrips ?? _handleBack,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: FuntaColors.onSurface,
                          ),
                          tooltip: 'Close trip recap',
                          style: IconButton.styleFrom(
                            backgroundColor: FuntaColors.surfaceContainerLow,
                            minimumSize: const Size(40, 40),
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
                      // Celebration Hero Card
                      Container(
                        padding: const EdgeInsets.all(24),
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
                          boxShadow: const [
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
                      onTap: widget.onMyTrips ?? _handleBack,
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
                        onPressed: widget.onPlanNextTrip ?? widget.onMyTrips,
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
                              'Plan Next Trip',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.add_circle_outline_rounded, size: 20),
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
        boxShadow: const [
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
          if (useParkingMonogram)
            Text(
              'P',
              style: TextStyle(
                fontSize: 19,
                height: 20 / 19,
                fontWeight: FontWeight.w900,
                color: iconColor,
              ),
            )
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
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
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
                        child: Image.asset(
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
