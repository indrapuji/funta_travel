import 'package:material_ui/material_ui.dart';
import '../services/active_trip_progress_service.dart';
import '../services/location_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../utils/google_maps_route_launcher.dart';
import 'plan_first_trip_screen.dart';
import 'single_day_live_navigation_screen.dart';
import 'single_day_trip_completed_screen.dart';

class SingleDayStopItem {
  final String id;
  final String? guideKey;
  final String name;
  final String area;
  final String time;
  final String duration;
  final String openHours;
  final String transit;
  final String imageAsset;
  final Offset mapCoord;

  const SingleDayStopItem({
    required this.id,
    this.guideKey,
    required this.name,
    required this.area,
    required this.time,
    required this.duration,
    required this.openHours,
    required this.transit,
    required this.imageAsset,
    this.mapCoord = const Offset(185, 236),
  });
}

class _SingleTransitRide {
  final String line;
  final String route;
  final String fare;

  const _SingleTransitRide({
    required this.line,
    required this.route,
    required this.fare,
  });
}

class _SingleTransitGuide {
  final String? how;
  final String price;
  final String? transferNote;
  final List<_SingleTransitRide>? rides;

  const _SingleTransitGuide({
    this.how,
    required this.price,
    this.transferNote,
    this.rides,
  });
}

