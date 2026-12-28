import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../network/mock_rest_server.dart';
import '../repositories/auth_trip_repository.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_skeleton.dart';
import '../widgets/home_bottom_nav.dart';
import 'active_multi_day_trip_screen.dart';
import 'active_single_day_trip_screen.dart';
import 'explore_destinations_screen.dart';
import 'login_screen.dart';
import 'multi_day_create_trip_screen.dart';
import 'multi_day_itinerary_result_screen.dart';
import 'picked_for_you_screen.dart';
import 'plan_first_trip_screen.dart';
import 'single_day_choose_destinations_screen.dart';
import 'single_day_create_trip_screen.dart';
import 'single_day_itinerary_result_screen.dart';

class MyTripsScreen extends StatefulWidget {
  final bool showBottomNav;
  final bool isGuest;
  final String? authToken;
  final AuthTripRepository? repository;
  final VoidCallback? onTripsChanged;
  final VoidCallback? onBackHome;
  final VoidCallback? onOpenExploreTab;
  final VoidCallback? onOpenProfileTab;

  const MyTripsScreen({
    super.key,
    this.showBottomNav = true,
    this.isGuest = true,
    this.authToken,
    this.repository,
    this.onTripsChanged,
    this.onBackHome,
    this.onOpenExploreTab,
    this.onOpenProfileTab,
  });

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

enum _TripTab { upcoming, completed, saved }

const Color _kIndigoAccent = Color(0xFF564CF7);

class _TripEmptyCopy {
  final String imageAsset;
  final IconData? kickerIcon;
  final String kicker;
  final String title;
  final String description;
  final String primaryLabel;
  final IconData primaryIcon;
  final IconData? secondaryIcon;
  final String secondaryLabel;

  const _TripEmptyCopy({
    required this.imageAsset,
    this.kickerIcon,
    required this.kicker,
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.primaryIcon,
    this.secondaryIcon,
    required this.secondaryLabel,
  });
}

class _FeaturedRouteData {
  final String id;
  final String title;
  final String origin;
  final String kicker;
  final String durationLabel;
  final String stopsValue;
  final String stopsCaption;
  final String distanceValue;
  final String distanceCaption;
  final String costValue;
  final String costCaption;
  final String transitLabel;
  final String imageAsset;
  final String city;
  final String hotelFull;
  final String transport;
  final int totalDays;
  final bool isMulti;
  final bool isCustom;
  final List<String> stopIds;

  const _FeaturedRouteData({
    required this.id,
    required this.title,
    required this.origin,
    required this.kicker,
    required this.durationLabel,
    required this.stopsValue,
    required this.stopsCaption,
    required this.distanceValue,
    required this.distanceCaption,
    required this.costValue,
    required this.costCaption,
    required this.transitLabel,
    required this.imageAsset,
    this.city = 'Jakarta, Indonesia',
    this.hotelFull = 'Thamrin Skyline Hotel, Jakarta',
    this.transport = 'Public Transportation',
    this.totalDays = 3,
    this.isMulti = true,
    this.isCustom = false,
    this.stopIds = const [],
  });
}

class _CompletedSnapshotRecord {
  final String id;
  final String tripName;
  final String hotel;
  final String typeLabel;
  final String stopsValue;
  final String distanceValue;
  final String dateLabel;
  final String imageAsset;
  final bool isCustom;
  final bool isMulti;
  final int totalDays;
  final int completedAtMs;
  final MultiDayProgressSnapshot? multiDay;
  final SingleDayProgressSnapshot? singleDay;

  const _CompletedSnapshotRecord({
    required this.id,
    required this.tripName,
    required this.hotel,
    required this.typeLabel,
    required this.stopsValue,
    required this.distanceValue,
    required this.dateLabel,
    required this.imageAsset,
    required this.isCustom,
    required this.isMulti,
    required this.totalDays,
    required this.completedAtMs,
    this.multiDay,
    this.singleDay,
  });
}

class _SavedCircularFlowData {
  final String id;
  final String title;
  final String origin;
  final String durationShort;
  final String statsLabel;
  final String metaLabel;
  final String imageAsset;
  final bool isCustom;
  final bool isMulti;
  final int totalDays;
  final String? destination;
  final String? hotelFull;
  final String? transport;
  final String? departureTime;
  final String? returnTime;
  final List<String> stopIds;
  final SavedTripSnapshot? savedSnapshot;

  const _SavedCircularFlowData({
    required this.id,
    required this.title,
    required this.origin,
    required this.durationShort,
    required this.statsLabel,
    required this.metaLabel,
    required this.imageAsset,
    required this.isCustom,
    required this.isMulti,
    required this.totalDays,
    this.destination,
    this.hotelFull,
    this.transport,
    this.departureTime,
    this.returnTime,
    this.stopIds = const [],
    this.savedSnapshot,
  });
}

const Map<_TripTab, _TripEmptyCopy> _emptyCopyByTab = {
  _TripTab.upcoming: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_empty_state.png',
    kicker: 'Ready for Adventure',
    title: 'No trips planned yet',
    description:
        'Plan a 1-day or multi-day circular route starting and ending at your hotel — Picked For You or built from scratch.',
    primaryLabel: 'Plan Your First Trip',
    primaryIcon: Icons.add_circle_rounded,
    secondaryIcon: Icons.explore_outlined,
    secondaryLabel: 'Explore Popular Destinations',
  ),
  _TripTab.completed: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_completed_empty_state.png',
    kickerIcon: Icons.flag_rounded,
    kicker: 'Your Travel History',
    title: 'No completed trips yet',
    description:
        'Once you finish an upcoming circular route, your completed stops and trip summary will appear here.',
    primaryLabel: 'Plan Your First Trip',
    primaryIcon: Icons.add_circle_rounded,
    secondaryIcon: Icons.event_available_rounded,
    secondaryLabel: 'View Upcoming Trips',
  ),
  _TripTab.saved: _TripEmptyCopy(
    imageAsset: 'assets/images/trips_saved_empty_state.png',
    kickerIcon: Icons.bookmark_rounded,
    kicker: 'Drafts & Inspiration',
    title: 'No saved trips yet',
    description:
        'Bookmark circular routes and draft itineraries while exploring so you can customize or start them anytime.',
    primaryLabel: 'Explore Routes & Places',
    primaryIcon: Icons.explore_outlined,
    secondaryIcon: Icons.add_circle_rounded,
    secondaryLabel: 'Create a New Trip',
  ),
};

const List<String> _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatShortDate(int timestampMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final month = _shortMonths[(dt.month - 1).clamp(0, 11)];
  return '$month ${dt.day}';
}

const List<String> _kPresetCityFilters = [
  'All Cities',
  'Jakarta',
  'Denpasar',
  'Bandung',
  'Yogyakarta',
  'Surabaya',
];

