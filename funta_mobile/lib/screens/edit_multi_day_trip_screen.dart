import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';

const Color _kInverseSurface = Color(0xFF2F2F42);
const Offset _kHotelCoord = Offset(185, 245);
const int _kMinDurationMin = 30;
const int _kMaxDurationMin = 240;
const int _kDurationStep = 15;

class _TransportModeOption {
  final String value;
  final String label;

  const _TransportModeOption({
    required this.value,
    required this.label,
  });
}

const List<_TransportModeOption> _kTransportOptions = [
  _TransportModeOption(value: 'Public Transportation', label: 'Public Transit'),
  _TransportModeOption(value: 'Driving', label: 'Driving'),
  _TransportModeOption(value: 'Walking', label: 'Walking'),
  _TransportModeOption(value: 'Cycling', label: 'Cycling'),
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
        imageAsset:
            'assets/images/dest_museum_macan_jakarta_1797754545183.jpg',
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
    final source = (widget.dayPlans != null && widget.dayPlans!.isNotEmpty)
        ? widget.dayPlans!
        : _kDefaultEditDayPlans;
    _days = source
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

  String get _shortHotelName {
    final raw = widget.draft.hotel.trim();
    if (raw.isEmpty) return 'Thamrin Skyline Hotel';
    final first = raw.split(',').first.trim();
    return first.isEmpty ? 'Thamrin Skyline Hotel' : first;
  }

  String _formatDuration(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    if (h == 0) return '${m}m';
    return m > 0 ? '${h}h ${m}m' : '${h}h';
  }

  double _distanceBetween(Offset a, Offset b) {
    final dx = a.dx - b.dx;
    final dy = a.dy - b.dy;
    return math.sqrt(dx * dx + dy * dy);
  }

  double _minutesPerKm(String transport) {
    switch (transport) {
      case 'Driving':
        return 2.4;
      case 'Cycling':
        return 4.2;
      case 'Walking':
        return 11.0;
      case 'Public Transportation':
      default:
        return 3.3;
    }
  }

  void _optimizeDayPlan(_EditableDayPlan dayPlan) {
    if (dayPlan.stops.length > 1) {
      final remaining = List<ActiveTripStop>.from(dayPlan.stops);
      final ordered = <ActiveTripStop>[];
      Offset cursor = _kHotelCoord;

      while (remaining.isNotEmpty) {
        int bestIdx = 0;
        double bestDist = _distanceBetween(cursor, remaining.first.mapCoord);
        for (int i = 1; i < remaining.length; i++) {
          final d = _distanceBetween(cursor, remaining[i].mapCoord);
          if (d < bestDist) {
            bestDist = d;
            bestIdx = i;
          }
        }
        final next = remaining.removeAt(bestIdx);
        ordered.add(next);
        cursor = next.mapCoord;
      }

      dayPlan.stops
        ..clear()
        ..addAll(ordered);
    }

    if (dayPlan.stops.isEmpty) {
      dayPlan.distKm = 0.0;
      dayPlan.transitMin = 0;
      return;
    }

    double totalPx = 0;
    Offset prev = _kHotelCoord;
    for (final stop in dayPlan.stops) {
      totalPx += _distanceBetween(prev, stop.mapCoord);
      prev = stop.mapCoord;
    }
    totalPx += _distanceBetween(prev, _kHotelCoord);

    final km = double.parse((totalPx * 0.044).clamp(1.2, 60.0).toStringAsFixed(1));
    final transit = (km * _minutesPerKm(_transport)).round().clamp(8, 240);
    dayPlan.distKm = km;
    dayPlan.transitMin = transit;
  }

  Future<void> _pickDepartureTime() async {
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
                              'FUNTA will recalculate the fastest circular routes from $_shortHotelName across all days.',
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
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 128),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSettingsCard(),
                          const SizedBox(height: 16),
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
            child: _buildStickyBottomBar(),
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
                              widget.draft.tripName,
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
                      const SizedBox(width: 40),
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

  Widget _buildSettingsCard() {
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Departure',
                  style: TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    letterSpacing: 0.22,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Material(
                  color: FuntaColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _pickDepartureTime,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _departureTime,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 18 / 13,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Transport Mode',
                  style: TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    letterSpacing: 0.22,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          FuntaColors.outlineVariant.withValues(alpha: 0.30),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _transport,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(16),
                      dropdownColor: FuntaColors.surfaceContainerLowest,
                      icon: const Icon(
                        Icons.expand_more_rounded,
                        size: 18,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                      items: _kTransportOptions
                          .map(
                            (opt) => DropdownMenuItem<String>(
                              value: opt.value,
                              child: Text(
                                opt.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _transport = value;
                          _reoptimizedDayIndices.clear();
                        });
                      },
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
                    const SizedBox(height: 8),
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

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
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
                Text(
                  'Open ${stop.hours}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    letterSpacing: 0.22,
                    fontWeight: FontWeight.w600,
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
            onTap: () => _adjustStopDuration(dayIdx, stopIdx, -_kDurationStep),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 48,
            child: Text(
              _formatDuration(stop.durationMin),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                height: 14 / 11,
                letterSpacing: 0.22,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 6),
          _durationStepButton(
            icon: Icons.add_rounded,
            tooltip: 'Increase duration',
            enabled: canIncrease,
            onTap: () => _adjustStopDuration(dayIdx, stopIdx, _kDurationStep),
          ),
          const SizedBox(width: 4),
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
                    size: 16,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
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

  Widget _buildStickyBottomBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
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
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: FuntaColors.primary.withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FilledButton(
                      onPressed: _openConfirmDialog,
                      style: FilledButton.styleFrom(
                        backgroundColor: FuntaColors.primary,
                        foregroundColor: FuntaColors.onPrimary,
                        shape: const StadiumBorder(),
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
          ),
        ),
      ),
    );
  }
}
