import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';
import 'common/funta_bottom_sheet.dart';

enum FuntaExploreSortMode { trending, popularity, nearest, duration }

enum FuntaTransportMode { driving, transit, cycling, walking }

enum FuntaDurationFilter { any, short, medium, long }

class FuntaExploreFilter {
  final FuntaExploreSortMode sortMode;
  final FuntaTransportMode? transportMode;
  final String category;
  final FuntaDurationFilter duration;
  final double minRating;

  const FuntaExploreFilter({
    this.sortMode = FuntaExploreSortMode.trending,
    this.transportMode,
    this.category = 'All',
    this.duration = FuntaDurationFilter.any,
    this.minRating = 0.0,
  });

  FuntaExploreFilter copyWith({
    FuntaExploreSortMode? sortMode,
    FuntaTransportMode? transportMode,
    bool clearTransportMode = false,
    String? category,
    FuntaDurationFilter? duration,
    double? minRating,
  }) {
    return FuntaExploreFilter(
      sortMode: sortMode ?? this.sortMode,
      transportMode:
          clearTransportMode ? null : (transportMode ?? this.transportMode),
      category: category ?? this.category,
      duration: duration ?? this.duration,
      minRating: minRating ?? this.minRating,
    );
  }

  int get activeCount {
    var count = 0;
    if (sortMode != FuntaExploreSortMode.trending) count++;
    if (transportMode != null) count++;
    if (category != 'All') count++;
    if (duration != FuntaDurationFilter.any) count++;
    if (minRating > 0) count++;
    return count;
  }

  String get durationApiValue {
    switch (duration) {
      case FuntaDurationFilter.short:
        return 'short';
      case FuntaDurationFilter.medium:
        return 'medium';
      case FuntaDurationFilter.long:
        return 'long';
      case FuntaDurationFilter.any:
        return 'any';
    }
  }
}

String funtaTransportModeLabel(FuntaTransportMode mode) {
  switch (mode) {
    case FuntaTransportMode.driving:
      return 'Driving';
    case FuntaTransportMode.transit:
      return 'Transit';
    case FuntaTransportMode.cycling:
      return 'Cycling';
    case FuntaTransportMode.walking:
      return 'Walking';
  }
}

String? funtaEstimateTravelTime(
  String distanceText,
  FuntaTransportMode? mode,
) {
  if (mode == null) return null;
  final match = RegExp(r'[\d.]+').firstMatch(distanceText);
  final km = match != null ? double.tryParse(match.group(0)!) ?? 0.0 : 0.0;
  if (km <= 0) return null;

  switch (mode) {
    case FuntaTransportMode.driving:
      final mins = ((km / 20.0) * 60 + 4).round().clamp(6, 999);
      return '$mins min drive';
    case FuntaTransportMode.transit:
      final mins = ((km / 16.0) * 60 + 10).round().clamp(10, 999);
      return '$mins min transit';
    case FuntaTransportMode.cycling:
      final mins = ((km / 14.0) * 60 + 2).round().clamp(5, 999);
      return '$mins min bike';
    case FuntaTransportMode.walking:
      final mins = ((km / 4.5) * 60).round().clamp(5, 999);
      return '$mins min walk';
  }
}

Future<FuntaExploreFilter?> showFuntaExploreFilterSheet({
  required BuildContext context,
  required FuntaExploreFilter initialFilter,
  required List<String> categories,
  Future<int> Function(FuntaExploreFilter draft)? onPreviewCount,
}) {
  return showModalBottomSheet<FuntaExploreFilter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ExploreFilterSheet(
      initialFilter: initialFilter,
      categories: categories,
      onPreviewCount: onPreviewCount,
    ),
  );
}

class _ExploreFilterSheet extends StatefulWidget {
  final FuntaExploreFilter initialFilter;
  final List<String> categories;
  final Future<int> Function(FuntaExploreFilter draft)? onPreviewCount;

  const _ExploreFilterSheet({
    required this.initialFilter,
    required this.categories,
    this.onPreviewCount,
  });

