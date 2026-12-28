import 'package:material_ui/material_ui.dart';
import '../repositories/funta_api_repository.dart';
import '../screens/active_multi_day_trip_screen.dart';
import '../screens/active_single_day_trip_screen.dart';
import '../screens/multi_day_create_trip_screen.dart';
import '../screens/single_day_choose_destinations_screen.dart';
import '../screens/single_day_create_trip_screen.dart';

class MultiDayProgressSnapshot {
  final String tripName;
  final String hotel;
  final String transport;
  final String departureTime;
  final List<ActiveTripDayPlan> dayPlans;
  final bool isCustomTrip;
  final int activeDayIdx;
  final Map<String, bool> visitedMap;
  final bool isCompleted;
  final int savedAtMs;

  const MultiDayProgressSnapshot({
    required this.tripName,
    required this.hotel,
    required this.transport,
    required this.departureTime,
    required this.dayPlans,
    required this.isCustomTrip,
    required this.activeDayIdx,
    required this.visitedMap,
    this.isCompleted = false,
    required this.savedAtMs,
  });

  int get dayCount => dayPlans.length;

  int get totalStops =>
      dayPlans.fold<int>(0, (sum, plan) => sum + plan.stops.length);

  int get doneStops {
    int count = 0;
    for (int d = 0; d < dayPlans.length; d++) {
      for (final stop in dayPlans[d].stops) {
        if (visitedMap['$d-${stop.id}'] == true) {
          count++;
        }
      }
    }
    return count;
  }

  double get progressRatio {
    final total = totalStops;
    if (total <= 0) return 0.0;
    return (doneStops / total).clamp(0.0, 1.0);
  }

  int get progressPct => (progressRatio * 100).round();

  int get safeActiveDayNumber {
    if (dayPlans.isEmpty) return 1;
    return activeDayIdx.clamp(0, dayPlans.length - 1) + 1;
  }

  String get typeLabel => '${dayPlans.length}-Day Trip';

  String get metaLabel =>
      'Day $safeActiveDayNumber of ${dayPlans.length} · $doneStops of $totalStops stops visited';

  MultiDayProgressSnapshot copyWith({
    String? tripName,
    String? hotel,
    String? transport,
    String? departureTime,
    List<ActiveTripDayPlan>? dayPlans,
    bool? isCustomTrip,
    int? activeDayIdx,
    Map<String, bool>? visitedMap,
    bool? isCompleted,
    int? savedAtMs,
  }) {
    return MultiDayProgressSnapshot(
      tripName: tripName ?? this.tripName,
      hotel: hotel ?? this.hotel,
      transport: transport ?? this.transport,
      departureTime: departureTime ?? this.departureTime,
      dayPlans: dayPlans ?? this.dayPlans,
      isCustomTrip: isCustomTrip ?? this.isCustomTrip,
      activeDayIdx: activeDayIdx ?? this.activeDayIdx,
      visitedMap: visitedMap ?? this.visitedMap,
      isCompleted: isCompleted ?? this.isCompleted,
      savedAtMs: savedAtMs ?? this.savedAtMs,
    );
  }
}

class SingleDayProgressSnapshot {
  final String tripName;
  final String hotel;
  final String transport;
  final String departureTime;
  final String returnTime;
  final String distLabel;
  final bool isCustom;
  final List<SingleDayStopItem> stops;
  final Set<String> visitedIds;
  final bool isCompleted;
  final int savedAtMs;

  const SingleDayProgressSnapshot({
    required this.tripName,
    required this.hotel,
    required this.transport,
    required this.departureTime,
    required this.returnTime,
    required this.distLabel,
    required this.isCustom,
    required this.stops,
    required this.visitedIds,
    this.isCompleted = false,
    required this.savedAtMs,
  });

  int get totalStops => stops.length;

  int get doneStops => stops.where((s) => visitedIds.contains(s.id)).length;

  double get progressRatio {
    final total = totalStops;
    if (total <= 0) return 0.0;
    return (doneStops / total).clamp(0.0, 1.0);
  }

  int get progressPct => (progressRatio * 100).round();

  String get typeLabel => '1-Day Trip';

  String get metaLabel => '$doneStops of $totalStops stops visited';

