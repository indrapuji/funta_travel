import 'dart:ui' show FontFeature, ImageFilter, PathMetric;

import 'package:material_ui/material_ui.dart';

import '../repositories/funta_api_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'single_day_choose_destinations_screen.dart';
import 'single_day_create_trip_screen.dart';
import 'single_day_itinerary_result_screen.dart';

String _fmtDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  if (h == 0) return '${m}m';
  return m > 0 ? '${h}h ${m}m' : '${h}h 00m';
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

enum _OptimizeTransportMode { driving, transit, cycling, walking }

class _TransportOptimizeConfig {
  final _OptimizeTransportMode mode;
  final String headerSuffix;
  final String chipLabel;
  final IconData chipIcon;
  final String loopLabel;
  final String optimizeButtonLabel;
  final String optimizedButtonLabel;
  final String travelMetricLabel;
  final double baseDistanceKm;
  final double distancePerStopKm;
  final int baseTravelMin;
  final int travelPerStopMin;
  final String insightTitle;

  const _TransportOptimizeConfig({
    required this.mode,
    required this.headerSuffix,
    required this.chipLabel,
    required this.chipIcon,
    required this.loopLabel,
    required this.optimizeButtonLabel,
    required this.optimizedButtonLabel,
    required this.travelMetricLabel,
    required this.baseDistanceKm,
    required this.distancePerStopKm,
    required this.baseTravelMin,
    required this.travelPerStopMin,
    required this.insightTitle,
  });

  String loopLabelFor(String cityShort, bool isJakarta) {
    if (mode != _OptimizeTransportMode.transit || isJakarta) {
      return loopLabel;
    }
    final c = cityShort.toLowerCase();
    if (c.contains('yogyakarta') || c.contains('jogja')) {
      return 'TransJogja Transit Loop';
    }
    if (c.contains('bandung')) return 'Trans Metro Bandung Loop';
    if (c.contains('surabaya')) return 'Suroboyo Bus Loop';
    if (c.contains('denpasar') || c.contains('bali')) {
      return 'Trans Metro Dewata Loop';
    }
    return '$cityShort Transit Loop';
  }

  String insightTitleFor(String cityShort, bool isJakarta) {
    if (mode != _OptimizeTransportMode.transit || isJakarta) {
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
    required int stopCount,
    required double distKm,
    required bool isJakarta,
    String cityShort = 'Jakarta',
  }) {
    switch (mode) {
      case _OptimizeTransportMode.driving:
        final parkEst = isJakarta ? stopCount * 10 : stopCount * 5;
        return isJakarta
            ? 'Valet & basement parking at all $stopCount stops • Avoids Sudirman–Thamrin odd-even windows • Est. Rp ${parkEst}k parking'
            : 'Parking spots mapped at all $stopCount stops • Avoids peak $cityShort congestion corridors • Est. Rp ${parkEst}k parking';
      case _OptimizeTransportMode.transit:
        final fare = isJakarta ? (stopCount * 3.5).round().clamp(7, 999) : (stopCount * 5);
        return isJakarta
            ? 'Direct Bundaran HI MRT & Koridor 1 busway links • Est. Rp ${fare}k transit fare • Zero parking hassle'
            : 'Connected $cityShort transit & shuttle corridors across $stopCount stops • Est. Rp ${fare}k fare • Zero parking hassle';
      case _OptimizeTransportMode.cycling:
        return isJakarta
            ? 'Uses Sudirman–Thamrin protected bike lanes • Flat +${stopCount * 3}m elevation • Secure bike racks at all $stopCount stops'
            : 'Prioritizes calm $cityShort bike lanes • Flat +${stopCount * 3}m elevation • Secure bike racks at all $stopCount stops';
      case _OptimizeTransportMode.walking:
        final steps = ((distKm * 1333.33) / 100).round() * 100;
        final formattedSteps = _formatWithCommas(steps < 1000 ? 1000 : steps);
        return isJakarta
            ? 'Connects shaded sidewalks & Thamrin skybridges • ~$formattedSteps steps total • Zero transport fare'
            : 'Connects shaded $cityShort sidewalks & pedestrian crossings • ~$formattedSteps steps total • Zero transport fare';
    }
  }
}

