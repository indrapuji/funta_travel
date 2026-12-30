import 'package:material_ui/material_ui.dart';
import '../data/festival_details_data.dart';
import '../data/festivals_data.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import '../theme/funta_theme.dart';
import '../widgets/home_bottom_nav.dart';
import 'destination_details_screen.dart';
import 'festival_details_screen.dart';
import 'festivals_events_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'my_trips_screen.dart';

class BookmarksScreen extends StatefulWidget {
  final Set<String> savedFestivalIds;
  final Set<String> bookmarkedPlaceIds;
  final Set<String> favoritePlaceIds;
  final Set<String> tripDestinationIds;
  final ValueChanged<String>? onToggleFestivalBookmark;
  final ValueChanged<String>? onTogglePlaceBookmark;
  final ValueChanged<String>? onTogglePlaceFavorite;
  final ValueChanged<String>? onToggleTrip;
  final VoidCallback? onOpenExplore;
  final VoidCallback? onBackHome;
  final VoidCallback? onOpenMyTrips;
  final VoidCallback? onOpenProfile;

  const BookmarksScreen({
    super.key,
    required this.savedFestivalIds,
    required this.bookmarkedPlaceIds,
    this.favoritePlaceIds = const {},
    this.tripDestinationIds = const {},
    this.onToggleFestivalBookmark,
    this.onTogglePlaceBookmark,
    this.onTogglePlaceFavorite,
    this.onToggleTrip,
    this.onOpenExplore,
    this.onBackHome,
    this.onOpenMyTrips,
    this.onOpenProfile,
  });

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  String _activeTab = 'all';
  late Set<String> _savedFestivalIds;
  late Set<String> _bookmarkedPlaceIds;
  late Set<String> _favoritePlaceIds;
  late Set<String> _tripIds;
  List<DestinationModel> _catalogDestinations = const [];
  List<FuntaFestivalItem> _catalogFestivals = const [];
  bool _isLoadingPlaces = true;

  @override
  void initState() {
    super.initState();
    _savedFestivalIds = Set<String>.from(widget.savedFestivalIds);
    _bookmarkedPlaceIds = Set<String>.from(widget.bookmarkedPlaceIds);
    _favoritePlaceIds = Set<String>.from(widget.favoritePlaceIds);
    _tripIds = Set<String>.from(widget.tripDestinationIds);
    _loadDestinations();
  }

  @override
  void didUpdateWidget(covariant BookmarksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _savedFestivalIds = Set<String>.from(widget.savedFestivalIds);
    _bookmarkedPlaceIds = Set<String>.from(widget.bookmarkedPlaceIds);
    _favoritePlaceIds = Set<String>.from(widget.favoritePlaceIds);
    _tripIds = Set<String>.from(widget.tripDestinationIds);
  }

