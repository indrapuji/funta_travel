import 'dart:async';
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../data/destinations_data.dart';
import '../data/festivals_data.dart';
import '../models/user_profile_models.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_buttons.dart';
import '../widgets/funta_skeleton.dart';
import '../widgets/home_bottom_nav.dart';
import '../widgets/home_cards.dart';
import '../widgets/location_picker_pill.dart';
import 'active_multi_day_trip_screen.dart';
import 'active_single_day_trip_screen.dart';
import 'add_trip_screen.dart';
import 'destination_details_screen.dart';
import 'explore_destinations_screen.dart';
import 'festival_details_screen.dart';
import 'festivals_events_screen.dart';
import 'login_screen.dart';
import 'my_trips_screen.dart';
import 'my_trips_section.dart';
import 'notifications_screen.dart';
import 'picked_for_you_screen.dart';
import 'plan_first_trip_screen.dart';
import '../widgets/funta_smart_image.dart';

class _CityTip {
  final String tip;
  final String routeLabel;
  final String? presetId;

  const _CityTip({
    required this.tip,
    required this.routeLabel,
    this.presetId,
  });
}

class HomeScreen extends StatefulWidget {
  final String userName;
  final bool isGuest;
  final String? authToken;
  final int tripsRefreshTick;
  final bool showBottomNav;
  final Set<String>? favoriteIds;
  final Set<String>? bookmarkedIds;
  final Set<String>? tripIds;
  final ValueChanged<String>? onToggleFavorite;
  final ValueChanged<String>? onToggleBookmark;
  final ValueChanged<String>? onToggleTrip;
  final void Function(String location, String category)? onOpenExploreTab;
  final VoidCallback? onOpenMyTripsTab;
  final VoidCallback? onOpenProfileTab;
  final VoidCallback? onTripsChanged;
  final ValueChanged<bool>? onHasTripsChanged;
  final ValueChanged<String>? onLocationChanged;
  final TravelPreferencesData? preferences;

  const HomeScreen({
    super.key,
    required this.userName,
    this.isGuest = false,
    this.authToken,
    this.tripsRefreshTick = 0,
    this.showBottomNav = true,
    this.favoriteIds,
    this.bookmarkedIds,
    this.tripIds,
    this.onToggleFavorite,
    this.onToggleBookmark,
    this.onToggleTrip,
    this.onOpenExploreTab,
    this.onOpenMyTripsTab,
    this.onOpenProfileTab,
    this.onTripsChanged,
    this.onHasTripsChanged,
    this.onLocationChanged,
    this.preferences,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _homeDestinationLimit = 5;
  static const double _heroContentHeight = 356;
  static const double _sheetOverlap = 24;

  String _selectedLocation = funtaDefaultLocations.first;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedFestivalCity = 'All';
  bool _hasUserTrips = false;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final ValueNotifier<double> _heroParallax = ValueNotifier<double>(0.0);
  ScrollController? _activeSheetScrollController;
  double _lastInitialSheetSize = 0.55;
  double _lastMaxSheetSize = 0.90;
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  final List<String> _locations = funtaDefaultLocations;
  final List<String> _categories = funtaDefaultCategories;
  List<FuntaDestinationItem> _destinations = const [];
  List<FuntaFestivalItem> _festivals = const [];
  Map<String, _CityTip> _tipsByCity = const {};
  bool _isLoadingCatalog = true;
  bool _isLocating = false;
  bool _isPreviewingRoute = false;
  String? _catalogError;
  int _requestSequence = 0;

  String get _selectedCityName => _selectedLocation.split(',').first.trim();

  _CityTip get _activeTip =>
      _tipsByCity[_selectedCityName] ??
      _tipsByCity['Jakarta'] ??
      const _CityTip(
        tip: 'Loading smart route tip...',
        routeLabel: 'Circular Loop',
      );

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_onSheetSizeChanged);
    _loadCityDestinations();
    _loadFestivalsAndTips();
  }

