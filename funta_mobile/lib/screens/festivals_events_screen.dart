import 'package:material_ui/material_ui.dart';
import '../data/festivals_data.dart';
import '../repositories/funta_api_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/home_bottom_nav.dart';
import 'festival_details_screen.dart';
import 'my_trips_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'picked_for_you_screen.dart';

class FestivalsEventsScreen extends StatefulWidget {
  final String initialCity;
  final Set<String>? favoriteIds;
  final Set<String>? tripIds;
  final ValueChanged<String>? onToggleFavorite;
  final ValueChanged<String>? onToggleTrip;
  final VoidCallback? onOpenExplore;
  final VoidCallback? onOpenMyTrips;
  final VoidCallback? onOpenProfile;

  const FestivalsEventsScreen({
    super.key,
    this.initialCity = 'All',
    this.favoriteIds,
    this.tripIds,
    this.onToggleFavorite,
    this.onToggleTrip,
    this.onOpenExplore,
    this.onOpenMyTrips,
    this.onOpenProfile,
  });

  @override
  State<FestivalsEventsScreen> createState() => _FestivalsEventsScreenState();
}

class _FestivalsEventsScreenState extends State<FestivalsEventsScreen> {
  late String _selectedCity = widget.initialCity;
  bool _isSearchOpen = false;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _localTripIds = <String>{};
  List<FuntaFestivalItem> _festivals = const [];

  @override
  void initState() {
    super.initState();
    _loadFestivals();
  }

  Future<void> _loadFestivals() async {
    try {
      final raw = await FuntaApiRepository.instance.fetchFestivals();
      if (!mounted) return;
      setState(() {
        _festivals = raw.map(FuntaFestivalItem.fromJson).toList();
      });
    } catch (_) {
      // Keep empty state on failure.
    }
  }

