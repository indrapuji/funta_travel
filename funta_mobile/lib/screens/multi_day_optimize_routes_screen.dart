import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import '../models/multi_day_models.dart';
import '../repositories/funta_api_repository.dart';
import '../services/destination_coordinate_registry.dart';
import '../services/multi_day_api_loader.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/multi_day_formatters.dart';
import '../widgets/multi_day/funta_osm_loop_map.dart';
import '../widgets/multi_day/multi_day_shared_widgets.dart';
import 'multi_day_itinerary_result_screen.dart';

class _MultiTransportOptimizeConfig {
  final FuntaTransportKey mode;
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
    if (mode != FuntaTransportKey.transit || isJakarta) {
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
    if (mode != FuntaTransportKey.transit || isJakarta) {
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
      case FuntaTransportKey.transit:
        final farePerDay = isJakarta
            ? (avgStops * 3.5).round().clamp(7, 999)
            : (avgStops * 5).clamp(5, 999);
        return isJakarta
            ? 'Direct Bundaran HI MRT & Koridor 1 busway links • Est. Rp ${farePerDay}k/day transit fare • Zero parking hassle'
            : 'Connected $cityShort transit & shuttle corridors across $dayCount day${dayCount == 1 ? '' : 's'} • Est. Rp ${farePerDay}k/day fare • Zero parking hassle';
      case FuntaTransportKey.cycling:
        return isJakarta
            ? 'Uses Sudirman–Thamrin protected bike lanes • Flat elevation • Secure bike racks at all stops'
            : 'Prioritizes calm $cityShort bike lanes • Flat elevation • Secure bike racks at all stops';
      case FuntaTransportKey.walking:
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
            ? '~${MultiDayFormatters.formatWithCommas(minSteps)} steps/day'
            : '~${MultiDayFormatters.formatWithCommas(minSteps)}–${MultiDayFormatters.formatWithCommas(maxSteps)} steps/day';
        return isJakarta
            ? 'Connects shaded sidewalks & Thamrin skybridges • $rangeText • Zero transport fare'
            : 'Connects shaded $cityShort sidewalks & pedestrian crossings • $rangeText • Zero transport fare';
      case FuntaTransportKey.driving:
        final parkPerDay = isJakarta ? avgStops * 10 : avgStops * 5;
        return isJakarta
            ? 'Valet & basement parking at stops • Avoids Sudirman–Thamrin odd-even windows • Est. Rp ${parkPerDay}k/day parking'
            : 'Parking spots mapped at all stops • Avoids peak $cityShort congestion windows • Est. Rp ${parkPerDay}k/day parking';
    }
  }
}