class _MyTripsScreenState extends State<MyTripsScreen> {
  _TripTab _activeTab = _TripTab.upcoming;
  List<TripModel> _trips = const [];
  List<Map<String, dynamic>> _rawPresets = const [];
  String _selectedPresetCity = 'All Cities';
  _FeaturedRouteData? _featuredRoute;
  _FeaturedRouteData? _savedFeaturedRoute;
  List<_SavedCircularFlowData> _savedCircularFlows = const [];
  final Set<String> _savedRouteIds = <String>{};
  bool _isLoading = false;
  bool _isOpeningPreset = false;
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
    _syncDefaultSavedRoutesForSession();
    _loadRoutePresets();
    if (_hasActiveSession) {
      _loadTrips();
    }
  }

  _FeaturedRouteData _toFeatured(Map<String, dynamic> p) {
    final days = (p['duration_days'] as num?)?.toInt() ?? 1;
    final stops = (p['stops_count'] as num?)?.toInt() ?? 0;
    final distKm = (p['distance_km'] as num?)?.toDouble() ?? 0.0;
    final hotelFull = (p['hotel'] as String? ?? 'Jakarta, Indonesia').trim();
    final hotelShort = hotelFull.split(',').first.trim();
    final transport = (p['transport'] as String? ?? 'Public Transit').trim();
    final city = (p['city'] as String? ?? 'Jakarta, Indonesia').trim();
    final isCustom = p['is_custom'] == true;
    final rawIds = p['stop_ids'];
    final stopIds =
        rawIds is List ? rawIds.whereType<String>().toList() : const <String>[];
    return _FeaturedRouteData(
      id: (p['id'] as String?) ?? '',
      title: (p['title'] as String?) ?? '',
      origin: hotelShort,
      kicker: (p['kicker'] as String?) ?? 'Picked For You',
      durationLabel: '$days-Day Loop',
      stopsValue: '$stops Stops',
      stopsCaption: 'Top Picks',
      distanceValue: '${distKm.toStringAsFixed(1)} km',
      distanceCaption: 'Shortest Loop',
      costValue: (p['estimated_cost_label'] as String?) ?? 'Custom',
      costCaption: 'Est. Cost',
      transitLabel: '$transport · Ready',
      imageAsset: (p['image_asset'] as String?) ?? _coverAssetForCity(city),
      city: city,
      hotelFull: hotelFull,
      transport: transport,
      totalDays: days,
      isMulti: days > 1,
      isCustom: isCustom,
      stopIds: stopIds,
    );
  }

  _SavedCircularFlowData _toFlow(Map<String, dynamic> p) {
    final days = (p['duration_days'] as num?)?.toInt() ?? 1;
    final stops = (p['stops_count'] as num?)?.toInt() ?? 0;
    final distKm = (p['distance_km'] as num?)?.toDouble() ?? 0.0;
    final isCustom = p['is_custom'] == true;
    final city = (p['city'] as String?) ?? 'Jakarta, Indonesia';
    final hotelFull = (p['hotel'] as String?) ?? city;
    final hotelShort = hotelFull.split(',').first.trim();
    final transport = (p['transport'] as String?) ?? 'Public Transit';
    final costLabel = (p['estimated_cost_label'] as String?) ?? 'Custom';
    final rawIds = p['stop_ids'];
    final stopIds =
        rawIds is List ? rawIds.whereType<String>().toList() : const <String>[];
    return _SavedCircularFlowData(
      id: (p['id'] as String?) ?? '',
      title: (p['title'] as String?) ?? '',
      origin: hotelShort,
      durationShort: days == 1 ? '1 Day' : '$days Days',
      statsLabel: '$stops Stops · ${distKm.toStringAsFixed(1)} km',
      metaLabel: isCustom
          ? 'Build From Scratch · ${_shortTransportLabel(transport)}'
          : 'Est. $costLabel · ${_shortTransportLabel(transport)}',
      imageAsset: (p['image_asset'] as String?) ?? _coverAssetForCity(city),
      isCustom: isCustom,
      isMulti: days > 1,
      totalDays: days,
      destination: city,
      hotelFull: hotelFull,
      transport: transport,
      stopIds: stopIds,
    );
  }

  bool _matchesSelectedCity(String rawCityOrHotel) {
    if (_selectedPresetCity == 'All Cities') return true;
    return rawCityOrHotel
        .toLowerCase()
        .contains(_selectedPresetCity.toLowerCase());
  }

  void _rebuildPresetViews() {
    final matching = _rawPresets.where((p) {
      final city = (p['city'] as String?) ?? '';
      return _matchesSelectedCity(city);
    }).toList();

    _FeaturedRouteData? featured;
    _FeaturedRouteData? savedHero;
    final flows = <_SavedCircularFlowData>[];

    for (final preset in matching) {
      final id = (preset['id'] as String?) ?? '';
      if (_selectedPresetCity == 'All Cities') {
        if (id == 'preset_jkt_adventure_3d') {
          featured = _toFeatured(preset);
        } else if (id == 'preset_jkt_waterfront_3d') {
          savedHero = _toFeatured(preset);
        } else if (id != 'preset_jkt_day_picked') {
          flows.add(_toFlow(preset));
        }
      } else {
        featured ??= _toFeatured(preset);
        if (savedHero == null && id != featured.id) {
          savedHero = _toFeatured(preset);
        } else if (id != featured.id) {
          flows.add(_toFlow(preset));
        }
      }
    }
    featured ??= _rawPresets.isNotEmpty ? _toFeatured(_rawPresets.first) : null;
    savedHero ??= matching.isNotEmpty ? _toFeatured(matching.first) : null;

    _featuredRoute = featured;
    _savedFeaturedRoute = savedHero;
    _savedCircularFlows = flows;
  }

  Future<void> _loadRoutePresets() async {
    try {
      final rawPresets = await FuntaApiRepository.instance.fetchRoutePresets();
      if (!mounted) return;
      setState(() {
        _rawPresets = rawPresets;
        _rebuildPresetViews();
      });
    } catch (_) {
      // Leave templates hidden if presets fail to load.
    }
  }

  @override
  void didUpdateWidget(covariant MyTripsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isGuest != oldWidget.isGuest ||
        widget.authToken != oldWidget.authToken) {
      _syncDefaultSavedRoutesForSession();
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

  void _syncDefaultSavedRoutesForSession() {
    if (!widget.isGuest && widget.authToken == MockRestServer.tokenWithTrips) {
      _savedRouteIds.addAll(const [
        'preset_jkt_waterfront_3d',
        'preset_jkt_heritage_1d',
        'preset_jkt_custom_3d',
        'preset_ygj_2d_picked',
        'preset_dps_2d_picked',
        'preset_bdg_1d_picked',
        'preset_sby_1d_picked',
      ]);
    } else {
      _savedRouteIds.clear();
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
        _errorMessage = 'Failed to load trips from server.';
        _isLoading = false;
      });
    }
  }

  List<TripModel> _tripsForTab(_TripTab tab) {
    return _trips.where((t) {
      final s = t.status.toLowerCase();
      return switch (tab) {
        _TripTab.completed => s == 'completed',
        _TripTab.saved => s == 'draft' || s == 'saved',
        _TripTab.upcoming => s != 'completed' && s != 'draft' && s != 'saved',
      };
    }).toList();
  }

  List<_CompletedSnapshotRecord> _completedSnapshotsFromService() {
    final service = ActiveTripProgressService.instance;
    final list = <_CompletedSnapshotRecord>[];
    final multi = service.multiDaySnapshot;
    if (multi != null && multi.isCompleted) {
      final isCustom = multi.isCustomTrip;
      final stopsCount =
          multi.totalStops > 0 ? multi.totalStops : (isCustom ? 12 : 8);
      list.add(
        _CompletedSnapshotRecord(
          id: 'completed-multi',
          tripName: multi.tripName,
          hotel: multi.hotel,
          typeLabel: '${multi.dayCount}-Day Loop',
          stopsValue: '$stopsCount Stops',
          distanceValue: isCustom ? '71.6 km' : '42.5 km',
          dateLabel: multi.savedAtMs > 0
              ? _formatShortDate(multi.savedAtMs)
              : 'Recently Completed',
          imageAsset: isCustom
              ? 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg'
              : 'assets/images/jakarta_adventure_trip.jpg',
          isCustom: isCustom,
          isMulti: true,
          totalDays: multi.dayCount > 0 ? multi.dayCount : 3,
          completedAtMs: multi.savedAtMs,
          multiDay: multi,
        ),
      );
    }
    final single = service.singleDaySnapshot;
    if (single != null && single.isCompleted) {
      final isCustom = single.isCustom;
      final stopsCount = single.totalStops > 0 ? single.totalStops : 4;
      final dist = single.distLabel.trim().isNotEmpty
          ? single.distLabel.trim()
          : (isCustom ? '14.2 km' : '14.8 km');
      list.add(
        _CompletedSnapshotRecord(
          id: 'completed-single',
          tripName: single.tripName,
          hotel: single.hotel,
          typeLabel: '1-Day Loop',
          stopsValue: '$stopsCount Stops',
          distanceValue: dist,
          dateLabel: single.savedAtMs > 0
              ? _formatShortDate(single.savedAtMs)
              : 'Recently Completed',
          imageAsset: isCustom
              ? 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg'
              : 'assets/images/dest_monas_jakarta_1797582601392.jpg',
          isCustom: isCustom,
          isMulti: false,
          totalDays: 1,
          completedAtMs: single.savedAtMs,
          singleDay: single,
        ),
      );
    }
    list.sort((a, b) => b.completedAtMs.compareTo(a.completedAtMs));
    return list;
  }

  bool get _isSavedFeaturedVisible =>
      _savedFeaturedRoute != null &&
      _savedRouteIds.contains(_savedFeaturedRoute!.id);

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  void _openExplore() {
    if (widget.onOpenExploreTab != null) {
      widget.onOpenExploreTab!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreDestinationsScreen(isGuest: widget.isGuest),
      ),
    );
  }

  void _openFeaturedRoute() {
    final route = _featuredRoute;
    if (route == null) return;
    _openPresetOrDynamicRoute(
      isMulti: route.isMulti,
      totalDays: route.totalDays,
      tripName: route.title,
      hotel: route.hotelFull,
      destination: route.city,
      transport: route.transport,
      stopIds: route.stopIds,
    );
  }

  TimeOfDay _parseTimeOfDay(String raw,
      {TimeOfDay fallback = const TimeOfDay(hour: 8, minute: 0)}) {
    final parts = raw.trim().split(':');
    if (parts.length == 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return TimeOfDay(hour: h, minute: m);
      }
    }
    return fallback;
  }

  void _openSavedSnapshot(SavedTripSnapshot snap) {
    if (snap.isMulti && snap.dayPlans != null && snap.dayPlans!.isNotEmpty) {
      final now = DateTime.now();
      final checkin = DateTime(now.year, now.month, now.day).add(
        const Duration(days: 1),
      );
      final draft = snap.multiDraft ??
          MultiDayTripDraft(
            tripName: snap.tripName,
            city: snap.destination,
            hotel: snap.hotel,
            checkin: checkin,
            checkout: checkin.add(Duration(days: snap.totalDays.clamp(1, 7))),
            days: snap.totalDays,
            transport: snap.transport,
            pace: 'Balanced',
            departureTime: snap.departureTime,
          );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MultiDayItineraryResultScreen(
            draft: draft,
            dayPlans: snap.dayPlans,
          ),
        ),
      );
      return;
    }

    if (!snap.isMulti &&
        snap.singleDayStops != null &&
        snap.singleDayStops!.isNotEmpty) {
      final now = DateTime.now();
      final tripDate = DateTime(now.year, now.month, now.day).add(
        const Duration(days: 1),
      );
      final draft = snap.singleDraft ??
          SingleDayTripDraft(
            tripName: snap.tripName,
            city: snap.destination,
            hotel: snap.hotel,
            tripDate: tripDate,
            departureTime: _parseTimeOfDay(snap.departureTime),
            returnTime: _parseTimeOfDay(
              snap.returnTime,
              fallback: const TimeOfDay(hour: 21, minute: 0),
            ),
            transport: snap.transport,
            pace: 'Balanced',
          );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SingleDayItineraryResultScreen(
            draft: draft,
            selectedStops: snap.singleDayStops,
          ),
        ),
      );
      return;
    }

    _openRoutePreview(
      isMulti: snap.isMulti,
      totalDays: snap.totalDays,
      tripName: snap.tripName,
      hotel: snap.hotel,
      destination: snap.destination,
      transport: snap.transport,
      departureTime: snap.departureTime,
      returnTime: snap.returnTime,
    );
  }

  Future<void> _openPresetOrDynamicRoute({
    required bool isMulti,
    required int totalDays,
    required String tripName,
    required String hotel,
    required String destination,
    required String transport,
    List<String> stopIds = const [],
    String departureTime = '08:00',
    String? returnTime,
  }) async {
    final isJakarta = SmartLoopService.isJakartaContext(city: destination);
    final usesCuratedJakartaScreen =
        isJakarta && stopIds.every((id) => !id.startsWith('dest_'));

    if (usesCuratedJakartaScreen) {
      _openRoutePreview(
        isMulti: isMulti,
        totalDays: totalDays,
        tripName: tripName,
        hotel: hotel,
        destination: destination,
        transport: transport,
        departureTime: departureTime,
        returnTime: returnTime,
      );
      return;
    }

    if (_isOpeningPreset) return;
    setState(() => _isOpeningPreset = true);
    try {
      final cityShort = destination.split(',').first.trim();
      final resp = await DestinationRepository.instance.fetchDestinations(
        city: cityShort,
        limit: 50,
      );
      if (!mounted) return;

      final byId = {for (final d in resp.destinations) d.id: d};
      final chosenModels = [
        for (final id in stopIds)
          if (byId.containsKey(id)) byId[id]!,
      ];
      if (chosenModels.isEmpty) {
        chosenModels.addAll(resp.destinations.take(isMulti ? 6 : 4));
      }

      if (chosenModels.isEmpty) {
        _openRoutePreview(
          isMulti: isMulti,
          totalDays: totalDays,
          tripName: tripName,
          hotel: hotel,
          destination: destination,
          transport: transport,
          departureTime: departureTime,
          returnTime: returnTime,
        );
        return;
      }

      final origin = SmartLoopService.resolveOriginCoords(hotel, cityShort);
      final travelMode = SmartLoopService.normalizeTravelMode(transport);
      final depMin =
          SmartLoopService.parseTimeMinutes(departureTime) ?? (8 * 60);
      final now = DateTime.now();
      final startDate = DateTime(now.year, now.month, now.day).add(
        const Duration(days: 1),
      );

      if (isMulti) {
        final stops = chosenModels.map((m) {
          final canvasPt = SmartLoopService.projectCityCoordToCanvas(
            lat: m.latitude,
            lng: m.longitude,
            city: cityShort,
          );
          return ActiveTripStop(
            id: m.id,
            name: m.name,
            area: m.district.isNotEmpty ? '${m.district}, ${m.city}' : m.city,
            durationMin: m.estimatedVisitMins,
            hours: SmartLoopService.normalizeHoursLabel(m.openHours),
            imageAsset: m.imageUrl,
            mapCoord: Offset(canvasPt.dx, canvasPt.dy),
          );
        }).toList();

        final catById = {for (final m in chosenModels) m.id: m.category};
        final clusters = SmartLoopService.clusterStopsIntoDays<ActiveTripStop>(
          stops: stops,
          dayCount: totalDays.clamp(1, 5),
          origin: origin,
          travelMode: travelMode,
          idOf: (s) => s.id,
          nameOf: (s) => s.name,
          categoryOf: (s) => catById[s.id] ?? '',
          areaOf: (s) => s.area,
          hoursOf: (s) => s.hours,
          durationOf: (s) => s.durationMin,
          departureMin: depMin,
          city: cityShort,
          startWeekday: startDate.weekday,
        );

        final dayPlans = clusters
            .map(
              (c) => ActiveTripDayPlan(
                day: c.day,
                theme: c.theme,
                distKm: c.distKm,
                transitMin: c.transitMin,
                stops: c.stops,
              ),
            )
            .toList();

        final draft = MultiDayTripDraft(
          tripName: tripName,
          city: destination,
          hotel: hotel,
          checkin: startDate,
          checkout: startDate.add(Duration(days: totalDays.clamp(1, 7))),
          days: dayPlans.length,
          transport: transport,
          pace: 'Balanced',
          departureTime: departureTime,
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MultiDayItineraryResultScreen(
              draft: draft,
              dayPlans: dayPlans,
            ),
          ),
        );
      } else {
        final rawStops = chosenModels.map((m) {
          return SingleDayDestinationItem(
            id: m.id,
            name: m.name,
            address:
                m.district.isNotEmpty ? '${m.district}, ${m.city}' : m.city,
            rating: m.rating,
            durationMin: m.estimatedVisitMins,
            hours: SmartLoopService.normalizeHoursLabel(m.openHours),
            fee: m.formattedTicketPrice,
            cat: m.category,
            area: m.district.isNotEmpty ? m.district : m.city,
            img: m.imageUrl,
            desc: m.description,
          );
        }).toList();

        final coords = rawStops
            .map(
              (s) => SmartLoopService.resolveStopCoords(
                s.id,
                area: s.area,
                city: cityShort,
              ),
            )
            .toList();
        final order = SmartLoopService.optimizeLoopIndices(
          origin: origin,
          coords: coords,
          hoursList: rawStops.map((s) => s.hours).toList(),
          departureMin: depMin,
          travelMode: travelMode,
          durationsMin: rawStops.map((s) => s.durationMin).toList(),
          stopIds: rawStops.map((s) => s.id).toList(),
          names: rawStops.map((s) => s.name).toList(),
          categories: rawStops.map((s) => s.cat).toList(),
          tripWeekday: startDate.weekday,
        );
        final orderedStops = [for (final idx in order) rawStops[idx]];

        final draft = SingleDayTripDraft(
          tripName: tripName,
          city: destination,
          hotel: hotel,
          tripDate: startDate,
          departureTime: _parseTimeOfDay(departureTime),
          returnTime: _parseTimeOfDay(
            returnTime ?? '20:30',
            fallback: const TimeOfDay(hour: 20, minute: 30),
          ),
          transport: transport,
          pace: 'Balanced',
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SingleDayItineraryResultScreen(
              draft: draft,
              selectedStops: orderedStops,
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      _showToast('Unable to open route right now.');
    } finally {
      if (mounted) {
        setState(() => _isOpeningPreset = false);
      }
    }
  }

  void _openRoutePreview({
    required bool isMulti,
    required int totalDays,
    required String tripName,
    required String hotel,
    String destination = 'Jakarta, Indonesia',
    String transport = 'Public Transportation',
    String departureTime = '08:00',
    String? returnTime,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PickedForYouScreen(
          isMulti: isMulti,
          totalDays: totalDays,
          tripName: tripName,
          destination: destination,
          hotel: hotel,
          transport: transport,
          departureTime: departureTime,
          returnTime: returnTime ?? (isMulti ? '19:30' : '21:00'),
        ),
      ),
    );
  }

  void _openPlanFirstTrip({bool isFirstTrip = true}) {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlanFirstTripScreen(isFirstTrip: isFirstTrip),
      ),
    );
  }

  void _openActiveSnapshot({
    MultiDayProgressSnapshot? multi,
    SingleDayProgressSnapshot? single,
  }) {
    if (multi != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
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
    } else if (single != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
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
  }

  void _openProfile() {
    if (widget.isGuest) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    widget.onOpenProfileTab?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isGuest) {
      return const LoginScreen();
    }
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return AnimatedBuilder(
      animation: ActiveTripProgressService.instance,
      builder: (context, _) {
        final activeInProgress =
            ActiveTripProgressService.instance.latestInProgressTrip;
        final completedSnapshots = _completedSnapshotsFromService();
        final savedSnapshots = ActiveTripProgressService.instance.savedTrips;
        final upcomingRepoTrips = _tripsForTab(_TripTab.upcoming);
        final completedRepoTrips = _tripsForTab(_TripTab.completed);
        final savedRepoTrips = _tripsForTab(_TripTab.saved);

        return Scaffold(
          backgroundColor: FuntaColors.surface,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    _buildSegmentedTabs(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          112 + bottomInset,
                        ),
                        child: _buildBody(
                          activeInProgress: activeInProgress,
                          completedSnapshots: completedSnapshots,
                          savedSnapshots: savedSnapshots,
                          upcomingRepoTrips: upcomingRepoTrips,
                          completedRepoTrips: completedRepoTrips,
                          savedRepoTrips: savedRepoTrips,
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.showBottomNav)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: FuntaHomeBottomNav(
                      bottomInset: bottomInset,
                      activeTab: 'trips',
                      onHome: widget.onBackHome ??
                          () => Navigator.of(context).pop(),
                      onExplore: _openExplore,
                      onPlan: () => _openPlanFirstTrip(isFirstTrip: true),
                      onMyTrips: () => _showToast('You are viewing My Trips.'),
                      onProfile: _openProfile,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required ActiveInProgressTrip? activeInProgress,
    required List<_CompletedSnapshotRecord> completedSnapshots,
    required List<SavedTripSnapshot> savedSnapshots,
    required List<TripModel> upcomingRepoTrips,
    required List<TripModel> completedRepoTrips,
    required List<TripModel> savedRepoTrips,
  }) {
    if (_isLoading) {
      return const FuntaMyTripsSkeleton();
    }
    if (_errorMessage != null) {
      return _buildErrorCard();
    }

    switch (_activeTab) {
      case _TripTab.upcoming:
        if (activeInProgress == null && upcomingRepoTrips.isEmpty) {
          return _buildEmptyHeroCard(_emptyCopyByTab[_TripTab.upcoming]!);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (activeInProgress != null) ...[
              _buildContinueActiveTripCard(activeInProgress),
            ],
            if (_rawPresets.isNotEmpty) ...[
              if (activeInProgress != null) const SizedBox(height: 26),
              _buildSectionHeading(
                title: 'Ready Circular Routes',
                trailing: _selectedPresetCity == 'All Cities'
                    ? 'All Cities'
                    : _selectedPresetCity,
                trailingColor: _kIndigoAccent,
              ),
              const SizedBox(height: 10),
              _buildCityFilterRow(),
              if (_featuredRoute != null) ...[
                const SizedBox(height: 12),
                _buildFeaturedUpcomingCard(),
              ],
            ],
            if (upcomingRepoTrips.isNotEmpty) ...[
              if (activeInProgress != null || _rawPresets.isNotEmpty)
                const SizedBox(height: 26),
              _buildSectionHeading(
                title: 'Planned Trips',
                trailing:
                    '${upcomingRepoTrips.length} ${upcomingRepoTrips.length == 1 ? 'trip' : 'trips'}',
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < upcomingRepoTrips.length; i++) ...[
                _buildUserTripCard(upcomingRepoTrips[i]),
                if (i < upcomingRepoTrips.length - 1)
                  const SizedBox(height: 14),
              ],
            ],
          ],
        );

      case _TripTab.completed:
        if (completedSnapshots.isEmpty && completedRepoTrips.isEmpty) {
          return _buildEmptyHeroCard(_emptyCopyByTab[_TripTab.completed]!);
        }
        final bool heroFromSnapshot = completedSnapshots.isNotEmpty;
        final _CompletedSnapshotRecord latestCompleted = heroFromSnapshot
            ? completedSnapshots.first
            : _recordFromApiTrip(completedRepoTrips.first);
        final List<TripModel> pastRepoTrips = heroFromSnapshot
            ? completedRepoTrips
            : completedRepoTrips.skip(1).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionHeading(
              title: 'Latest Completed',
              trailing: 'Circular Recap',
              trailingColor: _kIndigoAccent,
            ),
            const SizedBox(height: 12),
            _buildLatestCompletedCard(latestCompleted),
            if (pastRepoTrips.isNotEmpty) ...[
              const SizedBox(height: 26),
              _buildSectionHeading(
                title: 'Past Circular Trips',
                trailing:
                    '${pastRepoTrips.length} ${pastRepoTrips.length == 1 ? 'trip' : 'trips'}',
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < pastRepoTrips.length; i++) ...[
                _buildUserTripCard(pastRepoTrips[i]),
                if (i < pastRepoTrips.length - 1) const SizedBox(height: 12),
              ],
            ],
          ],
        );

      case _TripTab.saved:
        final visibleSavedFlows = _savedCircularFlows
            .where((flow) => _savedRouteIds.contains(flow.id))
            .toList();
        final filteredSnapshots = savedSnapshots
            .where((s) => _matchesSelectedCity('${s.destination} ${s.hotel}'))
            .toList();
        final filteredRepoTrips = savedRepoTrips
            .where((t) => _matchesSelectedCity('${t.city} ${t.hotel}'))
            .toList();

        if (savedSnapshots.isEmpty &&
            savedRepoTrips.isEmpty &&
            !_isSavedFeaturedVisible &&
            visibleSavedFlows.isEmpty) {
          return _buildEmptyHeroCard(_emptyCopyByTab[_TripTab.saved]!);
        }

        final SavedTripSnapshot? heroSnapshot =
            filteredSnapshots.isNotEmpty ? filteredSnapshots.first : null;
        final bool useDefaultSavedHero = heroSnapshot == null &&
            _savedFeaturedRoute != null &&
            (_selectedPresetCity == 'All Cities'
                ? _isSavedFeaturedVisible
                : _savedRouteIds.contains(_savedFeaturedRoute!.id));
        final TripModel? heroRepoTrip = (heroSnapshot == null &&
                !useDefaultSavedHero &&
                filteredRepoTrips.isNotEmpty)
            ? filteredRepoTrips.first
            : null;

        final List<_SavedCircularFlowData> flowItems = [
          for (final snap
              in filteredSnapshots.skip(heroSnapshot != null ? 1 : 0))
            _SavedCircularFlowData(
              id: snap.id,
              title: snap.tripName,
              origin: snap.hotel.split(',').first.trim(),
              durationShort:
                  snap.totalDays == 1 ? '1 Day' : '${snap.totalDays} Days',
              statsLabel: '${snap.stopsCount} Stops · ${snap.distanceLabel}',
              metaLabel: _savedSnapshotMetaLabel(snap),
              imageAsset: snap.imageAsset,
              isCustom: snap.isCustom,
              isMulti: snap.isMulti,
              totalDays: snap.totalDays,
              destination: snap.destination,
              hotelFull: snap.hotel,
              transport: snap.transport,
              departureTime: snap.departureTime,
              returnTime: snap.returnTime,
              savedSnapshot: snap,
            ),
          ...visibleSavedFlows,
          for (final trip in (heroRepoTrip != null
              ? filteredRepoTrips.skip(1)
              : filteredRepoTrips))
            _SavedCircularFlowData(
              id: trip.id,
              title: trip.title,
              origin: trip.city.split(',').first.trim(),
              durationShort: trip.dateRange,
              statsLabel:
                  '${trip.destinationCount} Stops · ${trip.totalDistanceKm.toStringAsFixed(1)} km',
              metaLabel: 'Saved Draft · Ready to plan',
              imageAsset: _coverAssetForCity(trip.city),
              isCustom: false,
              isMulti: trip.destinationCount > 4,
              totalDays: trip.destinationCount > 4 ? 3 : 1,
              destination: trip.city,
              hotelFull: trip.hotel.trim().isNotEmpty ? trip.hotel : trip.city,
            ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCityFilterRow(),
            const SizedBox(height: 16),
            if (heroSnapshot != null) ...[
              _buildSectionHeading(
                title: 'Featured Template',
                trailing: 'Saved Route',
                trailingColor: _kIndigoAccent,
              ),
              const SizedBox(height: 12),
              _buildSavedSnapshotHeroCard(heroSnapshot),
            ] else if (useDefaultSavedHero) ...[
              _buildSectionHeading(
                title: 'Featured Template',
                trailing: 'Circular Loop',
                trailingColor: _kIndigoAccent,
              ),
              const SizedBox(height: 12),
              _buildSavedFeaturedCard(),
            ] else if (heroRepoTrip != null) ...[
              _buildSectionHeading(
                title: 'Featured Template',
                trailing: 'Circular Loop',
                trailingColor: _kIndigoAccent,
              ),
              const SizedBox(height: 12),
              _buildSavedRepoHeroCard(heroRepoTrip),
            ],
            if (flowItems.isNotEmpty) ...[
              const SizedBox(height: 26),
              _buildSectionHeading(
                title: 'Saved Circular Flows',
                trailing:
                    '${flowItems.length} ${flowItems.length == 1 ? 'route' : 'routes'}',
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < flowItems.length; i++) ...[
                _buildSavedCircularFlowCard(flowItems[i]),
                if (i < flowItems.length - 1) const SizedBox(height: 12),
              ],
            ] else if (heroSnapshot == null &&
                !useDefaultSavedHero &&
                heroRepoTrip == null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  'No saved routes for $_selectedPresetCity yet.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        );
    }
  }

  String _savedSnapshotMetaLabel(SavedTripSnapshot snap) {
    final cost = snap.costLabel.trim();
    final hasRealCost =
        cost.isNotEmpty && cost != 'Build From Scratch' && cost != 'Custom';
    final transportShort = _shortTransportLabel(snap.transport);
    if (hasRealCost) {
      return snap.isCustom
          ? 'Custom · Est. $cost · $transportShort'
          : 'Est. $cost · $transportShort';
    }
    return snap.isCustom
        ? 'Build From Scratch · $transportShort'
        : 'Est. $cost · $transportShort';
  }

  Widget _buildCityFilterRow() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _kPresetCityFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final city = _kPresetCityFilters[idx];
          final active = _selectedPresetCity == city;
          return Material(
            color: active ? _kIndigoAccent : FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () {
                if (_selectedPresetCity == city) return;
                setState(() {
                  _selectedPresetCity = city;
                  _rebuildPresetViews();
                });
              },
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: active
                        ? _kIndigoAccent
                        : FuntaColors.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  city,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active
                        ? FuntaColors.onPrimary
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _shortTransportLabel(String transport) {
    final lower = transport.toLowerCase();
    if (lower.contains('car') || lower.contains('driv')) return 'Drive';
    if (lower.contains('cycl') || lower.contains('bike')) return 'Cycling';
    if (lower.contains('walk')) return 'Walking';
    return 'Transit';
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Text(
        'My Trips',
        style: TextStyle(
          fontSize: 24,
          height: 1.2,
          letterSpacing: -0.5,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onSurface,
        ),
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F1FC),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            _buildSegmentedTab(_TripTab.upcoming, 'Upcoming'),
            _buildSegmentedTab(_TripTab.completed, 'Completed'),
            _buildSegmentedTab(_TripTab.saved, 'Saved'),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedTab(_TripTab tab, String label) {
    final isActive = _activeTab == tab;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (_activeTab == tab) return;
            setState(() => _activeTab = tab);
          },
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isActive ? _kIndigoAccent : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive
                    ? FuntaColors.onPrimary
                    : FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeading({
    required String title,
    String? trailing,
    Color? trailingColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17.5,
              height: 1.3,
              letterSpacing: -0.3,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          Text(
            trailing,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: trailingColor ?? FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildContinueActiveTripCard(ActiveInProgressTrip inProgress) {
    final multi = inProgress.multiDay;
    final single = inProgress.singleDay;
    final isCustom = multi?.isCustomTrip ?? single?.isCustom ?? false;
    final hotel = multi?.hotel ?? single?.hotel ?? 'Thamrin Skyline Hotel';
    final pct = inProgress.progressPct.clamp(0, 100);
    final loopLabel =
        multi != null ? '${multi.dayCount}-Day Loop' : '1-Day Loop';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4236DF),
            Color(0xFF5348F5),
            Color(0xFF5E52FA),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.primary.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.play_circle_outline_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 5),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  loopLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCustom
                                ? Icons.tune_rounded
                                : Icons.auto_awesome_rounded,
                            size: 12.5,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isCustom ? 'Build From Scratch' : 'Picked For You',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      inProgress.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        height: 1.2,
                        letterSpacing: -0.4,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.trip_origin,
                          size: 14,
                          color: Color(0xE6FFFFFF),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Start & end at $hotel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xE6FFFFFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: inProgress.progressRatio.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            inProgress.metaLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Color(0xF0FFFFFF),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Resume anytime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xD9FFFFFF),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => _openActiveSnapshot(
                    multi: multi,
                    single: single,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Continue Trip',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.primary,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                            color: FuntaColors.primary,
                          ),
                        ],
                      ),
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

  Widget _buildFeaturedUpcomingCard() {
    final route = _featuredRoute!;
    return _buildHeroRouteCard(
      imageAsset: route.imageAsset,
      topLeftIcon: Icons.auto_awesome_rounded,
      topLeftLabel: route.kicker,
      topRightLabel: route.durationLabel,
      title: route.title,
      subtitle: 'Start & end at ${route.origin}',
      stat1Value: route.stopsValue,
      stat1Caption: route.stopsCaption,
      stat2Value: route.distanceValue,
      stat2Caption: route.distanceCaption,
      stat3Value: route.costValue,
      stat3Caption: route.costCaption,
      footerIcon: Icons.directions_transit_rounded,
      footerLabel: route.transitLabel,
      ctaLabel: 'View Route',
      onCtaTap: _openFeaturedRoute,
    );
  }

  Widget _buildLatestCompletedCard(_CompletedSnapshotRecord record) {
    final onViewRecap = (record.multiDay != null || record.singleDay != null)
        ? () => _openActiveSnapshot(
              multi: record.multiDay,
              single: record.singleDay,
            )
        : () => _openRoutePreview(
              isMulti: record.isMulti,
              totalDays: record.totalDays,
              tripName: record.tripName,
              hotel: record.hotel,
            );

    return _buildHeroRouteCard(
      imageAsset: record.imageAsset,
      topLeftIcon: Icons.check_circle_outline_rounded,
      topLeftLabel: 'Completed',
      topRightLabel: record.typeLabel,
      title: record.tripName,
      subtitle: 'Start & end at ${record.hotel}',
      stat1Value: record.stopsValue,
      stat1Caption: 'Visited',
      stat2Value: record.distanceValue,
      stat2Caption: 'Loop Done',
      stat3Value: record.isCustom ? 'Custom' : 'Picked',
      stat3Caption: 'Plan Mode',
      footerIcon: Icons.calendar_today_rounded,
      footerLabel: record.dateLabel,
      ctaLabel: 'View Recap',
      onCtaTap: onViewRecap,
    );
  }

  Widget _buildSavedFeaturedCard() {
    final route = _savedFeaturedRoute!;
    return _buildHeroRouteCard(
      imageAsset: route.imageAsset,
      topLeftIcon: Icons.bookmark_border_rounded,
      topLeftLabel: route.kicker,
      topRightLabel: route.durationLabel,
      title: route.title,
      subtitle: 'Start & end at ${route.origin}',
      stat1Value: route.stopsValue,
      stat1Caption: route.stopsCaption,
      stat2Value: route.distanceValue,
      stat2Caption: route.distanceCaption,
      stat3Value: route.costValue,
      stat3Caption: route.costCaption,
      footerIcon: Icons.directions_transit_rounded,
      footerLabel: route.transitLabel,
      ctaLabel: 'Use Route',
      onCtaTap: () => _openPresetOrDynamicRoute(
        isMulti: route.isMulti,
        totalDays: route.totalDays,
        tripName: route.title,
        hotel: route.hotelFull,
        destination: route.city,
        transport: route.transport,
        stopIds: route.stopIds,
      ),
    );
  }

  Widget _buildSavedSnapshotHeroCard(SavedTripSnapshot snap) {
    final hotelShort = snap.hotel.split(',').first.trim();
    final loopLabel = '${snap.totalDays}-Day Loop';
    final cost = snap.costLabel.trim();
    final hasRealCost =
        cost.isNotEmpty && cost != 'Build From Scratch' && cost != 'Custom';
    return _buildHeroRouteCard(
      imageAsset: snap.imageAsset,
      topLeftIcon: Icons.bookmark_border_rounded,
      topLeftLabel: 'Saved Route',
      topRightLabel: loopLabel,
      title: snap.tripName,
      subtitle: 'Start & end at $hotelShort',
      stat1Value: '${snap.stopsCount} Stops',
      stat1Caption: snap.isCustom ? 'Custom Picks' : 'Top Picks',
      stat2Value: snap.distanceLabel,
      stat2Caption: 'Shortest Loop',
      stat3Value: hasRealCost ? cost : (snap.isCustom ? 'Custom' : cost),
      stat3Caption: hasRealCost
          ? 'Est. Cost'
          : (snap.isCustom ? 'Plan Mode' : 'Est. Cost'),
      footerIcon: Icons.directions_transit_rounded,
      footerLabel: '${snap.transport} · Ready',
      ctaLabel: 'Use Route',
      onCtaTap: () => _openSavedSnapshot(snap),
    );
  }

  Widget _buildSavedRepoHeroCard(TripModel trip) {
    final isMulti = trip.destinationCount > 4;
    final days = isMulti ? 3 : 1;
    final cityShort = trip.city.split(',').first.trim();
    return _buildHeroRouteCard(
      imageAsset: _coverAssetForCity(trip.city),
      topLeftIcon: Icons.bookmark_border_rounded,
      topLeftLabel: 'Saved Route',
      topRightLabel: '$days-Day Loop',
      title: trip.title,
      subtitle: 'Start & end in $cityShort',
      stat1Value: '${trip.destinationCount} Stops',
      stat1Caption: 'Saved Stops',
      stat2Value: '${trip.totalDistanceKm.toStringAsFixed(1)} km',
      stat2Caption: 'Shortest Loop',
      stat3Value: trip.status,
      stat3Caption: 'Plan Status',
      footerIcon: Icons.calendar_today_rounded,
      footerLabel: trip.dateRange,
      ctaLabel: 'Use Route',
      onCtaTap: () => _openPresetOrDynamicRoute(
        isMulti: isMulti,
        totalDays: days,
        tripName: trip.title,
        hotel: trip.hotel.trim().isNotEmpty ? trip.hotel : trip.city,
        destination: trip.city,
        transport: trip.transport,
      ),
    );
  }

  Widget _buildHeroRouteCard({
    required String imageAsset,
    required IconData topLeftIcon,
    required String topLeftLabel,
    required String topRightLabel,
    required String title,
    required String subtitle,
    required String stat1Value,
    required String stat1Caption,
    required String stat2Value,
    required String stat2Caption,
    required String stat3Value,
    required String stat3Caption,
    required IconData footerIcon,
    required String footerLabel,
    required String ctaLabel,
    required VoidCallback onCtaTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 186,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFF2F2F42),
                  child: Image.asset(
                    imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.landscape_outlined,
                        size: 32,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x140F0F20),
                        Color(0x3D0F0F20),
                        Color(0xE60F0F20),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          topLeftIcon,
                          size: 13.5,
                          color: _kIndigoAccent,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          topLeftLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _kIndigoAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _kIndigoAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.loop_rounded,
                          size: 13.5,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          topRightLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20.5,
                          height: 1.24,
                          letterSpacing: -0.4,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.trip_origin,
                            size: 14,
                            color: Color(0xE6FFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xE6FFFFFF),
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
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatBox(
                        value: stat1Value,
                        caption: stat1Caption,
                        valueColor: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatBox(
                        value: stat2Value,
                        caption: stat2Caption,
                        valueColor: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatBox(
                        value: stat3Value,
                        caption: stat3Caption,
                        valueColor: _kIndigoAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            footerIcon,
                            size: 17,
                            color: _kIndigoAccent,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              footerLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: _kIndigoAccent,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: onCtaTap,
                        borderRadius: BorderRadius.circular(999),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 42),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  ctaLabel,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 17,
                                  color: FuntaColors.onPrimary,
                                ),
                              ],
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
    );
  }

  Widget _buildStatBox({
    required String value,
    required String caption,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F5FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  _CompletedSnapshotRecord _recordFromApiTrip(TripModel trip) {
    final hotelShort = trip.hotel.trim().isNotEmpty
        ? trip.hotel.split(',').first.trim()
        : trip.city.split(',').first.trim();
    return _CompletedSnapshotRecord(
      id: 'api-${trip.id}',
      tripName: trip.title,
      hotel: hotelShort,
      typeLabel: '${trip.durationShort} Loop',
      stopsValue: '${trip.destinationCount} Stops',
      distanceValue: '${trip.totalDistanceKm.toStringAsFixed(1)} km',
      dateLabel: trip.dateRange,
      imageAsset: trip.imageAsset ?? _coverAssetForCity(trip.city),
      isCustom: trip.isCustom,
      isMulti: trip.isMultiDay,
      totalDays: trip.durationDays,
      completedAtMs: trip.completedAtMs,
    );
  }

  Widget _buildSavedCircularFlowCard(_SavedCircularFlowData flow) {
    return _buildCompactTripCard(
      imageAsset: flow.imageAsset,
      title: flow.title,
      isCustom: flow.isCustom,
      pickedBadgeIcon: Icons.auto_awesome_rounded,
      originLine: '${flow.origin} · ${flow.durationShort}',
      statsLine: flow.statsLabel,
      metaLine: flow.metaLabel,
      metaColor: flow.isCustom && flow.savedSnapshot == null
          ? FuntaColors.onSurfaceVariant
          : _kIndigoAccent,
      metaBold: !flow.isCustom || flow.savedSnapshot != null,
      onArrowTap: () {
        if (flow.savedSnapshot != null) {
          _openSavedSnapshot(flow.savedSnapshot!);
          return;
        }
        _openPresetOrDynamicRoute(
          isMulti: flow.isMulti,
          totalDays: flow.totalDays,
          tripName: flow.title,
          hotel: flow.hotelFull ?? '${flow.origin}, Jakarta',
          destination: flow.destination ?? 'Jakarta, Indonesia',
          transport: flow.transport ?? 'Public Transportation',
          stopIds: flow.stopIds,
          departureTime: flow.departureTime ?? '08:00',
          returnTime: flow.returnTime,
        );
      },
    );
  }

  Widget _buildCompactTripCard({
    required String imageAsset,
    required String title,
    required bool isCustom,
    required IconData pickedBadgeIcon,
    required String originLine,
    required String statsLine,
    required String metaLine,
    required Color metaColor,
    required bool metaBold,
    VoidCallback? onReplayTap,
    required VoidCallback onArrowTap,
  }) {
    final badgeBg =
        isCustom ? const Color(0xFFFFE7BE) : const Color(0xFFECEAFF);
    final badgeFg = isCustom ? const Color(0xFF7E5200) : _kIndigoAccent;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 88,
              height: 88,
              child: ColoredBox(
                color: FuntaColors.surfaceContainerLow,
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.landscape_outlined,
                      size: 24,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCustom ? Icons.tune_rounded : pickedBadgeIcon,
                            size: 12.5,
                            color: badgeFg,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isCustom ? 'Custom' : 'Picked',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: badgeFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.trip_origin,
                      size: 13,
                      color: _kIndigoAccent,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        originLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statsLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            metaLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  metaBold ? FontWeight.w600 : FontWeight.w500,
                              color: metaColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onReplayTap != null) ...[
                      const SizedBox(width: 8),
                      Material(
                        color: FuntaColors.surfaceContainerLow,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onReplayTap,
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.replay_rounded,
                              size: 18,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Material(
                      color: _kIndigoAccent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onArrowTap,
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                            color: FuntaColors.onPrimary,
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
    );
  }

  Widget _buildEmptyHeroCard(_TripEmptyCopy copy) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 176,
              height: 176,
              color: FuntaColors.surfaceContainerLow,
              child: Image.asset(
                copy.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.explore_outlined,
                    size: 40,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (copy.kickerIcon != null) ...[
                Icon(
                  copy.kickerIcon,
                  size: 14,
                  color: FuntaColors.primary,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                copy.kicker,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            copy.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              height: 1.3,
              letterSpacing: -0.35,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              copy.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.48,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: FuntaColors.primary,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: _activeTab == _TripTab.saved
                    ? _openExplore
                    : _openPlanFirstTrip,
                borderRadius: BorderRadius.circular(999),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        copy.primaryIcon,
                        size: 20,
                        color: FuntaColors.onPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        copy.primaryLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: _activeTab == _TripTab.upcoming
                    ? _openExplore
                    : _activeTab == _TripTab.saved
                        ? _openPlanFirstTrip
                        : () => setState(() => _activeTab = _TripTab.upcoming),
                borderRadius: BorderRadius.circular(999),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (copy.secondaryIcon != null) ...[
                        Icon(
                          copy.secondaryIcon,
                          size: 18,
                          color: FuntaColors.primary,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        copy.secondaryLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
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

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loadTrips,
            child: const Text(
              'Try Again',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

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

  Widget _buildUserTripCard(TripModel trip) {
    final isCompleted = trip.status.toLowerCase() == 'completed';
    final hotelShort = trip.hotel.trim().isNotEmpty
        ? trip.hotel.split(',').first.trim()
        : trip.city;
    return _buildCompactTripCard(
      imageAsset: trip.imageAsset ?? _coverAssetForCity(trip.city),
      title: trip.title,
      isCustom: trip.isCustom,
      pickedBadgeIcon: isCompleted
          ? Icons.check_circle_outline_rounded
          : Icons.route_rounded,
      originLine: '$hotelShort · ${trip.durationLabel}',
      statsLine:
          '${trip.destinationCount} Stops · ${trip.totalDistanceKm.toStringAsFixed(1)} km',
      metaLine: isCompleted
          ? 'Completed · ${trip.dateRange}'
          : '${trip.status} · ${trip.dateRange}',
      metaColor: isCompleted ? FuntaColors.onSurfaceVariant : _kIndigoAccent,
      metaBold: !isCompleted,
      onReplayTap:
          isCompleted ? () => _openPlanFirstTrip(isFirstTrip: false) : null,
      onArrowTap: () => _openPresetOrDynamicRoute(
        isMulti: trip.isMultiDay,
        totalDays: trip.durationDays,
        tripName: trip.title,
        hotel: trip.hotel.trim().isNotEmpty ? trip.hotel : trip.city,
        destination: trip.city,
        transport: trip.transport,
      ),
    );
  }
}
