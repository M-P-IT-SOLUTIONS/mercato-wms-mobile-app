import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/app/app.dart';
import 'package:wms_mobile/app/app_config.dart';
import 'package:wms_mobile/app/app_services.dart';
import 'package:wms_mobile/app/connectivity_monitor.dart';
import 'package:wms_mobile/app/session_store.dart';

/// Lets real async work (SQLite, streams) finish until [finder] matches.
Future<void> settle(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('demo login → dashboard → receive on an ASN line, offline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    late AppServices services;
    late ManualConnectivityMonitor net;
    await tester.runAsync(() async {
      net = ManualConnectivityMonitor();
      services = AppServices.build(
        config: const AppConfig(
          defaultBaseUrl: 'http://localhost:3000',
          pushPath: '/api/mobile_sync/push',
          pullPath: '/api/mobile_sync/pull',
          periodicSync: Duration(hours: 1),
        ),
        db: OfflineDatabase(NativeDatabase.memory()),
        connectivity: net,
        sessions: InMemorySessionStore(),
      );
      await services.start();
    });
    addTearDown(() => tester.runAsync(services.shutdown));

    await tester.pumpWidget(WmsApp(services: services));
    expect(find.text('Wypróbuj na danych demo'), findsOneWidget);

    await tester.runAsync(() async {
      await services.auth.startDemo();
      await services.onLoggedIn();
      await services.scheduler.syncNow();
    });
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Pulpit'), findsWidgets);
    expect(find.text('Oczekujące dostawy'), findsOneWidget);

    // Receiving tab → ASN → line → receive while offline.
    await tester.runAsync(() async {
      net.online = false;
      services.demoApi.mode = FakeWmsNetwork.offline;
    });
    await tester.tap(find.text('Przyjęcia').last);
    await settle(tester, find.text('PO-2026-0412'));
    expect(find.text('PO-2026-0412'), findsOneWidget);

    await tester.tap(find.text('PO-2026-0412'));
    await settle(tester, find.text('Rękawice robocze L'));
    expect(find.text('Rękawice robocze L'), findsOneWidget);

    await tester.tap(find.text('Rękawice robocze L'));
    await settle(tester, find.text('Przyjmij'));
    expect(find.text('Przyjmij'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // sheet slide-in
    await tester.tap(find.text('Przyjmij'));
    // Wait until the sheet closes (the save finished).
    for (
      var i = 0;
      i < 40 && find.text('Przyjmowana ilość (szt)').evaluate().isNotEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Saved locally, queued, banner shows offline queue.
    final line = await tester.runAsync(
      () => (services.db.select(
        services.db.wmsReceivingLines,
      )..where((t) => t.id.equals('line-3'))).getSingle(),
    );
    expect(line!.receivedQty, 100);
    expect(line.syncStatus, EntitySyncStatus.pending);
    expect(await tester.runAsync(services.unsyncedCount), 1);

    // Tear the UI down and let the debounced sync timer fire.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(seconds: 2));
  });
}
