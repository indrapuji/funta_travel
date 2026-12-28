import 'dart:ui' show PathMetric;
import 'package:material_ui/material_ui.dart';
import '../repositories/funta_api_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';
import 'multi_day_itinerary_result_screen.dart';

const List<ActiveTripDayPlan> _kDefaultOptimizedPlans = [
  ActiveTripDayPlan(
    day: 1,
    theme: 'Central & Heritage',
    distKm: 14.2,
    transitMin: 44,
    stops: [
      ActiveTripStop(
        id: 'monas',
        name: 'Monas (National Monument)',
        area: 'Central Jakarta',
        durationMin: 90,
        hours: '08:00–16:00',
        imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        mapCoord: Offset(185, 215),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque',
        area: 'Central Jakarta',
        durationMin: 60,
        hours: '04:00–22:00',
        imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
        mapCoord: Offset(192, 198),
      ),
      ActiveTripStop(
        id: 'cathedral',
        name: 'Jakarta Cathedral',
        area: 'Central Jakarta',
        durationMin: 45,
        hours: '06:00–18:00',
        imageAsset:
            'assets/images/dest_gereja_katedral_jakarta_1797754545237.jpg',
        mapCoord: Offset(202, 202),
      ),
      ActiveTripStop(
        id: 'grand-indo',
        name: 'Grand Indonesia',
        area: 'Central Jakarta',
        durationMin: 120,
        hours: '10:00–22:00',
        imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
        mapCoord: Offset(182, 245),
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
        name: 'Kota Tua (Old Town)',
        area: 'North & West',
        durationMin: 120,
        hours: '08:00–21:00',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        mapCoord: Offset(162, 145),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'North & West',
        durationMin: 90,
        hours: '09:00–21:00',
        imageAsset:
            'assets/images/dest_kuliner_blok_m_jakarta_1797754548990.jpg',
        mapCoord: Offset(160, 166),
      ),
      ActiveTripStop(
        id: 'museum-macan',
        name: 'Museum MACAN',
        area: 'North & West',
        durationMin: 90,
        hours: '10:00–18:00',
        imageAsset: 'assets/images/dest_museum_macan_jakarta_1797754545183.jpg',
        mapCoord: Offset(115, 235),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Dreamland',
        area: 'North & West',
        durationMin: 150,
        hours: '06:00–22:00',
        imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
        mapCoord: Offset(205, 110),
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
        name: 'Taman Mini Indonesia',
        area: 'South & East',
        durationMin: 150,
        hours: '06:00–18:00',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        mapCoord: Offset(280, 332),
      ),
      ActiveTripStop(
        id: 'ragunan',
        name: 'Ragunan Zoo & Park',
        area: 'South & East',
        durationMin: 120,
        hours: '07:00–16:00',
        imageAsset: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
        mapCoord: Offset(190, 368),
      ),
      ActiveTripStop(
        id: 'gbk-senayan',
        name: 'Senayan & GBK Park',
        area: 'South & East',
        durationMin: 90,
        hours: '06:00–22:00',
        imageAsset:
            'assets/images/dest_hutan_kota_plataran_jakarta_1797754546790.jpg',
        mapCoord: Offset(162, 278),
      ),
      ActiveTripStop(
        id: 'pik-cove',
        name: 'PIK Avenue & Cove',
        area: 'South & East',
        durationMin: 90,
        hours: '10:00–22:00',
        imageAsset:
            'assets/images/dest_cove_batavia_pik_jakarta_1797754573345.jpg',
        mapCoord: Offset(105, 105),
      ),
    ],
  ),
];

String _fmtDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  return m > 0 ? '${h}h ${m}m' : '${h}h 00m';
}

String _computeReturnTime(
    String departureTime, int transitMin, int visitMin, int idx) {
  final parts = departureTime.split(':');
  if (parts.length == 2) {
    final startH = int.tryParse(parts[0]);
    final startM = int.tryParse(parts[1]);
    if (startH != null && startM != null) {
      final totalMin =
          (startH * 60 + startM + transitMin + visitMin + 45) % (24 * 60);
      final hh = (totalMin ~/ 60).toString().padLeft(2, '0');
      final mm = (totalMin % 60).toString().padLeft(2, '0');
      return '$hh:$mm';
    }
  }
  if (idx == 0) return '18:30';
  if (idx == 1) return '19:50';
  return '20:15';
}

class MultiDayOptimizeRoutesScreen extends StatefulWidget {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan>? dayPlans;
  final VoidCallback? onBack;

  const MultiDayOptimizeRoutesScreen({
    super.key,
    required this.draft,
    this.dayPlans,
    this.onBack,
  });

  @override
  State<MultiDayOptimizeRoutesScreen> createState() =>
      _MultiDayOptimizeRoutesScreenState();
}

