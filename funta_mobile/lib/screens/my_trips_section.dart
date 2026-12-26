import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_buttons.dart';
import '../widgets/funta_skeleton.dart';
import 'active_multi_day_trip_screen.dart';
import 'active_single_day_trip_screen.dart';
import 'add_trip_screen.dart';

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
  });

  @override
  State<MyTripsSection> createState() => _MyTripsSectionState();
}

class _MyTripsSectionState extends State<MyTripsSection> {
  List<TripModel> _trips = const [];
  bool _isLoading = false;
  String? _errorMessage;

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
        });
        widget.onHasTripsChanged?.call(false);
      }
    }
  }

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
      widget.onHasTripsChanged?.call(fetched.isNotEmpty);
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ActiveTripProgressService.instance,
      builder: (context, _) {
        final activeTrip =
            ActiveTripProgressService.instance.latestInProgressTrip;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Trips',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onSurface,
                  ),
                ),
                if (_hasActiveSession)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: _handleAddTrip,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                size: 14,
                                color: FuntaColors.primaryContainer,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Add',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.primaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (widget.onSeeAll != null) ...[
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: widget.onSeeAll,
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
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (activeTrip != null) ...[
              _ContinueActiveTripBanner(
                activeTrip: activeTrip,
                onContinue: () => _resumeActiveTrip(activeTrip),
              ),
              const SizedBox(height: 14),
            ],
            if (!_hasActiveSession)
              _GuestEmptyStateCard(onLoginTap: widget.onLoginTap)
            else if (_isLoading)
              const FuntaMyTripsSkeleton()
            else if (_errorMessage != null)
              _TripErrorCard(
                message: _errorMessage!,
                onRetry: _loadTrips,
              )
            else if (_trips.isEmpty)
              _EmptyUserTripsCard(onCreateTrip: widget.onCreateTrip)
            else
              SizedBox(
                height: 198,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: _trips.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final trip = _trips[index];
                    return _ApiTripCard(
                      trip: trip,
                      onViewItinerary: () => widget.onViewItinerary(trip),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ContinueActiveTripBanner extends StatelessWidget {
  final ActiveInProgressTrip activeTrip;
  final VoidCallback onContinue;

  const _ContinueActiveTripBanner({
    required this.activeTrip,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.primary.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onContinue,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(14),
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
                            Icons.play_circle_rounded,
                            size: 13.5,
                            color: FuntaColors.primary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'In Progress · Auto-saved',
                            style: TextStyle(
                              fontSize: 11.5,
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
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        activeTrip.typeLabel,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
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
                              fontSize: 16,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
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
                              color:
                                  FuntaColors.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${activeTrip.progressPct}%',
                      style: const TextStyle(
                        fontSize: 16,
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
                    value: activeTrip.progressRatio,
                    minHeight: 6,
                    backgroundColor: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      FuntaColors.surfaceContainerLowest,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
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
                          color: FuntaColors.onPrimary.withValues(alpha: 0.82),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: FuntaColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(999),
                      elevation: 1,
                      child: InkWell(
                        onTap: onContinue,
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
                                size: 15,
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: FuntaColors.primaryFixed,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.route_rounded,
              size: 22,
              color: FuntaColors.primaryContainer,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No trips planned yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          const SizedBox(
            width: 260,
            child: Text(
              'Sign in to save your itineraries or start planning your first adventure right away.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FuntaPillButton(
            label: 'Sign In / Register',
            backgroundColor: const Color(0xFFEAE6FF),
            textColor: FuntaColors.primaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            onTap: onLoginTap,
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: FuntaColors.primaryFixed,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.route_rounded,
              size: 22,
              color: FuntaColors.primaryContainer,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No trips planned yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          const SizedBox(
            width: 260,
            child: Text(
              'Start planning your first smart route and save your itineraries here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FuntaPillButton(
            label: '+ Create First Trip',
            backgroundColor: FuntaColors.primaryContainer,
            textColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            onTap: onCreateTrip,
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
        color: const Color(0xFFF8F7FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEBE8FF)),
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
      clipBehavior: Clip.antiAlias,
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
                Image.asset(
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
                            color: FuntaColors.onPrimary.withValues(alpha: 0.9),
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
    );
  }
}
