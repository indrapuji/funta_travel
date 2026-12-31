import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import '../widgets/live_loop_map_card.dart';
import '../widgets/common/funta_card.dart';
import '../widgets/common/funta_toast.dart';
import '../widgets/trip/proximity_checkin_dialog.dart';

class SingleDayNavStop {
  final String id;
  final String? guideKey;
  final String name;
  final String? area;
  final String? imageAsset;
  final String? duration;

  const SingleDayNavStop({
    required this.id,
    this.guideKey,
    required this.name,
    this.area,
    this.imageAsset,
    this.duration,
  });
}

class _NavTransitRide {
  final String line;
  final String route;
  final String fare;

  const _NavTransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class _NavTransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<_NavTransitRide>? rides;

  const _NavTransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

class _RouteNode {
  final String id;
  final String? guideKey;
  final String label;
  final Offset coord;
  final String name;

  const _RouteNode({
    required this.id,
    this.guideKey,
    required this.label,
    required this.coord,
    required this.name,
  });
}

class _RouteLeg {
  final int idx;
  final _RouteNode from;
  final _RouteNode to;
  final int mins;
  final bool isReturn;

  const _RouteLeg({
    required this.idx,
    required this.from,
    required this.to,
    required this.mins,
    required this.isReturn,
  });
}

const Map<String, ({Offset coord, String name})> _kNavDefaultCoords = {
  'hotel': (coord: Offset(175, 205), name: 'Thamrin Skyline Hotel'),
  'monas': (coord: Offset(185, 128), name: 'Monas (National Monument)'),
  'monas-alt': (coord: Offset(162, 142), name: 'National Museum of Indonesia'),
  'istiqlal': (coord: Offset(224, 114), name: 'Istiqlal Mosque & Cathedral'),
  'istiqlal-alt': (coord: Offset(230, 142), name: 'Lapangan Banteng Park'),
  'cathedral': (coord: Offset(230, 124), name: 'Jakarta Cathedral'),
  'kota-tua': (coord: Offset(118, 68), name: 'Kota Tua & Cafe Batavia'),
  'kota-tua-alt': (coord: Offset(135, 94), name: 'Glodok Chinatown Culinary'),
  'glodok': (coord: Offset(160, 96), name: 'Glodok Chinatown'),
  'museum-macan': (coord: Offset(82, 154), name: 'Museum MACAN'),
  'ancol': (coord: Offset(232, 56), name: 'Ancol Dreamland'),
  'taman-mini': (coord: Offset(298, 248), name: 'Taman Mini Indonesia'),
  'ragunan': (coord: Offset(192, 266), name: 'Ragunan Zoo & Park'),
  'gbk-senayan': (coord: Offset(142, 218), name: 'Senayan & GBK Park'),
  'pik-cove': (coord: Offset(74, 52), name: 'PIK Avenue & Cove'),
  'grand-indo': (
    coord: Offset(168, 226),
    name: 'Grand Indonesia & Bundaran HI'
  ),
  'grand-indo-alt': (coord: Offset(132, 256), name: 'SCBD District & Ashta'),
};

const List<SingleDayNavStop> _kFallbackNavStops = [
  SingleDayNavStop(
    id: 'monas',
    name: 'Monas (National Monument)',
    area: 'Central Jakarta',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    duration: '1h 45m',
  ),
  SingleDayNavStop(
    id: 'istiqlal',
    name: 'Istiqlal Mosque & Cathedral',
    area: 'Lapangan Banteng',
    imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
    duration: '1h 45m',
  ),
  SingleDayNavStop(
    id: 'kota-tua',
    name: 'Kota Tua & Cafe Batavia',
    area: 'West Jakarta',
    imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
    duration: '3h 00m',
  ),
  SingleDayNavStop(
    id: 'grand-indo',
    name: 'Grand Indonesia & Bundaran HI',
    area: 'Thamrin · Central',
    imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
    duration: '4h 00m',
  ),
];

const Map<String, String> _kNavStopFees = {
  'monas': 'Rp 15.000',
  'monas-alt': 'Free',
  'istiqlal': 'Free',
  'istiqlal-alt': 'Free',
  'cathedral': 'Free',
  'kota-tua': 'Rp 5.000',
  'kota-tua-alt': 'Free',
  'glodok': 'Free',
  'museum-macan': 'Rp 70.000',
  'ancol': 'Rp 30.000',
  'taman-mini': 'Rp 35.000',
  'ragunan': 'Rp 4.000',
  'gbk-senayan': 'Free',
  'pik-cove': 'Free',
  'grand-indo': 'Free',
  'grand-indo-alt': 'Free',
};

const Map<String, _NavTransitGuide> _kNavTransitGuides = {
  'monas': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'monas-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'istiqlal-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'cathedral': _NavTransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'kota-tua': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota Tua',
        fare: 'Included',
      ),
    ],
  ),
  'kota-tua-alt': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Juanda → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'museum-macan': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'ancol': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': _NavTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _NavTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'ragunan': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'gbk-senayan': _NavTransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': _NavTransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'grand-indo': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Bundaran HI',
    price: 'Rp 3.500',
  ),
  'grand-indo-alt': _NavTransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'return': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 / MRT → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const Map<String, _NavTransitGuide> _kCustomNavTransitGuides = {
  'grand-indo': _NavTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _NavTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _NavTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'kota-tua': _NavTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Thamrin → Kota Tua',
    price: 'Rp 3.500',
  ),
  'return': _NavTransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

