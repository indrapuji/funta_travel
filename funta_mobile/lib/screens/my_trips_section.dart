import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_buttons.dart';
import '../widgets/funta_skeleton.dart';
import 'add_trip_screen.dart';
import 'single_day_trip_completed_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'trip_completed_screen.dart';

class _CompletedCardItem {
  final String id;
  final String title;
  final String dateLabel;
  final String durationShort;
  final String metaSubtitle;
  final String imageAsset;
  final int completedAtMs;
  final MultiDayProgressSnapshot? multiDay;
  final SingleDayProgressSnapshot? singleDay;
  final TripModel? apiTrip;

  const _CompletedCardItem({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.durationShort,
    required this.metaSubtitle,
    required this.imageAsset,
    required this.completedAtMs,
    this.multiDay,
    this.singleDay,
    this.apiTrip,
  });
}

class MyTripsSection extends StatefulWidget {
  final bool isGuest;
  final String? authToken;
  final AuthTripRepository? repository;
  final VoidCallback onLoginTap;
  final VoidCallback onCreateTrip;
  final VoidCallback? onAddTrip;
  final int refreshTick;
  final ValueChanged<TripModel> onViewItinerary;
  final VoidCallback? onSeeAll;
  final ValueChanged<bool>? onHasTripsChanged;
  final double topSpacing;
  final bool showTopDivider;
  final double bottomSpacing;
  final double horizontalPadding;

  const MyTripsSection({
    super.key,
    required this.isGuest,
    this.authToken,
    this.repository,
    required this.onLoginTap,
    required this.onCreateTrip,
    this.onAddTrip,
    this.refreshTick = 0,
    required this.onViewItinerary,
    this.onSeeAll,
    this.onHasTripsChanged,
    this.topSpacing = 0,
    this.showTopDivider = false,
    this.bottomSpacing = 0,
    this.horizontalPadding = 0,
  });

  @override
  State<MyTripsSection> createState() => _MyTripsSectionState();
}

class _MyTripsSectionState extends State<MyTripsSection> {
  static const double _cardGap = 12;
  static const double _rightPeek = 20;

  List<TripModel> _trips = const [];
  bool _isLoading = false;
  String? _errorMessage;
  int _completedPageIdx = 0;
  bool? _lastReportedHasTrips;

  late final ScrollController _carouselScrollCtrl = ScrollController();

  AuthTripRepository get _repository =>
      widget.repository ?? AuthTripRepository.instance;

