import 'package:material_ui/material_ui.dart';

import '../../models/multi_day_models.dart';
import '../../services/multi_day_api_loader.dart';
import '../../services/smart_loop_service.dart';
import '../../theme/funta_theme.dart';
import 'multi_day_shared_widgets.dart';

const Color _kSheetBarrierFallback = Color(0xFF2F2F42);

class MultiDayAddStopsSheet extends StatefulWidget {
  final String city;
  final int dayNumber;
  final List<ActiveTripStop> currentDayStops;
  final Set<String> selectedIds;
  final Map<String, int> scheduledElsewhere;
  final List<ActiveTripStop> legacyJakartaStops;

  const MultiDayAddStopsSheet({
    super.key,
    required this.city,
    required this.dayNumber,
    required this.currentDayStops,
    required this.selectedIds,
    required this.scheduledElsewhere,
    required this.legacyJakartaStops,
  });

  static Future<List<ActiveTripStop>?> show(
    BuildContext context, {
    required String city,
    required int dayNumber,
    required List<ActiveTripStop> currentDayStops,
    required Set<String> selectedIds,
    required Map<String, int> scheduledElsewhere,
    required List<ActiveTripStop> legacyJakartaStops,
  }) {
    return showModalBottomSheet<List<ActiveTripStop>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: _kSheetBarrierFallback.withValues(alpha: 0.45),
      builder: (_) => MultiDayAddStopsSheet(
        city: city,
        dayNumber: dayNumber,
        currentDayStops: currentDayStops,
        selectedIds: selectedIds,
        scheduledElsewhere: scheduledElsewhere,
        legacyJakartaStops: legacyJakartaStops,
      ),
    );
  }

  @override
  State<MultiDayAddStopsSheet> createState() => _MultiDayAddStopsSheetState();
}

class _MultiDayAddStopsSheetState extends State<MultiDayAddStopsSheet> {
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
      final destinations = await MultiDayApiLoader.fetchDestinations(
        city: widget.city,
        limit: 50,
      );
      if (!mounted) return;
      final fetched = destinations.map((m) {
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
                                  MultiDayStopThumb(
                                    imageAsset: item.imageAsset,
                                    size: 44,
                                    borderRadius: 10,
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
