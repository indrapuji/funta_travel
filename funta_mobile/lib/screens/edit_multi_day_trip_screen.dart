import 'dart:async';
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../repositories/destination_repository.dart';
import '../services/multi_day_api_loader.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';

const Color _kInverseSurface = Color(0xFF2F2F42);
const int _kMinDurationMin = 30;
const int _kMaxDurationMin = 240;
const int _kDurationStep = 15;

class _TransportModeOption {
  final String value;
  final String shortLabel;
  final String label;
  final String hint;
  final IconData icon;

  const _TransportModeOption({
    required this.value,
    required this.shortLabel,
    required this.label,
    required this.hint,
    required this.icon,
  });
}

const List<_TransportModeOption> _kTransportOptions = [
  _TransportModeOption(
    value: 'Driving',
    shortLabel: 'Drive',
    label: 'Driving',
    hint: 'Parking & traffic-aware loops',
    icon: Icons.directions_car_rounded,
  ),
  _TransportModeOption(
    value: 'Public Transportation',
    shortLabel: 'Transit',
    label: 'Transit',
    hint: 'MRT & busway connections',
    icon: Icons.directions_transit_rounded,
  ),
  _TransportModeOption(
    value: 'Cycling',
    shortLabel: 'Cycling',
    label: 'Cycling',
    hint: 'Protected bike-lane loops',
    icon: Icons.directions_bike_rounded,
  ),
  _TransportModeOption(
    value: 'Walking',
    shortLabel: 'Walking',
    label: 'Walking',
    hint: 'Shaded pedestrian loops',
    icon: Icons.directions_walk_rounded,
  ),
];

class EditMultiDayTripResult {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan> dayPlans;

  const EditMultiDayTripResult({
    required this.draft,
    required this.dayPlans,
  });
}

class _EditableDayPlan {
  final int day;
  final String theme;
  double distKm;
  int transitMin;
  final List<ActiveTripStop> stops;

  _EditableDayPlan({
    required this.day,
    required this.theme,
    required this.distKm,
    required this.transitMin,
    required this.stops,
  });
}

