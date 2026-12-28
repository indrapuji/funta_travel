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
  int _selectedPreviewDayIndex = 0;

  String get _hotelShort {
    final part = widget.draft.hotel.split(',').first.trim();
    return part.isNotEmpty ? part : 'Thamrin Skyline Hotel';
  }

  String get _cityShort {
    final part = widget.draft.city.split(',').first.trim();
    return part.isNotEmpty ? part : 'Jakarta';
  }

  ({Offset hotel, List<Offset> stops}) _projectDayPoints(ActiveTripDayPlan dp) {
    final city = _cityShort;
    final originCoord = SmartLoopService.resolveOriginCoords(
      widget.draft.hotel,
      city,
    );
    final hotelCanvas = SmartLoopService.projectCityCoordToCanvas(
      lat: originCoord.lat,
      lng: originCoord.lng,
      city: city,
    );
    final stopPoints = dp.stops.map((s) {
      final c = SmartLoopService.resolveStopCoords(
        s.id,
        area: s.area,
        city: city,
      );
      final pt = SmartLoopService.projectCityCoordToCanvas(
        lat: c.lat,
        lng: c.lng,
        city: city,
      );
      return Offset(pt.dx, pt.dy);
    }).toList();
    return (
      hotel: Offset(hotelCanvas.dx, hotelCanvas.dy),
      stops: stopPoints,
    );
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
      final transitMin = durationSec != null && durationSec > 0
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
      final firstWarning = (rawWarnings is List &&
              rawWarnings.isNotEmpty &&
              rawWarnings.first is String)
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
    final safeIdx = _dayPlans.isEmpty
        ? 0
        : _selectedPreviewDayIndex.clamp(0, _dayPlans.length - 1);
    final activeDay = _dayPlans.isNotEmpty ? _dayPlans[safeIdx] : null;
    final projected = activeDay != null ? _projectDayPoints(activeDay) : null;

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
                if (_dayPlans.length > 1) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < _dayPlans.length; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          InkWell(
                            onTap: () =>
                                setState(() => _selectedPreviewDayIndex = i),
                            borderRadius: BorderRadius.circular(999),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: i == safeIdx
                                    ? FuntaColors.primary
                                    : FuntaColors.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: i == safeIdx
                                      ? FuntaColors.primary
                                      : FuntaColors.outlineVariant
                                          .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                'Day ${_dayPlans[i].day}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: i == safeIdx
                                      ? FuntaColors.onPrimary
                                      : FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  height: 118,
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _dashController,
                    builder: (_, __) => CustomPaint(
                      painter: _CircularRouteDiagramPainter(
                        progress: _dashController.value,
                        hotelPoint: projected?.hotel,
                        stopPoints: projected?.stops ?? const [],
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
                          'Start: $_hotelShort · $_cityShort',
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
                      Text(
                        activeDay != null
                            ? 'Day ${activeDay.day} · ${activeDay.stops.length} stop${activeDay.stops.length == 1 ? '' : 's'}'
                            : 'Zero Backtracking',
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
    final projected = _projectDayPoints(dp);
    final isPreviewSelected = _selectedPreviewDayIndex == idx;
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
          color: isOpt || isPreviewSelected
              ? FuntaColors.primary
                  .withValues(alpha: isPreviewSelected ? 0.5 : 0.35)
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
          const SizedBox(height: 12),
          InkWell(
            onTap: () => setState(() => _selectedPreviewDayIndex = idx),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isPreviewSelected
                      ? FuntaColors.primary.withValues(alpha: 0.35)
                      : FuntaColors.outlineVariant.withValues(alpha: 0.16),
                ),
              ),
              child: CustomPaint(
                painter: _CircularRouteDiagramPainter(
                  progress: 0,
                  animate: false,
                  compact: true,
                  hotelPoint: projected.hotel,
                  stopPoints: projected.stops,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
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
  final Offset? hotelPoint;
  final List<Offset> stopPoints;
  final bool animate;
  final bool compact;

  const _CircularRouteDiagramPainter({
    required this.progress,
    this.hotelPoint,
    this.stopPoints = const [],
    this.animate = true,
    this.compact = false,
  });

  List<Offset> _normalizePoints(Size size) {
    final raw = <Offset>[
      hotelPoint ?? const Offset(190, 250),
      ...stopPoints,
    ];
    if (raw.length == 1) {
      return [Offset(size.width / 2, size.height / 2)];
    }

    var minX = raw.first.dx;
    var maxX = raw.first.dx;
    var minY = raw.first.dy;
    var maxY = raw.first.dy;
    for (final p in raw.skip(1)) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }

    final spanX = (maxX - minX) < 12.0 ? 12.0 : (maxX - minX);
    final spanY = (maxY - minY) < 12.0 ? 12.0 : (maxY - minY);

    final padX = compact ? 18.0 : 28.0;
    final padY = compact ? 12.0 : 20.0;
    final usableW = (size.width - padX * 2).clamp(24.0, size.width);
    final usableH = (size.height - padY * 2).clamp(18.0, size.height);

    final scaleX = usableW / spanX;
    final scaleY = usableH / spanY;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    final drawW = (maxX - minX) * scale;
    final drawH = (maxY - minY) * scale;
    final offsetX = (size.width - drawW) / 2.0;
    final offsetY = (size.height - drawH) / 2.0;

    return raw
        .map(
          (p) => Offset(
            offsetX + (p.dx - minX) * scale,
            offsetY + (p.dy - minY) * scale,
          ),
        )
        .toList();
  }

  Path _buildSmoothLoopPath(List<Offset> points) {
    final path = Path();
    if (points.isEmpty) return path;
    path.moveTo(points.first.dx, points.first.dy);
    if (points.length == 2) {
      final a = points[0];
      final b = points[1];
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
      final lift = compact ? 12.0 : 22.0;
      path.quadraticBezierTo(mid.dx, mid.dy - lift, b.dx, b.dy);
      path.quadraticBezierTo(mid.dx, mid.dy + lift, a.dx, a.dy);
      path.close();
      return path;
    }

    for (int i = 0; i < points.length; i++) {
      final curr = points[i];
      final next = points[(i + 1) % points.length];
      final mid = Offset((curr.dx + next.dx) / 2, (curr.dy + next.dy) / 2);
      final dx = next.dx - curr.dx;
      final dy = next.dy - curr.dy;
      final curveBias = compact ? 0.08 : 0.12;
      final ctrl = Offset(mid.dx - dy * curveBias, mid.dy + dx * curveBias);
      path.quadraticBezierTo(ctrl.dx, ctrl.dy, next.dx, next.dy);
    }
    path.close();
    return path;
  }

  void _drawSubtleGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = FuntaColors.outlineVariant.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;
    final rows = compact ? 2 : 3;
    final cols = compact ? 4 : 6;
    for (int r = 1; r <= rows; r++) {
      final y = size.height * r / (rows + 1);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (int c = 1; c <= cols; c++) {
      final x = size.width * c / (cols + 1);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    _drawSubtleGrid(canvas, size);
    final points = _normalizePoints(size);

    final path = _buildSmoothLoopPath(points);
    final strokeW = compact ? 2.2 : 3.0;

    final basePaint = Paint()
      ..color = FuntaColors.primaryFixedDim
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, basePaint);

    if (points.length >= 2) {
      final dashPaint = Paint()
        ..color = FuntaColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;

      final double dashLength = compact ? 4.5 : 6.0;
      final double gapLength = compact ? 4.5 : 6.0;
      final double period = dashLength + gapLength;
      final double offset = animate ? progress * 48.0 : 0.0;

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
    }

    final hotelRadius = compact ? 8.5 : 11.5;
    final hotelFont = compact ? 8.5 : 10.5;
    final stopRadius = compact ? 6.5 : 8.5;
    final stopFont = compact ? 7.5 : 9.0;

    for (int i = 1; i < points.length; i++) {
      _drawNode(
        canvas,
        points[i],
        stopRadius,
        FuntaColors.primaryContainer,
        '$i',
        stopFont,
      );
    }
    _drawNode(
      canvas,
      points.first,
      hotelRadius,
      FuntaColors.primary,
      'H',
      hotelFont,
    );
  }

  void _drawNode(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    String label,
    double fontSize,
  ) {
    canvas.drawCircle(
      center,
      radius + (compact ? 1.2 : 1.6),
      Paint()..color = FuntaColors.surfaceContainerLowest,
    );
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

  bool _pointsEqual(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  bool shouldRepaint(covariant _CircularRouteDiagramPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.animate != animate ||
      oldDelegate.compact != compact ||
      oldDelegate.hotelPoint != hotelPoint ||
      !_pointsEqual(oldDelegate.stopPoints, stopPoints);
}
