import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';

class FuntaLiveLoopMapStop {
  final String id;
  final String label;
  final String name;

  const FuntaLiveLoopMapStop({
    required this.id,
    required this.label,
    required this.name,
  });
}

/// Interactive street-map card showing the circular trip loop (`hotel -> stops -> hotel`),
/// highlighted active leg, tappable stop pins, and a one-tap Google Maps redirect
/// using the exact same route direction and transport mode.
class FuntaLiveLoopMapCard extends StatefulWidget {
  final String badgeLabel;
  final String hotel;
  final String transport;
  final List<FuntaLiveLoopMapStop> stops;
  final int activeLegIdx;
  final ValueChanged<int> onSelectLeg;
  final double height;
  final bool outerPadding;

  const FuntaLiveLoopMapCard({
    super.key,
    required this.badgeLabel,
    required this.hotel,
    required this.transport,
    required this.stops,
    required this.activeLegIdx,
    required this.onSelectLeg,
    this.height = 270,
    this.outerPadding = false,
  });

  @override
  State<FuntaLiveLoopMapCard> createState() => _FuntaLiveLoopMapCardState();
}

class _FuntaLiveLoopMapCardState extends State<FuntaLiveLoopMapCard> {
  final MapController _mapController = MapController();
  bool _mapReady = false;
  String _lastFitKey = '';

