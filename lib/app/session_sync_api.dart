import 'package:om_offline_sync/om_offline_sync.dart';

import 'app_config.dart';
import 'auth_service.dart';
import 'session_store.dart';

/// [SyncApi] that follows the current session: the real Open Mercato (with
/// token refresh on `401`) or the in-app demo server. The sync engine keeps
/// one instance for the whole life of the app.
class SessionSyncApi implements SyncApi {
  SessionSyncApi({
    required this.auth,
    required this.config,
    required this.demoApi,
  });

  final AuthService auth;
  final AppConfig config;
  final SyncApi demoApi;

  SyncApi? _http;
  String? _httpBaseUrl;

  SyncApi get _delegate {
    final session = auth.session;
    if (session == null) {
      throw const SyncAuthException('Nie zalogowano');
    }
    if (session.mode == SessionMode.demo) return demoApi;
    if (_http == null || _httpBaseUrl != session.baseUrl) {
      _httpBaseUrl = session.baseUrl;
      _http = HttpSyncApi.create(
        baseUrl: session.baseUrl!,
        tokenProvider: auth.accessToken,
        pushPath: config.pushPath,
        pullPath: config.pullPath,
        // Commands (receiving, stock operations) can take a while on a busy
        // server; a timeout only costs a safe, idempotent retry.
        timeout: const Duration(seconds: 60),
      );
    }
    return _http!;
  }

  /// Runs [call]; on `401` refreshes the token once and retries.
  Future<T> _withRefresh<T>(Future<T> Function(SyncApi api) call) async {
    try {
      return await call(_delegate);
    } on SyncAuthException catch (e) {
      if (e.statusCode != 401 || auth.isDemo) rethrow;
      if (!await auth.refresh()) rethrow;
      return call(_delegate);
    }
  }

  @override
  Future<PushResponse> push(List<PushOperation> operations) =>
      _withRefresh((api) => api.push(operations));

  @override
  Future<PullPage> pull(String entityType, {String? cursor, int limit = 100}) =>
      _withRefresh((api) => api.pull(entityType, cursor: cursor, limit: limit));
}