  void _onSheetSizeChanged() {
    if (!_sheetController.isAttached) return;
    final span = _lastMaxSheetSize - _lastInitialSheetSize;
    final next = span > 0.001
        ? ((_sheetController.size - _lastInitialSheetSize) / span)
            .clamp(0.0, 1.0)
        : 0.0;
    if ((next - _heroParallax.value).abs() > 0.001) {
      _heroParallax.value = next;
    }
  }

  Future<void> _loadFestivalsAndTips() async {
    try {
      final results = await Future.wait([
        FuntaApiRepository.instance.fetchFestivals(),
        FuntaApiRepository.instance.fetchTips(),
      ]);
      if (!mounted) return;
      final festivalItems = results[0].map(FuntaFestivalItem.fromJson).toList();
      final tipMap = <String, _CityTip>{};
      for (final raw in results[1]) {
        final city = (raw['city'] as String? ?? '').trim();
        if (city.isEmpty) continue;
        tipMap[city] = _CityTip(
          tip: (raw['tip'] as String? ?? '').trim(),
          routeLabel: (raw['route_label'] as String? ?? '').trim(),
          presetId: (raw['preset_id'] as String?)?.trim(),
        );
      }
      setState(() {
        _festivals = festivalItems;
        _tipsByCity = tipMap;
      });
    } catch (_) {
      // Leave current state intact on transient errors.
    }
  }

