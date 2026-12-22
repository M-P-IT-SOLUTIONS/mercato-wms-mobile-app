import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/app/app_services.dart';

import 'support/app_harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

Future<void> openTask(WidgetTester tester, String reference) async {
  await settle(tester, find.text(reference));
  await tester.tap(find.text(reference));
  await settle(tester, key('task-detail'));
}

Future<void> tapKey(WidgetTester tester, String k) async {
  await tester.ensureVisible(key(k));
  await tester.tap(key(k));
  await tester.pump(const Duration(milliseconds: 100));
}

/// Draws a signature in the capture screen opened by [openKey].
Future<void> sign(WidgetTester tester, String openKey) async {
  await tapKey(tester, openKey);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.drag(key('signature-pad'), const Offset(160, 40));
  await tester.pump();
  await tester.tap(key('signature-save'));
  await tester.pumpAndSettle();
  expect(key('signature-pad'), findsNothing, reason: 'the signing page closed');
}

Future<void> syncOnline(WidgetTester tester, AppServices services) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  await tester.runAsync(() async {
    services.demoApi.mode = FakeWmsNetwork.online;
    final result = await services.scheduler.syncNow();
    expect(result.outcome, SyncOutcome.success, reason: '$result');
  });
}

String sscc(int serial) =>
    Sscc.generate(companyPrefix: '5901234', serial: serial);