  bool get _hasActiveSession =>
      !widget.isGuest &&
      widget.authToken != null &&
      widget.authToken!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_hasActiveSession) {
      _loadTrips();
    }
  }

  @override
  void dispose() {
    _carouselScrollCtrl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MyTripsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isGuest != oldWidget.isGuest ||
        widget.authToken != oldWidget.authToken ||
        widget.refreshTick != oldWidget.refreshTick) {
      if (_hasActiveSession) {
        _loadTrips();
      } else {
        setState(() {
          _trips = const [];
          _isLoading = false;
          _errorMessage = null;
          _completedPageIdx = 0;
        });
        _notifyHasTripsIfChanged(false);
      }
    }
  }

  void _notifyHasTripsIfChanged(bool hasTrips) {
    if (_lastReportedHasTrips == hasTrips) return;
    _lastReportedHasTrips = hasTrips;
    final callback = widget.onHasTripsChanged;
    if (callback == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      callback(hasTrips);
    });
  }

  void _jumpToCarouselStartIfNeeded(int itemCount) {
    if (_completedPageIdx >= itemCount) {
      final clamped = itemCount <= 0 ? 0 : itemCount - 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_completedPageIdx != clamped) {
          setState(() => _completedPageIdx = clamped);
        }
        if (_carouselScrollCtrl.hasClients) {
          final max = _carouselScrollCtrl.position.maxScrollExtent;
          if (_carouselScrollCtrl.offset > max) {
            _carouselScrollCtrl.jumpTo(max);
          }
        }
      });
    }
  }

  // ignore: unused_element
  void _handleAddTrip() {
    if (widget.onAddTrip != null) {
      widget.onAddTrip!();
      return;
    }
    Navigator.of(context).push<TripModel>(
      MaterialPageRoute(
        builder: (_) => AddTripScreen(
          authToken: widget.authToken,
          isGuest: widget.isGuest,
          repository: _repository,
          onSave: (created) {
            if (!mounted) return;
            setState(() {
              _trips = [created, ..._trips];
            });
            widget.onHasTripsChanged?.call(true);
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

  Future<void> _loadTrips() async {
    final token = widget.authToken;
    if (token == null || token.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await _repository.fetchMyTrips(token: token);
      if (!mounted) return;
      setState(() {
        _trips = fetched;
        _isLoading = false;
      });
      final hasLocalCompleted =
          _completedItemsFromService(ActiveTripProgressService.instance)
              .isNotEmpty;
      _notifyHasTripsIfChanged(fetched.isNotEmpty || hasLocalCompleted);
    } on AuthTripApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat riwayat perjalanan.';
        _isLoading = false;
      });
    }
  }

  String _formatShortDate(int ms) {
    if (ms <= 0) return 'Recent';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }

  String _coverAssetForCity(String city) {
    final lower = city.toLowerCase();
    if (lower.contains('denpasar')) {
      return 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg';
    }
    if (lower.contains('surabaya')) {
      return 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg';
    }
    if (lower.contains('bandung')) {
      return 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg';
    }
    if (lower.contains('yogyakarta')) {
      return 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg';
    }
    return 'assets/images/dest_monas_jakarta_1797582601392.jpg';
  }

  List<_CompletedCardItem> _completedItemsFromService(
    ActiveTripProgressService service,
  ) {
    final items = <_CompletedCardItem>[];

    final single = service.singleDaySnapshot;
    if (single != null && single.isCompleted) {
      final stopsCount = single.totalStops > 0 ? single.totalStops : 4;
      final dist = single.distLabel.trim().isNotEmpty
          ? single.distLabel.trim()
          : (single.isCustom ? '14.2 km' : '14.8 km');
      final transportLabel = single.transport.trim().isNotEmpty
          ? single.transport.trim()
          : 'Public Transit';
      items.add(
        _CompletedCardItem(
          id: 'completed-single',
          title: single.tripName,
          dateLabel: _formatShortDate(single.savedAtMs),
          durationShort: '1-Day',
          metaSubtitle: '$stopsCount Stops · $dist · $transportLabel',
          imageAsset: single.isCustom
              ? 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg'
              : 'assets/images/dest_monas_jakarta_1797582601392.jpg',
          completedAtMs: single.savedAtMs,
          singleDay: single,
        ),
      );
    }

    final multi = service.multiDaySnapshot;
    if (multi != null && multi.isCompleted) {
      final days = multi.dayCount > 0 ? multi.dayCount : 3;
      final stopsCount = multi.totalStops > 0
          ? multi.totalStops
          : (multi.isCustomTrip ? 12 : 8);
      final dist = multi.isCustomTrip ? '71.6 km' : '42.5 km';
      final transportLabel = multi.transport.trim().isNotEmpty
          ? multi.transport.trim()
          : 'Public Transit';
      final multiCity = SmartLoopService.inferCityFromContext(
        hotel: multi.hotel,
        tripName: multi.tripName,
        stopIds:
            multi.dayPlans.expand((d) => d.stops.map((s) => s.id)).toList(),
      );
      items.add(
        _CompletedCardItem(
          id: 'completed-multi',
          title: multi.tripName,
          dateLabel: _formatShortDate(multi.savedAtMs),
          durationShort: '$days-Day',
          metaSubtitle: '$stopsCount Stops · $dist · $transportLabel',
          imageAsset: SmartLoopService.heroImageForCity(
            multiCity,
            jakartaFallback: multi.isCustomTrip
                ? 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg'
                : 'assets/images/jakarta_adventure_trip.jpg',
          ),
          completedAtMs: multi.savedAtMs,
          multiDay: multi,
        ),
      );
    }

    items.sort((a, b) => b.completedAtMs.compareTo(a.completedAtMs));
    return items;
  }

  List<_CompletedCardItem> _buildCompletedItems(
    ActiveTripProgressService service,
  ) {
    final items = _completedItemsFromService(service);
    final apiCompleted =
        _trips.where((t) => t.status.toLowerCase() == 'completed').toList();

    for (final trip in apiCompleted) {
      final transportLabel = trip.transport.trim().isNotEmpty
          ? trip.transport.trim()
          : 'Public Transit';
      items.add(
        _CompletedCardItem(
          id: 'api-${trip.id}',
          title: trip.title,
          dateLabel: trip.dateRange,
          durationShort: trip.durationShort,
          metaSubtitle:
              '${trip.destinationCount} Stops · ${trip.totalDistanceKm.toStringAsFixed(1)} km · $transportLabel',
          imageAsset: trip.imageAsset ?? _coverAssetForCity(trip.city),
          completedAtMs: trip.completedAtMs,
          apiTrip: trip,
        ),
      );
    }
    items.sort((a, b) => b.completedAtMs.compareTo(a.completedAtMs));
    return items;
  }

  void _openCompletedRecap(_CompletedCardItem item) {
    if (item.singleDay != null) {
      final s = item.singleDay!;
      final completedStops = s.stops
          .map(
            (stop) => SingleDayCompletedStop(
              id: stop.id,
              name: stop.name,
              area: stop.area,
              time: stop.time,
              imageAsset: stop.imageAsset,
            ),
          )
          .toList();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (routeCtx) => SingleDayTripCompletedScreen(
            tripName: s.tripName,
            hotel: s.hotel,
            transport: s.transport,
            distLabel: s.distLabel,
            stops: completedStops,
            visitedIds: s.visitedIds,
            isCustom: s.isCustom,
            onBack: () => Navigator.of(routeCtx).pop(),
            onMyTrips: () {
              Navigator.of(routeCtx).pop();
              widget.onSeeAll?.call();
            },
          ),
        ),
      );
      return;
    }

    if (item.multiDay != null) {
      final m = item.multiDay!;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (routeCtx) => TripCompletedScreen(
            tripName: m.tripName,
            hotel: m.hotel,
            transport: m.transport,
            dayPlans: m.dayPlans,
            visitedMap: m.visitedMap,
            isCustomTrip: m.isCustomTrip,
            onBack: () => Navigator.of(routeCtx).pop(),
            onMyTrips: () {
              Navigator.of(routeCtx).pop();
              widget.onSeeAll?.call();
            },
          ),
        ),
      );
      return;
    }

    if (item.apiTrip != null) {
      widget.onViewItinerary(item.apiTrip!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ActiveTripProgressService.instance,
      builder: (context, _) {
        final service = ActiveTripProgressService.instance;
        final activeTrip =
            _hasActiveSession ? service.latestInProgressTrip : null;
        final completedItems = _hasActiveSession
            ? _buildCompletedItems(service)
            : const <_CompletedCardItem>[];

        if (_hasActiveSession && !_isLoading && _errorMessage == null) {
          _notifyHasTripsIfChanged(
            _trips.isNotEmpty ||
                completedItems.isNotEmpty ||
                activeTrip != null,
          );
        }

        // State 3: Signed-in with active in-progress trip and no completed trips ->
        // In-progress banner sits at the top of Home; My Trips section stays hidden.
        if (_hasActiveSession &&
            !_isLoading &&
            _errorMessage == null &&
            activeTrip != null &&
            completedItems.isEmpty) {
          return widget.bottomSpacing > 0
              ? SizedBox(height: widget.bottomSpacing)
              : const SizedBox.shrink();
        }

        _jumpToCarouselStartIfNeeded(completedItems.length);

        final safePageIdx = completedItems.isEmpty
            ? 0
            : _completedPageIdx.clamp(0, completedItems.length - 1);
        final hPad = widget.horizontalPadding;
        final sidePadding = EdgeInsets.symmetric(horizontal: hPad);

        final sectionContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: sidePadding,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Trips',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  if (_hasActiveSession && widget.onSeeAll != null)
                    InkWell(
                      onTap: widget.onSeeAll,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Text(
                          'See All',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (!_hasActiveSession)
              Padding(
                padding: sidePadding,
                child: _GuestEmptyStateCard(onLoginTap: widget.onLoginTap),
              )
            else if (_isLoading)
              FuntaMyTripsSkeleton(horizontalPadding: hPad)
            else if (_errorMessage != null)
              Padding(
                padding: sidePadding,
                child: _TripErrorCard(
                  message: _errorMessage!,
                  onRetry: _loadTrips,
                ),
              )
            else if (completedItems.isNotEmpty) ...[
              if (completedItems.length == 1)
                Padding(
                  padding: sidePadding,
                  child: SizedBox(
                    height: 192,
                    width: double.infinity,
                    child: _CompletedTripCarouselCard(
                      item: completedItems.first,
                      onRecap: () => _openCompletedRecap(completedItems.first),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxWidth = constraints.maxWidth.isFinite
                        ? constraints.maxWidth
                        : MediaQuery.of(context).size.width;
                    final cardWidth = (maxWidth - hPad - _cardGap - _rightPeek)
                        .clamp(220.0, 440.0);
                    final step = cardWidth + _cardGap;

                    return Column(
                      children: [
                        SizedBox(
                          height: 192 + 16,
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification.depth != 0) return false;
                              final metrics = notification.metrics;
                              final atEnd = metrics.maxScrollExtent > 0 &&
                                  metrics.pixels >= metrics.maxScrollExtent - 8;
                              final nextIdx = atEnd
                                  ? completedItems.length - 1
                                  : (metrics.pixels / step)
                                      .round()
                                      .clamp(0, completedItems.length - 1);
                              if (nextIdx != _completedPageIdx && mounted) {
                                setState(() => _completedPageIdx = nextIdx);
                              }
                              return false;
                            },
                            child: ListView.separated(
                              controller: _carouselScrollCtrl,
                              scrollDirection: Axis.horizontal,
                              physics: _SnapCardScrollPhysics(
                                itemExtent: step,
                                parent: const BouncingScrollPhysics(),
                              ),
                              padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 14),
                              itemCount: completedItems.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: _cardGap),
                              itemBuilder: (context, index) {
                                final item = completedItems[index];
                                return SizedBox(
                                  width: cardWidth,
                                  height: 192,
                                  child: _CompletedTripCarouselCard(
                                    item: item,
                                    onRecap: () => _openCompletedRecap(item),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 0; i < completedItems.length; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  if (!_carouselScrollCtrl.hasClients) return;
                                  final max = _carouselScrollCtrl
                                      .position.maxScrollExtent;
                                  final target = i == completedItems.length - 1
                                      ? max
                                      : (i * step).clamp(0.0, max);
                                  _carouselScrollCtrl.animateTo(
                                    target,
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutCubic,
                                  );
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: i == safePageIdx ? 22 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: i == safePageIdx
                                          ? FuntaColors.primary
                                          : FuntaColors.outlineVariant
                                              .withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    );
                  },
                ),
            ] else if (_trips.isNotEmpty)
              SizedBox(
                height: 212,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 12),
                  itemCount: _trips.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final trip = _trips[index];
                    return Align(
                      alignment: Alignment.topCenter,
                      child: _ApiTripCard(
                        trip: trip,
                        onViewItinerary: () => widget.onViewItinerary(trip),
                      ),
                    );
                  },
                ),
              )
            else
              Padding(
                padding: sidePadding,
                child: _EmptyUserTripsCard(onCreateTrip: widget.onCreateTrip),
              ),
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.topSpacing > 0) SizedBox(height: widget.topSpacing),
            if (widget.showTopDivider)
              Padding(
                padding: sidePadding,
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                ),
              ),
            Container(
              width: double.infinity,
              padding: widget.showTopDivider
                  ? const EdgeInsets.only(top: 14)
                  : EdgeInsets.zero,
              child: sectionContent,
            ),
            if (widget.bottomSpacing > 0)
              SizedBox(height: widget.bottomSpacing),
          ],
        );
      },
    );
  }
}

