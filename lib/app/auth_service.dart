import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'demo_data.dart';
import 'session_store.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Login against the native Open Mercato endpoints (`docs/sync-contract.md`
/// §5): `POST /api/auth/login` (form data) and `POST /api/auth/session/refresh`.
///
/// Tenant and organization come from the token on the server; the app never
/// sends them.
class AuthService extends ChangeNotifier {
  AuthService(this._store, {Dio? dio, DateTime Function()? now})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
              validateStatus: (_) => true,
            ),
          ),
      _now = now ?? DateTime.now;

  final SessionStore _store;
  final Dio _dio;
  final DateTime Function() _now;

  Session? _session;
  Future<bool>? _refreshing;

  Session? get session => _session;
  bool get isLoggedIn => _session != null;
  bool get isDemo => _session?.mode == SessionMode.demo;
  String? get email => _session?.email;

  /// OM user id (`sub` claim), `null` in demo mode.
  String? get userId =>
      isDemo ? demoUserId : _claims(_session?.accessToken)['sub'] as String?;

  Future<void> restore() async {
    _session = await _store.read();
    notifyListeners();
  }

  Future<void> startDemo() async {
    _session = const Session(
      mode: SessionMode.demo,
      email: 'demo@wms.local',
      identity: 'demo',
    );
    await _store.write(_session);
    notifyListeners();
  }

  Future<void> login({
    required String baseUrl,
    required String email,
    required String password,
  }) async {
    final url = _normalizeUrl(baseUrl);
    final Response<dynamic> response;
    try {
      response = await _dio.post<dynamic>(
        '$url/api/auth/login',
        data: {'email': email.trim(), 'password': password, 'remember': 'true'},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
    } on DioException catch (e) {
      throw AuthException(_networkMessage(e));
    }
    final data = response.data;
    final status = response.statusCode ?? 0;
    final token = data is Map ? data['token'] as String? : null;
    if (status >= 200 && status < 300 && token != null) {
      final refresh = (data as Map)['refreshToken'] as String?;
      final session = Session(
        mode: SessionMode.om,
        baseUrl: url,
        email: email.trim(),
        accessToken: token,
        refreshToken: refresh,
      );
      final sub = _claims(token)['sub'];
      _session = session.copyWith(identity: '$url|$sub');
      await _store.write(_session);
      notifyListeners();
      return;
    }
    if (status == 401 || status == 400 || status == 403) {
      final message = data is Map ? data['error'] : null;
      throw AuthException(
        message is String && message.isNotEmpty
            ? _translate(message)
            : 'Nieprawidłowy e-mail lub hasło.',
      );
    }
    if (status == 404) {
      throw const AuthException(
        'To nie wygląda na serwer Open Mercato (brak /api/auth/login). '
        'Sprawdź adres.',
      );
    }
    throw AuthException('Serwer zwrócił błąd ($status).');
  }

  /// Valid access token; refreshes it shortly before it expires.
  Future<String?> accessToken() async {
    final session = _session;
    if (session == null || session.mode == SessionMode.demo) return null;
    final token = session.accessToken;
    if (token != null && !_expiresSoon(token)) return token;
    await refresh();
    return _session?.accessToken;
  }

  /// Exchanges the refresh token for a new access token. One request at a
  /// time (concurrent callers share it). Returns `false` when the user has
  /// to log in again.
  Future<bool> refresh() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    final session = _session;
    final refreshToken = session?.refreshToken;
    if (session == null ||
        session.mode != SessionMode.om ||
        refreshToken == null ||
        session.baseUrl == null) {
      return false;
    }
    try {
      final response = await _dio.post<dynamic>(
        '${session.baseUrl}/api/auth/session/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(contentType: Headers.jsonContentType),
      );
      final data = response.data;
      final access = data is Map ? data['accessToken'] as String? : null;
      if ((response.statusCode ?? 0) == 200 && access != null) {
        _session = session.copyWith(accessToken: access);
        await _store.write(_session);
        notifyListeners();
        return true;
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        // Refresh token expired or revoked: keep the session (and queued
        // changes) but require a new login.
        _session = Session(
          mode: session.mode,
          baseUrl: session.baseUrl,
          email: session.email,
          identity: session.identity,
        );
        await _store.write(_session);
        notifyListeners();
      }
      return false;
    } on DioException {
      // Offline: keep the old token; the next request decides.
      return false;
    }
  }

  /// `true` when the session exists but cannot authenticate any more.
  bool get needsLogin {
    final s = _session;
    return s != null &&
        s.mode == SessionMode.om &&
        (s.accessToken == null && s.refreshToken == null);
  }

  Future<void> logout() async {
    _session = null;
    await _store.write(null);
    notifyListeners();
  }

  bool _expiresSoon(String jwt) {
    final exp = _claims(jwt)['exp'];
    if (exp is! num) return false;
    final expiry = DateTime.fromMillisecondsSinceEpoch(
      exp.toInt() * 1000,
      isUtc: true,
    );
    return expiry.isBefore(_now().toUtc().add(const Duration(seconds: 60)));
  }

  static Map<String, dynamic> _claims(String? jwt) {
    if (jwt == null) return const {};
    final parts = jwt.split('.');
    if (parts.length != 3) return const {};
    try {
      final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      return (jsonDecode(json) as Map).cast<String, dynamic>();
    } catch (_) {
      return const {};
    }
  }

  static String _normalizeUrl(String input) {
    var url = input.trim();
    if (!url.contains('://')) url = 'http://$url';
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  static String _networkMessage(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout =>
      'Serwer nie odpowiada. Sprawdź adres i połączenie.',
    DioExceptionType.badCertificate => 'Nieprawidłowy certyfikat serwera.',
    _ => 'Nie można połączyć się z serwerem. Sprawdź adres i połączenie.',
  };

  static String _translate(String serverMessage) {
    final m = serverMessage.toLowerCase();
    if (m.contains('invalid') || m.contains('credentials')) {
      return 'Nieprawidłowy e-mail lub hasło.';
    }
    if (m.contains('mfa') || m.contains('otp')) {
      return 'To konto wymaga weryfikacji dwuetapowej (MFA), '
          'której aplikacja nie obsługuje. Użyj konta bez MFA.';
    }
    return serverMessage;
  }
}
