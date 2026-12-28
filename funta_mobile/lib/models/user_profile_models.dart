class UserProfileStats {
  final int completedTrips;
  final int savedPlaces;
  final int visitedCities;

  const UserProfileStats({
    this.completedTrips = 0,
    this.savedPlaces = 0,
    this.visitedCities = 0,
  });

  factory UserProfileStats.fromJson(Map<String, dynamic> json) {
    return UserProfileStats(
      completedTrips: (json['completed_trips'] as num?)?.toInt() ?? 0,
      savedPlaces: (json['saved_places'] as num?)?.toInt() ?? 0,
      visitedCities: (json['visited_cities'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'completed_trips': completedTrips,
        'saved_places': savedPlaces,
        'visited_cities': visitedCities,
      };
}

class UserProfileData {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String homeCity;
  final String bio;
  final String badge;
  final List<String> travelInterests;
  final UserProfileStats stats;

  const UserProfileData({
    this.id = '',
    required this.name,
    required this.email,
    this.phone = '+62 812 3456 7890',
    this.homeCity = 'Jakarta, Indonesia',
    this.bio = 'Weekend explorer chasing sunrises across Java & Denpasar.',
    this.badge = 'Explorer',
    this.travelInterests = const [
      'Nature',
      'Culture',
      'Food',
      'Wellness',
    ],
    this.stats = const UserProfileStats(),
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    final rawInterests = json['travel_interests'];
    final interests = rawInterests is List
        ? rawInterests.whereType<String>().toList()
        : const <String>[];
    final rawStats = json['stats'];
    return UserProfileData(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      homeCity: (json['home_city'] as String?) ?? 'Jakarta, Indonesia',
      bio: (json['bio'] as String?) ?? '',
      badge: (json['badge'] as String?) ?? 'Explorer',
      travelInterests: interests,
      stats: rawStats is Map<String, dynamic>
          ? UserProfileStats.fromJson(rawStats)
          : const UserProfileStats(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'home_city': homeCity,
        'bio': bio,
        'badge': badge,
        'travel_interests': travelInterests,
        'stats': stats.toJson(),
      };

  UserProfileData copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? homeCity,
    String? bio,
    String? badge,
    List<String>? travelInterests,
    UserProfileStats? stats,
  }) {
    return UserProfileData(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      homeCity: homeCity ?? this.homeCity,
      bio: bio ?? this.bio,
      badge: badge ?? this.badge,
      travelInterests: travelInterests ?? this.travelInterests,
      stats: stats ?? this.stats,
    );
  }

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'IP';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}

enum TravelDailyPace { relaxed, balanced, fast }

enum TravelTransportMode { car, transit, cycling, walking }

enum TravelBudgetTier { budget, mid, luxury }

class TravelPreferencesData {
  final TravelDailyPace dailyPace;
  final List<String> interests;
  final TravelTransportMode transport;
  final TravelBudgetTier budget;
  final bool earlyMorningStarts;
  final bool avoidTollRoads;

  const TravelPreferencesData({
    this.dailyPace = TravelDailyPace.balanced,
    this.interests = const ['Nature', 'Culture', 'Food', 'Wellness'],
    this.transport = TravelTransportMode.car,
    this.budget = TravelBudgetTier.mid,
    this.earlyMorningStarts = true,
    this.avoidTollRoads = false,
  });

  factory TravelPreferencesData.fromJson(Map<String, dynamic> json) {
    final rawPace = (json['daily_pace'] as String? ?? 'balanced').toLowerCase();
    final pace = rawPace == 'relaxed'
        ? TravelDailyPace.relaxed
        : rawPace == 'fast'
            ? TravelDailyPace.fast
            : TravelDailyPace.balanced;

    final rawTransport = (json['transport'] as String? ?? 'car').toLowerCase();
    final transport = switch (rawTransport) {
      'transit' => TravelTransportMode.transit,
      'cycling' || 'bike' || 'bicycle' => TravelTransportMode.cycling,
      'walking' || 'walk' || 'foot' => TravelTransportMode.walking,
      _ => TravelTransportMode.car,
    };

    final rawBudget = (json['budget'] as String? ?? 'mid').toLowerCase();
    final budget = rawBudget == 'budget'
        ? TravelBudgetTier.budget
        : rawBudget == 'luxury'
            ? TravelBudgetTier.luxury
            : TravelBudgetTier.mid;

    final rawInterests = json['interests'];
    final interests = rawInterests is List
        ? rawInterests.whereType<String>().toList()
        : const <String>[];

    return TravelPreferencesData(
      dailyPace: pace,
      interests: interests,
      transport: transport,
      budget: budget,
      earlyMorningStarts: (json['early_morning_starts'] as bool?) ?? true,
      avoidTollRoads: (json['avoid_toll_roads'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'daily_pace': dailyPace.name,
        'interests': interests,
        'transport': transport.name,
        'budget': budget.name,
        'early_morning_starts': earlyMorningStarts,
        'avoid_toll_roads': avoidTollRoads,
      };

  TravelPreferencesData copyWith({
    TravelDailyPace? dailyPace,
    List<String>? interests,
    TravelTransportMode? transport,
    TravelBudgetTier? budget,
    bool? earlyMorningStarts,
    bool? avoidTollRoads,
  }) {
    return TravelPreferencesData(
      dailyPace: dailyPace ?? this.dailyPace,
      interests: interests ?? this.interests,
      transport: transport ?? this.transport,
      budget: budget ?? this.budget,
      earlyMorningStarts: earlyMorningStarts ?? this.earlyMorningStarts,
      avoidTollRoads: avoidTollRoads ?? this.avoidTollRoads,
    );
  }
}
