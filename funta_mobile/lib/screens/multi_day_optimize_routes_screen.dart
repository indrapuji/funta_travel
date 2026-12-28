import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import '../repositories/funta_api_repository.dart';
import '../services/multi_day_api_loader.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';
import 'multi_day_itinerary_result_screen.dart';

String _fmtDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  if (h == 0) return '${m}m';
  return m > 0 ? '${h}h ${m}m' : '${h}h 00m';
}

String _fmtShortDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  if (h == 0) return '${m}m';
  return m > 0 ? '${h}h ${m}m' : '${h}h';
}

String _formatWithCommas(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(s[i]);
  }
  return buf.toString();
}

enum _MultiOptimizeTransportMode { transit, cycling, walking, driving }

class _MultiTransportOptimizeConfig {
  final _MultiOptimizeTransportMode mode;
  final String headerSuffix;
  final String chipLabel;
  final IconData chipIcon;
  final String loopLabel;
  final String optimizeButtonLabel;
  final String optimizedButtonLabel;
  final String travelMetricLabel;
  final String insightTitle;
  final bool useParkingMonogram;

  const _MultiTransportOptimizeConfig({
    required this.mode,
    required this.headerSuffix,
    required this.chipLabel,
    required this.chipIcon,
    required this.loopLabel,
    required this.optimizeButtonLabel,
    required this.optimizedButtonLabel,
    required this.travelMetricLabel,
    required this.insightTitle,
    this.useParkingMonogram = false,
  });

  String loopLabelFor(String cityShort, bool isJakarta) {
    if (mode != _MultiOptimizeTransportMode.transit || isJakarta) {
      return loopLabel;
    }
    final c = cityShort.toLowerCase();
    if (c.contains('yogyakarta') || c.contains('jogja')) {
      return 'TransJogja Loop';
    }
    if (c.contains('bandung')) return 'Trans Metro Bandung';
    if (c.contains('surabaya')) return 'Suroboyo Bus Loop';
    if (c.contains('denpasar') || c.contains('bali')) {
      return 'Trans Metro Dewata';
    }
    return '$cityShort Transit Loop';
  }

  String insightTitleFor(String cityShort, bool isJakarta) {
    if (mode != _MultiOptimizeTransportMode.transit || isJakarta) {
      return insightTitle;
    }
    final c = cityShort.toLowerCase();
    if (c.contains('yogyakarta') || c.contains('jogja')) {
      return 'TransJogja & KRL Connections';
    }
    if (c.contains('bandung')) return 'Trans Metro Bandung Links';
    if (c.contains('surabaya')) return 'Suroboyo Bus Connections';
    if (c.contains('denpasar') || c.contains('bali')) {
      return 'Trans Metro Dewata Links';
    }
    return '$cityShort Transit Connections';
  }

  String insightDescription({
    required List<ActiveTripDayPlan> plans,
    required bool isJakarta,
    required String cityShort,
  }) {
    final dayCount = plans.isEmpty ? 1 : plans.length;
    final avgStops = plans.isEmpty
        ? 4
        : (plans.fold<int>(0, (s, p) => s + p.stops.length) / dayCount)
            .round()
            .clamp(1, 20);
    switch (mode) {
      case _MultiOptimizeTransportMode.transit:
        final farePerDay = isJakarta
            ? (avgStops * 3.5).round().clamp(7, 999)
            : (avgStops * 5).clamp(5, 999);
        return isJakarta
            ? 'Direct Bundaran HI MRT & Koridor 1 busway links • Est. Rp ${farePerDay}k/day transit fare • Zero parking hassle'
            : 'Connected $cityShort transit & shuttle corridors across $dayCount day${dayCount == 1 ? '' : 's'} • Est. Rp ${farePerDay}k/day fare • Zero parking hassle';
      case _MultiOptimizeTransportMode.cycling:
        return isJakarta
            ? 'Uses Sudirman–Thamrin protected bike lanes • Flat elevation • Secure bike racks at all stops'
            : 'Prioritizes calm $cityShort bike lanes • Flat elevation • Secure bike racks at all stops';
      case _MultiOptimizeTransportMode.walking:
        var minDist = double.infinity;
        var maxDist = 0.0;
        for (final p in plans) {
          if (p.distKm < minDist) minDist = p.distKm;
          if (p.distKm > maxDist) maxDist = p.distKm;
        }
        if (!minDist.isFinite || maxDist <= 0) {
          minDist = 8.6;
          maxDist = 10.5;
        }
        final minSteps =
            (((minDist * 1200) / 500).round() * 500).clamp(1000, 99000);
        final maxSteps = (((maxDist * 1100) / 500).round() * 500)
            .clamp(minSteps + 1000, 99000);
        final rangeText = minSteps == maxSteps
            ? '~${_formatWithCommas(minSteps)} steps/day'
            : '~${_formatWithCommas(minSteps)}–${_formatWithCommas(maxSteps)} steps/day';
        return isJakarta
            ? 'Connects shaded sidewalks & Thamrin skybridges • $rangeText • Zero transport fare'
            : 'Connects shaded $cityShort sidewalks & pedestrian crossings • $rangeText • Zero transport fare';
      case _MultiOptimizeTransportMode.driving:
        final parkPerDay = isJakarta ? avgStops * 10 : avgStops * 5;
        return isJakarta
            ? 'Valet & basement parking at stops • Avoids Sudirman–Thamrin odd-even windows • Est. Rp ${parkPerDay}k/day parking'
            : 'Parking spots mapped at all stops • Avoids peak $cityShort congestion windows • Est. Rp ${parkPerDay}k/day parking';
    }
  }
}