const Map<String, String> _kSingleStopFees = {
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

const Map<String, _SingleTransitGuide> _kSingleTransitGuides = {
  'monas': _SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'monas-alt': _SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Halte Thamrin → Monas',
    price: 'Rp 3.500',
  ),
  'istiqlal': _SingleTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Juanda',
    price: 'Rp 3.500',
  ),
  'istiqlal-alt': _SingleTransitGuide(
    how: 'Take TransJakarta Koridor 2 · Monas → Lap. Banteng',
    price: 'Rp 3.500',
  ),
  'cathedral': _SingleTransitGuide(
    how: 'Walk 3 min via Tunnel of Friendship · Juanda → Cathedral',
    price: 'Free',
  ),
  'kota-tua': _SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _SingleTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota Tua',
        fare: 'Included',
      ),
    ],
  ),
  'kota-tua-alt': _SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Juanda → Glodok',
    price: 'Rp 3.500',
  ),
  'glodok': _SingleTransitGuide(
    how: 'Take TransJakarta Koridor 1 · Kota Tua → Glodok',
    price: 'Rp 3.500',
  ),
  'museum-macan': _SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer at Halte Harmoni (walk 3 min)',
    rides: [
      _SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Glodok → Harmoni',
        fare: 'Rp 3.500',
      ),
      _SingleTransitRide(
        line: 'TransJakarta Koridor 3 / 8',
        route: 'Harmoni → Kebon Jeruk',
        fare: 'Included',
      ),
    ],
  ),
  'ancol': _SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Kota (walk 2 min)',
    rides: [
      _SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Kota',
        fare: 'Rp 3.500',
      ),
      _SingleTransitRide(
        line: 'TransJakarta Koridor 5',
        route: 'Kota → Ancol',
        fare: 'Included',
      ),
    ],
  ),
  'taman-mini': _SingleTransitGuide(
    price: 'Rp 8.500',
    transferNote: 'Transfer at Cawang Sentral (walk 4 min)',
    rides: [
      _SingleTransitRide(
        line: 'MRT Jakarta',
        route: 'Bundaran HI → Dukuh Atas',
        fare: 'Rp 5.000',
      ),
      _SingleTransitRide(
        line: 'TransJakarta Koridor 7D',
        route: 'Cawang → TMII Gate',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'ragunan': _SingleTransitGuide(
    how: 'Take TransJakarta Koridor 6 · Dukuh Atas → Ragunan',
    price: 'Rp 3.500',
  ),
  'gbk-senayan': _SingleTransitGuide(
    how: 'Take MRT Jakarta · Dukuh Atas → Istora Mandiri (GBK)',
    price: 'Rp 5.000',
  ),
  'pik-cove': _SingleTransitGuide(
    price: 'Rp 7.000',
    transferNote: 'Transfer at Halte Monas to PIK shuttle (walk 3 min)',
    rides: [
      _SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Senayan → Monas',
        fare: 'Rp 3.500',
      ),
      _SingleTransitRide(
        line: 'TransJakarta 1A',
        route: 'Monas → PIK Avenue',
        fare: 'Rp 3.500',
      ),
    ],
  ),
  'grand-indo': _SingleTransitGuide(
    price: 'Rp 3.500',
    transferNote: 'Free transfer inside Halte Harmoni (walk 3 min)',
    rides: [
      _SingleTransitRide(
        line: 'TransJakarta Koridor 2',
        route: 'Juanda → Harmoni',
        fare: 'Rp 3.500',
      ),
      _SingleTransitRide(
        line: 'TransJakarta Koridor 1',
        route: 'Harmoni → Bundaran HI',
        fare: 'Included',
      ),
    ],
  ),
  'grand-indo-alt': _SingleTransitGuide(
    how: 'Take MRT Jakarta · Bundaran HI → Istora Mandiri',
    price: 'Rp 6.000',
  ),
  'return': _SingleTransitGuide(
    how: 'Take TransJakarta / MRT · Last Stop → Bundaran HI',
    price: 'Rp 3.500',
  ),
};

const Map<String, int> _kDrivingParkingFees = {
  'monas': 10000,
  'istiqlal': 10000,
  'cathedral': 5000,
  'grand-indo': 15000,
  'return': 0,
};

const Map<String, int> _kDrivingLegMinutes = {
  'monas': 9,
  'istiqlal': 15,
  'cathedral': 9,
  'grand-indo': 13,
  'return': 13,
};

const List<SingleDayStopItem> _kDefaultSingleStops = [
  SingleDayStopItem(
    id: 'monas',
    name: 'Monas (National Monument)',
    area: 'Central Jakarta',
    time: '08:30 – 10:15',
    duration: '1h 45m',
    openHours: '08:00 – 16:00',
    transit: '10 min · 2.4 km',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    mapCoord: Offset(188, 182),
  ),
  SingleDayStopItem(
    id: 'istiqlal',
    name: 'Istiqlal Mosque & Cathedral',
    area: 'Lapangan Banteng',
    time: '10:30 – 12:15',
    duration: '1h 45m',
    openHours: '04:00 – 21:00',
    transit: '6 min · 1.4 km',
    imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
    mapCoord: Offset(215, 162),
  ),
  SingleDayStopItem(
    id: 'kota-tua',
    name: 'Kota Tua & Cafe Batavia',
    area: 'West Jakarta',
    time: '13:00 – 16:00',
    duration: '3h 00m',
    openHours: '08:00 – 21:00',
    transit: '18 min · 6.2 km',
    imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
    mapCoord: Offset(158, 108),
  ),
  SingleDayStopItem(
    id: 'grand-indo',
    name: 'Grand Indonesia & Bundaran HI',
    area: 'Thamrin · Central',
    time: '16:30 – 20:30',
    duration: '4h 00m',
    openHours: '10:00 – 22:00',
    transit: '16 min · 4.8 km',
    imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
    mapCoord: Offset(172, 262),
  ),
];

enum _ActiveTransportKey { walking, cycling, transit, driving }

class _ActiveTransportMeta {
  final _ActiveTransportKey key;
  final String headerTitle;
  final String heroLoopLabel;
  final String costSubtitle;
  final String costTileLabel;
  final IconData costTileIcon;
  final String connectorLabel;
  final IconData connectorIcon;

  const _ActiveTransportMeta({
    required this.key,
    required this.headerTitle,
    required this.heroLoopLabel,
    required this.costSubtitle,
    required this.costTileLabel,
    required this.costTileIcon,
    required this.connectorLabel,
    required this.connectorIcon,
  });
}

const Map<_ActiveTransportKey, _ActiveTransportMeta> _kActiveTransportMeta = {
  _ActiveTransportKey.walking: _ActiveTransportMeta(
    key: _ActiveTransportKey.walking,
    headerTitle: 'Active Walking Trip',
    heroLoopLabel: '1-Day Walking Loop',
    costSubtitle: 'Entry tickets · Free on foot',
    costTileLabel: 'Walking',
    costTileIcon: Icons.directions_walk_rounded,
    connectorLabel: 'Walking',
    connectorIcon: Icons.directions_walk_rounded,
  ),
  _ActiveTransportKey.cycling: _ActiveTransportMeta(
    key: _ActiveTransportKey.cycling,
    headerTitle: 'Active Cycling Trip',
    heroLoopLabel: '1-Day Cycling Loop',
    costSubtitle: 'Entry tickets · Free by bike',
    costTileLabel: 'Cycling',
    costTileIcon: Icons.directions_bike_rounded,
    connectorLabel: 'Cycling',
    connectorIcon: Icons.directions_bike_rounded,
  ),
  _ActiveTransportKey.transit: _ActiveTransportMeta(
    key: _ActiveTransportKey.transit,
    headerTitle: 'Active Transit Trip',
    heroLoopLabel: '1-Day Transit Loop',
    costSubtitle: 'Entry tickets + public transit',
    costTileLabel: 'Transit',
    costTileIcon: Icons.directions_transit_rounded,
    connectorLabel: 'Transit',
    connectorIcon: Icons.directions_transit_rounded,
  ),
  _ActiveTransportKey.driving: _ActiveTransportMeta(
    key: _ActiveTransportKey.driving,
    headerTitle: 'Active Drive Trip',
    heroLoopLabel: '1-Day Drive Loop',
    costSubtitle: 'Entry tickets + est. parking',
    costTileLabel: 'Parking',
    costTileIcon: Icons.local_parking_rounded,
    connectorLabel: 'Driving',
    connectorIcon: Icons.directions_car_rounded,
  ),
};

_ActiveTransportKey _resolveActiveTransport(String mode) {
  final m = mode.trim().toLowerCase();
  if (m.contains('walk') || m.contains('foot') || m.contains('jalan')) {
    return _ActiveTransportKey.walking;
  }
  if (m.contains('cycl') ||
      m.contains('bike') ||
      m.contains('bicycle') ||
      m.contains('sepeda')) {
    return _ActiveTransportKey.cycling;
  }
  if (m.contains('car') ||
      m.contains('drive') ||
      m.contains('driv') ||
      m.contains('rental') ||
      m.contains('mobil')) {
    return _ActiveTransportKey.driving;
  }
  return _ActiveTransportKey.transit;
}

String _legTimeForMode({
  required _ActiveTransportKey modeKey,
  required String stopKey,
  required int baseMinutes,
}) {
  switch (modeKey) {
    case _ActiveTransportKey.walking:
      return '${(baseMinutes * 2.2).round()} min';
    case _ActiveTransportKey.cycling:
      return '${(baseMinutes * 1.33).round()} min';
    case _ActiveTransportKey.driving:
      final mapped = _kDrivingLegMinutes[stopKey];
      return '${mapped ?? (baseMinutes * 0.9).round()} min';
    case _ActiveTransportKey.transit:
      return '$baseMinutes min';
  }
}

int _extractMinuteValue(String transitStr) {
  final match = RegExp(r'(\d+)').firstMatch(transitStr);
  return int.tryParse(match?.group(1) ?? '') ?? 10;
}

int _parseIdr(String? value) {
  if (value == null || RegExp(r'free', caseSensitive: false).hasMatch(value)) {
    return 0;
  }
  final digits = value.replaceAll(RegExp(r'[^\d]'), '');
  return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
}

String _formatIdr(int amount) {
  if (amount <= 0) return 'Free';
  final s = amount.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final posFromRight = s.length - i;
    buf.write(s[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buf.write('.');
    }
  }
  return 'Rp $buf';
}

class ActiveSingleDayTripScreen extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final String departureTime;
  final String returnTime;
  final String distLabel;
  final bool isCustom;
  final List<SingleDayStopItem> stops;
  final Set<String>? initialVisitedIds;
  final DateTime? tripDate;
  final VoidCallback? onBack;
  final VoidCallback? onSaveExit;
  final VoidCallback? onFinishTrip;

  const ActiveSingleDayTripScreen({
    super.key,
    this.tripName = 'Jakarta Day Trip',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.departureTime = '08:00',
    this.returnTime = '21:00',
    this.distLabel = '14.8 km',
    this.isCustom = false,
    this.stops = _kDefaultSingleStops,
    this.initialVisitedIds,
    this.tripDate,
    this.onBack,
    this.onSaveExit,
    this.onFinishTrip,
  });

  @override
  State<ActiveSingleDayTripScreen> createState() =>
      _ActiveSingleDayTripScreenState();
}

