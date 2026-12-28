class AuthUser {
  final String id;
  final String name;
  final String email;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
      };
}

class AuthSession {
  final String token;
  final AuthUser user;

  const AuthSession({
    required this.token,
    required this.user,
  });

  String get name => user.name;
  String get email => user.email;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return AuthSession(
      token: (json['token'] as String?) ?? '',
      user: userJson is Map<String, dynamic>
          ? AuthUser.fromJson(userJson)
          : AuthUser(
              id: (json['user_id'] as String?) ?? '',
              name: (json['name'] as String?) ?? '',
              email: (json['email'] as String?) ?? '',
            ),
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'user': user.toJson(),
      };
}

class TripModel {
  final String id;
  final String title;
  final String city;
  final String dateRange;
  final int destinationCount;
  final double totalDistanceKm;
  final String status;
  final bool isMultiDay;
  final int durationDays;
  final bool isCustom;
  final String planMode;
  final String transport;
  final String hotel;
  final String? imageAsset;
  final int completedAtMs;

  const TripModel({
    required this.id,
    required this.title,
    required this.city,
    required this.dateRange,
    required this.destinationCount,
    required this.totalDistanceKm,
    required this.status,
    this.isMultiDay = false,
    this.durationDays = 1,
    this.isCustom = false,
    this.planMode = 'picked',
    this.transport = 'Public Transit',
    this.hotel = '',
    this.imageAsset,
    this.completedAtMs = 0,
  });

  String get tripType => isMultiDay || durationDays > 1 ? 'multi_day' : 'single_day';

  String get durationShort => '${durationDays <= 0 ? 1 : durationDays}-Day';

  String get durationLabel {
    final days = durationDays <= 0 ? 1 : durationDays;
    return days == 1 ? '1 Day' : '$days Days';
  }

  String get planModeLabel => isCustom ? 'Build From Scratch' : 'Picked For You';

  factory TripModel.fromJson(Map<String, dynamic> json) {
    final destCount = (json['destination_count'] as num?)?.toInt() ?? 0;
    final rawTripType = (json['trip_type'] as String?)?.trim().toLowerCase();
    final rawDays = (json['duration_days'] as num?)?.toInt();
    final inferredMulti = json['is_multi_day'] is bool
        ? json['is_multi_day'] as bool
        : (rawTripType == 'multi_day' ||
            (rawDays != null && rawDays > 1) ||
            (rawTripType == null && rawDays == null && destCount > 4));
    final durationDays = rawDays != null && rawDays > 0
        ? rawDays
        : (inferredMulti ? 3 : 1);
    final rawPlanMode = (json['plan_mode'] as String?)?.trim().toLowerCase();
    final isCustom = json['is_custom'] is bool
        ? json['is_custom'] as bool
        : (rawPlanMode == 'from_scratch' || rawPlanMode == 'custom');
    final planMode = (rawPlanMode != null && rawPlanMode.isNotEmpty)
        ? rawPlanMode
        : (isCustom ? 'from_scratch' : 'picked');
    final rawTransport = (json['transport'] as String?)?.trim() ?? '';
    final rawImage = (json['image_asset'] as String?)?.trim();

    return TripModel(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      dateRange: (json['date_range'] as String?) ?? '',
      destinationCount: destCount,
      totalDistanceKm: (json['total_distance_km'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] as String?) ?? 'Draft',
      isMultiDay: inferredMulti || durationDays > 1,
      durationDays: durationDays,
      isCustom: isCustom,
      planMode: planMode,
      transport: rawTransport.isEmpty ? 'Public Transit' : rawTransport,
      hotel: (json['hotel'] as String?)?.trim() ?? '',
      imageAsset: (rawImage != null && rawImage.isNotEmpty) ? rawImage : null,
      completedAtMs: (json['completed_at_ms'] as num?)?.toInt() ?? 0,
    );
  }

  TripModel copyWith({
    String? id,
    String? title,
    String? city,
    String? dateRange,
    int? destinationCount,
    double? totalDistanceKm,
    String? status,
    bool? isMultiDay,
    int? durationDays,
    bool? isCustom,
    String? planMode,
    String? transport,
    String? hotel,
    String? imageAsset,
    int? completedAtMs,
  }) {
    return TripModel(
      id: id ?? this.id,
      title: title ?? this.title,
      city: city ?? this.city,
      dateRange: dateRange ?? this.dateRange,
      destinationCount: destinationCount ?? this.destinationCount,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      status: status ?? this.status,
      isMultiDay: isMultiDay ?? this.isMultiDay,
      durationDays: durationDays ?? this.durationDays,
      isCustom: isCustom ?? this.isCustom,
      planMode: planMode ?? this.planMode,
      transport: transport ?? this.transport,
      hotel: hotel ?? this.hotel,
      imageAsset: imageAsset ?? this.imageAsset,
      completedAtMs: completedAtMs ?? this.completedAtMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'city': city,
        'date_range': dateRange,
        'destination_count': destinationCount,
        'total_distance_km': totalDistanceKm,
        'status': status,
        'trip_type': tripType,
        'duration_days': durationDays,
        'is_multi_day': isMultiDay,
        'is_custom': isCustom,
        'plan_mode': planMode,
        'transport': transport,
        'hotel': hotel,
        if (imageAsset != null) 'image_asset': imageAsset,
        'completed_at_ms': completedAtMs,
      };
}
