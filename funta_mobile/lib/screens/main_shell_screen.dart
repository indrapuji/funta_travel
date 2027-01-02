import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/destinations_data.dart';
import '../models/user_profile_models.dart';
import '../repositories/destination_repository.dart';
import '../repositories/profile_favorite_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../services/session_service.dart';
import '../theme/funta_theme.dart';
import '../utils/debug_screen_logger.dart';
import '../widgets/home_bottom_nav.dart';
import 'explore_destinations_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'my_trips_screen.dart';
import 'plan_first_trip_screen.dart';
import 'profile_screen.dart';
import '../widgets/common/funta_toast.dart';

class MainShellScreen extends StatefulWidget {
  final String userName;
  final String? userEmail;
  final bool isGuest;
  final String? authToken;
  final String initialTab;

  const MainShellScreen({
    super.key,
    required this.userName,
    this.userEmail,
    this.isGuest = false,
    this.authToken,
    this.initialTab = 'home',
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late String _activeTab;
  late UserProfileData _profile;
  TravelPreferencesData _preferences = const TravelPreferencesData();
  final Set<String> _favoriteIds = {
    'dest_dps_01',
    'dest_ygj_01',
    'dest_dps_02',
    'dest_jkt_01',
  };
  final Set<String> _bookmarkedIds = {
    'dest_jkt_01',
    'dest_jkt_02',
  };
  final Set<String> _savedFestivalIds = {
    'fest_jkt_new_year',
    'fest_ygj_heritage',
  };
  final Set<String> _tripIds = {};

  late String _homeLocation;
  late String _exploreLocation;
  String _exploreCategory = 'All';
  bool _hasAttemptedHomeAutoDetect = false;
  bool _hasManualExploreLocation = false;
  bool _preloadedCatalog = false;
  bool _hasUserTrips = false;
  int _tripsRefreshTick = 0;

  @override
  void initState() {
    super.initState();
    final initialLoc =
        FuntaLocationService.instance.lastLocation?.nearestLocation ??
            funtaDefaultLocations.first;
    _homeLocation = initialLoc;
    _exploreLocation = initialLoc;
    _profile = UserProfileData(
      name: widget.userName.trim().isEmpty
          ? 'Indra Pratama'
          : widget.userName.trim(),
      email: (widget.userEmail != null && widget.userEmail!.trim().isNotEmpty)
          ? widget.userEmail!.trim()
          : (widget.isGuest ? 'guest@funta.app' : 'indra.pratama@email.com'),
    );
    if (widget.initialTab == 'profile' && widget.isGuest) {
      _activeTab = 'home';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openLogin();
      });
    } else {
      _activeTab = widget.initialTab;
    }
    ActiveTripProgressService.instance.setAuthSession(
      authToken: widget.isGuest ? null : widget.authToken,
      syncedTripId: (!widget.isGuest && widget.authToken != null)
          ? (ActiveTripProgressService.instance.syncedTripId ?? 'trip_003')
          : null,
    );
    debugLogTabScreen(_activeTab, action: 'TAB_INIT');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_preloadedCatalog) {
      _preloadedCatalog = true;
      DestinationRepository.instance.fetchDestinations(
        city: _exploreLocation.split(',').first.trim(),
        limit: 10,
      );
      _hydrateAccountFromApi();
    }
  }

  Future<void> _hydrateAccountFromApi() async {
    final token = widget.authToken;
    if (widget.isGuest || token == null || token.isEmpty) return;

    unawaited(ActiveTripProgressService.instance.syncSavedTripsFromServer());
    final repo = ProfileFavoriteRepository.instance;
    try {
      final results = await Future.wait([
        repo.fetchProfile(token: token),
        repo.fetchPreferences(token: token),
        repo.fetchFavorites(token: token),
      ]);
      if (!mounted) return;
      final fetchedProfile = results[0] as UserProfileData;
      final fetchedPrefs = results[1] as TravelPreferencesData;
      final fetchedFavs = results[2] as FavoritesResponse;
      setState(() {
        _profile = fetchedProfile;
        _preferences = fetchedPrefs;
        _favoriteIds
          ..clear()
          ..addAll(fetchedFavs.favoriteIds);
      });
      unawaited(
        FuntaSessionService.instance.updateUserInfo(
          userName: fetchedProfile.name,
          userEmail: fetchedProfile.email,
        ),
      );
    } catch (_) {
      // Keep cached/fallback profile silently on initial hydration error.
    }
  }

  void _openLogin() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _logout() {
    unawaited(FuntaSessionService.instance.clearSession());
    ActiveTripProgressService.instance.setAuthSession(authToken: null);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _switchToTab(String tab, {String? location, String? category}) {
    if ((tab == 'profile' || tab == 'trips') && widget.isGuest) {
      _openLogin();
      return;
    }

    if (_activeTab == tab && location == null && category == null) {
      showFuntaToast(
        context,
        tab == 'home'
            ? 'You are on the Home screen.'
            : tab == 'explore'
                ? 'You are exploring destinations.'
                : tab == 'trips'
                    ? 'You are viewing My Trips.'
                    : 'You are viewing your Profile.',
      );
      return;
    }
    setState(() {
      if (location != null) {
        _exploreLocation = location;
        _hasManualExploreLocation = true;
      }
      if (category != null) _exploreCategory = category;
      _activeTab = tab;
    });
    debugLogTabScreen(tab);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isExplore = _activeTab == 'explore';
    final isTrips = _activeTab == 'trips';
    final isProfile = _activeTab == 'profile';

    Future<void> toggleFavorite(String id) async {
      final wasFav = _favoriteIds.contains(id);
      setState(() {
        if (wasFav) {
          _favoriteIds.remove(id);
        } else {
          _favoriteIds.add(id);
        }
      });

      final token = widget.authToken;
      if (widget.isGuest || token == null || token.isEmpty) return;

      final repo = ProfileFavoriteRepository.instance;
      try {
        final serverIds = wasFav
            ? await repo.removeFavorite(token: token, destinationId: id)
            : await repo.addFavorite(token: token, destinationId: id);
        if (!mounted) return;
        setState(() {
          _favoriteIds
            ..clear()
            ..addAll(serverIds);
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          if (wasFav) {
            _favoriteIds.add(id);
          } else {
            _favoriteIds.remove(id);
          }
        });
        showFuntaToast(
            this.context, 'Failed to sync favorite place with server.');
      }
    }

    void toggleBookmark(String id) {
      setState(() {
        if (_bookmarkedIds.contains(id)) {
          _bookmarkedIds.remove(id);
        } else {
          _bookmarkedIds.add(id);
        }
      });
    }

    void toggleSavedFestival(String id) {
      setState(() {
        if (_savedFestivalIds.contains(id)) {
          _savedFestivalIds.remove(id);
        } else {
          _savedFestivalIds.add(id);
        }
      });
    }

    void toggleTrip(String id) {
      setState(() {
        if (_tripIds.contains(id)) {
          _tripIds.remove(id);
        } else {
          _tripIds.add(id);
        }
      });
    }

    Widget activeScreen;
    if (isProfile && !widget.isGuest) {
      activeScreen = ProfileScreen(
        key: const ValueKey<String>('profile'),
        profile: _profile,
        preferences: _preferences,
        favoriteIds: _favoriteIds,
        bookmarkedIds: _bookmarkedIds,
        savedFestivalIds: _savedFestivalIds,
        tripDestinationIds: _tripIds,
        authToken: widget.authToken,
        completedTripsCount: _profile.stats.completedTrips,
        visitedCitiesCount: _profile.stats.visitedCities,
        isGuest: widget.isGuest,
        showBottomNav: false,
        onProfileUpdated: (updated) {
          setState(() => _profile = updated);
          unawaited(
            FuntaSessionService.instance.updateUserInfo(
              userName: updated.name,
              userEmail: updated.email,
            ),
          );
        },
        onPreferencesUpdated: (updated) =>
            setState(() => _preferences = updated),
        onToggleFavorite: toggleFavorite,
        onToggleBookmark: toggleBookmark,
        onToggleSavedFestival: toggleSavedFestival,
        onToggleTrip: toggleTrip,
        onLogout: _logout,
        onBackHome: () => _switchToTab('home'),
        onOpenExplore: () => _switchToTab('explore'),
        onOpenMyTrips: () => _switchToTab('trips'),
      );
    } else if (isTrips) {
      activeScreen = MyTripsScreen(
        key: const ValueKey<String>('trips'),
        showBottomNav: false,
        isGuest: widget.isGuest,
        authToken: widget.authToken,
        onTripsChanged: () => setState(() => _tripsRefreshTick++),
        onBackHome: () => _switchToTab('home'),
        onOpenExploreTab: () => _switchToTab('explore'),
        onOpenProfileTab: () => _switchToTab('profile'),
      );
    } else if (isExplore) {
      activeScreen = ExploreDestinationsScreen(
        key: const ValueKey<String>('explore'),
        initialLocation: _exploreLocation,
        initialCategory: _exploreCategory,
        isGuest: widget.isGuest,
        favoriteIds: _favoriteIds,
        bookmarkedIds: _bookmarkedIds,
        tripIds: _tripIds,
        onToggleFavorite: toggleFavorite,
        onToggleBookmark: toggleBookmark,
        onToggleTrip: toggleTrip,
        showBottomNav: false,
        onBackHome: () => _switchToTab('home'),
        onOpenMyTripsTab: () => _switchToTab('trips'),
        onOpenProfileTab: () => _switchToTab('profile'),
      );
    } else {
      activeScreen = HomeScreen(
        key: const ValueKey<String>('home'),
        userName: _profile.name,
        isGuest: widget.isGuest,
        authToken: widget.authToken,
        tripsRefreshTick: _tripsRefreshTick,
        preferences: _preferences,
        favoriteIds: _favoriteIds,
        bookmarkedIds: _bookmarkedIds,
        tripIds: _tripIds,
        onToggleFavorite: toggleFavorite,
        onToggleBookmark: toggleBookmark,
        onToggleTrip: toggleTrip,
        showBottomNav: false,
        onOpenExploreTab: (loc, cat) => _switchToTab(
          'explore',
          location: loc,
          category: cat,
        ),
        onOpenMyTripsTab: () => _switchToTab('trips'),
        onOpenProfileTab: () => _switchToTab('profile'),
        onTripsChanged: () => setState(() => _tripsRefreshTick++),
        initialLocation: _homeLocation,
        autoDetectLocationOnInit: !_hasAttemptedHomeAutoDetect,
        onAutoDetectAttempted: () => _hasAttemptedHomeAutoDetect = true,
        onLocationChanged: (loc) => setState(() {
          _homeLocation = loc;
          if (!_hasManualExploreLocation) {
            _exploreLocation = loc;
          }
        }),
        onHasTripsChanged: (hasTrips) {
          if (_hasUserTrips != hasTrips) {
            setState(() => _hasUserTrips = hasTrips);
          }
        },
      );
    }

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final keyVal =
                    (child.key as ValueKey<String>?)?.value ?? 'home';
                final beginOffset = keyVal == 'home'
                    ? const Offset(-0.04, 0)
                    : const Offset(0.04, 0);

                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: beginOffset,
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: activeScreen,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FuntaHomeBottomNav(
              bottomInset: bottomInset,
              activeTab: _activeTab,
              onHome: () => _switchToTab('home'),
              onExplore: () => _switchToTab('explore'),
              onPlan: () {
                if (widget.isGuest) {
                  _openLogin();
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PlanFirstTripScreen(
                      isFirstTrip: !_hasUserTrips,
                      initialDestination: _homeLocation,
                      initialPreferences: _preferences,
                    ),
                  ),
                );
              },
              onMyTrips: () => _switchToTab('trips'),
              onProfile: () => _switchToTab('profile'),
            ),
          ),
        ],
      ),
    );
  }
}
