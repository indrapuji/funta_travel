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

  const TripModel({
    required this.id,
    required this.title,
    required this.city,
    required this.dateRange,
    required this.destinationCount,
    required this.totalDistanceKm,
    required this.status,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      dateRange: (json['date_range'] as String?) ?? '',
      destinationCount: (json['destination_count'] as num?)?.toInt() ?? 0,
      totalDistanceKm: (json['total_distance_km'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] as String?) ?? 'Draft',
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
  }) {
    return TripModel(
      id: id ?? this.id,
      title: title ?? this.title,
      city: city ?? this.city,
      dateRange: dateRange ?? this.dateRange,
      destinationCount: destinationCount ?? this.destinationCount,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      status: status ?? this.status,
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
      };
}
