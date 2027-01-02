import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/active_single_day_trip_data.dart';
import '../models/multi_day_models.dart';
import '../models/trip_progress_models.dart';
import '../models/trip_tools_models.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../repositories/funta_api_repository.dart';
import 'local_cache_service.dart';

export '../models/trip_progress_models.dart';
export '../models/trip_tools_models.dart';

class ActiveTripProgressService extends ChangeNotifier {
  ActiveTripProgressService._();

  static final ActiveTripProgressService instance =
      ActiveTripProgressService._();

  static const String _multiDayKey = 'active_multi_day_progress';
  static const String _singleDayKey = 'active_single_day_progress';
  static const String _savedTripsKey = 'saved_trips_snapshots';
  static const String _syncSessionKey = 'active_sync_session';
  static const String _syncQueueKey = 'offline_sync_queue_v1';
  static const String _expensesKey = 'trip_expenses_v1';
  static const String _checklistsKey = 'trip_checklists_v1';
  static const String _journalsKey = 'trip_journals_v1';
  static const String _offlineBundlesKey = 'offline_trip_bundles_v1';
  static const String _savedSyncedMetaKey = 'saved_trips_sync_meta_v1';

  MultiDayProgressSnapshot? _multiDay;
  SingleDayProgressSnapshot? _singleDay;
  final List<SavedTripSnapshot> _savedTrips = [];
  final List<OfflineSyncOperation> _pendingSyncQueue = [];
  final Map<String, List<TripExpenseEntry>> _expensesByTripKey = {};
  final Map<String, List<TripChecklistItem>> _checklistsByTripKey = {};
  final Map<String, Map<String, StopJournalEntry>> _journalsByTripKey = {};
  final Map<String, Map<String, dynamic>> _offlineBundlesByTripKey = {};
  String? _authToken;
  String? _syncedTripId;
  bool _isRestored = false;
  bool _isSyncing = false;
  bool _isSyncingSavedTrips = false;
  DateTime? _lastSyncedAt;
  DateTime? _savedTripsLastSyncedAt;
  Timer? _retryTimer;

  MultiDayProgressSnapshot? get multiDaySnapshot => _multiDay;
  SingleDayProgressSnapshot? get singleDaySnapshot => _singleDay;
  List<SavedTripSnapshot> get savedTrips => List.unmodifiable(_savedTrips);
  List<OfflineSyncOperation> get pendingSyncQueue =>
      List.unmodifiable(_pendingSyncQueue);
  int get pendingSyncCount => _pendingSyncQueue.length;
  int get pendingSavedSyncCount => _pendingSyncQueue
      .where(
        (op) => op.type == 'save_saved_trip' || op.type == 'delete_saved_trip',
      )
      .length;
  bool get isSyncing => _isSyncing;
  bool get isSyncingSavedTrips => _isSyncingSavedTrips;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  DateTime? get savedTripsLastSyncedAt => _savedTripsLastSyncedAt;
  String? get authToken => _authToken;
  String? get syncedTripId => _syncedTripId;