class _SnapCardScrollPhysics extends ScrollPhysics {
  final double itemExtent;

  const _SnapCardScrollPhysics({
    required this.itemExtent,
    super.parent,
  });

  @override
  _SnapCardScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _SnapCardScrollPhysics(
      itemExtent: itemExtent,
      parent: buildParent(ancestor),
    );
  }

  double _getTargetPixels(
    ScrollMetrics position,
    Tolerance tolerance,
    double velocity,
  ) {
    if (itemExtent <= 0) return position.pixels;
    double page = position.pixels / itemExtent;
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * itemExtent)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance tolerance = toleranceFor(position);
    final double target = _getTargetPixels(position, tolerance, velocity);
    if (target != position.pixels) {
      return ScrollSpringSimulation(
        spring,
        position.pixels,
        target,
        velocity,
        tolerance: tolerance,
      );
    }
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}

class _CompletedTripCarouselCard extends StatelessWidget {
  final _CompletedCardItem item;
  final VoidCallback onRecap;

  const _CompletedTripCarouselCard({
    required this.item,
    required this.onRecap,
  });

  @override
  Widget build(BuildContext context) {
    final badgeLabel = [
      if (item.dateLabel.trim().isNotEmpty) item.dateLabel.trim(),
      if (item.durationShort.trim().isNotEmpty) item.durationShort.trim(),
    ].join(' · ');

    return Semantics(
      button: true,
      label: '${item.title}, Completed, $badgeLabel, ${item.metaSubtitle}',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: FuntaColors.onSurface.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.onSurface.withValues(alpha: 0.06),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FuntaSmartImage(
                item.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        FuntaColors.onPrimaryFixedVariant,
                        FuntaColors.primary,
                      ],
                    ),
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x1F000000),
                      Color(0x40000000),
                      Color(0xD9000000),
                    ],
                    stops: [0.0, 0.42, 1.0],
                  ),
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onRecap,
                    splashColor: Colors.white.withValues(alpha: 0.14),
                    highlightColor: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.tertiaryFixed,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 13.5,
                              color: FuntaColors.onTertiaryFixed,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Completed',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onTertiaryFixed,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (badgeLabel.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: FuntaColors.surfaceContainerLowest
                                  .withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              badgeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                                color: FuntaColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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
                      child: IgnorePointer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                height: 1.25,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.metaSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: FuntaColors.onPrimary
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FuntaPillButton(
                      label: 'Recap',
                      backgroundColor: FuntaColors.primaryContainer,
                      textColor: FuntaColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      fontSize: 12,
                      onTap: onRecap,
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
}

