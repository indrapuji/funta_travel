import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';

class FuntaOsmStopMarker {
  final int flatIndex;
  final int dayNumber;
  final int dayIndex;
  final int stopNumber;
  final String name;
  final Color color;
  final LatLng point;

  const FuntaOsmStopMarker({
    required this.flatIndex,
    required this.dayNumber,
    required this.dayIndex,
    required this.stopNumber,
    required this.name,
    required this.color,
    required this.point,
  });
}

class FuntaOsmRouteLoop {
  final Color color;
  final List<LatLng> points;

  const FuntaOsmRouteLoop({
    required this.color,
    required this.points,
  });
}

/// Reusable OpenStreetMap circular loop viewer used by both
/// [MultiDayMapViewScreen] and [MultiDayOptimizeRoutesScreen].
class FuntaOsmLoopMap extends StatefulWidget {
  final LatLng hotelPoint;
  final String hotelLabel;
  final LatLng? endPoint;
  final String? endLabel;
  final List<FuntaOsmRouteLoop> loops;
  final List<FuntaOsmStopMarker> stopMarkers;
  final int? selectedStopFlatIndex;
  final bool isHotelSelected;
  final ValueChanged<int>? onSelectStop;
  final VoidCallback? onSelectHotel;
  final bool showZoomControls;
  final EdgeInsets fitPadding;
  final double initialZoom;
  final double maxFitZoom;
  final String fitKey;

  const FuntaOsmLoopMap({
    super.key,
    required this.hotelPoint,
    required this.hotelLabel,
    this.endPoint,
    this.endLabel,
    required this.loops,
    required this.stopMarkers,
    this.selectedStopFlatIndex,
    this.isHotelSelected = false,
    this.onSelectStop,
    this.onSelectHotel,
    this.showZoomControls = false,
    this.fitPadding = const EdgeInsets.all(32),
    this.initialZoom = 12.6,
    this.maxFitZoom = 15.0,
    this.fitKey = '',
  });

  @override
  State<FuntaOsmLoopMap> createState() => _FuntaOsmLoopMapState();
}

class _FuntaOsmLoopMapState extends State<FuntaOsmLoopMap> {
  final MapController _mapController = MapController();
  bool _mapReady = false;

  static const double _kMinZoom = 5.0;
  static const double _kMaxZoom = 19.0;
  static const double _kZoomStep = 1.0;

