import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/active_single_day_trip_data.dart';
import '../models/multi_day_models.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../repositories/funta_api_repository.dart';
import '../screens/single_day_choose_destinations_screen.dart';
import '../screens/single_day_create_trip_screen.dart';
import 'local_cache_service.dart';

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

  Map<String, dynamic> toJson() => {
        'trip_name': tripName,
        'hotel': hotel,
        'transport': transport,
        'departure_time': departureTime,
        'day_plans': dayPlans.map((d) => d.toJson()).toList(),
        'is_custom_trip': isCustomTrip,
        'active_day_idx': activeDayIdx,
        'visited_map': visitedMap,
        'is_completed': isCompleted,
        'saved_at_ms': savedAtMs,
      };

  factory MultiDayProgressSnapshot.fromJson(Map<String, dynamic> json) {
    final rawPlans = json['day_plans'];
    final plans = rawPlans is List
        ? rawPlans
            .whereType<Map<String, dynamic>>()
            .map(ActiveTripDayPlan.fromJson)
            .toList()
        : <ActiveTripDayPlan>[];
    final rawVisited = json['visited_map'];
    final visited = <String, bool>{};
    if (rawVisited is Map) {
      rawVisited.forEach((key, value) {
        if (value is bool) {
          visited[key.toString()] = value;
        }
      });
    }
    return MultiDayProgressSnapshot(
      tripName: (json['trip_name'] as String?) ?? '',
      hotel: (json['hotel'] as String?) ?? '',
      transport: (json['transport'] as String?) ?? 'Public Transportation',
      departureTime: (json['departure_time'] as String?) ?? '08:00',
      dayPlans: plans,
      isCustomTrip: json['is_custom_trip'] == true,
      activeDayIdx: (json['active_day_idx'] as num?)?.toInt() ?? 0,
      visitedMap: visited,
      isCompleted: json['is_completed'] == true,
      savedAtMs: (json['saved_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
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

  Map<String, dynamic> toJson() => {
        'trip_name': tripName,
        'hotel': hotel,
        'transport': transport,
        'departure_time': departureTime,
        'return_time': returnTime,
        'dist_label': distLabel,
        'is_custom': isCustom,
        'stops': stops.map((s) => s.toJson()).toList(),
        'visited_ids': visitedIds.toList(),
        'is_completed': isCompleted,
        'saved_at_ms': savedAtMs,
      };

  factory SingleDayProgressSnapshot.fromJson(Map<String, dynamic> json) {
    final rawStops = json['stops'];
    final stops = rawStops is List
        ? rawStops
            .whereType<Map<String, dynamic>>()
            .map(SingleDayStopItem.fromJson)
            .toList()
        : <SingleDayStopItem>[];
    final rawVisited = json['visited_ids'];
    final visited = rawVisited is List
        ? rawVisited.map((e) => e.toString()).toSet()
        : <String>{};
    return SingleDayProgressSnapshot(
      tripName: (json['trip_name'] as String?) ?? '',
      hotel: (json['hotel'] as String?) ?? '',
      transport: (json['transport'] as String?) ?? 'Public Transportation',
      departureTime: (json['departure_time'] as String?) ?? '08:00',
      returnTime: (json['return_time'] as String?) ?? '20:00',
      distLabel: (json['dist_label'] as String?) ?? '0 km',
      isCustom: json['is_custom'] == true,
      stops: stops,
      visitedIds: visited,
      isCompleted: json['is_completed'] == true,
      savedAtMs: (json['saved_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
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

  String get title => isMultiDay ? multiDay!.tripName : singleDay!.tripName;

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

  Map<String, dynamic> toJson() => {
        'id': id,
        'trip_name': tripName,
        'destination': destination,
        'hotel': hotel,
        'transport': transport,
        'departure_time': departureTime,
        'return_time': returnTime,
        'is_multi': isMulti,
        'total_days': totalDays,
        'is_custom': isCustom,
        'stops_count': stopsCount,
        'distance_label': distanceLabel,
        'cost_label': costLabel,
        'image_asset': imageAsset,
        'saved_at_ms': savedAtMs,
        if (estimatedCostIdr != null) 'estimated_cost_idr': estimatedCostIdr,
        if (multiDraft != null) 'multi_draft': multiDraft!.toJson(),
        if (dayPlans != null)
          'day_plans': dayPlans!.map((d) => d.toJson()).toList(),
        if (singleDraft != null) 'single_draft': singleDraft!.toJson(),
        if (singleDayStops != null)
          'single_day_stops': singleDayStops!.map((s) => s.toJson()).toList(),
      };

  factory SavedTripSnapshot.fromJson(Map<String, dynamic> json) {
    final rawMultiDraft = json['multi_draft'];
    final rawDayPlans = json['day_plans'];
    final rawSingleDraft = json['single_draft'];
    final rawSingleStops = json['single_day_stops'];
    return SavedTripSnapshot(
      id: (json['id'] as String?) ?? '',
      tripName: (json['trip_name'] as String?) ?? '',
      destination: (json['destination'] as String?) ?? '',
      hotel: (json['hotel'] as String?) ?? '',
      transport: (json['transport'] as String?) ?? 'Public Transportation',
      departureTime: (json['departure_time'] as String?) ?? '08:00',
      returnTime: (json['return_time'] as String?) ?? '20:00',
      isMulti: json['is_multi'] == true,
      totalDays: (json['total_days'] as num?)?.toInt() ?? 1,
      isCustom: json['is_custom'] == true,
      stopsCount: (json['stops_count'] as num?)?.toInt() ?? 0,
      distanceLabel: (json['distance_label'] as String?) ?? '0 km',
      costLabel: (json['cost_label'] as String?) ?? 'Free',
      imageAsset: (json['image_asset'] as String?) ?? '',
      savedAtMs: (json['saved_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
      estimatedCostIdr: (json['estimated_cost_idr'] as num?)?.toInt(),
      multiDraft: rawMultiDraft is Map<String, dynamic>
          ? MultiDayTripDraft.fromJson(rawMultiDraft)
          : null,
      dayPlans: rawDayPlans is List
          ? rawDayPlans
              .whereType<Map<String, dynamic>>()
              .map(ActiveTripDayPlan.fromJson)
              .toList()
          : null,
      singleDraft: rawSingleDraft is Map<String, dynamic>
          ? SingleDayTripDraft.fromJson(rawSingleDraft)
          : null,
      singleDayStops: rawSingleStops is List
          ? rawSingleStops
              .whereType<Map<String, dynamic>>()
              .map(SingleDayDestinationItem.fromJson)
              .toList()
          : null,
    );
  }
}

class OfflineSyncOperation {
  final String type; // 'trip_progress' | 'trip_itinerary' | 'create_trip'
  final String targetId;
  final String? token;
  final Map<String, dynamic> payload;
  final int queuedAtMs;

  const OfflineSyncOperation({
    required this.type,
    required this.targetId,
    this.token,
    required this.payload,
    required this.queuedAtMs,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        'target_id': targetId,
        if (token != null && token!.isNotEmpty) 'token': token,
        'payload': payload,
        'queued_at_ms': queuedAtMs,
      };

  factory OfflineSyncOperation.fromJson(Map<String, dynamic> json) {
    final rawPayload = json['payload'];
    return OfflineSyncOperation(
      type: (json['type'] as String?) ?? 'trip_progress',
      targetId: (json['target_id'] as String?) ?? '',
      token: json['token'] as String?,
      payload: rawPayload is Map<String, dynamic> ? rawPayload : const {},
      queuedAtMs: (json['queued_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class ActiveTripProgressService extends ChangeNotifier {
  ActiveTripProgressService._();

  static final ActiveTripProgressService instance =
      ActiveTripProgressService._();

  static const String _multiDayKey = 'active_multi_day_progress';
  static const String _singleDayKey = 'active_single_day_progress';
  static const String _savedTripsKey = 'saved_trips_snapshots';
  static const String _syncSessionKey = 'active_sync_session';
  static const String _syncQueueKey = 'offline_sync_queue_v1';

  MultiDayProgressSnapshot? _multiDay;
  SingleDayProgressSnapshot? _singleDay;
  final List<SavedTripSnapshot> _savedTrips = [];
  final List<OfflineSyncOperation> _pendingSyncQueue = [];
  String? _authToken;
  String? _syncedTripId;
  bool _isRestored = false;
  bool _isSyncing = false;
  DateTime? _lastSyncedAt;
  Timer? _retryTimer;

  MultiDayProgressSnapshot? get multiDaySnapshot => _multiDay;
  SingleDayProgressSnapshot? get singleDaySnapshot => _singleDay;
  List<SavedTripSnapshot> get savedTrips => List.unmodifiable(_savedTrips);
  List<OfflineSyncOperation> get pendingSyncQueue =>
      List.unmodifiable(_pendingSyncQueue);
  int get pendingSyncCount => _pendingSyncQueue.length;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get authToken => _authToken;
  String? get syncedTripId => _syncedTripId;

  /// Restores cached active trip progress, saved trips, and pending offline
  /// sync operations from disk on app startup.
  Future<void> restoreFromDisk() async {
    final cache = FuntaLocalCacheService.instance;
    cache.onNetworkActivitySucceeded = () {
      if (_pendingSyncQueue.isNotEmpty) {
        unawaited(flushPendingSync());
      }
    };

    if (_isRestored) return;
    _isRestored = true;

    final multiJson = await cache.readJsonMap(_multiDayKey);
    if (multiJson != null) {
      _multiDay = MultiDayProgressSnapshot.fromJson(multiJson);
    }

    final singleJson = await cache.readJsonMap(_singleDayKey);
    if (singleJson != null) {
      _singleDay = SingleDayProgressSnapshot.fromJson(singleJson);
    }

    final savedList = await cache.readJsonList(_savedTripsKey);
    if (savedList != null) {
      _savedTrips
        ..clear()
        ..addAll(savedList.map(SavedTripSnapshot.fromJson));
    }

    final sessionJson = await cache.readJsonMap(_syncSessionKey);
    if (sessionJson != null) {
      final restoredTripId = (sessionJson['synced_trip_id'] as String?)?.trim();
      if ((_syncedTripId == null || _syncedTripId!.isEmpty) &&
          restoredTripId != null &&
          restoredTripId.isNotEmpty) {
        _syncedTripId = restoredTripId;
      }
    }

    final queueList = await cache.readJsonList(_syncQueueKey);
    if (queueList != null) {
      _pendingSyncQueue
        ..clear()
        ..addAll(queueList.map(OfflineSyncOperation.fromJson));
    }

    notifyListeners();
    _scheduleRetryTimerIfNeeded();
    if (_pendingSyncQueue.isNotEmpty) {
      unawaited(flushPendingSync());
    }
  }

  /// Called by app lifecycle observer when the app returns to foreground.
  Future<void> onAppResumed() async {
    if (_pendingSyncQueue.isNotEmpty) {
      await flushPendingSync();
    }
  }

  void setAuthSession({String? authToken, String? syncedTripId}) {
    _authToken = (authToken != null && authToken.trim().isNotEmpty)
        ? authToken.trim()
        : null;
    if (syncedTripId != null && syncedTripId.trim().isNotEmpty) {
      _syncedTripId = syncedTripId.trim();
    } else if (_authToken == null) {
      _syncedTripId = null;
    }
    unawaited(_persistSession());
    if (_authToken != null && _pendingSyncQueue.isNotEmpty) {
      unawaited(flushPendingSync());
    }
  }

  Future<void> syncItinerary(
    Map<String, dynamic> itinerary, {
    String? tripId,
  }) async {
    final token = _authToken;
    final targetId = (tripId != null && tripId.trim().isNotEmpty)
        ? tripId.trim()
        : _syncedTripId;
    if (targetId == null) return;

    await FuntaLocalCacheService.instance.writeCachedPayload(
      'trip_itinerary_${FuntaLocalCacheService.safeCacheSegment(targetId)}',
      itinerary,
    );

    if (token == null) {
      await _enqueueItinerarySync(
        tripId: targetId,
        itinerary: itinerary,
        token: null,
      );
      return;
    }

    try {
      await FuntaApiRepository.instance.updateTripItinerary(
        token: token,
        tripId: targetId,
        itinerary: itinerary,
      );
    } on FuntaApiException catch (e) {
      if (_shouldRetryStatus(e.statusCode)) {
        await _enqueueItinerarySync(
          tripId: targetId,
          itinerary: itinerary,
          token: token,
        );
      }
    } catch (_) {
      await _enqueueItinerarySync(
        tripId: targetId,
        itinerary: itinerary,
        token: token,
      );
    }
  }

  Future<void> queueCreateTrip(
    TripModel trip, {
    String? token,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final localId =
        trip.id.trim().isNotEmpty ? trip.id.trim() : 'offline_trip_$nowMs';
    final offlineTrip = trip.copyWith(id: localId);
    final tripJson = offlineTrip.toJson();

    await FuntaLocalCacheService.instance.addOfflineCreatedTrip(tripJson);

    _pendingSyncQueue.removeWhere(
      (op) => op.type == 'create_trip' && op.targetId == localId,
    );
    _pendingSyncQueue.add(
      OfflineSyncOperation(
        type: 'create_trip',
        targetId: localId,
        token: token ?? _authToken,
        payload: tripJson,
        queuedAtMs: nowMs,
      ),
    );
    await _persistSyncQueue();
    _scheduleRetryTimerIfNeeded();
    notifyListeners();
  }

  void _syncProgressToApi({
    List<String>? visitedStopIds,
    int? activeDayIdx,
    bool? isCompleted,
  }) {
    final token = _authToken;
    final targetId = _syncedTripId;
    if (targetId == null) return;

    if (token == null) {
      unawaited(
        _enqueueProgressSync(
          tripId: targetId,
          token: null,
          visitedStopIds: visitedStopIds,
          activeDayIdx: activeDayIdx,
          isCompleted: isCompleted,
        ),
      );
      return;
    }

    FuntaApiRepository.instance
        .updateTripProgress(
      token: token,
      tripId: targetId,
      visitedStopIds: visitedStopIds,
      activeDayIdx: activeDayIdx,
      isCompleted: isCompleted,
    )
        .then((_) {
      _lastSyncedAt = DateTime.now();
    }).catchError((Object error) {
      final shouldQueue =
          error is! FuntaApiException || _shouldRetryStatus(error.statusCode);
      if (shouldQueue) {
        unawaited(
          _enqueueProgressSync(
            tripId: targetId,
            token: token,
            visitedStopIds: visitedStopIds,
            activeDayIdx: activeDayIdx,
            isCompleted: isCompleted,
          ),
        );
      }
      return null;
    });
  }

  Future<void> _enqueueProgressSync({
    required String tripId,
    required String? token,
    List<String>? visitedStopIds,
    int? activeDayIdx,
    bool? isCompleted,
  }) async {
    final existingIdx = _pendingSyncQueue.indexWhere(
      (op) => op.type == 'trip_progress' && op.targetId == tripId,
    );
    final mergedPayload = <String, dynamic>{
      if (existingIdx >= 0) ..._pendingSyncQueue[existingIdx].payload,
      if (visitedStopIds != null) 'visited_stop_ids': visitedStopIds,
      if (activeDayIdx != null) 'active_day_idx': activeDayIdx,
      if (isCompleted != null) 'is_completed': isCompleted,
    };

    final op = OfflineSyncOperation(
      type: 'trip_progress',
      targetId: tripId,
      token: token ??
          (existingIdx >= 0 ? _pendingSyncQueue[existingIdx].token : null),
      payload: mergedPayload,
      queuedAtMs: DateTime.now().millisecondsSinceEpoch,
    );

    if (existingIdx >= 0) {
      _pendingSyncQueue[existingIdx] = op;
    } else {
      _pendingSyncQueue.add(op);
    }

    await _persistSyncQueue();
    _scheduleRetryTimerIfNeeded();
    notifyListeners();
  }

  Future<void> _enqueueItinerarySync({
    required String tripId,
    required Map<String, dynamic> itinerary,
    required String? token,
  }) async {
    _pendingSyncQueue.removeWhere(
      (op) => op.type == 'trip_itinerary' && op.targetId == tripId,
    );
    _pendingSyncQueue.add(
      OfflineSyncOperation(
        type: 'trip_itinerary',
        targetId: tripId,
        token: token,
        payload: itinerary,
        queuedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _persistSyncQueue();
    _scheduleRetryTimerIfNeeded();
    notifyListeners();
  }

  /// Flushes queued offline mutations (`create_trip`, `trip_itinerary`,
  /// `trip_progress`) to the backend when connection is available.
  Future<int> flushPendingSync() async {
    if (_isSyncing || _pendingSyncQueue.isEmpty) return 0;
    _isSyncing = true;
    notifyListeners();

    int syncedCount = 0;
    final remaining = <OfflineSyncOperation>[];
    bool networkHalted = false;

    try {
      final snapshot = List<OfflineSyncOperation>.from(_pendingSyncQueue);
      for (int i = 0; i < snapshot.length; i++) {
        final op = snapshot[i];
        if (networkHalted) {
          remaining.add(op);
          continue;
        }

        final token = (op.token != null && op.token!.trim().isNotEmpty)
            ? op.token!.trim()
            : _authToken;
        if (token == null || token.isEmpty) {
          remaining.add(op);
          continue;
        }

        try {
          if (op.type == 'create_trip') {
            final model = TripModel.fromJson(op.payload);
            await AuthTripRepository.instance.createTrip(
              token: token,
              trip: model,
            );
            await FuntaLocalCacheService.instance
                .removeOfflineCreatedTrip(op.targetId);
          } else if (op.type == 'trip_itinerary') {
            await FuntaApiRepository.instance.updateTripItinerary(
              token: token,
              tripId: op.targetId,
              itinerary: op.payload,
            );
          } else if (op.type == 'trip_progress') {
            final rawVisited = op.payload['visited_stop_ids'];
            final visited = rawVisited is List
                ? rawVisited.map((e) => e.toString()).toList()
                : null;
            final activeDayIdx =
                (op.payload['active_day_idx'] as num?)?.toInt();
            final isCompleted = op.payload['is_completed'] as bool?;
            await FuntaApiRepository.instance.updateTripProgress(
              token: token,
              tripId: op.targetId,
              visitedStopIds: visited,
              activeDayIdx: activeDayIdx,
              isCompleted: isCompleted,
            );
          }
          syncedCount++;
          _lastSyncedAt = DateTime.now();
        } on AuthTripApiException catch (e) {
          if (_shouldRetryStatus(e.statusCode)) {
            remaining.add(op);
            networkHalted = true;
          } else if (e.statusCode == 401) {
            remaining.add(op);
          }
        } on FuntaApiException catch (e) {
          if (_shouldRetryStatus(e.statusCode)) {
            remaining.add(op);
            networkHalted = true;
          } else if (e.statusCode == 401) {
            remaining.add(op);
          }
        } catch (_) {
          remaining.add(op);
          networkHalted = true;
        }
      }

      _pendingSyncQueue
        ..clear()
        ..addAll(remaining);
      await _persistSyncQueue();
    } finally {
      _isSyncing = false;
      _scheduleRetryTimerIfNeeded();
      notifyListeners();
    }

    return syncedCount;
  }

  static bool _shouldRetryStatus(int statusCode) =>
      statusCode <= 0 ||
      statusCode == 408 ||
      statusCode == 429 ||
      statusCode >= 500;

  void _scheduleRetryTimerIfNeeded() {
    if (_pendingSyncQueue.isEmpty) {
      _retryTimer?.cancel();
      _retryTimer = null;
      return;
    }
    _retryTimer ??= Timer.periodic(
      const Duration(seconds: 25),
      (_) {
        if (_pendingSyncQueue.isEmpty) {
          _retryTimer?.cancel();
          _retryTimer = null;
          return;
        }
        unawaited(flushPendingSync());
      },
    );
  }

  Future<void> _persistMultiDay() async {
    final snapshot = _multiDay;
    if (snapshot == null) {
      await FuntaLocalCacheService.instance.remove(_multiDayKey);
    } else {
      await FuntaLocalCacheService.instance.writeJsonMap(
        _multiDayKey,
        snapshot.toJson(),
      );
    }
  }

  Future<void> _persistSingleDay() async {
    final snapshot = _singleDay;
    if (snapshot == null) {
      await FuntaLocalCacheService.instance.remove(_singleDayKey);
    } else {
      await FuntaLocalCacheService.instance.writeJsonMap(
        _singleDayKey,
        snapshot.toJson(),
      );
    }
  }

  Future<void> _persistSavedTrips() async {
    await FuntaLocalCacheService.instance.writeJsonList(
      _savedTripsKey,
      _savedTrips.map((t) => t.toJson()).toList(),
    );
  }

  Future<void> _persistSession() async {
    await FuntaLocalCacheService.instance.writeJsonMap(_syncSessionKey, {
      if (_syncedTripId != null) 'synced_trip_id': _syncedTripId,
    });
  }

  Future<void> _persistSyncQueue() async {
    await FuntaLocalCacheService.instance.writeJsonList(
      _syncQueueKey,
      _pendingSyncQueue.map((op) => op.toJson()).toList(),
    );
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
    unawaited(_persistSavedTrips());
    notifyListeners();
  }

  void removeSavedTrip(String id) {
    final before = _savedTrips.length;
    _savedTrips.removeWhere((t) => t.id == id);
    if (_savedTrips.length != before) {
      unawaited(_persistSavedTrips());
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
    unawaited(_persistMultiDay());
    notifyListeners();
    final visitedIds =
        visitedMap.entries.where((e) => e.value).map((e) => e.key).toList();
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
    unawaited(_persistMultiDay());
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
    unawaited(_persistSingleDay());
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
    unawaited(_persistSingleDay());
    notifyListeners();
    _syncProgressToApi(isCompleted: true);
  }
}