  Future<void> _loadCityDestinations({bool forceRefresh = false}) async {
    final seq = ++_requestSequence;
    if (forceRefresh || _destinations.isEmpty) {
      setState(() {
        _isLoadingCatalog = true;
        _catalogError = null;
      });
    }

    try {
      final response = await DestinationRepository.instance.fetchDestinations(
        city: _selectedCityName,
        category: _selectedCategory,
        search: _searchQuery.trim(),
        page: 1,
        limit: _homeDestinationLimit,
      );
      if (!mounted || seq != _requestSequence) return;
      setState(() {
        _destinations = response.destinations
            .map((d) => d.toFuntaDestinationItem())
            .toList();
        _isLoadingCatalog = false;
        _catalogError = null;
      });
    } catch (_) {
      if (!mounted || seq != _requestSequence) return;
      setState(() {
        _catalogError = 'Unable to load destinations from server.';
        _isLoadingCatalog = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _loadCityDestinations(forceRefresh: true);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    setState(() => _searchQuery = '');
    _loadCityDestinations(forceRefresh: true);
  }

  void _scrollToTop() {
    final innerCtrl = _activeSheetScrollController;
    if (innerCtrl != null && innerCtrl.hasClients && innerCtrl.offset > 0) {
      innerCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
    if (_sheetController.isAttached &&
        _sheetController.size > _lastInitialSheetSize + 0.001) {
      _sheetController.animateTo(
        _lastInitialSheetSize,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    _sheetController.removeListener(_onSheetSizeChanged);
    _sheetController.dispose();
    _heroParallax.dispose();
    super.dispose();
  }

  String get _displayName {
    final trimmed = widget.userName.trim();
    if (trimmed.isEmpty || trimmed == 'Guest Explorer') {
      return 'Indra';
    }
    return trimmed;
  }

  String get _firstName {
    return _displayName.split(RegExp(r'\s+')).first;
  }

  void _showToast(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: Duration(milliseconds: action != null ? 3800 : 2200),
        ),
      );
  }

  Future<void> _useCurrentLocation() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    final result = await FuntaLocationService.instance.getCurrentLocation();
    if (!mounted) return;

    setState(() => _isLocating = false);

    if (!result.isSuccess || result.location == null) {
      _showToast(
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
      return;
    }

    final resolved = result.location!;
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    setState(() {
      _selectedLocation = resolved.nearestLocation;
      _selectedCategory = 'All';
      _searchQuery = '';
    });
    widget.onLocationChanged?.call(resolved.nearestLocation);
    _loadCityDestinations(forceRefresh: true);
    _showToast('Location detected: ${resolved.nearestCity}');
  }

  void _openLogin() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openExplore() {
    if (widget.onOpenExploreTab != null) {
      widget.onOpenExploreTab!(_selectedLocation, _selectedCategory);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreDestinationsScreen(
          initialLocation: _selectedLocation,
          initialCategory: _selectedCategory,
          isGuest: widget.isGuest,
          favoriteIds: widget.favoriteIds,
          bookmarkedIds: widget.bookmarkedIds,
          tripIds: widget.tripIds,
          onToggleFavorite: widget.onToggleFavorite,
          onToggleBookmark: widget.onToggleBookmark,
          onToggleTrip: widget.onToggleTrip,
        ),
      ),
    );
  }

  void _openMyTrips() {
    if (widget.isGuest) {
      _openLogin();
      return;
    }
    if (widget.onOpenMyTripsTab != null) {
      widget.onOpenMyTripsTab!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MyTripsScreen(
          isGuest: widget.isGuest,
          authToken: widget.authToken,
          onTripsChanged: widget.onTripsChanged,
          onOpenExploreTab: _openExplore,
          onOpenProfileTab: _openProfile,
        ),
      ),
    );
  }

  void _openAddTrip() {
    if (widget.isGuest) {
      _openLogin();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTripScreen(
          authToken: widget.authToken,
          isGuest: widget.isGuest,
          initialCity: _selectedLocation,
          onSave: (created) {
            widget.onTripsChanged?.call();
            if (!mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Trip "${created.title}" added.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        ),
      ),
    );
  }

  void _openPlanFirstTrip({bool isFirstTrip = true}) {
    if (widget.isGuest) {
      _openLogin();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlanFirstTripScreen(
          isFirstTrip: isFirstTrip,
          initialDestination: _selectedLocation,
          initialPreferences: widget.preferences,
        ),
      ),
    );
  }

  Future<void> _previewSmartCityRoute() async {
    if (_isPreviewingRoute) return;
    setState(() => _isPreviewingRoute = true);

    try {
      final cityShort = _selectedCityName;
      final presets =
          await FuntaApiRepository.instance.fetchRoutePresets(city: cityShort);
      if (!mounted) return;

      final preferredId = _activeTip.presetId;
      Map<String, dynamic>? preset;
      if (preferredId != null && preferredId.isNotEmpty) {
        for (final p in presets) {
          if (p['id'] == preferredId) {
            preset = p;
            break;
          }
        }
      }
      preset ??= presets.isNotEmpty ? presets.first : null;

      final durationDays =
          ((preset?['duration_days'] as num?)?.toInt() ?? 1).clamp(1, 7);
      final title = (preset?['title'] as String?)?.trim().isNotEmpty == true
          ? (preset!['title'] as String).trim()
          : '$cityShort Smart Loop';
      final resolvedCity =
          (preset?['city'] as String?)?.trim().isNotEmpty == true
              ? (preset!['city'] as String).trim()
              : _selectedLocation;
      final hotel = (preset?['hotel'] as String?)?.trim().isNotEmpty == true
          ? (preset!['hotel'] as String).trim()
          : '$cityShort Central Stay';
      final transport =
          (preset?['transport'] as String?)?.trim().isNotEmpty == true
              ? (preset!['transport'] as String).trim()
              : 'Public Transit';
      final stopIds =
          (preset?['stop_ids'] as List?)?.whereType<String>().toList() ??
              const <String>[];

      final preferredPace = switch (widget.preferences?.dailyPace) {
        TravelDailyPace.relaxed => 'Relaxed',
        TravelDailyPace.fast => 'Packed',
        _ => 'Balanced',
      };

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PickedForYouScreen(
            isMulti: durationDays > 1,
            totalDays: durationDays,
            tripName: title,
            destination: resolvedCity,
            hotel: hotel,
            transport: transport,
            departureTime: '08:00',
            returnTime: durationDays > 1 ? '19:30' : '20:00',
            pace: preferredPace,
            initialPreferences: widget.preferences,
            initialStopIds: stopIds.isNotEmpty ? stopIds : null,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _openPlanFirstTrip(isFirstTrip: !_hasUserTrips);
    } finally {
      if (mounted) {
        setState(() => _isPreviewingRoute = false);
      }
    }
  }

  void _openProfile() {
    if (widget.isGuest) {
      _openLogin();
      return;
    }
    if (widget.onOpenProfileTab != null) {
      widget.onOpenProfileTab!();
      return;
    }
    _openLogin();
  }

  void _openDestinationDetails(FuntaDestinationItem dest) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationDetailsScreen(
          destination: dest,
          initialIsFavorite: widget.favoriteIds?.contains(dest.id) ?? false,
          initialIsBookmarked: widget.bookmarkedIds?.contains(dest.id) ?? false,
          initialIsAddedToTrip: widget.tripIds?.contains(dest.id) ?? false,
          onToggleFavorite: widget.onToggleFavorite != null
              ? () => widget.onToggleFavorite!(dest.id)
              : null,
          onToggleBookmark: widget.onToggleBookmark != null
              ? () => widget.onToggleBookmark!(dest.id)
              : null,
          onToggleAddToTrip: widget.onToggleTrip != null
              ? () => widget.onToggleTrip!(dest.id)
              : null,
        ),
      ),
    );
  }

