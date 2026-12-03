import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import 'session_storage.dart';

/// Manages authentication state, active user, and session persistence.
class AuthController extends ChangeNotifier {
  AuthController({
    required this.apiClient,
    SessionStorage? storage,
    User? initialUser,
  })  : _storage = storage ?? InMemorySessionStorage(),
        _user = initialUser {
    apiClient.onTokensUpdated = _handleTokensRotated;
    apiClient.onSessionExpired = _handleSessionExpired;
  }

  final FactoryApiClient apiClient;
  final SessionStorage _storage;

  User? _user;
  bool _isRestoring = false;
  bool _isBusy = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isRestoring => _isRestoring;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> restoreSession() async {
    _isRestoring = true;
    notifyListeners();
    try {
      final stored = await _storage.readTokens();
      if (stored == null) {
        return;
      }
      apiClient.setTokens(stored);
      final currentUser = await apiClient.getCurrentUser();
      _user = currentUser;
      _errorMessage = null;
    } catch (_) {
      apiClient.clearTokens();
      await _storage.clear();
      _user = null;
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await apiClient.login(email: email, password: password);
      await _applyAuthResponse(response);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo iniciar sesión. Inténtalo de nuevo.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await apiClient.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      await _applyAuthResponse(response);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo crear la cuenta. Inténtalo de nuevo.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    if (!isAuthenticated) {
      return;
    }
    try {
      _user = await apiClient.getCurrentUser();
      notifyListeners();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    _isBusy = true;
    notifyListeners();
    try {
      await apiClient.logout();
    } catch (_) {
      // Clear local session even if server logout fails.
    } finally {
      apiClient.clearTokens();
      await _storage.clear();
      _user = null;
      _errorMessage = null;
      _isBusy = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> _applyAuthResponse(AuthResponse response) async {
    final tokens = AuthTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    apiClient.setTokens(tokens);
    await _storage.writeTokens(tokens);
    _user = response.user;
    _errorMessage = null;
  }

  Future<void> _handleTokensRotated(AuthResponse response) async {
    await _storage.writeTokens(
      AuthTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      ),
    );
    _user = response.user;
    notifyListeners();
  }

  Future<void> _handleSessionExpired() async {
    await _storage.clear();
    _user = null;
    _errorMessage = 'Tu sesión ha expirado. Vuelve a iniciar sesión.';
    notifyListeners();
  }
}