const Map<_MultiOptimizeTransportMode, _MultiTransportOptimizeConfig>
    _kMultiModeConfigs = {
  _MultiOptimizeTransportMode.transit: _MultiTransportOptimizeConfig(
    mode: _MultiOptimizeTransportMode.transit,
    headerSuffix: 'Transit',
    chipLabel: 'Transit',
    chipIcon: Icons.directions_transit_rounded,
    loopLabel: 'MRT & TransJakarta Loop',
    optimizeButtonLabel: 'Optimize Transit Routes',
    optimizedButtonLabel: 'Transit Routes Optimized!',
    travelMetricLabel: 'Transit',
    insightTitle: 'MRT & TransJakarta Connections',
  ),
  _MultiOptimizeTransportMode.cycling: _MultiTransportOptimizeConfig(
    mode: _MultiOptimizeTransportMode.cycling,
    headerSuffix: 'Cycling',
    chipLabel: 'Cycling',
    chipIcon: Icons.directions_bike_rounded,
    loopLabel: 'Bike-Lane Loop',
    optimizeButtonLabel: 'Optimize Cycling Routes',
    optimizedButtonLabel: 'Cycling Routes Optimized!',
    travelMetricLabel: 'Ride',
    insightTitle: 'Protected Bike Lanes & Racks',
  ),
  _MultiOptimizeTransportMode.walking: _MultiTransportOptimizeConfig(
    mode: _MultiOptimizeTransportMode.walking,
    headerSuffix: 'Walking',
    chipLabel: 'Walking',
    chipIcon: Icons.directions_walk_rounded,
    loopLabel: 'Shaded Walk Loop',
    optimizeButtonLabel: 'Optimize Walking Routes',
    optimizedButtonLabel: 'Walking Routes Optimized!',
    travelMetricLabel: 'Walk',
    insightTitle: 'Pedestrian Skybridges & Shade',
  ),
  _MultiOptimizeTransportMode.driving: _MultiTransportOptimizeConfig(
    mode: _MultiOptimizeTransportMode.driving,
    headerSuffix: 'Drive',
    chipLabel: 'Drive',
    chipIcon: Icons.directions_car_rounded,
    loopLabel: 'Traffic-Aware Loop',
    optimizeButtonLabel: 'Optimize Driving Routes',
    optimizedButtonLabel: 'Driving Routes Optimized!',
    travelMetricLabel: 'Drive',
    insightTitle: 'Parking & Traffic Routing',
    useParkingMonogram: true,
  ),
};