  @override
  void didUpdateWidget(covariant FuntaOsmLoopMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fitKey != widget.fitKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitVisibleLoop();
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _fitVisibleLoop() {
    if (!_mapReady) return;
    final pts = <LatLng>[
      widget.hotelPoint,
      if (widget.endPoint != null) widget.endPoint!,
      ...widget.stopMarkers.map((s) => s.point),
    ];
    try {
      if (pts.length <= 1) {
        _mapController.move(pts.first, 14.0);
        return;
      }
      final bounds = LatLngBounds.fromPoints(pts);
      final samePoint = bounds.southWest.latitude == bounds.northEast.latitude &&
          bounds.southWest.longitude == bounds.northEast.longitude;
      if (samePoint) {
        _mapController.move(pts.first, 14.0);
        return;
      }
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: widget.fitPadding,
          maxZoom: widget.maxFitZoom,
        ),
      );
    } catch (_) {}
  }

  void _adjustZoom(double delta) {
    if (!_mapReady) return;
    try {
      final cam = _mapController.camera;
      final nextZoom = (cam.zoom + delta).clamp(_kMinZoom, _kMaxZoom);
      _mapController.move(cam.center, nextZoom);
    } catch (_) {}
  }

  List<Polyline> _buildPolylines() {
    final polylines = <Polyline>[];
    for (final loop in widget.loops) {
      if (loop.points.length < 2) continue;
      polylines.add(
        Polyline(
          points: loop.points,
          color: Colors.white.withValues(alpha: 0.92),
          strokeWidth: 6.5,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      );
      polylines.add(
        Polyline(
          points: loop.points,
          color: loop.color.withValues(alpha: 0.88),
          strokeWidth: 3.8,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      );
    }
    return polylines;
  }

  List<Marker> _buildOrderedStopMarkers() {
    final sorted = List<FuntaOsmStopMarker>.from(widget.stopMarkers)
      ..sort((a, b) => b.dayIndex.compareTo(a.dayIndex));

    final markers = <Marker>[];
    FuntaOsmStopMarker? selectedMarker;
    for (final item in sorted) {
      final isSelected = !widget.isHotelSelected &&
          widget.selectedStopFlatIndex == item.flatIndex;
      if (isSelected) {
        selectedMarker = item;
        continue;
      }
      markers.add(_stopMarker(item, isSelected: false));
    }
    if (selectedMarker != null) {
      markers.add(_stopMarker(selectedMarker, isSelected: true));
    }
    return markers;
  }

  Marker _stopMarker(
    FuntaOsmStopMarker item, {
    required bool isSelected,
  }) {
    final bool interactive = widget.onSelectStop != null;
    final double circleSize = isSelected ? 32 : 26;
    final double hitSize = interactive ? 40 : circleSize;

    final badge = Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: circleSize,
        height: circleSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: item.color,
          border: Border.all(color: Colors.white, width: 2.2),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: item.color.withValues(alpha: 0.38),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.16),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          '${item.stopNumber}',
          style: const TextStyle(
            fontSize: 10.5,
            height: 1.0,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );

    return Marker(
      point: item.point,
      width: hitSize,
      height: hitSize,
      alignment: Alignment.center,
      child: interactive
          ? Semantics(
              button: true,
              label:
                  'Day ${item.dayNumber} stop ${item.stopNumber}: ${item.name}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onSelectStop?.call(item.flatIndex),
                child: badge,
              ),
            )
          : badge,
    );
  }

  Marker _buildHotelMarker() {
    final bool interactive = widget.onSelectHotel != null;
    final double circleSize = widget.isHotelSelected ? 35 : 30;
    final double hitSize = interactive ? 42 : circleSize;

    final badge = Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: circleSize,
        height: circleSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: FuntaColors.onSurface,
          border: Border.all(color: Colors.white, width: 2.6),
          boxShadow: [
            BoxShadow(
              color: FuntaColors.onSurface.withValues(
                alpha: widget.isHotelSelected ? 0.36 : 0.22,
              ),
              blurRadius: widget.isHotelSelected ? 10 : 6,
              spreadRadius: widget.isHotelSelected ? 2 : 0,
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
    );

    return Marker(
      point: widget.hotelPoint,
      width: hitSize,
      height: hitSize,
      alignment: Alignment.center,
      child: interactive
          ? Semantics(
              button: true,
              label: 'Base hotel: ${widget.hotelLabel}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onSelectHotel,
                child: badge,
              ),
            )
          : badge,
    );
  }

  Marker _buildEndMarker(LatLng pt) {
    final badge = Center(
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFB45309),
          border: Border.all(color: Colors.white, width: 2.4),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF202033).withValues(alpha: 0.22),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.flag_rounded,
          size: 15,
          color: Colors.white,
        ),
      ),
    );
    return Marker(
      point: pt,
      width: 34,
      height: 34,
      alignment: Alignment.center,
      child: Semantics(
        label: 'Drop-off finish: ${widget.endLabel ?? 'Destination'}',
        child: badge,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final polylines = _buildPolylines();
    final endPt = widget.endPoint;
    return Container(
      color: const Color(0xFFEEF3F7),
      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: widget.hotelPoint,
                initialZoom: widget.initialZoom,
                minZoom: _kMinZoom,
                maxZoom: _kMaxZoom,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onMapReady: () {
                  _mapReady = true;
                  _fitVisibleLoop();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.funta.app',
                  maxZoom: 19,
                ),
                if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
                MarkerLayer(
                  markers: [
                    ..._buildOrderedStopMarkers(),
                    if (endPt != null) _buildEndMarker(endPt),
                    _buildHotelMarker(),
                  ],
                ),
              ],
            ),
          ),
          if (widget.showZoomControls)
            Positioned(
              top: 16,
              right: 16,
              child: Column(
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
                    onTap: _fitVisibleLoop,
                  ),
                ],
              ),
            ),
        ],
      ),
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
              blurRadius: 18,
              offset: const Offset(0, 6),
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
}