const Map<FuntaTransportKey, _MultiTransportOptimizeConfig> _kMultiModeConfigs = {
  FuntaTransportKey.transit: _MultiTransportOptimizeConfig(
    mode: FuntaTransportKey.transit,
    headerSuffix: 'Transit',
    chipLabel: 'Transit',
    chipIcon: Icons.directions_transit_rounded,
    loopLabel: 'MRT & TransJakarta Loop',
    optimizeButtonLabel: 'Optimize Transit Routes',
    optimizedButtonLabel: 'Transit Routes Optimized!',
    travelMetricLabel: 'Transit',
    insightTitle: 'MRT & TransJakarta Connections',
  ),
  FuntaTransportKey.cycling: _MultiTransportOptimizeConfig(
    mode: FuntaTransportKey.cycling,
    headerSuffix: 'Cycling',
    chipLabel: 'Cycling',
    chipIcon: Icons.directions_bike_rounded,
    loopLabel: 'Bike-Lane Loop',
    optimizeButtonLabel: 'Optimize Cycling Routes',
    optimizedButtonLabel: 'Cycling Routes Optimized!',
    travelMetricLabel: 'Ride',
    insightTitle: 'Protected Bike Lanes & Racks',
  ),
  FuntaTransportKey.walking: _MultiTransportOptimizeConfig(
    mode: FuntaTransportKey.walking,
    headerSuffix: 'Walking',
    chipLabel: 'Walking',
    chipIcon: Icons.directions_walk_rounded,
    loopLabel: 'Shaded Walk Loop',
    optimizeButtonLabel: 'Optimize Walking Routes',
    optimizedButtonLabel: 'Walking Routes Optimized!',
    travelMetricLabel: 'Walk',
    insightTitle: 'Pedestrian Skybridges & Shade',
  ),
  FuntaTransportKey.driving: _MultiTransportOptimizeConfig(
    mode: FuntaTransportKey.driving,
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
  late MultiDayTripDraft _draft;
  List<ActiveTripDayPlan> _dayPlans = const [];
  List<bool> _optimizedDays = const [];
  List<String?> _dayNotes = const [];
  List<String?> _dayAdjustments = const [];
  List<String?> _dayWarnings = const [];
  List<String?> _dayReturnTimes = const [];
  List<List<Map<String, dynamic>>> _dayReplacements = const [];
  final Map<int, String?> _pinnedStartByDay = {};
  final Map<int, String?> _pinnedEndByDay = {};
  bool _allOptimizedPressed = false;
  bool _isOptimizing = false;
  bool _isLoadingPlans = false;
  int _selectedPreviewDayIndex = 0;

  String get _hotelShort =>
      MultiDayFormatters.shortHotelName(_draft.hotel);

  bool get _hasCustomEnd => (_draft.endLocation ?? '').trim().isNotEmpty;

  String get _endShort {
    final raw = (_draft.endLocation ?? '').trim();
    if (raw.isEmpty) return _hotelShort;
    final first = raw.split(',').first.trim();
    return first.isNotEmpty ? first : _hotelShort;
  }

  GeoCoord get _lastDayEndCoord => SmartLoopService.resolveEndpointCoords(
        endLocation: _draft.endLocation,
        hotel: _draft.hotel,
        city: _cityShort,
      );

  bool _isCustomEndDay(int idx) =>
      _hasCustomEnd && _dayPlans.isNotEmpty && idx == _dayPlans.length - 1;

  String get _cityShort => MultiDayFormatters.shortCityName(_draft.city);

  bool get _isJakarta => SmartLoopService.isJakartaContext(city: _cityShort);

  _MultiTransportOptimizeConfig get _modeConfig =>
      _kMultiModeConfigs[resolveMultiDayTransportKey(_draft.transport)]!;

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    if (widget.dayPlans != null && widget.dayPlans!.isNotEmpty) {
      _dayPlans = List<ActiveTripDayPlan>.from(widget.dayPlans!);
      _resetDayMetaArrays(_dayPlans.length);
      _runOptimizeAll(fromButton: false);
    } else {
      _loadPlansFromApi();
    }
  }

  void _resetDayMetaArrays(int count) {
    _optimizedDays = List<bool>.filled(count, false);
    _dayNotes = List<String?>.filled(count, null);
    _dayAdjustments = List<String?>.filled(count, null);
    _dayWarnings = List<String?>.filled(count, null);
    _dayReturnTimes = List<String?>.filled(count, null);
    _dayReplacements = List<List<Map<String, dynamic>>>.generate(
      count,
      (_) => const [],
    );
  }

  Future<void> _loadPlansFromApi() async {
    setState(() => _isLoadingPlans = true);
    try {
      final fetched = await MultiDayApiLoader.fetchDefaultDayPlans(
        draft: _draft,
      );
      if (!mounted) return;
      setState(() {
        _dayPlans = fetched;
        _resetDayMetaArrays(fetched.length);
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
      _draft.hotel,
      _draft.city,
    );
    final isLastCustom = _isCustomEndDay(idx);
    final destCoord = isLastCustom ? _lastDayEndCoord : origin;
    final destName = isLastCustom ? _endShort : _hotelShort;
    final travelMode = SmartLoopService.normalizeTravelMode(
      _draft.transport,
    );

    try {
      final result = await FuntaApiRepository.instance.computeRoute(
        origin: {
          'name': _hotelShort,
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
        optimizeWaypointOrder: true,
        departureTime: _draft.departureTime,
        tripWeekday: _draft.checkin.add(Duration(days: idx)).weekday,
        pace: _draft.pace,
        pinnedStartId: _pinnedStartByDay[idx],
        pinnedEndId: _pinnedEndByDay[idx],
        city: _cityShort,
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

      final rawClosed = result['closed_day_warnings'];
      final rawWarnings = result['opening_hour_warnings'];
      final firstClosed = (rawClosed is List &&
              rawClosed.isNotEmpty &&
              rawClosed.first is String)
          ? rawClosed.first as String
          : null;
      final firstWarning = firstClosed ??
          ((rawWarnings is List &&
                  rawWarnings.isNotEmpty &&
                  rawWarnings.first is String)
              ? rawWarnings.first as String
              : null);
      final rawAdjustments = result['schedule_adjustments'];
      final firstAdj = (rawAdjustments is List &&
              rawAdjustments.isNotEmpty &&
              rawAdjustments.first is String)
          ? rawAdjustments.first as String
          : null;
      final apiReturn = result['return_time'] as String?;
      final rawRepl = result['replacement_suggestions'];
      final replacements = rawRepl is List
          ? rawRepl.whereType<Map<String, dynamic>>().toList()
          : const <Map<String, dynamic>>[];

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
        _dayAdjustments[idx] = firstAdj;
        _dayWarnings[idx] = firstWarning;
        _dayReturnTimes[idx] = apiReturn;
        if (idx < _dayReplacements.length) {
          _dayReplacements[idx] = replacements;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _optimizedDays[idx] = true;
      });
    }
  }

  void _applyDayStopReplacement(int dayIdx, Map<String, dynamic> suggestion) {
    if (dayIdx < 0 || dayIdx >= _dayPlans.length) return;
    final targetId = (suggestion['stop_id'] as String?)?.trim();
    final suggested = suggestion['suggested'];
    if (targetId == null || suggested is! Map<String, dynamic>) return;

    final dp = _dayPlans[dayIdx];
    final stops = List<ActiveTripStop>.from(dp.stops);
    final stopIdx = stops.indexWhere((s) => s.id == targetId);
    if (stopIdx < 0) return;

    final newId = (suggested['id'] as String?)?.trim() ?? '';
    final newName = (suggested['name'] as String?)?.trim() ?? '';
    if (newId.isEmpty || newName.isEmpty) return;

    final old = stops[stopIdx];
    final catMatch = DestinationCoordinateRegistry.lookupCityItems(_cityShort)
        .where((item) => item.id.toLowerCase() == newId.toLowerCase())
        .toList();
    final catItem = catMatch.isNotEmpty ? catMatch.first : null;

    stops[stopIdx] = ActiveTripStop(
      id: newId,
      name: newName,
      area: (suggested['area'] as String?) ?? catItem?.district ?? old.area,
      durationMin: (suggested['duration_min'] as num?)?.toInt() ??
          catItem?.estimatedVisitMins ??
          old.durationMin,
      hours: (suggested['hours'] as String?) ?? catItem?.openHours ?? old.hours,
      imageAsset: ((suggested['image_asset'] as String?) ?? '').isNotEmpty
          ? suggested['image_asset'] as String
          : (catItem?.imageUrl ?? old.imageAsset),
      mapCoord: old.mapCoord,
    );

    setState(() {
      _dayPlans[dayIdx] = ActiveTripDayPlan(
        day: dp.day,
        theme: dp.theme,
        distKm: dp.distKm,
        transitMin: dp.transitMin,
        stops: stops,
      );
      if (_pinnedStartByDay[dayIdx] == targetId) {
        _pinnedStartByDay[dayIdx] = newId;
      }
      if (_pinnedEndByDay[dayIdx] == targetId) {
        _pinnedEndByDay[dayIdx] = newId;
      }
    });
    _runOptimizeDay(dayIdx);
  }

  void _openFinalDayEndpointPicker() {
    final presets = SmartLoopService.cityEndpointPresets(_cityShort);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FuntaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Final Day Drop-off Point',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'End your last day back at your hotel or directly at a station/airport.',
                  style: TextStyle(
                    fontSize: 12,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.hotel_rounded, color: FuntaColors.primary),
                  title: Text(
                    'Same Hotel ($_hotelShort)',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text('Circular daily loops', style: TextStyle(fontSize: 12)),
                  trailing: !_hasCustomEnd
                      ? const Icon(Icons.check_circle_rounded, color: FuntaColors.primary)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    setState(() {
                      _draft = _draft.copyWith(clearEndLocation: true);
                    });
                    if (_dayPlans.isNotEmpty) {
                      _runOptimizeDay(_dayPlans.length - 1);
                    }
                  },
                ),
                const Divider(height: 8),
                for (final preset in presets)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.flag_rounded, color: Color(0xFFB45309)),
                    title: Text(
                      preset.label,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    subtitle: Text(
                      'End Day ${_dayPlans.length} near departure hub',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: _draft.endLocation == preset.label
                        ? const Icon(Icons.check_circle_rounded, color: FuntaColors.primary)
                        : null,
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      setState(() {
                        _draft = _draft.copyWith(endLocation: preset.label);
                        if (_dayPlans.isNotEmpty) {
                          _selectedPreviewDayIndex = _dayPlans.length - 1;
                        }
                      });
                      if (_dayPlans.isNotEmpty) {
                        _runOptimizeDay(_dayPlans.length - 1);
                      }
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openDayPinStopSheet(int dayIdx, ActiveTripStop stop) {
    final isStart = _pinnedStartByDay[dayIdx] == stop.id;
    final isEnd = _pinnedEndByDay[dayIdx] == stop.id;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FuntaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Day ${_dayPlans[dayIdx].day} · ${stop.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Lock first or last/sunset stop while other stops optimize around it.',
                  style: TextStyle(fontSize: 12, color: FuntaColors.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.wb_sunny_rounded, color: FuntaColors.primary),
                  title: const Text('Pin as First Stop', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  trailing: isStart
                      ? const Icon(Icons.check_circle_rounded, color: FuntaColors.primary)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    setState(() {
                      _pinnedStartByDay[dayIdx] = isStart ? null : stop.id;
                      if (_pinnedEndByDay[dayIdx] == stop.id) {
                        _pinnedEndByDay[dayIdx] = null;
                      }
                    });
                    _runOptimizeDay(dayIdx);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.nights_stay_rounded, color: Color(0xFFB45309)),
                  title: const Text('Pin as Last / Sunset Stop', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  trailing: isEnd
                      ? const Icon(Icons.check_circle_rounded, color: FuntaColors.primary)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    setState(() {
                      _pinnedEndByDay[dayIdx] = isEnd ? null : stop.id;
                      if (_pinnedStartByDay[dayIdx] == stop.id) {
                        _pinnedStartByDay[dayIdx] = null;
                      }
                    });
                    _runOptimizeDay(dayIdx);
                  },
                ),
                if (isStart || isEnd)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.auto_fix_high_rounded, color: FuntaColors.onSurfaceVariant),
                    title: const Text('Auto Order (Unpin)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      setState(() {
                        if (_pinnedStartByDay[dayIdx] == stop.id) {
                          _pinnedStartByDay[dayIdx] = null;
                        }
                        if (_pinnedEndByDay[dayIdx] == stop.id) {
                          _pinnedEndByDay[dayIdx] = null;
                        }
                      });
                      _runOptimizeDay(dayIdx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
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
          draft: _draft,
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
                        : _buildOsmPreviewMap(activeDay, safeIdx),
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
                          _isCustomEndDay(safeIdx)
                              ? 'Start: $_hotelShort → End: $_endShort'
                              : 'Start: $_hotelShort',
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
                const SizedBox(height: 8),
                InkWell(
                  onTap: _openFinalDayEndpointPicker,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _hasCustomEnd
                            ? FuntaColors.primary.withValues(alpha: 0.45)
                            : FuntaColors.outlineVariant.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _hasCustomEnd ? Icons.flag_rounded : Icons.loop_rounded,
                          size: 15,
                          color: _hasCustomEnd ? const Color(0xFFB45309) : FuntaColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _hasCustomEnd
                                ? 'Final day drop-off: $_endShort'
                                : 'Final day drop-off: Same Hotel (Round-Trip)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Change',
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
                      ? const MultiDayParkingMonogram(
                          size: 18,
                          color: FuntaColors.primary,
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
    final isCustomEnd = _isCustomEndDay(idx);
    final originCoord = SmartLoopService.resolveOriginCoords(
      _draft.hotel,
      _cityShort,
    );
    final returnTime = _dayReturnTimes[idx] ??
        SmartLoopService.buildOpeningAwareSchedule(
          origin: originCoord,
          endOrigin: isCustomEnd ? _lastDayEndCoord : originCoord,
          orderedStops: dp.stops
              .map(
                (s) => (
                  id: s.id,
                  name: s.name,
                  coord: SmartLoopService.resolveStopCoords(
                    s.id,
                    area: s.area,
                    city: _cityShort,
                  ),
                  hours: s.hours,
                  durationMin: s.durationMin,
                ),
              )
              .toList(),
          travelMode: _draft.transport,
          departureMin:
              MultiDayFormatters.parseTimeMinutes(_draft.departureTime),
          tripWeekday: _draft.checkin.add(Duration(days: idx)).weekday,
        ).returnTime;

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
                      '$_hotelShort → ${dp.stops.length} stop${dp.stops.length == 1 ? '' : 's'} → ${isCustomEnd ? _endShort : 'Hotel'}',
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
              child: _buildCompactLoopStrip(
                dp,
                isPreviewSelected,
                endNodeLabel: isCustomEnd ? 'E' : 'H',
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
                  label: cfg.travelMetricLabel,
                  value: MultiDayFormatters.formatDurationCompact(dp.transitMin),
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Visit',
                  value: MultiDayFormatters.formatDurationLong(visitMin),
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: isCustomEnd ? 'Arrive' : 'Return',
                  value: returnTime,
                  valueColor: FuntaColors.primary,
                ),
              ),
            ],
          ),
          if (dp.stops.isNotEmpty) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int sIdx = 0; sIdx < dp.stops.length; sIdx++) ...[
                    if (sIdx > 0) const SizedBox(width: 6),
                    _buildDayStopPinChip(idx, sIdx, dp.stops[sIdx]),
                  ],
                ],
              ),
            ),
          ],
          if (_dayNotes[idx] != null ||
              _dayAdjustments[idx] != null ||
              _dayWarnings[idx] != null) ...[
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
                  if (_dayAdjustments[idx] != null) ...[
                    if (_dayNotes[idx] != null) const SizedBox(height: 4),
                    Text(
                      'Hours synced: ${_dayAdjustments[idx]!}',
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  ],
                  if (_dayWarnings[idx] != null) ...[
                    if (_dayNotes[idx] != null || _dayAdjustments[idx] != null)
                      const SizedBox(height: 4),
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
          if (idx < _dayReplacements.length && _dayReplacements[idx].isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildDayAutoReplaceCard(idx, _dayReplacements[idx]),
          ],
        ],
      ),
    );
  }

  Widget _buildDayStopPinChip(int dayIdx, int stopIdx, ActiveTripStop stop) {
    final isStart = _pinnedStartByDay[dayIdx] == stop.id;
    final isEnd = _pinnedEndByDay[dayIdx] == stop.id;
    final isPinned = isStart || isEnd;
    final shortName = stop.name.split('(').first.trim();
    return InkWell(
      onTap: () => _openDayPinStopSheet(dayIdx, stop),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: isStart
              ? FuntaColors.primaryFixed
              : (isEnd
                  ? const Color(0xFFFEF3C7)
                  : FuntaColors.surfaceContainerLow),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isStart
                ? FuntaColors.primary
                : (isEnd
                    ? const Color(0xFFB45309)
                    : FuntaColors.outlineVariant.withValues(alpha: 0.25)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${stopIdx + 1}. $shortName',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: isPinned ? FuntaColors.onSurface : FuntaColors.onSurfaceVariant,
              ),
            ),
            if (isPinned) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.push_pin_rounded,
                size: 11,
                color: isStart ? FuntaColors.primary : const Color(0xFFB45309),
              ),
              const SizedBox(width: 2),
              Text(
                isStart ? 'Start' : 'End',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: isStart ? FuntaColors.primary : const Color(0xFFB45309),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayAutoReplaceCard(
    int dayIdx,
    List<Map<String, dynamic>> suggestions,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_fix_high_rounded, size: 15, color: Color(0xFFB45309)),
              SizedBox(width: 6),
              Text(
                'Smart Alternative Available',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF92400E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in suggestions)
            if (item['suggested'] is Map<String, dynamic>)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item['stop_name']} → ${(item['suggested'] as Map<String, dynamic>)['name']}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF78350F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => _applyDayStopReplacement(dayIdx, item),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFB45309),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        '1-Tap Swap',
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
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
  Widget _buildCompactLoopStrip(
    ActiveTripDayPlan dp,
    bool highlighted, {
    String endNodeLabel = 'H',
  }) {
    final nodes = <Widget>[
      _miniNode('H', FuntaColors.onSurface),
      for (int i = 0; i < dp.stops.length; i++) ...[
        _miniConnector(highlighted),
        _miniNode('${i + 1}', FuntaColors.primary),
      ],
      _miniConnector(highlighted),
      _miniNode(
        endNodeLabel,
        endNodeLabel == 'H' ? FuntaColors.onSurface : const Color(0xFFB45309),
      ),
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

  Widget _buildOsmPreviewMap(ActiveTripDayPlan dayPlan, int dayIdx) {
    final hotelCoords = SmartLoopService.resolveOriginCoords(
      _draft.hotel,
      _draft.city,
    );
    final hotelPt = LatLng(hotelCoords.lat, hotelCoords.lng);
    final isCustomEnd = _isCustomEndDay(dayIdx);
    final destCoord = _lastDayEndCoord;
    final endPt = isCustomEnd ? LatLng(destCoord.lat, destCoord.lng) : null;
    final stopPts = dayPlan.stops.map((s) {
      final c = SmartLoopService.resolveStopCoords(
        s.id,
        area: s.area,
        city: _draft.city,
      );
      return LatLng(c.lat, c.lng);
    }).toList();

    final loopPts = <LatLng>[
      hotelPt,
      ...stopPts,
      if (stopPts.isNotEmpty) endPt ?? hotelPt,
    ];
    final markers = <FuntaOsmStopMarker>[
      for (int i = 0; i < dayPlan.stops.length; i++)
        FuntaOsmStopMarker(
          flatIndex: i,
          dayNumber: dayPlan.day,
          dayIndex: dayPlan.day - 1,
          stopNumber: i + 1,
          name: dayPlan.stops[i].name,
          color: FuntaColors.primary,
          point: stopPts[i],
        ),
    ];

    return FuntaOsmLoopMap(
      hotelPoint: hotelPt,
      hotelLabel: _hotelShort,
      endPoint: endPt,
      endLabel: isCustomEnd ? _endShort : null,
      loops: [FuntaOsmRouteLoop(color: FuntaColors.primary, points: loopPts)],
      stopMarkers: markers,
      fitPadding: const EdgeInsets.all(26),
      fitKey:
          'opt_${dayPlan.day}_${dayPlan.stops.map((s) => s.id).join(',')}_${isCustomEnd ? _endShort : ''}',
    );
  }
}
