import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/app/app_config.dart';
import 'package:wms_mobile/app/app_services.dart';
import 'package:wms_mobile/app/connectivity_monitor.dart';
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
    final stats = await services.queries.loadDashboard();
    expect(stats.expectedAsns, 3);
    expect(stats.openPutaway, 1);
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
      expect(
        tasks.firstWhere((t) => t.id == 'task-1').status,
        PutawayStatus.done,
      );
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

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
