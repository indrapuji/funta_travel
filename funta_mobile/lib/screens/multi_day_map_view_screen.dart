import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

import '../repositories/funta_api_repository.dart';
import '../services/location_service.dart';
import '../services/multi_day_api_loader.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import 'active_multi_day_trip_screen.dart';
import 'edit_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';

class _MapTransportMeta {
  final String headerLabel;
  final String verb;
  final double avgSpeedKmh;
  final IconData icon;

  const _MapTransportMeta({
    required this.headerLabel,
    required this.verb,
    required this.avgSpeedKmh,
    required this.icon,
  });
}

class _FlatMapStop {
  final String id;
  final int dayIndex;
  final int day;
  final int num;
  final Color color;
  final LatLng geoPoint;
  final double legDistKm;
  final int legMinutes;
  final String name;
  final String area;
  final String hours;
  final String imageAsset;

  const _FlatMapStop({
    required this.id,
    required this.dayIndex,
    required this.day,
    required this.num,
    required this.color,
    required this.geoPoint,
    required this.legDistKm,
    required this.legMinutes,
    required this.name,
    required this.area,
    required this.hours,
    required this.imageAsset,
  });
}

class _ComputedLegStat {
  final double distKm;
  final int minutes;

  const _ComputedLegStat({
    required this.distKm,
    required this.minutes,
  });
}

const double _kMinZoom = 5.0;
const double _kMaxZoom = 19.0;
const double _kZoomStep = 1.0;
const double _kRoadFactor = 1.38;
const String _kFallbackHotelImage =
    'assets/images/hotel_thamrin_skyline_jakarta.jpg';

const List<Color> _kDayColors = [
  FuntaColors.primary,
  FuntaColors.tertiaryContainer,
  Color(0xFF0D9488),
];

_MapTransportMeta _resolveMapTransport(String raw) {
  final t = raw.toLowerCase();
  if (t.contains('drive') || t.contains('car') || t.contains('private')) {
    return const _MapTransportMeta(
      headerLabel: 'Driving',
      verb: 'drive',
      avgSpeedKmh: 22.0,
      icon: Icons.directions_car_rounded,
    );
  }
  if (t.contains('cycl') || t.contains('bike') || t.contains('bicycle')) {
    return const _MapTransportMeta(
      headerLabel: 'Cycling',
      verb: 'ride',
      avgSpeedKmh: 12.0,
      icon: Icons.directions_bike_rounded,
    );
  }
  if (t.contains('walk') || t.contains('foot')) {
    return const _MapTransportMeta(
      headerLabel: 'Walking',
      verb: 'walk',
      avgSpeedKmh: 4.8,
      icon: Icons.directions_walk_rounded,
    );
  }
  return const _MapTransportMeta(
    headerLabel: 'Transit',
    verb: 'transit',
    avgSpeedKmh: 17.0,
    icon: Icons.directions_transit_rounded,
  );
}

class MultiDayMapViewScreen extends StatefulWidget {
  final MultiDayTripDraft draft;
  final List<ActiveTripDayPlan>? dayPlans;
  final VoidCallback? onBack;
  final VoidCallback? onEditTrip;
  final ValueChanged<EditMultiDayTripResult>? onTripUpdated;

  const MultiDayMapViewScreen({
    super.key,
    required this.draft,
    this.dayPlans,
    this.onBack,
    this.onEditTrip,
    this.onTripUpdated,
  });

  @override
  State<MultiDayMapViewScreen> createState() => _MultiDayMapViewScreenState();
}

class _MultiDayMapViewScreenState extends State<MultiDayMapViewScreen> {
  final MapController _mapController = MapController();
  bool _mapReady = false;

  late MultiDayTripDraft _draft;
  List<ActiveTripDayPlan> _dayPlans = const [];
  final Map<String, _ComputedLegStat> _legStatsByKey = {};
  bool _isLoadingPlans = false;

