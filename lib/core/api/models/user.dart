import 'enums.dart';

/// Authenticated user profile aligned with OpenAPI `User`.
class User {
  const User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.avatarInitials,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: UserRole.fromApi(json['role'] as String),
      avatarInitials: json['avatar_initials'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String avatarInitials;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'email': email,
        'full_name': fullName,
        'role': role.apiValue,
        'avatar_initials': avatarInitials,
        'created_at': createdAt.toUtc().toIso8601String(),
      };
}

/// Login / register / refresh token response aligned with OpenAPI `AuthResponse`.
class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: json['token_type'] as String,
      expiresIn: json['expires_in'] as int,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final User user;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'token_type': tokenType,
        'expires_in': expiresIn,
        'user': user.toJson(),
      };
}

/// Health endpoint payload aligned with OpenAPI `HealthResponse`.
class HealthResponse {
  const HealthResponse({
    required this.status,
    required this.version,
    required this.db,
    required this.time,
  });

  factory HealthResponse.fromJson(Map<String, dynamic> json) {
    return HealthResponse(
      status: json['status'] as String,
      version: json['version'] as String,
      db: json['db'] as String,
      time: DateTime.parse(json['time'] as String),
    );
  }

  final String status;
  final String version;
  final String db;
  final DateTime time;

  bool get isHealthy => status == 'ok' && db == 'ok';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'status': status,
        'version': version,
        'db': db,
        'time': time.toUtc().toIso8601String(),
      };
}