  @visibleForTesting
  void resetForTest() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _multiDay = null;
    _singleDay = null;
    _savedTrips.clear();
    _pendingSyncQueue.clear();
    _expensesByTripKey.clear();
    _checklistsByTripKey.clear();
    _journalsByTripKey.clear();
    _offlineBundlesByTripKey.clear();
    _authToken = null;
    _syncedTripId = null;
    _isRestored = false;
    _isSyncing = false;
    _isSyncingSavedTrips = false;
    _lastSyncedAt = null;
    _savedTripsLastSyncedAt = null;
    FuntaLocalCacheService.instance.onNetworkActivitySucceeded = null;
  }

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

    final savedSyncMeta = await cache.readJsonMap(_savedSyncedMetaKey);
    if (savedSyncMeta != null) {
      final lastMs = (savedSyncMeta['last_synced_ms'] as num?)?.toInt();
      if (lastMs != null && lastMs > 0) {
        _savedTripsLastSyncedAt = DateTime.fromMillisecondsSinceEpoch(lastMs);
      }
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

    final expensesMap = await cache.readJsonMap(_expensesKey);
    if (expensesMap != null) {
      _expensesByTripKey.clear();
      expensesMap.forEach((key, value) {
        if (value is List) {
          final entries = value
              .whereType<Map>()
              .map((m) => TripExpenseEntry.fromJson(
                    Map<String, dynamic>.from(m),
                  ))
              .toList();
          if (entries.isNotEmpty) {
            _expensesByTripKey[key] = entries;
          }
        }
      });
    }

    final checklistsMap = await cache.readJsonMap(_checklistsKey);
    if (checklistsMap != null) {
      _checklistsByTripKey.clear();
      checklistsMap.forEach((key, value) {
        if (value is List) {
          final items = value
              .whereType<Map>()
              .map((m) => TripChecklistItem.fromJson(
                    Map<String, dynamic>.from(m),
                  ))
              .toList();
          if (items.isNotEmpty) {
            _checklistsByTripKey[key] = items;
          }
        }
      });
    }

    final journalsMap = await cache.readJsonMap(_journalsKey);
    if (journalsMap != null) {
      _journalsByTripKey.clear();
      journalsMap.forEach((tripKey, value) {
        if (value is Map) {
          final bucket = <String, StopJournalEntry>{};
          value.forEach((stopKey, rawEntry) {
            if (rawEntry is Map) {
              bucket[stopKey.toString()] = StopJournalEntry.fromJson(
                Map<String, dynamic>.from(rawEntry),
              );
            }
          });
          if (bucket.isNotEmpty) {
            _journalsByTripKey[tripKey] = bucket;
          }
        }
      });
    }

    final offlineBundlesMap = await cache.readJsonMap(_offlineBundlesKey);
    if (offlineBundlesMap != null) {
      _offlineBundlesByTripKey.clear();
      offlineBundlesMap.forEach((tripKey, rawBundle) {
        if (rawBundle is Map) {
          _offlineBundlesByTripKey[tripKey] =
              Map<String, dynamic>.from(rawBundle);
        }
      });
    }

    notifyListeners();
    _scheduleRetryTimerIfNeeded();
    if (_pendingSyncQueue.isNotEmpty) {
      unawaited(flushPendingSync());
    }
    if (_authToken != null) {
      unawaited(syncSavedTripsFromServer());
    }
  }

  /// Called by app lifecycle observer when the app returns to foreground.
  Future<void> onAppResumed() async {
    if (_pendingSyncQueue.isNotEmpty) {
      await flushPendingSync();
    }
    if (_authToken != null) {
      await syncSavedTripsFromServer();
    }
  }

  void setAuthSession({String? authToken, String? syncedTripId}) {
    final prevToken = _authToken;
    final nextToken = (authToken != null && authToken.trim().isNotEmpty)
        ? authToken.trim()
        : null;
    final accountChanged = prevToken != null && prevToken != nextToken;

    _authToken = nextToken;
    if (syncedTripId != null && syncedTripId.trim().isNotEmpty) {
      _syncedTripId = syncedTripId.trim();
    } else if (_authToken == null) {
      _syncedTripId = null;
    }

    if (accountChanged) {
      _savedTrips.clear();
      _savedTripsLastSyncedAt = null;
      _pendingSyncQueue.removeWhere(
        (op) =>
            (op.type == 'save_saved_trip' || op.type == 'delete_saved_trip') &&
            (op.token == null || op.token == prevToken),
      );
      unawaited(_persistSavedTrips());
      unawaited(_persistSavedSyncMeta());
      unawaited(_persistSyncQueue());
      notifyListeners();
    }

    unawaited(_persistSession());
    if (_authToken != null && _pendingSyncQueue.isNotEmpty) {
      unawaited(flushPendingSync());
    }
    if (_authToken != null && prevToken != _authToken) {
      unawaited(syncSavedTripsFromServer());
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
          } else if (op.type == 'save_saved_trip') {
            await FuntaApiRepository.instance.upsertSavedTrip(
              token: token,
              savedTrip: op.payload,
            );
          } else if (op.type == 'delete_saved_trip') {
            await FuntaApiRepository.instance.deleteSavedTrip(
              token: token,
              savedTripId: op.targetId,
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

  Future<void> _persistSavedSyncMeta() async {
    if (_savedTripsLastSyncedAt == null) {
      await FuntaLocalCacheService.instance.remove(_savedSyncedMetaKey);
      return;
    }
    await FuntaLocalCacheService.instance.writeJsonMap(_savedSyncedMetaKey, {
      'last_synced_ms': _savedTripsLastSyncedAt!.millisecondsSinceEpoch,
    });
  }

  Future<void> _enqueueSavedTripSync({
    required String type, // 'save_saved_trip' | 'delete_saved_trip'
    required String savedId,
    required String? token,
    Map<String, dynamic> payload = const {},
  }) async {
    _pendingSyncQueue.removeWhere(
      (op) =>
          (op.type == 'save_saved_trip' || op.type == 'delete_saved_trip') &&
          op.targetId == savedId,
    );
    _pendingSyncQueue.add(
      OfflineSyncOperation(
        type: type,
        targetId: savedId,
        token: token,
        payload: payload,
        queuedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _persistSyncQueue();
    _scheduleRetryTimerIfNeeded();
    notifyListeners();
  }

  Future<bool> syncSavedTripsFromServer() async {
    final token = _authToken;
    if (token == null || token.trim().isEmpty) return false;
    if (_isSyncingSavedTrips) return false;

    _isSyncingSavedTrips = true;
    notifyListeners();

    try {
      if (_pendingSyncQueue.isNotEmpty) {
        await flushPendingSync();
      }

      final pendingDeletes = _pendingSyncQueue
          .where((op) => op.type == 'delete_saved_trip')
          .map((op) => op.targetId)
          .where((id) => id.isNotEmpty)
          .toSet();

      final pendingSavesById = <String, Map<String, dynamic>>{};
      for (final op in _pendingSyncQueue) {
        if (op.type == 'save_saved_trip' &&
            op.targetId.isNotEmpty &&
            !pendingDeletes.contains(op.targetId)) {
          pendingSavesById[op.targetId] = Map<String, dynamic>.from(op.payload);
        }
      }

      // First-time migration: push any pre-existing local snapshots created before sync existed.
      if (_savedTripsLastSyncedAt == null && _savedTrips.isNotEmpty) {
        for (final local in _savedTrips) {
          if (local.id.isNotEmpty &&
              !pendingDeletes.contains(local.id) &&
              !pendingSavesById.containsKey(local.id)) {
            pendingSavesById[local.id] = local.toJson();
          }
        }
      }

      final remoteMaps = await FuntaApiRepository.instance.syncSavedTrips(
        token: token,
        savedTrips: pendingSavesById.values.toList(),
        deletedIds: pendingDeletes.toList(),
      );

      final mergedById = <String, SavedTripSnapshot>{};
      for (final raw in remoteMaps) {
        final snap = SavedTripSnapshot.fromJson(raw);
        if (snap.id.isEmpty || pendingDeletes.contains(snap.id)) continue;
        mergedById[snap.id] = snap;
      }

      for (final entry in pendingSavesById.entries) {
        final localSnap = SavedTripSnapshot.fromJson(entry.value);
        if (localSnap.id.isEmpty || pendingDeletes.contains(localSnap.id)) {
          continue;
        }
        final existing = mergedById[localSnap.id];
        if (existing == null || localSnap.savedAtMs >= existing.savedAtMs) {
          mergedById[localSnap.id] = localSnap;
        }
      }

      final mergedList = mergedById.values.toList()
        ..sort((a, b) => b.savedAtMs.compareTo(a.savedAtMs));

      _savedTrips
        ..clear()
        ..addAll(mergedList);
      _savedTripsLastSyncedAt = DateTime.now();

      // Clear successfully synced saved ops if sync endpoint succeeded.
      final hadPendingSavedOps = _pendingSyncQueue.any(
        (op) => op.type == 'save_saved_trip' || op.type == 'delete_saved_trip',
      );
      if (hadPendingSavedOps) {
        _pendingSyncQueue.removeWhere(
          (op) =>
              op.type == 'save_saved_trip' || op.type == 'delete_saved_trip',
        );
        await _persistSyncQueue();
      }

      await Future.wait([
        _persistSavedTrips(),
        _persistSavedSyncMeta(),
      ]);
      return true;
    } catch (_) {
      return false;
    } finally {
      _isSyncingSavedTrips = false;
      _scheduleRetryTimerIfNeeded();
      notifyListeners();
    }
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

    final token = _authToken;
    final payload = snapshot.toJson();
    if (token == null) {
      unawaited(
        _enqueueSavedTripSync(
          type: 'save_saved_trip',
          savedId: snapshot.id,
          token: null,
          payload: payload,
        ),
      );
      return;
    }

    _pendingSyncQueue.removeWhere(
      (op) =>
          (op.type == 'save_saved_trip' || op.type == 'delete_saved_trip') &&
          op.targetId == snapshot.id,
    );
    FuntaApiRepository.instance
        .upsertSavedTrip(token: token, savedTrip: payload)
        .then<void>((_) {
      _savedTripsLastSyncedAt = DateTime.now();
      unawaited(_persistSavedSyncMeta());
    }).catchError((Object error) {
      final shouldQueue =
          error is! FuntaApiException || _shouldRetryStatus(error.statusCode);
      if (shouldQueue) {
        unawaited(
          _enqueueSavedTripSync(
            type: 'save_saved_trip',
            savedId: snapshot.id,
            token: token,
            payload: payload,
          ),
        );
      }
    });
  }

  void removeSavedTrip(String id) {
    final before = _savedTrips.length;
    _savedTrips.removeWhere((t) => t.id == id);
    if (_savedTrips.length != before) {
      unawaited(_persistSavedTrips());
      notifyListeners();
    }

    final token = _authToken;
    _pendingSyncQueue.removeWhere(
      (op) => op.type == 'save_saved_trip' && op.targetId == id,
    );
    if (token == null) {
      unawaited(_persistSyncQueue());
      return;
    }

    FuntaApiRepository.instance
        .deleteSavedTrip(token: token, savedTripId: id)
        .then((_) {
      _savedTripsLastSyncedAt = DateTime.now();
      unawaited(_persistSavedSyncMeta());
    }).catchError((Object error) {
      final shouldQueue =
          error is! FuntaApiException || _shouldRetryStatus(error.statusCode);
      if (shouldQueue) {
        unawaited(
          _enqueueSavedTripSync(
            type: 'delete_saved_trip',
            savedId: id,
            token: token,
          ),
        );
      }
    });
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

  // ---------------------------------------------------------------------------
  // Actual Trip Expenses & Mode-Aware Prep Checklist
  // ---------------------------------------------------------------------------

  static String tripToolKey({
    required String tripName,
    required bool isMulti,
  }) {
    final normalized = tripName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return '${isMulti ? 'multi' : 'single'}_${normalized.isEmpty ? 'trip' : normalized}';
  }

  List<TripExpenseEntry> expensesForTrip(String tripKey) {
    final list = _expensesByTripKey[tripKey];
    if (list == null || list.isEmpty) return const [];
    final sorted = List<TripExpenseEntry>.from(list)
      ..sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    return List.unmodifiable(sorted);
  }

  int totalActualExpenseIdr(String tripKey) {
    final list = _expensesByTripKey[tripKey];
    if (list == null || list.isEmpty) return 0;
    return list.fold<int>(0, (sum, entry) => sum + entry.amountIdr);
  }

  Map<TripExpenseCategory, int> actualExpenseByCategory(String tripKey) {
    final totals = <TripExpenseCategory, int>{
      for (final category in TripExpenseCategory.values) category: 0,
    };
    final list = _expensesByTripKey[tripKey];
    if (list != null) {
      for (final entry in list) {
        totals[entry.category] =
            (totals[entry.category] ?? 0) + entry.amountIdr;
      }
    }
    return totals;
  }

  void addTripExpense(String tripKey, TripExpenseEntry entry) {
    final bucket = _expensesByTripKey.putIfAbsent(tripKey, () => []);
    bucket.add(entry);
    unawaited(_persistExpenses());
    notifyListeners();
  }

  void removeTripExpense(String tripKey, String expenseId) {
    final bucket = _expensesByTripKey[tripKey];
    if (bucket == null) return;
    final before = bucket.length;
    bucket.removeWhere((e) => e.id == expenseId);
    if (bucket.length != before) {
      if (bucket.isEmpty) {
        _expensesByTripKey.remove(tripKey);
      }
      unawaited(_persistExpenses());
      notifyListeners();
    }
  }

  List<TripChecklistItem> checklistForTrip(
    String tripKey, {
    required String transport,
  }) {
    final existing = _checklistsByTripKey[tripKey];
    if (existing != null && existing.isNotEmpty) {
      return List.unmodifiable(existing);
    }
    return List.unmodifiable(defaultChecklistForTransport(transport));
  }

  List<TripChecklistItem> _ensureChecklistBucket(
    String tripKey, {
    required String transport,
  }) {
    return _checklistsByTripKey.putIfAbsent(
      tripKey,
      () => defaultChecklistForTransport(transport),
    );
  }

  void toggleChecklistItem(
    String tripKey,
    String itemId, {
    required String transport,
  }) {
    final bucket = _ensureChecklistBucket(tripKey, transport: transport);
    final idx = bucket.indexWhere((item) => item.id == itemId);
    if (idx < 0) return;
    bucket[idx] = bucket[idx].copyWith(isChecked: !bucket[idx].isChecked);
    unawaited(_persistChecklists());
    notifyListeners();
  }

  void addChecklistItem(
    String tripKey,
    String label, {
    required String transport,
  }) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;
    final bucket = _ensureChecklistBucket(tripKey, transport: transport);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    bucket.add(
      TripChecklistItem(
        id: 'custom_$nowMs',
        label: trimmed,
        isChecked: false,
        isCustom: true,
      ),
    );
    unawaited(_persistChecklists());
    notifyListeners();
  }

  void removeChecklistItem(
    String tripKey,
    String itemId, {
    required String transport,
  }) {
    final bucket = _ensureChecklistBucket(tripKey, transport: transport);
    final before = bucket.length;
    bucket.removeWhere((item) => item.id == itemId);
    if (bucket.length != before) {
      unawaited(_persistChecklists());
      notifyListeners();
    }
  }

  void resetChecklistChecks(
    String tripKey, {
    required String transport,
  }) {
    final bucket = _ensureChecklistBucket(tripKey, transport: transport);
    for (int i = 0; i < bucket.length; i++) {
      bucket[i] = bucket[i].copyWith(isChecked: false);
    }
    unawaited(_persistChecklists());
    notifyListeners();
  }

  Future<void> _persistExpenses() async {
    final payload = <String, dynamic>{};
    _expensesByTripKey.forEach((key, list) {
      payload[key] = list.map((e) => e.toJson()).toList();
    });
    await FuntaLocalCacheService.instance.writeJsonMap(_expensesKey, payload);
  }

  Future<void> _persistChecklists() async {
    final payload = <String, dynamic>{};
    _checklistsByTripKey.forEach((key, list) {
      payload[key] = list.map((item) => item.toJson()).toList();
    });
    await FuntaLocalCacheService.instance.writeJsonMap(_checklistsKey, payload);
  }

  // ---------------------------------------------------------------------------
  // Stop Journal (Notes, Rating & Memory Photo per Stop)
  // ---------------------------------------------------------------------------

  static String stopJournalKey({
    required String stopId,
    int? dayIndex,
  }) {
    final cleanId = stopId.trim().isEmpty ? 'stop' : stopId.trim();
    return dayIndex != null ? 'd${dayIndex}_$cleanId' : cleanId;
  }

  List<StopJournalEntry> journalsForTrip(String tripKey) {
    final bucket = _journalsByTripKey[tripKey];
    if (bucket == null || bucket.isEmpty) return const [];
    final entries = bucket.values.where((e) => e.hasContent).toList()
      ..sort((a, b) {
        final dayCompare = (a.dayNumber ?? 0).compareTo(b.dayNumber ?? 0);
        if (dayCompare != 0) return dayCompare;
        return b.updatedAtMs.compareTo(a.updatedAtMs);
      });
    return List.unmodifiable(entries);
  }

  StopJournalEntry? journalForStop(String tripKey, String stopKey) {
    final entry = _journalsByTripKey[tripKey]?[stopKey];
    if (entry == null || !entry.hasContent) return null;
    return entry;
  }

  void saveStopJournal(String tripKey, StopJournalEntry entry) {
    if (!entry.hasContent) {
      removeStopJournal(tripKey, entry.stopKey);
      return;
    }
    final bucket = _journalsByTripKey.putIfAbsent(tripKey, () => {});
    bucket[entry.stopKey] = entry;
    unawaited(_persistJournals());
    notifyListeners();
  }

  void removeStopJournal(String tripKey, String stopKey) {
    final bucket = _journalsByTripKey[tripKey];
    if (bucket == null) return;
    final removed = bucket.remove(stopKey);
    if (removed != null) {
      if (bucket.isEmpty) {
        _journalsByTripKey.remove(tripKey);
      }
      unawaited(_persistJournals());
      notifyListeners();
    }
  }

  Future<void> _persistJournals() async {
    final payload = <String, dynamic>{};
    _journalsByTripKey.forEach((tripKey, bucket) {
      payload[tripKey] = {
        for (final entry in bucket.entries) entry.key: entry.value.toJson(),
      };
    });
    await FuntaLocalCacheService.instance.writeJsonMap(_journalsKey, payload);
  }

  // ---------------------------------------------------------------------------
  // Offline Trip Pack Cache (Stops, Coordinates, Hours & Transit Summary)
  // ---------------------------------------------------------------------------

  bool isTripOfflineCached(String tripKey) =>
      _offlineBundlesByTripKey.containsKey(tripKey);

  DateTime? offlineCachedAt(String tripKey) {
    final raw = _offlineBundlesByTripKey[tripKey];
    final ms = (raw?['cached_at_ms'] as num?)?.toInt();
    if (ms == null || ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Map<String, dynamic>? offlineTripBundleFor(String tripKey) {
    final raw = _offlineBundlesByTripKey[tripKey];
    return raw == null ? null : Map<String, dynamic>.from(raw);
  }

  Future<void> saveOfflineTripBundle({
    required String tripKey,
    required String tripName,
    required String city,
    required String hotel,
    required String transport,
    required bool isMulti,
    required List<Map<String, dynamic>> stops,
    String? distLabel,
    int? totalEstimatedIdr,
    String? departureTime,
    String? returnTime,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final bundle = <String, dynamic>{
      'trip_key': tripKey,
      'trip_name': tripName,
      'city': city,
      'hotel': hotel,
      'transport': transport,
      'is_multi': isMulti,
      if (distLabel != null) 'dist_label': distLabel,
      if (totalEstimatedIdr != null) 'total_estimated_idr': totalEstimatedIdr,
      if (departureTime != null) 'departure_time': departureTime,
      if (returnTime != null) 'return_time': returnTime,
      'stops': stops,
      'cached_at_ms': nowMs,
    };
    _offlineBundlesByTripKey[tripKey] = bundle;
    await FuntaLocalCacheService.instance.writeJsonMap(
      _offlineBundlesKey,
      _offlineBundlesByTripKey,
    );
    await FuntaLocalCacheService.instance.writeCachedPayload(
      'offline_trip_pack_${FuntaLocalCacheService.safeCacheSegment(tripKey)}',
      bundle,
    );
    notifyListeners();
  }
}
