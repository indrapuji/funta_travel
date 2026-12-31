import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/user_profile_models.dart';
import '../services/session_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/common/funta_bottom_sheet.dart';
import '../widgets/common/funta_popup_dialog.dart';
import '../widgets/home_bottom_nav.dart';
import 'bookmarks_screen.dart';
import 'edit_profile_screen.dart';
import 'favorite_places_screen.dart';
import 'login_screen.dart';
import 'my_trips_screen.dart';
import 'plan_first_trip_screen.dart';
import 'travel_preferences_screen.dart';
import '../widgets/common/funta_toast.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfileData profile;
  final TravelPreferencesData preferences;
  final Set<String> favoriteIds;
  final Set<String> bookmarkedIds;
  final Set<String> savedFestivalIds;
  final Set<String> tripDestinationIds;
  final String? authToken;
  final bool isGuest;
  final int completedTripsCount;
  final int visitedCitiesCount;
  final ValueChanged<UserProfileData>? onProfileUpdated;
  final ValueChanged<TravelPreferencesData>? onPreferencesUpdated;
  final ValueChanged<String>? onToggleFavorite;
  final ValueChanged<String>? onToggleBookmark;
  final ValueChanged<String>? onToggleSavedFestival;
  final ValueChanged<String>? onToggleTrip;
  final VoidCallback? onLogout;
  final VoidCallback? onBackHome;
  final VoidCallback? onOpenExplore;
  final VoidCallback? onOpenMyTrips;
  final bool showBottomNav;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.preferences,
    required this.favoriteIds,
    this.bookmarkedIds = const {},
    this.savedFestivalIds = const {},
    required this.tripDestinationIds,
    this.authToken,
    this.isGuest = false,
    this.completedTripsCount = 4,
    this.visitedCitiesCount = 3,
    this.onProfileUpdated,
    this.onPreferencesUpdated,
    this.onToggleFavorite,
    this.onToggleBookmark,
    this.onToggleSavedFestival,
    this.onToggleTrip,
    this.onLogout,
    this.onBackHome,
    this.onOpenExplore,
    this.onOpenMyTrips,
    this.showBottomNav = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfileData _profile;
  late TravelPreferencesData _preferences;
  late Set<String> _favoriteIds;
  late Set<String> _bookmarkedIds;
  late Set<String> _savedFestivalIds;
  late Set<String> _tripIds;
  bool _redirectedGuest = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _preferences = widget.preferences;
    _favoriteIds = Set<String>.from(widget.favoriteIds);
    _bookmarkedIds = Set<String>.from(widget.bookmarkedIds);
    _savedFestivalIds = Set<String>.from(widget.savedFestivalIds);
    _tripIds = Set<String>.from(widget.tripDestinationIds);

    if (widget.isGuest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _redirectedGuest) return;
        _redirectedGuest = true;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      });
    }
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _profile = widget.profile;
    _preferences = widget.preferences;
    _favoriteIds = Set<String>.from(widget.favoriteIds);
    _bookmarkedIds = Set<String>.from(widget.bookmarkedIds);
    _savedFestivalIds = Set<String>.from(widget.savedFestivalIds);
    _tripIds = Set<String>.from(widget.tripDestinationIds);
  }

  void _openEditProfile() {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          profile: _profile,
          authToken: widget.authToken,
          isGuest: widget.isGuest,
          onSave: (updated) {
            setState(() => _profile = updated);
            widget.onProfileUpdated?.call(updated);
            showFuntaToast(context, 'Profile updated.');
          },
        ),
      ),
    );
  }

  void _openTravelPreferences() {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TravelPreferencesScreen(
          preferences: _preferences,
          authToken: widget.authToken,
          isGuest: widget.isGuest,
          onSave: (updated) {
            setState(() => _preferences = updated);
            widget.onPreferencesUpdated?.call(updated);
            showFuntaToast(context, 'Travel preferences saved.');
          },
        ),
      ),
    );
  }

  void _openFavoritePlaces() {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FavoritePlacesScreen(
          favoriteIds: _favoriteIds,
          bookmarkedIds: _bookmarkedIds,
          tripDestinationIds: _tripIds,
          authToken: widget.authToken,
          isGuest: widget.isGuest,
          onToggleFavorite: (id) {
            setState(() {
              if (_favoriteIds.contains(id)) {
                _favoriteIds.remove(id);
              } else {
                _favoriteIds.add(id);
              }
            });
            widget.onToggleFavorite?.call(id);
          },
          onToggleBookmark: (id) {
            setState(() {
              if (_bookmarkedIds.contains(id)) {
                _bookmarkedIds.remove(id);
              } else {
                _bookmarkedIds.add(id);
              }
            });
            widget.onToggleBookmark?.call(id);
          },
          onToggleTrip: (id) {
            setState(() {
              if (_tripIds.contains(id)) {
                _tripIds.remove(id);
              } else {
                _tripIds.add(id);
              }
            });
            widget.onToggleTrip?.call(id);
          },
          onOpenExplore: () {
            Navigator.of(context).pop();
            widget.onOpenExplore?.call();
          },
        ),
      ),
    );
  }

  void _openBookmarks() {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookmarksScreen(
          savedFestivalIds: _savedFestivalIds,
          bookmarkedPlaceIds: _bookmarkedIds,
          favoritePlaceIds: _favoriteIds,
          tripDestinationIds: _tripIds,
          onToggleFestivalBookmark: (id) {
            setState(() {
              if (_savedFestivalIds.contains(id)) {
                _savedFestivalIds.remove(id);
              } else {
                _savedFestivalIds.add(id);
              }
            });
            widget.onToggleSavedFestival?.call(id);
          },
          onTogglePlaceBookmark: (id) {
            setState(() {
              if (_bookmarkedIds.contains(id)) {
                _bookmarkedIds.remove(id);
              } else {
                _bookmarkedIds.add(id);
              }
            });
            widget.onToggleBookmark?.call(id);
          },
          onTogglePlaceFavorite: (id) {
            setState(() {
              if (_favoriteIds.contains(id)) {
                _favoriteIds.remove(id);
              } else {
                _favoriteIds.add(id);
              }
            });
            widget.onToggleFavorite?.call(id);
          },
          onToggleTrip: (id) {
            setState(() {
              if (_tripIds.contains(id)) {
                _tripIds.remove(id);
              } else {
                _tripIds.add(id);
              }
            });
            widget.onToggleTrip?.call(id);
          },
          onBackHome: widget.onBackHome,
          onOpenExplore: widget.onOpenExplore,
          onOpenMyTrips: widget.onOpenMyTrips,
          onOpenProfile: () {},
        ),
      ),
    );
  }

  void _showInfoSheet({required String title, required List<_FaqItem> items}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        top: false,
        child: FuntaBottomSheetScaffold(
          title: title,
          maxHeightFactor: 0.78,
          onClose: () => Navigator.of(ctx).pop(),
          footer: SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: FuntaColors.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                'Got It',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.heading.isNotEmpty)
                          Text(
                            item.heading,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        const SizedBox(height: 3),
                        Text(
                          item.body,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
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

  Future<void> _handleLogout() async {
    final confirmed = await FuntaPopupDialog.showWarning(
      context,
      title: 'Log out of FUNTA?',
      description:
          'You will need to sign back in to access your saved itineraries, favorites, and trip history.',
      headerBadgeText: 'Log Out',
      statusPillText: 'Session Ends',
      emblemIcon: Icons.logout_rounded,
      primaryButtonText: 'Yes, Log Out',
      primaryButtonIcon: Icons.logout_rounded,
      secondaryButtonText: 'Cancel',
      contextCard: FuntaPopupContextCard(
        icon: Icons.person_rounded,
        title: widget.profile.name,
        subtitle: widget.profile.email,
      ),
    );
    if (confirmed != true || !mounted) return;

    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }
    unawaited(FuntaSessionService.instance.clearSession());
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    if (widget.isGuest) {
      return const Scaffold(
        backgroundColor: FuntaColors.surfaceSnow,
        body: Center(
          child: CircularProgressIndicator(color: FuntaColors.primaryContainer),
        ),
      );
    }

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 16, 24, 118 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 24,
                          height: 1.33,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.36,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Edit Profile Settings',
                        child: InkWell(
                          onTap: _openTravelPreferences,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: FuntaColors.surfaceContainerLow,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.settings_outlined,
                              size: 22,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSummaryCard(),
                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'Account & Preferences',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _buildMenuCard([
                    _MenuItemData(
                      icon: Icons.person_outline_rounded,
                      label: 'Edit Profile',
                      onTap: _openEditProfile,
                    ),
                    _MenuItemData(
                      icon: Icons.tune_rounded,
                      label: 'Travel Preferences',
                      onTap: _openTravelPreferences,
                    ),
                    _MenuItemData(
                      icon: Icons.favorite_border_rounded,
                      label: 'Favorite Places',
                      onTap: _openFavoritePlaces,
                    ),
                    _MenuItemData(
                      icon: Icons.bookmark_border_rounded,
                      label: 'Bookmarks',
                      onTap: _openBookmarks,
                    ),
                  ]),
                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'Support & Legal',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _buildMenuCard([
                    _MenuItemData(
                      icon: Icons.help_outline_rounded,
                      label: 'Help & FAQ',
                      onTap: () => _showInfoSheet(
                        title: 'Help & FAQ',
                        items: const [
                          _FaqItem(
                            heading: 'How does FUNTA plan routes?',
                            body:
                                'FUNTA groups nearby attractions by city and travel pace to cut backtracking.',
                          ),
                          _FaqItem(
                            heading: 'Where are my saved places stored?',
                            body:
                                'Favorite Places and Bookmarks stay linked to your account so you can add them to any trip.',
                          ),
                        ],
                      ),
                    ),
                    _MenuItemData(
                      icon: Icons.shield_outlined,
                      label: 'Privacy Policy',
                      onTap: () => _showInfoSheet(
                        title: 'Privacy Policy',
                        items: const [
                          _FaqItem(
                            heading: '',
                            body:
                                'Your profile details, travel preferences, and saved places are used only to personalize your FUNTA itineraries and are never sold to third parties.',
                          ),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildLogoutButton(),
                ],
              ),
            ),
            if (widget.showBottomNav)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FuntaHomeBottomNav(
                  bottomInset: bottomInset,
                  activeTab: 'profile',
                  onHome:
                      widget.onBackHome ?? () => Navigator.of(context).pop(),
                  onExplore: widget.onOpenExplore ?? () {},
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
                    if (widget.onOpenMyTrips != null) {
                      widget.onOpenMyTrips!();
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MyTripsScreen(
                          isGuest: widget.isGuest,
                          authToken: widget.authToken,
                        ),
                      ),
                    );
                  },
                  onProfile: () {},
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          FuntaColors.primaryContainer,
                          FuntaColors.primary,
                        ],
                      ),
                      border: Border.all(
                        color: FuntaColors.primaryFixed,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _profile.initials,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: FuntaColors.surfaceContainerLowest,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          _profile.name,
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.33,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryContainer
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _profile.badge,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.27,
                              letterSpacing: 0.22,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.primaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.38,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(
            height: 1,
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatCell(
                value: '${widget.completedTripsCount} Trips',
                label: 'Completed',
              ),
              Container(
                width: 1,
                height: 36,
                color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
              ),
              _StatCell(
                value: '${<String>{
                      ..._favoriteIds,
                      ..._bookmarkedIds
                    }.length + _savedFestivalIds.length} Places',
                label: 'Saved',
              ),
              Container(
                width: 1,
                height: 36,
                color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
              ),
              _StatCell(
                value: '${widget.visitedCitiesCount} Cities',
                label: 'Visited',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(List<_MenuItemData> items) {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
              ),
            InkWell(
              onTap: items[i].onTap,
              borderRadius: BorderRadius.vertical(
                top: i == 0 ? const Radius.circular(16) : Radius.zero,
                bottom: i == items.length - 1
                    ? const Radius.circular(16)
                    : Radius.zero,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        items[i].icon,
                        size: 20,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        items[i].label,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.47,
                          fontWeight: FontWeight.w500,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: FuntaColors.outline,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: _handleLogout,
          borderRadius: BorderRadius.circular(16),
          hoverColor: FuntaColors.errorContainer.withValues(alpha: 0.3),
          splashColor: FuntaColors.errorContainer.withValues(alpha: 0.3),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.logout_rounded,
                  size: 20,
                  color: FuntaColors.error,
                ),
                SizedBox(width: 8),
                Text(
                  'Log Out',
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.error,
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

class _StatCell extends StatelessWidget {
  final String value;
  final String label;

  const _StatCell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              height: 1.375,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              height: 1.27,
              letterSpacing: 0.22,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItemData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class _FaqItem {
  final String heading;
  final String body;

  const _FaqItem({required this.heading, required this.body});
}
