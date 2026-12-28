import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';
import 'multi_day_optimize_routes_screen.dart';

const Color _kInverseSurface = Color(0xFF2F2F42);

const List<ActiveTripStop> _kDefaultJakartaCatalog = [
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
    imageAsset: 'assets/images/dest_gereja_katedral_jakarta_1797754545237.jpg',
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
    imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta_1797754548990.jpg',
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
    imageAsset: 'assets/images/dest_cove_batavia_pik_jakarta_1797754573345.jpg',
    mapCoord: Offset(105, 105),
  ),
];

class _EditableDayPlan {
  final int day;
  final String theme;
  final List<String> stopIds;

  _EditableDayPlan({
    required this.day,
    required this.theme,
    required this.stopIds,
  });
}

class _StopDragPayload {
  final int fromDayIdx;
  final int fromStopIdx;

  const _StopDragPayload({
    required this.fromDayIdx,
    required this.fromStopIdx,
  });
}

String _fmtDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  return m > 0 ? '${h}h ${m}m' : '${h}h';
}

String _dayThemeForIndex(int idx, {String city = 'Jakarta'}) {
  final shortCity = city.split(',').first.trim();
  if (shortCity.toLowerCase().contains('jakarta')) {
    if (idx == 0) return 'Central & Heritage';
    if (idx == 1) return 'Old Town & North Coast';
    if (idx == 2) return 'South & Culture';
  }
  return '${shortCity.isNotEmpty ? shortCity : 'City'} Day ${idx + 1}';
}

class MultiDayOrganizeDaysScreen extends StatefulWidget {
  final MultiDayTripDraft draft;
  final List<ActiveTripStop>? catalog;
  final List<String>? selectedIds;
  final VoidCallback? onBack;

  const MultiDayOrganizeDaysScreen({
    super.key,
    required this.draft,
    this.catalog,
    this.selectedIds,
    this.onBack,
  });

  @override
  State<MultiDayOrganizeDaysScreen> createState() =>
      _MultiDayOrganizeDaysScreenState();
}

