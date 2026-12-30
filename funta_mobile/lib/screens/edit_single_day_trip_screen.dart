import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../repositories/destination_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'single_day_choose_destinations_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'single_day_create_trip_screen.dart';

const Color _kInverseSurface = Color(0xFF2F2F42);
const int _kMinDurationMin = 30;
const int _kMaxDurationMin = 240;
const int _kDurationStep = 15;

class EditSingleDayTripResult {
  final SingleDayTripDraft draft;
  final List<SingleDayDestinationItem> stops;

  const EditSingleDayTripResult({
    required this.draft,
    required this.stops,
  });
}

class EditSingleDayTripScreen extends StatefulWidget {
  final SingleDayTripDraft draft;
  final List<SingleDayDestinationItem>? stops;
  final ValueChanged<EditSingleDayTripResult>? onReoptimize;

  const EditSingleDayTripScreen({
    super.key,
    required this.draft,
    this.stops,
    this.onReoptimize,
  });

  @override
  State<EditSingleDayTripScreen> createState() =>
      _EditSingleDayTripScreenState();
}

class _EditSingleDayTripScreenState extends State<EditSingleDayTripScreen> {
  late List<SingleDayDestinationItem> _stops;

  @override
  void initState() {
    super.initState();
    _stops = (widget.stops != null && widget.stops!.isNotEmpty)
        ? List<SingleDayDestinationItem>.from(widget.stops!)
        : (SmartLoopService.isJakartaContext(city: widget.draft.city)
            ? kSingleDayJakartaCatalog.take(4).toList()
            : <SingleDayDestinationItem>[]);
  }