  SingleDayProgressSnapshot copyWith({
    String? tripName,
    String? hotel,
    String? transport,
    String? departureTime,
    String? returnTime,
    String? distLabel,
    bool? isCustom,
    List<SingleDayStopItem>? stops,
    Set<String>? visitedIds,
    bool? isCompleted,
    int? savedAtMs,
  }) {
    return SingleDayProgressSnapshot(
      tripName: tripName ?? this.tripName,
      hotel: hotel ?? this.hotel,
      transport: transport ?? this.transport,
      departureTime: departureTime ?? this.departureTime,
      returnTime: returnTime ?? this.returnTime,
      distLabel: distLabel ?? this.distLabel,
      isCustom: isCustom ?? this.isCustom,
      stops: stops ?? this.stops,
      visitedIds: visitedIds ?? this.visitedIds,
      isCompleted: isCompleted ?? this.isCompleted,
      savedAtMs: savedAtMs ?? this.savedAtMs,
    );
  }
}

class ActiveInProgressTrip {
  final MultiDayProgressSnapshot? multiDay;
  final SingleDayProgressSnapshot? singleDay;

  const ActiveInProgressTrip._({
    this.multiDay,
    this.singleDay,
  });

  factory ActiveInProgressTrip.multi(MultiDayProgressSnapshot snapshot) =>
      ActiveInProgressTrip._(multiDay: snapshot);

  factory ActiveInProgressTrip.single(SingleDayProgressSnapshot snapshot) =>
      ActiveInProgressTrip._(singleDay: snapshot);

  bool get isMultiDay => multiDay != null;

  String get title =>
      isMultiDay ? multiDay!.tripName : singleDay!.tripName;

  String get typeLabel =>
      isMultiDay ? multiDay!.typeLabel : singleDay!.typeLabel;

  String get metaLabel =>
      isMultiDay ? multiDay!.metaLabel : singleDay!.metaLabel;

  int get progressPct =>
      isMultiDay ? multiDay!.progressPct : singleDay!.progressPct;

  double get progressRatio =>
      isMultiDay ? multiDay!.progressRatio : singleDay!.progressRatio;
}

class SavedTripSnapshot {
  final String id;
  final String tripName;
  final String destination;
  final String hotel;
  final String transport;
  final String departureTime;
  final String returnTime;
  final bool isMulti;
  final int totalDays;
  final bool isCustom;
  final int stopsCount;
  final String distanceLabel;
  final String costLabel;
  final String imageAsset;
  final int savedAtMs;
  final int? estimatedCostIdr;
  final MultiDayTripDraft? multiDraft;
  final List<ActiveTripDayPlan>? dayPlans;
  final SingleDayTripDraft? singleDraft;
  final List<SingleDayDestinationItem>? singleDayStops;

  const SavedTripSnapshot({
    required this.id,
    required this.tripName,
    required this.destination,
    required this.hotel,
    required this.transport,
    required this.departureTime,
    required this.returnTime,
    required this.isMulti,
    required this.totalDays,
    required this.isCustom,
    required this.stopsCount,
    required this.distanceLabel,
    required this.costLabel,
    required this.imageAsset,
    required this.savedAtMs,
    this.estimatedCostIdr,
    this.multiDraft,
    this.dayPlans,
    this.singleDraft,
    this.singleDayStops,
  });
}

class ActiveTripProgressService extends ChangeNotifier {
  ActiveTripProgressService._();

  static final ActiveTripProgressService instance =
      ActiveTripProgressService._();

  MultiDayProgressSnapshot? _multiDay;
  SingleDayProgressSnapshot? _singleDay;
  final List<SavedTripSnapshot> _savedTrips = [];
  String? _authToken;
  String? _syncedTripId;

  MultiDayProgressSnapshot? get multiDaySnapshot => _multiDay;
  SingleDayProgressSnapshot? get singleDaySnapshot => _singleDay;
  List<SavedTripSnapshot> get savedTrips => List.unmodifiable(_savedTrips);
  String? get authToken => _authToken;
  String? get syncedTripId => _syncedTripId;

  void setAuthSession({String? authToken, String? syncedTripId}) {
    _authToken = (authToken != null && authToken.trim().isNotEmpty)
        ? authToken.trim()
        : null;
    if (syncedTripId != null && syncedTripId.trim().isNotEmpty) {
      _syncedTripId = syncedTripId.trim();
    } else if (_authToken == null) {
      _syncedTripId = null;
    }
  }

