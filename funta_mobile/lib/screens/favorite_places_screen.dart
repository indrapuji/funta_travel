import 'package:material_ui/material_ui.dart';
import '../repositories/destination_repository.dart';
import '../repositories/profile_favorite_repository.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_skeleton.dart';
import 'destination_details_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'login_screen.dart';

class FavoritePlacesScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final Set<String> bookmarkedIds;
  final Set<String> tripDestinationIds;
  final String? authToken;
  final bool isGuest;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<String>? onToggleBookmark;
  final ValueChanged<String> onToggleTrip;
  final VoidCallback? onOpenExplore;
  final ProfileFavoriteRepository? repository;

  const FavoritePlacesScreen({
    super.key,
    required this.favoriteIds,
    this.bookmarkedIds = const {},
    required this.tripDestinationIds,
    this.authToken,
    this.isGuest = false,
    required this.onToggleFavorite,
    this.onToggleBookmark,
    required this.onToggleTrip,
    this.onOpenExplore,
    this.repository,
  });

  @override
  State<FavoritePlacesScreen> createState() => _FavoritePlacesScreenState();
}

class _FavoritePlacesScreenState extends State<FavoritePlacesScreen> {
  static const List<String> _filters = [
    'All',
    'Nature',
    'Culture',
    'Food',
    'Shopping',
    'Entertainment',
    'Family',
    'Wellness',
    'Nightlife',
  ];