  Future<void> _loadDestinations() async {
    try {
      final results = await Future.wait([
        DestinationRepository.instance.fetchDestinations(
          city: 'All',
          limit: 100,
        ),
        FuntaApiRepository.instance.fetchFestivals(),
      ]);
      if (!mounted) return;
      final destResponse = results[0] as PaginatedDestinationsResponse;
      final rawFestivals = results[1] as List<Map<String, dynamic>>;
      setState(() {
        _catalogDestinations = destResponse.destinations;
        _catalogFestivals =
            rawFestivals.map(FuntaFestivalItem.fromJson).toList();
        _isLoadingPlaces = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingPlaces = false);
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  void _toggleFestival(String id) {
    setState(() {
      if (_savedFestivalIds.contains(id)) {
        _savedFestivalIds.remove(id);
      } else {
        _savedFestivalIds.add(id);
      }
    });
    widget.onToggleFestivalBookmark?.call(id);
  }

  void _togglePlace(String id) {
    setState(() {
      if (_bookmarkedPlaceIds.contains(id)) {
        _bookmarkedPlaceIds.remove(id);
      } else {
        _bookmarkedPlaceIds.add(id);
      }
    });
    widget.onTogglePlaceBookmark?.call(id);
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (_favoritePlaceIds.contains(id)) {
        _favoritePlaceIds.remove(id);
      } else {
        _favoritePlaceIds.add(id);
      }
    });
    widget.onTogglePlaceFavorite?.call(id);
  }

  void _toggleTrip(String id) {
    setState(() {
      if (_tripIds.contains(id)) {
        _tripIds.remove(id);
      } else {
        _tripIds.add(id);
      }
    });
    widget.onToggleTrip?.call(id);
  }

  void _openFestivalDetails(FuntaFestivalItem festival) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FestivalDetailsScreen(
          festival: festival,
          initialIsSaved: _savedFestivalIds.contains(festival.id),
          initialIsAddedToTrip: _tripIds.contains(festival.destinationId),
          onToggleSave: () => _toggleFestival(festival.id),
          onToggleAddToTrip: () => _toggleTrip(festival.destinationId),
        ),
      ),
    );
  }

  void _openDestinationDetails(DestinationModel dest) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationDetailsScreen(
          destination: dest.toFuntaDestinationItem(),
          initialIsFavorite: _favoritePlaceIds.contains(dest.id),
          initialIsBookmarked: _bookmarkedPlaceIds.contains(dest.id),
          initialIsAddedToTrip: _tripIds.contains(dest.id),
          onToggleFavorite: () => _toggleFavorite(dest.id),
          onToggleBookmark: () => _togglePlace(dest.id),
          onToggleAddToTrip: () => _toggleTrip(dest.id),
        ),
      ),
    );
  }

  void _openSeeAllFestivals() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const FestivalsEventsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bookmarkedFestivals = _catalogFestivals
        .where((f) => _savedFestivalIds.contains(f.id))
        .toList();
    final bookmarkedPlaces = _catalogDestinations
        .where((d) => _bookmarkedPlaceIds.contains(d.id))
        .toList();

    final showFestivals = (_activeTab == 'all' || _activeTab == 'festival') &&
        bookmarkedFestivals.isNotEmpty;
    final showPlaces = (_activeTab == 'all' || _activeTab == 'place') &&
        bookmarkedPlaces.isNotEmpty;
    final isEmpty = !showFestivals &&
        !showPlaces &&
        (!_isLoadingPlaces || _activeTab == 'festival');

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Sticky Header + Segmented Switcher
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  decoration: BoxDecoration(
                    color: FuntaColors.surface.withValues(alpha: 0.94),
                    border: Border(
                      bottom: BorderSide(
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Semantics(
                            button: true,
                            label: 'Back to Profile',
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: FuntaColors.surfaceContainerLowest,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: FuntaColors.outlineVariant
                                        .withValues(alpha: 0.25),
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0D1A1A2C),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 20,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bookmarks',
                                  style: TextStyle(
                                    fontSize: 20,
                                    height: 1.3,
                                    letterSpacing: -0.2,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                Text(
                                  'Your saved festivals & places',
                                  style: TextStyle(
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
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            _SegmentTab(
                              label: 'All',
                              active: _activeTab == 'all',
                              onTap: () => setState(() => _activeTab = 'all'),
                            ),
                            _SegmentTab(
                              label: 'Festivals',
                              active: _activeTab == 'festival',
                              onTap: () =>
                                  setState(() => _activeTab = 'festival'),
                            ),
                            _SegmentTab(
                              label: 'Places',
                              active: _activeTab == 'place',
                              onTap: () => setState(() => _activeTab = 'place'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Main Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, 112 + bottomInset),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showFestivals) ...[
                          _SectionHeader(
                            icon: Icons.celebration_rounded,
                            iconBg: FuntaColors.primaryFixed,
                            iconColor: FuntaColors.primary,
                            title: 'Festivals',
                            actionLabel: 'See all',
                            onAction: _openSeeAllFestivals,
                          ),
                          const SizedBox(height: 14),
                          _FeaturedFestivalBookmarkCard(
                            festival: bookmarkedFestivals.first,
                            isAddedToTrip: _tripIds.contains(
                                bookmarkedFestivals.first.destinationId),
                            onOpenDetails: () =>
                                _openFestivalDetails(bookmarkedFestivals.first),
                            onToggleBookmark: () =>
                                _toggleFestival(bookmarkedFestivals.first.id),
                            onToggleAddToTrip: () => _toggleTrip(
                                bookmarkedFestivals.first.destinationId),
                          ),
                          for (final festival
                              in bookmarkedFestivals.skip(1)) ...[
                            const SizedBox(height: 14),
                            _CompactFestivalBookmarkCard(
                              festival: festival,
                              onOpenDetails: () =>
                                  _openFestivalDetails(festival),
                              onToggleBookmark: () =>
                                  _toggleFestival(festival.id),
                            ),
                          ],
                          if (showPlaces) const SizedBox(height: 24),
                        ],
                        if (showPlaces) ...[
                          _SectionHeader(
                            icon: Icons.place_rounded,
                            iconBg: FuntaColors.tertiaryFixed
                                .withValues(alpha: 0.8),
                            iconColor: FuntaColors.onTertiaryFixed,
                            title: 'Places',
                            actionLabel: 'Explore',
                            onAction: () {
                              Navigator.of(context).pop();
                              widget.onOpenExplore?.call();
                            },
                          ),
                          const SizedBox(height: 14),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.82,
                            ),
                            itemCount: bookmarkedPlaces.length,
                            itemBuilder: (_, idx) {
                              final dest = bookmarkedPlaces[idx];
                              return _PlaceBookmarkGridCard(
                                destination: dest,
                                onTap: () => _openDestinationDetails(dest),
                                onToggleBookmark: () => _togglePlace(dest.id),
                              );
                            },
                          ),
                        ],
                        if (_isLoadingPlaces &&
                            (_activeTab == 'all' || _activeTab == 'place') &&
                            _bookmarkedPlaceIds.isNotEmpty) ...[
                          if (showFestivals) const SizedBox(height: 24),
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: CircularProgressIndicator(
                                color: FuntaColors.primaryContainer,
                              ),
                            ),
                          ),
                        ],
                        if (isEmpty) _buildEmptyState(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FuntaHomeBottomNav(
                bottomInset: bottomInset,
                activeTab: 'profile',
                onHome: () {
                  Navigator.of(context).pop();
                  widget.onBackHome?.call();
                },
                onExplore: () {
                  Navigator.of(context).pop();
                  widget.onOpenExplore?.call();
                },
                onPlan: () =>
                    _showToast('Plan screen is not included in this build.'),
                onMyTrips: () {
                  if (widget.onOpenMyTrips != null) {
                    Navigator.of(context).pop();
                    widget.onOpenMyTrips!();
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MyTripsScreen(),
                      ),
                    );
                  }
                },
                onProfile: () {
                  Navigator.of(context).pop();
                  widget.onOpenProfile?.call();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isPlace = _activeTab == 'place';
    final message = _activeTab == 'festival'
        ? 'Save festivals to access them quickly.'
        : isPlace
            ? 'Save destinations to access them quickly.'
            : 'Save festivals or destinations to access them quickly.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E1A1A2C),
            blurRadius: 22,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.bookmark_border_rounded,
              size: 26,
              color: FuntaColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No bookmarks here yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: isPlace
                ? () {
                    Navigator.of(context).pop();
                    widget.onOpenExplore?.call();
                  }
                : _openSeeAllFestivals,
            style: FilledButton.styleFrom(
              backgroundColor: FuntaColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: Text(
              isPlace ? 'Explore Places' : 'Explore Festivals',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: active ? FuntaColors.surfaceContainerLowest : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        elevation: active ? 1 : 0,
        shadowColor: FuntaColors.onSurface.withValues(alpha: 0.08),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.38,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color:
                    active ? FuntaColors.primary : FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 17, color: iconColor),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
          ],
        ),
        InkWell(
          onTap: onAction,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: FuntaColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturedFestivalBookmarkCard extends StatelessWidget {
  final FuntaFestivalItem festival;
  final bool isAddedToTrip;
  final VoidCallback onOpenDetails;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleAddToTrip;

  const _FeaturedFestivalBookmarkCard({
    required this.festival,
    required this.isAddedToTrip,
    required this.onOpenDetails,
    required this.onToggleBookmark,
    required this.onToggleAddToTrip,
  });

  @override
  Widget build(BuildContext context) {
    final detail = getFuntaFestivalDetail(festival);
    final venueShort = detail.fullAddress.split(',').first.trim();
    final badgeText = festival.isFeatured
        ? 'Featured · ${detail.admission}'
        : '${festival.city} · ${detail.admission}';

    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E1A1A2C),
            blurRadius: 22,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          GestureDetector(
            onTap: onOpenDetails,
            child: SizedBox(
              height: 176,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FuntaSmartImage(
                    festival.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: FuntaColors.surfaceContainer,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.celebration_outlined,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          FuntaColors.onSurface.withValues(alpha: 0.9),
                          FuntaColors.onSurface.withValues(alpha: 0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.tertiaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badgeText,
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
                    child: Semantics(
                      button: true,
                      label: 'Remove bookmark',
                      child: InkWell(
                        onTap: onToggleBookmark,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLowest
                                .withValues(alpha: 0.95),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.bookmark_rounded,
                            size: 19,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          festival.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 13,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${festival.city} · ${detail.heroDateLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.85),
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
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: FuntaColors.primary,
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    venueShort.isEmpty ? festival.venue : venueShort,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onOpenDetails,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onToggleAddToTrip,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isAddedToTrip
                          ? FuntaColors.primaryFixed
                          : FuntaColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isAddedToTrip ? 'Added' : 'Add to Trip',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color:
                            isAddedToTrip ? FuntaColors.primary : Colors.white,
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
}

class _CompactFestivalBookmarkCard extends StatelessWidget {
  final FuntaFestivalItem festival;
  final VoidCallback onOpenDetails;
  final VoidCallback onToggleBookmark;

  const _CompactFestivalBookmarkCard({
    required this.festival,
    required this.onOpenDetails,
    required this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final detail = getFuntaFestivalDetail(festival);
    final venueShort = detail.fullAddress.split(',').first.trim();

    return InkWell(
      onTap: onOpenDetails,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0E1A1A2C),
              blurRadius: 22,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 96,
                height: 96,
                child: FuntaSmartImage(
                  festival.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: FuntaColors.surfaceContainer,
                    child: const Icon(
                      Icons.celebration_outlined,
                      color: FuntaColors.primaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.primaryFixed,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Festival',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Remove bookmark',
                        child: InkWell(
                          onTap: onToggleBookmark,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: FuntaColors.surfaceContainerLow,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.bookmark_rounded,
                              size: 18,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    festival.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${festival.dateLabel} · ${venueShort.isEmpty ? festival.venue : venueShort}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.primary,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: FuntaColors.primary,
                          ),
                        ],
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
}

class _PlaceBookmarkGridCard extends StatelessWidget {
  final DestinationModel destination;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  const _PlaceBookmarkGridCard({
    required this.destination,
    required this.onTap,
    required this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E1A1A2C),
            blurRadius: 22,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: SizedBox(
              height: 112,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FuntaSmartImage(
                    destination.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: FuntaColors.surfaceContainer,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.landscape_outlined,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          FuntaColors.onSurface.withValues(alpha: 0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Semantics(
                      button: true,
                      label: 'Remove bookmark',
                      child: InkWell(
                        onTap: onToggleBookmark,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: FuntaColors.surfaceContainerLowest
                                .withValues(alpha: 0.95),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.bookmark_rounded,
                            size: 17,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest
                            .withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '★ ${destination.rating.toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          destination.district,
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
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Spot',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: FuntaColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
