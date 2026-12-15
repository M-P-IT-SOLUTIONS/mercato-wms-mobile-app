import 'package:drift_flutter/drift_flutter.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import 'app_config.dart';
import 'auth_service.dart';
import 'connectivity_monitor.dart';
import 'demo_data.dart';
import 'session_store.dart';
import 'session_sync_api.dart';

/// Composition root: database, API, sync engine, scheduler, repositories.
///
/// The sync scheduler runs only while a session exists. Sync triggers: login /
/// app start, connectivity regained, every local change (debounced), return
/// from background, periodic timer, manual "Synchronizuj".
class AppServices {
  AppServices._({
    required this.config,
    required this.db,
    required this.auth,
    required this.connectivity,
    required this.sessions,
    required this.demoServer,
    required this.demoApi,
    required this.engine,
    required this.scheduler,
    required this.repo,
    required this.queries,
  });

  /// Production wiring (device).
  static Future<AppServices> create(AppConfig config) async {
    final connectivity = PlatformConnectivityMonitor();
    await connectivity.start();
    return build(
      config: config,
      db: OfflineDatabase(driftDatabase(name: 'wms_mobile')),
      connectivity: connectivity,
      sessions: SecureSessionStore(),
    );
  }

  /// Wiring with injected parts (tests).
  static AppServices build({
    required AppConfig config,
    required OfflineDatabase db,
    required ConnectivityMonitor connectivity,
    required SessionStore sessions,
    AuthService? auth,
  }) {
    final authService = auth ?? AuthService(sessions);
    final demoServer = FakeWmsServer();
    final demoApi = FakeWmsApi(
      demoServer,
      latency: const Duration(milliseconds: 250),
      isReachable: () => connectivity.isOnline,
    );
    final api = ReplayableSyncApi(
      SessionSyncApi(auth: authService, config: config, demoApi: demoApi),
    );
    final engine = SyncEngine(
      database: db,
      api: api,
      handlers: wmsHandlers(db),
      pullPageSize: 200,
      maxPullPages: 200,
    );
    final scheduler = SyncScheduler(
      engine: engine,
      connectivity: connectivity.changes,
      initiallyOnline: connectivity.isOnline,
      periodicInterval: config.periodicSync,
    );
    return AppServices._(
      config: config,
      db: db,
      auth: authService,
      connectivity: connectivity,
      sessions: sessions,
      demoServer: demoServer,
      demoApi: demoApi,
      engine: engine,
      scheduler: scheduler,
      repo: WmsRepository(db, onLocalChange: scheduler.requestSync),
      queries: WmsQueries(db),
    );
  }

  final AppConfig config;
  final OfflineDatabase db;
  final AuthService auth;
  final ConnectivityMonitor connectivity;
  final SessionStore sessions;
  final FakeWmsServer demoServer;
  final FakeWmsApi demoApi;
  final SyncEngine engine;
  final SyncScheduler scheduler;
  final WmsRepository repo;
  final WmsQueries queries;

  bool _started = false;

  /// Restores the session (if any) and, when logged in, starts syncing.
  Future<void> start() async {
    await auth.restore();
    if (auth.isLoggedIn) await _beginSession();
  }

  /// Call after a successful login or when starting the demo.
  Future<void> onLoggedIn() => _beginSession();

  Future<void> _beginSession() async {
    final session = auth.session!;
    // Data of another account/server must never leak into this session.
    final previous = await sessions.readDataIdentity();
    final identity = session.identity ?? session.baseUrl ?? 'unknown';
    if (previous != null && previous != identity) await _wipeLocalData();
    await sessions.writeDataIdentity(identity);

    if (session.mode == SessionMode.demo) {
      // The demo server lives in memory, so the local copy must restart too.
      await _wipeLocalData();
      seedDemoServer(demoServer);
      demoServer.userId = 'demo-user';
    }
    await repo.pruneConfirmedStockOps();
    if (!_started) {
      _started = true;
      scheduler.start();
    } else {
      scheduler.requestSync(ignoreBackoff: true);
    }
  }

  /// Local database only (never the server).
  Future<void> _wipeLocalData() => db.transaction(() async {
    for (final table in db.allTables) {
      await db.delete(table).go();
    }
  });

  /// Pending operations the user would lose by logging out / wiping data.
  Future<int> unsyncedCount() async {
    final stats = await engine.outbox.watchStats().first;
    return stats.pending + stats.inFlight + stats.failed + stats.conflict;
  }

  /// Logs out. The local data stays (a new login of the same account sees it
  /// at once); it is wiped when a different account signs in.
  Future<void> logout() async {
    await auth.logout();
  }

  /// Wipes the local copy and downloads everything again.
  Future<void> resetLocalData() async {
    await _wipeLocalData();
    if (auth.isDemo) seedDemoServer(demoServer);
    scheduler.requestSync(ignoreBackoff: true);
  }

  Future<void> shutdown() async {
    await scheduler.dispose();
    await engine.dispose();
    await connectivity.dispose();
    await db.close();
  }
}