const Map<_OptimizeTransportMode, _TransportOptimizeConfig> _kModeConfigs = {
  _OptimizeTransportMode.driving: _TransportOptimizeConfig(
    mode: _OptimizeTransportMode.driving,
    headerSuffix: 'Drive',
    chipLabel: 'Driving',
    chipIcon: Icons.directions_car_rounded,
    loopLabel: 'Traffic-Aware Loop',
    optimizeButtonLabel: 'Optimize Driving Route',
    optimizedButtonLabel: 'Driving Route Optimized!',
    travelMetricLabel: 'Drive',
    baseDistanceKm: 4.8,
    distancePerStopKm: 2.4,
    baseTravelMin: 10,
    travelPerStopMin: 6,
    insightTitle: 'Parking & Traffic Routing',
  ),
  _OptimizeTransportMode.transit: _TransportOptimizeConfig(
    mode: _OptimizeTransportMode.transit,
    headerSuffix: 'Transit',
    chipLabel: 'Transit',
    chipIcon: Icons.directions_transit_rounded,
    loopLabel: 'MRT & TransJakarta Loop',
    optimizeButtonLabel: 'Optimize Transit Route',
    optimizedButtonLabel: 'Transit Route Optimized!',
    travelMetricLabel: 'Transit',
    baseDistanceKm: 4.6,
    distancePerStopKm: 2.4,
    baseTravelMin: 18,
    travelPerStopMin: 7,
    insightTitle: 'MRT & TransJakarta Connections',
  ),
  _OptimizeTransportMode.cycling: _TransportOptimizeConfig(
    mode: _OptimizeTransportMode.cycling,
    headerSuffix: 'Cycling',
    chipLabel: 'Cycling',
    chipIcon: Icons.directions_bike_rounded,
    loopLabel: 'Bike-Lane Loop',
    optimizeButtonLabel: 'Optimize Cycling Route',
    optimizedButtonLabel: 'Cycling Route Optimized!',
    travelMetricLabel: 'Ride',
    baseDistanceKm: 4.4,
    distancePerStopKm: 2.2,
    baseTravelMin: 16,
    travelPerStopMin: 9,
    insightTitle: 'Protected Bike Lanes & Racks',
  ),
  _OptimizeTransportMode.walking: _TransportOptimizeConfig(
    mode: _OptimizeTransportMode.walking,
    headerSuffix: 'Walking',
    chipLabel: 'Walking',
    chipIcon: Icons.directions_walk_rounded,
    loopLabel: 'Shaded Walk Loop',
    optimizeButtonLabel: 'Optimize Walking Route',
    optimizedButtonLabel: 'Walking Route Optimized!',
    travelMetricLabel: 'Walk',
    baseDistanceKm: 2.4,
    distancePerStopKm: 1.8,
    baseTravelMin: 15,
    travelPerStopMin: 25,
    insightTitle: 'Pedestrian Skybridges & Shade',
  ),
};

_OptimizeTransportMode _resolveTransportMode(String raw) {
  final value = raw.trim().toLowerCase();
  if (value.contains('driv') ||
      value.contains('car') ||
      value.contains('mobil')) {
    return _OptimizeTransportMode.driving;
  }
  if (value.contains('cycl') ||
      value.contains('bike') ||
      value.contains('bicycle') ||
      value.contains('sepeda')) {
    return _OptimizeTransportMode.cycling;
  }
  if (value.contains('walk') ||
      value.contains('foot') ||
      value.contains('jalan')) {
    return _OptimizeTransportMode.walking;
  }
  return _OptimizeTransportMode.transit;
}

class SingleDayOptimizeRouteScreen extends StatefulWidget {
  final SingleDayTripDraft draft;
  final List<SingleDayDestinationItem> selectedStops;
  final VoidCallback? onBack;
  final ValueChanged<List<SingleDayDestinationItem>>? onContinue;

  const SingleDayOptimizeRouteScreen({
    super.key,
    required this.draft,
    required this.selectedStops,
    this.onBack,
    this.onContinue,
  });

  @override
  State<SingleDayOptimizeRouteScreen> createState() =>
      _SingleDayOptimizeRouteScreenState();
}