_MultiOptimizeTransportMode _resolveMultiTransportMode(String raw) {
  final value = raw.trim().toLowerCase();
  if (value.contains('driv') ||
      value.contains('car') ||
      value.contains('mobil')) {
    return _MultiOptimizeTransportMode.driving;
  }
  if (value.contains('cycl') ||
      value.contains('bike') ||
      value.contains('bicycle') ||
      value.contains('sepeda')) {
    return _MultiOptimizeTransportMode.cycling;
  }
  if (value.contains('walk') ||
      value.contains('foot') ||
      value.contains('jalan')) {
    return _MultiOptimizeTransportMode.walking;
  }
  return _MultiOptimizeTransportMode.transit;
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
    extends State<MultiDayOptimizeRoutesScreen> {
  List<ActiveTripDayPlan> _dayPlans = const [];
  List<bool> _optimizedDays = const [];
  List<String?> _dayNotes = const [];
  List<String?> _dayWarnings = const [];
  bool _allOptimizedPressed = false;
  bool _isOptimizing = false;
  bool _isLoadingPlans = false;
  int _selectedPreviewDayIndex = 0;

  String get _hotelShort {
    final part = widget.draft.hotel.split(',').first.trim();
    return part.isNotEmpty ? part : 'Thamrin Skyline Hotel';
  }

  String get _cityShort {
    final part = widget.draft.city.split(',').first.trim();
    return part.isNotEmpty ? part : 'Jakarta';
  }

  bool get _isJakarta => SmartLoopService.isJakartaContext(city: _cityShort);

  _MultiTransportOptimizeConfig get _modeConfig =>
      _kMultiModeConfigs[_resolveMultiTransportMode(widget.draft.transport)]!;

  @override
  void initState() {
    super.initState();
    if (widget.dayPlans != null && widget.dayPlans!.isNotEmpty) {
      _dayPlans = List<ActiveTripDayPlan>.from(widget.dayPlans!);
      _optimizedDays = List<bool>.filled(_dayPlans.length, false);
      _dayNotes = List<String?>.filled(_dayPlans.length, null);
      _dayWarnings = List<String?>.filled(_dayPlans.length, null);
      _runOptimizeAll(fromButton: false);
    } else {
      _loadPlansFromApi();
    }
  }

  Future<void> _loadPlansFromApi() async {
    setState(() => _isLoadingPlans = true);
    try {
      final fetched = await MultiDayApiLoader.fetchDefaultDayPlans(
        draft: widget.draft,
      );
      if (!mounted) return;
      setState(() {
        _dayPlans = fetched;
        _optimizedDays = List<bool>.filled(fetched.length, false);
        _dayNotes = List<String?>.filled(fetched.length, null);
        _dayWarnings = List<String?>.filled(fetched.length, null);
        _isLoadingPlans = false;
      });
      if (fetched.isNotEmpty) {
        _runOptimizeAll(fromButton: false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingPlans = false);
    }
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
    final cfg = _modeConfig;
    final optimizeAllLabel = _allOptimizedPressed
        ? cfg.optimizedButtonLabel
        : cfg.optimizeButtonLabel;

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
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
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
                                'Circular Daily Loop · ${cfg.headerSuffix}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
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
    final cfg = _modeConfig;
    final safeIdx = _dayPlans.isEmpty
        ? 0
        : _selectedPreviewDayIndex.clamp(0, _dayPlans.length - 1);
    final activeDay = _dayPlans.isNotEmpty ? _dayPlans[safeIdx] : null;
    final loopLabel = cfg.loopLabelFor(_cityShort, _isJakarta);
    final insightTitle = cfg.insightTitleFor(_cityShort, _isJakarta);
    final insightDesc = cfg.insightDescription(
      plans: _dayPlans,
      isJakarta: _isJakarta,
      cityShort: _cityShort,
    );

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
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 152,
                    width: double.infinity,
                    child: _isLoadingPlans || activeDay == null
                        ? Container(
                            color: const Color(0xFFEEF3F7),
                            alignment: Alignment.center,
                            child: _isLoadingPlans
                                ? const CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: FuntaColors.primary,
                                  )
                                : const Text(
                                    'No route stops yet',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                          )
                        : _OsmLoopPreviewMap(
                            hotel: widget.draft.hotel,
                            city: _cityShort,
                            dayPlan: activeDay,
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          'Start: $_hotelShort',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          loopLabel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Transport Insight Callout Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: cfg.useParkingMonogram
                      ? const Text(
                          'P',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.primary,
                            height: 1.0,
                          ),
                        )
                      : Icon(
                          cfg.chipIcon,
                          size: 19,
                          color: FuntaColors.primary,
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        insightTitle,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        insightDesc,
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.38,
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
                  Flexible(
                    child: Text(
                      buttonLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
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

  Widget _buildDayOptimizeCard(int idx) {
    final cfg = _modeConfig;
    final dp = _dayPlans[idx];
    final isOpt = _optimizedDays[idx];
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed
                                .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                cfg.chipIcon,
                                size: 12,
                                color: FuntaColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                cfg.chipLabel,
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
                    const SizedBox(height: 7),
                    Text(
                      dp.theme,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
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
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Material(
                  color: isOpt
                      ? FuntaColors.primaryFixed.withValues(alpha: 0.65)
                      : FuntaColors.primary,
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
                            size: 14,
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
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => setState(() => _selectedPreviewDayIndex = idx),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 52,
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
              child: _buildCompactLoopStrip(dp, isPreviewSelected),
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
                  label: cfg.travelMetricLabel,
                  value: _fmtShortDur(dp.transitMin),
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

  Widget _buildCompactLoopStrip(ActiveTripDayPlan dp, bool highlighted) {
    final nodes = <Widget>[
      _miniNode('H', FuntaColors.onSurface),
      for (int i = 0; i < dp.stops.length; i++) ...[
        _miniConnector(highlighted),
        _miniNode('${i + 1}', FuntaColors.primary),
      ],
      _miniConnector(highlighted),
      _miniNode('H', FuntaColors.onSurface),
    ];

    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: nodes,
        ),
      ),
    );
  }

  Widget _miniNode(String label, Color color) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          height: 1.0,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _miniConnector(bool highlighted) {
    return Container(
      width: 22,
      height: 2.5,
      color: highlighted
          ? FuntaColors.primary
          : FuntaColors.primary.withValues(alpha: 0.45),
    );
  }
}

class _OsmLoopPreviewMap extends StatefulWidget {
  final String hotel;
  final String city;
  final ActiveTripDayPlan dayPlan;

  const _OsmLoopPreviewMap({
    required this.hotel,
    required this.city,
    required this.dayPlan,
  });

  @override
  State<_OsmLoopPreviewMap> createState() => _OsmLoopPreviewMapState();
}

class _OsmLoopPreviewMapState extends State<_OsmLoopPreviewMap> {
  final MapController _mapController = MapController();
  bool _mapReady = false;

  LatLng get _hotelPoint {
    final c = SmartLoopService.resolveOriginCoords(widget.hotel, widget.city);
    return LatLng(c.lat, c.lng);
  }

  List<LatLng> get _stopPoints => widget.dayPlan.stops.map((s) {
        final c = SmartLoopService.resolveStopCoords(
          s.id,
          area: s.area,
          city: widget.city,
        );
        return LatLng(c.lat, c.lng);
      }).toList();

  @override
  void didUpdateWidget(covariant _OsmLoopPreviewMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dayPlan.day != widget.dayPlan.day ||
        oldWidget.dayPlan.stops.map((s) => s.id).join(',') !=
            widget.dayPlan.stops.map((s) => s.id).join(',')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitLoop();
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _fitLoop() {
    if (!_mapReady) return;
    final pts = <LatLng>[_hotelPoint, ..._stopPoints];
    try {
      if (pts.length <= 1) {
        _mapController.move(pts.first, 14.0);
        return;
      }
      final bounds = LatLngBounds.fromPoints(pts);
      final samePoint =
          bounds.southWest.latitude == bounds.northEast.latitude &&
              bounds.southWest.longitude == bounds.northEast.longitude;
      if (samePoint) {
        _mapController.move(pts.first, 14.0);
        return;
      }
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(26),
          maxZoom: 15.0,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final hotelPt = _hotelPoint;
    final stops = _stopPoints;
    final loopPts = <LatLng>[
      hotelPt,
      ...stops,
      if (stops.isNotEmpty) hotelPt,
    ];

    return Container(
      color: const Color(0xFFEEF3F7),
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: hotelPt,
          initialZoom: 12.6,
          minZoom: 5.0,
          maxZoom: 18.0,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
          onMapReady: () {
            _mapReady = true;
            _fitLoop();
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'id.funta.app',
            maxZoom: 19,
          ),
          if (loopPts.length >= 2)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: loopPts,
                  color: Colors.white.withValues(alpha: 0.92),
                  strokeWidth: 6.0,
                  strokeCap: StrokeCap.round,
                  strokeJoin: StrokeJoin.round,
                ),
                Polyline(
                  points: loopPts,
                  color: FuntaColors.primary.withValues(alpha: 0.88),
                  strokeWidth: 3.4,
                  strokeCap: StrokeCap.round,
                  strokeJoin: StrokeJoin.round,
                ),
              ],
            ),
          MarkerLayer(
            markers: [
              for (int i = 0; i < stops.length; i++)
                Marker(
                  point: stops[i],
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: FuntaColors.primary,
                      border: Border.all(color: Colors.white, width: 2.0),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              Marker(
                point: hotelPt,
                width: 28,
                height: 28,
                alignment: Alignment.center,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: FuntaColors.onSurface,
                    border: Border.all(color: Colors.white, width: 2.2),
                  ),
                  child: const Text(
                    'H',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.0,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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
}