enum _LiveNavTransportKey { driving, walking, cycling, transit }

class _LiveNavTransportMeta {
  final _LiveNavTransportKey key;
  final String headerTitle;
  final String loopLabel;
  final IconData pillIcon;
  final String viaLabel;
  final String legsSuffix;

  const _LiveNavTransportMeta({
    required this.key,
    required this.headerTitle,
    required this.loopLabel,
    required this.pillIcon,
    required this.viaLabel,
    required this.legsSuffix,
  });
}

const Map<_LiveNavTransportKey, _LiveNavTransportMeta> _kLiveNavTransportMeta =
    {
  _LiveNavTransportKey.driving: _LiveNavTransportMeta(
    key: _LiveNavTransportKey.driving,
    headerTitle: 'Live Drive Navigation',
    loopLabel: 'Drive Loop',
    pillIcon: Icons.directions_car_rounded,
    viaLabel: 'Driving',
    legsSuffix: 'Driving',
  ),
  _LiveNavTransportKey.walking: _LiveNavTransportMeta(
    key: _LiveNavTransportKey.walking,
    headerTitle: 'Live Walking Navigation',
    loopLabel: 'Walking Loop',
    pillIcon: Icons.directions_walk_rounded,
    viaLabel: 'Walking',
    legsSuffix: 'Walking',
  ),
  _LiveNavTransportKey.cycling: _LiveNavTransportMeta(
    key: _LiveNavTransportKey.cycling,
    headerTitle: 'Live Cycling Navigation',
    loopLabel: 'Cycling Loop',
    pillIcon: Icons.directions_bike_rounded,
    viaLabel: 'Cycling',
    legsSuffix: 'Cycling',
  ),
  _LiveNavTransportKey.transit: _LiveNavTransportMeta(
    key: _LiveNavTransportKey.transit,
    headerTitle: 'Live Transit Navigation',
    loopLabel: 'Transit Loop',
    pillIcon: Icons.navigation_rounded,
    viaLabel: 'Public Transportation',
    legsSuffix: 'Public Transportation',
  ),
};

_LiveNavTransportKey _resolveLiveNavTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') ||
      m.contains('foot') ||
      m.contains('jalan') ||
      m.contains('pedestrian')) {
    return _LiveNavTransportKey.walking;
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return _LiveNavTransportKey.cycling;
  }
  if (m.contains('transit') ||
      m.contains('public') ||
      m.contains('mrt') ||
      m.contains('transjakarta') ||
      m.contains('bus') ||
      m.contains('train') ||
      m.contains('rail') ||
      m.contains('krl') ||
      m.contains('lrt') ||
      m.contains('commuter') ||
      m.contains('shuttle')) {
    return _LiveNavTransportKey.transit;
  }
  if (m.contains('driv') ||
      RegExp(r'\bcar\b').hasMatch(m) ||
      m.contains('rental') ||
      m.contains('mobil') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek') ||
      m.contains('ride')) {
    return _LiveNavTransportKey.driving;
  }
  return _LiveNavTransportKey.transit;
}

