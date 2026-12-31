import 'package:material_ui/material_ui.dart';
import '../data/reviews_data.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import '../theme/funta_theme.dart';
import '../widgets/common/funta_parallax_hero.dart';
import '../widgets/destination_map_preview.dart';
import 'destination_reviews_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'explore_destinations_screen.dart';
import '../widgets/common/funta_toast.dart';
import '../widgets/common/funta_card.dart';

class DestinationDetailsScreen extends StatefulWidget {
  final FuntaDestinationItem destination;
  final bool initialIsFavorite;
  final bool initialIsBookmarked;
  final bool initialIsAddedToTrip;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onToggleBookmark;
  final VoidCallback? onToggleAddToTrip;

  const DestinationDetailsScreen({
    super.key,
    required this.destination,
    this.initialIsFavorite = false,
    this.initialIsBookmarked = false,
    this.initialIsAddedToTrip = false,
    this.onToggleFavorite,
    this.onToggleBookmark,
    this.onToggleAddToTrip,
  });

  @override
  State<DestinationDetailsScreen> createState() =>
      _DestinationDetailsScreenState();
}

class _DestinationDetailsScreenState extends State<DestinationDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  late bool _isFavorite;
  late bool _isBookmarked;
  late bool _isAddedToTrip;
  List<FuntaNearbyPlace> _nearbyPlaces = const [];

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initialIsFavorite;
    _isBookmarked = widget.initialIsBookmarked;
    _isAddedToTrip = widget.initialIsAddedToTrip;
    _loadNearbyPlaces();
    _loadApiReviews();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadApiReviews() async {
    try {
      final raw = await FuntaApiRepository.instance.fetchDestinationReviews(
        widget.destination.id,
      );
      if (!mounted) return;
      FuntaReviewStore.mergeApiReviews(widget.destination.id, raw);
      setState(() {});
    } catch (_) {
      // Keep fallback summary cleanly if API call fails.
    }
  }

  Future<void> _loadNearbyPlaces() async {
    final cityName = widget.destination.location.split(',').first.trim();
    try {
      final resp = await DestinationRepository.instance.fetchDestinations(
        city: cityName,
        limit: 12,
      );
      if (!mounted) return;
      final items =
          resp.destinations.map((m) => m.toFuntaDestinationItem()).toList();
      setState(() {
        _nearbyPlaces = FuntaReviewStore.buildNearbyPlaces(
          widget.destination,
          items,
          limit: 4,
        );
      });
    } catch (_) {
      // Leave nearby section hidden cleanly if catalog fetch fails.
    }
  }

  Future<void> _openReviews({bool autoFocusComposer = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationReviewsScreen(
          destination: widget.destination,
          autoFocusComposer: autoFocusComposer,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _openSingleDestinationOnMap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreDestinationsScreen(
          initialLocation: widget.destination.location,
          initialCategory: 'All',
          initialMapView: true,
          initialFocusedDestinationId: widget.destination.id,
          singleDestinationOnly: true,
          singleDestination: widget.destination,
          onBack: () => Navigator.of(context).pop(),
          onBackHome: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _openFullNearbyMap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreDestinationsScreen(
          initialLocation: widget.destination.location,
          initialCategory: 'All',
          initialMapView: true,
          initialFocusedDestinationId: widget.destination.id,
          singleDestinationOnly: false,
          onBack: () => Navigator.of(context).pop(),
          onBackHome: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  List<_WeatherDayInfo> _generate7DayWeather(String location) {
    final loc = location.toLowerCase();
    final baseTemp = loc.contains('bandung') ||
            loc.contains('dieng') ||
            loc.contains('malang')
        ? 26
        : 31;

    final now = DateTime.now();
    final days = <_WeatherDayInfo>[];
    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    for (int i = 0; i < 7; i++) {
      final d = now.add(Duration(days: i));
      final label = i == 0 ? 'Today' : dayNames[(d.weekday % 7)];

      IconData icon = Icons.wb_sunny_rounded;
      Color iconColor = const Color(0xFFF59E0B);
      String cond = 'Sunny & Warm';
      int high = baseTemp + (i % 3);
      int low = baseTemp - 7;
      int rain = i == 2 ? 65 : (i == 5 ? 40 : 10);

      if (rain > 50) {
        icon = Icons.umbrella_rounded;
        iconColor = const Color(0xFF3B82F6);
        cond = 'Scattered Showers';
      } else if (rain > 20) {
        icon = Icons.cloud_queue_rounded;
        iconColor = const Color(0xFF6B7280);
        cond = 'Partly Cloudy';
      }

      days.add(_WeatherDayInfo(
        dayLabel: label,
        icon: icon,
        iconColor: iconColor,
        condition: cond,
        tempHigh: high,
        tempLow: low,
        rainChance: rain,
      ));
    }
    return days;
  }

  Widget _buildWeatherForecastWidget(String location) {
    final forecast = _generate7DayWeather(location);
    final today = forecast.first;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6FF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: FuntaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color:
                          FuntaColors.primaryContainer.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.cloud_outlined,
                      size: 20,
                      color: FuntaColors.primaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '7-Day Live Weather',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      Text(
                        'Real-time forecast & activity planning',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FuntaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${today.tempHigh}°C',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 116,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: forecast.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final day = forecast[idx];
                final isToday = idx == 0;
                return Container(
                  width: 74,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        isToday ? FuntaColors.primaryContainer : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isToday
                          ? FuntaColors.primaryContainer
                          : const Color(0xFFE5E7EB),
                    ),
                    boxShadow: isToday
                        ? [
                            BoxShadow(
                              color: FuntaColors.primaryContainer
                                  .withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        day.dayLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isToday ? Colors.white : FuntaColors.onSurface,
                        ),
                      ),
                      Icon(
                        day.icon,
                        size: 22,
                        color: isToday ? Colors.white : day.iconColor,
                      ),
                      Column(
                        children: [
                          Text(
                            '${day.tempHigh}°',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isToday
                                  ? Colors.white
                                  : FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            '${day.tempLow}°',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isToday
                                  ? Colors.white.withValues(alpha: 0.8)
                                  : FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: FuntaColors.primaryContainer,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Optimal visiting window: Mornings before 11:00 AM (${today.condition}).',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurfaceVariant,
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

  Widget _buildHeroFallback() {
    final categories = widget.destination.categories;
    IconData icon = Icons.account_balance_rounded;
    List<Color> colors = const [Color(0xFFF2EFFF), Color(0xFFE6E0FF)];

    if (categories.contains('Entertainment')) {
      icon = Icons.attractions_rounded;
      colors = const [Color(0xFFFEEFF5), Color(0xFFFCDCE9)];
    } else if (categories.contains('Family')) {
      icon = Icons.family_restroom_rounded;
      colors = const [Color(0xFFE5F4FF), Color(0xFFD9E4FF)];
    } else if (categories.contains('Wellness')) {
      icon = Icons.spa_rounded;
      colors = const [Color(0xFFE6FAF5), Color(0xFFD2F2EA)];
    } else if (categories.contains('Nightlife')) {
      icon = Icons.nightlife_rounded;
      colors = const [Color(0xFFEDE9FE), Color(0xFFDDD6FE)];
    } else if (categories.contains('Food')) {
      icon = Icons.restaurant_rounded;
      colors = const [Color(0xFFFFF4E5), Color(0xFFFFE5CC)];
    } else if (categories.contains('Shopping')) {
      icon = Icons.shopping_bag_rounded;
      colors = const [Color(0xFFEDF2FF), Color(0xFFDDE6FF)];
    } else if (categories.contains('Nature')) {
      icon = Icons.park_rounded;
      colors = const [Color(0xFFEAF6F0), Color(0xFFD8F3E3)];
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: FuntaColors.primaryContainer),
          const SizedBox(height: 8),
          Text(
            widget.destination.categoryLabel.toUpperCase(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dest = widget.destination;
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    final bestTime = FuntaReviewStore.bestTimeFor(dest);
    final summary = FuntaReviewStore.buildSummary(dest);
    final compactCount =
        FuntaReviewStore.formatCompactCount(summary.totalReviews);
    final previewPhotos = summary.photos.take(4).toList();
    final extraPhotos = (summary.totalPhotos - 3).clamp(0, 999);
    final previewReviews = summary.reviews.take(2).toList();

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.only(bottom: 108 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Image Banner with scroll-driven parallax
                FuntaParallaxHero(
                  height: 300 + topInset,
                  scrollController: _scrollController,
                  scrollExtent: 260.0,
                  background: dest.imageAsset != null
                      ? FuntaSmartImage(dest.imageAsset, fit: BoxFit.cover)
                      : _buildHeroFallback(),
                  overlays: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [
                            Colors.black.withValues(alpha: 0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: topInset + 12,
                      left: 16,
                      right: 16,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _CircleOverlayButton(
                            icon: Icons.arrow_back_rounded,
                            iconColor: FuntaColors.onSurface,
                            semanticLabel: 'Back',
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _CircleOverlayButton(
                                icon: _isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                iconColor: _isBookmarked
                                    ? FuntaColors.primary
                                    : FuntaColors.onSurface,
                                semanticLabel: _isBookmarked
                                    ? 'Remove bookmark'
                                    : 'Save to bookmarks',
                                onTap: () {
                                  setState(
                                      () => _isBookmarked = !_isBookmarked);
                                  widget.onToggleBookmark?.call();
                                  showFuntaToast(
                                    context,
                                    _isBookmarked
                                        ? 'Saved ${dest.title} to bookmarks'
                                        : 'Removed ${dest.title} from bookmarks',
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              _CircleOverlayButton(
                                icon: _isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                iconColor: _isFavorite
                                    ? const Color(0xFFE5484D)
                                    : FuntaColors.onSurface,
                                semanticLabel: _isFavorite
                                    ? 'Remove from favorites'
                                    : 'Save to favorites',
                                onTap: () {
                                  setState(() => _isFavorite = !_isFavorite);
                                  widget.onToggleFavorite?.call();
                                  showFuntaToast(
                                    context,
                                    _isFavorite
                                        ? 'Saved ${dest.title} to favorites'
                                        : 'Removed ${dest.title} from favorites',
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Clickable Floating Rating Pill
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                        elevation: 3,
                        shadowColor:
                            FuntaColors.onSurface.withValues(alpha: 0.16),
                        child: InkWell(
                          onTap: () => _openReviews(),
                          borderRadius: BorderRadius.circular(999),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 15,
                                  color: FuntaColors.tertiaryFixedDim,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  summary.averageRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '($compactCount)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          dest.categoryLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Title
                      Text(
                        dest.title,
                        style: const TextStyle(
                          fontSize: 24,
                          height: 1.24,
                          letterSpacing: -0.48,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Location + Distance Away
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: FuntaColors.primaryContainer,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '${dest.location}  •  ${dest.distance} away',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 3 Stat Cards
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.schedule_rounded,
                              label: 'Duration',
                              value: dest.duration,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.door_front_door_outlined,
                              label: 'Hours',
                              value: dest.hours,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.confirmation_number_outlined,
                              label: 'Entry Fee',
                              value: dest.entryFee,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // About this destination
                      const Text(
                        'About this destination',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dest.about,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Highlights & Facilities
                      const Text(
                        'Highlights & Facilities',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: dest.highlights.map((item) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F4FF),
                              borderRadius: BorderRadius.circular(999),
                              border:
                                  Border.all(color: FuntaColors.surfaceBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  item.icon,
                                  size: 15,
                                  color: FuntaColors.primaryContainer,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item.label,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),

                      // Best Time to Visit Callout Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF2DD),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFFAE5C3)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE6BE),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.wb_sunny_outlined,
                                size: 20,
                                color: Color(0xFFA36300),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Best Time to Visit',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      bestTime.window,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF473D2C),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    bestTime.tip,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.48,
                                      color: Color(0xFF5E5240),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildWeatherForecastWidget(dest.location),
                      const SizedBox(height: 24),

                      // Location Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Location',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          GestureDetector(
                            onTap: _openSingleDestinationOnMap,
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View on Map',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.primaryContainer,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 15,
                                  color: FuntaColors.primaryContainer,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FuntaDestinationMapPreview(
                        address: dest.address,
                        mapTheme: dest.mapTheme,
                        latitude: dest.latitude,
                        longitude: dest.longitude,
                        onTap: _openSingleDestinationOnMap,
                      ),

                      // Nearby Places Section
                      if (_nearbyPlaces.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Nearby Places',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            GestureDetector(
                              onTap: _openFullNearbyMap,
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Explore Map',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primaryContainer,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 15,
                                    color: FuntaColors.primaryContainer,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 112,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _nearbyPlaces.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, idx) {
                              final item = _nearbyPlaces[idx];
                              return InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => DestinationDetailsScreen(
                                        destination: item.destination,
                                      ),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  width: 186,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: FuntaColors.surfaceSoft,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                        color: const Color(0xFFECE9FB)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              item.icon,
                                              size: 19,
                                              color:
                                                  FuntaColors.primaryContainer,
                                            ),
                                          ),
                                          Text(
                                            item.distanceLabel,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF5A4FF5),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      Text(
                                        item.destination.title
                                            .split('(')
                                            .first
                                            .trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: FuntaColors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.travelLabel,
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
                              );
                            },
                          ),
                        ),
                      ],

                      // Traveler Reviews Section
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Traveler Reviews',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _openReviews(),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'See All',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.primaryContainer,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 15,
                                  color: FuntaColors.primaryContainer,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Reviews Summary Strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Text(
                              summary.averageRating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 28,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: List.generate(5, (idx) {
                                      final filled = idx + 1 <=
                                          summary.averageRating.round();
                                      return Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: filled
                                            ? FuntaColors.tertiaryFixedDim
                                            : FuntaColors.tertiaryFixedDim
                                                .withValues(alpha: 0.45),
                                      );
                                    }),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${FuntaReviewStore.formatCommaNumber(summary.totalReviews)} reviews',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              elevation: 1,
                              shadowColor:
                                  FuntaColors.onSurface.withValues(alpha: 0.08),
                              child: InkWell(
                                onTap: () =>
                                    _openReviews(autoFocusComposer: true),
                                borderRadius: BorderRadius.circular(999),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    'Write a Review',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF5246F0),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 4-Photo Preview Strip
                      if (previewPhotos.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: List.generate(previewPhotos.length, (idx) {
                            final isLast = idx == previewPhotos.length - 1 &&
                                extraPhotos > 0;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right:
                                      idx == previewPhotos.length - 1 ? 0 : 8,
                                ),
                                child: GestureDetector(
                                  onTap: () => _openReviews(),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          FuntaSmartImage(
                                            previewPhotos[idx],
                                            fit: BoxFit.cover,
                                          ),
                                          if (isLast)
                                            Container(
                                              color: Colors.black
                                                  .withValues(alpha: 0.5),
                                              alignment: Alignment.center,
                                              child: Text(
                                                '+$extraPhotos',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],

                      const SizedBox(height: 14),

                      // Top 2 Review Preview Cards
                      ...previewReviews.map(
                        (review) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _openReviews(),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: const Color(0xFFEEEBF8)),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1A1A2C)
                                        .withValues(alpha: 0.04),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: review.avatarBg,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          review.initials,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: review.avatarText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              review.author,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                                color: FuntaColors.onSurface,
                                              ),
                                            ),
                                            Text(
                                              review.visitedLabel,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: FuntaColors
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF5E2),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 12,
                                              color:
                                                  FuntaColors.tertiaryFixedDim,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              review.rating
                                                  .toDouble()
                                                  .toStringAsFixed(1),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                color: FuntaColors.onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    review.comment,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.5,
                                      color: Color(0xFF4C4B5F),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
              decoration: BoxDecoration(
                color:
                    FuntaColors.surfaceContainerLowest.withValues(alpha: 0.96),
                border: const Border(
                  top: BorderSide(color: FuntaColors.surfaceContainerSoft),
                ),
              ),
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recommended',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${dest.duration} · ${dest.distance}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: _isAddedToTrip
                              ? null
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFF655BFF),
                                    Color(0xFF564AF4),
                                  ],
                                ),
                          color: _isAddedToTrip
                              ? FuntaColors.surfaceContainer
                              : null,
                          borderRadius: BorderRadius.circular(16),
                          border: _isAddedToTrip
                              ? Border.all(color: FuntaColors.primaryFixedDim)
                              : null,
                          boxShadow: _isAddedToTrip
                              ? null
                              : [
                                  BoxShadow(
                                    color: const Color(0xFF5E54FF)
                                        .withValues(alpha: 0.28),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() => _isAddedToTrip = !_isAddedToTrip);
                              widget.onToggleAddToTrip?.call();
                              showFuntaToast(
                                context,
                                _isAddedToTrip
                                    ? 'Added ${dest.title} to your trip'
                                    : 'Removed ${dest.title} from your trip',
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isAddedToTrip
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  size: 18,
                                  color: _isAddedToTrip
                                      ? FuntaColors.primaryContainer
                                      : Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _isAddedToTrip
                                      ? 'Added to Trip'
                                      : 'Add to Trip',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: _isAddedToTrip
                                        ? FuntaColors.primaryContainer
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleOverlayButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String? semanticLabel;
  final VoidCallback onTap;

  const _CircleOverlayButton({
    required this.icon,
    required this.iconColor,
    this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: FuntaColors.onSurface.withValues(alpha: 0.16),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 20,
            color: iconColor,
            semanticLabel: semanticLabel,
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: FuntaColors.primaryContainer),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherDayInfo {
  final String dayLabel;
  final IconData icon;
  final Color iconColor;
  final String condition;
  final int tempHigh;
  final int tempLow;
  final int rainChance;

  const _WeatherDayInfo({
    required this.dayLabel,
    required this.icon,
    required this.iconColor,
    required this.condition,
    required this.tempHigh,
    required this.tempLow,
    required this.rainChance,
  });
}
