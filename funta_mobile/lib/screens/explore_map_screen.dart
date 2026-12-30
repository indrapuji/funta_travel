import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/destinations_data.dart';
import '../services/location_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/explore_filter_sheet.dart';
import '../widgets/home_bottom_nav.dart';
import '../widgets/funta_smart_image.dart';
import '../widgets/location_picker_pill.dart';

const Map<String, LatLng> _cityCenters = {
  'Jakarta': LatLng(-6.1944, 106.8229),
  'Yogyakarta': LatLng(-7.7956, 110.3695),
  'Bandung': LatLng(-6.9175, 107.6191),
  'Surabaya': LatLng(-7.2575, 112.7521),
  'Denpasar': LatLng(-8.6500, 115.2167),
};

const Map<String, double> _cityDefaultZooms = {
  'Jakarta': 12.0,
  'Yogyakarta': 11.0,
  'Bandung': 12.0,
  'Surabaya': 12.0,
  'Denpasar': 12.0,
};

const Map<String, String> _shortLabels = {
  // Legacy IDs
  'dest_001': 'Monas',
  'dest_002': 'Kota Tua',
  'dest_003': 'Ancol',
  'dest_004': 'Taman Mini',
  'dest_005': 'Istiqlal',
  'dest_006': 'GWK Park',
  'dest_007': 'Seminyak',
  'dest_008': 'Uluwatu',
  'dest_009': 'Tegalalang',
  'dest_010': 'Tanah Lot',
  'dest_011': 'Taman Sari',
  'dest_012': 'Malioboro',
  'dest_013': 'Borobudur',
  'dest_014': 'Prambanan',
  'dest_015': 'Parangtritis',

  // Jakarta (26)
  'dest_jkt_01': 'Monas',
  'dest_jkt_02': 'Kota Tua',
  'dest_jkt_03': 'Pantai Ancol',
  'dest_jkt_04': 'TMII',
  'dest_jkt_05': 'Istiqlal',
  'dest_jkt_06': 'Dufan',
  'dest_jkt_07': 'Grand Indo',
  'dest_jkt_08': 'Ragunan',
  'dest_jkt_09': 'Jl. Sabang',
  'dest_jkt_10': 'PIK 2',
  'dest_jkt_11': 'Museum Macan',
  'dest_jkt_12': 'Mus. Nasional',
  'dest_jkt_13': 'Katedral',
  'dest_jkt_14': 'TIM Menteng',
  'dest_jkt_15': 'Hutan Kota',
  'dest_jkt_16': 'Tebet Eco',
  'dest_jkt_17': 'Setu Babakan',
  'dest_jkt_18': 'Blok M',
  'dest_jkt_19': 'Plaza Senayan',
  'dest_jkt_20': 'Kep. Seribu',
  'dest_jkt_21': 'Fatahillah',
  'dest_jkt_22': 'Mus. BI',
  'dest_jkt_23': 'SCBD ASHTA',
  'dest_jkt_24': 'Cove PIK',
  'dest_jkt_25': 'Suropati',
  'dest_jkt_26': 'Sea World',

  // Yogyakarta (10)
  'dest_ygj_01': 'Borobudur',
  'dest_ygj_02': 'Prambanan',
  'dest_ygj_03': 'Taman Sari',
  'dest_ygj_04': 'Malioboro',
  'dest_ygj_05': 'Parangtritis',
  'dest_ygj_06': 'Beringharjo',
  'dest_ygj_07': 'Wijilan',
  'dest_ygj_08': 'Indrayanti',
  'dest_ygj_09': 'Pinus Mangunan',
  'dest_ygj_10': 'SKE Park',

  // Bandung (10)
  'dest_bdg_01': 'Kawah Putih',
  'dest_bdg_02': 'Trans Studio',
  'dest_bdg_03': 'Jalan Braga',
  'dest_bdg_04': 'Ciwalk',
  'dest_bdg_05': 'Tangkuban',
  'dest_bdg_06': 'Gedung Sate',
  'dest_bdg_07': 'Farmhouse',
  'dest_bdg_08': 'Sudirman St',
  'dest_bdg_09': 'PVJ Mall',
  'dest_bdg_10': 'Tebing Keraton',

  // Surabaya (10)
  'dest_sby_01': 'Tugu Pahlawan',
  'dest_sby_02': 'Sampoerna',
  'dest_sby_03': 'North Quay',
  'dest_sby_04': 'KBS Zoo',
  'dest_sby_05': 'Mangrove',
  'dest_sby_06': 'Tunjungan Plaza',
  'dest_sby_07': 'Jl. Tunjungan',
  'dest_sby_08': 'Monkasel',
  'dest_sby_09': 'Kenjeran',
  'dest_sby_10': 'G-Walk',

  // Denpasar (10)
  'dest_dps_01': 'Bajra Sandhi',
  'dest_dps_02': 'Pantai Sanur',
  'dest_dps_03': 'Pasar Badung',
  'dest_dps_04': 'Museum Bali',
  'dest_dps_05': 'Kertalangu',
  'dest_dps_06': 'Jagatnatha',
  'dest_dps_07': 'Pasar Sindhu',
  'dest_dps_08': 'Level 21',
  'dest_dps_09': 'Lumintang',
  'dest_dps_10': 'Mertasari',
};

