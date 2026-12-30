import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import 'edit_single_day_trip_screen.dart';
import 'single_day_choose_destinations_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'single_day_create_trip_screen.dart';

class SingleDayMapCoordMeta {
  final Offset pos;
  final String name;
  final String area;
  final String hours;
  final String imageAsset;

  const SingleDayMapCoordMeta({
    required this.pos,
    required this.name,
    required this.area,
    required this.hours,
    required this.imageAsset,
  });
}

class _MappedSingleStop {
  final String id;
  final int num;
  final Offset pos;
  final LatLng geoPoint;
  final String name;
  final String area;
  final String hours;
  final String imageAsset;

  const _MappedSingleStop({
    required this.id,
    required this.num,
    required this.pos,
    required this.geoPoint,
    required this.name,
    required this.area,
    required this.hours,
    required this.imageAsset,
  });
}

const double _kMinZoom = 5.0;
const double _kMaxZoom = 19.0;
const double _kZoomStep = 1.0;

const SingleDayMapCoordMeta kSingleDayDefaultHotelCoord = SingleDayMapCoordMeta(
  pos: Offset(185, 245),
  name: 'Thamrin Skyline Hotel',
  area: 'Bundaran HI',
  hours: 'Start & End',
  imageAsset: 'assets/images/hotel_thamrin_skyline_jakarta.jpg',
);

const Map<String, SingleDayMapCoordMeta> kSingleDayMapCoords = {
  'hotel': kSingleDayDefaultHotelCoord,
  'monas': SingleDayMapCoordMeta(
    pos: Offset(188, 182),
    name: 'Monas (National Monument)',
    area: 'Gambir, Central Jakarta',
    hours: '08:00–16:00',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
  ),
  'istiqlal': SingleDayMapCoordMeta(
    pos: Offset(215, 162),
    name: 'Istiqlal Mosque',
    area: 'Jl. Taman Wijaya Kusuma',
    hours: '04:00–22:00',
    imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
  ),
  'cathedral': SingleDayMapCoordMeta(
    pos: Offset(228, 178),
    name: 'Jakarta Cathedral',
    area: 'Pasar Baru',
    hours: '06:00–18:00',
    imageAsset: 'assets/images/dest_gereja_katedral_jakarta.jpg',
  ),
  'grand-indo': SingleDayMapCoordMeta(
    pos: Offset(172, 262),
    name: 'Grand Indonesia',
    area: 'Jl. M.H. Thamrin',
    hours: '10:00–22:00',
    imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
  ),
  'kota-tua': SingleDayMapCoordMeta(
    pos: Offset(158, 108),
    name: 'Kota Tua (Old Town)',
    area: 'Pinangsia, West Jakarta',
    hours: '08:00–21:00',
    imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
  ),
  'glodok': SingleDayMapCoordMeta(
    pos: Offset(164, 138),
    name: 'Glodok Chinatown',
    area: 'Pancoran, West Jakarta',
    hours: '09:00–21:00',
    imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
  ),
  'museum-macan': SingleDayMapCoordMeta(
    pos: Offset(82, 218),
    name: 'Museum MACAN',
    area: 'Kebon Jeruk, West Jakarta',
    hours: '10:00–18:00',
    imageAsset: 'assets/images/dest_museum_macan_jakarta.jpg',
  ),
  'ancol': SingleDayMapCoordMeta(
    pos: Offset(235, 82),
    name: 'Ancol Dreamland',
    area: 'Pademangan, North Jakarta',
    hours: '06:00–22:00',
    imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
  ),
  'taman-mini': SingleDayMapCoordMeta(
    pos: Offset(305, 385),
    name: 'Taman Mini Indonesia',
    area: 'Cipayung, East Jakarta',
    hours: '06:00–18:00',
    imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
  ),
  'ragunan': SingleDayMapCoordMeta(
    pos: Offset(195, 425),
    name: 'Ragunan Zoo & Park',
    area: 'Pasar Minggu, South Jakarta',
    hours: '07:00–16:00',
    imageAsset: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
  ),
  'gbk-senayan': SingleDayMapCoordMeta(
    pos: Offset(145, 312),
    name: 'Senayan & GBK Park',
    area: 'Jl. Asia Afrika, Senayan',
    hours: '06:00–22:00',
    imageAsset: 'assets/images/dest_hutan_kota_plataran_jakarta.jpg',
  ),
  'pik-cove': SingleDayMapCoordMeta(
    pos: Offset(75, 74),
    name: 'PIK Avenue & Cove',
    area: 'Pantai Indah Kapuk',
    hours: '10:00–22:00',
    imageAsset: 'assets/images/dest_cove_batavia_pik_jakarta.jpg',
  ),
};

