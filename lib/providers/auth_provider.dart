import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider
    extends ChangeNotifier {
  final AuthService _authService;

  final StorageService _storageService;

  AuthProvider(
    this._authService,
    this._storageService,
  );

  AppUser? _currentUser;

  AppUser? _lastRegisteredUser;

  String? _accessToken;
  String? _refreshToken;

  bool _isLoading = false;
  bool _sessionChecked = false;

  String? _errorMessage;

  AppUser? get currentUser =>
      _currentUser;

  AppUser? get lastRegisteredUser =>
      _lastRegisteredUser;

  String? get token =>
      _accessToken;

  String? get refreshToken =>
      _refreshToken;

  bool get isLoading =>
      _isLoading;

  bool get sessionChecked =>
      _sessionChecked;

  String? get errorMessage =>
      _errorMessage;

  bool get isAuthenticated {
    return _currentUser != null &&
        _accessToken != null &&
        _accessToken!.isNotEmpty;
  }

  Future<bool> login({
    required String identifier,
    required String password,
    bool rememberMe = true,
  }) async {
    _setLoading(true);

    _errorMessage = null;

    try {
      final session =
          await _authService.login(
        identifier: identifier,
        password: password,
      );

      _currentUser =
          session.user;

      _accessToken =
          session.accessToken;

      _refreshToken =
          session.refreshToken;

      if (rememberMe) {
        await _storageService
            .saveAuthSession(
          accessToken:
              session.accessToken,
          refreshToken:
              session.refreshToken,
          user: session.user,
        );
      } else {
        // Keep the authenticated session only
        // in memory for the current app run.
        await _storageService
            .clearAuthSession();
      }

      return true;
    } on ApiException catch (error) {
      _errorMessage =
          error.message;

      return false;
    } catch (_) {
      _errorMessage =
          'Unable to login. '
          'Please try again.';

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<AppUser?> register({
    required String firstName,
    required String lastName,
    required String email,
    required String username,
    required String password,
    String phone = '',
  }) async {
    _setLoading(true);

    _errorMessage = null;

    try {
      final user =
          await _authService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        username: username,
        password: password,
        phone: phone,
      );

      _lastRegisteredUser =
          user;

      return user;
    } on ApiException catch (error) {
      _errorMessage =
          error.message;

      return null;
    } catch (_) {
      _errorMessage =
          'Registration could '
          'not be completed.';

      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void>
      loadSavedSession() async {
    _errorMessage = null;

    final savedToken =
        await _storageService
            .getAccessToken();

    final savedRefreshToken =
        await _storageService
            .getRefreshToken();

    final savedUser =
        await _storageService
            .getSavedUser();

    if (savedToken == null ||
        savedToken.isEmpty ||
        savedUser == null) {
      _sessionChecked = true;

      notifyListeners();

      return;
    }

    _accessToken = savedToken;

    _refreshToken =
        savedRefreshToken;

    _currentUser =
        savedUser;

    try {
      final freshUser =
          await _authService
              .getCurrentUser(
        savedToken,
      );

      _currentUser =
          freshUser;

      await _storageService
          .saveUser(
        freshUser,
      );
    } on ApiException catch (error) {
      if (error.isUnauthorized &&
          savedRefreshToken != null &&
          savedRefreshToken.isNotEmpty) {
        await _tryRefreshSession(
          savedRefreshToken,
        );
      }

      // On ordinary network failure the locally
      // restored session remains available.
    } finally {
      _sessionChecked = true;

      notifyListeners();
    }
  }

  Future<bool>
      refreshAuthSession() async {
    if (_refreshToken == null ||
        _refreshToken!.isEmpty) {
      return false;
    }

    return _tryRefreshSession(
      _refreshToken!,
    );
  }

  Future<bool> _tryRefreshSession(
    String refreshToken,
  ) async {
    try {
      final tokens =
          await _authService
              .refreshSession(
        refreshToken,
      );

      final user =
          await _authService
              .getCurrentUser(
        tokens.accessToken,
      );

      _accessToken =
          tokens.accessToken;

      _refreshToken =
          tokens.refreshToken;

      _currentUser =
          user;

      await _storageService
          .saveAuthSession(
        accessToken:
            tokens.accessToken,
        refreshToken:
            tokens.refreshToken,
        user: user,
      );

      return true;
    } catch (_) {
      await logout();

      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _accessToken = null;
    _refreshToken = null;

    notifyListeners();

    await _storageService
        .clearAuthSession();
  }

  void clearError() {
    _errorMessage = null;

    notifyListeners();
  }

  void _setLoading(
    bool value,
  ) {
    _isLoading = value;

    notifyListeners();
  }
}