class ExploreMapScreen extends StatefulWidget {
  final String selectedLocation;
  final String selectedCategory;
  final String searchQuery;
  final TextEditingController searchController;
  final List<FuntaDestinationItem> destinations;
  final List<String> locations;
  final List<String> categories;
  final Set<String> addedTripIds;
  final ValueChanged<String> onSelectLocation;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onCycleSortMode;
  final VoidCallback onResetFilters;
  final ValueChanged<FuntaDestinationItem> onToggleAddToTrip;
  final ValueChanged<FuntaDestinationItem> onSelectDestination;
  final VoidCallback onSwitchToList;
  final VoidCallback onBackHome;
  final VoidCallback? onOpenMyTrips;
  final VoidCallback? onOpenProfile;
  final ValueChanged<String> onShowToast;
  final LatLng? userLocation;
  final bool isLocating;
  final VoidCallback? onUseCurrentLocation;
  final ValueChanged<FuntaUserLocation>? onUserLocationUpdated;
  final FuntaTransportMode? transportMode;
  final ValueChanged<FuntaTransportMode?>? onSelectTransportMode;
  final int activeFilterCount;
  final bool showBottomNav;
  final String? initialSelectedId;
  final bool centerOnSelected;
  final VoidCallback? onBack;

  const ExploreMapScreen({
    super.key,
    required this.selectedLocation,
    required this.selectedCategory,
    required this.searchQuery,
    required this.searchController,
    required this.destinations,
    this.locations = funtaDefaultLocations,
    this.categories = funtaDefaultCategories,
    required this.addedTripIds,
    required this.onSelectLocation,
    required this.onSelectCategory,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCycleSortMode,
    required this.onResetFilters,
    required this.onToggleAddToTrip,
    required this.onSelectDestination,
    required this.onSwitchToList,
    required this.onBackHome,
    this.onOpenMyTrips,
    this.onOpenProfile,
    required this.onShowToast,
    this.userLocation,
    this.isLocating = false,
    this.onUseCurrentLocation,
    this.onUserLocationUpdated,
    this.transportMode,
    this.onSelectTransportMode,
    this.activeFilterCount = 0,
    this.showBottomNav = true,
    this.initialSelectedId,
    this.centerOnSelected = false,
    this.onBack,
  });

