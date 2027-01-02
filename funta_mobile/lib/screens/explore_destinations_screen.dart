import 'dart:async';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import '../data/destinations_data.dart';
import '../repositories/destination_repository.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/explore_destination_card.dart';
import '../widgets/explore_filter_sheet.dart';
import '../widgets/funta_skeleton.dart';
import '../widgets/home_bottom_nav.dart';
import '../widgets/location_picker_pill.dart';
import 'destination_details_screen.dart';
import 'explore_map_screen.dart';
import 'login_screen.dart';
import 'my_trips_screen.dart';
import 'plan_first_trip_screen.dart';
import '../widgets/common/funta_toast.dart';

class ExploreDestinationsScreen extends StatefulWidget {
  final String initialLocation;
  final String initialCategory;
  final bool showBottomNav;
  final bool isGuest;
  final Set<String>? favoriteIds;
  final Set<String>? bookmarkedIds;
  final Set<String>? tripIds;
  final ValueChanged<String>? onToggleFavorite;
  final ValueChanged<String>? onToggleBookmark;
  final ValueChanged<String>? onToggleTrip;
  final VoidCallback? onBackHome;
  final VoidCallback? onOpenMyTripsTab;
  final VoidCallback? onOpenProfileTab;
  final DestinationRepository? repository;
  final bool initialMapView;
  final String? initialFocusedDestinationId;
  final bool singleDestinationOnly;
  final FuntaDestinationItem? singleDestination;
  final VoidCallback? onBack;

  const ExploreDestinationsScreen({
    super.key,
    this.initialLocation = 'Jakarta, Indonesia',
    this.initialCategory = 'All',
    this.showBottomNav = true,
    this.isGuest = true,
    this.favoriteIds,
    this.bookmarkedIds,
    this.tripIds,
    this.onToggleFavorite,
    this.onToggleBookmark,
    this.onToggleTrip,
    this.onBackHome,
    this.onOpenMyTripsTab,
    this.onOpenProfileTab,
    this.repository,
    this.initialMapView = false,
    this.initialFocusedDestinationId,
    this.singleDestinationOnly = false,
    this.singleDestination,
    this.onBack,
  });

  @override
  State<ExploreDestinationsScreen> createState() =>
      _ExploreDestinationsScreenState();
}

class _ExploreDestinationsScreenState extends State<ExploreDestinationsScreen> {
  static const List<String> _categories = funtaDefaultCategories;
  static const List<String> _locations = funtaDefaultLocations;

  // 9 item per halaman = 1 Trending + 8 Curated (4 baris x 2 kolom penuh)
  static const int _pageLimit = 9;

  late String _selectedLocation;
  late FuntaExploreFilter _filters;
  String _searchQuery = '';
  bool _isMapView = false;
  FuntaDestinationItem? _onlyDestination;
  bool _isLocating = false;
  FuntaUserLocation? _userLocation;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  List<DestinationModel> _destinations = const [];
  DestinationPaginationMeta _meta = const DestinationPaginationMeta(
    total: 0,
    page: 1,
    limit: _pageLimit,
    totalPages: 1,
  );

  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  late Set<String> _favoriteIds;
  late Set<String> _bookmarkedIds;
  late Set<String> _addedTripIds;
  Timer? _searchDebounce;
  int _requestSequence = 0;

  DestinationRepository get _repository =>
      widget.repository ?? DestinationRepository.instance;

  bool get _hasMorePages => _meta.page < _meta.totalPages;

  @override
  void initState() {
    super.initState();
    _selectedLocation = _normalizeLocation(widget.initialLocation);
    _isMapView = widget.initialMapView;
    _onlyDestination =
        widget.singleDestinationOnly ? widget.singleDestination : null;
    _filters = FuntaExploreFilter(
      category: _normalizeCategory(widget.initialCategory),
    );
    _favoriteIds = Set<String>.from(widget.favoriteIds ?? const {});
    _bookmarkedIds = Set<String>.from(widget.bookmarkedIds ?? const {});
    _addedTripIds = Set<String>.from(widget.tripIds ?? const {});
    _userLocation = FuntaLocationService.instance.lastLocation;
    _scrollCtrl.addListener(_onScroll);
    _fetchDestinations(page: 1, append: false);
  }