  /// `null` means "All Days", otherwise index into `_dayPlans`.
  int? _selectedDayIndex;
  int _selectedFlatIdx = 0;
  bool _isHotelSelected = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    if (widget.dayPlans != null && widget.dayPlans!.isNotEmpty) {
      _dayPlans = List<ActiveTripDayPlan>.from(widget.dayPlans!);
      _hydrateLegStatsFromApi();
    } else {
      _loadPlansFromApi();
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadPlansFromApi() async {
    setState(() => _isLoadingPlans = true);
    try {
      final fetched = await MultiDayApiLoader.fetchDefaultDayPlans(
        draft: _draft,
      );
      if (!mounted) return;
      setState(() {
        _dayPlans = fetched;
        _isLoadingPlans = false;
      });
      if (fetched.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _fitVisibleLoop();
        });
        _hydrateLegStatsFromApi();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingPlans = false);
    }
  }

  Future<void> _hydrateLegStatsFromApi() async {
    if (_dayPlans.isEmpty) return;
    final city = _inferredCity;
    final origin = SmartLoopService.resolveOriginCoords(_draft.hotel, city);
    final travelMode = SmartLoopService.normalizeTravelMode(_draft.transport);
    final hotelName = _shortHotelName;
    final nextStats = <String, _ComputedLegStat>{};

    await Future.wait([
      for (int dIdx = 0; dIdx < _dayPlans.length; dIdx++)
        () async {
          final dp = _dayPlans[dIdx];
          if (dp.stops.isEmpty) return;
          try {
            final res = await FuntaApiRepository.instance.computeRoute(
              origin: {
                'name': hotelName,
                'latitude': origin.lat,
                'longitude': origin.lng,
              },
              destination: {
                'name': hotelName,
                'latitude': origin.lat,
                'longitude': origin.lng,
              },
              waypoints: dp.stops.map((s) {
                final c = resolvePlaceCoordinates(
                  id: s.id,
                  name: s.name,
                  city: city,
                );
                return {
                  'id': s.id,
                  'name': s.name,
                  'latitude': c.lat,
                  'longitude': c.lng,
                  'hours': s.hours,
                  'duration_min': s.durationMin,
                };
              }).toList(),
              travelMode: travelMode,
              optimizeWaypointOrder: false,
              departureTime: _draft.departureTime,
              tripWeekday: _draft.checkin.add(Duration(days: dIdx)).weekday,
              pace: _draft.pace,
            );
            final legs = res['legs'];
            if (legs is List) {
              for (int sIdx = 0;
                  sIdx < dp.stops.length && sIdx < legs.length;
                  sIdx++) {
                final leg = legs[sIdx];
                if (leg is! Map<String, dynamic>) continue;
                final km = (leg['distance_km'] as num?)?.toDouble();
                final sec = (leg['duration_seconds'] as num?)?.toInt();
                final min = (leg['duration_minutes'] as num?)?.toInt() ??
                    (sec != null && sec > 0 ? (sec / 60).round() : null);
                if (km != null && km > 0 && min != null && min > 0) {
                  nextStats['$dIdx:$sIdx'] = _ComputedLegStat(
                    distKm: double.parse(km.toStringAsFixed(1)),
                    minutes: min.clamp(2, 180),
                  );
                }
              }
            }
          } catch (_) {
            // Keep Haversine fallback estimate if computeRoute is unavailable.
          }
        }(),
    ]);

    if (!mounted || nextStats.isEmpty) return;
    setState(() {
      _legStatsByKey
        ..clear()
        ..addAll(nextStats);
    });
  }

  String get _inferredCity {
    final first = _draft.city.split(',').first.trim();
    if (first.isNotEmpty) return first;
    return SmartLoopService.inferCityFromContext(
      hotel: _draft.hotel,
      tripName: _draft.tripName,
      stopIds: _dayPlans.expand((p) => p.stops.map((s) => s.id)).toList(),
    );
  }

  _MapTransportMeta get _transportMeta =>
      _resolveMapTransport(_draft.transport);

  String get _shortHotelName {
    final raw = _draft.hotel.trim();
    if (raw.isEmpty) return 'Thamrin Skyline Hotel';
    final first = raw.split(',').first.trim();
    return first.isEmpty ? 'Thamrin Skyline Hotel' : first;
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

  List<_FlatMapStop> get _flatStops {
    final list = <_FlatMapStop>[];
    final city = _inferredCity;
    final mode = _transportMeta;
    final hotelPt = _hotelPoint;

    for (int dIdx = 0; dIdx < _dayPlans.length; dIdx++) {
      if (_selectedDayIndex != null && _selectedDayIndex != dIdx) continue;
      final dp = _dayPlans[dIdx];
      final color = _kDayColors[dIdx % _kDayColors.length];
      double prevLat = hotelPt.latitude;
      double prevLng = hotelPt.longitude;

      for (int sIdx = 0; sIdx < dp.stops.length; sIdx++) {
        final stop = dp.stops[sIdx];
        final c = resolvePlaceCoordinates(
          id: stop.id,
          name: stop.name,
          city: city,
        );

        final apiStat = _legStatsByKey['$dIdx:$sIdx'];
        final rawKm = FuntaLocationService.haversineDistanceKm(
          prevLat,
          prevLng,
          c.lat,
          c.lng,
        );
        final legKm = apiStat?.distKm ??
            double.parse(
              (rawKm * _kRoadFactor).clamp(0.4, 99.0).toStringAsFixed(1),
            );
        final legMins = apiStat?.minutes ??
            (legKm / mode.avgSpeedKmh * 60.0).round().clamp(3, 120);

        list.add(
          _FlatMapStop(
            id: stop.id,
            dayIndex: dIdx,
            day: dp.day,
            num: sIdx + 1,
            color: color,
            geoPoint: LatLng(c.lat, c.lng),
            legDistKm: legKm,
            legMinutes: legMins,
            name: stop.name.isNotEmpty ? stop.name : stop.id,
            area: stop.area.isNotEmpty ? stop.area : city,
            hours: stop.hours.isNotEmpty ? stop.hours : '08:00–18:00',
            imageAsset: stop.imageAsset.isNotEmpty
                ? stop.imageAsset
                : _kFallbackHotelImage,
          ),
        );

        prevLat = c.lat;
        prevLng = c.lng;
      }
    }
    return list;
  }

  void _fitVisibleLoop([List<_FlatMapStop>? stopsOverride]) {
    if (!_mapReady) return;
    final stops = stopsOverride ?? _flatStops;
    final points = <LatLng>[_hotelPoint, ...stops.map((s) => s.geoPoint)];
    try {
      if (points.length <= 1) {
        _mapController.move(points.first, 14.0);
        return;
      }
      final bounds = LatLngBounds.fromPoints(points);
      final samePoint =
          bounds.southWest.latitude == bounds.northEast.latitude &&
              bounds.southWest.longitude == bounds.northEast.longitude;
      if (samePoint) {
        _mapController.move(points.first, 14.0);
        return;
      }
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(48, 56, 48, 138),
          maxZoom: 15.0,
        ),
      );
    } catch (_) {}
  }

  void _selectFilter(int? dayIdx) {
    setState(() {
      _selectedDayIndex = dayIdx;
      _selectedFlatIdx = 0;
      _isHotelSelected = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitVisibleLoop();
    });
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
    final result = await Navigator.of(context).push<EditMultiDayTripResult>(
      MaterialPageRoute(
        builder: (_) => EditMultiDayTripScreen(
          draft: _draft,
          dayPlans: _dayPlans,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _draft = result.draft;
      _dayPlans = result.dayPlans;
      if (_selectedDayIndex != null && _selectedDayIndex! >= _dayPlans.length) {
        _selectedDayIndex = null;
      }
      _selectedFlatIdx = 0;
      _isHotelSelected = false;
    });
    _hydrateLegStatsFromApi();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitVisibleLoop();
    });
    widget.onTripUpdated?.call(result);
  }

  void _cycleNextStop(int count) {
    if (count == 0) return;
    setState(() {
      if (_isHotelSelected) {
        _isHotelSelected = false;
        _selectedFlatIdx = 0;
      } else {
        _selectedFlatIdx = (_selectedFlatIdx + 1) % count;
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
    _fitVisibleLoop();
  }

  Future<void> _openGoogleMaps() async {
    if (_dayPlans.isEmpty) return;
    final stops = _flatStops;
    final safeIdx =
        stops.isEmpty ? 0 : _selectedFlatIdx.clamp(0, stops.length - 1);
    final dayIdx =
        _selectedDayIndex ?? (stops.isEmpty ? 0 : stops[safeIdx].dayIndex);
    final dp = _dayPlans[dayIdx.clamp(0, _dayPlans.length - 1)];
    final activeLeg =
        (!_isHotelSelected && stops.isNotEmpty) ? stops[safeIdx].num - 1 : 0;

    await launchGoogleMapsCircularRoute(
      context,
      hotel: _draft.hotel,
      stops: dp.stops.map((s) => (id: s.id, name: s.name)).toList(),
      transport: _draft.transport,
      activeLegIdx: activeLeg,
      city: _inferredCity,
    );
  }

  List<Polyline> _buildPolylines(LatLng hotelPt, String city) {
    final polylines = <Polyline>[];
    for (int dIdx = _dayPlans.length - 1; dIdx >= 0; dIdx--) {
      if (_selectedDayIndex != null && _selectedDayIndex != dIdx) continue;
      final dp = _dayPlans[dIdx];
      if (dp.stops.isEmpty) continue;
      final color = _kDayColors[dIdx % _kDayColors.length];
      final pts = <LatLng>[
        hotelPt,
        ...dp.stops.map((stop) {
          final c = resolvePlaceCoordinates(
            id: stop.id,
            name: stop.name,
            city: city,
          );
          return LatLng(c.lat, c.lng);
        }),
        hotelPt,
      ];
      polylines.add(
        Polyline(
          points: pts,
          color: Colors.white.withValues(alpha: 0.92),
          strokeWidth: 7.0,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      );
      polylines.add(
        Polyline(
          points: pts,
          color: color.withValues(alpha: 0.88),
          strokeWidth: 4.0,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      );
    }
    return polylines;
  }

  @override
  Widget build(BuildContext context) {
    final stops = _flatStops;
    final safeIdx =
        stops.isEmpty ? 0 : _selectedFlatIdx.clamp(0, stops.length - 1);
    final selectedStop = stops.isEmpty ? null : stops[safeIdx];
    final hotelPt = _hotelPoint;
    final polylines = _buildPolylines(hotelPt, _inferredCity);

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Column(
        children: [
          _buildStickyHeader(),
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
                              flags:
                                  InteractiveFlag.all & ~InteractiveFlag.rotate,
                            ),
                            onMapReady: () {
                              _mapReady = true;
                              _fitVisibleLoop(stops);
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'id.funta.app',
                              maxZoom: 19,
                            ),
                            if (polylines.isNotEmpty)
                              PolylineLayer(polylines: polylines),
                            MarkerLayer(
                              markers: [
                                ..._buildOrderedGeoStopMarkers(stops, safeIdx),
                                _buildGeoHotelMarker(hotelPt),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_isLoadingPlans)
                        const Positioned(
                          top: 16,
                          left: 16,
                          child: _LoadingPillBadge(label: 'Loading route…'),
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

  List<Marker> _buildOrderedGeoStopMarkers(
    List<_FlatMapStop> stops,
    int selectedIdx,
  ) {
    final entries = <MapEntry<int, _FlatMapStop>>[
      for (int i = 0; i < stops.length; i++) MapEntry(i, stops[i]),
    ];
    entries.sort((a, b) => b.value.dayIndex.compareTo(a.value.dayIndex));

    final markers = <Marker>[];
    MapEntry<int, _FlatMapStop>? selectedEntry;
    for (final entry in entries) {
      final isSelected = !_isHotelSelected && entry.key == selectedIdx;
      if (isSelected) {
        selectedEntry = entry;
        continue;
      }
      markers.add(_buildStopMarker(entry.key, entry.value, isSelected: false));
    }
    if (selectedEntry != null) {
      markers.add(
        _buildStopMarker(
          selectedEntry.key,
          selectedEntry.value,
          isSelected: true,
        ),
      );
    }
    return markers;
  }

  Marker _buildStopMarker(
    int flatIdx,
    _FlatMapStop stop, {
    required bool isSelected,
  }) {
    return Marker(
      point: stop.geoPoint,
      width: 40,
      height: 40,
      alignment: Alignment.center,
      child: Semantics(
        button: true,
        label: 'Day ${stop.day} stop ${stop.num}: ${stop.name}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _isHotelSelected = false;
              _selectedFlatIdx = flatIdx;
            });
          },
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: isSelected ? 32 : 26,
              height: isSelected ? 32 : 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: stop.color,
                border: Border.all(
                  color: Colors.white,
                  width: 2.4,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: stop.color.withValues(alpha: 0.38),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ]
                    : [
                        BoxShadow(
                          color:
                              const Color(0xFF202033).withValues(alpha: 0.16),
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
    );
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
              width: _isHotelSelected ? 35 : 31,
              height: _isHotelSelected ? 35 : 31,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FuntaColors.onSurface,
                border: Border.all(
                  color: Colors.white,
                  width: 2.8,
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
                  fontSize: 12.5,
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

  Widget _buildStickyHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.96),
            border: Border(
              bottom: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.28),
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Transform.translate(
                            offset: const Offset(-6, 0),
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
                                  'Multi-Day Map View',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 22 / 16,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  '$_inferredCity · ${_transportMeta.headerLabel}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    height: 15 / 11.5,
                                    letterSpacing: 0.15,
                                    fontWeight: FontWeight.w600,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(6, 0),
                            child: _headerIconButton(
                              icon: Icons.edit_outlined,
                              color: FuntaColors.primary,
                              tooltip: 'Edit Trip',
                              onTap: _handleEdit,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildSegmentedDayTabs(),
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

  Widget _buildSegmentedDayTabs() {
    final bool useEqualWidth = _dayPlans.length <= 4;

    final tabs = <Widget>[
      _dayFilterTab(
        label: 'All Days',
        active: _selectedDayIndex == null,
        onTap: () => _selectFilter(null),
      ),
      for (int i = 0; i < _dayPlans.length; i++)
        _dayFilterTab(
          label: 'Day ${_dayPlans[i].day}',
          active: _selectedDayIndex == i,
          onTap: () => _selectFilter(i),
        ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: useEqualWidth
          ? Row(
              children: [
                for (final tab in tabs) Expanded(child: tab),
              ],
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < tabs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    tabs[i],
                  ],
                ],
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

  Widget _dayFilterTab({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: active ? FuntaColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: active ? FuntaColors.onPrimary : FuntaColors.onSurface,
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

  Widget _buildBottomInfoCard({
    required _FlatMapStop? selectedStop,
    required int totalStops,
  }) {
    final bool showHotel = _isHotelSelected || selectedStop == null;
    final mode = _transportMeta;

    final String imageAsset =
        showHotel ? _kFallbackHotelImage : selectedStop.imageAsset;
    final String badgeText = showHotel
        ? 'Base Hotel'
        : 'Day ${selectedStop.day} · #${selectedStop.num}';
    final String transportPillText = showHotel
        ? '${_dayPlans.length} day loops · ${mode.headerLabel}'
        : '${selectedStop.legMinutes}m ${mode.verb} • ${selectedStop.legDistKm.toStringAsFixed(1)} km';
    final String titleText = showHotel ? _shortHotelName : selectedStop.name;
    final String subtitleText = showHotel
        ? '$_hotelArea · Start & End'
        : '${selectedStop.area} · ${selectedStop.hours}';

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
            color: const Color(0xFF202033).withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 10),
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
                      letterSpacing: 0.2,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Tooltip(
                  message: 'Open route in Google Maps',
                  child: Material(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: _openGoogleMaps,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              mode.icon,
                              size: 12,
                              color: FuntaColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                transportPillText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  height: 13 / 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  titleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    height: 20 / 15.5,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    letterSpacing: 0.12,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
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
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: FuntaColors.primary,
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

class _LoadingPillBadge extends StatelessWidget {
  final String label;

  const _LoadingPillBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(999),
      elevation: 2,
      shadowColor: const Color(0x26202033),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: FuntaColors.primary,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