int _legMinutesForNavMode(int baseMins, _LiveNavTransportKey modeKey) {
  switch (modeKey) {
    case _LiveNavTransportKey.driving:
      return math.max(4, (baseMins * 0.8).round());
    case _LiveNavTransportKey.walking:
      return math.max(10, (baseMins * 2.2).round());
    case _LiveNavTransportKey.cycling:
      return math.max(6, (baseMins * 1.33).round());
    case _LiveNavTransportKey.transit:
      return baseMins;
  }
}

class SingleDayLiveNavigationScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final String distLabel;
  final List<SingleDayNavStop> stops;
  final int initialLegIdx;
  final Set<String>? initialVisitedIds;
  final bool isCustom;
  final VoidCallback? onBack;
  final void Function(String stopId)? onCheckInStop;
  final VoidCallback? onFinishTrip;

  const SingleDayLiveNavigationScreen({
    super.key,
    this.tripName = 'Jakarta Day Trip',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.distLabel = '14.8 km',
    this.stops = _kFallbackNavStops,
    this.initialLegIdx = 0,
    this.initialVisitedIds,
    this.isCustom = false,
    this.onBack,
    this.onCheckInStop,
    this.onFinishTrip,
  });

  @override
  State<SingleDayLiveNavigationScreen> createState() =>
      _SingleDayLiveNavigationScreenState();
}