  String _activeFilter = 'All';
  late Set<String> _favoriteIds;
  late Set<String> _bookmarkedIds;
  late Set<String> _tripIds;
  List<DestinationModel> _allDestinations = const [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _redirectedGuest = false;

  ProfileFavoriteRepository get _profileRepo =>
      widget.repository ?? ProfileFavoriteRepository.instance;

  @override
  void initState() {
    super.initState();
    _favoriteIds = Set<String>.from(widget.favoriteIds);
    _bookmarkedIds = Set<String>.from(widget.bookmarkedIds);
    _tripIds = Set<String>.from(widget.tripDestinationIds);

    if (widget.isGuest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _redirectedGuest) return;
        _redirectedGuest = true;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      });
      return;
    }

    _loadDestinations();
  }

  Future<void> _loadDestinations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final token = widget.authToken;
    if (token != null && token.isNotEmpty) {
      try {
        final favResponse = await _profileRepo.fetchFavorites(
          token: token,
          category: _activeFilter,
        );
        if (!mounted) return;
        setState(() {
          _allDestinations = favResponse.destinations;
          _favoriteIds = Set<String>.from(favResponse.favoriteIds);
          _isLoading = false;
          _errorMessage = null;
        });
      } on ProfileApiException catch (e) {
        if (!mounted) return;
        setState(() {
          _errorMessage = e.message;
          _isLoading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Failed to load favorite places.';
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final response = await DestinationRepository.instance.fetchDestinations(
        city: 'All',
        limit: 100,
      );
      if (!mounted) return;
      setState(() {
        _allDestinations = response.destinations;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load favorite places.';
        _isLoading = false;
      });
    }
  }

  String _displayCategory(DestinationModel d) => d.category;

  @override
  Widget build(BuildContext context) {
    if (widget.isGuest) {
      return const Scaffold(
        backgroundColor: FuntaColors.surfaceSnow,
        body: Center(
          child: CircularProgressIndicator(color: FuntaColors.primaryContainer),
        ),
      );
    }

    final savedPlaces =
        _allDestinations.where((d) => _favoriteIds.contains(d.id)).toList();
    final filtered = _activeFilter == 'All'
        ? savedPlaces
        : savedPlaces
            .where((d) => _displayCategory(d) == _activeFilter)
            .toList();

    return Scaffold(
      backgroundColor: FuntaColors.surfaceSnow,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3F1FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Favorite Places',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${_favoriteIds.length} Saved',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final filter = _filters[idx];
                  final active = _activeFilter == filter;
                  return InkWell(
                    onTap: () {
                      setState(() => _activeFilter = filter);
                      if (widget.authToken != null &&
                          widget.authToken!.isNotEmpty) {
                        _loadDestinations();
                      }
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active
                            ? FuntaColors.surfaceContainer
                            : FuntaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: active
                              ? const Color(0xFFB7AFFF)
                              : FuntaColors.surfaceBorder,
                        ),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? FuntaColors.primaryContainer
                              : FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _isLoading
                  ? const FuntaFavoritePlacesSkeleton()
                  : _errorMessage != null
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: _loadDestinations,
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        FuntaColors.primaryContainer,
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: FuntaColors.primaryContainer,
                          onRefresh: _loadDestinations,
                          child: filtered.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    const SizedBox(height: 40),
                                    _buildEmptyState(savedPlaces.isEmpty),
                                  ],
                                )
                              : ListView.separated(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 0, 20, 28),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (_, idx) {
                                    final dest = filtered[idx];
                                    final badge = _displayCategory(dest);
                                    final added = _tripIds.contains(dest.id);
                                    return _FavoritePlaceCard(
                                      destination: dest,
                                      categoryBadge: badge,
                                      isAddedToTrip: added,
                                      onTapCard: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                DestinationDetailsScreen(
                                              destination:
                                                  dest.toFuntaDestinationItem(),
                                              initialIsFavorite: _favoriteIds
                                                  .contains(dest.id),
                                              initialIsBookmarked:
                                                  _bookmarkedIds
                                                      .contains(dest.id),
                                              initialIsAddedToTrip:
                                                  _tripIds.contains(dest.id),
                                              onToggleFavorite: () {
                                                setState(() {
                                                  if (_favoriteIds
                                                      .contains(dest.id)) {
                                                    _favoriteIds
                                                        .remove(dest.id);
                                                  } else {
                                                    _favoriteIds.add(dest.id);
                                                  }
                                                });
                                                widget
                                                    .onToggleFavorite(dest.id);
                                              },
                                              onToggleBookmark: () {
                                                setState(() {
                                                  if (_bookmarkedIds
                                                      .contains(dest.id)) {
                                                    _bookmarkedIds
                                                        .remove(dest.id);
                                                  } else {
                                                    _bookmarkedIds.add(dest.id);
                                                  }
                                                });
                                                widget.onToggleBookmark
                                                    ?.call(dest.id);
                                              },
                                              onToggleAddToTrip: () {
                                                setState(() {
                                                  if (_tripIds
                                                      .contains(dest.id)) {
                                                    _tripIds.remove(dest.id);
                                                  } else {
                                                    _tripIds.add(dest.id);
                                                  }
                                                });
                                                widget.onToggleTrip(dest.id);
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                      onToggleFavorite: () {
                                        setState(() {
                                          if (_favoriteIds.contains(dest.id)) {
                                            _favoriteIds.remove(dest.id);
                                          } else {
                                            _favoriteIds.add(dest.id);
                                          }
                                        });
                                        widget.onToggleFavorite(dest.id);
                                      },
                                      onToggleTrip: () {
                                        setState(() {
                                          if (_tripIds.contains(dest.id)) {
                                            _tripIds.remove(dest.id);
                                          } else {
                                            _tripIds.add(dest.id);
                                          }
                                        });
                                        widget.onToggleTrip(dest.id);
                                      },
                                    );
                                  },
                                ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool noSavedAtAll) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: FuntaColors.surfaceTintHigh),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: FuntaColors.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: FuntaColors.primaryContainer,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                noSavedAtAll
                    ? 'No favorite places yet'
                    : 'No saved ${_activeFilter.toLowerCase()} spots',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                noSavedAtAll
                    ? 'Tap the heart icon on any destination to save it here.'
                    : 'Switch filters or explore more destinations.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: noSavedAtAll
                    ? (widget.onOpenExplore ??
                        () => Navigator.of(context).pop())
                    : () => setState(() => _activeFilter = 'All'),
                style: FilledButton.styleFrom(
                  backgroundColor: FuntaColors.primaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  noSavedAtAll ? 'Explore Destinations' : 'Show All Saved',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoritePlaceCard extends StatelessWidget {
  final DestinationModel destination;
  final String categoryBadge;
  final bool isAddedToTrip;
  final VoidCallback onTapCard;
  final VoidCallback onToggleFavorite;
  final VoidCallback onToggleTrip;

  const _FavoritePlaceCard({
    required this.destination,
    required this.categoryBadge,
    required this.isAddedToTrip,
    required this.onTapCard,
    required this.onToggleFavorite,
    required this.onToggleTrip,
  });

  @override
  Widget build(BuildContext context) {
    final openTime = destination.openHours.split('-').first.trim();
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FuntaColors.surfaceTintHigh),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          GestureDetector(
            onTap: onTapCard,
            child: SizedBox(
              height: 168,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FuntaSmartImage(
                    destination.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: FuntaColors.surfaceContainerSoft,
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
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF121224).withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        categoryBadge,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primaryContainer,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: InkWell(
                      onTap: onToggleFavorite,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.95),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 19,
                          color: Color(0xFFE5484D),
                          semanticLabel: 'Remove from favorites',
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                destination.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${destination.district}, ${destination.city}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: FuntaColors.amberBorder,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                destination.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Open $openTime · ~${destination.formattedDuration} visit',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onToggleTrip,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isAddedToTrip
                          ? FuntaColors.surfaceContainer
                          : FuntaColors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                      border: isAddedToTrip
                          ? Border.all(color: FuntaColors.primaryBorderSoft)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isAddedToTrip
                              ? Icons.check_rounded
                              : Icons.add_rounded,
                          size: 16,
                          color: isAddedToTrip
                              ? FuntaColors.primaryContainer
                              : Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isAddedToTrip ? 'Added' : 'Add to Trip',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isAddedToTrip
                                ? FuntaColors.primaryContainer
                                : Colors.white,
                          ),
                        ),
                      ],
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
