import 'dart:ui' show FontFeature, ImageFilter, PathMetric;

import 'package:material_ui/material_ui.dart';

import '../theme/funta_theme.dart';
import 'edit_single_day_trip_screen.dart';
import 'single_day_choose_destinations_screen.dart';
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
  final String name;
  final String area;
  final String hours;
  final String imageAsset;

  const _MappedSingleStop({
    required this.id,
    required this.num,
    required this.pos,
    required this.name,
    required this.area,
    required this.hours,
    required this.imageAsset,
  });
}

const double _kMapWidth = 390;
const double _kMapHeight = 540;
const double _kMinZoom = 0.9;
const double _kMaxZoom = 2.2;
const double _kZoomStep = 0.25;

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
    imageAsset: 'assets/images/dest_gereja_katedral_jakarta_1797754545237.jpg',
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
    imageAsset: 'assets/images/dest_kuliner_blok_m_jakarta_1797754548990.jpg',
  ),
  'museum-macan': SingleDayMapCoordMeta(
    pos: Offset(82, 218),
    name: 'Museum MACAN',
    area: 'Kebon Jeruk, West Jakarta',
    hours: '10:00–18:00',
    imageAsset: 'assets/images/dest_museum_macan_jakarta_1797754545183.jpg',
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
    imageAsset:
        'assets/images/dest_hutan_kota_plataran_jakarta_1797754546790.jpg',
  ),
  'pik-cove': SingleDayMapCoordMeta(
    pos: Offset(75, 74),
    name: 'PIK Avenue & Cove',
    area: 'Pantai Indah Kapuk',
    hours: '10:00–22:00',
    imageAsset: 'assets/images/dest_cove_batavia_pik_jakarta_1797754573345.jpg',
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
  final TransformationController _transformationController =
      TransformationController();

  late SingleDayTripDraft _draft;
  late List<SingleDayDestinationItem> _stops;
  int _selectedIdx = 0;
  bool _isHotelSelected = false;
  Size _viewportSize = const Size(_kMapWidth, _kMapHeight);

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    _stops = (widget.stops != null && widget.stops!.isNotEmpty)
        ? List<SingleDayDestinationItem>.from(widget.stops!)
        : kSingleDayJakartaCatalog.take(4).toList();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  String get _shortHotelName {
    final raw = _draft.hotel.trim();
    if (raw.isEmpty) return kSingleDayDefaultHotelCoord.name;
    final first = raw.split(',').first.trim();
    return first.isEmpty ? kSingleDayDefaultHotelCoord.name : first;
  }

  String get _hotelArea {
    final parts = _draft.hotel.split(',');
    if (parts.length > 1) {
      final area = parts.sublist(1).join(',').trim();
      if (area.isNotEmpty) return area;
    }
    return kSingleDayDefaultHotelCoord.area;
  }

  List<_MappedSingleStop> get _mappedStops {
    final list = <_MappedSingleStop>[];
    for (int i = 0; i < _stops.length; i++) {
      final stop = _stops[i];
      final meta = kSingleDayMapCoords[stop.id];
      list.add(
        _MappedSingleStop(
          id: stop.id,
          num: i + 1,
          pos: meta?.pos ?? Offset(140.0 + (i % 3) * 40, 150.0 + i * 38),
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
    final current = _transformationController.value.clone();
    final currentScale = current.getMaxScaleOnAxis();
    final targetScale = (currentScale + delta).clamp(_kMinZoom, _kMaxZoom);
    if ((targetScale - currentScale).abs() < 0.001) return;

    final ratio = targetScale / currentScale;
    final focalX = _viewportSize.width / 2;
    final focalY = _viewportSize.height / 2;

    final translateToOrigin = Matrix4.translationValues(-focalX, -focalY, 0.0);
    final scaleMatrix = Matrix4.diagonal3Values(ratio, ratio, 1.0);
    final translateBack = Matrix4.translationValues(focalX, focalY, 0.0);

    _transformationController.value =
        translateBack * scaleMatrix * translateToOrigin * current;
  }

  void _resetView() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final stops = _mappedStops;
    final safeIdx = stops.isEmpty ? 0 : _selectedIdx.clamp(0, stops.length - 1);
    final selectedStop = stops.isEmpty ? null : stops[safeIdx];

    final loopPoints = <Offset>[
      kSingleDayDefaultHotelCoord.pos,
      ...stops.map((s) => s.pos),
      kSingleDayDefaultHotelCoord.pos,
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
                  color: FuntaColors.surfaceContainer,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _viewportSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: ClipRect(
                              child: InteractiveViewer(
                                transformationController:
                                    _transformationController,
                                minScale: _kMinZoom,
                                maxScale: _kMaxZoom,
                                boundaryMargin: const EdgeInsets.all(220),
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  height: constraints.maxHeight,
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    alignment: Alignment.topCenter,
                                    child: SizedBox(
                                      width: _kMapWidth,
                                      height: _kMapHeight,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned.fill(
                                            child: CustomPaint(
                                              painter:
                                                  _SingleDayJakartaMapPainter(
                                                loopPoints: loopPoints,
                                              ),
                                            ),
                                          ),
                                          ..._buildStopMarkers(stops, safeIdx),
                                          _buildHotelMarker(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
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
                      );
                    },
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

  List<Widget> _buildStopMarkers(
    List<_MappedSingleStop> stops,
    int selectedIdx,
  ) {
    final markers = <Widget>[];
    const hitSize = 36.0;
    const circleSize = 24.0;

    for (int i = 0; i < stops.length; i++) {
      final stop = stops[i];
      final isSelected = !_isHotelSelected && i == selectedIdx;
      markers.add(
        Positioned(
          left: stop.pos.dx - hitSize / 2,
          top: stop.pos.dy - hitSize / 2,
          width: hitSize,
          height: hitSize,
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
                  width: isSelected ? circleSize + 6 : circleSize,
                  height: isSelected ? circleSize + 6 : circleSize,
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

  Widget _buildHotelMarker() {
    const hitSize = 40.0;
    const circleSize = 30.0;
    final pos = kSingleDayDefaultHotelCoord.pos;
    return Positioned(
      left: pos.dx - hitSize / 2,
      top: pos.dy - hitSize / 2,
      width: hitSize,
      height: hitSize,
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
              width: _isHotelSelected ? circleSize + 4 : circleSize,
              height: _isHotelSelected ? circleSize + 4 : circleSize,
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
              child: Image.asset(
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

class _SingleDayJakartaMapPainter extends CustomPainter {
  final List<Offset> loopPoints;

  const _SingleDayJakartaMapPainter({
    required this.loopPoints,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = FuntaColors.surfaceContainer;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final bayPath = Path()
      ..moveTo(0, 0)
      ..lineTo(390, 0)
      ..lineTo(390, 64)
      ..quadraticBezierTo(260, 95, 160, 72)
      ..quadraticBezierTo(70, 50, 0, 82)
      ..close();
    final bayPaint = Paint()
      ..color = FuntaColors.primaryFixedDim.withValues(alpha: 0.55);
    canvas.drawPath(bayPath, bayPaint);

    _drawLabel(
      canvas,
      text: 'Jakarta Bay',
      baselineOrigin: const Offset(155, 42),
      color: FuntaColors.secondary,
      fontWeight: FontWeight.w700,
    );
    _drawLabel(
      canvas,
      text: 'Kota Tua',
      baselineOrigin: const Offset(125, 130),
      color: FuntaColors.outline,
      fontWeight: FontWeight.w600,
    );
    _drawLabel(
      canvas,
      text: 'Central Thamrin',
      baselineOrigin: const Offset(165, 235),
      color: FuntaColors.outline,
      fontWeight: FontWeight.w600,
    );
    _drawLabel(
      canvas,
      text: 'Senayan & South',
      baselineOrigin: const Offset(145, 345),
      color: FuntaColors.outline,
      fontWeight: FontWeight.w600,
    );
    _drawLabel(
      canvas,
      text: 'East Jakarta',
      baselineOrigin: const Offset(275, 365),
      color: FuntaColors.outline,
      fontWeight: FontWeight.w600,
    );

    if (loopPoints.length >= 2) {
      final path = Path()..moveTo(loopPoints.first.dx, loopPoints.first.dy);
      for (int i = 1; i < loopPoints.length; i++) {
        path.lineTo(loopPoints[i].dx, loopPoints[i].dy);
      }

      final strokePaint = Paint()
        ..color = FuntaColors.primary.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      _drawDashedPath(canvas, path, strokePaint, dashLength: 6, gapLength: 4);
    }
  }

  void _drawLabel(
    Canvas canvas, {
    required String text,
    required Offset baselineOrigin,
    required Color color,
    required FontWeight fontWeight,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: fontWeight,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = tp.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    tp.paint(canvas, Offset(baselineOrigin.dx, baselineOrigin.dy - baseline));
  }

  void _drawDashedPath(
    Canvas canvas,
    Path source,
    Paint paint, {
    required double dashLength,
    required double gapLength,
  }) {
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        final segment = metric.extractPath(distance, next);
        canvas.drawPath(segment, paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SingleDayJakartaMapPainter oldDelegate) {
    if (oldDelegate.loopPoints.length != loopPoints.length) return true;
    for (int i = 0; i < loopPoints.length; i++) {
      if (oldDelegate.loopPoints[i] != loopPoints[i]) return true;
    }
    return false;
  }
}