class _SingleDayLiveNavigationScreenState
    extends State<SingleDayLiveNavigationScreen> {
  late int _activeLegIdx;
  StreamSubscription<FuntaLivePosition>? _gpsSub;
  FuntaLivePosition? _livePosition;
  bool _isGpsActive = false;
  bool _isRequestingGps = false;
  bool _isShowingProximityDialog = false;
  final Set<String> _visitedIds = <String>{};
  final Set<String> _promptedProximityIds = <String>{};

  @override
  void initState() {
    super.initState();
    _activeLegIdx = widget.initialLegIdx < 0 ? 0 : widget.initialLegIdx;
    if (widget.initialVisitedIds != null) {
      _visitedIds.addAll(widget.initialVisitedIds!);
    }
    _initLiveGpsIfPermitted();
  }

  @override
  void dispose() {
    _gpsSub?.cancel();
    super.dispose();
  }

  Future<void> _initLiveGpsIfPermitted() async {
    final granted = await FuntaLocationService.instance.hasActivePermission();
    if (!mounted || !granted) return;
    _startLiveGpsStream(requestPermission: false);
  }

  void _startLiveGpsStream({required bool requestPermission}) {
    _gpsSub?.cancel();
    if (mounted) {
      setState(() => _isGpsActive = true);
    }
    _gpsSub = FuntaLocationService.instance
        .watchLivePosition(
          distanceFilterMeters: 15,
          requestPermissionIfNeeded: requestPermission,
        )
        .listen(
          (pos) {
            if (!mounted) return;
            setState(() {
              _livePosition = pos;
              _isGpsActive = true;
            });
            _evaluateProximity(pos);
          },
          onDone: () {
            if (!mounted) return;
            setState(() {
              _isGpsActive = _livePosition != null;
            });
          },
        );
  }

  Future<void> _enableOrRefreshGps() async {
    if (_isRequestingGps) return;
    setState(() => _isRequestingGps = true);
    final result = await FuntaLocationService.instance.getCurrentLocation();
    if (!mounted) return;
    setState(() => _isRequestingGps = false);
    if (result.isSuccess && result.location != null) {
      final live = FuntaLocationService.instance.lastLivePosition ??
          FuntaLivePosition(
            latitude: result.location!.latitude,
            longitude: result.location!.longitude,
            accuracyMeters: result.location!.accuracyMeters ?? 25.0,
            timestamp: DateTime.now(),
          );
      setState(() {
        _livePosition = live;
        _isGpsActive = true;
      });
      _startLiveGpsStream(requestPermission: false);
      _evaluateProximity(live);
    } else {
      showFuntaToast(context, result.message);
    }
  }

  double? _distanceMetersToNode(_RouteNode node) {
    final pos = _livePosition;
    if (pos == null) return null;
    final city = _inferredCity;
    final coord = node.id == 'hotel'
        ? SmartLoopService.resolveOriginCoords(widget.hotel, city)
        : SmartLoopService.resolveStopCoords(
            node.guideKey ?? node.id,
            city: city,
          );
    return FuntaLocationService.distanceMeters(
      pos.latitude,
      pos.longitude,
      coord.lat,
      coord.lng,
    );
  }

  void _evaluateProximity(FuntaLivePosition pos) {
    final activeStops =
        widget.stops.isNotEmpty ? widget.stops : _kFallbackNavStops;
    final city = _inferredCity;

    SingleDayNavStop? nearestStop;
    double nearestDist = double.infinity;

    for (final stop in activeStops) {
      final coord = SmartLoopService.resolveStopCoords(
        stop.guideKey ?? stop.id,
        city: city,
      );
      final meters = FuntaLocationService.distanceMeters(
        pos.latitude,
        pos.longitude,
        coord.lat,
        coord.lng,
      );
      if (meters > FuntaLocationService.rearmRadiusMeters) {
        _promptedProximityIds.remove(stop.id);
      }
      if (!_visitedIds.contains(stop.id) && meters < nearestDist) {
        nearestDist = meters;
        nearestStop = stop;
      }
    }

    if (nearestStop != null &&
        nearestDist <= FuntaLocationService.checkInRadiusMeters &&
        !_isShowingProximityDialog &&
        !_promptedProximityIds.contains(nearestStop.id)) {
      unawaited(_promptProximityCheckIn(nearestStop, nearestDist));
    }
  }

  Future<void> _promptProximityCheckIn(
    SingleDayNavStop stop,
    double distMeters,
  ) async {
    if (!mounted ||
        _isShowingProximityDialog ||
        _visitedIds.contains(stop.id)) {
      return;
    }
    _isShowingProximityDialog = true;
    _promptedProximityIds.add(stop.id);
    final activeStops =
        widget.stops.isNotEmpty ? widget.stops : _kFallbackNavStops;
    final stopIdx = activeStops.indexWhere((s) => s.id == stop.id);
    final resolvedStop = stopIdx >= 0 ? activeStops[stopIdx] : stop;
    final resolvedArea = (resolvedStop.area ?? '').trim().isNotEmpty
        ? resolvedStop.area!.trim()
        : _inferredCity;
    final confirmed = await showFuntaProximityCheckInDialog(
      context,
      stopName: resolvedStop.name,
      area: resolvedArea,
      distanceMeters: distMeters,
      imageAsset: resolvedStop.imageAsset,
      durationLabel: resolvedStop.duration,
      stopNumber: stopIdx >= 0 ? stopIdx + 1 : null,
      totalStops: activeStops.length,
      dayNumber: 1,
    );
    _isShowingProximityDialog = false;
    if (!mounted || !confirmed) return;
    setState(() {
      _visitedIds.add(stop.id);
      final totalLegs =
          (widget.stops.isNotEmpty ? widget.stops.length : _kFallbackNavStops.length) + 1;
      if (_activeLegIdx + 1 < totalLegs) {
        _activeLegIdx = _activeLegIdx + 1;
      }
    });
    widget.onCheckInStop?.call(stop.id);
    showFuntaToast(context, 'Check-in berhasil di ${stop.name}!');
  }

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        tripName: widget.tripName,
        stopIds: widget.stops.map((s) => s.guideKey ?? s.id).toList(),
      );

  _LiveNavTransportKey get _modeKey =>
      _resolveLiveNavTransport(widget.transport);

  _LiveNavTransportMeta get _modeMeta => _kLiveNavTransportMeta[_modeKey]!;

  ({List<_RouteNode> nodes, List<_RouteLeg> legs}) _buildRoute() {
    final activeStops =
        widget.stops.isNotEmpty ? widget.stops : _kFallbackNavStops;
    final city = _inferredCity;
    final originGeo = SmartLoopService.resolveOriginCoords(widget.hotel, city);

    final nodes = <_RouteNode>[
      _RouteNode(
        id: 'hotel',
        label: 'Start',
        coord: const Offset(175, 205),
        name: widget.hotel,
      ),
      for (int i = 0; i < activeStops.length; i++)
        _RouteNode(
          id: activeStops[i].id,
          guideKey: activeStops[i].guideKey ?? activeStops[i].id,
          label: '${i + 1}',
          coord: (_kNavDefaultCoords[
                          activeStops[i].guideKey ?? activeStops[i].id] ??
                      _kNavDefaultCoords[activeStops[i].id])
                  ?.coord ??
              const Offset(185, 165),
          name: activeStops[i].name,
        ),
      _RouteNode(
        id: 'hotel',
        label: 'End',
        coord: const Offset(175, 205),
        name: widget.hotel,
      ),
    ];

    final modeKey = _modeKey;
    final speedKmh = SmartLoopService.speedKmhForMode(widget.transport);
    final legs = <_RouteLeg>[];
    for (int i = 0; i < nodes.length - 1; i++) {
      final from = nodes[i];
      final to = nodes[i + 1];
      final fromExact = from.id == 'hotel'
          ? originGeo
          : SmartLoopService.exactCoordForId(from.guideKey ?? from.id);
      final toExact = to.id == 'hotel'
          ? originGeo
          : SmartLoopService.exactCoordForId(to.guideKey ?? to.id);

      final int mins;
      if (fromExact != null && toExact != null) {
        final km = FuntaLocationService.haversineDistanceKm(
              fromExact.lat,
              fromExact.lng,
              toExact.lat,
              toExact.lng,
            ) *
            1.28;
        mins = ((km / speedKmh) * 60).round().clamp(4, 180);
      } else {
        final dx = to.coord.dx - from.coord.dx;
        final dy = to.coord.dy - from.coord.dy;
        final km = math.max(1.2, math.sqrt(dx * dx + dy * dy) / 28);
        final baseMins = math.max(6, (km * 3.2).round());
        mins = _legMinutesForNavMode(baseMins, modeKey);
      }
      legs.add(
        _RouteLeg(
          idx: i,
          from: from,
          to: to,
          mins: mins,
          isReturn: i == nodes.length - 2,
        ),
      );
    }
    return (nodes: nodes, legs: legs);
  }

  _NavTransitGuide _getLegGuide(_RouteLeg leg) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);

    if (leg.isReturn) {
      if (isJakarta) {
        return widget.isCustom
            ? _kCustomNavTransitGuides['return']!
            : _kNavTransitGuides['return']!;
      }
      final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
        fromId: leg.from.id,
        toId: 'hotel',
        fromName: leg.from.name,
        toName: widget.hotel,
        city: city,
      );
      return _NavTransitGuide(
        how: dynamicGuide.how,
        price: dynamicGuide.price,
        transferNote: dynamicGuide.transferNote,
        rides: dynamicGuide.rides
            ?.map(
              (r) =>
                  _NavTransitRide(line: r.line, route: r.route, fare: r.fare),
            )
            .toList(),
      );
    }
    final key = leg.to.guideKey ?? leg.to.id;
    if (isJakarta) {
      if (widget.isCustom) {
        if (_kCustomNavTransitGuides.containsKey(key)) {
          return _kCustomNavTransitGuides[key]!;
        }
        if (_kCustomNavTransitGuides.containsKey(leg.to.id)) {
          return _kCustomNavTransitGuides[leg.to.id]!;
        }
      }
      final curated = _kNavTransitGuides[key] ?? _kNavTransitGuides[leg.to.id];
      if (curated != null) return curated;
    }

    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: leg.from.id,
      toId: leg.to.id,
      fromName: leg.from.name,
      toName: leg.to.name,
      city: city,
    );
    return _NavTransitGuide(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map(
            (r) => _NavTransitRide(line: r.line, route: r.route, fare: r.fare),
          )
          .toList(),
    );
  }

  String _getLegSummaryText(_NavTransitGuide guide) {
    final rides = guide.rides;
    if (rides != null && rides.length > 1) {
      final names = rides
          .map((r) => r.line.replaceAll('TransJakarta ', 'TJ '))
          .join(' → ');
      return '${rides.length} rides · $names';
    }
    return guide.how ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final route = _buildRoute();
    final legs = route.legs;
    final nodes = route.nodes;
    final safeLegIdx =
        legs.isEmpty ? 0 : _activeLegIdx.clamp(0, legs.length - 1);
    final cur = legs[safeLegIdx];
    final modeMeta = _modeMeta;
    final showPublic = modeMeta.key == _LiveNavTransportKey.transit;
    final curGuide = _getLegGuide(cur);
    String? curEntryFee;
    if (!cur.isReturn && cur.to.id != 'hotel') {
      final feeKey = cur.to.guideKey ?? cur.to.id;
      if (widget.isCustom && feeKey == 'kota-tua') {
        curEntryFee = 'Free';
      } else {
        curEntryFee = _kNavStopFees[feeKey] ??
            _kNavStopFees[cur.to.id] ??
            SmartLoopService.formattedTicketFeeForStop(cur.to.id);
      }
    }

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Header
              Container(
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: widget.onBack ??
                              () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 22,
                            color: FuntaColors.onSurface,
                          ),
                          tooltip: 'Back to Active Trip',
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                modeMeta.headerTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                '${widget.tripName} · ${modeMeta.loopLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Builder(
                          builder: (context) {
                            final targetDist = _distanceMetersToNode(cur.to);
                            final isTargetStop =
                                !cur.isReturn && cur.to.id != 'hotel';
                            final isStopVisited = isTargetStop &&
                                _visitedIds.contains(cur.to.id);
                            final isNearby = isTargetStop &&
                                !isStopVisited &&
                                targetDist != null &&
                                targetDist <=
                                    FuntaLocationService.checkInRadiusMeters;
                            final String badgeLabel;
                            if (_isRequestingGps) {
                              badgeLabel = 'GPS...';
                            } else if (isNearby) {
                              badgeLabel =
                                  'Dekat · ${FuntaLocationService.formatDistanceMeters(targetDist)}';
                            } else if (_isGpsActive && targetDist != null) {
                              badgeLabel =
                                  'GPS · ${FuntaLocationService.formatDistanceMeters(targetDist)}';
                            } else if (_isGpsActive) {
                              badgeLabel = 'GPS Live';
                            } else {
                              badgeLabel = 'GPS Off';
                            }
                            return Material(
                              color: isNearby
                                  ? FuntaColors.emeraldSurface
                                  : (_isGpsActive
                                      ? FuntaColors.primaryFixed
                                      : FuntaColors.surfaceContainerLow),
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                onTap: () {
                                  if (isNearby) {
                                    final activeStops = widget.stops.isNotEmpty
                                        ? widget.stops
                                        : _kFallbackNavStops;
                                    final matchedStop = activeStops
                                        .cast<SingleDayNavStop?>()
                                        .firstWhere(
                                          (s) => s?.id == cur.to.id,
                                          orElse: () => null,
                                        );
                                    _promptProximityCheckIn(
                                      matchedStop ??
                                          SingleDayNavStop(
                                            id: cur.to.id,
                                            guideKey: cur.to.guideKey,
                                            name: cur.to.name,
                                          ),
                                      targetDist,
                                    );
                                  } else {
                                    _enableOrRefreshGps();
                                  }
                                },
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isNearby
                                            ? Icons.where_to_vote_rounded
                                            : (_isGpsActive
                                                ? Icons.gps_fixed_rounded
                                                : Icons.gps_not_fixed_rounded),
                                        size: 13,
                                        color: isNearby
                                            ? FuntaColors.emeraldInk
                                            : (_isGpsActive
                                                ? FuntaColors.onPrimaryFixedVariant
                                                : FuntaColors.onSurfaceVariant),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        badgeLabel,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isNearby
                                              ? FuntaColors.emeraldInk
                                              : (_isGpsActive
                                                  ? FuntaColors
                                                      .onPrimaryFixedVariant
                                                  : FuntaColors
                                                      .onSurfaceVariant),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 110 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildMapCard(nodes, legs, safeLegIdx, modeMeta),
                      const SizedBox(height: 16),
                      Builder(
                        builder: (context) {
                          final liveDistMeters =
                              _distanceMetersToNode(cur.to);
                          final isNearby = !cur.isReturn &&
                              cur.to.id != 'hotel' &&
                              !_visitedIds.contains(cur.to.id) &&
                              liveDistMeters != null &&
                              liveDistMeters <=
                                  FuntaLocationService.checkInRadiusMeters;
                          return _buildGuidanceCard(
                            cur: cur,
                            legsCount: legs.length,
                            legIdx: safeLegIdx,
                            modeMeta: modeMeta,
                            showPublic: showPublic,
                            guide: curGuide,
                            entryFee: curEntryFee,
                            liveDistMeters: liveDistMeters,
                            onPromptNearbyCheckIn: isNearby
                                ? () {
                                    final activeStops = widget.stops.isNotEmpty
                                        ? widget.stops
                                        : _kFallbackNavStops;
                                    final matchedStop = activeStops
                                        .cast<SingleDayNavStop?>()
                                        .firstWhere(
                                          (s) => s?.id == cur.to.id,
                                          orElse: () => null,
                                        );
                                    _promptProximityCheckIn(
                                      matchedStop ??
                                          SingleDayNavStop(
                                            id: cur.to.id,
                                            guideKey: cur.to.guideKey,
                                            name: cur.to.name,
                                          ),
                                      liveDistMeters,
                                    );
                                  }
                                : null,
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Circular Route Legs',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            '${legs.length} legs · ${modeMeta.legsSuffix}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (int i = 0; i < legs.length; i++) ...[
                        _buildLegRow(
                          leg: legs[i],
                          isCurrent: i == safeLegIdx,
                          showPublic: showPublic,
                          guide: _getLegGuide(legs[i]),
                          onTap: () => setState(() => _activeLegIdx = i),
                        ),
                        if (i != legs.length - 1) const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
              decoration: BoxDecoration(
                color: FuntaColors.surface.withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Material(
                    color: FuntaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: widget.onBack ??
                          () => Navigator.of(context).maybePop(),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 18,
                              color: FuntaColors.onSurface,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Checklist',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (cur.isReturn) {
                          widget.onFinishTrip?.call();
                          return;
                        }
                        if (cur.to.id != 'hotel') {
                          widget.onCheckInStop?.call(cur.to.id);
                        }
                        if (widget.onBack != null) {
                          widget.onBack!();
                        } else {
                          Navigator.of(context).maybePop();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FuntaColors.primaryContainer,
                        foregroundColor: FuntaColors.onPrimaryContainer,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: const StadiumBorder(),
                        elevation: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              cur.isReturn
                                  ? 'Finish Route · View Recap'
                                  : 'Arrived at Stop ${cur.to.label} · Check In',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.check_circle_rounded, size: 19),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapCard(
    List<_RouteNode> nodes,
    List<_RouteLeg> legs,
    int activeLegIdx,
    _LiveNavTransportMeta modeMeta,
  ) {
    final stops = nodes
        .where((n) => n.id != 'hotel')
        .map(
          (n) => FuntaLiveLoopMapStop(
            id: n.guideKey ?? n.id,
            label: n.label,
            name: n.name,
          ),
        )
        .toList();

    return FuntaLiveLoopMapCard(
      badgeLabel: '${modeMeta.loopLabel} · ${widget.distLabel}',
      hotel: widget.hotel,
      transport: widget.transport,
      stops: stops,
      activeLegIdx: activeLegIdx,
      onSelectLeg: (legIdx) => setState(() => _activeLegIdx = legIdx),
    );
  }

  Widget _buildGuidanceCard({
    required _RouteLeg cur,
    required int legsCount,
    required int legIdx,
    required _LiveNavTransportMeta modeMeta,
    required bool showPublic,
    required _NavTransitGuide guide,
    required String? entryFee,
    double? liveDistMeters,
    VoidCallback? onPromptNearbyCheckIn,
  }) {
    final rides = guide.rides;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: FuntaShadows.hero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      modeMeta.pillIcon,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Leg ${legIdx + 1} of $legsCount',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                showPublic
                    ? '${guide.price} · ${cur.mins} min'
                    : '${cur.mins} min',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${cur.from.name} → ${cur.to.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onPrimary,
                    height: 1.25,
                  ),
                ),
              ),
              if (entryFee != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Entry: $entryFee',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (liveDistMeters != null) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onPromptNearbyCheckIn,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: onPromptNearbyCheckIn != null
                      ? FuntaColors.emeraldSurface
                      : FuntaColors.surfaceContainerLowest
                          .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      onPromptNearbyCheckIn != null
                          ? Icons.where_to_vote_rounded
                          : Icons.my_location_rounded,
                      size: 14,
                      color: onPromptNearbyCheckIn != null
                          ? FuntaColors.emeraldInk
                          : FuntaColors.onPrimary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        onPromptNearbyCheckIn != null
                            ? 'Sudah di sekitar tujuan (~${FuntaLocationService.formatDistanceMeters(liveDistMeters)}) · Tap Check In'
                            : 'Jarak GPS ke tujuan: ${FuntaLocationService.formatDistanceMeters(liveDistMeters)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: onPromptNearbyCheckIn != null
                              ? FuntaColors.emeraldInk
                              : FuntaColors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          if (showPublic && rides != null && rides.length > 1) ...[
            Text(
              '${rides.length}-step transit · ${guide.transferNote ?? 'Transfer along route'}',
              style: TextStyle(
                fontSize: 13,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 8),
            for (int rIdx = 0; rIdx < rides.length; rIdx++) ...[
              if (rIdx > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 22, top: 3, bottom: 3),
                  child: Row(
                    children: [
                      Icon(
                        Icons.sync_alt_rounded,
                        size: 13,
                        color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          guide.transferNote ?? 'Transfer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FuntaColors.onPrimary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${rIdx + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rides[rIdx].line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimary,
                            ),
                          ),
                          Text(
                            rides[rIdx].route,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  FuntaColors.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: rides[rIdx].fare == 'Included'
                            ? FuntaColors.surfaceContainerLowest
                                .withValues(alpha: 0.2)
                            : FuntaColors.tertiaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        rides[rIdx].fare,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: rides[rIdx].fare == 'Included'
                              ? FuntaColors.onPrimary
                              : FuntaColors.onTertiaryFixed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else
            Text(
              showPublic
                  ? (guide.how ?? '')
                  : (cur.isReturn
                      ? 'Final circular leg back to ${widget.hotel} (${cur.mins} min via ${modeMeta.viaLabel}).'
                      : 'Head toward ${cur.to.name} (${cur.mins} min via ${modeMeta.viaLabel}).'),
              style: TextStyle(
                fontSize: 13,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
              ),
            ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: () => launchGoogleMapsLeg(
                  context,
                  fromId: cur.from.guideKey ?? cur.from.id,
                  fromName: cur.from.name,
                  toId: cur.to.guideKey ?? cur.to.id,
                  toName: cur.to.name,
                  transport: widget.transport,
                  city: _inferredCity,
                ),
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.directions_rounded,
                        size: 16,
                        color: FuntaColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Open in Google Maps',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Material(
                color: const Color(0x4D0E006A),
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => setState(
                    () => _activeLegIdx = (legIdx - 1 + legsCount) % legsCount,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 16,
                          color: FuntaColors.onPrimary,
                        ),
                        SizedBox(width: 2),
                        Text(
                          'Prev Leg',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Material(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => setState(
                    () => _activeLegIdx = (legIdx + 1) % legsCount,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Next Leg',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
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
    );
  }

  Widget _buildLegRow({
    required _RouteLeg leg,
    required bool isCurrent,
    required bool showPublic,
    required _NavTransitGuide guide,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isCurrent
          ? FuntaColors.primaryFixed.withValues(alpha: 0.5)
          : FuntaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCurrent
                  ? FuntaColors.primary.withValues(alpha: 0.4)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? FuntaColors.primary
                      : FuntaColors.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${leg.idx + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isCurrent
                        ? FuntaColors.onPrimary
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${leg.from.name} → ${leg.to.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      showPublic
                          ? _getLegSummaryText(guide)
                          : (leg.isReturn
                              ? 'Return circular leg'
                              : 'Stop ${leg.to.label}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (showPublic) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FuntaColors.tertiaryFixed.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    guide.price,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.onTertiaryFixed,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                '${leg.mins}m',
                style: const TextStyle(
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
}