  @override
  State<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends State<ExploreMapScreen> {
  final MapController _mapController = MapController();
  bool _mapReady = false;
  bool _locatingOnMap = false;
  LatLng? _currentUserPosition;
  String? _selectedId;
  String _lastFitKey = '';
  bool _appliedCenterOnSelected = false;

  static const double _minZoom = 4.5;
  static const double _maxZoom = 19.0;

  String get _cityName => widget.selectedLocation.split(',').first.trim();

  LatLng _defaultCenterFor(String city) =>
      _cityCenters[city] ?? const LatLng(-6.1944, 106.8229);

  double _defaultZoomFor(String city) => _cityDefaultZooms[city] ?? 12.0;

  String _fitKeyFor(ExploreMapScreen w) =>
      '${w.selectedLocation}|${w.destinations.map((d) => d.id).join(',')}';

  LatLng _coordsFor(FuntaDestinationItem dest, int index) {
    final lat = dest.latitude;
    final lng = dest.longitude;
    if (lat != null && lng != null && (lat != 0.0 || lng != 0.0)) {
      return LatLng(lat, lng);
    }
    final fallback = _defaultCenterFor(_cityName);
    final offsetLat = ((index % 5) - 2) * 0.012;
    final offsetLng = ((index ~/ 5) - 1) * 0.014;
    return LatLng(
        fallback.latitude + offsetLat, fallback.longitude + offsetLng);
  }

  String _shortLabelFor(FuntaDestinationItem dest) {
    final preset = _shortLabels[dest.id];
    if (preset != null) return preset;
    if (dest.title.length > 16) {
      return '${dest.title.substring(0, 15).trim()}…';
    }
    return dest.title;
  }

  @override
  void initState() {
    super.initState();
    final initialId = widget.initialSelectedId;
    if (initialId != null &&
        widget.destinations.any((d) => d.id == initialId)) {
      _selectedId = initialId;
    } else {
      _selectedId =
          widget.destinations.isNotEmpty ? widget.destinations.first.id : null;
    }
    _lastFitKey = _fitKeyFor(widget);
    _currentUserPosition = widget.userLocation ??
        (FuntaLocationService.instance.lastLocation != null
            ? LatLng(
                FuntaLocationService.instance.lastLocation!.latitude,
                FuntaLocationService.instance.lastLocation!.longitude,
              )
            : null);
  }

  @override
  void didUpdateWidget(covariant ExploreMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userLocation != null &&
        widget.userLocation != oldWidget.userLocation) {
      _currentUserPosition = widget.userLocation;
    }
    final initialId = widget.initialSelectedId;
    if (widget.destinations.isEmpty) {
      _selectedId = null;
    } else if (!_appliedCenterOnSelected &&
        initialId != null &&
        widget.destinations.any((d) => d.id == initialId)) {
      _selectedId = initialId;
    } else if (_selectedId == null ||
        !widget.destinations.any((d) => d.id == _selectedId)) {
      _selectedId = widget.destinations.first.id;
    }

    final nextFitKey = _fitKeyFor(widget);
    if (nextFitKey != _lastFitKey) {
      _lastFitKey = nextFitKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitVisibleDestinations();
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _fitVisibleDestinations() {
    if (!_mapReady) return;
    try {
      if (widget.destinations.isEmpty) {
        _mapController.move(
          _defaultCenterFor(_cityName),
          _defaultZoomFor(_cityName),
        );
        return;
      }

      if (widget.destinations.length == 1) {
        _appliedCenterOnSelected = true;
        _mapController.move(_coordsFor(widget.destinations.first, 0), 14.5);
        return;
      }

      if (widget.centerOnSelected && !_appliedCenterOnSelected) {
        final targetId = widget.initialSelectedId ?? _selectedId;
        final focusedIdx =
            widget.destinations.indexWhere((d) => d.id == targetId);
        if (focusedIdx >= 0) {
          _appliedCenterOnSelected = true;
          final coords =
              _coordsFor(widget.destinations[focusedIdx], focusedIdx);
          _mapController.move(coords, 14.0);
          return;
        }
      }

      final points = List<LatLng>.generate(
        widget.destinations.length,
        (idx) => _coordsFor(widget.destinations[idx], idx),
      );
      final bounds = LatLngBounds.fromPoints(points);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(36, 214, 36, 134),
          maxZoom: 14.0,
        ),
      );
    } catch (_) {
      // Map controller may not yet be laid out.
    }
  }