void main() {
  testWidgets('queue: own tasks only, urgent first, type and status pills', (
    tester,
  ) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await settle(tester, find.text('PRZ/0412'));

    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    // priority 1, 2, 3 (+ putaway 3), 4, 6, 7
    final order = [
      'PRZ/0412',
      'KOMP/1001',
      'PAK/1001',
      'KJ/0415',
      'WYS/1001',
      'MM/0007',
    ];
    for (var i = 1; i < order.length; i++) {
      expect(y(order[i - 1]), lessThan(y(order[i])), reason: order[i]);
    }
    // Putaway tasks sit in the same queue (priority 3 / 5).
    expect(find.text('Rękawice robocze L · 30'), findsOneWidget);
    expect(y('PAK/1001'), lessThan(y('KJ/0415')));
    expect(y('KJ/0415'), lessThan(y('Śruba M8 x 40 ocynk · 50')));
    // A colleague's task is not here.
    expect(find.text('MM/0008'), findsNothing);
    // Pills: type + status + priority.
    expect(find.text('Przyjęcie dostawy'), findsOneWidget);
    expect(find.text('Kontrola jakości'), findsOneWidget);
    expect(find.text('Kompletacja'), findsOneWidget);
    expect(find.text('Pakowanie'), findsOneWidget);
    expect(find.text('Załadunek'), findsOneWidget);
    expect(find.text('Przesunięcie'), findsOneWidget);
    expect(find.text('Otwarte'), findsWidgets);
    // Counters on the segments.
    expect(find.textContaining('Aktywne (9)'), findsOneWidget);

    // Nothing needs attention yet, nothing is finished.
    await tester.tap(find.textContaining('Wymagają uwagi'));
    await settle(tester, find.text('Nic nie czeka na kierownika'));
    await tester.tap(find.textContaining('Historia'));
    await settle(tester, find.text('Brak zakończonych zadań'));
    await tearDownApp(tester);
  });

  testWidgets('picking: wrong location / product are refused, a shortage '
      'needs a reason, the result waits for approval', (tester) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'KOMP/1001');
    await tester.tap(key('start-task'));
    await settle(tester, key('scan-location'));
    expect(find.text('Z lokalizacji: A-01-01'), findsOneWidget);

    await scanInto(tester, 'scan-location', 'A-01-02');
    expect(key('scan-error'), findsOneWidget);
    expect(
      find.textContaining('To nie jest lokalizacja kompletacji'),
      findsOneWidget,
    );
    await scanInto(tester, 'scan-location', 'A-01-01');
    expect(key('scan-ok'), findsOneWidget);
    await scanInto(tester, 'scan-product', 'NKR-M8');
    expect(find.textContaining('To nie jest właściwy towar'), findsOneWidget);
    await scanInto(tester, 'scan-product', '5901234500018');
    expect(key('picked-qty'), findsOneWidget);
    expect(tester.widget<TextField>(key('picked-qty')).controller!.text, '10');

    // More than planned is refused; less asks for the reason.
    await tester.enterText(key('picked-qty'), '11');
    await tester.tap(key('confirm-qty'));
    await tester.pump();
    expect(find.textContaining('nie może być większa niż 10'), findsOneWidget);
    await tester.enterText(key('picked-qty'), '7');
    await tester.tap(key('confirm-qty'));
    await tester.pump();
    expect(find.textContaining('Niedobór: 7 z 10'), findsOneWidget);
    await tester.tap(key('short-missing_stock'));
    await tester.pump();

    // Line 2.
    expect(find.text('Z lokalizacji: A-03-01'), findsOneWidget);
    await scanInto(tester, 'scan-location', 'A-03-01');
    await scanInto(tester, 'scan-product', 'RKW-L');
    await tester.tap(key('confirm-qty'));
    await tester.pump();
    expect(find.textContaining('Wszystkie pozycje obsłużone'), findsOneWidget);
    expect(key('approval-note'), findsOneWidget);
    expect(find.textContaining('niedobór przy zbieraniu'), findsWidgets);

    await tester.tap(key('finish'));
    await settle(tester, key('outcome'));
    expect(find.text('Oczekuje na synchronizację'), findsOneWidget);
    final local = await taskRow(tester, services, 'demo-pick');
    expect(local.status, TaskStatus.awaitingApproval);
    expect(local.approval!['reason'], ApprovalReason.shortPick);
    final lines = local.result!['lines'] as List;
    expect((lines[0] as Map)['pickedQty'], 7);
    expect((lines[0] as Map)['shortReason'], ShortReason.missingStock);
    expect((lines[1] as Map)['pickedQty'], 5);
    final ops = await tester.runAsync(
      () =>
          services.engine.outbox.unsettledFor(WmsEntityTypes.task, 'demo-pick'),
    );
    expect(ops!.map((o) => o.payload['action']), ['start', 'complete']);

    await syncOnline(tester, services);
    final synced = await taskRow(tester, services, 'demo-pick');
    expect(synced.syncStatus, EntitySyncStatus.synced);
    expect(synced.status, TaskStatus.awaitingApproval);
    // Waiting for the supervisor: nothing moved yet.
    expect(services.demoServer.onHand('wh-main', 'loc-wys-01', 'sku-bolt'), 0);
  });

  testWidgets('dispatch: SSCC scanning, transport, documents, driver '
      'signature -> done', (tester) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'WYS/1001');
    await tester.tap(key('start-task'));
    await settle(tester, key('scan-sscc'));

    // Not an SSCC, a wrong check digit, a stranger.
    await scanInto(tester, 'scan-sscc', 'abc');
    expect(
      find.textContaining('nie jest prawidłowy numer SSCC'),
      findsOneWidget,
    );
    final good = sscc(101);
    final broken = '${good.substring(0, 17)}${(int.parse(good[17]) + 1) % 10}';
    await scanInto(tester, 'scan-sscc', broken);
    expect(
      find.textContaining('nie jest prawidłowy numer SSCC'),
      findsOneWidget,
    );
    await scanInto(tester, 'scan-sscc', sscc(555));
    expect(find.textContaining('nie należy do tego załadunku'), findsOneWidget);

    // Not everything scanned: cannot go on.
    await scanInto(tester, 'scan-sscc', good);
    expect(find.textContaining('Załadowano paczkę'), findsOneWidget);
    await scanInto(tester, 'scan-sscc', good);
    expect(find.textContaining('jest już załadowana'), findsOneWidget);
    await tapKey(tester, 'nav-next');
    expect(find.textContaining('Jeszcze 1 paczek'), findsOneWidget);
    await scanInto(tester, 'scan-sscc', sscc(102));
    await tapKey(tester, 'nav-next');

    // Transport form: required fields.
    await tapKey(tester, 'nav-next');
    expect(find.text('Uzupełnij dane transportu.'), findsOneWidget);
    expect(find.text('Podaj numer plomby.'), findsOneWidget);
    await tester.enterText(key('field-driverName'), 'Jan Kierowca');
    await tester.enterText(key('field-vehiclePlate'), 'DW 54321');
    await tester.enterText(key('field-sealNumber'), 'PL-778');
    await tester.enterText(key('field-documentNumber'), 'WZ/1001');
    await tapKey(tester, 'nav-next');

    // Documents: an answer is needed.
    await tapKey(tester, 'nav-next');
    expect(find.textContaining('Zaznacz, czy dokumenty'), findsOneWidget);
    await tester.tap(find.text('Tak'));
    await tester.pump();
    await tapKey(tester, 'nav-next');

    // Signatures: the driver's is needed.
    await tapKey(tester, 'nav-next');
    expect(find.textContaining('Potrzebny podpis kierowcy'), findsOneWidget);
    await sign(tester, 'sign-driver');
    expect(find.byKey(const ValueKey('approval-note')), findsNothing);
    await tapKey(tester, 'nav-next');
    await settle(tester, key('outcome'));

    final local = await taskRow(tester, services, 'demo-dispatch');
    expect(local.status, TaskStatus.done);
    final result = local.result!;
    expect(result['loaded'], ['demo-pkg-1', 'demo-pkg-2']);
    expect(result['missing'], isEmpty);
    expect((result['transport'] as Map)['sealNumber'], 'PL-778');
    expect((result['checklist'] as Map)['documentsHanded'], true);
    final driver = (result['signatures'] as List).single as Map;
    expect(driver['role'], 'driver');
    expect(validateSignatureJson(driver), isNull);

    await syncOnline(tester, services);
    final synced = await taskRow(tester, services, 'demo-dispatch');
    expect(synced.status, TaskStatus.done);
    expect(synced.syncStatus, EntitySyncStatus.synced);
    expect((synced.result!['effects'] as List), hasLength(2));
    expect(services.demoServer.onHand('wh-main', 'loc-rampa-1', 'sku-nut'), 0);
  });

  testWidgets('dispatch: a missing package and a refused signature go to '
      'approval', (tester) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'WYS/1001');
    await tester.tap(key('start-task'));
    await settle(tester, key('scan-sscc'));
    await scanInto(tester, 'scan-sscc', sscc(101));
    await tapKey(tester, 'missing-demo-pkg-2');
    await tapKey(tester, 'nav-next');
    await tester.enterText(key('field-driverName'), 'Jan Kierowca');
    await tester.enterText(key('field-vehiclePlate'), 'DW 54321');
    await tester.enterText(key('field-sealNumber'), 'PL-778');
    await tester.enterText(key('field-documentNumber'), 'WZ/1001');
    await tapKey(tester, 'nav-next');
    await tester.tap(find.text('Tak'));
    await tester.pump();
    await tapKey(tester, 'nav-next');
    await tapKey(tester, 'refuse-driver');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(key('refusal-reason'), 'Spieszy się');
    await tester.tap(key('refusal-confirm'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Odmowa podpisu: Spieszy się'), findsOneWidget);
    expect(key('approval-note'), findsOneWidget);
    await tapKey(tester, 'nav-next');
    await settle(tester, key('outcome'));

    final local = await taskRow(tester, services, 'demo-dispatch');
    expect(local.status, TaskStatus.awaitingApproval);
    expect(local.result!['loaded'], ['demo-pkg-1']);
    expect(local.result!['missing'], ['demo-pkg-2']);
    final driver = (local.result!['signatures'] as List).single as Map;
    expect(driver['refused'], true);
    expect(driver.containsKey('strokes'), isFalse);
    expect(local.approval!['reason'], ApprovalReason.partialShipment);
    await tearDownApp(tester);
  });

  testWidgets('receiving: transport, remark, signatures; the damage and the '
      'refusal need the supervisor', (tester) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'PRZ/0412');
    await tester.tap(key('start-task'));
    await settle(tester, key('field-driverName'));
    expect(find.text('Oczekiwany: DW 12345'), findsOneWidget);

    await tapKey(tester, 'nav-next');
    expect(find.text('Uzupełnij dane transportu.'), findsOneWidget);
    expect(find.text('Zaznacz stan plomby.'), findsOneWidget);
    await tester.enterText(key('field-driverName'), 'Jan Kowalski');
    await tester.enterText(key('field-vehiclePlate'), 'WX 1');
    await tester.pump();
    expect(key('plate-warning'), findsOneWidget); // differs from the plan
    await tester.enterText(key('field-documentNumber'), 'CMR/118');
    await tester.enterText(key('field-palletsCount'), '3');
    await tester.tap(find.text('Nienaruszona'));
    await tester.pump();
    await tapKey(tester, 'nav-next');

    // Remarks: a blank one is refused, damage is kept.
    await tapKey(tester, 'remark-add');
    expect(find.text('Opisz uwagę.'), findsOneWidget);
    await tester.enterText(key('remark-text'), 'Naddarty karton na palecie 1');
    await tapKey(tester, 'remark-add');
    expect(find.text('Naddarty karton na palecie 1'), findsOneWidget);
    await tapKey(tester, 'nav-next');

    // Signatures.
    await tapKey(tester, 'nav-next');
    expect(find.text('Odbiorca musi się podpisać.'), findsOneWidget);
    await sign(tester, 'sign-receiver');
    await tapKey(tester, 'nav-next');
    expect(find.textContaining('Potrzebny podpis kierowcy'), findsOneWidget);
    await tapKey(tester, 'refuse-driver');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(key('refusal-reason'), 'Nie chce podpisać');
    await tester.tap(key('refusal-confirm'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tapKey(tester, 'nav-next');

    // Summary.
    expect(key('approval-note'), findsOneWidget);
    expect(find.textContaining('zgłoszone uszkodzenie'), findsOneWidget);
    await tapKey(tester, 'nav-next');
    await settle(tester, key('outcome'));
    expect(find.text('Oczekuje na synchronizację'), findsOneWidget);

    final local = await taskRow(tester, services, 'demo-recv');
    expect(local.status, TaskStatus.awaitingApproval);
    expect(local.approval!['reason'], ApprovalReason.damage);
    final t = local.result!['transport'] as Map;
    expect(t['driverName'], 'Jan Kowalski');
    expect(t['sealIntact'], true);
    expect(local.result!['palletsCount'], 3);
    expect((local.result!['signatures'] as List), hasLength(2));
    expect(local.localDraft, isNull);

    await syncOnline(tester, services);
    final synced = await taskRow(tester, services, 'demo-recv');
    expect(synced.status, TaskStatus.awaitingApproval);
    expect(synced.syncStatus, EntitySyncStatus.synced);
  });

  testWidgets('quality: counted quantity, assessment, a rejection needs a '
      'reason', (tester) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'KJ/0415');
    await tester.tap(key('start-task'));
    await settle(tester, key('scan-product'));

    await scanInto(tester, 'scan-product', 'SRB-M8'); // not on the ASN
    expect(find.textContaining('nie występuje w tym zadaniu'), findsOneWidget);
    await scanInto(tester, 'scan-product', 'FRB-WH');
    await tester.enterText(key('counted-qty'), '36');
    await tester.tap(find.text('Zgodna'));
    await tester.pump();
    await tapKey(tester, 'save-line');
    expect(find.textContaining('Zapisano pozycję'), findsOneWidget);

    // Glue: 3 of 48 rejected, reason is required.
    await tester.tap(key('line-l2'));
    await tester.pump();
    await tester.enterText(key('counted-qty'), '48');
    await tester.tap(find.text('Odrzucona'));
    await tester.pump();
    await tester.enterText(key('rejected-qty'), '3');
    await tapKey(tester, 'save-line');
    expect(find.text('Podaj powód odrzucenia.'), findsOneWidget);
    await tester.enterText(key('rejection-reason'), 'Wyciek z opakowań');
    await tapKey(tester, 'save-line');

    // Not everything checked yet.
    await tapKey(tester, 'nav-next');
    expect(
      find.textContaining('Nie sprawdzono jeszcze: WRT-18'),
      findsOneWidget,
    );
    await tester.tap(key('line-l3'));
    await tester.pump();
    await tester.enterText(key('counted-qty'), '3'); // 1 short
    await tester.tap(find.text('Zgodna'));
    await tester.pump();
    await tapKey(tester, 'save-line');
    await tapKey(tester, 'nav-next');
    // Extras: skipped.
    await tapKey(tester, 'nav-next');
    expect(key('approval-note'), findsOneWidget);
    expect(find.text('-1'), findsOneWidget);
    await tapKey(tester, 'nav-next');
    await settle(tester, key('outcome'));

    final local = await taskRow(tester, services, 'demo-quality');
    expect(local.status, TaskStatus.awaitingApproval);
    expect(local.approval!['reason'], ApprovalReason.discrepancy);
    final lines = local.result!['lines'] as List;
    expect((lines[1] as Map)['acceptedQty'], 45);
    expect((lines[1] as Map)['rejectedQty'], 3);
    // Partly rejected (3 of 48): OM keeps one status per line, so it stays
    // passed with the accepted pieces; only a fully rejected line is failed.
    expect((lines[1] as Map)['qcStatus'], 'passed');
    expect((lines[1] as Map)['rejectionReason'], 'Wyciek z opakowań');
    await syncOnline(tester, services);
    final synced = await taskRow(tester, services, 'demo-quality');
    expect(synced.syncStatus, EntitySyncStatus.synced);
  });

  testWidgets('packing: SSCC package, contents, all picked is packed', (
    tester,
  ) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'PAK/1001');
    await tester.tap(key('start-task'));
    await settle(tester, key('new-package'));

    // Nothing packed yet: cannot finish without a package.
    await tapKey(tester, 'finish');
    expect(find.text('Dodaj co najmniej jedną paczkę.'), findsOneWidget);
    await tapKey(tester, 'new-package');
    final label = tester.widget<SelectableText>(key('sscc-0')).data!;
    final digits = label.replaceAll(RegExp(r'\D'), '');
    expect(digits, startsWith('00')); // the (00) application identifier
    expect(Sscc.isValid(digits.substring(2)), isTrue);
    expect(digits.substring(2), startsWith('05901234'));

    await scanInto(tester, 'scan-product', 'RKW-L'); // not in this task
    expect(find.textContaining('nie występuje w tym zadaniu'), findsOneWidget);
    await scanInto(tester, 'scan-product', 'NKR-M8');
    expect(tester.widget<TextField>(key('pack-qty')).controller!.text, '8');
    await tester.enterText(key('pack-qty'), '9');
    await tapKey(tester, 'pack-add');
    expect(find.textContaining('nie może być większa niż 8'), findsOneWidget);
    await tester.enterText(key('pack-qty'), '5');
    await tapKey(tester, 'pack-add');
    expect(find.text('5 / 8'), findsOneWidget);

    // Finishing with 3 left is allowed but needs approval.
    expect(key('approval-note'), findsOneWidget);
    await scanInto(tester, 'scan-product', 'NKR-M8');
    await tester.enterText(key('pack-qty'), '3');
    await tapKey(tester, 'pack-add');
    expect(find.text('8 / 8'), findsOneWidget);
    expect(key('approval-note'), findsNothing);
    await tester.tap(find.text('Karton'));
    await tester.enterText(key('package-weight'), '2,5');
    await tapKey(tester, 'finish');
    await settle(tester, key('outcome'));

    final local = await taskRow(tester, services, 'demo-pack');
    expect(local.status, TaskStatus.done);
    final p = (local.result!['packages'] as List).single as Map;
    expect(p['type'], PackageType.carton);
    expect(p['weightKg'], 2.5);
    expect((p['contents'] as List).single, containsPair('quantity', 8));
    await syncOnline(tester, services);
    final synced = await taskRow(tester, services, 'demo-pack');
    expect(synced.syncStatus, EntitySyncStatus.synced);
    expect(synced.status, TaskStatus.done);
    expect(services.demoServer.onHand('wh-main', 'loc-rampa-1', 'sku-nut'), 16);
  });

  testWidgets('transfer: source, goods, target; wrong scans are explained', (
    tester,
  ) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'MM/0007');
    await tester.tap(key('start-task'));
    await settle(tester, key('scan-source'));
    expect(find.text('A-01-02  →  C-02-01'), findsWidgets);

    await scanInto(tester, 'scan-source', 'A-01-01');
    expect(
      find.textContaining('To nie jest lokalizacja źródłowa'),
      findsOneWidget,
    );
    await scanInto(tester, 'scan-source', 'A-01-02');
    await scanInto(tester, 'scan-product', 'NKR-M8');
    expect(find.textContaining('nie występuje w tym zadaniu'), findsOneWidget);
    await scanInto(tester, 'scan-product', 'SRB-M8');
    await tester.enterText(key('moved-qty'), '25');
    await tester.tap(key('confirm-qty'));
    await tester.pump();
    expect(find.textContaining('nie może być większa niż 20'), findsOneWidget);
    await tester.enterText(key('moved-qty'), '15');
    await tester.tap(key('confirm-qty'));
    await tester.pump();
    await tapKey(tester, 'nav-next');
    await scanInto(tester, 'scan-target', 'B-01-01');
    expect(
      find.textContaining('To nie jest lokalizacja docelowa'),
      findsOneWidget,
    );
    await scanInto(tester, 'scan-target', 'C-02-01');
    await tapKey(tester, 'nav-next');
    await settle(tester, key('outcome'));

    final local = await taskRow(tester, services, 'demo-transfer');
    expect(local.status, TaskStatus.done);
    expect((local.result!['lines'] as List).single, {
      'key': 'l1',
      'movedQty': 15,
    });
    await syncOnline(tester, services);
    expect(
      services.demoServer.onHand('wh-main', 'loc-c-02-01', 'sku-bolt'),
      15,
    );
  });

  testWidgets('report a problem: blocked, shown clearly, the supervisor '
      'reopens, the work goes on', (tester) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await openTasksTab(tester, services);
    await openTask(tester, 'MM/0007');
    await tester.tap(key('start-task'));
    await settle(tester, key('scan-source'));
    await scanInto(tester, 'scan-source', 'A-01-02'); // progress to keep

    await tester.tap(key('report-problem'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'exc-send');
    expect(find.text('Wybierz rodzaj problemu.'), findsOneWidget);
    await tapKey(tester, 'exc-other');
    await tester.pump();
    await tapKey(tester, 'exc-send');
    expect(find.text('Opisz problem.'), findsOneWidget);
    await tester.enterText(key('exc-message'), 'Regał zastawiony paletami');
    await tapKey(tester, 'exc-send');
    await settle(tester, key('outcome'));
    expect(find.text('Oczekuje na synchronizację'), findsOneWidget);
    var row = await taskRow(tester, services, 'demo-transfer');
    expect(row.status, TaskStatus.blocked);
    expect(row.exception!['code'], ExceptionCode.other);
    expect(row.exception!['message'], 'Regał zastawiony paletami');
    expect(row.localDraft, isNotNull, reason: 'the progress is not lost');

    // Synced (the tree is unmounted while syncing: live Drift streams of
    // the widget tree would stall a real database transaction).
    await syncOnline(tester, services);
    await openTasksTab(tester, services);
    await tester.tap(find.textContaining('Wymagają uwagi'));
    await openTask(tester, 'MM/0007');
    expect(find.text('Zablokowane'), findsWidgets);
    expect(find.textContaining('Regał zastawiony paletami'), findsOneWidget);
    expect(key('start-task'), findsNothing);
    expect(key('scan-target'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));

    // The supervisor reopens it (web panel); after the next sync the operator
    // can go on with the saved entries.
    await tester.runAsync(() async {
      final r = services.demoServer.actAs(
        'supervisor-1',
        WmsPermission.manager,
        'demo-transfer',
        WmsCommand.reopen,
      );
      expect(r.status, OperationStatus.applied, reason: '${r.error}');
      final sync = await services.scheduler.syncNow();
      expect(sync.outcome, SyncOutcome.success);
    });
    row = await taskRow(tester, services, 'demo-transfer');
    expect(row.status, anyOf(TaskStatus.open, TaskStatus.inProgress));
    expect(row.localDraft, isNotNull);
    await openTasksTab(tester, services);
    await openTask(tester, 'MM/0007');
    if (row.status == TaskStatus.open) {
      await tester.tap(key('start-task'));
    }
    await settle(tester, key('scan-product')); // the source was kept
    await tearDownApp(tester);
  });

  testWidgets('rejected by the supervisor: the comment is shown and the '
      'earlier entries are there to correct', (tester) async {
    tallScreen(tester);
    final services = await bootDemo(tester);
    await tester.runAsync(() async {
      await services.repo.startTask('demo-pick');
      await services.repo.completeTask(
        'demo-pick',
        result: {
          'lines': [
            {
              'key': 'l1',
              'pickedQty': 6,
              'fromLocationId': 'loc-a-01-01',
              'shortReason': ShortReason.damaged,
            },
            {'key': 'l2', 'pickedQty': 5, 'fromLocationId': 'loc-a-03-01'},
          ],
        },
      );
      services.demoApi.mode = FakeWmsNetwork.online;
      await services.scheduler.syncNow();
      final r = services.demoServer.actAs(
        'supervisor-1',
        WmsPermission.manager,
        'demo-pick',
        WmsCommand.reject,
        payload: {'comment': 'Sprawdź regał A-01'},
      );
      expect(r.status, OperationStatus.applied, reason: '${r.error}');
      await services.scheduler.syncNow();
    });
    await openTasksTab(tester, services);
    await openTask(tester, 'KOMP/1001');
    expect(key('rejected-banner'), findsOneWidget);
    expect(find.textContaining('Sprawdź regał A-01'), findsOneWidget);
    expect(find.textContaining('Wszystkie pozycje obsłużone'), findsOneWidget);
    expect(find.textContaining('6 z 10'), findsOneWidget);
    await tearDownApp(tester);
  });
}