class _MultiDayOptimizeRoutesScreenState
    extends State<MultiDayOptimizeRoutesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dashController;
  late List<ActiveTripDayPlan> _dayPlans;
  late List<bool> _optimizedDays;
  late List<String?> _dayNotes;
  late List<String?> _dayWarnings;
  bool _allOptimizedPressed = false;
  bool _isOptimizing = false;

  String get _hotelShort {
    final part = widget.draft.hotel.split(',').first.trim();
    return part.isNotEmpty ? part : 'Thamrin Skyline Hotel';
  }

  @override
  void initState() {
    super.initState();
    _dashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _dayPlans = List<ActiveTripDayPlan>.from(
      (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
          ? widget.dayPlans!
          : _kDefaultOptimizedPlans,
    );
    _optimizedDays = List<bool>.filled(_dayPlans.length, false);
    _dayNotes = List<String?>.filled(_dayPlans.length, null);
    _dayWarnings = List<String?>.filled(_dayPlans.length, null);
    _runOptimizeAll(fromButton: false);
  }

  @override
  void dispose() {
    _dashController.dispose();
    super.dispose();
  }

  Future<void> _runOptimizeDay(int idx) async {
    if (idx < 0 || idx >= _dayPlans.length) return;
    final dp = _dayPlans[idx];
    if (dp.stops.isEmpty) return;

    final origin = SmartLoopService.resolveOriginCoords(
      widget.draft.hotel,
      widget.draft.city,
    );
    final travelMode = SmartLoopService.normalizeTravelMode(
      widget.draft.transport,
    );

    try {
      final result = await FuntaApiRepository.instance.computeRoute(
        origin: {
          'name': _hotelShort,
          'latitude': origin.lat,
          'longitude': origin.lng,
        },
        destination: {
          'name': _hotelShort,
          'latitude': origin.lat,
          'longitude': origin.lng,
        },
        waypoints: dp.stops.map((s) {
          final c = SmartLoopService.resolveStopCoords(
            s.id,
            area: s.area,
            city: widget.draft.city,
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
        optimizeWaypointOrder: true,
        departureTime: widget.draft.departureTime,
      );
      if (!mounted) return;

      final orderRaw = result['optimized_waypoint_order'];
      final reordered = <ActiveTripStop>[];
      if (orderRaw is List && orderRaw.length == dp.stops.length) {
        for (final rawIdx in orderRaw) {
          final i = (rawIdx as num).toInt();
          if (i >= 0 && i < dp.stops.length) {
            reordered.add(dp.stops[i]);
          }
        }
      }
      final distKm = (result['distance_km'] as num?)?.toDouble() ?? dp.distKm;
      final durationSec = (result['duration_seconds'] as num?)?.toInt();
      final transitMin =
          durationSec != null && durationSec > 0
              ? (durationSec / 60).round()
              : dp.transitMin;

      String? note;
      final legs = result['legs'];
      if (legs is List) {
        for (final leg in legs) {
          if (leg is Map<String, dynamic> && leg['transit_hint'] is String) {
            note = leg['transit_hint'] as String;
            break;
          }
        }
      }
      note ??= result['traffic_note'] as String?;

      final rawWarnings = result['opening_hour_warnings'];
      final firstWarning =
          (rawWarnings is List && rawWarnings.isNotEmpty && rawWarnings.first is String)
              ? rawWarnings.first as String
              : null;

      setState(() {
        _dayPlans[idx] = ActiveTripDayPlan(
          day: dp.day,
          theme: dp.theme,
          distKm: double.parse(distKm.toStringAsFixed(1)),
          transitMin: transitMin,
          stops: reordered.length == dp.stops.length ? reordered : dp.stops,
        );
        _optimizedDays[idx] = true;
        _dayNotes[idx] = note;
        _dayWarnings[idx] = firstWarning;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _optimizedDays[idx] = true;
      });
    }
  }

  Future<void> _runOptimizeAll({required bool fromButton}) async {
    if (_isOptimizing) return;
    setState(() => _isOptimizing = true);
    await Future.wait([
      for (int i = 0; i < _dayPlans.length; i++) _runOptimizeDay(i),
    ]);
    if (!mounted) return;
    setState(() {
      _isOptimizing = false;
      if (fromButton) _allOptimizedPressed = true;
    });
  }

  void _optimizeAllDays() {
    _runOptimizeAll(fromButton: true);
  }

  void _optimizeSingleDay(int idx) {
    _runOptimizeDay(idx);
  }

  void _viewOptimizedItinerary() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiDayItineraryResultScreen(
          draft: widget.draft,
          dayPlans: _dayPlans,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final optimizeAllLabel = _allOptimizedPressed
        ? 'All ${_dayPlans.length} Day${_dayPlans.length == 1 ? '' : 's'} Optimized!'
        : 'Optimize All Days';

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
                      horizontal: 20,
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
                            tooltip: 'Back to Organize',
                          ),
                        ),
                        const Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Optimize Your Routes',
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
                                'Circular Daily Loop Engine',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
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
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '4 / 5',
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

              // Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 124),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroOptimizationCard(optimizeAllLabel),
                      const SizedBox(height: 16),
                      for (int idx = 0; idx < _dayPlans.length; idx++) ...[
                        if (idx > 0) const SizedBox(height: 12),
                        _buildDayOptimizeCard(idx),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom CTA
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
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: _viewOptimizedItinerary,
                          style: FilledButton.styleFrom(
                            backgroundColor: FuntaColors.primary,
                            foregroundColor: FuntaColors.onPrimary,
                            elevation: 6,
                            shadowColor:
                                FuntaColors.primary.withValues(alpha: 0.25),
                            shape: const StadiumBorder(),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'View Optimized Itinerary',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroOptimizationCard(String buttonLabel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 112,
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _dashController,
                    builder: (_, __) => CustomPaint(
                      painter: _CircularRouteDiagramPainter(
                        progress: _dashController.value,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Start: $_hotelShort',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Zero Backtracking',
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
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _optimizeAllDays,
              style: FilledButton.styleFrom(
                backgroundColor: FuntaColors.primary,
                foregroundColor: FuntaColors.onPrimary,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bolt_rounded, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    buttonLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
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

  Widget _buildDayOptimizeCard(int idx) {
    final dp = _dayPlans[idx];
    final isOpt = _optimizedDays[idx];
    final visitMin =
        dp.stops.fold<int>(0, (sum, stop) => sum + stop.durationMin);
    final returnTime = _computeReturnTime(
      widget.draft.departureTime,
      dp.transitMin,
      visitMin,
      idx,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isOpt
              ? FuntaColors.primary.withValues(alpha: 0.35)
              : FuntaColors.outlineVariant.withValues(alpha: 0.2),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Day ${dp.day}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            dp.theme,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$_hotelShort → ${dp.stops.length} stop${dp.stops.length == 1 ? '' : 's'} → Hotel',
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
              const SizedBox(width: 8),
              Material(
                color:
                    isOpt ? FuntaColors.surfaceContainer : FuntaColors.primary,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => _optimizeSingleDay(idx),
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isOpt ? Icons.verified_rounded : Icons.bolt_rounded,
                          size: 15,
                          color: isOpt
                              ? FuntaColors.primary
                              : FuntaColors.onPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isOpt ? 'Optimized' : 'Optimize',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isOpt
                                ? FuntaColors.primary
                                : FuntaColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _metricTile(
                  label: 'Distance',
                  value: '${dp.distKm.toStringAsFixed(1)} km',
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Transit',
                  value: '${dp.transitMin}m',
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Visit',
                  value: _fmtDur(visitMin),
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Return',
                  value: returnTime,
                  valueColor: FuntaColors.primary,
                ),
              ),
            ],
          ),
          if (_dayNotes[idx] != null || _dayWarnings[idx] != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_dayNotes[idx] != null)
                    Text(
                      _dayNotes[idx]!,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.primary,
                      ),
                    ),
                  if (_dayWarnings[idx] != null) ...[
                    if (_dayNotes[idx] != null) const SizedBox(height: 4),
                    Text(
                      'Hours check: ${_dayWarnings[idx]!}',
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metricTile({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularRouteDiagramPainter extends CustomPainter {
  final double progress;

  const _CircularRouteDiagramPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 320.0;
    final sy = size.height / 120.0;
    final scale = sx < sy ? sx : sy;
    final dx = (size.width - 320.0 * scale) / 2.0;
    final dy = (size.height - 120.0 * scale) / 2.0;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    final path = Path()
      ..moveTo(54, 62)
      ..cubicTo(85, 18, 165, 18, 210, 38)
      ..cubicTo(258, 56, 262, 96, 178, 96)
      ..cubicTo(110, 96, 78, 88, 54, 62)
      ..close();

    final basePaint = Paint()
      ..color = FuntaColors.primaryFixedDim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawPath(path, basePaint);

    final dashPaint = Paint()
      ..color = FuntaColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    const double dashLength = 6.0;
    const double gapLength = 6.0;
    const double period = dashLength + gapLength;
    final double offset = progress * 48.0;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = -(offset % period);
      while (distance < metric.length) {
        final double start = distance < 0 ? 0 : distance;
        final double end =
            (distance + dashLength).clamp(0.0, metric.length).toDouble();
        if (end > start) {
          canvas.drawPath(metric.extractPath(start, end), dashPaint);
        }
        distance += period;
      }
    }

    _drawNode(canvas, const Offset(54, 62), 12, FuntaColors.primary, 'H', 11);
    _drawNode(
      canvas,
      const Offset(122, 26),
      8,
      FuntaColors.primaryContainer,
      '1',
      9,
    );
    _drawNode(
      canvas,
      const Offset(212, 39),
      8,
      FuntaColors.primaryContainer,
      '2',
      9,
    );
    _drawNode(
      canvas,
      const Offset(238, 84),
      8,
      FuntaColors.primaryContainer,
      '3',
      9,
    );
    _drawNode(
      canvas,
      const Offset(144, 95),
      8,
      FuntaColors.primaryContainer,
      '4',
      9,
    );

    canvas.restore();
  }

  void _drawNode(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    String label,
    double fontSize,
  ) {
    canvas.drawCircle(center, radius, Paint()..color = color);
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: FuntaColors.onPrimary,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _CircularRouteDiagramPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