  String get _inferredCity {
    final first = widget.draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: widget.draft.hotel,
      tripName: widget.draft.tripName,
      stopIds: _stops.map((s) => s.id).toList(),
    );
  }

  String get _shortHotelName {
    final raw = widget.draft.hotel.trim();
    final fallback =
        SmartLoopService.defaultStayForCity(_inferredCity).split(',').first.trim();
    if (raw.isEmpty) return fallback;
    final first = raw.split(',').first.trim();
    return first.isEmpty ? fallback : first;
  }

  String _formatDuration(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    return m > 0 ? '${h}h ${m}m' : '${h}h';
  }

  List<SingleDayDestinationItem> _computeNearestLoop(
    List<SingleDayDestinationItem> source,
  ) {
    if (source.length <= 1) return List<SingleDayDestinationItem>.from(source);
    final city = _inferredCity;
    final origin = SmartLoopService.resolveOriginCoords(
      widget.draft.hotel,
      city,
    );
    final coords = source
        .map(
          (s) => SmartLoopService.resolveStopCoords(
            s.id,
            area: s.area,
            city: city,
          ),
        )
        .toList();
    final hoursList = source.map((s) => s.hours).toList();
    final depMin = widget.draft.departureTime.hour * 60 +
        widget.draft.departureTime.minute;
    final order = SmartLoopService.optimizeLoopIndices(
      origin: origin,
      coords: coords,
      hoursList: hoursList,
      departureMin: depMin,
      travelMode: widget.draft.transport,
      durationsMin: source.map((s) => s.durationMin).toList(),
      stopIds: source.map((s) => s.id).toList(),
      names: source.map((s) => s.name).toList(),
      categories: source.map((s) => s.cat).toList(),
      tripWeekday: widget.draft.tripDate.weekday,
    );
    return order.map((idx) => source[idx]).toList();
  }

  void _adjustStopDuration(int index, int delta) {
    final stop = _stops[index];
    final nextMin = (stop.durationMin + delta).clamp(
      _kMinDurationMin,
      _kMaxDurationMin,
    );
    if (nextMin == stop.durationMin) return;

    setState(() {
      _stops[index] = SingleDayDestinationItem(
        id: stop.id,
        name: stop.name,
        address: stop.address,
        rating: stop.rating,
        durationMin: nextMin,
        hours: stop.hours,
        fee: stop.fee,
        cat: stop.cat,
        area: stop.area,
        img: stop.img,
        desc: stop.desc,
      );
    });
  }

  void _removeStop(int index) {
    setState(() {
      _stops.removeAt(index);
    });
  }

  Future<void> _openAddStopsSheet() async {
    final selectedIds = _stops.map((s) => s.id).toSet();
    final picked = await showModalBottomSheet<List<SingleDayDestinationItem>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: FuntaColors.onSurface.withValues(alpha: 0.45),
      builder: (_) => _AddSingleDayStopsSheet(
        city: _inferredCity,
        currentStops: _stops,
        selectedIds: selectedIds,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _stops = picked;
    });
  }

  Future<void> _openConfirmDialog() async {
    if (_stops.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Please keep at least 1 destination in your 1-day loop.'),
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
                              'Re-optimize 1-Day Route?',
                              style: TextStyle(
                                fontSize: 18,
                                height: 24 / 18,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'FUNTA will recalculate the fastest circular loop from $_shortHotelName.',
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

    final optimizedStops = _computeNearestLoop(_stops);
    final result = EditSingleDayTripResult(
      draft: widget.draft,
      stops: List<SingleDayDestinationItem>.unmodifiable(optimizedStops),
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
                          _buildStopsEditorCard(),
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
                              'Edit 1-Day Trip',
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

  Widget _buildStopsEditorCard() {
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
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '1-Day Loop',
                        style: TextStyle(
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
                        '${_stops.length} Stop${_stops.length == 1 ? '' : 's'}',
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
                  onTap: _openAddStopsSheet,
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 14,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Add Stops',
                          style: TextStyle(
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
          if (_stops.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'No stops selected. Tap "Add Stops" to add destinations.',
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
                for (int i = 0; i < _stops.length; i++) ...[
                  _buildStopRow(i, _stops[i]),
                  if (i < _stops.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStopRow(int index, SingleDayDestinationItem stop) {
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
            onTap: () => _adjustStopDuration(index, -_kDurationStep),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 52,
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
            onTap: () => _adjustStopDuration(index, _kDurationStep),
          ),
          const SizedBox(width: 4),
          Tooltip(
            message: 'Remove ${stop.name}',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => _removeStop(index),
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
                            'Re-optimize 1-Day Route',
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

class _AddSingleDayStopsSheet extends StatefulWidget {
  final String city;
  final List<SingleDayDestinationItem> currentStops;
  final Set<String> selectedIds;

  const _AddSingleDayStopsSheet({
    required this.city,
    required this.currentStops,
    required this.selectedIds,
  });

  @override
  State<_AddSingleDayStopsSheet> createState() =>
      _AddSingleDayStopsSheetState();
}

class _AddSingleDayStopsSheetState extends State<_AddSingleDayStopsSheet> {
  late final Set<String> _selectedIds;
  late final Map<String, SingleDayDestinationItem> _existingById;
  late List<SingleDayDestinationItem> _catalog;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set<String>.from(widget.selectedIds);
    _existingById = {for (final s in widget.currentStops) s.id: s};
    final isJakarta = SmartLoopService.isJakartaContext(city: widget.city);
    _catalog = isJakarta
        ? List<SingleDayDestinationItem>.from(kSingleDayJakartaCatalog)
        : List<SingleDayDestinationItem>.from(widget.currentStops);
    _loadCityCatalog();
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
        return SingleDayDestinationItem(
          id: m.id,
          name: m.name,
          address: '${m.district}, ${m.city}',
          rating: m.rating,
          durationMin: m.estimatedVisitMins,
          hours: SmartLoopService.normalizeHoursLabel(m.openHours),
          fee: m.formattedTicketPrice,
          cat: m.category,
          area: m.district.isNotEmpty ? m.district : m.city,
          img: m.imageUrl,
          desc: m.description,
        );
      }).toList();

      if (fetched.isNotEmpty) {
        final isJakarta = SmartLoopService.isJakartaContext(city: widget.city);
        final hasLegacyIds = widget.currentStops.any(
          (s) => kSingleDayJakartaCatalog.any((k) => k.id == s.id),
        );
        if (!isJakarta || !hasLegacyIds) {
          final byId = <String, SingleDayDestinationItem>{
            for (final stop in widget.currentStops) stop.id: stop,
            for (final item in fetched) item.id: item,
          };
          setState(() {
            _catalog = byId.values.toList();
            _isLoading = false;
          });
          return;
        }
      }
      setState(() => _isLoading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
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
    final result = <SingleDayDestinationItem>[];
    for (final stop in widget.currentStops) {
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
    final maxHeight = MediaQuery.of(context).size.height * 0.82;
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
                          const Text(
                            'Add or Remove Destinations',
                            style: TextStyle(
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
                if (_isLoading && _catalog.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _catalog.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final item = _catalog[i];
                        final selected = _selectedIds.contains(item.id);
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
                                    child: FuntaSmartImage(
                                      item.img,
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
                                          '${item.address} · Open ${item.hours}',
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
                      'Update Stops (${_selectedIds.length})',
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
