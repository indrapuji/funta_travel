import 'package:material_ui/material_ui.dart';
import '../data/festival_details_data.dart';
import '../data/festivals_data.dart';
import '../repositories/destination_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/destination_map_preview.dart';
import 'explore_destinations_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'picked_for_you_screen.dart';

class FestivalDetailsScreen extends StatefulWidget {
  final FuntaFestivalItem festival;
  final FuntaDestinationItem? initialDestination;
  final bool initialIsSaved;
  final bool initialIsFavorite;
  final bool initialIsAddedToTrip;
  final VoidCallback? onToggleSave;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onToggleAddToTrip;

  const FestivalDetailsScreen({
    super.key,
    required this.festival,
    this.initialDestination,
    this.initialIsSaved = false,
    this.initialIsFavorite = false,
    this.initialIsAddedToTrip = false,
    this.onToggleSave,
    this.onToggleFavorite,
    this.onToggleAddToTrip,
  });

  @override
  State<FestivalDetailsScreen> createState() => _FestivalDetailsScreenState();
}

class _FestivalDetailsScreenState extends State<FestivalDetailsScreen> {
  late final FuntaFestivalDetailContent _detail;
  late String _activeDayId;
  late bool _isSaved;
  late bool _isFavorite;
  late bool _isAddedToTrip;
  FuntaDestinationItem? _linkedDestination;
  bool _isOpeningMap = false;

  @override
  void initState() {
    super.initState();
    _detail = getFuntaFestivalDetail(widget.festival);
    _activeDayId = _detail.scheduleDays.isNotEmpty
        ? _detail.scheduleDays.first.id
        : 'day1';
    _isSaved = widget.initialIsSaved;
    _isFavorite = widget.initialIsFavorite;
    _isAddedToTrip = widget.initialIsAddedToTrip;
    _linkedDestination = widget.initialDestination;
    if (_linkedDestination == null) {
      _loadLinkedDestination();
    }
  }

