import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/destinations_data.dart';
import '../data/festivals_data.dart';
import '../repositories/destination_repository.dart';
import '../services/location_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_brand_mark.dart';
import '../widgets/funta_buttons.dart';
import '../widgets/funta_skeleton.dart';
import '../widgets/home_bottom_nav.dart';
import '../widgets/home_cards.dart';
import '../widgets/location_picker_pill.dart';
import 'destination_details_screen.dart';
import 'explore_destinations_screen.dart';
import 'festival_details_screen.dart';
import 'festivals_events_screen.dart';
import 'login_screen.dart';
import 'my_trips_screen.dart';
import 'my_trips_section.dart';
import 'notifications_screen.dart';
import 'plan_first_trip_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final bool isGuest;
  final String? authToken;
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

  const HomeScreen({
    super.key,
    required this.userName,
    this.isGuest = false,
    this.authToken,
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
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _homeDestinationLimit = 5;

  String _selectedLocation = funtaDefaultLocations.first;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedFestivalCity = 'All';

  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  final List<String> _locations = funtaDefaultLocations;
  final List<String> _categories = funtaDefaultCategories;
  List<FuntaDestinationItem> _destinations = const [];
  bool _isLoadingCatalog = true;
  bool _isLocating = false;
  String? _catalogError;
  int _requestSequence = 0;

  String get _selectedCityName => _selectedLocation.split(',').first.trim();

  @override
  void initState() {
    super.initState();
    _loadCityDestinations();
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

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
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
          onOpenExploreTab: _openExplore,
          onOpenProfileTab: _openProfile,
        ),
      ),
    );
  }

  void _openPlanFirstTrip() {
    if (widget.isGuest) {
      _openLogin();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PlanFirstTripScreen()),
    );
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
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            RefreshIndicator(
              color: FuntaColors.primaryContainer,
              onRefresh: () => _loadCityDestinations(forceRefresh: true),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20, 14, 20, 128 + bottomInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCompactHeader(),
                    const SizedBox(height: 16),
                    _buildSearchBar(),
                    const SizedBox(height: 20),
                    _buildHeroCard(),
                    const SizedBox(height: 26),
                    _buildFestivalsSection(),
                    const SizedBox(height: 26),
                    MyTripsSection(
                      isGuest: widget.isGuest,
                      authToken: widget.authToken,
                      onLoginTap: _openLogin,
                      onCreateTrip: _openPlanFirstTrip,
                      onViewItinerary: (trip) =>
                          _showToast('Viewing ${trip.title} itinerary summary'),
                      onSeeAll: _openMyTrips,
                    ),
                    const SizedBox(height: 26),
                    _buildExploreSection(),
                    const SizedBox(height: 24),
                    FuntaSmartTipCard(
                      onLearnMore: () => _showToast(
                        'FUNTA groups nearby attractions to minimize travel loops.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.showBottomNav)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FuntaHomeBottomNav(
                  bottomInset: bottomInset,
                  onHome: () => _showToast('You are on the Home screen.'),
                  onExplore: _openExplore,
                  onPlan: _openPlanFirstTrip,
                  onMyTrips: _openMyTrips,
                  onProfile: _openProfile,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FuntaBrandMark(
                    showLogo: false,
                    fontSize: 18,
                    color: FuntaColors.primaryContainer,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.isGuest
                        ? 'Welcome to FUNTA!'
                        : 'Good Morning, $_firstName!',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 25,
                      height: 1.18,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Where do you want to explore?',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (widget.isGuest)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: FuntaPillButton(
                  label: 'Sign In',
                  backgroundColor: const Color(0xFFEFECFF),
                  textColor: FuntaColors.primaryContainer,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  fontSize: 13,
                  onTap: _openLogin,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NotificationsScreen(
                              onExploreDestinations: _openExplore,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF5F3FF),
                          shape: BoxShape.circle,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 21,
                              color: FuntaColors.onSurface,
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
                                    color: const Color(0xFFF5F3FF),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _openProfile,
                      borderRadius: BorderRadius.circular(999),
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
                            color: const Color(0xFFEFECFF),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _firstName.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 11),
        FuntaLocationPickerPill(
          selectedLocation: _selectedLocation,
          locations: _locations,
          isLocating: _isLocating,
          onUseCurrentLocation: _useCurrentLocation,
          onSelectLocation: (loc) {
            _searchDebounce?.cancel();
            _searchCtrl.clear();
            setState(() {
              _selectedLocation = loc;
              _selectedCategory = 'All';
              _searchQuery = '';
            });
            _loadCityDestinations(forceRefresh: true);
            _showToast('Showing top places in ${loc.split(',').first}');
          },
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    final hint = widget.isGuest
        ? 'Search destinations, cities, or places...'
        : 'Search places in $_selectedCityName...';

    return TextField(
      controller: _searchCtrl,
      onChanged: _onSearchChanged,
      onSubmitted: (_) => _loadCityDestinations(forceRefresh: true),
      style: const TextStyle(fontSize: 14, color: FuntaColors.onSurface),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: FuntaColors.outline),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: FuntaColors.onSurfaceVariant,
          size: 21,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchCtrl.clear();
                  _onSearchChanged('');
                },
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: FuntaColors.outline,
                ),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF5F3FF),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: FuntaColors.primaryContainer.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4738E0),
            Color(0xFF5648F8),
            Color(0xFF6A5BFF),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5246F0).withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -20,
            bottom: -20,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size(180, 220),
                painter: _HeroRouteRingsPainter(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'YOUR NEXT ADVENTURE STARTS HERE',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Make Every Journey Count.',
                  style: TextStyle(
                    fontSize: 23.5,
                    height: 1.2,
                    letterSpacing: -0.4,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 270),
                  child: Text(
                    'Plan smarter routes and explore more places without wasting time traveling back and forth.',
                    style: TextStyle(
                      fontSize: 12.8,
                      height: 1.45,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    FuntaPillButton(
                      label: '+ Create New Trip',
                      backgroundColor: Colors.white,
                      textColor: const Color(0xFF4738E0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 11),
                      fontSize: 13,
                      onTap: _openPlanFirstTrip,
                    ),
                    const SizedBox(width: 14),
                    InkWell(
                      onTap: _openExplore,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Explore',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.95),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.95),
                            ),
                          ],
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
    );
  }

  Widget _buildFestivalsSection() {
    final filtered = (_selectedFestivalCity == 'All'
        ? [...funtaFestivals2026]
        : funtaFestivals2026
            .where((f) => f.city == _selectedFestivalCity)
            .toList())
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
                fontWeight: FontWeight.w800,
                color: FuntaColors.onSurface,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFDEBD2),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                '2026–2027',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF9A5A1A),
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
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primaryContainer,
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
              final label =
                  city == 'All' ? 'All (${funtaFestivals2026.length})' : city;
              return Material(
                color: active ? FuntaColors.primaryContainer : Colors.white,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: active
                        ? FuntaColors.primaryContainer
                        : const Color(0xFFE7E4F5),
                  ),
                ),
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
                          fontWeight: FontWeight.w600,
                          color: active
                              ? Colors.white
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
        const SizedBox(height: 14),
        if (featured != null) ...[
          _buildFeaturedFestivalCard(featured),
          if (secondaryVisible.isNotEmpty) const SizedBox(height: 10),
        ],
        for (int i = 0; i < secondaryVisible.length; i++) ...[
          _buildSecondaryFestivalRow(secondaryVisible[i]),
          if (i < secondaryVisible.length - 1) const SizedBox(height: 9),
        ],
      ],
    );
  }

  Widget _buildFeaturedFestivalCard(FuntaFestivalItem festival) {
    return GestureDetector(
      onTap: () => _openFestivalDestination(festival),
      child: Container(
        height: 188,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: FuntaColors.onSurface.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              festival.imageAsset,
              fit: BoxFit.cover,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x330F172A),
                    Color(0x140F172A),
                    Color(0xCC0F172A),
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
                  color: const Color(0xFFFDEBD2).withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${festival.city} · Featured',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF9A5A1A),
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
                  color: const Color(0xFFEFECFF).withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  festival.dateLabel,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primaryContainer,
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
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          festival.summary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  FuntaPillButton(
                    label: 'View Spot',
                    backgroundColor: Colors.white,
                    textColor: FuntaColors.onSurface,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    fontSize: 11.5,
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
      color: const Color(0xFFF6F4FF),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _openFestivalDestination(festival),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  festival.imageAsset,
                  width: 52,
                  height: 52,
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
                            color: FuntaColors.primaryContainer,
                          ),
                        ),
                        const SizedBox(width: 5),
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
                        fontSize: 13.5,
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
                        fontSize: 11,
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
            const Text(
              'Explore Destinations',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: FuntaColors.onSurface,
              ),
            ),
            GestureDetector(
              onTap: _openExplore,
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
        const SizedBox(height: 2),
        Text(
          'Discover top places near $_selectedLocation.',
          style: const TextStyle(
            fontSize: 13,
            color: FuntaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 36,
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
                    : const Color(0xFFF5F3FF),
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
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      cat,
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
        const SizedBox(height: 14),
        if (_isLoadingCatalog)
          const FuntaHomeDestinationsSkeleton()
        else if (_catalogError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F4FF),
              borderRadius: BorderRadius.circular(20),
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
                      color: FuntaColors.primaryContainer,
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
              color: const Color(0xFFF6F4FF),
              borderRadius: BorderRadius.circular(20),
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
                      color: FuntaColors.primaryContainer,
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
    final featured = destinations.first;
    final gridItems = destinations.skip(1).take(4).toList();

    return Column(
      children: [
        _buildFeaturedDestinationCard(featured),
        if (gridItems.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (int i = 0; i < gridItems.length; i += 2) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildCompactDestinationCard(gridItems[i])),
                const SizedBox(width: 12),
                if (i + 1 < gridItems.length)
                  Expanded(
                    child: _buildCompactDestinationCard(gridItems[i + 1]),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
            if (i + 2 < gridItems.length) const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }

  Widget _buildFeaturedDestinationCard(FuntaDestinationItem dest) {
    return InkWell(
      onTap: () => _openDestinationDetails(dest),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEEECFA)),
          boxShadow: [
            BoxShadow(
              color: FuntaColors.onSurface.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _buildDestinationImage(dest, height: 168),
                if (dest.rating != null)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _buildRatingPill(dest.rating!),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dest.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dest.location,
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
                  const SizedBox(width: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        dest.duration,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.near_me_outlined,
                        size: 13,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        dest.distance,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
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
    );
  }

  Widget _buildCompactDestinationCard(FuntaDestinationItem dest) {
    return InkWell(
      onTap: () => _openDestinationDetails(dest),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEEECFA)),
          boxShadow: [
            BoxShadow(
              color: FuntaColors.onSurface.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _buildDestinationImage(dest, height: 108),
                if (dest.rating != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _buildRatingPill(dest.rating!),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dest.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${dest.location} · ${dest.duration} · ${dest.distance}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
      color: const Color(0xFFF2EFFF),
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

    return Image.asset(
      dest.imageAsset!,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  Widget _buildRatingPill(String rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 12.5,
            color: FuntaColors.tertiaryFixedDim,
          ),
          const SizedBox(width: 2.5),
          Text(
            rating,
            style: const TextStyle(
              fontSize: 10.5,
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
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final center = Offset(size.width * 0.62, size.height * 0.50);
    canvas.drawCircle(center, 74, outerPaint);
    canvas.drawCircle(center, 46, innerPaint);

    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.28);
    canvas.drawCircle(
        Offset(size.width * 0.24, size.height * 0.34), 3, dotPaint);
    canvas.drawCircle(
        Offset(size.width * 0.38, size.height * 0.78), 3, dotPaint);
    canvas.drawCircle(
        Offset(size.width * 0.80, size.height * 0.26), 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