  void _moveToDestination(FuntaDestinationItem dest, LatLng coords) {
    setState(() => _selectedId = dest.id);
    if (!_mapReady) return;
    try {
      final currentZoom = _mapController.camera.zoom;
      final targetZoom = currentZoom < 12.5 ? 12.5 : currentZoom;
      _mapController.move(coords, targetZoom);
    } catch (_) {
      // Safe guard if map camera isn't ready.
    }
  }

  Future<void> _navigateToDestination(FuntaDestinationItem dest) async {
    final idx = widget.destinations.indexWhere((d) => d.id == dest.id);
    final coords = _coordsFor(dest, idx >= 0 ? idx : 0);
    final hasRealCoords = dest.latitude != null &&
        dest.longitude != null &&
        (dest.latitude != 0.0 || dest.longitude != 0.0);

    final queryParams = <String, String>{
      'api': '1',
      'destination': hasRealCoords
          ? '${coords.latitude},${coords.longitude}'
          : '${dest.title}, ${dest.location}',
    };

    if (_currentUserPosition != null) {
      queryParams['origin'] =
          '${_currentUserPosition!.latitude},${_currentUserPosition!.longitude}';
    }

    switch (widget.transportMode) {
      case FuntaTransportMode.driving:
        queryParams['travelmode'] = 'driving';
        break;
      case FuntaTransportMode.transit:
        queryParams['travelmode'] = 'transit';
        break;
      case FuntaTransportMode.cycling:
        queryParams['travelmode'] = 'bicycling';
        break;
      case FuntaTransportMode.walking:
        queryParams['travelmode'] = 'walking';
        break;
      case null:
        break;
    }

    final uri = Uri.https('www.google.com', '/maps/dir/', queryParams);

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      if (!launched) {
        widget.onShowToast('Could not open Google Maps.');
      }
    } catch (_) {
      if (!mounted) return;
      widget.onShowToast('Could not open Google Maps.');
    }
  }

  Future<void> _locateMeOnMap() async {
    if (_locatingOnMap) return;
    setState(() => _locatingOnMap = true);

    final result = await FuntaLocationService.instance.getCurrentLocation();
    if (!mounted) return;

    setState(() => _locatingOnMap = false);

    if (!result.isSuccess || result.location == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(result.message),
            action: result.canOpenSettings
                ? SnackBarAction(
                    label: 'Settings',
                    textColor: FuntaColors.primaryFixed,
                    onPressed: () {
                      if (result.status ==
                          FuntaLocationStatus.serviceDisabled) {
                        FuntaLocationService.instance.openLocationSettings();
                      } else {
                        FuntaLocationService.instance.openAppSettings();
                      }
                    },
                  )
                : null,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      return;
    }

    final resolved = result.location!;
    final coords = LatLng(resolved.latitude, resolved.longitude);
    setState(() => _currentUserPosition = coords);
    widget.onUserLocationUpdated?.call(resolved);

    if (_mapReady) {
      try {
        _mapController.move(coords, 15.0);
      } catch (_) {}
    }
    widget.onShowToast('Centered on your current location');
  }

  FuntaDestinationItem? get _activeDestination {
    if (widget.destinations.isEmpty) return null;
    for (final dest in widget.destinations) {
      if (dest.id == _selectedId) return dest;
    }
    return widget.destinations.first;
  }

  IconData _categoryIcon(List<String> categories) {
    final primary = categories.isNotEmpty ? categories.first : 'Culture';
    switch (primary) {
      case 'Entertainment':
        return Icons.attractions_rounded;
      case 'Family':
        return Icons.family_restroom_rounded;
      case 'Wellness':
        return Icons.spa_rounded;
      case 'Nightlife':
        return Icons.nightlife_rounded;
      case 'Food':
        return Icons.restaurant_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Nature':
        return Icons.park_rounded;
      default:
        return Icons.account_balance_rounded;
    }
  }

  List<Color> _categoryGradient(List<String> categories) {
    final primary = categories.isNotEmpty ? categories.first : 'Culture';
    switch (primary) {
      case 'Entertainment':
        return const [Color(0xFFFEEFF5), Color(0xFFFCDCE9)];
      case 'Family':
        return const [Color(0xFFE5F4FF), Color(0xFFD9E4FF)];
      case 'Wellness':
        return const [Color(0xFFE6FAF5), Color(0xFFD2F2EA)];
      case 'Nightlife':
        return const [Color(0xFFEDE9FE), Color(0xFFDDD6FE)];
      case 'Food':
        return const [Color(0xFFFFF4E5), Color(0xFFFFE5CC)];
      case 'Shopping':
        return const [Color(0xFFEDF2FF), Color(0xFFDDE6FF)];
      case 'Nature':
        return const [Color(0xFFEAF6F0), Color(0xFFD8F3E3)];
      default:
        return const [Color(0xFFF2EFFF), Color(0xFFE6E0FF)];
    }
  }

  List<Marker> _buildMarkers(FuntaDestinationItem? activeDestination) {
    final entries =
        <({FuntaDestinationItem dest, LatLng coords, bool isSelected})>[];
    for (var idx = 0; idx < widget.destinations.length; idx++) {
      final dest = widget.destinations[idx];
      final coords = _coordsFor(dest, idx);
      final isSelected = activeDestination?.id == dest.id;
      entries.add((dest: dest, coords: coords, isSelected: isSelected));
    }

    // Paint selected marker last so it stays above neighboring pins.
    entries.sort(
        (a, b) => a.isSelected == b.isSelected ? 0 : (a.isSelected ? 1 : -1));

    return entries.map((entry) {
      final dest = entry.dest;
      final isSelected = entry.isSelected;
      final icon = _categoryIcon(dest.categories);
      final label = _shortLabelFor(dest);

      return Marker(
        point: entry.coords,
        width: isSelected ? 196 : 148,
        height: isSelected ? 54 : 38,
        alignment: Alignment.topCenter,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () => _moveToDestination(dest, entry.coords),
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                if (isSelected)
                  Positioned(
                    bottom: 0,
                    child: Transform.rotate(
                      angle: 0.785398,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: const Color(0xFF5B50F6),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  )
                else
                  const Positioned(
                    bottom: 0,
                    child: CustomPaint(
                      size: Size(10, 6),
                      painter: _PinArrowPainter(
                        color: Color(0xFF655CF8),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(bottom: isSelected ? 5 : 5),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? 16 : 10,
                      vertical: isSelected ? 9 : 5,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF5B50F6)
                          : const Color(0xFF655CF8),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.45),
                        width: isSelected ? 2.5 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? const Color(0xFF5B50F6).withValues(alpha: 0.45)
                              : FuntaColors.onSurface.withValues(alpha: 0.22),
                          blurRadius: isSelected ? 18 : 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: isSelected ? 17 : 12.5,
                          color: Colors.white,
                        ),
                        SizedBox(width: isSelected ? 6.5 : 4),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isSelected ? 13.5 : 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.0,
                            ),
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
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cityName = _cityName;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final topInset = MediaQuery.of(context).padding.top;
    final activeDestination = _activeDestination;
    LatLng initialCenter;
    if (widget.destinations.isNotEmpty) {
      final targetId = widget.initialSelectedId ?? _selectedId;
      final focusedIdx = targetId != null
          ? widget.destinations.indexWhere((d) => d.id == targetId)
          : -1;
      final useIdx = focusedIdx >= 0 ? focusedIdx : 0;
      initialCenter = _coordsFor(widget.destinations[useIdx], useIdx);
    } else {
      initialCenter = _defaultCenterFor(cityName);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFEEF3F7),
      body: Stack(
        children: [
          // Full-bleed Real Interactive OpenStreetMap Layer
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 68 + bottomInset,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: _defaultZoomFor(cityName),
                    minZoom: _minZoom,
                    maxZoom: _maxZoom,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    onMapReady: () {
                      _mapReady = true;
                      _fitVisibleDestinations();
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'id.funta.app',
                      maxZoom: 19,
                    ),
                    MarkerLayer(
                      markers: _buildMarkers(activeDestination),
                    ),
                    if (_currentUserPosition != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _currentUserPosition!,
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            child: const _CurrentUserLocationDot(),
                          ),
                        ],
                      ),
                  ],
                ),
                // Compact OpenStreetMap Attribution
                Positioned(
                  left: 6,
                  bottom: 2,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '© OpenStreetMap',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Floating Top Controls (Header + Search + Categories)
          Positioned(
            top: topInset + 10,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      if (widget.onBack != null)
                        Material(
                          color: Colors.white.withValues(alpha: 0.96),
                          shape: const CircleBorder(),
                          elevation: 3,
                          shadowColor:
                              FuntaColors.onSurface.withValues(alpha: 0.14),
                          child: InkWell(
                            onTap: widget.onBack,
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ),
                        )
                      else
                        const Text(
                          'Explore',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: FuntaColors.onSurface,
                            shadows: [
                              Shadow(
                                color: Colors.white,
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Center(
                          child: FuntaLocationPickerPill(
                            elevated: true,
                            selectedLocation: widget.selectedLocation,
                            locations: widget.locations,
                            isLocating: widget.isLocating || _locatingOnMap,
                            onUseCurrentLocation: widget.onUseCurrentLocation,
                            onSelectLocation: widget.onSelectLocation,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.white.withValues(alpha: 0.96),
                        shape: const CircleBorder(),
                        elevation: 3,
                        shadowColor:
                            FuntaColors.onSurface.withValues(alpha: 0.14),
                        child: InkWell(
                          onTap: widget.onSwitchToList,
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.format_list_bulleted_rounded,
                              size: 21,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: FuntaColors.onSurface.withValues(alpha: 0.09),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: widget.searchController,
                      onChanged: widget.onSearchChanged,
                      style: const TextStyle(
                          fontSize: 13.5, color: FuntaColors.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Search places in $cityName...',
                        hintStyle: const TextStyle(
                          fontSize: 13.5,
                          color: FuntaColors.outline,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: FuntaColors.outline,
                          size: 21,
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.searchQuery.isNotEmpty)
                                IconButton(
                                  onPressed: widget.onClearSearch,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: FuntaColors.outline,
                                  ),
                                ),
                              Material(
                                color: widget.activeFilterCount > 0
                                    ? FuntaColors.primaryContainer
                                    : const Color(0xFFF5F3FF),
                                borderRadius: BorderRadius.circular(11),
                                child: InkWell(
                                  onTap: widget.onCycleSortMode,
                                  borderRadius: BorderRadius.circular(11),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: widget.activeFilterCount > 0
                                            ? FuntaColors.primaryContainer
                                            : const Color(0xFFEBE8FF),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.tune_rounded,
                                      size: 19,
                                      color: widget.activeFilterCount > 0
                                          ? Colors.white
                                          : FuntaColors.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.96),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: FuntaColors.primaryContainer
                                .withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: widget.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = widget.categories[index];
                      final active = widget.selectedCategory == cat;
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: active
                                  ? FuntaColors.primaryContainer
                                      .withValues(alpha: 0.28)
                                  : FuntaColors.onSurface
                                      .withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: active
                              ? FuntaColors.primaryContainer
                              : Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => widget.onSelectCategory(cat),
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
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
                const SizedBox(height: 8),
                // Unified Transport Segmented Control + Google Maps Pill
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFEEECFA)
                                  .withValues(alpha: 0.8),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: FuntaColors.onSurface
                                    .withValues(alpha: 0.1),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _MapTransportSegment(
                                  label: 'Driving',
                                  icon: Icons.directions_car_rounded,
                                  active: widget.transportMode ==
                                      FuntaTransportMode.driving,
                                  onTap: () =>
                                      widget.onSelectTransportMode?.call(
                                    widget.transportMode ==
                                            FuntaTransportMode.driving
                                        ? null
                                        : FuntaTransportMode.driving,
                                  ),
                                ),
                                _MapTransportSegment(
                                  label: 'Transit',
                                  icon: Icons.directions_transit_rounded,
                                  active: widget.transportMode ==
                                      FuntaTransportMode.transit,
                                  onTap: () =>
                                      widget.onSelectTransportMode?.call(
                                    widget.transportMode ==
                                            FuntaTransportMode.transit
                                        ? null
                                        : FuntaTransportMode.transit,
                                  ),
                                ),
                                _MapTransportSegment(
                                  label: 'Cycling',
                                  icon: Icons.directions_bike_rounded,
                                  active: widget.transportMode ==
                                      FuntaTransportMode.cycling,
                                  onTap: () =>
                                      widget.onSelectTransportMode?.call(
                                    widget.transportMode ==
                                            FuntaTransportMode.cycling
                                        ? null
                                        : FuntaTransportMode.cycling,
                                  ),
                                ),
                                _MapTransportSegment(
                                  label: 'Walking',
                                  icon: Icons.directions_walk_rounded,
                                  active: widget.transportMode ==
                                      FuntaTransportMode.walking,
                                  onTap: () =>
                                      widget.onSelectTransportMode?.call(
                                    widget.transportMode ==
                                            FuntaTransportMode.walking
                                        ? null
                                        : FuntaTransportMode.walking,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  FuntaColors.onSurface.withValues(alpha: 0.1),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: activeDestination != null
                                ? () =>
                                    _navigateToDestination(activeDestination)
                                : widget.onCycleSortMode,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 34,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 13),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFEEECFA)
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Google Maps',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurface,
                                ),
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

          // Single Floating GPS Recenter Button
          Positioned(
            right: 16,
            bottom: 174 + bottomInset,
            child: Material(
              color: Colors.white.withValues(alpha: 0.98),
              shape: const CircleBorder(),
              elevation: 4,
              shadowColor: FuntaColors.onSurface.withValues(alpha: 0.16),
              child: InkWell(
                onTap: _locatingOnMap ? null : _locateMeOnMap,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFEEECFA)),
                  ),
                  child: _locatingOnMap
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: FuntaColors.primaryContainer,
                          ),
                        )
                      : const Icon(
                          Icons.my_location_rounded,
                          size: 21,
                          color: FuntaColors.primaryContainer,
                        ),
                ),
              ),
            ),
          ),

          // Bottom Floating Preview Card
          Positioned(
            left: 16,
            right: 16,
            bottom: 86 + bottomInset,
            child: activeDestination != null
                ? _MapDestinationPreviewCard(
                    destination: activeDestination,
                    isAddedToTrip:
                        widget.addedTripIds.contains(activeDestination.id),
                    subtitleText: widget.transportMode != null
                        ? (funtaEstimateTravelTime(
                                  activeDestination.distance,
                                  widget.transportMode,
                                ) !=
                                null
                            ? '${activeDestination.location} · ${funtaEstimateTravelTime(activeDestination.distance, widget.transportMode)}'
                            : activeDestination.location)
                        : (activeDestination.distance.isNotEmpty
                            ? '${activeDestination.location} · ${activeDestination.distance}'
                            : activeDestination.location),
                    fallbackIcon: _categoryIcon(activeDestination.categories),
                    fallbackColors:
                        _categoryGradient(activeDestination.categories),
                    onToggleAddToTrip: () =>
                        widget.onToggleAddToTrip(activeDestination),
                    onTap: () => widget.onSelectDestination(activeDestination),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFEEECFA)),
                      boxShadow: [
                        BoxShadow(
                          color: FuntaColors.onSurface.withValues(alpha: 0.12),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'No places match in $cityName',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: widget.onResetFilters,
                          child: const Text(
                            'Reset Filters',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.primaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // Shared 5-tab Home Bottom Navigation
          if (widget.showBottomNav)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FuntaHomeBottomNav(
                bottomInset: bottomInset,
                activeTab: 'explore',
                onHome: widget.onBackHome,
                onExplore: widget.onSwitchToList,
                onPlan: () => widget.onShowToast(
                    'Trip planning flow is not included in this build.'),
                onMyTrips: () => widget.onOpenMyTrips?.call(),
                onProfile: () => widget.onOpenProfile?.call(),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapDestinationPreviewCard extends StatelessWidget {
  final FuntaDestinationItem destination;
  final bool isAddedToTrip;
  final String subtitleText;
  final IconData fallbackIcon;
  final List<Color> fallbackColors;
  final VoidCallback onToggleAddToTrip;
  final VoidCallback onTap;

  const _MapDestinationPreviewCard({
    required this.destination,
    required this.isAddedToTrip,
    required this.subtitleText,
    required this.fallbackIcon,
    required this.fallbackColors,
    required this.onToggleAddToTrip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryCategory = destination.categories.isNotEmpty
        ? destination.categories.first
        : 'Culture';

    return Material(
      color: Colors.white.withValues(alpha: 0.98),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFEEECFA)),
            boxShadow: [
              BoxShadow(
                color: FuntaColors.onSurface.withValues(alpha: 0.14),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: destination.imageAsset != null
                    ? FuntaSmartImage(
                        destination.imageAsset!,
                        width: 70,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 70,
                          height: 68,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: fallbackColors,
                            ),
                          ),
                          child: Icon(
                            fallbackIcon,
                            size: 26,
                            color: FuntaColors.primaryContainer,
                          ),
                        ),
                      )
                    : Container(
                        width: 70,
                        height: 68,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: fallbackColors,
                          ),
                        ),
                        child: Icon(
                          fallbackIcon,
                          size: 26,
                          color: FuntaColors.primaryContainer,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFECFF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            primaryCategory,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.primaryContainer,
                            ),
                          ),
                        ),
                        if (destination.rating != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            destination.rating!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: FuntaColors.onSurface,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      destination.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: onToggleAddToTrip,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  decoration: BoxDecoration(
                    color: isAddedToTrip
                        ? const Color(0xFFEFECFF)
                        : const Color(0xFF5B50F6),
                    borderRadius: BorderRadius.circular(999),
                    border: isAddedToTrip
                        ? Border.all(
                            color: FuntaColors.primaryContainer
                                .withValues(alpha: 0.35),
                          )
                        : null,
                    boxShadow: isAddedToTrip
                        ? null
                        : [
                            BoxShadow(
                              color: const Color(0xFF5B50F6)
                                  .withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAddedToTrip ? Icons.check_rounded : Icons.add_rounded,
                        size: 16,
                        color: isAddedToTrip
                            ? FuntaColors.primaryContainer
                            : Colors.white,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        isAddedToTrip ? 'Added' : 'Add',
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
      ),
    );
  }
}

class _MapTransportSegment extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _MapTransportSegment({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFFEFECFF) : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: active
                    ? FuntaColors.primaryContainer
                    : FuntaColors.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? FuntaColors.primaryContainer
                      : FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinArrowPainter extends CustomPainter {
  final Color color;

  const _PinArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PinArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _CurrentUserLocationDot extends StatelessWidget {
  const _CurrentUserLocationDot();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF2F80ED).withValues(alpha: 0.18),
            border: Border.all(
              color: const Color(0xFF2F80ED).withValues(alpha: 0.35),
              width: 1,
            ),
          ),
        ),
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF2F80ED),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.45),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