class _MultiDayOrganizeDaysScreenState
    extends State<MultiDayOrganizeDaysScreen> {
  late final List<ActiveTripStop> _catalog;
  late final List<String> _selectedIds;
  late List<_EditableDayPlan> _dayPlans;

  late String _statusMessage;
  int? _hoveredDayIdx;

  String get _cityShort {
    final part = widget.draft.city.split(',').first.trim();
    return part.isNotEmpty ? part : 'Jakarta';
  }

  String get _hotelShort {
    final part = widget.draft.hotel.split(',').first.trim();
    return part.isNotEmpty ? part : 'Thamrin Skyline Hotel';
  }

  int get _dayCount => math.max(1, widget.draft.days);

  @override
  void initState() {
    super.initState();
    _statusMessage =
        'Clustered by $_cityShort district & opening hours. Drag stops or tap arrows to adjust days.';
    _catalog = (widget.catalog != null && widget.catalog!.isNotEmpty)
        ? widget.catalog!
        : _kDefaultJakartaCatalog;
    _selectedIds =
        (widget.selectedIds != null && widget.selectedIds!.isNotEmpty)
            ? List<String>.from(widget.selectedIds!)
            : _catalog.map((item) => item.id).toList();
    _dayPlans = _buildAutoDistributedPlans();
  }

  List<_EditableDayPlan> _buildAutoDistributedPlans() {
    final selectedSet = _selectedIds.toSet();
    final chosen =
        _catalog.where((item) => selectedSet.contains(item.id)).toList();

    final origin = SmartLoopService.resolveOriginCoords(
      widget.draft.hotel,
      widget.draft.city,
    );
    final departureMin =
        SmartLoopService.parseTimeMinutes(widget.draft.departureTime) ??
            (9 * 60);
    final clusters = SmartLoopService.clusterStopsIntoDays<ActiveTripStop>(
      stops: chosen,
      dayCount: _dayCount,
      origin: origin,
      travelMode: widget.draft.transport,
      idOf: (s) => s.id,
      areaOf: (s) => s.area,
      hoursOf: (s) => s.hours,
      departureMin: departureMin,
      city: widget.draft.city,
    );

    if (clusters.isEmpty) {
      return List<_EditableDayPlan>.generate(
        _dayCount,
        (idx) => _EditableDayPlan(
          day: idx + 1,
          theme: _dayThemeForIndex(idx, city: widget.draft.city),
          stopIds: <String>[],
        ),
      );
    }

    return clusters
        .map(
          (cluster) => _EditableDayPlan(
            day: cluster.day,
            theme: cluster.theme,
            stopIds: cluster.stops.map((s) => s.id).toList(),
          ),
        )
        .toList();
  }

  ActiveTripStop? _getPlace(String id) {
    for (final item in _catalog) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _autoOrganize() {
    setState(() {
      _dayPlans = _buildAutoDistributedPlans();
      _statusMessage =
          'Clustered by GPS proximity & opening hours across ${_dayPlans.length} balanced day${_dayPlans.length == 1 ? '' : 's'}.';
    });
  }

  void _moveStop({
    required int fromDayIdx,
    required int fromStopIdx,
    required int toDayIdx,
    int? insertIdx,
  }) {
    if (fromDayIdx < 0 || fromDayIdx >= _dayPlans.length) return;
    if (toDayIdx < 0 || toDayIdx >= _dayPlans.length) return;
    final fromList = _dayPlans[fromDayIdx].stopIds;
    if (fromStopIdx < 0 || fromStopIdx >= fromList.length) return;

    setState(() {
      final id = fromList.removeAt(fromStopIdx);
      final toList = _dayPlans[toDayIdx].stopIds;
      if (insertIdx == null) {
        toList.add(id);
      } else {
        var target = insertIdx;
        if (fromDayIdx == toDayIdx && fromStopIdx < insertIdx) {
          target -= 1;
        }
        target = target.clamp(0, toList.length);
        toList.insert(target, id);
      }
      _hoveredDayIdx = null;
    });
  }

  void _removeStop(int dayIdx, int stopIdx) {
    setState(() {
      _dayPlans[dayIdx].stopIds.removeAt(stopIdx);
    });
  }

  void _openAddModal(int dayIdx) {
    final usedIds = <String>{
      for (final plan in _dayPlans) ...plan.stopIds,
    };
    final available =
        _catalog.where((item) => !usedIds.contains(item.id)).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: _kInverseSurface.withValues(alpha: 0.6),
      builder: (sheetContext) {
        final maxSheetHeight = MediaQuery.of(sheetContext).size.height * 0.7;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 448,
                maxHeight: maxSheetHeight,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF202033).withValues(alpha: 0.14),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Add Stop to Day ${dayIdx + 1}',
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.33,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        Material(
                          color: FuntaColors.surfaceContainerLow,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Navigator.of(sheetContext).pop(),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 32,
                              height: 32,
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (available.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'All ${_catalog.length} $_cityShort destinations are already assigned.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: available.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final place = available[idx];
                            return Material(
                              color: FuntaColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  setState(() {
                                    _dayPlans[dayIdx].stopIds.add(place.id);
                                  });
                                  Navigator.of(sheetContext).pop();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              place.name,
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
                                              '${place.area} · ${place.hours}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                                color: FuntaColors
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(
                                        Icons.add_circle_rounded,
                                        color: FuntaColors.primary,
                                        size: 24,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleOptimizeRoutes() {
    final origin = SmartLoopService.resolveOriginCoords(
      widget.draft.hotel,
      widget.draft.city,
    );
    final departureMin =
        SmartLoopService.parseTimeMinutes(widget.draft.departureTime) ??
            (9 * 60);
    final activePlans = <ActiveTripDayPlan>[];
    for (final dp in _dayPlans) {
      final stops =
          dp.stopIds.map(_getPlace).whereType<ActiveTripStop>().toList();
      if (stops.isEmpty) continue;
      final metrics = SmartLoopService.estimateLoopMetrics(
        origin: origin,
        coords: stops
            .map(
              (s) => SmartLoopService.resolveStopCoords(
                s.id,
                area: s.area,
                city: widget.draft.city,
              ),
            )
            .toList(),
        travelMode: widget.draft.transport,
        departureMin: departureMin,
      );
      activePlans.add(
        ActiveTripDayPlan(
          day: activePlans.length + 1,
          theme: dp.theme,
          distKm: metrics.distKm,
          transitMin: math.max(15, metrics.transitMin),
          stops: stops,
        ),
      );
    }

    if (activePlans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one destination before optimizing.'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiDayOptimizeRoutesScreen(
          draft: widget.draft,
          dayPlans: activePlans,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                            tooltip: 'Back to Destinations',
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Column(
                              children: [
                                const Text(
                                  'Organize Your Days',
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
                                  '$_dayCount Day${_dayCount == 1 ? '' : 's'} · $_hotelShort',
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
                        ),
                        Material(
                          color: FuntaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: _autoOrganize,
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_fix_high_rounded,
                                    size: 15,
                                    color: FuntaColors.primary,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Auto',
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
                        ),
                        const SizedBox(width: 6),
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
                            '3 / 5',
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

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 124),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSmartTipBanner(),
                      const SizedBox(height: 16),
                      for (int dIdx = 0; dIdx < _dayPlans.length; dIdx++) ...[
                        if (dIdx > 0) const SizedBox(height: 16),
                        _buildDayCard(dIdx),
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
                          onPressed: _handleOptimizeRoutes,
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
                                'Optimize Daily Routes',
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

  Widget _buildSmartTipBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: FuntaColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.route_rounded,
              size: 18,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _statusMessage,
              style: const TextStyle(
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(int dayIdx) {
    final dp = _dayPlans[dayIdx];
    final stops =
        dp.stopIds.map(_getPlace).whereType<ActiveTripStop>().toList();
    final totalMin = stops.fold<int>(0, (sum, item) => sum + item.durationMin);
    final isHovered = _hoveredDayIdx == dayIdx;

    return DragTarget<_StopDragPayload>(
      onWillAcceptWithDetails: (_) {
        if (_hoveredDayIdx != dayIdx) {
          setState(() => _hoveredDayIdx = dayIdx);
        }
        return true;
      },
      onLeave: (_) {
        if (_hoveredDayIdx == dayIdx) {
          setState(() => _hoveredDayIdx = null);
        }
      },
      onAcceptWithDetails: (details) {
        final payload = details.data;
        _moveStop(
          fromDayIdx: payload.fromDayIdx,
          fromStopIdx: payload.fromStopIdx,
          toDayIdx: dayIdx,
        );
      },
      builder: (_, candidateData, __) {
        final highlight = isHovered && candidateData.isNotEmpty;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: highlight
                  ? FuntaColors.primary.withValues(alpha: 0.65)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.2),
              width: highlight ? 1.5 : 1,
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
              // Day Card Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
                                color:
                                    FuntaColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Day ${dp.day}',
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
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.loop_rounded,
                              size: 14,
                              color: FuntaColors.primary,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                'Hotel → ${stops.length} stop${stops.length == 1 ? '' : 's'} → Hotel · ${_fmtDur(totalMin)} visit',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: () => _openAddModal(dayIdx),
                      borderRadius: BorderRadius.circular(999),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 15,
                              color: FuntaColors.primary,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Add',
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
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Stops List or Empty State
              if (stops.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'No stops assigned. Tap + Add or move a destination here.',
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
                    for (int sIdx = 0; sIdx < stops.length; sIdx++) ...[
                      if (sIdx > 0) const SizedBox(height: 8),
                      _buildDraggableStopRow(
                        dayIdx: dayIdx,
                        stopIdx: sIdx,
                        stop: stops[sIdx],
                      ),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDraggableStopRow({
    required int dayIdx,
    required int stopIdx,
    required ActiveTripStop stop,
  }) {
    final payload = _StopDragPayload(
      fromDayIdx: dayIdx,
      fromStopIdx: stopIdx,
    );

    return DragTarget<_StopDragPayload>(
      onWillAcceptWithDetails: (details) =>
          details.data.fromDayIdx != dayIdx ||
          details.data.fromStopIdx != stopIdx,
      onAcceptWithDetails: (details) {
        _moveStop(
          fromDayIdx: details.data.fromDayIdx,
          fromStopIdx: details.data.fromStopIdx,
          toDayIdx: dayIdx,
          insertIdx: stopIdx,
        );
      },
      builder: (_, candidateData, __) {
        final showInsertGlow = candidateData.isNotEmpty;
        return LongPressDraggable<_StopDragPayload>(
          data: payload,
          feedback: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Opacity(
                opacity: 0.94,
                child: _buildStopRowContent(
                  dayIdx: dayIdx,
                  stopIdx: stopIdx,
                  stop: stop,
                  isFeedback: true,
                ),
              ),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.35,
            child: _buildStopRowContent(
              dayIdx: dayIdx,
              stopIdx: stopIdx,
              stop: stop,
            ),
          ),
          child: Container(
            decoration: showInsertGlow
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: const Border(
                      top: BorderSide(
                        color: FuntaColors.primary,
                        width: 2.5,
                      ),
                    ),
                  )
                : null,
            child: _buildStopRowContent(
              dayIdx: dayIdx,
              stopIdx: stopIdx,
              stop: stop,
            ),
          ),
        );
      },
    );
  }

  Widget _buildStopRowContent({
    required int dayIdx,
    required int stopIdx,
    required ActiveTripStop stop,
    bool isFeedback = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isFeedback
            ? FuntaColors.surfaceContainerLowest
            : FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFeedback
              ? FuntaColors.primary.withValues(alpha: 0.45)
              : FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: isFeedback
            ? [
                BoxShadow(
                  color: const Color(0xFF202033).withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          if (isFeedback)
            const Icon(
              Icons.drag_indicator_rounded,
              size: 18,
              color: FuntaColors.primary,
            )
          else
            Draggable<_StopDragPayload>(
              data: _StopDragPayload(
                fromDayIdx: dayIdx,
                fromStopIdx: stopIdx,
              ),
              feedback: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Opacity(
                    opacity: 0.94,
                    child: _buildStopRowContent(
                      dayIdx: dayIdx,
                      stopIdx: stopIdx,
                      stop: stop,
                      isFeedback: true,
                    ),
                  ),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  size: 18,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(width: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Image.asset(
                stop.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imageFallback(),
              ),
            ),
          ),
          const SizedBox(width: 10),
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
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_fmtDur(stop.durationMin)} · ${stop.hours}',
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
          const SizedBox(width: 6),
          Container(
            height: 28,
            padding: const EdgeInsets.only(left: 9, right: 4),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: dayIdx,
                isDense: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: FuntaColors.onSurfaceVariant,
                ),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurface,
                ),
                borderRadius: BorderRadius.circular(14),
                dropdownColor: FuntaColors.surfaceContainerLowest,
                items: [
                  for (int idx = 0; idx < _dayPlans.length; idx++)
                    DropdownMenuItem<int>(
                      value: idx,
                      child: Text('D${_dayPlans[idx].day}'),
                    ),
                ],
                onChanged: (targetDay) {
                  if (targetDay != null && targetDay != dayIdx) {
                    _moveStop(
                      fromDayIdx: dayIdx,
                      fromStopIdx: stopIdx,
                      toDayIdx: targetDay,
                    );
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 4),
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: isFeedback ? null : () => _removeStop(dayIdx, stopIdx),
              customBorder: const CircleBorder(),
              hoverColor: FuntaColors.errorContainer,
              splashColor: FuntaColors.errorContainer,
              child: const SizedBox(
                width: 28,
                height: 28,
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: FuntaColors.surfaceContainer,
      child: const Icon(
        Icons.place_outlined,
        size: 18,
        color: FuntaColors.primary,
      ),
    );
  }
}