  void _openFestivalDestination(FuntaFestivalItem festival) {
    final localMatch = _destinations
        .where((d) => d.id == festival.destinationId)
        .cast<FuntaDestinationItem?>()
        .firstWhere((_) => true, orElse: () => null);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FestivalDetailsScreen(
          festival: festival,
          initialDestination: localMatch,
          initialIsAddedToTrip:
              widget.tripIds?.contains(festival.destinationId) ?? false,
          onToggleAddToTrip: widget.onToggleTrip != null
              ? () => widget.onToggleTrip!(festival.destinationId)
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final heroTotalHeight = _heroContentHeight + topInset;
    const double topBarHeight = 40;
    const double topBarTopGap = 16;
    const double sheetStopGapBelowTopBar = 12;

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          final sheetTopPinned =
              topInset + topBarTopGap + topBarHeight + sheetStopGapBelowTopBar;
          final sheetTopInitial = heroTotalHeight - _sheetOverlap;
          final maxChildSize =
              ((availableHeight - sheetTopPinned) / availableHeight)
                  .clamp(0.45, 0.95);
          final minChildSize =
              ((availableHeight - sheetTopInitial) / availableHeight)
                  .clamp(0.25, maxChildSize);
          _lastInitialSheetSize = minChildSize;
          _lastMaxSheetSize = maxChildSize;

          return Stack(
            children: [
              // Layer 1: Fixed full-bleed sunrise hero backdrop
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: heroTotalHeight,
                child: _buildHeroBackdrop(),
              ),

              // Layer 2: Stationary hero copy & search bar behind the rising sheet
              Positioned(
                top: topInset + topBarTopGap + topBarHeight,
                left: 0,
                right: 0,
                height: (_heroContentHeight -
                        _sheetOverlap -
                        topBarTopGap -
                        topBarHeight)
                    .clamp(0.0, availableHeight),
                child: _buildHeroBody(),
              ),

              // Layer 3: Sheet rises over hero/search bar, stops below location bar,
              // then only its inner content scrolls (and reverses on scroll down).
              DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: minChildSize,
                minChildSize: minChildSize,
                maxChildSize: maxChildSize,
                expand: true,
                builder: (context, sheetScrollController) {
                  _activeSheetScrollController = sheetScrollController;
                  return _buildBottomSheetShell(
                    sheetScrollController: sheetScrollController,
                    bottomInset: bottomInset,
                  );
                },
              ),

              // Layer 4: Pinned location pill, notifications & avatar above the sheet
              Positioned(
                top: topInset + topBarTopGap,
                left: 20,
                right: 20,
                child: _buildHeroTopBar(),
              ),

              if (widget.showBottomNav)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: FuntaHomeBottomNav(
                    bottomInset: bottomInset,
                    onHome: _scrollToTop,
                    onExplore: _openExplore,
                    onPlan: () =>
                        _openPlanFirstTrip(isFirstTrip: !_hasUserTrips),
                    onMyTrips: _openMyTrips,
                    onProfile: _openProfile,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroBackdrop() {
    return ClipRect(
      child: ValueListenableBuilder<double>(
        valueListenable: _heroParallax,
        builder: (context, progress, imageChild) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Transform.translate(
                offset: Offset(0, -24 * progress),
                child: Transform.scale(
                  scale: 1.0 + (0.08 * progress),
                  alignment: Alignment.center,
                  child: imageChild,
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xA6000000),
                      Color(0x40000000),
                      Color(0xE6000000),
                    ],
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              if (progress > 0)
                ColoredBox(
                  color: Colors.black.withValues(alpha: 0.28 * progress),
                ),
            ],
          );
        },
        child: FuntaSmartImage(
          'assets/images/jakarta_waterfront_loop.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF4738E0),
                  Color(0xFF2F2F42),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<double>(
              valueListenable: _heroParallax,
              builder: (context, progress, copyChild) {
                final opacity = (1.0 - (progress * 1.35)).clamp(0.0, 1.0);
                return Opacity(
                  opacity: opacity,
                  child: Transform.translate(
                    offset: Offset(0, -28 * progress),
                    child: copyChild,
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.isGuest
                        ? 'WELCOME TO FUNTA'
                        : 'GOOD MORNING, ${_firstName.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.25,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primaryFixedDim,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Make Every Journey Count.',
                    style: TextStyle(
                      fontSize: 30,
                      height: 1.18,
                      letterSpacing: -0.6,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(
                      'Plan smarter routes and explore more places without wasting time backtracking.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildGlassSearchBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroTopBar() {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FuntaLocationPickerPill(
              selectedLocation: _selectedLocation,
              locations: _locations,
              isLocating: _isLocating,
              isGlass: true,
              onUseCurrentLocation: _useCurrentLocation,
              onSelectLocation: (loc) {
                _searchDebounce?.cancel();
                _searchCtrl.clear();
                setState(() {
                  _selectedLocation = loc;
                  _selectedCategory = 'All';
                  _searchQuery = '';
                });
                widget.onLocationChanged?.call(loc);
                _loadCityDestinations(forceRefresh: true);
                _showToast('Showing top places in ${loc.split(',').first}');
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        if (widget.isGuest)
          Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            elevation: 2,
            shadowColor: Colors.black.withValues(alpha: 0.16),
            child: InkWell(
              onTap: _openLogin,
              customBorder: const StadiumBorder(),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                child: Text(
                  'Sign In',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
            ),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: CircleBorder(
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NotificationsScreen(
                              onExploreDestinations: _openExplore,
                            ),
                          ),
                        );
                      },
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 20,
                              color: FuntaColors.onPrimary,
                            ),
                            Positioned(
                              top: 9,
                              right: 9,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: FuntaColors.tertiaryFixedDim,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    width: 1.5,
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
              const SizedBox(width: 8),
              InkWell(
                onTap: _openProfile,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        FuntaColors.primaryContainer,
                        FuntaColors.primary,
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _firstName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildGlassSearchBar() {
    final hint = widget.isGuest
        ? 'Search destinations, cities, or places...'
        : 'Search places in $_selectedCityName...';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            onSubmitted: (_) => _loadCityDestinations(forceRefresh: true),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: FuntaColors.onSurface,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 13,
                color: FuntaColors.onSurfaceVariant,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: FuntaColors.primary,
                size: 20,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: _clearSearch,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    )
                  : null,
              filled: true,
              fillColor:
                  FuntaColors.surfaceContainerLowest.withValues(alpha: 0.95),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(
                  color: FuntaColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSheetShell({
    required ScrollController sheetScrollController,
    required double bottomInset,
  }) {
    const sheetRadius = BorderRadius.vertical(top: Radius.circular(24));

    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: sheetRadius,
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: sheetRadius,
        child: Stack(
          children: [
            Positioned.fill(
              child: RefreshIndicator(
                color: FuntaColors.primaryContainer,
                edgeOffset: 8,
                onRefresh: () => _loadCityDestinations(forceRefresh: true),
                child: SingleChildScrollView(
                  controller: sheetScrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(0, 24, 0, 120 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_searchQuery.trim().isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _buildSearchResultsPanel(),
                        ),
                        const SizedBox(height: 20),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ListenableBuilder(
                          listenable: ActiveTripProgressService.instance,
                          builder: (context, _) {
                            final activeTrip = widget.isGuest
                                ? null
                                : ActiveTripProgressService
                                    .instance.latestInProgressTrip;
                            if (activeTrip != null) {
                              return _buildInProgressBanner(activeTrip);
                            }
                            return _buildSmartPlannerBanner();
                          },
                        ),
                      ),
                      MyTripsSection(
                        isGuest: widget.isGuest,
                        authToken: widget.authToken,
                        refreshTick: widget.tripsRefreshTick,
                        onLoginTap: _openLogin,
                        onCreateTrip: () =>
                            _openPlanFirstTrip(isFirstTrip: true),
                        onAddTrip: _openAddTrip,
                        onViewItinerary: (_) => _openMyTrips(),
                        onSeeAll: _openMyTrips,
                        topSpacing: 16,
                        showTopDivider: true,
                        bottomSpacing: 20,
                        horizontalPadding: 20,
                        onHasTripsChanged: (hasTrips) {
                          if (_hasUserTrips != hasTrips) {
                            setState(() => _hasUserTrips = hasTrips);
                          }
                          widget.onHasTripsChanged?.call(hasTrips);
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFestivalsSection(),
                            const SizedBox(height: 20),
                            _buildExploreSection(),
                            const SizedBox(height: 20),
                            FuntaSmartTipCard(
                              tip: _activeTip.tip,
                              routeLabel: _activeTip.routeLabel,
                              actionLabel: _isPreviewingRoute
                                  ? 'Loading Route...'
                                  : 'Preview Route',
                              onLearnMore: _previewSmartCityRoute,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Subtle top fade & drag handle so scrolled content melts cleanly under the rounded edge
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 24,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        FuntaColors.surfaceContainerLowest,
                        FuntaColors.surfaceContainerLowest
                            .withValues(alpha: 0.85),
                        FuntaColors.surfaceContainerLowest
                            .withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resumeActiveTrip(ActiveInProgressTrip activeTrip) {
    if (activeTrip.isMultiDay) {
      final multi = activeTrip.multiDay!;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ActiveMultiDayTripScreen(
            tripName: multi.tripName,
            hotel: multi.hotel,
            transport: multi.transport,
            departureTime: multi.departureTime,
            dayPlans: multi.dayPlans,
            isCustomTrip: multi.isCustomTrip,
            initialDayIdx: multi.activeDayIdx,
            initialVisitedMap: multi.visitedMap,
          ),
        ),
      );
      return;
    }

    final single = activeTrip.singleDay!;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActiveSingleDayTripScreen(
          tripName: single.tripName,
          hotel: single.hotel,
          transport: single.transport,
          departureTime: single.departureTime,
          returnTime: single.returnTime,
          distLabel: single.distLabel,
          isCustom: single.isCustom,
          stops: single.stops,
          initialVisitedIds: single.visitedIds,
        ),
      ),
    );
  }

  Widget _buildInProgressBanner(ActiveInProgressTrip activeTrip) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            FuntaColors.onPrimaryFixedVariant,
            FuntaColors.primary,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.primary.withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _resumeActiveTrip(activeTrip),
          child: Stack(
            children: [
              Positioned(
                right: -24,
                top: -24,
                child: IgnorePointer(
                  child: CustomPaint(
                    size: const Size(144, 144),
                    painter: _HeroRouteRingsPainter(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_circle_outline_rounded,
                                size: 13.5,
                                color: FuntaColors.primary,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'In Progress · Auto-saved',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            activeTrip.typeLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeTrip.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  height: 1.25,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.onPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activeTrip.metaLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.3,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${activeTrip.progressPct}%',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: activeTrip.progressRatio.clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          FuntaColors.surfaceContainerLowest,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Resume where you left off',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: FuntaColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(999),
                          elevation: 2,
                          shadowColor: Colors.black.withValues(alpha: 0.14),
                          child: InkWell(
                            onTap: () => _resumeActiveTrip(activeTrip),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Continue',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primary,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: FuntaColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildSearchResultsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Results in $_selectedCityName (${_destinations.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            GestureDetector(
              onTap: _clearSearch,
              child: const Text(
                'Clear',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_isLoadingCatalog)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: FuntaColors.primaryContainer,
              ),
            ),
          )
        else if (_destinations.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'No places match "$_searchQuery" in $_selectedCityName.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < _destinations.length; i++) ...[
                _buildSearchResultRow(_destinations[i]),
                if (i < _destinations.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildSearchResultRow(FuntaDestinationItem dest) {
    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _openDestinationDetails(dest),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: _buildDestinationImage(dest, height: 48),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dest.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${dest.categoryLabel} · ${dest.duration} · ${dest.distance}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: FuntaColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmartPlannerBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            FuntaColors.onPrimaryFixedVariant,
            FuntaColors.primary,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.primary.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -24,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size(144, 144),
                painter: _HeroRouteRingsPainter(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E006A).withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'SMART ROUTE PLANNER',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 0.7,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Where do you want to explore?',
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                  elevation: 3,
                  shadowColor: Colors.black.withValues(alpha: 0.16),
                  child: InkWell(
                    onTap: () =>
                        _openPlanFirstTrip(isFirstTrip: !_hasUserTrips),
                    borderRadius: BorderRadius.circular(999),
                    child: const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: FuntaColors.primary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'New Trip',
                            style: TextStyle(
                              fontSize: 13,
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
          ),
        ],
      ),
    );
  }

  Widget _buildFestivalsSection() {
    final filtered = (_selectedFestivalCity == 'All'
        ? [..._festivals]
        : _festivals.where((f) => f.city == _selectedFestivalCity).toList())
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final featured = filtered.isNotEmpty ? filtered.first : null;
    final secondaryVisible = filtered.length > 1
        ? filtered.skip(1).take(2).toList()
        : const <FuntaFestivalItem>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Festivals & Events',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: FuntaColors.tertiaryFixed,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                '2026–2027',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onTertiaryFixed,
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FestivalsEventsScreen(
                      initialCity: _selectedFestivalCity,
                      favoriteIds: widget.favoriteIds,
                      tripIds: widget.tripIds,
                      onToggleFavorite: widget.onToggleFavorite,
                      onToggleTrip: widget.onToggleTrip,
                      onOpenExplore: _openExplore,
                      onOpenMyTrips: _openMyTrips,
                      onOpenProfile: _openProfile,
                    ),
                  ),
                );
              },
              child: const Text(
                'See All',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: funtaFestivalCityFilters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final city = funtaFestivalCityFilters[index];
              final active = _selectedFestivalCity == city;
              final label = city == 'All' ? 'All (${_festivals.length})' : city;
              return Material(
                color: active
                    ? FuntaColors.primaryContainer
                    : FuntaColors.surfaceContainerLow,
                shape: const StadiumBorder(),
                child: InkWell(
                  onTap: () {
                    setState(() => _selectedFestivalCity = city);
                  },
                  customBorder: const StadiumBorder(),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w500,
                          color: active
                              ? FuntaColors.onPrimary
                              : FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (featured != null) ...[
          _buildFeaturedFestivalCard(featured),
          if (secondaryVisible.isNotEmpty) const SizedBox(height: 10),
        ],
        for (int i = 0; i < secondaryVisible.length; i++) ...[
          _buildSecondaryFestivalRow(secondaryVisible[i]),
          if (i < secondaryVisible.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildFeaturedFestivalCard(FuntaFestivalItem festival) {
    return GestureDetector(
      onTap: () => _openFestivalDestination(festival),
      child: Container(
        height: 192,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FuntaColors.surfaceContainer),
          boxShadow: [
            BoxShadow(
              color: FuntaColors.onSurface.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FuntaSmartImage(
              festival.imageAsset,
              fit: BoxFit.cover,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x33000000),
                    Color(0x59000000),
                    Color(0xE6000000),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FuntaColors.tertiaryFixed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${festival.city} · Featured',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onTertiaryFixed,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest
                      .withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  festival.dateLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          festival.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          festival.summary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color:
                                FuntaColors.onPrimary.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FuntaPillButton(
                    label: 'View Spot',
                    backgroundColor: FuntaColors.primaryContainer,
                    textColor: FuntaColors.onPrimary,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    fontSize: 11,
                    onTap: () => _openFestivalDestination(festival),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryFestivalRow(FuntaFestivalItem festival) {
    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _openFestivalDestination(festival),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FuntaSmartImage(
                  festival.imageAsset,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          festival.city,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '· ${festival.dateLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      festival.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      festival.summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: FuntaColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExploreSection() {
    final destinations = _destinations;
    final cityName = _selectedCityName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Explore Destinations',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Discover top places near $_selectedLocation.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _openExplore,
              child: const Text(
                'See All',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final active = _selectedCategory == cat;
              return Material(
                color: active
                    ? FuntaColors.primaryContainer
                    : FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () {
                    if (_selectedCategory == cat) return;
                    setState(() => _selectedCategory = cat);
                    _loadCityDestinations(forceRefresh: true);
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Center(
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w500,
                          color: active
                              ? FuntaColors.onPrimary
                              : FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (_isLoadingCatalog)
          const FuntaHomeDestinationsSkeleton()
        else if (_catalogError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  _catalogError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => _loadCityDestinations(forceRefresh: true),
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (destinations.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  _searchQuery.trim().isNotEmpty
                      ? 'No destinations match "$_searchQuery" in $cityName'
                      : 'No $_selectedCategory destinations in $cityName',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () {
                    _searchDebounce?.cancel();
                    _searchCtrl.clear();
                    setState(() {
                      _searchQuery = '';
                      _selectedCategory = 'All';
                    });
                    _loadCityDestinations(forceRefresh: true);
                  },
                  child: const Text(
                    'Reset Filters',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          _buildDestinationsShowcase(destinations),
      ],
    );
  }

  Widget _buildDestinationsShowcase(List<FuntaDestinationItem> destinations) {
    final carouselItems = destinations.take(5).toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < carouselItems.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            _buildCarouselDestinationCard(carouselItems[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildCarouselDestinationCard(FuntaDestinationItem dest) {
    final distanceRaw = dest.distance.trim();
    final distanceLabel = distanceRaw.isEmpty
        ? ''
        : (distanceRaw.toLowerCase().contains('away')
            ? distanceRaw
            : '$distanceRaw away');
    final metaLabel = [
      if (dest.duration.trim().isNotEmpty) dest.duration.trim(),
      if (distanceLabel.isNotEmpty) distanceLabel,
    ].join(' · ');

    return SizedBox(
      width: 176,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openDestinationDetails(dest),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: FuntaColors.surfaceContainer),
              boxShadow: [
                BoxShadow(
                  color: FuntaColors.onSurface.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    _buildDestinationImage(dest, height: 112),
                    if (dest.rating != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: _buildRatingPill(dest.rating!),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dest.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.28,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        metaLabel.isNotEmpty ? metaLabel : dest.location,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDestinationImage(
    FuntaDestinationItem dest, {
    required double height,
  }) {
    final fallback = Container(
      width: double.infinity,
      height: height,
      color: FuntaColors.surfaceContainer,
      alignment: Alignment.center,
      child: const Icon(
        Icons.place_rounded,
        size: 32,
        color: FuntaColors.primaryContainer,
      ),
    );

    if (dest.imageAsset == null || dest.imageAsset!.isEmpty) {
      return fallback;
    }

    return FuntaSmartImage(
      dest.imageAsset!,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  Widget _buildRatingPill(String rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 13,
            color: FuntaColors.tertiaryFixedDim,
          ),
          const SizedBox(width: 2),
          Text(
            rating,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroRouteRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final center = Offset(size.width * 0.52, size.height * 0.52);
    final outerRadius = size.width * 0.36;
    const dashCount = 24;
    const sweepStep = (3.14159265359 * 2) / dashCount;
    for (int i = 0; i < dashCount; i += 2) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        i * sweepStep,
        sweepStep * 0.85,
        false,
        outerPaint,
      );
    }

    canvas.drawCircle(center, size.width * 0.23, innerPaint);

    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.26);
    canvas.drawCircle(
        Offset(size.width * 0.52, size.height * 0.16), 3.5, dotPaint);
    canvas.drawCircle(
        Offset(size.width * 0.82, size.height * 0.70), 3.5, dotPaint);
    canvas.drawCircle(
        Offset(size.width * 0.22, size.height * 0.70), 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
