import '../data/active_single_day_trip_data.dart';
import '../screens/single_day_choose_destinations_screen.dart';
import '../screens/single_day_create_trip_screen.dart';
import 'multi_day_models.dart';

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
  final String
      type; // 'trip_progress' | 'trip_itinerary' | 'create_trip' | 'save_saved_trip' | 'delete_saved_trip'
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
