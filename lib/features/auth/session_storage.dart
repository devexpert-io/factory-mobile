import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_client.dart';

/// Persistence boundary for access and refresh tokens.
abstract class SessionStorage {
  Future<AuthTokens?> readTokens();
  Future<void> writeTokens(AuthTokens tokens);
  Future<void> clear();
}

/// Pure in-memory storage used in headless tests or ephemeral sessions.
class InMemorySessionStorage implements SessionStorage {
  AuthTokens? _tokens;

  @override
  Future<AuthTokens?> readTokens() async => _tokens;

  @override
  Future<void> writeTokens(AuthTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clear() async {
    _tokens = null;
  }
}

/// Persistent storage backed by `shared_preferences` (Web, Android, iOS).
class SharedPreferencesSessionStorage implements SessionStorage {
  static const String _accessKey = 'factory_campus_access_token';
  static const String _refreshKey = 'factory_campus_refresh_token';

  @override
  Future<AuthTokens?> readTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final access = prefs.getString(_accessKey);
      final refresh = prefs.getString(_refreshKey);
      if (access == null ||
          access.isEmpty ||
          refresh == null ||
          refresh.isEmpty) {
        return null;
      }
      return AuthTokens(accessToken: access, refreshToken: refresh);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeTokens(AuthTokens tokens) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_accessKey, tokens.accessToken);
      await prefs.setString(_refreshKey, tokens.refreshToken);
    } catch (_) {
      // Ignore persistence failure on restricted environments.
    }
  }

  @override
  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_accessKey);
      await prefs.remove(_refreshKey);
    } catch (_) {
      // Ignore persistence failure on restricted environments.
    }
  }
}