class SingleDayRouteMapScreen extends StatefulWidget {
  final SingleDayTripDraft draft;
  final List<SingleDayDestinationItem>? stops;
  final VoidCallback? onBack;
  final VoidCallback? onEditTrip;
  final ValueChanged<List<SingleDayDestinationItem>>? onStopsUpdated;
  final ValueChanged<EditSingleDayTripResult>? onTripUpdated;

  const SingleDayRouteMapScreen({
    super.key,
    required this.draft,
    this.stops,
    this.onBack,
    this.onEditTrip,
    this.onStopsUpdated,
    this.onTripUpdated,
  });

  @override
  State<SingleDayRouteMapScreen> createState() =>
      _SingleDayRouteMapScreenState();
}

class _SingleDayRouteMapScreenState extends State<SingleDayRouteMapScreen> {
  final MapController _mapController = MapController();
  bool _mapReady = false;

  late SingleDayTripDraft _draft;
  late List<SingleDayDestinationItem> _stops;
  int _selectedIdx = 0;
  bool _isHotelSelected = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    _stops = (widget.stops != null && widget.stops!.isNotEmpty)
        ? List<SingleDayDestinationItem>.from(widget.stops!)
        : SmartLoopService.isJakartaContext(city: _draft.city)
            ? kSingleDayJakartaCatalog.take(4).toList()
            : const <SingleDayDestinationItem>[];
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  String get _inferredCity {
    final first = _draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: _draft.hotel,
      tripName: _draft.tripName,
      stopIds: _stops.map((s) => s.id).toList(),
    );
  }

  String get _shortHotelName {
    final raw = _draft.hotel.trim();
    final fallbackStay = SmartLoopService.defaultStayForCity(_inferredCity)
        .split(',')
        .first
        .trim();
    if (raw.isEmpty) return fallbackStay;
    final first = raw.split(',').first.trim();
    return first.isEmpty ? fallbackStay : first;
  }

  String get _hotelArea {
    final parts = _draft.hotel.split(',');
    if (parts.length > 1) {
      final area = parts.sublist(1).join(',').trim();
      if (area.isNotEmpty) return area;
    }
    return _inferredCity;
  }

  LatLng get _hotelPoint {
    final c = resolvePlaceCoordinates(
      id: 'hotel',
      name: _draft.hotel,
      city: _inferredCity,
    );
    return LatLng(c.lat, c.lng);
  }

  LatLng? get _endPoint {
    final raw = (_draft.endLocation ?? '').trim();
    if (raw.isEmpty) return null;
    final c = SmartLoopService.resolveEndpointCoords(
      endLocation: raw,
      hotel: _draft.hotel,
      city: _inferredCity,
    );
    return LatLng(c.lat, c.lng);
  }

  List<_MappedSingleStop> get _mappedStops {
    final list = <_MappedSingleStop>[];
    final city = _inferredCity;
    for (int i = 0; i < _stops.length; i++) {
      final stop = _stops[i];
      final meta = kSingleDayMapCoords[stop.id];
      final c = resolvePlaceCoordinates(
        id: stop.id,
        name: stop.name,
        city: city,
      );
      final canvasPt = SmartLoopService.projectCityCoordToCanvas(
        lat: c.lat,
        lng: c.lng,
        city: city,
      );
      list.add(
        _MappedSingleStop(
          id: stop.id,
          num: i + 1,
          pos: meta?.pos ?? Offset(canvasPt.dx, canvasPt.dy),
          geoPoint: LatLng(c.lat, c.lng),
          name: stop.name.isNotEmpty ? stop.name : (meta?.name ?? stop.id),
          area: stop.address.isNotEmpty
              ? stop.address
              : (meta?.area ?? stop.area),
          hours: stop.hours.isNotEmpty
              ? stop.hours
              : (meta?.hours ?? '08:00–18:00'),
          imageAsset: stop.img.isNotEmpty
              ? stop.img
              : (meta?.imageAsset ?? kSingleDayDefaultHotelCoord.imageAsset),
        ),
      );
    }
    return list;
  }

  void _fitLoop([List<_MappedSingleStop>? stopsOverride]) {
    if (!_mapReady) return;
    final stops = stopsOverride ?? _mappedStops;
    final points = <LatLng>[
      _hotelPoint,
      if (_endPoint != null) _endPoint!,
      ...stops.map((s) => s.geoPoint),
    ];
    try {
      if (points.length <= 1) {
        _mapController.move(points.first, 14.0);
        return;
      }
      final bounds = LatLngBounds.fromPoints(points);
      final samePoint = bounds.southWest.latitude == bounds.northEast.latitude &&
          bounds.southWest.longitude == bounds.northEast.longitude;
      if (samePoint) {
        _mapController.move(points.first, 14.0);
        return;
      }
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(48, 56, 48, 130),
          maxZoom: 15.0,
        ),
      );
    } catch (_) {}
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _handleEdit() async {
    if (widget.onEditTrip != null) {
      widget.onEditTrip!();
      return;
    }
    final result = await Navigator.of(context).push<EditSingleDayTripResult>(
      MaterialPageRoute(
        builder: (_) => EditSingleDayTripScreen(
          draft: _draft,
          stops: _stops,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _draft = result.draft;
      _stops = List<SingleDayDestinationItem>.from(result.stops);
      _selectedIdx = 0;
      _isHotelSelected = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitLoop();
    });
    widget.onStopsUpdated?.call(result.stops);
    widget.onTripUpdated?.call(result);
  }

  void _cycleNextStop(int count) {
    if (count == 0) return;
    setState(() {
      if (_isHotelSelected) {
        _isHotelSelected = false;
        _selectedIdx = 0;
      } else {
        _selectedIdx = (_selectedIdx + 1) % count;
      }
    });
  }

  void _adjustZoom(double delta) {
    if (!_mapReady) return;
    try {
      final cam = _mapController.camera;
      final nextZoom = (cam.zoom + delta).clamp(_kMinZoom, _kMaxZoom);
      _mapController.move(cam.center, nextZoom);
    } catch (_) {}
  }

  void _resetView() {
    _fitLoop();
  }

  Future<void> _openGoogleMaps() async {
    await launchGoogleMapsCircularRoute(
      context,
      hotel: _draft.hotel,
      stops: _stops.map((s) => (id: s.id, name: s.name)).toList(),
      transport: _draft.transport,
      activeLegIdx: _isHotelSelected ? _stops.length : _selectedIdx,
      city: _inferredCity,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stops = _mappedStops;
    final safeIdx = stops.isEmpty ? 0 : _selectedIdx.clamp(0, stops.length - 1);
    final selectedStop = stops.isEmpty ? null : stops[safeIdx];
    final hotelPt = _hotelPoint;

    final endPt = _endPoint;

    final loopPoints = <LatLng>[
      hotelPt,
      ...stops.map((s) => s.geoPoint),
      if (stops.isNotEmpty) endPt ?? hotelPt,
    ];

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Column(
        children: [
          _buildStickyHeader(stops.length),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFFEEF3F7),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: hotelPt,
                            initialZoom: 12.6,
                            minZoom: _kMinZoom,
                            maxZoom: _kMaxZoom,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.all &
                                  ~InteractiveFlag.rotate,
                            ),
                            onMapReady: () {
                              _mapReady = true;
                              _fitLoop(stops);
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'id.funta.app',
                              maxZoom: 19,
                            ),
                            if (loopPoints.length >= 2)
                              PolylineLayer(
                                polylines: [
                                  Polyline(
                                    points: loopPoints,
                                    color: Colors.white.withValues(alpha: 0.92),
                                    strokeWidth: 7.0,
                                    strokeCap: StrokeCap.round,
                                    strokeJoin: StrokeJoin.round,
                                  ),
                                  Polyline(
                                    points: loopPoints,
                                    color: FuntaColors.primary
                                        .withValues(alpha: 0.85),
                                    strokeWidth: 4.0,
                                    strokeCap: StrokeCap.round,
                                    strokeJoin: StrokeJoin.round,
                                  ),
                                ],
                              ),
                            MarkerLayer(
                              markers: [
                                _buildGeoHotelMarker(hotelPt),
                                if (endPt != null)
                                  Marker(
                                    point: endPt,
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFB45309),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2.2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.flag_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ..._buildGeoStopMarkers(stops, safeIdx),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        child: _buildGoogleMapsButton(),
                      ),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: _buildZoomControls(),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: SafeArea(
                          top: false,
                          child: _buildBottomInfoCard(
                            selectedStop: selectedStop,
                            totalStops: stops.length,
                          ),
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
    );
  }

  Widget _buildStickyHeader(int stopCount) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: FuntaColors.surface.withValues(alpha: 0.95),
            border: Border(
              bottom: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Transform.translate(
                            offset: const Offset(-8, 0),
                            child: _headerIconButton(
                              icon: Icons.arrow_back_rounded,
                              color: FuntaColors.onSurface,
                              tooltip: 'Back to Itinerary',
                              onTap: _handleBack,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  '1-Day Route Map',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 22 / 16,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  '${_draft.city} · $_shortHotelName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    height: 14 / 11,
                                    letterSpacing: 0.22,
                                    fontWeight: FontWeight.w600,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(8, 0),
                            child: _headerIconButton(
                              icon: Icons.edit_rounded,
                              color: FuntaColors.primary,
                              tooltip: 'Edit Trip',
                              onTap: _handleEdit,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Circular 1-Day Loop · $stopCount Stop${stopCount == 1 ? '' : 's'}',
                          style: const TextStyle(
                            fontSize: 11,
                            height: 14 / 11,
                            letterSpacing: 0.22,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          hoverColor: FuntaColors.surfaceContainerLow,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 22, color: color),
          ),
        ),
      ),
    );
  }

  Widget _buildGoogleMapsButton() {
    return Material(
      color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(999),
      elevation: 3,
      shadowColor: const Color(0x26202033),
      child: InkWell(
        onTap: _openGoogleMaps,
        borderRadius: BorderRadius.circular(999),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.directions_rounded,
                size: 16,
                color: FuntaColors.primary,
              ),
              SizedBox(width: 5),
              Text(
                'Google Maps',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Marker> _buildGeoStopMarkers(
    List<_MappedSingleStop> stops,
    int selectedIdx,
  ) {
    final markers = <Marker>[];
    for (int i = 0; i < stops.length; i++) {
      final stop = stops[i];
      final isSelected = !_isHotelSelected && i == selectedIdx;
      markers.add(
        Marker(
          point: stop.geoPoint,
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: Semantics(
            button: true,
            label: 'Stop ${stop.num}: ${stop.name}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  _isHotelSelected = false;
                  _selectedIdx = i;
                });
              },
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: isSelected ? 32 : 26,
                  height: isSelected ? 32 : 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: FuntaColors.primary,
                    border: Border.all(
                      color: Colors.white,
                      width: 2.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color:
                                  FuntaColors.primary.withValues(alpha: 0.38),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: const Color(0xFF202033)
                                  .withValues(alpha: 0.16),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${stop.num}',
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return markers;
  }

  Marker _buildGeoHotelMarker(LatLng hotelPt) {
    return Marker(
      point: hotelPt,
      width: 42,
      height: 42,
      alignment: Alignment.center,
      child: Semantics(
        button: true,
        label: 'Base hotel: $_shortHotelName',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _isHotelSelected = true;
            });
          },
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: _isHotelSelected ? 34 : 30,
              height: _isHotelSelected ? 34 : 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FuntaColors.onSurface,
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: FuntaColors.onSurface.withValues(
                      alpha: _isHotelSelected ? 0.36 : 0.22,
                    ),
                    blurRadius: _isHotelSelected ? 10 : 6,
                    spreadRadius: _isHotelSelected ? 2 : 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'H',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.0,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildZoomControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _zoomCircleButton(
          icon: Icons.add_rounded,
          color: FuntaColors.onSurface,
          tooltip: 'Zoom in',
          onTap: () => _adjustZoom(_kZoomStep),
        ),
        const SizedBox(height: 8),
        _zoomCircleButton(
          icon: Icons.remove_rounded,
          color: FuntaColors.onSurface,
          tooltip: 'Zoom out',
          onTap: () => _adjustZoom(-_kZoomStep),
        ),
        const SizedBox(height: 8),
        _zoomCircleButton(
          icon: Icons.fit_screen_rounded,
          color: FuntaColors.primary,
          tooltip: 'Reset map view',
          onTap: _resetView,
        ),
      ],
    );
  }

  Widget _zoomCircleButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: FuntaColors.surfaceContainerLowest,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF202033).withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            hoverColor: FuntaColors.surfaceContainerLow,
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomInfoCard({
    required _MappedSingleStop? selectedStop,
    required int totalStops,
  }) {
    final bool showHotel = _isHotelSelected || selectedStop == null;
    final String imageAsset = showHotel
        ? kSingleDayDefaultHotelCoord.imageAsset
        : selectedStop.imageAsset;
    final String badgeText =
        showHotel ? 'Base Hotel' : 'Day 1 · #${selectedStop.num}';
    final String hoursText =
        showHotel ? kSingleDayDefaultHotelCoord.hours : selectedStop.hours;
    final String titleText = showHotel ? _shortHotelName : selectedStop.name;
    final String subtitleText = showHotel ? _hotelArea : selectedStop.area;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.14),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 64,
              height: 64,
              child: FuntaSmartImage(
                imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: FuntaColors.surfaceContainer,
                  child: const Icon(
                    Icons.place_outlined,
                    color: FuntaColors.primary,
                  ),
                ),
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
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 14 / 11,
                          letterSpacing: 0.22,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        hoursText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 14 / 11,
                          letterSpacing: 0.22,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  titleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                Text(
                  subtitleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    letterSpacing: 0.22,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Tooltip(
            message: 'Next stop',
            child: Material(
              color: FuntaColors.primaryFixed,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => _cycleNextStop(totalStops),
                customBorder: const CircleBorder(),
                hoverColor: FuntaColors.primaryFixedDim.withValues(alpha: 0.5),
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