class _ActiveSingleDayTripScreenState extends State<ActiveSingleDayTripScreen> {
  final Set<String> _visitedIds = <String>{};
  late List<SingleDayStopItem> _activeStops;
  int _delayMin = 0;
  bool _justSaved = false;

  @override
  void initState() {
    super.initState();
    _activeStops = List<SingleDayStopItem>.from(widget.stops);
    if (widget.initialVisitedIds != null) {
      _visitedIds.addAll(widget.initialVisitedIds!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _persistProgress();
      }
    });
  }

  int get _effectiveWeekday =>
      widget.tripDate?.weekday ?? DateTime.now().weekday;

  int _parseDurationMin(String raw) {
    final s = raw.trim().toLowerCase();
    int total = 0;
    final hMatch = RegExp(r'(\d+)\s*h').firstMatch(s);
    final mMatch = RegExp(r'(\d+)\s*m').firstMatch(s);
    if (hMatch != null) total += (int.tryParse(hMatch.group(1)!) ?? 0) * 60;
    if (mMatch != null) total += int.tryParse(mMatch.group(1)!) ?? 0;
    if (total > 0) return total.clamp(20, 360);
    final numOnly = RegExp(r'(\d+)').firstMatch(s);
    if (numOnly != null) {
      final n = int.tryParse(numOnly.group(1)!) ?? 75;
      return (s.contains('hour') || s.contains('jam') || n <= 6) ? n * 60 : n;
    }
    return 75;
  }

  SmartDaySchedule _computeLiveSchedule() {
    final city = _inferredCity;
    final origin = SmartLoopService.resolveOriginCoords(widget.hotel, city);
    final baseDep =
        SmartLoopService.parseTimeMinutes(widget.departureTime) ?? (8 * 60);
    final effDep = (baseDep + _delayMin).clamp(5 * 60, 22 * 60);
    final legOverrides = <int>[
      for (int i = 0; i < _activeStops.length; i++)
        _extractMinuteValue(_legTimeForStop(i, false)),
      _extractMinuteValue(_legTimeForStop(_activeStops.length, true)),
    ];
    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      orderedStops: _activeStops
          .map(
            (s) => (
              id: s.id,
              name: s.name,
              coord: SmartLoopService.resolveStopCoords(
                s.guideKey ?? s.id,
                area: s.area,
                city: city,
              ),
              hours: s.openHours,
              durationMin: _parseDurationMin(s.duration),
            ),
          )
          .toList(),
      travelMode: widget.transport,
      departureMin: effDep,
      legMinsOverride: legOverrides,
      allowAutoShiftDeparture: false,
      tripWeekday: _effectiveWeekday,
      includeLunchBreak: true,
    );
  }

  void _shiftSchedule(int deltaMin) {
    setState(() {
      _delayMin = (_delayMin + deltaMin).clamp(-60, 240);
      _justSaved = true;
    });
  }

  void _resetScheduleShift() {
    if (_delayMin == 0) return;
    setState(() {
      _delayMin = 0;
    });
  }

  void _skipStopAt(int idx) {
    if (idx < 0 || idx >= _activeStops.length) return;
    final removed = _activeStops[idx];
    setState(() {
      _activeStops.removeAt(idx);
      _visitedIds.remove(removed.id);
      _justSaved = true;
    });
    _persistProgress();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Skipped ${removed.name}. Schedule updated live.'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) return;
              setState(() {
                final targetIdx = idx.clamp(0, _activeStops.length);
                _activeStops.insert(targetIdx, removed);
              });
              _persistProgress();
            },
          ),
        ),
      );
  }

  void _swapStopWithOpenAlt(int idx, SmartScheduledStop? scheduledStop) {
    if (idx < 0 || idx >= _activeStops.length) return;
    final oldStop = _activeStops[idx];
    final exclude = _activeStops.map((s) => s.id).toSet();
    final alt = SmartLoopService.suggestOpenAlternative(
      stopId: oldStop.id,
      city: _inferredCity,
      arrivalMin: scheduledStop?.arriveMin ?? (14 * 60),
      excludeIds: exclude,
    );
    if (alt == null) {
      _skipStopAt(idx);
      return;
    }
    final coord = SmartLoopService.resolveStopCoords(
      alt.id,
      area: alt.area,
      city: _inferredCity,
    );
    final replacement = SingleDayStopItem(
      id: alt.id,
      guideKey: alt.id,
      name: alt.name,
      area: alt.area,
      time: scheduledStop?.timeRange ?? oldStop.time,
      duration: SmartLoopService.formatDuration(alt.durationMin),
      openHours: SmartLoopService.resolveEffectiveHours(
        alt.name,
        alt.hours,
        // tripWeekday: _effectiveWeekday,
      ),
      transit: oldStop.transit,
      imageAsset: alt.imageAsset,
      mapCoord: Offset(coord.lat, coord.lng),
    );
    setState(() {
      _activeStops[idx] = replacement;
      _visitedIds.remove(oldStop.id);
      _justSaved = true;
    });
    _persistProgress();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Swapped ${oldStop.name} → ${alt.name} (open live).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _persistProgress() {
    final liveSched = _computeLiveSchedule();
    ActiveTripProgressService.instance.saveSingleDayProgress(
      tripName: widget.tripName,
      hotel: widget.hotel,
      transport: widget.transport,
      departureTime: liveSched.effectiveDepartureTime,
      returnTime: liveSched.returnTime,
      distLabel: widget.distLabel,
      isCustom: widget.isCustom,
      stops: _activeStops,
      visitedIds: _visitedIds,
    );
  }

  int get _doneCount =>
      _activeStops.where((s) => _visitedIds.contains(s.id)).length;

  bool get _allDone =>
      _activeStops.isNotEmpty && _doneCount == _activeStops.length;

  double get _progressRatio =>
      _activeStops.isEmpty ? 0 : _doneCount / _activeStops.length;

  int get _progressPct => (_progressRatio * 100).round();

  _ActiveTransportKey get _modeKey => _resolveActiveTransport(widget.transport);

  _ActiveTransportMeta get _modeMeta => _kActiveTransportMeta[_modeKey]!;

  String get _inferredCity => SmartLoopService.inferCityFromContext(
        hotel: widget.hotel,
        tripName: widget.tripName,
        stopIds: _activeStops.map((s) => s.guideKey ?? s.id).toList(),
      );

  String _stopFee(SingleDayStopItem stop) {
    final guideKey = stop.guideKey ?? stop.id;
    final curated = _kSingleStopFees[guideKey] ?? _kSingleStopFees[stop.id];
    if (curated != null) return curated;
    return SmartLoopService.formattedTicketFeeForStop(stop.id);
  }

  _SingleTransitGuide _guideForLeg({
    required int legIdx,
    required bool isReturn,
  }) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    if (isReturn) {
      final fromStop = _activeStops.isNotEmpty ? _activeStops.last : null;
      if (isJakarta) {
        return _kSingleTransitGuides['return']!;
      }
      final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
        fromId: fromStop?.id ?? 'return',
        toId: 'hotel',
        fromName: fromStop?.name ?? 'Last Stop',
        toName: widget.hotel,
        city: city,
      );
      return _SingleTransitGuide(
        how: dynamicGuide.how,
        price: dynamicGuide.price,
        transferNote: dynamicGuide.transferNote,
        rides: dynamicGuide.rides
            ?.map((r) =>
                _SingleTransitRide(line: r.line, route: r.route, fare: r.fare))
            .toList(),
      );
    }

    final stop = _activeStops[legIdx];
    final guideKey = stop.guideKey ?? stop.id;
    if (isJakarta && _kSingleTransitGuides.containsKey(guideKey)) {
      return _kSingleTransitGuides[guideKey]!;
    }
    final fromStop = legIdx > 0 ? _activeStops[legIdx - 1] : null;
    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromStop?.id ?? 'hotel',
      toId: stop.id,
      fromName: fromStop?.name ?? widget.hotel,
      toName: stop.name,
      city: city,
    );
    return _SingleTransitGuide(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map((r) =>
              _SingleTransitRide(line: r.line, route: r.route, fare: r.fare))
          .toList(),
    );
  }

  String _legTimeForStop(int legIdx, bool isReturn) {
    final city = _inferredCity;
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    if (isJakarta) {
      final stopKey = isReturn
          ? 'return'
          : (_activeStops[legIdx].guideKey ?? _activeStops[legIdx].id);
      return _legTimeForMode(
        modeKey: _modeKey,
        stopKey: stopKey,
        baseMinutes: isReturn
            ? 15
            : (_modeKey == _ActiveTransportKey.transit
                ? _extractMinuteValue(_activeStops[legIdx].transit)
                : (legIdx % 2 == 0 ? 10 : 15)),
      );
    }
    final origin = SmartLoopService.resolveOriginCoords(widget.hotel, city);
    final fromCoord = legIdx <= 0
        ? origin
        : SmartLoopService.resolveStopCoords(
            _activeStops[legIdx - 1].id,
            area: _activeStops[legIdx - 1].area,
            city: city,
          );
    final toCoord = isReturn
        ? origin
        : SmartLoopService.resolveStopCoords(
            _activeStops[legIdx].id,
            area: _activeStops[legIdx].area,
            city: city,
          );
    final km = FuntaLocationService.haversineDistanceKm(
          fromCoord.lat,
          fromCoord.lng,
          toCoord.lat,
          toCoord.lng,
        ) *
        1.28;
    final speed = SmartLoopService.speedKmhForMode(widget.transport);
    final mins = ((km / speed) * 60).round().clamp(5, 180);
    return '$mins min';
  }

  ({int tickets, int transport, int total}) _calcCost() {
    final city = _inferredCity;
    int tickets = 0;
    int transportCost = 0;
    for (int i = 0; i < _activeStops.length; i++) {
      final stop = _activeStops[i];
      final guideKey = stop.guideKey ?? stop.id;
      tickets += _parseIdr(_stopFee(stop));
      switch (_modeKey) {
        case _ActiveTransportKey.transit:
          final guide = _guideForLeg(legIdx: i, isReturn: false);
          transportCost += _parseIdr(guide.price);
          break;
        case _ActiveTransportKey.driving:
          transportCost += _kDrivingParkingFees[guideKey] ??
              SmartLoopService.parkingFeeIdrForStop(
                stop.id,
                city: city,
                travelMode: widget.transport,
              );
          break;
        case _ActiveTransportKey.cycling:
        case _ActiveTransportKey.walking:
          break;
      }
    }
    if (_modeKey == _ActiveTransportKey.transit) {
      transportCost += _parseIdr(
          _guideForLeg(legIdx: _activeStops.length, isReturn: true).price);
    }
    return (
      tickets: tickets,
      transport: transportCost,
      total: tickets + transportCost,
    );
  }

  void _openLiveRoute([int initialLegIdx = 0]) {
    final navStops = _activeStops
        .map(
          (s) => SingleDayNavStop(
            id: s.id,
            guideKey: s.guideKey ?? s.id,
            name: s.name,
          ),
        )
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => SingleDayLiveNavigationScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          distLabel: widget.distLabel,
          stops: navStops,
          initialLegIdx: initialLegIdx,
          isCustom: widget.isCustom,
          onBack: () => Navigator.of(routeCtx).pop(),
          onCheckInStop: (stopId) {
            setState(() {
              _visitedIds.add(stopId);
              _justSaved = true;
            });
            _persistProgress();
          },
          onFinishTrip: () {
            Navigator.of(routeCtx).pop();
            _handleFinishTrip();
          },
        ),
      ),
    );
  }

  int _nextUnvisitedLegIdx() {
    for (int i = 0; i < _activeStops.length; i++) {
      if (!_visitedIds.contains(_activeStops[i].id)) return i;
    }
    return _activeStops.length;
  }

  Future<void> _openGoogleMapsFullRoute() async {
    await launchGoogleMapsCircularRoute(
      context,
      hotel: widget.hotel,
      stops: _activeStops
          .map((s) => (id: s.guideKey ?? s.id, name: s.name))
          .toList(),
      transport: widget.transport,
      activeLegIdx: _nextUnvisitedLegIdx(),
      city: _inferredCity,
    );
  }

  Future<void> _openGoogleMapsLeg(int legIdx) async {
    if (_activeStops.isEmpty) {
      await _openGoogleMapsFullRoute();
      return;
    }
    final isReturn = legIdx >= _activeStops.length;
    final fromStop = legIdx <= 0 ? null : _activeStops[legIdx - 1];
    final toStop = isReturn ? null : _activeStops[legIdx];

    await launchGoogleMapsLeg(
      context,
      fromId: fromStop == null ? 'hotel' : (fromStop.guideKey ?? fromStop.id),
      fromName: fromStop == null ? widget.hotel : fromStop.name,
      toId: toStop == null ? 'hotel' : (toStop.guideKey ?? toStop.id),
      toName: toStop == null ? widget.hotel : toStop.name,
      transport: widget.transport,
      city: _inferredCity,
    );
  }

  void _handleSaveExit() {
    setState(() => _justSaved = true);
    _persistProgress();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content:
              Text('Progress saved. Resume anytime from Home or My Trips.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    if (widget.onSaveExit != null) {
      widget.onSaveExit!();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _handleFinishTrip() {
    setState(() => _justSaved = true);
    ActiveTripProgressService.instance.markSingleDayCompleted();
    final liveSched = _computeLiveSchedule();
    final completedStops = [
      for (int i = 0; i < _activeStops.length; i++)
        SingleDayCompletedStop(
          id: _activeStops[i].id,
          name: _activeStops[i].name,
          area: _activeStops[i].area,
          time: i < liveSched.stops.length
              ? liveSched.stops[i].timeRange
              : _activeStops[i].time,
          imageAsset: _activeStops[i].imageAsset,
        ),
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => SingleDayTripCompletedScreen(
          tripName: widget.tripName,
          hotel: widget.hotel,
          transport: widget.transport,
          distLabel: widget.distLabel,
          stops: completedStops,
          visitedIds: _visitedIds,
          isCustom: widget.isCustom,
          onBack: () {
            Navigator.of(routeCtx).pop();
            if (mounted) {
              _persistProgress();
            }
          },
          onMyTrips: () {
            Navigator.of(routeCtx).pop();
            if (widget.onFinishTrip != null) {
              widget.onFinishTrip!();
            } else {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
          onPlanNextTrip: () {
            if (widget.onFinishTrip != null) {
              Navigator.of(routeCtx).pop();
              widget.onFinishTrip!();
            } else {
              Navigator.of(routeCtx).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PlanFirstTripScreen(
                    isFirstTrip: false,
                    initialTripName: 'My Next Adventure',
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final cost = _calcCost();
    final modeMeta = _modeMeta;
    final showPublic = _modeKey == _ActiveTransportKey.transit;
    final liveSchedule = _computeLiveSchedule();
    final statusText = _justSaved
        ? 'Saved · Resume anytime'
        : _allDone
            ? 'All done · Auto-saved'
            : 'Auto-saved';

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
                          tooltip: 'Back to Itinerary',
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
                                '${widget.tripName} · Live',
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Live',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 132 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroCard(modeMeta),
                      const SizedBox(height: 16),
                      _buildCostSummaryCard(cost, modeMeta),
                      const SizedBox(height: 16),
                      _buildStartAnchor(liveSchedule),
                      const SizedBox(height: 12),
                      _buildLiveShiftBar(liveSchedule),
                      const SizedBox(height: 18),

                      // Section Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Today's Check-In Stops",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_allDone) {
                                  _visitedIds.clear();
                                } else {
                                  for (final s in _activeStops) {
                                    _visitedIds.add(s.id);
                                  }
                                }
                                _justSaved = true;
                              });
                              _persistProgress();
                            },
                            child: Text(
                              _allDone ? 'Reset All' : 'Mark All Done',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Checklist Stops + Connectors
                      for (int i = 0; i < _activeStops.length; i++) ...[
                        _buildTransitConnector(
                          labelText: i == 0
                              ? 'Stay → Stop 1'
                              : 'Stop $i → Stop ${i + 1}',
                          timeText: _legTimeForStop(i, false),
                          guide: _guideForLeg(legIdx: i, isReturn: false),
                          isWalkLeg: showPublic &&
                              ((_activeStops[i].guideKey ??
                                          _activeStops[i].id) ==
                                      'cathedral' ||
                                  (_activeStops[i].id == 'dest_jkt_13')),
                          showPublic: showPublic,
                          modeMeta: modeMeta,
                        ),
                        const SizedBox(height: 10),
                        _buildStopCard(
                          i,
                          _activeStops[i],
                          i < liveSchedule.stops.length
                              ? liveSchedule.stops[i]
                              : null,
                        ),
                        if (liveSchedule.lunchAfterStopIndex == i &&
                            liveSchedule.lunchStartMin != null) ...[
                          const SizedBox(height: 10),
                          _buildLiveLunchCard(liveSchedule),
                        ],
                        const SizedBox(height: 10),
                      ],

                      _buildTransitConnector(
                        labelText: 'Stop ${_activeStops.length} → Return',
                        timeText: _legTimeForStop(_activeStops.length, true),
                        guide: _guideForLeg(
                          legIdx: _activeStops.length,
                          isReturn: true,
                        ),
                        isWalkLeg: false,
                        showPublic: showPublic,
                        modeMeta: modeMeta,
                      ),
                      const SizedBox(height: 12),
                      _buildReturnAnchor(liveSchedule),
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
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottomInset),
              decoration: BoxDecoration(
                color: FuntaColors.surface.withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '$_doneCount of ${_activeStops.length} stops visited',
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_done_rounded,
                            size: 14,
                            color: FuntaColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statusText,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildFooterChipButton(
                        icon: Icons.pause_circle_outline_rounded,
                        label: 'Save & Exit',
                        bgColor: FuntaColors.surfaceContainerLow,
                        iconColor: FuntaColors.onSurfaceVariant,
                        onTap: _handleSaveExit,
                      ),
                      const SizedBox(width: 6),
                      _buildFooterChipButton(
                        icon: Icons.map_outlined,
                        label: 'Route Map',
                        bgColor: FuntaColors.surfaceContainerLowest,
                        iconColor: FuntaColors.primary,
                        onTap: () => _openLiveRoute(),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _handleFinishTrip,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FuntaColors.primaryContainer,
                            foregroundColor: FuntaColors.onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 11,
                            ),
                            shape: const StadiumBorder(),
                            elevation: 4,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  'Finish Trip',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.check_circle_rounded, size: 17),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(_ActiveTransportMeta modeMeta) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14202033),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    const Icon(
                      Icons.route_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      modeMeta.heroLoopLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$_doneCount / ${_activeStops.length} Visited',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Enjoy your ${widget.tripName}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.trip_origin_rounded,
                size: 16,
                color: FuntaColors.onPrimary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Circular from ${widget.hotel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Route Progress',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                ),
              ),
              Text(
                '$_progressPct%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: _progressRatio,
              minHeight: 8,
              backgroundColor: const Color(0x4D0E006A),
              valueColor: const AlwaysStoppedAnimation<Color>(
                FuntaColors.tertiaryFixedDim,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMetricTile('${_activeStops.length} Stops', '1-Day Loop'),
              const SizedBox(width: 8),
              _buildMetricTile(
                '$_doneCount / ${_activeStops.length}',
                'Stops Done',
              ),
              const SizedBox(width: 8),
              _buildMetricTile(widget.distLabel, 'Total Loop'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0x400E006A),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: FuntaColors.onPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummaryCard(
    ({int tickets, int transport, int total}) cost,
    _ActiveTransportMeta modeMeta,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 19,
                  color: FuntaColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estimated Trip Cost',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      modeMeta.costSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatIdr(cost.total),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  const Text(
                    'TRIP EST.',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurfaceVariant,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildCostMiniTile(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Tickets',
                  amount: _formatIdr(cost.tickets),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCostMiniTile(
                  icon: modeMeta.costTileIcon,
                  label: modeMeta.costTileLabel,
                  amount: _formatIdr(cost.transport),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCostMiniTile({
    required IconData icon,
    required String label,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: FuntaColors.primary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartAnchor(SmartDaySchedule liveSchedule) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.hotel_rounded,
              size: 19,
              color: FuntaColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _delayMin == 0
                      ? 'DEPART ${liveSchedule.effectiveDepartureTime}'
                      : 'DEPART ${liveSchedule.effectiveDepartureTime} (${_delayMin > 0 ? '+$_delayMin' : _delayMin}m)',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  widget.hotel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: _openGoogleMapsFullRoute,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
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
    );
  }

  Widget _buildLiveShiftBar(SmartDaySchedule liveSchedule) {
    int riskCount = 0;
    for (int i = 0;
        i < _activeStops.length && i < liveSchedule.stops.length;
        i++) {
      if (_visitedIds.contains(_activeStops[i].id)) continue;
      final st = liveSchedule.stops[i];
      final margin = SmartLoopService.closingMarginMinutes(
        st.effectiveHours,
        st.arriveMin,
      );
      if (st.closedOnDate ||
          st.arrivedClosed ||
          (margin != null && margin < 45)) {
        riskCount++;
      }
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: riskCount > 0
            ? const Color(0xFFFFFBEB)
            : FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: riskCount > 0
              ? const Color(0xFFF59E0B).withValues(alpha: 0.45)
              : FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                riskCount > 0
                    ? Icons.warning_amber_rounded
                    : Icons.update_rounded,
                size: 16,
                color: riskCount > 0
                    ? const Color(0xFFB45309)
                    : FuntaColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  riskCount > 0
                      ? '$riskCount upcoming stop(s) near closing or closed — swap or skip below'
                      : (_delayMin == 0
                          ? 'Live ETA Sync · Running on time (Return ${liveSchedule.returnTime})'
                          : 'Live ETA Shifted ${_delayMin > 0 ? '+$_delayMin' : _delayMin}m · Return ${liveSchedule.returnTime}'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: riskCount > 0
                        ? const Color(0xFF92400E)
                        : FuntaColors.onSurface,
                  ),
                ),
              ),
              if (_delayMin != 0)
                GestureDetector(
                  onTap: _resetScheduleShift,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _shiftChip('-15m', () => _shiftSchedule(-15)),
              const SizedBox(width: 6),
              _shiftChip('+15m Delay', () => _shiftSchedule(15)),
              const SizedBox(width: 6),
              _shiftChip('+30m Delay', () => _shiftSchedule(30)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shiftChip(String label, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveLunchCard(SmartDaySchedule schedule) {
    final startMin = schedule.lunchStartMin ?? (12 * 60);
    final endMin = startMin + schedule.lunchDurationMin;
    final window =
        '${SmartLoopService.formatMinutesAsTime(startMin)} – ${SmartLoopService.formatMinutesAsTime(endMin)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              size: 16,
              color: Color(0xFFB45309),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LUNCH BREAK · $window',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB45309),
                  ),
                ),
                Text(
                  schedule.lunchNote ??
                      'Flexible midday dining break near route',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnAnchor(SmartDaySchedule liveSchedule) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FuntaColors.tertiaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.flag_rounded,
              size: 19,
              color: FuntaColors.onTertiaryFixed,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RETURN LOOP · ${liveSchedule.returnTime}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.tertiaryContainer,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  'Back at ${widget.hotel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => _openGoogleMapsLeg(_activeStops.length),
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Directions',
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
    );
  }

  Widget _buildTransitConnector({
    required String labelText,
    required String timeText,
    required _SingleTransitGuide guide,
    required bool isWalkLeg,
    required bool showPublic,
    required _ActiveTransportMeta modeMeta,
  }) {
    final icon =
        isWalkLeg ? Icons.directions_walk_rounded : modeMeta.connectorIcon;
    final rides = guide.rides;

    Widget card;
    if (showPublic && rides != null && rides.length > 1) {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.swap_calls_rounded,
                        size: 12,
                        color: FuntaColors.onPrimaryFixedVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${rides.length} Rides · ${rides.length - 1} Transfer',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFarePill(guide.price),
                    const SizedBox(width: 6),
                    _buildTimePill(timeText),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (int rIdx = 0; rIdx < rides.length; rIdx++) ...[
              if (rIdx > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 22, top: 3, bottom: 3),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sync_alt_rounded,
                        size: 13,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          guide.transferNote ?? 'Transfer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.only(top: 1),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: FuntaColors.primaryFixed,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${rIdx + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimaryFixedVariant,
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
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          Text(
                            rides[rIdx].route,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: rides[rIdx].fare == 'Included'
                            ? FuntaColors.primaryFixed.withValues(alpha: 0.8)
                            : FuntaColors.tertiaryFixed.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        rides[rIdx].fare,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: rides[rIdx].fare == 'Included'
                              ? FuntaColors.onPrimaryFixedVariant
                              : FuntaColors.onTertiaryFixed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    } else if (showPublic) {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: FuntaColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    labelText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _buildFarePill(guide.price),
                const SizedBox(width: 6),
                Text(
                  timeText,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              guide.how ?? '',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    } else {
      card = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: FuntaColors.primary),
            const SizedBox(width: 6),
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                  children: [
                    TextSpan(text: labelText),
                    TextSpan(
                      text: ' · ${modeMeta.connectorLabel}',
                      style: const TextStyle(color: FuntaColors.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              timeText,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 2,
              margin: const EdgeInsets.symmetric(vertical: 2),
              color: FuntaColors.primary.withValues(alpha: 0.3),
            ),
            const SizedBox(width: 10),
            Expanded(child: card),
          ],
        ),
      ),
    );
  }

  Widget _buildFarePill(String price) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FuntaColors.tertiaryFixed.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        price,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onTertiaryFixed,
        ),
      ),
    );
  }

  Widget _buildTimePill(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FuntaColors.primaryFixed,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        time,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onPrimaryFixedVariant,
        ),
      ),
    );
  }

  Widget _buildStopCard(
    int idx,
    SingleDayStopItem stop,
    SmartScheduledStop? scheduledStop,
  ) {
    final isDone = _visitedIds.contains(stop.id);
    final feeStr = _stopFee(stop);
    final feeLabel = feeStr == 'Free' ? 'Free Entry' : 'Entry $feeStr';
    final liveTime = scheduledStop?.timeRange ?? stop.time;
    final liveHours =
        (scheduledStop != null && scheduledStop.effectiveHours.isNotEmpty)
            ? scheduledStop.effectiveHours
            : stop.openHours;
    final margin = scheduledStop != null
        ? SmartLoopService.closingMarginMinutes(
            liveHours,
            scheduledStop.arriveMin,
          )
        : null;
    final isClosedOrLate = !isDone &&
        scheduledStop != null &&
        (scheduledStop.closedOnDate || scheduledStop.arrivedClosed);
    final isTightClosing = !isDone &&
        !isClosedOrLate &&
        margin != null &&
        margin >= 0 &&
        margin < 45;
    final hasTimingAlert = isClosedOrLate || isTightClosing;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDone
            ? FuntaColors.surfaceContainerLow
            : FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: hasTimingAlert
              ? const Color(0xFFF59E0B).withValues(alpha: 0.6)
              : (isDone
                  ? FuntaColors.primary.withValues(alpha: 0.3)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.2)),
        ),
        boxShadow: isDone
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F202033),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isDone ? FuntaColors.primary : FuntaColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  isDone ? '✓' : '${idx + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isDone
                        ? FuntaColors.onPrimary
                        : FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$liveTime · ${stop.duration}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: hasTimingAlert
                        ? const Color(0xFFB45309)
                        : (isDone
                            ? FuntaColors.primary
                            : FuntaColors.onSurface),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDone
                      ? FuntaColors.primaryFixed
                      : (hasTimingAlert
                          ? const Color(0xFFFEF3C7)
                          : FuntaColors.surfaceContainer),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isDone
                      ? 'Visited'
                      : (isClosedOrLate
                          ? (scheduledStop.closedOnDate
                              ? 'Closed Today'
                              : 'Closed at ETA')
                          : (isTightClosing ? 'Closing Soon' : 'Upcoming')),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isDone
                        ? FuntaColors.onPrimaryFixedVariant
                        : (hasTimingAlert
                            ? const Color(0xFF92400E)
                            : FuntaColors.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(
                opacity: isDone ? 0.8 : 1.0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    stop.imageAsset,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 80,
                      height: 80,
                      color: FuntaColors.surfaceContainer,
                      child: const Icon(
                        Icons.place_rounded,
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
                  children: [
                    Text(
                      stop.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                        height: 1.25,
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor:
                            FuntaColors.primary.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stop.area} · Open $liveHours',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 12,
                            color: FuntaColors.onPrimaryFixedVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            feeLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Material(
                          color: isDone
                              ? FuntaColors.primary
                              : FuntaColors.primaryFixed,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                if (isDone) {
                                  _visitedIds.remove(stop.id);
                                } else {
                                  _visitedIds.add(stop.id);
                                }
                                _justSaved = true;
                              });
                              _persistProgress();
                            },
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 14,
                                    color: isDone
                                        ? FuntaColors.onPrimary
                                        : FuntaColors.onPrimaryFixedVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isDone ? 'Visited' : 'Check In',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDone
                                          ? FuntaColors.onPrimary
                                          : FuntaColors.onPrimaryFixedVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Material(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => _openGoogleMapsLeg(idx),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.directions_rounded,
                                    size: 14,
                                    color: FuntaColors.primary,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Directions',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (!isDone)
                          Material(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: () => _skipStopAt(idx),
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                child: Text(
                                  'Skip',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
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
          if (hasTimingAlert) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: Color(0xFF92400E),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      scheduledStop?.adjustmentNote ??
                          'Only ${margin ?? 0}m left before closing ($liveHours).',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: () => _swapStopWithOpenAlt(idx, scheduledStop),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB45309),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Swap Open Alt',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooterChipButton({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: FuntaColors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