  Future<void> syncItinerary(Map<String, dynamic> itinerary,
      {String? tripId}) async {
    final token = _authToken;
    final targetId = (tripId != null && tripId.trim().isNotEmpty)
        ? tripId.trim()
        : _syncedTripId;
    if (token == null || targetId == null) return;
    try {
      await FuntaApiRepository.instance.updateTripItinerary(
        token: token,
        tripId: targetId,
        itinerary: itinerary,
      );
    } catch (_) {
      // Keep local state authoritative on transient mock errors.
    }
  }

  void _syncProgressToApi({
    List<String>? visitedStopIds,
    int? activeDayIdx,
    bool? isCompleted,
  }) {
    final token = _authToken;
    final targetId = _syncedTripId;
    if (token == null || targetId == null) return;
    FuntaApiRepository.instance
        .updateTripProgress(
          token: token,
          tripId: targetId,
          visitedStopIds: visitedStopIds,
          activeDayIdx: activeDayIdx,
          isCompleted: isCompleted,
        )
        .catchError((_) => <String, dynamic>{});
  }

  ActiveInProgressTrip? get latestInProgressTrip {
    final multiActive =
        (_multiDay != null && !_multiDay!.isCompleted) ? _multiDay : null;
    final singleActive =
        (_singleDay != null && !_singleDay!.isCompleted) ? _singleDay : null;

    if (multiActive != null &&
        (singleActive == null ||
            multiActive.savedAtMs >= singleActive.savedAtMs)) {
      return ActiveInProgressTrip.multi(multiActive);
    }
    if (singleActive != null) {
      return ActiveInProgressTrip.single(singleActive);
    }
    return null;
  }

  void saveTrip(SavedTripSnapshot snapshot) {
    _savedTrips.removeWhere((t) => t.id == snapshot.id);
    _savedTrips.insert(0, snapshot);
    notifyListeners();
  }

  void removeSavedTrip(String id) {
    final before = _savedTrips.length;
    _savedTrips.removeWhere((t) => t.id == id);
    if (_savedTrips.length != before) {
      notifyListeners();
    }
  }

  void saveMultiDayProgress({
    required String tripName,
    required String hotel,
    required String transport,
    required String departureTime,
    required List<ActiveTripDayPlan> dayPlans,
    required bool isCustomTrip,
    required int activeDayIdx,
    required Map<String, bool> visitedMap,
  }) {
    _multiDay = MultiDayProgressSnapshot(
      tripName: tripName,
      hotel: hotel,
      transport: transport,
      departureTime: departureTime,
      dayPlans: List<ActiveTripDayPlan>.from(dayPlans),
      isCustomTrip: isCustomTrip,
      activeDayIdx: activeDayIdx,
      visitedMap: Map<String, bool>.from(visitedMap),
      isCompleted: false,
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    notifyListeners();
    final visitedIds = visitedMap.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    _syncProgressToApi(
      visitedStopIds: visitedIds,
      activeDayIdx: activeDayIdx,
      isCompleted: false,
    );
  }

  void markMultiDayCompleted() {
    if (_multiDay == null || _multiDay!.isCompleted) return;
    _multiDay = _multiDay!.copyWith(
      isCompleted: true,
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    notifyListeners();
    _syncProgressToApi(isCompleted: true);
  }

  void saveSingleDayProgress({
    required String tripName,
    required String hotel,
    required String transport,
    required String departureTime,
    required String returnTime,
    required String distLabel,
    required bool isCustom,
    required List<SingleDayStopItem> stops,
    required Set<String> visitedIds,
  }) {
    _singleDay = SingleDayProgressSnapshot(
      tripName: tripName,
      hotel: hotel,
      transport: transport,
      departureTime: departureTime,
      returnTime: returnTime,
      distLabel: distLabel,
      isCustom: isCustom,
      stops: List<SingleDayStopItem>.from(stops),
      visitedIds: Set<String>.from(visitedIds),
      isCompleted: false,
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    notifyListeners();
    _syncProgressToApi(
      visitedStopIds: visitedIds.toList(),
      activeDayIdx: 0,
      isCompleted: false,
    );
  }

  void markSingleDayCompleted() {
    if (_singleDay == null || _singleDay!.isCompleted) return;
    _singleDay = _singleDay!.copyWith(
      isCompleted: true,
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    notifyListeners();
    _syncProgressToApi(isCompleted: true);
  }
}
