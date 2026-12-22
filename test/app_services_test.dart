import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/app/app_config.dart';
import 'package:wms_mobile/app/app_services.dart';
import 'package:wms_mobile/app/connectivity_monitor.dart';
import 'package:wms_mobile/app/demo_data.dart';
import 'package:wms_mobile/app/session_store.dart';

AppConfig _config() => const AppConfig(
  defaultBaseUrl: 'http://localhost:3000',
  pushPath: '/api/mobile_sync/push',
  pullPath: '/api/mobile_sync/pull',
  periodicSync: Duration(hours: 1),
);

void main() {
  late ManualConnectivityMonitor net;
  late AppServices services;

  setUp(() async {
    net = ManualConnectivityMonitor();
    services = AppServices.build(
      config: _config(),
      db: OfflineDatabase(NativeDatabase.memory()),
      connectivity: net,
      sessions: InMemorySessionStore(),
    );
    await services.start();
  });

  tearDown(() => services.shutdown());

  Future<void> loginDemo() async {
    await services.auth.startDemo();
    await services.onLoggedIn();
    await services.scheduler.syncNow();
  }

  test('without a session nothing syncs', () async {
    expect(services.auth.isLoggedIn, isFalse);
    final result = await services.engine.syncNow();
    expect(result.outcome, SyncOutcome.authRequired);
  });

  test('demo login downloads the warehouse', () async {
    await loginDemo();
    final directory = await services.queries.loadDirectory();
    expect(directory.warehouses, hasLength(2));
    expect(directory.findSku('5901234500018')?.sku, 'SRB-M8');
    expect(directory.findLocationByCode('a-01-01'), isNotNull);
    final stats = await services.queries.loadDashboard(userId: demoUserId);
    expect(stats.expectedAsns, 3);
    // Only the operator's own tasks count (a colleague's putaway task and
    // transfer are excluded): 3 putaway + 6 universal tasks.
    expect(stats.openPutaway, 3);
    expect(stats.myActiveTasks, 9);
    expect(stats.myAttentionTasks, 0);
    expect((await services.queries.loadDashboard()).myActiveTasks, 0);
    expect(stats.lowStockSkus, greaterThan(0));
    expect(stats.expiringLots, greaterThan(0));
  });

  test(
    'a whole shift offline, then one sync',
    () async {
      await loginDemo();
      final directory = await services.queries.loadDirectory();
      final repo = services.repo;

      // The connection drops.
      net.online = false;
      services.demoApi.mode = FakeWmsNetwork.offline;

      await repo.receiveLine(
        'line-3',
        quantity: 100,
        qcStatus: QcStatus.passed,
        stagingLocationId: directory.findLocationByCode('PRZ-01')!.id,
      );
      await repo.startPutaway('task-1');
      await repo.completePutaway(
        'task-1',
        confirmedQuantity: 30,
        targetLocationId: directory.findLocationByCode('A-03-01')!.id,
      );
      await repo.adjustStock(
        warehouseId: 'wh-main',
        locationId: directory.findLocationByCode('A-02-01')!.id,
        catalogVariantId: 'sku-nut',
        delta: -4,
        reason: 'Uszkodzone',
      );

      final offline = await services.engine.syncNow(ignoreBackoff: true);
      expect(offline.outcome, SyncOutcome.offline);
      expect(await services.unsyncedCount(), 4);

      // The UI already shows the effect of the offline work.
      final stock = await services.queries.loadStock();
      final nuts = stock.firstWhere(
        (l) =>
            l.key.variantId == 'sku-nut' &&
            l.key.locationId == directory.findLocationByCode('A-02-01')!.id,
      );
      expect(nuts.effectiveOnHand, 86);
      expect(nuts.onHand, 90);

      // Connection is back: the scheduler syncs on its own.
      services.demoApi.mode = FakeWmsNetwork.online;
      net.online = true;
      await Future<void>.delayed(const Duration(seconds: 4));
      expect(await services.unsyncedCount(), 0);
      expect(
        services.demoServer.onHand(
          'wh-main',
          directory.findLocationByCode('A-02-01')!.id,
          'sku-nut',
        ),
        86,
      );
      final tasks = await services.db.select(services.db.wmsPutawayTasks).get();
      final done = tasks.firstWhere((t) => t.id == 'task-1');
      expect(done.status, PutawayStatus.done);
      expect(done.syncStatus, EntitySyncStatus.synced);
      expect(done.resultMovementId, isNotNull);
      expect(done.completedAt, isNotNull);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test('demo operator: only own tasks, urgent first; no assigning', () async {
    await loginDemo();
    final mine = await services.queries
        .watchPutawayTasks(
          statuses: {PutawayStatus.open, PutawayStatus.inProgress},
          assignedTo: services.auth.userId,
        )
        .first;
    // task-1 (priority 3), then task-2 / task-3 (5) by age; task-4 is not mine.
    expect(mine.map((t) => t.id), ['task-1', 'task-2', 'task-3']);
    expect(mine.where((t) => t.targetLocationId == null), hasLength(2));
    expect(mine.where((t) => t.targetLocationId != null), hasLength(1));

    // A supervisor action from the operator's account is refused.
    await services.repo.assignPutawayToMe(
      'task-4',
      userId: services.auth.userId!,
    );
    await services.scheduler.syncNow();
    final ops = await services.engine.outbox.unsettledFor(
      WmsEntityTypes.putawayTask,
      'task-4',
    );
    expect(ops.single.lastErrorCode, 'FORBIDDEN');
  });

  test('logging in as another account wipes the previous local data', () async {
    await loginDemo();
    expect(await services.db.select(services.db.wmsSkus).get(), isNotEmpty);
    await services.logout();
    await services.sessions.writeDataIdentity('http://other|someone-else');
    await services.auth.startDemo();
    await services.onLoggedIn();
    // Demo identity differs from the stored one → local data was reset and
    // re-downloaded from the (re-seeded) demo server.
    await services.scheduler.syncNow();
    expect(await services.sessions.readDataIdentity(), 'demo');
  });
}