class _SingleDayOptimizeRouteScreenState
    extends State<SingleDayOptimizeRouteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dashController;
  late List<SingleDayDestinationItem> _stops;
  bool _optimized = false;
  bool _optimizePressed = false;
  bool _isComputing = false;
  double? _apiDistanceKm;
  int? _apiTransitMin;
  String? _trafficNote;
  String? _firstTransitHint;
  List<String> _openingWarnings = const [];

  String get _hotelShort {
    final part = widget.draft.hotel.split(',').first.trim();
    return part.isNotEmpty ? part : 'Thamrin Skyline Hotel';
  }

  String get _cityShort {
    final part = widget.draft.city.split(',').first.trim();
    if (part.isNotEmpty) return part;
    return SmartLoopService.inferCityFromContext(
      hotel: widget.draft.hotel,
      tripName: widget.draft.tripName,
      stopIds: _stops.map((s) => s.id).toList(),
    );
  }

  bool get _isJakarta => SmartLoopService.isJakartaContext(city: _cityShort);

  String get _loopTitle =>
      _isJakarta ? 'Central Jakarta Loop' : 'Central $_cityShort Loop';

  _TransportOptimizeConfig get _modeCfg =>
      _kModeConfigs[_resolveTransportMode(widget.draft.transport)]!;

  @override
  void initState() {
    super.initState();
    _dashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _stops = widget.selectedStops.isNotEmpty
        ? List<SingleDayDestinationItem>.from(widget.selectedStops)
        : kSingleDayJakartaCatalog.take(4).toList();
    _runSmartLoopOptimization(fromButton: false);
  }

  @override
  void dispose() {
    _dashController.dispose();
    super.dispose();
  }

  int get _stopCount => _stops.length;

  double get _distKm =>
      _apiDistanceKm ??
      (_modeCfg.baseDistanceKm + _stopCount * _modeCfg.distancePerStopKm);

  int get _transitMin =>
      _apiTransitMin ??
      (_modeCfg.baseTravelMin + _stopCount * _modeCfg.travelPerStopMin);

  int get _visitMin =>
      _stops.fold<int>(0, (sum, s) => sum + s.durationMin);

  String get _departureTimeString {
    final hh = widget.draft.departureTime.hour.toString().padLeft(2, '0');
    final mm = widget.draft.departureTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String get _returnTimeFormatted {
    final startMins = widget.draft.departureTime.hour * 60 +
        widget.draft.departureTime.minute;
    final endMins = (startMins + _transitMin + _visitMin) % (24 * 60);
    final hh = (endMins ~/ 60).toString().padLeft(2, '0');
    final mm = (endMins % 60).toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _runSmartLoopOptimization({required bool fromButton}) async {
    if (_isComputing || _stops.isEmpty) return;
    setState(() => _isComputing = true);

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
        waypoints: _stops.map((s) {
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
        departureTime: _departureTimeString,
      );
      if (!mounted) return;

      final orderRaw = result['optimized_waypoint_order'];
      final reordered = <SingleDayDestinationItem>[];
      if (orderRaw is List && orderRaw.length == _stops.length) {
        for (final idx in orderRaw) {
          final i = (idx as num).toInt();
          if (i >= 0 && i < _stops.length) {
            reordered.add(_stops[i]);
          }
        }
      }

      final legs = result['legs'];
      String? transitHint;
      if (legs is List) {
        for (final leg in legs) {
          if (leg is Map<String, dynamic> && leg['transit_hint'] is String) {
            transitHint = leg['transit_hint'] as String;
            break;
          }
        }
      }

      final rawWarnings = result['opening_hour_warnings'];
      final warnings = rawWarnings is List
          ? rawWarnings.whereType<String>().toList()
          : const <String>[];

      setState(() {
        if (reordered.length == _stops.length) {
          _stops = reordered;
        }
        _apiDistanceKm = (result['distance_km'] as num?)?.toDouble();
        final seconds = (result['duration_seconds'] as num?)?.toInt();
        if (seconds != null && seconds > 0) {
          _apiTransitMin = (seconds / 60).round();
        }
        _trafficNote = result['traffic_note'] as String?;
        _firstTransitHint = transitHint;
        _openingWarnings = warnings;
        _optimized = true;
        if (fromButton) _optimizePressed = true;
        _isComputing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isComputing = false;
        if (fromButton) {
          _optimized = true;
          _optimizePressed = true;
        }
      });
    }
  }

  void _handleOptimizePressed() {
    _runSmartLoopOptimization(fromButton: true);
  }

  void _handleViewItinerary() {
    if (widget.onContinue != null) {
      widget.onContinue!.call(_stops);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SingleDayItineraryResultScreen(
          draft: widget.draft,
          selectedStops: _stops,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final optimizeLabel = _optimizePressed
        ? _modeCfg.optimizedButtonLabel
        : _modeCfg.optimizeButtonLabel;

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
                                    tooltip: 'Back to Destinations',
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      const Text(
                                        'Optimize Your Route',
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
                                        'Circular 1-Day Loop · ${_modeCfg.headerSuffix}',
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
                                    '3 / 4',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onPrimaryFixedVariant,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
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
              ),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 128),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildRouteOptimizationCard(optimizeLabel),
                          const SizedBox(height: 16),
                          _buildSummaryCard(),
                        ],
                      ),
                    ),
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
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: FuntaColors.surface.withValues(alpha: 0.95),
                    border: Border(
                      top: BorderSide(
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.25),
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
                              onPressed: _handleViewItinerary,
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
                                    'View 1-Day Itinerary',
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteOptimizationCard(String buttonLabel) {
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
                      painter: _CircularSingleDayRoutePainter(
                        progress: _dashController.value,
                        stopCount: _stopCount,
                      ),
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
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: Text(
                          _modeCfg.loopLabelFor(_cityShort, _isJakarta),
                          maxLines: 2,
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.35,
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
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _handleOptimizePressed,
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
                      fontSize: 16,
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

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _optimized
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _modeCfg.chipIcon,
                            size: 13,
                            color: FuntaColors.onPrimaryFixedVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _modeCfg.chipLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _loopTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$_hotelShort → $_stopCount stop${_stopCount == 1 ? '' : 's'} → Hotel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 15,
                        color: FuntaColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Optimized',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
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
                  value: '${_distKm.toStringAsFixed(1)} km',
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: _modeCfg.travelMetricLabel,
                  value: _fmtDur(_transitMin),
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Visit',
                  value: _fmtDur(_visitMin),
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Return',
                  value: _returnTimeFormatted,
                  valueColor: FuntaColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: _buildInsightIcon(_modeCfg.mode),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _modeCfg.insightTitleFor(_cityShort, _isJakarta),
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _modeCfg.insightDescription(
                          stopCount: _stopCount,
                          distKm: _distKm,
                          isJakarta: _isJakarta,
                          cityShort: _cityShort,
                        ),
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.48,
                          fontWeight: FontWeight.w500,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      if (_firstTransitHint != null || _trafficNote != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _firstTransitHint ?? _trafficNote!,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ],
                      if (_openingWarnings.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Hours check: ${_openingWarnings.first}',
                          style: const TextStyle(
                            fontSize: 11,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightIcon(_OptimizeTransportMode mode) {
    switch (mode) {
      case _OptimizeTransportMode.driving:
        return const Text(
          'P',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: FuntaColors.primary,
            height: 1.0,
          ),
        );
      case _OptimizeTransportMode.transit:
        return const Icon(
          Icons.directions_transit_rounded,
          size: 20,
          color: FuntaColors.primary,
        );
      case _OptimizeTransportMode.cycling:
        return const Icon(
          Icons.directions_bike_rounded,
          size: 20,
          color: FuntaColors.primary,
        );
      case _OptimizeTransportMode.walking:
        return const CustomPaint(
          size: Size(20, 20),
          painter: _FootprintsIconPainter(color: FuntaColors.primary),
        );
    }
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
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularSingleDayRoutePainter extends CustomPainter {
  final double progress;
  final int stopCount;

  const _CircularSingleDayRoutePainter({
    required this.progress,
    required this.stopCount,
  });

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

    final metrics = path.computeMetrics().toList();
    for (final PathMetric metric in metrics) {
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

    if (stopCount == 4) {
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
    } else if (metrics.isNotEmpty) {
      final totalLen = metrics.first.length;
      final clampedStops = stopCount.clamp(1, 8);
      for (int i = 0; i < clampedStops; i++) {
        final fraction = (i + 1) / (clampedStops + 1);
        final tangent = metrics.first.getTangentForOffset(totalLen * fraction);
        if (tangent != null) {
          _drawNode(
            canvas,
            tangent.position,
            8,
            FuntaColors.primaryContainer,
            '${i + 1}',
            9,
          );
        }
      }
    }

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
  bool shouldRepaint(covariant _CircularSingleDayRoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.stopCount != stopCount;
}

class _FootprintsIconPainter extends CustomPainter {
  final Color color;

  const _FootprintsIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Left footprint
    canvas.save();
    canvas.translate(8.5, 8.5);
    canvas.rotate(-0.24);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 5.4, height: 8.2),
      paint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(9.6, 14.6);
    canvas.rotate(-0.17);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 3.4, height: 3.6),
      paint,
    );
    canvas.restore();

    // Right footprint
    canvas.save();
    canvas.translate(15.5, 11.5);
    canvas.rotate(0.24);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 5.4, height: 8.2),
      paint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(14.4, 17.6);
    canvas.rotate(0.17);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 3.4, height: 3.6),
      paint,
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FootprintsIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
