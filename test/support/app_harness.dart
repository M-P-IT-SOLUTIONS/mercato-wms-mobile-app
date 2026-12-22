import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/app/app.dart';
import 'package:wms_mobile/app/app_config.dart';
import 'package:wms_mobile/app/app_services.dart';
import 'package:wms_mobile/app/connectivity_monitor.dart';
import 'package:wms_mobile/app/session_store.dart';

const testConfig = AppConfig(
  defaultBaseUrl: 'http://localhost:3000',
  pushPath: '/api/mobile_sync/push',
  pullPath: '/api/mobile_sync/pull',
  periodicSync: Duration(hours: 1),
  ssccCompanyPrefix: '5901234',
);

/// Waits (real time, with pumps) until [finder] matches.
Future<void> settle(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsWidgets);
}

/// Types [text] into the field with key [key] and presses Enter, like a
/// hardware scanner does.
Future<void> scanInto(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(ValueKey(key)), text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

/// A tall phone screen so long lists fit without scrolling.
void tallScreen(WidgetTester tester, {double height = 6000}) {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

/// Demo account downloaded and signed in, the network "offline" (work is
/// done on the floor); sync is driven explicitly by the test.
Future<AppServices> bootDemo(WidgetTester tester) async {
  late AppServices services;
  await tester.runAsync(() async {
    services = AppServices.build(
      config: testConfig,
      db: OfflineDatabase(NativeDatabase.memory()),
      connectivity: ManualConnectivityMonitor(),
      sessions: InMemorySessionStore(),
    );
    await services.start();
    await services.auth.startDemo();
    await services.onLoggedIn();
    await services.scheduler.syncNow();
    await services.scheduler.dispose();
    services.demoApi.mode = FakeWmsNetwork.offline;
  });
  addTearDown(() => tester.runAsync(services.shutdown));
  return services;
}

/// Opens the app on the "Zadania" tab.
Future<void> openTasksTab(WidgetTester tester, AppServices services) async {
  await tester.pumpWidget(WmsApp(services: services));
  await tester.pump();
  await tester.tap(find.text('Zadania').last);
  await tester.pump(const Duration(milliseconds: 300));
}

/// Unmounts the widget tree and lets pending timers finish.
Future<void> tearDownApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
}

Future<WmsTaskRow> taskRow(
  WidgetTester tester,
  AppServices services,
  String id,
) async => (await tester.runAsync(
  () => (services.db.select(
    services.db.wmsTasks,
  )..where((t) => t.id.equals(id))).getSingle(),
))!;