const List<ActiveTripDayPlan> _kDefaultEditDayPlans = [
  ActiveTripDayPlan(
    day: 1,
    theme: 'Central & Heritage',
    distKm: 12.4,
    transitMin: 42,
    stops: [
      ActiveTripStop(
        id: 'monas',
        name: 'Monas (National Monument)',
        area: 'Gambir, Central Jakarta',
        durationMin: 90,
        hours: '08:00–16:00',
        imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
        mapCoord: Offset(188, 182),
      ),
      ActiveTripStop(
        id: 'istiqlal',
        name: 'Istiqlal Mosque',
        area: 'Jl. Taman Wijaya Kusuma',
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
        area: 'Jl. M.H. Thamrin',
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
    distKm: 19.6,
    transitMin: 68,
    stops: [
      ActiveTripStop(
        id: 'kota-tua',
        name: 'Kota Tua (Old Town)',
        area: 'Pinangsia, West Jakarta',
        durationMin: 120,
        hours: '08:00–21:00',
        imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
        mapCoord: Offset(158, 108),
      ),
      ActiveTripStop(
        id: 'glodok',
        name: 'Glodok Chinatown',
        area: 'Pancoran, West Jakarta',
        durationMin: 90,
        hours: '09:00–21:00',
        imageAsset:
            'assets/images/dest_kuliner_blok_m_jakarta_1797754548990.jpg',
        mapCoord: Offset(164, 138),
      ),
      ActiveTripStop(
        id: 'museum-macan',
        name: 'Museum MACAN',
        area: 'Kebon Jeruk, West Jakarta',
        durationMin: 90,
        hours: '10:00–18:00',
        imageAsset: 'assets/images/dest_museum_macan_jakarta_1797754545183.jpg',
        mapCoord: Offset(82, 218),
      ),
      ActiveTripStop(
        id: 'ancol',
        name: 'Ancol Dreamland',
        area: 'Pademangan, North Jakarta',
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
    distKm: 28.4,
    transitMin: 92,
    stops: [
      ActiveTripStop(
        id: 'taman-mini',
        name: 'Taman Mini Indonesia',
        area: 'Cipayung, East Jakarta',
        durationMin: 150,
        hours: '06:00–18:00',
        imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
        mapCoord: Offset(305, 385),
      ),
      ActiveTripStop(
        id: 'ragunan',
        name: 'Ragunan Zoo & Park',
        area: 'Pasar Minggu, South Jakarta',
        durationMin: 120,
        hours: '07:00–16:00',
        imageAsset: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
        mapCoord: Offset(195, 425),
      ),
      ActiveTripStop(
        id: 'gbk-senayan',
        name: 'Senayan & GBK Park',
        area: 'Jl. Asia Afrika, Senayan',
        durationMin: 90,
        hours: '06:00–22:00',
        imageAsset:
            'assets/images/dest_hutan_kota_plataran_jakarta_1797754546790.jpg',
        mapCoord: Offset(145, 312),
      ),
      ActiveTripStop(
        id: 'pik-cove',
        name: 'PIK Avenue & Cove',
        area: 'Pantai Indah Kapuk',
        durationMin: 90,
        hours: '10:00–22:00',
        imageAsset:
            'assets/images/dest_cove_batavia_pik_jakarta_1797754573345.jpg',
        mapCoord: Offset(75, 74),
      ),
    ],
  ),
];

class EditMultiDayTripScreen extends StatefulWidget {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan>? dayPlans;
  final ValueChanged<EditMultiDayTripResult>? onReoptimize;

  const EditMultiDayTripScreen({
    super.key,
    required this.draft,
    this.dayPlans,
    this.onReoptimize,
  });

  @override
  State<EditMultiDayTripScreen> createState() => _EditMultiDayTripScreenState();
}

class _EditMultiDayTripScreenState extends State<EditMultiDayTripScreen> {
  late String _departureTime;
  late String _transport;
  late List<_EditableDayPlan> _days;
  final Set<int> _reoptimizedDayIndices = <int>{};
  final Map<int, Timer> _doneTimers = <int, Timer>{};

  @override
  void initState() {
    super.initState();
    _departureTime = _normalizeTime(widget.draft.departureTime);
    _transport = _normalizeTransport(widget.draft.transport);
    if (widget.dayPlans != null && widget.dayPlans!.isNotEmpty) {
      _days = _wrapEditablePlans(widget.dayPlans!);
    } else {
      _days = const [];
      _loadDefaultPlansFromApi();
    }
  }

  List<_EditableDayPlan> _wrapEditablePlans(List<ActiveTripDayPlan> source) {
    return source
        .map(
          (dp) => _EditableDayPlan(
            day: dp.day,
            theme: dp.theme,
            distKm: dp.distKm,
            transitMin: dp.transitMin,
            stops: List<ActiveTripStop>.from(dp.stops),
          ),
        )
        .toList();
  }

  Future<void> _loadDefaultPlansFromApi() async {
    try {
      final fetched = await MultiDayApiLoader.fetchDefaultDayPlans(
        draft: widget.draft,
      );
      if (!mounted || fetched.isEmpty) return;
      setState(() {
        _days = _wrapEditablePlans(fetched);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _days = _wrapEditablePlans(_kDefaultEditDayPlans);
      });
    }
  }

  @override
  void dispose() {
    for (final timer in _doneTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  String _normalizeTime(String raw) {
    final trimmed = raw.trim();
    final parts = trimmed.split(':');
    if (parts.length == 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
      }
    }
    return '08:00';
  }

  String _normalizeTransport(String raw) {
    for (final option in _kTransportOptions) {
      if (option.value == raw) return option.value;
    }
    final lower = raw.toLowerCase();
    if (lower.contains('driv') || lower.contains('car')) return 'Driving';
    if (lower.contains('walk')) return 'Walking';
    if (lower.contains('cycl') || lower.contains('bike')) return 'Cycling';
    return 'Public Transportation';
  }

  String get _inferredCity {
    final first = widget.draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: widget.draft.hotel,
      tripName: widget.draft.tripName,
      stopIds: _days.expand((d) => d.stops.map((s) => s.id)).toList(),
    );
  }

  String get _shortHotelName {
    final raw = widget.draft.hotel.trim();
    if (raw.isEmpty) return 'Thamrin Skyline Hotel';
    final first = raw.split(',').first.trim();
    return first.isEmpty ? 'Thamrin Skyline Hotel' : first;
  }

  _TransportModeOption get _currentTransportOption {
    for (final option in _kTransportOptions) {
      if (option.value == _transport) return option;
    }
    return _kTransportOptions[1];
  }

  String _formatDuration(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  int _departureMinutes() {
    final parts = _departureTime.split(':');
    final h = int.tryParse(parts[0]) ?? 8;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return h * 60 + m;
  }

  void _optimizeDayPlan(_EditableDayPlan dayPlan) {
    if (dayPlan.stops.isEmpty) {
      dayPlan.distKm = 0.0;
      dayPlan.transitMin = 0;
      return;
    }

    final city = _inferredCity;
    final origin = SmartLoopService.resolveOriginCoords(
      widget.draft.hotel,
      city,
    );
    final travelMode = SmartLoopService.normalizeTravelMode(_transport);
    final depMin = _departureMinutes();

    final coords = dayPlan.stops
        .map(
          (s) => SmartLoopService.resolveStopCoords(
            s.id,
            area: s.area,
            city: city,
          ),
        )
        .toList();
    final hoursList = dayPlan.stops.map((s) => s.hours).toList();
    final order = SmartLoopService.optimizeLoopIndices(
      origin: origin,
      coords: coords,
      hoursList: hoursList,
      departureMin: depMin,
    );

    final orderedStops = order.map((idx) => dayPlan.stops[idx]).toList();
    final orderedCoords = order.map((idx) => coords[idx]).toList();
    dayPlan.stops
      ..clear()
      ..addAll(orderedStops);

    final metrics = SmartLoopService.estimateLoopMetrics(
      origin: origin,
      coords: orderedCoords,
      travelMode: travelMode,
      departureMin: depMin,
    );
    dayPlan.distKm = metrics.distKm;
    dayPlan.transitMin = metrics.transitMin;
  }

  Future<void> _pickDepartureTime({VoidCallback? onUpdated}) async {
    final parts = _departureTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _departureTime =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    });
    onUpdated?.call();
  }

  Future<void> _openTripSettingsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: _kInverseSurface.withValues(alpha: 0.45),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              top: false,
              child: Center(
                heightFactor: 1.0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainerLowest,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border(
                        top: BorderSide(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: FuntaColors.outlineVariant
                                    .withValues(alpha: 0.50),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Trip Settings',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    Navigator.of(sheetContext).pop(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Daily Departure',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.22,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Material(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: () => _pickDepartureTime(
                                onUpdated: () => setSheetState(() {}),
                              ),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                height: 46,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: FuntaColors.outlineVariant
                                        .withValues(alpha: 0.30),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule_rounded,
                                      size: 18,
                                      color: FuntaColors.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _departureTime,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      'Change',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Transport Mode',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.22,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 2.35,
                            children: [
                              for (final opt in _kTransportOptions)
                                _buildModeChoiceTile(
                                  option: opt,
                                  selected: _transport == opt.value,
                                  onTap: () {
                                    setState(() {
                                      _transport = opt.value;
                                      _reoptimizedDayIndices.clear();
                                    });
                                    setSheetState(() {});
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Add Destinations',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.22,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (int i = 0; i < _days.length; i++) ...[
                            Material(
                              color: FuntaColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                onTap: () async {
                                  Navigator.of(sheetContext).pop();
                                  await _openAddStopsSheet(i);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FuntaColors.primary
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'Day ${_days[i].day}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _days[i].theme,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${_days[i].stops.length} stops',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 18,
                                        color: FuntaColors.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (i < _days.length - 1) const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              onPressed: () => Navigator.of(sheetContext).pop(),
                              style: FilledButton.styleFrom(
                                backgroundColor: FuntaColors.primary,
                                foregroundColor: FuntaColors.onPrimary,
                                shape: const StadiumBorder(),
                              ),
                              child: const Text(
                                'Done',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModeChoiceTile({
    required _TransportModeOption option,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected
          ? FuntaColors.primaryFixed.withValues(alpha: 0.75)
          : FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? FuntaColors.primary
                  : FuntaColors.outlineVariant.withValues(alpha: 0.25),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? FuntaColors.primary
                      : FuntaColors.surfaceContainerLowest,
                ),
                child: Icon(
                  option.icon,
                  size: 16,
                  color: selected
                      ? FuntaColors.onPrimary
                      : FuntaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.shortLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? FuntaColors.primary
                            : FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      option.hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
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
      ),
    );
  }

  Future<void> _openMoveStopSheet(int dayIdx, int stopIdx) async {
    if (_days.length <= 1) return;
    final stop = _days[dayIdx].stops[stopIdx];
    final targetDayIdx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: _kInverseSurface.withValues(alpha: 0.45),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                decoration: const BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Move "${stop.name}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (int d = 0; d < _days.length; d++)
                      if (d != dayIdx) ...[
                        Material(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: () => Navigator.of(sheetContext).pop(d),
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.drive_file_move_outlined,
                                    size: 18,
                                    color: FuntaColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Move to Day ${_days[d].day} · ${_days[d].theme}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (targetDayIdx == null || !mounted) return;
    _moveStopToDay(dayIdx, stopIdx, targetDayIdx);
  }

  void _adjustStopDuration(int dayIdx, int stopIdx, int delta) {
    final stop = _days[dayIdx].stops[stopIdx];
    final nextMin = (stop.durationMin + delta).clamp(
      _kMinDurationMin,
      _kMaxDurationMin,
    );
    if (nextMin == stop.durationMin) return;

    setState(() {
      _days[dayIdx].stops[stopIdx] = ActiveTripStop(
        id: stop.id,
        name: stop.name,
        area: stop.area,
        durationMin: nextMin,
        hours: stop.hours,
        imageAsset: stop.imageAsset,
        mapCoord: stop.mapCoord,
      );
      _reoptimizedDayIndices.remove(dayIdx);
    });
  }

  void _removeStop(int dayIdx, int stopIdx) {
    setState(() {
      _days[dayIdx].stops.removeAt(stopIdx);
      _reoptimizedDayIndices.remove(dayIdx);
    });
  }

  void _moveStopToDay(int fromDayIdx, int stopIdx, int toDayIdx) {
    if (fromDayIdx == toDayIdx) return;
    if (fromDayIdx < 0 ||
        fromDayIdx >= _days.length ||
        toDayIdx < 0 ||
        toDayIdx >= _days.length) {
      return;
    }
    if (stopIdx < 0 || stopIdx >= _days[fromDayIdx].stops.length) return;

    final movedStop = _days[fromDayIdx].stops[stopIdx];
    setState(() {
      _days[fromDayIdx].stops.removeAt(stopIdx);
      final alreadyInTarget =
          _days[toDayIdx].stops.any((s) => s.id == movedStop.id);
      if (!alreadyInTarget) {
        _days[toDayIdx].stops.add(movedStop);
      }
      _reoptimizedDayIndices.remove(fromDayIdx);
      _reoptimizedDayIndices.remove(toDayIdx);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Moved "${movedStop.name}" to Day ${_days[toDayIdx].day}.',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openAddStopsSheet(int dayIdx) async {
    if (dayIdx < 0 || dayIdx >= _days.length) return;
    final dayPlan = _days[dayIdx];
    final currentStops = List<ActiveTripStop>.from(dayPlan.stops);
    final selectedIds = currentStops.map((s) => s.id).toSet();

    final scheduledElsewhere = <String, int>{};
    for (int d = 0; d < _days.length; d++) {
      if (d == dayIdx) continue;
      for (final s in _days[d].stops) {
        scheduledElsewhere[s.id] = _days[d].day;
      }
    }

    final legacyCatalog = <ActiveTripStop>[
      for (final dp in _kDefaultEditDayPlans) ...dp.stops,
    ];

    final updatedStops = await showModalBottomSheet<List<ActiveTripStop>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: _kInverseSurface.withValues(alpha: 0.45),
      builder: (_) => _AddMultiDayStopsSheet(
        city: _inferredCity,
        dayNumber: dayPlan.day,
        currentDayStops: currentStops,
        selectedIds: selectedIds,
        scheduledElsewhere: scheduledElsewhere,
        legacyJakartaStops: legacyCatalog,
      ),
    );

    if (updatedStops == null || !mounted) return;
    setState(() {
      dayPlan.stops
        ..clear()
        ..addAll(updatedStops);
      _reoptimizedDayIndices.remove(dayIdx);
    });
  }

  void _handleReoptimizeDay(int dayIdx) {
    _doneTimers[dayIdx]?.cancel();
    setState(() {
      _optimizeDayPlan(_days[dayIdx]);
      _reoptimizedDayIndices.add(dayIdx);
    });
    _doneTimers[dayIdx] = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _reoptimizedDayIndices.remove(dayIdx);
      });
    });
  }

  Future<void> _openConfirmDialog() async {
    final totalStops = _days.fold<int>(0, (sum, d) => sum + d.stops.length);
    if (totalStops == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please keep at least 1 destination in your multi-day trip.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: _kInverseSurface.withValues(alpha: 0.60),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: FuntaColors.primaryFixed,
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          size: 22,
                          color: FuntaColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Re-optimize Entire Trip?',
                              style: TextStyle(
                                fontSize: 18,
                                height: 24 / 18,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'FUNTA will recalculate the fastest ${_currentTransportOption.shortLabel.toLowerCase()} circular routes from $_shortHotelName across all days.',
                              style: const TextStyle(
                                fontSize: 13,
                                height: 18 / 13,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => Navigator.of(dialogContext).pop(false),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 16,
                              ),
                              child: Text(
                                'Cancel',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 18 / 13,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Material(
                          color: FuntaColors.primary,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => Navigator.of(dialogContext).pop(true),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 16,
                              ),
                              child: Text(
                                'Re-optimize',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 18 / 13,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onPrimary,
                                ),
                              ),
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
        );
      },
    );

    if (confirmed != true || !mounted) return;

    for (final day in _days) {
      _optimizeDayPlan(day);
    }

    final updatedDraft = widget.draft.copyWith(
      departureTime: _departureTime,
      transport: _transport,
    );
    final updatedPlans = _days
        .map(
          (dp) => ActiveTripDayPlan(
            day: dp.day,
            theme: dp.theme,
            distKm: dp.distKm,
            transitMin: dp.transitMin,
            stops: List<ActiveTripStop>.unmodifiable(dp.stops),
          ),
        )
        .toList();

    final result = EditMultiDayTripResult(
      draft: updatedDraft,
      dayPlans: updatedPlans,
    );

    if (widget.onReoptimize != null) {
      widget.onReoptimize!(result);
      return;
    }

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              _buildStickyHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < _days.length; i++) ...[
                            _buildDayCard(i, _days[i]),
                            if (i < _days.length - 1)
                              const SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildFloatingBottomCta(),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Transform.translate(
                        offset: const Offset(-8, 0),
                        child: Tooltip(
                          message: 'Back to Itinerary',
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.of(context).maybePop(),
                              customBorder: const CircleBorder(),
                              hoverColor: FuntaColors.surfaceContainerLow,
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 22,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Edit Trip',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                height: 22 / 16,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            Text(
                              '${widget.draft.tripName} · ${_currentTransportOption.shortLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                height: 14 / 11,
                                letterSpacing: 0.22,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(8, 0),
                        child: Tooltip(
                          message: 'Trip Settings',
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: _openTripSettingsSheet,
                              customBorder: const CircleBorder(),
                              hoverColor: FuntaColors.surfaceContainerLow,
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.tune_rounded,
                                  size: 20,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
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
    );
  }

  Widget _buildDayCard(int dayIdx, _EditableDayPlan dayPlan) {
    final isDone = _reoptimizedDayIndices.contains(dayIdx);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.20),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Day ${dayPlan.day}',
                        style: const TextStyle(
                          fontSize: 11,
                          height: 14 / 11,
                          letterSpacing: 0.22,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dayPlan.theme,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 22 / 16,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: FuntaColors.primaryFixed,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => _handleReoptimizeDay(dayIdx),
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDone ? Icons.check_rounded : Icons.bolt_rounded,
                          size: 14,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isDone ? 'Done' : 'Re-optimize',
                          style: const TextStyle(
                            fontSize: 11,
                            height: 14 / 11,
                            letterSpacing: 0.22,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimaryFixedVariant,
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
          if (dayPlan.stops.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'No stops left for this day.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            )
          else
            Column(
              children: [
                for (int sIdx = 0; sIdx < dayPlan.stops.length; sIdx++) ...[
                  _buildStopRow(dayIdx, sIdx, dayPlan.stops[sIdx]),
                  if (sIdx < dayPlan.stops.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStopRow(int dayIdx, int stopIdx, ActiveTripStop stop) {
    final canDecrease = stop.durationMin > _kMinDurationMin;
    final canIncrease = stop.durationMin < _kMaxDurationMin;

    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onLongPress:
            _days.length > 1 ? () => _openMoveStopSheet(dayIdx, stopIdx) : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Open ${stop.hours}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 14 / 11,
                        letterSpacing: 0.22,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _durationStepButton(
                icon: Icons.remove_rounded,
                tooltip: 'Decrease duration',
                enabled: canDecrease,
                onTap: () =>
                    _adjustStopDuration(dayIdx, stopIdx, -_kDurationStep),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 52,
                child: Text(
                  _formatDuration(stop.durationMin),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 15 / 12,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _durationStepButton(
                icon: Icons.add_rounded,
                tooltip: 'Increase duration',
                enabled: canIncrease,
                onTap: () =>
                    _adjustStopDuration(dayIdx, stopIdx, _kDurationStep),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'Remove ${stop.name}',
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => _removeStop(dayIdx, stopIdx),
                    customBorder: const CircleBorder(),
                    hoverColor: FuntaColors.errorContainer,
                    splashColor: FuntaColors.errorContainer,
                    child: const SizedBox(
                      width: 28,
                      height: 28,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _durationStepButton({
    required IconData icon,
    required String tooltip,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: FuntaColors.surfaceContainerLowest,
        shape: CircleBorder(
          side: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.30),
          ),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              icon,
              size: 15,
              color: enabled
                  ? FuntaColors.onSurface
                  : FuntaColors.onSurfaceVariant.withValues(alpha: 0.40),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingBottomCta() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: FuntaColors.primary.withValues(alpha: 0.34),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: _openConfirmDialog,
                style: FilledButton.styleFrom(
                  backgroundColor: FuntaColors.primary,
                  foregroundColor: FuntaColors.onPrimary,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bolt_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Re-optimize Entire Trip',
                      style: TextStyle(
                        fontSize: 16,
                        height: 20 / 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddMultiDayStopsSheet extends StatefulWidget {
  final String city;
  final int dayNumber;
  final List<ActiveTripStop> currentDayStops;
  final Set<String> selectedIds;
  final Map<String, int> scheduledElsewhere;
  final List<ActiveTripStop> legacyJakartaStops;

  const _AddMultiDayStopsSheet({
    required this.city,
    required this.dayNumber,
    required this.currentDayStops,
    required this.selectedIds,
    required this.scheduledElsewhere,
    required this.legacyJakartaStops,
  });

  @override
  State<_AddMultiDayStopsSheet> createState() => _AddMultiDayStopsSheetState();
}

class _AddMultiDayStopsSheetState extends State<_AddMultiDayStopsSheet> {
  final TextEditingController _searchController = TextEditingController();
  late final Set<String> _selectedIds;
  late final Map<String, ActiveTripStop> _existingById;
  late List<ActiveTripStop> _catalog;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set<String>.from(widget.selectedIds);
    _existingById = {for (final s in widget.currentDayStops) s.id: s};
    final isJakarta = SmartLoopService.isJakartaContext(city: widget.city);
    final initial = <String, ActiveTripStop>{
      for (final s in widget.currentDayStops) s.id: s,
      if (isJakarta)
        for (final s in widget.legacyJakartaStops) s.id: s,
    };
    _catalog = initial.values.toList();
    _loadCityCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCityCatalog() async {
    setState(() => _isLoading = true);
    try {
      final resp = await DestinationRepository.instance.fetchDestinations(
        city: widget.city,
        limit: 50,
      );
      if (!mounted) return;
      final fetched = resp.destinations.map((m) {
        final canvasPt = SmartLoopService.projectCityCoordToCanvas(
          lat: m.latitude,
          lng: m.longitude,
          city: widget.city,
        );
        return ActiveTripStop(
          id: m.id,
          name: m.name,
          area: m.district.isNotEmpty ? '${m.district}, ${m.city}' : m.city,
          durationMin: m.estimatedVisitMins,
          hours: SmartLoopService.normalizeHoursLabel(m.openHours),
          imageAsset: m.imageUrl,
          mapCoord: Offset(canvasPt.dx, canvasPt.dy),
        );
      }).toList();

      if (fetched.isNotEmpty) {
        final merged = <String, ActiveTripStop>{
          for (final stop in widget.currentDayStops) stop.id: stop,
          for (final item in fetched) item.id: item,
        };
        if (SmartLoopService.isJakartaContext(city: widget.city)) {
          for (final legacy in widget.legacyJakartaStops) {
            merged.putIfAbsent(legacy.id, () => legacy);
          }
        }
        setState(() {
          _catalog = merged.values.toList();
          _isLoading = false;
        });
        return;
      }
      setState(() => _isLoading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  List<ActiveTripStop> get _filteredCatalog {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _catalog;
    return _catalog
        .where(
          (item) =>
              item.name.toLowerCase().contains(q) ||
              item.area.toLowerCase().contains(q),
        )
        .toList();
  }

  void _toggle(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _applySelection() {
    final result = <ActiveTripStop>[];
    for (final stop in widget.currentDayStops) {
      if (_selectedIds.contains(stop.id)) {
        result.add(stop);
      }
    }
    for (final catItem in _catalog) {
      if (_selectedIds.contains(catItem.id) &&
          !_existingById.containsKey(catItem.id)) {
        result.add(catItem);
      }
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.84;
    final items = _filteredCatalog;

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 448, maxHeight: maxHeight),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Day ${widget.dayNumber} Destinations',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            '${widget.city} catalog (${_catalog.length})',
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
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search destinations in ${widget.city}...',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                    filled: true,
                    fillColor: FuntaColors.surfaceContainerLow,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (_isLoading && _catalog.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      'No matching destinations found.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final item = items[i];
                        final selected = _selectedIds.contains(item.id);
                        final otherDay = widget.scheduledElsewhere[item.id];
                        return Material(
                          color: selected
                              ? FuntaColors.primaryFixed.withValues(alpha: 0.45)
                              : FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () => _toggle(item.id),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.asset(
                                      item.imageAsset,
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 44,
                                        height: 44,
                                        color: FuntaColors.surfaceContainer,
                                        child: const Icon(
                                          Icons.place_outlined,
                                          size: 20,
                                          color: FuntaColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          otherDay != null
                                              ? 'Also on Day $otherDay · Open ${item.hours}'
                                              : '${item.area} · Open ${item.hours}',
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
                                  Icon(
                                    selected
                                        ? Icons.check_circle_rounded
                                        : Icons.add_circle_outline_rounded,
                                    color: selected
                                        ? FuntaColors.primary
                                        : FuntaColors.onSurfaceVariant,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _applySelection,
                    style: FilledButton.styleFrom(
                      backgroundColor: FuntaColors.primary,
                      foregroundColor: FuntaColors.onPrimary,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Update Day ${widget.dayNumber} (${_selectedIds.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
