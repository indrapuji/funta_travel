import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_buttons.dart';
import '../widgets/funta_skeleton.dart';

class MyTripsSection extends StatefulWidget {
  final bool isGuest;
  final String? authToken;
  final AuthTripRepository? repository;
  final VoidCallback onLoginTap;
  final VoidCallback onCreateTrip;
  final ValueChanged<TripModel> onViewItinerary;
  final VoidCallback? onSeeAll;

  const MyTripsSection({
    super.key,
    required this.isGuest,
    this.authToken,
    this.repository,
    required this.onLoginTap,
    required this.onCreateTrip,
    required this.onViewItinerary,
    this.onSeeAll,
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
        widget.authToken != oldWidget.authToken) {
      if (_hasActiveSession) {
        _loadTrips();
      } else {
        setState(() {
          _trips = const [];
          _isLoading = false;
          _errorMessage = null;
        });
      }
    }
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

  @override
  Widget build(BuildContext context) {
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
            if (_hasActiveSession && widget.onSeeAll != null)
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
        ),
        const SizedBox(height: 12),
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
            height: 256,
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
        color: const Color(0xFFF6F4FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFEAE6FF),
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
        color: const Color(0xFFF6F4FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFEAE6FF),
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
      width: 274,
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEECFA)),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.05),
            blurRadius: 16,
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
              Image.asset(
                _coverAssetForCity(trip.city),
                width: double.infinity,
                height: 118,
                fit: BoxFit.cover,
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
                    color: const Color(0xFFEFECFF).withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 3,
                        backgroundColor: statusAccent,
                      ),
                      const SizedBox(width: 5),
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
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13.5,
                      color: FuntaColors.outline,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        '${trip.city} · ${trip.dateRange}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Container(
                  padding: const EdgeInsets.only(top: 9),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFFF1EFFA)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${trip.destinationCount} Stops · ${trip.totalDistanceKm.toStringAsFixed(1)} km',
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
                      FuntaPillButton(
                        label: 'View Itinerary',
                        onTap: onViewItinerary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        fontSize: 11.5,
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
}