  String get _fitKey =>
      '${widget.hotel}|${widget.stops.map((s) => '${s.id}:${s.name}').join(',')}';

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        stopIds: widget.stops.map((s) => s.id).toList(),
      );

  LatLng _coordFor(String id, String name) {
    final c = resolvePlaceCoordinates(
      id: id,
      name: name,
      city: _inferredCity,
    );
    return LatLng(c.lat, c.lng);
  }

  LatLng get _hotelPoint => _coordFor('hotel', widget.hotel);

  List<LatLng> get _stopPoints =>
      widget.stops.map((s) => _coordFor(s.id, s.name)).toList();

  List<LatLng> get _loopPoints {
    final h = _hotelPoint;
    final stops = _stopPoints;
    if (stops.isEmpty) return [h];
    return [h, ...stops, h];
  }

  @override
  void initState() {
    super.initState();
    _lastFitKey = _fitKey;
  }

  @override
  void didUpdateWidget(covariant FuntaLiveLoopMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextKey = _fitKey;
    if (nextKey != _lastFitKey) {
      _lastFitKey = nextKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitLoop();
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _fitLoop() {
    if (!_mapReady) return;
    try {
      final uniquePoints = <LatLng>[_hotelPoint, ..._stopPoints];
      if (uniquePoints.length <= 1) {
        _mapController.move(uniquePoints.first, 14.5);
        return;
      }

      final bounds = LatLngBounds.fromPoints(uniquePoints);
      final samePoint = bounds.southWest.latitude == bounds.northEast.latitude &&
          bounds.southWest.longitude == bounds.northEast.longitude;
      if (samePoint) {
        _mapController.move(uniquePoints.first, 14.0);
        return;
      }

      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(44, 56, 44, 48),
          maxZoom: 15.0,
        ),
      );
    } catch (_) {
      // Safe guard if map camera isn't ready yet.
    }
  }

  Future<void> _openGoogleMaps() async {
    await launchGoogleMapsCircularRoute(
      context,
      hotel: widget.hotel,
      stops: widget.stops.map((s) => (id: s.id, name: s.name)).toList(),
      transport: widget.transport,
      activeLegIdx: widget.activeLegIdx,
      city: _inferredCity,
    );
  }

  List<Polyline> _buildPolylines(List<LatLng> loopPoints) {
    if (loopPoints.length < 2) return const [];

    final totalLegs = loopPoints.length - 1;
    final safeLegIdx = widget.activeLegIdx.clamp(0, totalLegs - 1);
    final activeSegment = [loopPoints[safeLegIdx], loopPoints[safeLegIdx + 1]];

    return [
      // White casing beneath full loop for sharp legibility over map streets
      Polyline(
        points: loopPoints,
        color: Colors.white.withValues(alpha: 0.92),
        strokeWidth: 7.0,
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      ),
      // Full circular loop route
      Polyline(
        points: loopPoints,
        color: const Color(0xFF7B72FF).withValues(alpha: 0.58),
        strokeWidth: 4.0,
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      ),
      // White casing for highlighted active leg
      Polyline(
        points: activeSegment,
        color: Colors.white,
        strokeWidth: 9.0,
        strokeCap: StrokeCap.round,
      ),
      // Active leg route line
      Polyline(
        points: activeSegment,
        color: FuntaColors.primary,
        strokeWidth: 5.5,
        strokeCap: StrokeCap.round,
      ),
    ];
  }

  List<Marker> _buildMarkers(LatLng hotelPt, List<LatLng> stopPts) {
    final totalLegs = stopPts.length + 1;
    final safeLegIdx = widget.activeLegIdx.clamp(0, totalLegs - 1);
    final isReturnActive = safeLegIdx == stopPts.length && stopPts.isNotEmpty;

    final markers = <Marker>[
      // Hotel start/return anchor pin
      Marker(
        point: hotelPt,
        width: isReturnActive ? 42 : 30,
        height: isReturnActive ? 42 : 30,
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: stopPts.isEmpty
              ? null
              : () => widget.onSelectLeg(stopPts.length),
          child: Container(
            alignment: Alignment.center,
            decoration: isReturnActive
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    color: FuntaColors.primary.withValues(alpha: 0.2),
                  )
                : null,
            child: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2F2F42),
                border: Border.all(
                  color: FuntaColors.surfaceContainerLowest,
                  width: 2.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33202033),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                'H',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: FuntaColors.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    ];

    for (int i = 0; i < stopPts.length; i++) {
      final stop = widget.stops[i];
      final isTarget = !isReturnActive && safeLegIdx == i;
      markers.add(
        Marker(
          point: stopPts[i],
          width: isTarget ? 42 : 30,
          height: isTarget ? 42 : 30,
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: () => widget.onSelectLeg(i),
            child: Container(
              alignment: Alignment.center,
              decoration: isTarget
                  ? BoxDecoration(
                      shape: BoxShape.circle,
                      color: FuntaColors.primary.withValues(alpha: 0.22),
                    )
                  : null,
              child: Container(
                width: isTarget ? 26 : 23,
                height: isTarget ? 26 : 23,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isTarget
                      ? FuntaColors.primary
                      : FuntaColors.surfaceContainerLowest,
                  border: Border.all(
                    color: isTarget ? Colors.white : FuntaColors.primary,
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33202033),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  stop.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isTarget
                        ? FuntaColors.onPrimary
                        : FuntaColors.primary,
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

  @override
  Widget build(BuildContext context) {
    final hotelPt = _hotelPoint;
    final stopPts = _stopPoints;
    final loopPoints = _loopPoints;
    final innerRadius = widget.outerPadding ? 16.0 : 24.0;

    final mapView = ClipRRect(
      borderRadius: BorderRadius.circular(innerRadius),
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: const Color(0xFFEEF3F7),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: hotelPt,
                initialZoom: 12.6,
                minZoom: 5.0,
                maxZoom: 19.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onMapReady: () {
                  _mapReady = true;
                  _fitLoop();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.funta.app',
                  maxZoom: 19,
                ),
                PolylineLayer(polylines: _buildPolylines(loopPoints)),
                MarkerLayer(markers: _buildMarkers(hotelPt, stopPts)),
              ],
            ),

            // Top floating legend + Google Maps button
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest
                            .withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.3),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14202033),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: FuntaColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.badgeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(999),
                    elevation: 2,
                    shadowColor: const Color(0x1F202033),
                    child: InkWell(
                      onTap: _openGoogleMaps,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: FuntaColors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.directions_rounded,
                              size: 14,
                              color: FuntaColors.primary,
                            ),
                            SizedBox(width: 4),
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
                  ),
                ],
              ),
            ),

            // Bottom-left OpenStreetMap attribution
            Positioned(
              left: 8,
              bottom: 8,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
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

            // Bottom-right fit-loop button & hint
            Positioned(
              bottom: 8,
              right: 8,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.95),
                    shape: const CircleBorder(),
                    elevation: 2,
                    shadowColor: const Color(0x1F202033),
                    child: InkWell(
                      onTap: _fitLoop,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 28,
                        height: 28,
                        child: Icon(
                          Icons.center_focus_strong_rounded,
                          size: 15,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest
                            .withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Text(
                        'Tap pin for leg',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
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
    );

    return Container(
      padding: widget.outerPadding ? const EdgeInsets.all(12) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12202033),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: mapView,
    );
  }
}