  @override
  State<_ExploreFilterSheet> createState() => _ExploreFilterSheetState();
}

class _ExploreFilterSheetState extends State<_ExploreFilterSheet> {
  late FuntaExploreFilter _draft;
  int? _previewCount;
  bool _loadingCount = false;
  Timer? _countDebounce;
  int _countSeq = 0;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
    _refreshPreviewCount();
  }

  @override
  void dispose() {
    _countDebounce?.cancel();
    super.dispose();
  }

  void _updateDraft(FuntaExploreFilter next) {
    setState(() => _draft = next);
    _countDebounce?.cancel();
    _countDebounce = Timer(const Duration(milliseconds: 140), () {
      _refreshPreviewCount();
    });
  }

  Future<void> _refreshPreviewCount() async {
    final fetcher = widget.onPreviewCount;
    if (fetcher == null) return;
    final seq = ++_countSeq;
    setState(() => _loadingCount = true);
    try {
      final count = await fetcher(_draft);
      if (!mounted || seq != _countSeq) return;
      setState(() {
        _previewCount = count;
        _loadingCount = false;
      });
    } catch (_) {
      if (!mounted || seq != _countSeq) return;
      setState(() => _loadingCount = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final countLabel = _loadingCount
        ? 'Updating Places...'
        : _previewCount != null
            ? 'Show $_previewCount ${_previewCount == 1 ? 'Place' : 'Places'}'
            : 'Apply Filters';

    return FuntaBottomSheetScaffold(
      title: 'Filter & Sort',
      maxHeightFactor: 0.86,
      showCloseButton: false,
      headerActions: [
        TextButton(
          onPressed: () => _updateDraft(const FuntaExploreFilter()),
          child: const Text(
            'Reset',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: FuntaColors.primaryContainer,
            ),
          ),
        ),
      ],
      topBanner: const Divider(height: 1, color: FuntaColors.surfaceTintHigh),
      footer: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(_draft),
            style: FilledButton.styleFrom(
              backgroundColor: FuntaColors.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              elevation: 2,
              shadowColor: FuntaColors.primaryContainer.withValues(alpha: 0.35),
            ),
            child: Text(
              countLabel,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                    // Sort By
                    const _SectionTitle('Sort By'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipPill(
                          label: 'Popularity',
                          active:
                              _draft.sortMode == FuntaExploreSortMode.trending,
                          onTap: () => _updateDraft(
                            _draft.copyWith(
                              sortMode: FuntaExploreSortMode.trending,
                            ),
                          ),
                        ),
                        _FilterChipPill(
                          label: 'Rating: High to Low',
                          active: _draft.sortMode ==
                              FuntaExploreSortMode.popularity,
                          onTap: () => _updateDraft(
                            _draft.copyWith(
                              sortMode: FuntaExploreSortMode.popularity,
                            ),
                          ),
                        ),
                        _FilterChipPill(
                          label: 'Nearest Distance',
                          active:
                              _draft.sortMode == FuntaExploreSortMode.nearest,
                          onTap: () => _updateDraft(
                            _draft.copyWith(
                              sortMode: FuntaExploreSortMode.nearest,
                            ),
                          ),
                        ),
                        _FilterChipPill(
                          label: 'Duration: Shortest',
                          active:
                              _draft.sortMode == FuntaExploreSortMode.duration,
                          onTap: () => _updateDraft(
                            _draft.copyWith(
                              sortMode: FuntaExploreSortMode.duration,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Transport Mode
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _SectionTitle('Transport Mode'),
                        Text(
                          'Estimated ETA',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipPill(
                          label: 'Driving',
                          icon: Icons.directions_car_rounded,
                          active: _draft.transportMode ==
                              FuntaTransportMode.driving,
                          onTap: () => _updateDraft(
                            _draft.transportMode == FuntaTransportMode.driving
                                ? _draft.copyWith(clearTransportMode: true)
                                : _draft.copyWith(
                                    transportMode: FuntaTransportMode.driving,
                                  ),
                          ),
                        ),
                        _FilterChipPill(
                          label: 'Transit',
                          icon: Icons.directions_transit_rounded,
                          active: _draft.transportMode ==
                              FuntaTransportMode.transit,
                          onTap: () => _updateDraft(
                            _draft.transportMode == FuntaTransportMode.transit
                                ? _draft.copyWith(clearTransportMode: true)
                                : _draft.copyWith(
                                    transportMode: FuntaTransportMode.transit,
                                  ),
                          ),
                        ),
                        _FilterChipPill(
                          label: 'Cycling',
                          icon: Icons.directions_bike_rounded,
                          active: _draft.transportMode ==
                              FuntaTransportMode.cycling,
                          onTap: () => _updateDraft(
                            _draft.transportMode == FuntaTransportMode.cycling
                                ? _draft.copyWith(clearTransportMode: true)
                                : _draft.copyWith(
                                    transportMode: FuntaTransportMode.cycling,
                                  ),
                          ),
                        ),
                        _FilterChipPill(
                          label: 'Walking',
                          icon: Icons.directions_walk_rounded,
                          active: _draft.transportMode ==
                              FuntaTransportMode.walking,
                          onTap: () => _updateDraft(
                            _draft.transportMode == FuntaTransportMode.walking
                                ? _draft.copyWith(clearTransportMode: true)
                                : _draft.copyWith(
                                    transportMode: FuntaTransportMode.walking,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Categories
                    const _SectionTitle('Categories'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.categories.map((cat) {
                        return _FilterChipPill(
                          label: cat,
                          active: _draft.category == cat,
                          onTap: () => _updateDraft(
                            _draft.copyWith(category: cat),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Duration
                    const _SectionTitle('Duration'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipPill(
                          label: 'Any',
                          active: _draft.duration == FuntaDurationFilter.any,
                          onTap: () => _updateDraft(
                            _draft.copyWith(duration: FuntaDurationFilter.any),
                          ),
                        ),
                        _FilterChipPill(
                          label: '< 2 hours',
                          active: _draft.duration == FuntaDurationFilter.short,
                          onTap: () => _updateDraft(
                            _draft.copyWith(
                              duration: FuntaDurationFilter.short,
                            ),
                          ),
                        ),
                        _FilterChipPill(
                          label: '2–4 hours',
                          active: _draft.duration == FuntaDurationFilter.medium,
                          onTap: () => _updateDraft(
                            _draft.copyWith(
                              duration: FuntaDurationFilter.medium,
                            ),
                          ),
                        ),
                        _FilterChipPill(
                          label: 'Half Day+',
                          active: _draft.duration == FuntaDurationFilter.long,
                          onTap: () => _updateDraft(
                            _draft.copyWith(duration: FuntaDurationFilter.long),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Minimum Rating
                    const _SectionTitle('Minimum Rating'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipPill(
                          label: 'Any',
                          active: _draft.minRating == 0.0,
                          onTap: () => _updateDraft(
                            _draft.copyWith(minRating: 0.0),
                          ),
                        ),
                        _FilterChipPill(
                          label: '4.0+',
                          icon: Icons.star_rounded,
                          active: _draft.minRating == 4.0,
                          onTap: () => _updateDraft(
                            _draft.copyWith(minRating: 4.0),
                          ),
                        ),
                        _FilterChipPill(
                          label: '4.5+',
                          icon: Icons.star_rounded,
                          active: _draft.minRating == 4.5,
                          onTap: () => _updateDraft(
                            _draft.copyWith(minRating: 4.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: FuntaColors.onSurface,
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? FuntaColors.surfaceContainer : FuntaColors.surfaceSoft,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? FuntaColors.primaryContainer.withValues(alpha: 0.6)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: active
                      ? FuntaColors.primaryContainer
                      : FuntaColors.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? FuntaColors.primaryContainer
                      : FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
