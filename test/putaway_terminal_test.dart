import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/app/app.dart';
import 'package:wms_mobile/app/app_config.dart';
import 'package:wms_mobile/app/app_services.dart';
import 'package:wms_mobile/app/connectivity_monitor.dart';
import 'package:wms_mobile/app/session_store.dart';

const _config = AppConfig(
  defaultBaseUrl: 'http://localhost:3000',
  pushPath: '/api/mobile_sync/push',
  pullPath: '/api/mobile_sync/pull',
  periodicSync: Duration(hours: 1),
);

Future<void> _settle(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsWidgets);
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(ValueKey(key)), text);
  // What a hardware reader does after the code: Enter.
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

void main() {
  testWidgets(
    'operator terminal: my tasks -> scans -> finish offline -> sync',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      late AppServices services;
      await tester.runAsync(() async {
        services = AppServices.build(
          config: _config,
          db: OfflineDatabase(NativeDatabase.memory()),
          connectivity: ManualConnectivityMonitor(),
          sessions: InMemorySessionStore(),
        );
        await services.start();
        await services.auth.startDemo();
        await services.onLoggedIn();
        await services.scheduler.syncNow();
        // No background timers under the test's fake clock: syncing is driven
        // explicitly in the test.
        await services.scheduler.dispose();
        // The work is done on the floor without a connection.
        services.demoApi.mode = FakeWmsNetwork.offline;
      });
      addTearDown(() => tester.runAsync(services.shutdown));

      await tester.pumpWidget(WmsApp(services: services));
      await tester.pump();
      await tester.tap(find.text('Zadania').last);

      // --- list: only the operator's tasks, most urgent first.
      await _settle(tester, find.text('Rękawice robocze L · 30'));
      expect(find.text('Zadania'), findsWidgets);
      expect(find.text('Śruba M8 x 40 ocynk · 50'), findsOneWidget);
      expect(find.text('Nakrętka M8 · 40'), findsOneWidget);
      // task-4 is a colleague's: not in this operator's queue.
      expect(find.text('Nakrętka M8 · 10'), findsNothing);
      expect(find.text('PRZ-01  →  dowolna lokalizacja'), findsNWidgets(2));
      expect(find.text('PRZ-01  →  A-01-02'), findsOneWidget);
      final gloves = tester.getTopLeft(find.text('Rękawice robocze L · 30')).dy;
      final bolts = tester.getTopLeft(find.text('Śruba M8 x 40 ocynk · 50')).dy;
      expect(gloves, lessThan(bolts)); // priority 3 before 5
      // The operator can neither take nor cancel tasks here.
      expect(find.text('Przejmij zadanie'), findsNothing);

      // --- details: start.
      await tester.tap(find.text('Rękawice robocze L · 30'));
      await _settle(tester, find.text('Rozpocznij'));
      expect(find.text('Anuluj zadanie'), findsNothing);
      await tester.tap(find.text('Rozpocznij'));
      await _settle(tester, find.byKey(const ValueKey('scan-product')));

      // --- product: wrong first, then right (barcode).
      await _type(tester, 'scan-product', '5901234500018'); // bolts
      expect(find.textContaining('To nie jest właściwy towar'), findsOneWidget);
      expect(find.byKey(const ValueKey('scan-error')), findsOneWidget);
      expect(find.byKey(const ValueKey('scan-product')), findsOneWidget);
      await _type(tester, 'scan-product', '5901234500032');
      expect(find.byKey(const ValueKey('scan-ok')), findsOneWidget);
      expect(find.byKey(const ValueKey('scan-source')), findsOneWidget);

      // --- source: wrong, then right.
      await _type(tester, 'scan-source', 'A-01-01');
      expect(
        find.textContaining('To nie jest lokalizacja źródłowa'),
        findsOneWidget,
      );
      await _type(tester, 'scan-source', 'PRZ-01');
      expect(find.byKey(const ValueKey('scan-target')), findsOneWidget);

      // --- target (task has none): staging refused, a bin accepted.
      await _type(tester, 'scan-target', 'WYS-01');
      expect(find.textContaining('nie może być celem'), findsOneWidget);
      await _type(tester, 'scan-target', 'A-03-01');
      expect(find.byKey(const ValueKey('confirm-qty')), findsOneWidget);

      // --- quantity: full by default, more is refused.
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('confirm-qty')))
            .controller!
            .text,
        '30',
      );
      await tester.enterText(find.byKey(const ValueKey('confirm-qty')), '31');
      await tester.tap(find.text('Zakończ'));
      await tester.pump();
      expect(find.textContaining('nie może być większa'), findsWidgets);
      await tester.enterText(find.byKey(const ValueKey('confirm-qty')), '30');

      // --- finish twice in a row: one operation.
      await tester.tap(find.text('Zakończ'));
      await tester.tap(find.text('Zakończ'), warnIfMissed: false);
      await _settle(tester, find.text('Oczekuje na synchronizację'));
      final ops = await tester.runAsync(
        () => services.engine.outbox.unsettledFor(
          WmsEntityTypes.putawayTask,
          'task-1',
        ),
      );
      expect(ops!.map((o) => o.payload['action']), ['start', 'complete']);
      final complete = ops.last.payload;
      expect(complete['confirmedQuantity'], 30);
      expect(complete['performedAt'], isNotNull);
      expect(find.byKey(const ValueKey('result')), findsOneWidget);
      expect(find.text('po synchronizacji'), findsWidgets);

      // --- connection back: the app syncs (here without the screen mounted:
      // live Drift streams of the widget tree live in the test's fake-async
      // zone and would stall a real database transaction).
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        services.demoApi.mode = FakeWmsNetwork.online;
        final result = await services.scheduler.syncNow();
        expect(result.outcome, SyncOutcome.success);
      });
      final task = await tester.runAsync(
        () => (services.db.select(
          services.db.wmsPutawayTasks,
        )..where((t) => t.id.equals('task-1'))).getSingle(),
      );
      expect(task!.syncStatus, EntitySyncStatus.synced);
      expect(task.resultMovementId, 'mov-1');
      expect(task.completedAt, isNotNull);
      expect(services.demoServer.executedOps, 2);

      // --- the active list no longer has it; history does, with the result.
      await tester.pumpWidget(WmsApp(services: services));
      await tester.pump();
      await tester.tap(find.text('Zadania').last);
      await _settle(tester, find.text('Śruba M8 x 40 ocynk · 50'));
      expect(find.text('Rękawice robocze L · 30'), findsNothing);
      await tester.tap(find.textContaining('Historia'));
      await _settle(tester, find.text('Rękawice robocze L · 30'));
      await tester.tap(find.text('Rękawice robocze L · 30'));
      await _settle(tester, find.byKey(const ValueKey('outcome')));
      expect(find.text('Zakończone'), findsWidgets);
      expect(find.byKey(const ValueKey('result')), findsOneWidget);
      expect(find.text('mov-1'), findsOneWidget);
      expect(find.text('po synchronizacji'), findsNothing);
      expect(find.text('Oczekuje na synchronizację'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
    },
    timeout: const Timeout(Duration(seconds: 90)),
  );

  testWidgets(
    'a server rejection (FORBIDDEN) is shown as an error',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      late AppServices services;
      await tester.runAsync(() async {
        services = AppServices.build(
          config: _config,
          db: OfflineDatabase(NativeDatabase.memory()),
          connectivity: ManualConnectivityMonitor(),
          sessions: InMemorySessionStore(),
        );
        await services.start();
        await services.auth.startDemo();
        await services.onLoggedIn();
        await services.scheduler.syncNow();
        // No background timers under the test's fake clock: syncing is driven
        // explicitly in the test.
        await services.scheduler.dispose();
        // The account lost the floor permission on the server.
        services.demoServer.permissions = {WmsPermission.view};
        services.demoApi.mode = FakeWmsNetwork.offline;
        final target = (await services.queries.loadDirectory())
            .findLocationByCode('A-03-01')!;
        await services.repo.startPutaway('task-1');
        await services.repo.completePutaway(
          'task-1',
          confirmedQuantity: 30,
          targetLocationId: target.id,
        );
        services.demoApi.mode = FakeWmsNetwork.online;
        await services.scheduler.syncNow();
      });
      addTearDown(() => tester.runAsync(services.shutdown));

      await tester.pumpWidget(WmsApp(services: services));
      await tester.pump();
      await tester.tap(find.text('Zadania').last);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.textContaining('Historia'));
      await _settle(tester, find.text('Rękawice robocze L · 30'));
      expect(find.text('Odrzucone przez serwer'), findsOneWidget);
      await tester.tap(find.text('Rękawice robocze L · 30'));
      await _settle(tester, find.byKey(const ValueKey('outcome')));
      expect(find.text('Błąd operacji'), findsOneWidget);
      await _settle(
        tester,
        find.textContaining('Brak uprawnień do tej operacji'),
      );
      expect(find.byKey(const ValueKey('result')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('outcome')),
          matching: find.text('Zakończone'),
        ),
        findsNothing,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
    },
    timeout: const Timeout(Duration(seconds: 90)),
  );
}
