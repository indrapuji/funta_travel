import 'dart:async';
import '../network/funta_http_client.dart';
import '../repositories/auth_trip_repository.dart';
import 'active_trip_progress_service.dart';
import 'local_cache_service.dart';

/// Persists authentication session, guest state, and onboarding completion
/// across app restarts using [FuntaLocalCacheService].
class FuntaSessionService {
  FuntaSessionService._();

  static final FuntaSessionService instance = FuntaSessionService._();

  static const String _onboardingKey = 'session_has_seen_onboarding';
  static const String _sessionKey = 'session_auth_state_v1';

  bool _hasSeenOnboarding = false;
  bool _isGuest = false;
  String? _authToken;
  String? _userName;
  String? _userEmail;
  String? _userId;
  bool _isRestored = false;

  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isGuest => _isGuest;
  String? get authToken => _authToken;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userId => _userId;

  bool get hasAuthenticatedSession =>
      !_isGuest && _authToken != null && _authToken!.trim().isNotEmpty;

  bool get hasAnySession => hasAuthenticatedSession || _isGuest;

  String get displayName {
    final name = _userName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return _isGuest ? 'Guest Explorer' : 'Traveler';
  }

  Future<void> restoreFromDisk() async {
    FuntaHttpClient.tokenRefresher ??= (failedToken) async {
      if (!hasAuthenticatedSession) return null;
      try {
        final refreshed = await AuthTripRepository.instance
            .refreshSession(token: failedToken);
        if (refreshed.token.trim().isEmpty) return null;
        await saveAuthenticatedSession(
          token: refreshed.token,
          userName: refreshed.name.isNotEmpty ? refreshed.name : displayName,
          userEmail: refreshed.email.isNotEmpty ? refreshed.email : _userEmail,
          userId: refreshed.user.id.isNotEmpty ? refreshed.user.id : _userId,
        );
        return refreshed.token;
      } catch (_) {
        return null;
      }
    };
    FuntaHttpClient.onUnauthorized ??= (_, __) {
      if (hasAuthenticatedSession) {
        unawaited(clearSession(revokeRemote: false));
      }
    };

    if (_isRestored) return;
    _isRestored = true;

    final cache = FuntaLocalCacheService.instance;
    final onboardingMap = await cache.readJsonMap(_onboardingKey);
    if (onboardingMap != null) {
      _hasSeenOnboarding = onboardingMap['seen'] == true;
    }

    final sessionMap = await cache.readJsonMap(_sessionKey);
    if (sessionMap != null) {
      _isGuest = sessionMap['is_guest'] == true;
      final token = (sessionMap['auth_token'] as String?)?.trim();
      _authToken = (token != null && token.isNotEmpty) ? token : null;
      final name = (sessionMap['user_name'] as String?)?.trim();
      _userName = (name != null && name.isNotEmpty) ? name : null;
      final email = (sessionMap['user_email'] as String?)?.trim();
      _userEmail = (email != null && email.isNotEmpty) ? email : null;
      final id = (sessionMap['user_id'] as String?)?.trim();
      _userId = (id != null && id.isNotEmpty) ? id : null;
      if (_isGuest || hasAuthenticatedSession) {
        _hasSeenOnboarding = true;
      }
    }

    if (hasAuthenticatedSession) {
      ActiveTripProgressService.instance.setAuthSession(
        authToken: _authToken,
      );
    }
  }

  Future<void> markOnboardingSeen() async {
    _hasSeenOnboarding = true;
    await FuntaLocalCacheService.instance.writeJsonMap(_onboardingKey, {
      'seen': true,
      'updated_at_ms': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> saveAuthenticatedSession({
    required String token,
    required String userName,
    String? userEmail,
    String? userId,
  }) async {
    final trimmedToken = token.trim();
    if (trimmedToken.isEmpty) return;

    _hasSeenOnboarding = true;
    _isGuest = false;
    _authToken = trimmedToken;
    _userName = userName.trim().isNotEmpty ? userName.trim() : 'Traveler';
    _userEmail =
        (userEmail != null && userEmail.trim().isNotEmpty) ? userEmail.trim() : null;
    _userId =
        (userId != null && userId.trim().isNotEmpty) ? userId.trim() : null;

    await Future.wait([
      markOnboardingSeen(),
      _persistSession(),
    ]);
    ActiveTripProgressService.instance.setAuthSession(authToken: _authToken);
  }

  Future<void> saveGuestSession({String userName = 'Guest Explorer'}) async {
    _hasSeenOnboarding = true;
    _isGuest = true;
    _authToken = null;
    _userName = userName.trim().isNotEmpty ? userName.trim() : 'Guest Explorer';
    _userEmail = 'guest@funta.app';
    _userId = null;

    await Future.wait([
      markOnboardingSeen(),
      _persistSession(),
    ]);
    ActiveTripProgressService.instance.setAuthSession(authToken: null);
  }

  Future<void> updateUserInfo({
    required String userName,
    String? userEmail,
  }) async {
    if (!hasAuthenticatedSession) return;
    final trimmedName = userName.trim();
    if (trimmedName.isNotEmpty) {
      _userName = trimmedName;
    }
    if (userEmail != null && userEmail.trim().isNotEmpty) {
      _userEmail = userEmail.trim();
    }
    await _persistSession();
  }

  Future<void> clearSession({
    bool keepOnboardingSeen = true,
    bool revokeRemote = true,
  }) async {
    final previousToken = _authToken;
    _isGuest = false;
    _authToken = null;
    _userName = null;
    _userEmail = null;
    _userId = null;
    if (!keepOnboardingSeen) {
      _hasSeenOnboarding = false;
      await FuntaLocalCacheService.instance.remove(_onboardingKey);
    }
    await FuntaLocalCacheService.instance.remove(_sessionKey);
    await FuntaLocalCacheService.instance.clearAuthScopedCaches();
    ActiveTripProgressService.instance.setAuthSession(authToken: null);
    if (revokeRemote &&
        previousToken != null &&
        previousToken.trim().isNotEmpty) {
      unawaited(
        AuthTripRepository.instance
            .logout(token: previousToken)
            .catchError((_) {}),
      );
    }
  }

  Future<void> _persistSession() async {
    await FuntaLocalCacheService.instance.writeJsonMap(_sessionKey, {
      'is_guest': _isGuest,
      if (_authToken != null) 'auth_token': _authToken,
      if (_userName != null) 'user_name': _userName,
      if (_userEmail != null) 'user_email': _userEmail,
      if (_userId != null) 'user_id': _userId,
      'saved_at_ms': DateTime.now().millisecondsSinceEpoch,
    });
  }
}