  @override
  void didUpdateWidget(covariant ExploreDestinationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.favoriteIds != null) {
      _favoriteIds = Set<String>.from(widget.favoriteIds!);
    }
    if (widget.bookmarkedIds != null) {
      _bookmarkedIds = Set<String>.from(widget.bookmarkedIds!);
    }
    if (widget.tripIds != null) {
      _addedTripIds = Set<String>.from(widget.tripIds!);
    }
    var changed = false;
    if (widget.initialLocation != oldWidget.initialLocation) {
      _selectedLocation = _normalizeLocation(widget.initialLocation);
      changed = true;
    }
    if (widget.initialCategory != oldWidget.initialCategory) {
      _filters = _filters.copyWith(
        category: _normalizeCategory(widget.initialCategory),
      );
      changed = true;
    }
    if (changed) {
      _fetchDestinations(page: 1, append: false);
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients ||
        _isLoading ||
        _isLoadingMore ||
        !_hasMorePages) {
      return;
    }
    final maxScroll = _scrollCtrl.position.maxScrollExtent;
    final currentScroll = _scrollCtrl.position.pixels;
    if (currentScroll >= maxScroll - 240) {
      _fetchDestinations(page: _meta.page + 1, append: true);
    }
  }

  String _normalizeLocation(String raw) {
    final cityPart = raw.split(',').first.trim().toLowerCase();
    for (final loc in _locations) {
      if (loc.split(',').first.trim().toLowerCase() == cityPart) {
        return loc;
      }
    }
    return _locations.first;
  }

  String _normalizeCategory(String raw) {
    if (_categories.contains(raw)) return raw;
    return 'All';
  }

  String get _selectedCityName => _selectedLocation.split(',').first.trim();

  Future<FuntaUserLocation?> _locateCurrentPosition({
    bool showSuccessToast = true,
  }) async {
    if (_isLocating) return null;
    setState(() => _isLocating = true);

    final result = await FuntaLocationService.instance.getCurrentLocation();
    if (!mounted) return null;

    setState(() => _isLocating = false);

    if (!result.isSuccess || result.location == null) {
      showFuntaToast(
        context,
        result.message,
        action: result.canOpenSettings
            ? SnackBarAction(
                label: 'Settings',
                textColor: FuntaColors.primaryFixed,
                onPressed: () {
                  if (result.status == FuntaLocationStatus.serviceDisabled) {
                    FuntaLocationService.instance.openLocationSettings();
                  } else {
                    FuntaLocationService.instance.openAppSettings();
                  }
                },
              )
            : null,
      );
      return null;
    }

    final resolved = result.location!;
    setState(() => _userLocation = resolved);
    if (showSuccessToast) {
      showFuntaToast(context, 'Location detected near ${resolved.nearestCity}');
    }
    return resolved;
  }

  Future<void> _useCurrentCity() async {
    final resolved = await _locateCurrentPosition(showSuccessToast: false);
    if (!mounted || resolved == null) return;
    setState(() {
      _selectedLocation = resolved.nearestLocation;
      _filters = _filters.copyWith(category: 'All');
    });
    showFuntaToast(context, 'Showing places near ${resolved.nearestCity}');
    _fetchDestinations(page: 1, append: false);
  }

  Future<void> _fetchDestinations({
    int page = 1,
    bool append = false,
  }) async {
    final seq = ++_requestSequence;

    setState(() {
      if (append) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    final isNearestSort = _filters.sortMode == FuntaExploreSortMode.nearest;
    final hasMatchingCityGps = _userLocation != null &&
        _userLocation!.nearestCity.toLowerCase() ==
            _selectedCityName.toLowerCase();
    final nearestOrigin = isNearestSort
        ? (hasMatchingCityGps
            ? (lat: _userLocation!.latitude, lng: _userLocation!.longitude)
            : SmartLoopService.centerCoordForCity(_selectedCityName))
        : null;

    try {
      final result = await _repository.fetchDestinations(
        city: _selectedCityName,
        category: _filters.category,
        search: _searchQuery,
        sort: _filters.sortMode.name,
        duration: _filters.durationApiValue,
        minRating: _filters.minRating > 0 ? _filters.minRating : null,
        lat: nearestOrigin?.lat,
        lng: nearestOrigin?.lng,
        page: page,
        limit: (_isMapView &&
                _onlyDestination == null &&
                widget.initialFocusedDestinationId != null)
            ? 50
            : _pageLimit,
      );

      if (!mounted || seq != _requestSequence) return;

      setState(() {
        _destinations = append
            ? [..._destinations, ...result.destinations]
            : result.destinations;
        _meta = result.meta;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } on DestinationApiException catch (e) {
      if (!mounted || seq != _requestSequence) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted || seq != _requestSequence) return;
      setState(() {
        _errorMessage = 'Failed to load destinations. Please try again.';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _onlyDestination = null;
      _searchQuery = value;
    });
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _fetchDestinations(page: 1, append: false);
    });
  }

  Future<void> _openFilterSheet() async {
    final updated = await showFuntaExploreFilterSheet(
      context: context,
      initialFilter: _filters,
      categories: _categories,
      onPreviewCount: (draft) async {
        final useUserCoords = _userLocation != null &&
            draft.sortMode == FuntaExploreSortMode.nearest;
        final res = await _repository.fetchDestinations(
          city: _selectedCityName,
          category: draft.category,
          search: _searchQuery,
          sort: draft.sortMode.name,
          duration: draft.durationApiValue,
          minRating: draft.minRating > 0 ? draft.minRating : null,
          lat: useUserCoords ? _userLocation!.latitude : null,
          lng: useUserCoords ? _userLocation!.longitude : null,
          page: 1,
          limit: 1,
        );
        return res.meta.total;
      },
    );

    if (!mounted || updated == null) return;

    if (updated.sortMode == FuntaExploreSortMode.nearest &&
        _userLocation == null) {
      await _locateCurrentPosition(showSuccessToast: false);
      if (!mounted) return;
    }

    setState(() => _filters = updated);
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.jumpTo(0);
    }
    final modeNote = updated.transportMode != null
        ? ' · ${funtaTransportModeLabel(updated.transportMode!)} ETA'
        : '';
    showFuntaToast(context, 'Filters updated$modeNote');
    _fetchDestinations(page: 1, append: false);
  }

  void _resetFilters() {
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    setState(() {
      _filters = const FuntaExploreFilter();
      _searchQuery = '';
    });
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.jumpTo(0);
    }
    _fetchDestinations(page: 1, append: false);
  }

  Future<void> _openDetails(DestinationModel dest) async {
    DestinationModel resolved = dest;
    try {
      resolved = await _repository.fetchDestinationById(dest.id);
    } catch (_) {
      // Fallback to list item when single-item endpoint fails.
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationDetailsScreen(
          destination: resolved.toFuntaDestinationItem(),
          initialIsFavorite: _favoriteIds.contains(resolved.id),
          initialIsBookmarked: _bookmarkedIds.contains(resolved.id),
          initialIsAddedToTrip: _addedTripIds.contains(resolved.id),
          onToggleFavorite: () =>
              _toggleFavorite(resolved.id, resolved.name, showMessage: false),
          onToggleBookmark: () =>
              _toggleBookmark(resolved.id, resolved.name, showMessage: false),
          onToggleAddToTrip: () =>
              _toggleAddToTrip(resolved.id, resolved.name, showMessage: false),
        ),
      ),
    );
  }

  void _toggleFavorite(String id, String name, {bool showMessage = true}) {
    late bool isNowFav;
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
        isNowFav = false;
      } else {
        _favoriteIds.add(id);
        isNowFav = true;
      }
    });
    widget.onToggleFavorite?.call(id);
    if (showMessage) {
      showFuntaToast(
        context,
        isNowFav ? 'Saved $name to favorites' : 'Removed $name from favorites',
      );
    }
  }

  void _toggleBookmark(String id, String name, {bool showMessage = true}) {
    late bool isNowBookmarked;
    setState(() {
      if (_bookmarkedIds.contains(id)) {
        _bookmarkedIds.remove(id);
        isNowBookmarked = false;
      } else {
        _bookmarkedIds.add(id);
        isNowBookmarked = true;
      }
    });
    widget.onToggleBookmark?.call(id);
    if (showMessage) {
      showFuntaToast(
        context,
        isNowBookmarked
            ? 'Saved $name to bookmarks'
            : 'Removed $name from bookmarks',
      );
    }
  }

  void _toggleAddToTrip(String id, String name, {bool showMessage = true}) {
    late bool isNowAdded;
    setState(() {
      if (_addedTripIds.contains(id)) {
        _addedTripIds.remove(id);
        isNowAdded = false;
      } else {
        _addedTripIds.add(id);
        isNowAdded = true;
      }
    });
    widget.onToggleTrip?.call(id);
    if (showMessage) {
      showFuntaToast(
        context,
        isNowAdded
            ? 'Added $name to your trip'
            : 'Removed $name from your trip',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final cityName = _selectedCityName;

    if (_isMapView) {
      final mapItems = _onlyDestination != null
          ? <FuntaDestinationItem>[_onlyDestination!]
          : _destinations.map((e) => e.toFuntaDestinationItem()).toList();

      return ExploreMapScreen(
        selectedLocation: _selectedLocation,
        selectedCategory: _filters.category,
        searchQuery: _searchQuery,
        searchController: _searchCtrl,
        destinations: mapItems,
        locations: _locations,
        categories: _categories,
        addedTripIds: _addedTripIds,
        initialSelectedId: widget.initialFocusedDestinationId,
        centerOnSelected: widget.initialFocusedDestinationId != null,
        userLocation: _userLocation != null
            ? LatLng(_userLocation!.latitude, _userLocation!.longitude)
            : null,
        isLocating: _isLocating,
        onUseCurrentLocation: _useCurrentCity,
        onUserLocationUpdated: (pos) {
          if (mounted) {
            setState(() => _userLocation = pos);
          }
        },
        activeFilterCount: _filters.activeCount,
        transportMode: _filters.transportMode,
        onSelectTransportMode: (mode) {
          setState(() {
            _filters = mode == null
                ? _filters.copyWith(clearTransportMode: true)
                : _filters.copyWith(transportMode: mode);
          });
        },
        showBottomNav: widget.showBottomNav,
        onSelectLocation: (loc) {
          setState(() {
            _onlyDestination = null;
            _selectedLocation = loc;
            _filters = _filters.copyWith(category: 'All');
          });
          showFuntaToast(
            context,
            'Showing curated places in ${loc.split(',').first}',
          );
          _fetchDestinations(page: 1, append: false);
        },
        onSelectCategory: (cat) {
          setState(() {
            _onlyDestination = null;
            _filters = _filters.copyWith(category: cat);
          });
          _fetchDestinations(page: 1, append: false);
        },
        onSearchChanged: _onSearchChanged,
        onClearSearch: () {
          _searchCtrl.clear();
          _onSearchChanged('');
        },
        onCycleSortMode: _openFilterSheet,
        onResetFilters: () {
          setState(() => _onlyDestination = null);
          _resetFilters();
        },
        onToggleAddToTrip: (item) => _toggleAddToTrip(item.id, item.title),
        onSelectDestination: (item) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DestinationDetailsScreen(
                destination: item,
                initialIsFavorite: _favoriteIds.contains(item.id),
                initialIsBookmarked: _bookmarkedIds.contains(item.id),
                initialIsAddedToTrip: _addedTripIds.contains(item.id),
                onToggleFavorite: () =>
                    _toggleFavorite(item.id, item.title, showMessage: false),
                onToggleBookmark: () =>
                    _toggleBookmark(item.id, item.title, showMessage: false),
                onToggleAddToTrip: () =>
                    _toggleAddToTrip(item.id, item.title, showMessage: false),
              ),
            ),
          );
        },
        onSwitchToList: () => setState(() {
          _onlyDestination = null;
          _isMapView = false;
        }),
        onBackHome: widget.onBackHome ?? () => Navigator.of(context).pop(),
        onBack: widget.onBack,
        onOpenMyTrips: () {
          if (widget.isGuest) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
            return;
          }
          if (widget.onOpenMyTripsTab != null) {
            widget.onOpenMyTripsTab!();
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MyTripsScreen(isGuest: widget.isGuest),
            ),
          );
        },
        onOpenProfile: () {
          if (widget.isGuest) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
            return;
          }
          widget.onOpenProfileTab?.call();
        },
        onShowToast: (message) => showFuntaToast(context, message),
      );
    }

    final trendingDestination =
        _destinations.isNotEmpty ? _destinations.first : null;
    final curatedDestinations = _destinations.length > 1
        ? _destinations.sublist(1)
        : const <DestinationModel>[];

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Sticky Header: Top Bar + Search + Category Filter Pills
                Container(
                  color: FuntaColors.surfaceContainerLowest,
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top App Bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                        child: Row(
                          children: [
                            const Text(
                              'Explore',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Center(
                                child: FuntaLocationPickerPill(
                                  selectedLocation: _selectedLocation,
                                  locations: _locations,
                                  isLocating: _isLocating,
                                  onUseCurrentLocation: _useCurrentCity,
                                  onSelectLocation: (loc) {
                                    setState(() {
                                      _selectedLocation = loc;
                                      _filters =
                                          _filters.copyWith(category: 'All');
                                    });
                                    showFuntaToast(
                                      context,
                                      'Showing curated places in ${loc.split(',').first}',
                                    );
                                    _fetchDestinations(page: 1, append: false);
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: FuntaColors.surfaceSoft,
                              shape: const CircleBorder(
                                side: BorderSide(
                                    color: FuntaColors.surfaceBorder),
                              ),
                              child: InkWell(
                                onTap: () => setState(() => _isMapView = true),
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(
                                    Icons.map_outlined,
                                    size: 20,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Full-Width Search Input with Integrated Filter & Sort Button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: _onSearchChanged,
                          onSubmitted: (_) =>
                              _fetchDestinations(page: 1, append: false),
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: FuntaColors.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search places in $cityName...',
                            hintStyle: const TextStyle(
                              fontSize: 13.5,
                              color: FuntaColors.outline,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: FuntaColors.outline,
                              size: 21,
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_searchQuery.isNotEmpty)
                                    IconButton(
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        _onSearchChanged('');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: FuntaColors.outline,
                                      ),
                                    ),
                                  Material(
                                    color: _filters.activeCount > 0
                                        ? FuntaColors.primaryContainer
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(11),
                                    child: InkWell(
                                      onTap: _openFilterSheet,
                                      borderRadius: BorderRadius.circular(11),
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          border: Border.all(
                                            color: _filters.activeCount > 0
                                                ? FuntaColors.primaryContainer
                                                : FuntaColors.surfaceBorder,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.tune_rounded,
                                          size: 19,
                                          color: _filters.activeCount > 0
                                              ? Colors.white
                                              : FuntaColors.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            filled: true,
                            fillColor: FuntaColors.surfaceSoft,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: FuntaColors.primaryContainer
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Category Filter Pills (Sticky)
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            final active = _filters.category == category;
                            return Material(
                              color: active
                                  ? FuntaColors.primaryContainer
                                  : FuntaColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                onTap: () {
                                  if (_filters.category == category) return;
                                  setState(
                                    () => _filters =
                                        _filters.copyWith(category: category),
                                  );
                                  if (_scrollCtrl.hasClients) {
                                    _scrollCtrl.jumpTo(0);
                                  }
                                  _fetchDestinations(page: 1, append: false);
                                },
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: active
                                          ? Colors.white
                                          : FuntaColors.onSurfaceVariant,
                                    ),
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

                // Scrollable Destinations Body
                Expanded(
                  child: RefreshIndicator(
                    color: FuntaColors.primaryContainer,
                    onRefresh: () => _fetchDestinations(page: 1, append: false),
                    child: ListView(
                      controller: _scrollCtrl,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding:
                          EdgeInsets.fromLTRB(20, 8, 20, 108 + bottomInset),
                      children: [
                        if (_isLoading)
                          const FuntaExploreSkeleton()
                        else if (_errorMessage != null)
                          _ErrorStateCard(
                            message: _errorMessage!,
                            onRetry: () =>
                                _fetchDestinations(page: 1, append: false),
                          )
                        else if (_destinations.isEmpty)
                          _EmptyStateCard(
                            message: _searchQuery.trim().isNotEmpty
                                ? 'No destinations match "$_searchQuery"'
                                : 'No places match your current filters in $cityName',
                            onReset: _resetFilters,
                          )
                        else ...[
                          // Trending / Nearest Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _filters.sortMode ==
                                          FuntaExploreSortMode.nearest
                                      ? 'Nearest in $cityName'
                                      : 'Trending in $cityName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ),
                              if (_filters.transportMode != null)
                                GestureDetector(
                                  onTap: _openFilterSheet,
                                  child: Text(
                                    '${funtaTransportModeLabel(_filters.transportMode!)} · Est. ETA',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primaryContainer,
                                    ),
                                  ),
                                )
                              else
                                GestureDetector(
                                  onTap: () {
                                    if (_filters.activeCount > 0 ||
                                        _searchQuery.trim().isNotEmpty) {
                                      _resetFilters();
                                      showFuntaToast(
                                        context,
                                        'Showing all places in $cityName',
                                      );
                                    } else {
                                      _openFilterSheet();
                                    }
                                  },
                                  child: const Text(
                                    'See All',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primaryContainer,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (trendingDestination != null)
                            Builder(
                              builder: (_) {
                                final item = trendingDestination
                                    .toFuntaDestinationItem();
                                return FuntaExploreTrendingCard(
                                  destination: item,
                                  isAddedToTrip: _addedTripIds
                                      .contains(trendingDestination.id),
                                  travelTimeLabel: funtaEstimateTravelTime(
                                    item.distance,
                                    _filters.transportMode,
                                  ),
                                  onToggleAddToTrip: () => _toggleAddToTrip(
                                    trendingDestination.id,
                                    trendingDestination.name,
                                  ),
                                  onTap: () =>
                                      _openDetails(trendingDestination),
                                );
                              },
                            ),

                          if (curatedDestinations.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Destinations in $cityName',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                Text(
                                  '${_meta.total} ${_meta.total == 1 ? 'place' : 'places'}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: curatedDestinations.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: 0.62,
                              ),
                              itemBuilder: (context, index) {
                                final dest = curatedDestinations[index];
                                final item = dest.toFuntaDestinationItem();
                                return FuntaExploreDestinationCard(
                                  destination: item,
                                  isFavorite: _favoriteIds.contains(dest.id),
                                  isAddedToTrip:
                                      _addedTripIds.contains(dest.id),
                                  travelTimeLabel: funtaEstimateTravelTime(
                                    item.distance,
                                    _filters.transportMode,
                                  ),
                                  onToggleFavorite: () =>
                                      _toggleFavorite(dest.id, dest.name),
                                  onToggleAddToTrip: () =>
                                      _toggleAddToTrip(dest.id, dest.name),
                                  onTap: () => _openDetails(dest),
                                );
                              },
                            ),
                          ],

                          // Footer Pagination Status
                          const SizedBox(height: 20),
                          if (_isLoadingMore)
                            const FuntaExploreLoadMoreSkeleton()
                          else if (!_hasMorePages && _destinations.length > 1)
                            Center(
                              child: Text(
                                'All ${_meta.total} destinations loaded',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: FuntaColors.outline,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (widget.showBottomNav)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FuntaHomeBottomNav(
                  bottomInset: bottomInset,
                  activeTab: 'explore',
                  onHome:
                      widget.onBackHome ?? () => Navigator.of(context).pop(),
                  onExplore: () => showFuntaToast(
                      context, 'You are exploring destinations.'),
                  onPlan: () {
                    if (widget.isGuest) {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PlanFirstTripScreen(),
                      ),
                    );
                  },
                  onMyTrips: () {
                    if (widget.isGuest) {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                      return;
                    }
                    if (widget.onOpenMyTripsTab != null) {
                      widget.onOpenMyTripsTab!();
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MyTripsScreen(isGuest: widget.isGuest),
                      ),
                    );
                  },
                  onProfile: () {
                    if (widget.isGuest) {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                      return;
                    }
                    widget.onOpenProfileTab?.call();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorStateCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorStateCard({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F7FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FuntaColors.surfaceBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 28,
            color: FuntaColors.primaryContainer,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: FuntaColors.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final String message;
  final VoidCallback onReset;

  const _EmptyStateCard({
    required this.message,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F7FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FuntaColors.surfaceBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 28,
            color: FuntaColors.primaryContainer,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onReset,
            child: const Text(
              'Reset Filters',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: FuntaColors.primaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