  Future<void> _loadLinkedDestination() async {
    try {
      final fetched = await DestinationRepository.instance
          .fetchDestinationById(widget.festival.destinationId);
      if (!mounted) return;
      setState(() {
        _linkedDestination = fetched.toFuntaDestinationItem();
      });
    } catch (_) {
      // Fall back cleanly to stylized preview map if offline/unreachable.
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

  Future<void> _openVenueOnMap() async {
    if (_isOpeningMap) return;
    FuntaDestinationItem? target = _linkedDestination;
    if (target == null) {
      setState(() => _isOpeningMap = true);
      try {
        final fetched = await DestinationRepository.instance
            .fetchDestinationById(widget.festival.destinationId);
        if (!mounted) return;
        target = fetched.toFuntaDestinationItem();
        setState(() => _linkedDestination = target);
      } catch (_) {
        if (!mounted) return;
        _showToast('Unable to open venue map right now.');
        return;
      } finally {
        if (mounted) {
          setState(() => _isOpeningMap = false);
        }
      }
    }

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreDestinationsScreen(
          initialLocation: target!.location,
          initialCategory: 'All',
          initialMapView: true,
          initialFocusedDestinationId: target.id,
          singleDestinationOnly: true,
          singleDestination: target,
          onBack: () => Navigator.of(context).pop(),
          onBackHome: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _planFestivalRoute() {
    final city = widget.festival.city.trim().isNotEmpty
        ? widget.festival.city.trim()
        : 'Jakarta';
    final hotel = SmartLoopService.defaultStayForCity(city);
    final destId = widget.festival.destinationId.trim();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PickedForYouScreen(
          isMulti: false,
          totalDays: 1,
          tripName: widget.festival.title,
          destination: '$city, Indonesia',
          hotel: hotel,
          transport: 'Public Transportation',
          initialStopIds: destId.isNotEmpty ? [destId] : null,
        ),
      ),
    );
  }

  IconData _iconForKey(String key) {
    switch (key) {
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'music_note':
        return Icons.music_note_rounded;
      case 'directions_bus':
        return Icons.directions_bus_rounded;
      case 'photo_camera':
        return Icons.photo_camera_outlined;
      default:
        return Icons.celebration_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final activeDay = _detail.scheduleDays.firstWhere(
      (d) => d.id == _activeDayId,
      orElse: () => _detail.scheduleDays.first,
    );

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 112 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHero(topInset),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitleSection(),
                      const SizedBox(height: 22),
                      _buildQuickInfoRow(),
                      const SizedBox(height: 24),
                      _buildAboutSection(),
                      const SizedBox(height: 24),
                      _buildScheduleSection(activeDay),
                      const SizedBox(height: 24),
                      _buildHighlightsSection(),
                      const SizedBox(height: 24),
                      _buildVisitorTipCard(),
                      const SizedBox(height: 24),
                      _buildVenueLocationSection(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildStickyBottomBar(bottomInset),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(double topInset) {
    return Container(
      height: 320 + topInset,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FuntaSmartImage(widget.festival.imageAsset, fit: BoxFit.cover),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 96 + topInset,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    FuntaColors.onSurface.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 112,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    FuntaColors.onSurface.withValues(alpha: 0.75),
                    FuntaColors.onSurface.withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: topInset + 14,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _HeroCircleButton(
                  icon: Icons.arrow_back_rounded,
                  iconColor: FuntaColors.onSurface,
                  onTap: () => Navigator.of(context).pop(),
                ),
                Row(
                  children: [
                    _HeroCircleButton(
                      icon: _isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      iconColor: _isSaved
                          ? FuntaColors.primary
                          : FuntaColors.onSurface,
                      semanticLabel:
                          _isSaved ? 'Remove bookmark' : 'Save to bookmarks',
                      onTap: () {
                        setState(() => _isSaved = !_isSaved);
                        widget.onToggleSave?.call();
                        _showToast(
                          _isSaved
                              ? 'Saved ${widget.festival.title} to your bookmarks'
                              : 'Removed ${widget.festival.title} from saved events',
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _HeroCircleButton(
                      icon: _isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: _isFavorite
                          ? FuntaColors.error
                          : FuntaColors.onSurface,
                      semanticLabel:
                          _isFavorite ? 'Remove from favorites' : 'Love event',
                      onTap: () {
                        setState(() => _isFavorite = !_isFavorite);
                        widget.onToggleFavorite?.call();
                        _showToast(
                          _isFavorite
                              ? 'Loved ${widget.festival.title}'
                              : 'Removed ${widget.festival.title} from favorites',
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 16,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: FuntaColors.tertiaryFixed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _detail.heroBadge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onTertiaryFixed,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: FuntaColors.onSurface.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    _detail.heroDateLabel,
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
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: FuntaColors.primaryFixed.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.celebration_rounded,
                size: 14,
                color: FuntaColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                _detail.categoryLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.festival.title,
          style: const TextStyle(
            fontSize: 24,
            height: 1.25,
            letterSpacing: -0.36,
            fontWeight: FontWeight.w800,
            color: FuntaColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 18,
              color: FuntaColors.primaryContainer,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _detail.fullAddress,
                style: const TextStyle(
                  fontSize: 15,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickInfoRow() {
    return Row(
      children: [
        Expanded(
          child: _QuickInfoCard(
            icon: Icons.calendar_month_rounded,
            label: 'Dates',
            value: _detail.shortDates,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickInfoCard(
            icon: Icons.schedule_rounded,
            label: 'Hours',
            value: _detail.hours,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickInfoCard(
            icon: Icons.confirmation_number_outlined,
            label: 'Admission',
            value: _detail.admission,
          ),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About this festival',
          style: TextStyle(
            fontSize: 20,
            height: 1.3,
            letterSpacing: -0.2,
            fontWeight: FontWeight.w700,
            color: FuntaColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _detail.about,
          style: const TextStyle(
            fontSize: 15,
            height: 1.53,
            color: FuntaColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleSection(FuntaFestivalScheduleDay activeDay) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Event Schedule',
              style: TextStyle(
                fontSize: 20,
                height: 1.3,
                letterSpacing: -0.2,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Text(
              _detail.programLabel,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: FuntaColors.primary,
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
            itemCount: _detail.scheduleDays.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final day = _detail.scheduleDays[index];
              final active = day.id == activeDay.id;
              return Material(
                color: active
                    ? FuntaColors.primaryContainer
                    : FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                elevation: active ? 2 : 0,
                shadowColor:
                    FuntaColors.primaryContainer.withValues(alpha: 0.25),
                child: InkWell(
                  onTap: () => setState(() => _activeDayId = day.id),
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Center(
                      child: Text(
                        day.tabLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w500,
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
        const SizedBox(height: 12),
        for (int i = 0; i < activeDay.items.length; i++) ...[
          _ScheduleItemCard(item: activeDay.items[i]),
          if (i < activeDay.items.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildHighlightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Festival Highlights',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: FuntaColors.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _detail.highlights
              .map(
                (item) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _iconForKey(item.iconKey),
                        size: 16,
                        color: FuntaColors.primaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildVisitorTipCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.tertiaryFixed.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.tertiaryFixedDim.withValues(alpha: 0.40),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: FuntaColors.tertiaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.tips_and_updates_rounded,
              size: 19,
              color: FuntaColors.onTertiaryFixed,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _detail.visitorTip.title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _detail.visitorTip.badge,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _detail.visitorTip.body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.46,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVenueLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Venue Location',
              style: TextStyle(
                fontSize: 20,
                height: 1.3,
                letterSpacing: -0.2,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            InkWell(
              onTap: _openVenueOnMap,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View on Map',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: FuntaColors.primaryContainer,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FuntaDestinationMapPreview(
          address: _detail.mapAddressLabel,
          mapTheme: _linkedDestination?.mapTheme ?? FuntaMapTheme.park,
          latitude: _linkedDestination?.latitude,
          longitude: _linkedDestination?.longitude,
          onTap: _openVenueOnMap,
        ),
      ],
    );
  }

  Widget _buildStickyBottomBar(double bottomInset) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + bottomInset),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.96),
        border: const Border(
          top: BorderSide(color: FuntaColors.surfaceContainer),
        ),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _detail.bottomDateLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
              Text(
                _detail.admission,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          InkWell(
            onTap: _planFestivalRoute,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Plan Route',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: () {
                setState(() => _isAddedToTrip = !_isAddedToTrip);
                widget.onToggleAddToTrip?.call();
                _showToast(
                  _isAddedToTrip
                      ? 'Added ${widget.festival.title} to your trip'
                      : 'Removed ${widget.festival.title} from trip',
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: _isAddedToTrip
                      ? FuntaColors.primaryFixed
                      : FuntaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: FuntaColors.onSurface.withValues(alpha: 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isAddedToTrip ? Icons.check_rounded : Icons.add_rounded,
                      size: 19,
                      color:
                          _isAddedToTrip ? FuntaColors.primary : Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        _isAddedToTrip ? 'Added to Trip' : 'Add to Trip',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _isAddedToTrip
                              ? FuntaColors.primary
                              : Colors.white,
                        ),
                      ),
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

class _HeroCircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String? semanticLabel;
  final VoidCallback onTap;

  const _HeroCircleButton({
    required this.icon,
    required this.iconColor,
    this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.90),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: FuntaColors.onSurface.withValues(alpha: 0.14),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
    if (semanticLabel == null) return button;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: button,
    );
  }
}

class _QuickInfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _QuickInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: FuntaColors.primaryContainer),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleItemCard extends StatelessWidget {
  final FuntaFestivalScheduleItem item;

  const _ScheduleItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.time,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: FuntaColors.onSurfaceVariant,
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