  bool _isAdded(String destinationId) {
    return (widget.tripIds?.contains(destinationId) ?? false) ||
        _localTripIds.contains(destinationId);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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

  void _openSpot(FuntaFestivalItem festival) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FestivalDetailsScreen(
          festival: festival,
          initialIsAddedToTrip: _isAdded(festival.destinationId),
          onToggleAddToTrip: () => _toggleTrip(festival),
        ),
      ),
    );
  }

  void _openFestivalItinerary() {
    final rawCity = _selectedCity.trim();
    final city = (rawCity.isEmpty || rawCity.toLowerCase() == 'all')
        ? (_festivals.isNotEmpty && _festivals.first.city.trim().isNotEmpty
            ? _festivals.first.city.trim()
            : 'Jakarta')
        : rawCity;
    final hotel = SmartLoopService.defaultStayForCity(city);
    final cityMatches = _festivals.where(
      (f) => f.city.trim().toLowerCase() == city.toLowerCase(),
    );
    final destId = cityMatches.isNotEmpty
        ? cityMatches.first.destinationId.trim()
        : '';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PickedForYouScreen(
          isMulti: false,
          totalDays: 1,
          tripName: '$city Festival Day',
          destination: '$city, Indonesia',
          hotel: hotel,
          transport: 'Public Transportation',
          initialStopIds: destId.isNotEmpty ? [destId] : null,
        ),
      ),
    );
  }

  void _toggleTrip(FuntaFestivalItem festival) {
    final alreadyAdded = _isAdded(festival.destinationId);
    if (widget.onToggleTrip != null) {
      widget.onToggleTrip!(festival.destinationId);
    } else {
      setState(() {
        if (alreadyAdded) {
          _localTripIds.remove(festival.destinationId);
        } else {
          _localTripIds.add(festival.destinationId);
        }
      });
    }
    setState(() {});
    _showToast(
      alreadyAdded
          ? 'Removed ${festival.title} from trip'
          : 'Added ${festival.title} to your trip',
    );
  }

  List<FuntaFestivalItem> get _filteredFestivals {
    final q = _searchQuery.trim().toLowerCase();
    final items = _festivals.where((item) {
      final matchesCity = _selectedCity == 'All' || item.city == _selectedCity;
      final matchesQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.city.toLowerCase().contains(q) ||
          item.venue.toLowerCase().contains(q) ||
          item.summary.toLowerCase().contains(q);
      return matchesCity && matchesQuery;
    }).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final filtered = _filteredFestivals;
    final featured = filtered.isNotEmpty ? filtered.first : null;
    final upcoming =
        filtered.length > 1 ? filtered.sublist(1) : const <FuntaFestivalItem>[];

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                _buildStickyHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, 112 + bottomInset),
                    child: filtered.isEmpty
                        ? _buildEmptyState()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (featured != null)
                                _buildFeaturedCard(featured),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Upcoming Calendar',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Showing ${filtered.length} ${filtered.length == 1 ? 'event' : 'events'}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              for (int i = 0; i < upcoming.length; i++) ...[
                                _buildUpcomingCard(upcoming[i]),
                                if (i < upcoming.length - 1)
                                  const SizedBox(height: 14),
                              ],
                              const SizedBox(height: 20),
                              _buildFestivalRouteTip(),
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
                activeTab: 'explore',
                onHome: () => Navigator.of(context).pop(),
                onExplore: () {
                  if (widget.onOpenExplore != null) {
                    Navigator.of(context).pop();
                    widget.onOpenExplore!();
                  } else {
                    Navigator.of(context).pop();
                  }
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
                  if (widget.onOpenProfile != null) {
                    Navigator.of(context).pop();
                    widget.onOpenProfile!();
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.96),
        border: const Border(
          bottom: BorderSide(color: FuntaColors.surfaceContainer),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Festivals & Events',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.25,
                        letterSpacing: -0.3,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      '2026–2027 · 5 major Indonesian cities',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  setState(() {
                    _isSearchOpen = !_isSearchOpen;
                    if (!_isSearchOpen) {
                      _searchCtrl.clear();
                      _searchQuery = '';
                    }
                  });
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _isSearchOpen
                        ? FuntaColors.primaryFixed
                        : FuntaColors.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isSearchOpen ? Icons.close_rounded : Icons.search_rounded,
                    size: 20,
                    color: _isSearchOpen
                        ? FuntaColors.primary
                        : FuntaColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (_isSearchOpen) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (v) => setState(() => _searchQuery = v),
              style:
                  const TextStyle(fontSize: 13.5, color: FuntaColors.onSurface),
              decoration: InputDecoration(
                hintText: 'Search festival, city, or venue...',
                hintStyle:
                    const TextStyle(fontSize: 13, color: FuntaColors.outline),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: FuntaColors.outline,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: FuntaColors.outline,
                        ),
                      )
                    : null,
                filled: true,
                fillColor: FuntaColors.surfaceContainerLow,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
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
                final active = _selectedCity == city;
                final label =
                    city == 'All' ? 'All (${_festivals.length})' : city;
                return Material(
                  color: active
                      ? FuntaColors.primaryContainer
                      : FuntaColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                  elevation: active ? 2 : 0,
                  shadowColor:
                      FuntaColors.primaryContainer.withValues(alpha: 0.25),
                  child: InkWell(
                    onTap: () => setState(() => _selectedCity = city),
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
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
        ],
      ),
    );
  }

  Widget _buildFeaturedCard(FuntaFestivalItem festival) {
    final added = _isAdded(festival.destinationId);
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: FuntaColors.surfaceContainer),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _openSpot(festival),
            child: SizedBox(
              height: 192,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FuntaSmartImage(
                    festival.imageAsset,
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          FuntaColors.onSurface.withValues(alpha: 0.35),
                          FuntaColors.onSurface.withValues(alpha: 0.90),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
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
                      ],
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          festival.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          festival.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: Colors.white.withValues(alpha: 0.88),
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
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: FuntaColors.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    festival.venue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _openSpot(festival),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: FuntaColors.primaryFixed.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'View Spot',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _toggleTrip(festival),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color:
                          added ? const Color(0xFFE6F7EE) : FuntaColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      added ? 'Added ✓' : 'Add to Trip',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: added ? const Color(0xFF177245) : Colors.white,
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

  Widget _buildUpcomingCard(FuntaFestivalItem festival) {
    final added = _isAdded(festival.destinationId);
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: FuntaColors.surfaceContainer),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => _openSpot(festival),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: FuntaSmartImage(
                      festival.imageAsset,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: FuntaColors.primaryFixed
                                    .withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                festival.city,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                festival.dateLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          festival.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          festival.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.38,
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
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 11),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: FuntaColors.surfaceContainer),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.festival_rounded,
                  size: 15,
                  color: FuntaColors.primary,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    festival.venue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _toggleTrip(festival),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        added ? 'In Trip' : 'Plan Trip',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: added
                              ? const Color(0xFF177245)
                              : FuntaColors.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        added
                            ? Icons.check_rounded
                            : Icons.chevron_right_rounded,
                        size: 16,
                        color: added
                            ? const Color(0xFF177245)
                            : FuntaColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFestivalRouteTip() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 21,
              color: FuntaColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Combine Festivals & Nearby Spots',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Build an optimized day route around festival hours so you avoid peak traffic and catch every highlight.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _openFestivalItinerary,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Create Festival Itinerary',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primary,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: FuntaColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_busy_rounded,
            size: 38,
            color: FuntaColors.primaryContainer.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          const Text(
            'No festivals found',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try clearing your search or selecting another city.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () {
              _searchCtrl.clear();
              setState(() {
                _selectedCity = 'All';
                _searchQuery = '';
              });
            },
            style: TextButton.styleFrom(
              backgroundColor: FuntaColors.primaryFixed,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Reset Filters',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