class _GuestEmptyStateCard extends StatelessWidget {
  final VoidCallback onLoginTap;

  const _GuestEmptyStateCard({required this.onLoginTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 192),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FuntaColors.surfaceContainer),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.route_rounded,
                      size: 13,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Guest Mode',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'No trips planned yet',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sign in to save your itineraries or start planning your first adventure.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.38,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Save & sync your trips',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant.withValues(alpha: 0.8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FuntaPillButton(
                label: 'Sign In / Register',
                backgroundColor: FuntaColors.primaryFixed,
                textColor: FuntaColors.onPrimaryFixedVariant,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                fontSize: 11,
                onTap: onLoginTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyUserTripsCard extends StatelessWidget {
  final VoidCallback onCreateTrip;

  const _EmptyUserTripsCard({required this.onCreateTrip});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 192),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FuntaColors.surfaceContainer),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.route_rounded,
                      size: 13,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Ready to Plan',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'No trips planned yet',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Start planning your first smart route and save your itineraries here.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.38,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Smart routes in seconds',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant.withValues(alpha: 0.8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FuntaPillButton(
                label: '+ Create First Trip',
                backgroundColor: FuntaColors.primaryContainer,
                textColor: FuntaColors.onPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                fontSize: 11,
                onTap: onCreateTrip,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TripErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _TripErrorCard({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FuntaColors.surfaceContainer),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'Try Again',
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

class _ApiTripCard extends StatelessWidget {
  final TripModel trip;
  final VoidCallback onViewItinerary;

  const _ApiTripCard({
    required this.trip,
    required this.onViewItinerary,
  });

  String _coverAssetForCity(String city) {
    final lower = city.toLowerCase();
    if (lower.contains('denpasar')) {
      return 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg';
    }
    if (lower.contains('surabaya')) {
      return 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg';
    }
    if (lower.contains('bandung')) {
      return 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg';
    }
    if (lower.contains('yogyakarta')) {
      return 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg';
    }
    return 'assets/images/dest_monas_jakarta_1797582601392.jpg';
  }

  Color _statusColor(String status) {
    final lower = status.toLowerCase();
    if (lower == 'optimized') return FuntaColors.primaryContainer;
    if (lower == 'upcoming') return const Color(0xFF0F766E);
    return FuntaColors.onSurfaceVariant;
  }

  @override
  Widget build(BuildContext context) {
    final statusAccent = _statusColor(trip.status);

    return Container(
      width: 268,
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FuntaColors.surfaceContainer),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onViewItinerary,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 128,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FuntaSmartImage(
                      _coverAssetForCity(trip.city),
                      fit: BoxFit.cover,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x00000000),
                            Color(0x33000000),
                            Color(0xCC000000),
                          ],
                          stops: [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainerLowest
                              .withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.route_rounded,
                              size: 12,
                              color: statusAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              trip.status,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: statusAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            trip.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 13,
                                color: FuntaColors.onPrimary
                                    .withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  '${trip.city} · ${trip.dateRange}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: FuntaColors.onPrimary
                                        .withValues(alpha: 0.88),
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
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${trip.destinationCount} Stops · ${trip.totalDistanceKm.toStringAsFixed(1)} km',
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
                    FuntaPillButton(
                      label: 'View Itinerary',
                      backgroundColor:
                          FuntaColors.primaryFixed.withValues(alpha: 0.72),
                      textColor: FuntaColors.primary,
                      onTap: onViewItinerary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      fontSize: 11,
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
}
