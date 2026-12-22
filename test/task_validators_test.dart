import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/app/app_services.dart';
import 'package:wms_mobile/app/connectivity_monitor.dart';
import 'package:wms_mobile/app/session_store.dart';
import 'package:wms_mobile/features/tasks/task_validators.dart';
import 'package:wms_mobile/ui/task_labels.dart';

import 'support/app_harness.dart';

void main() {
  late AppServices services;
  late WmsDirectory dir;
  late TaskScanValidator scan;

  setUpAll(() async {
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
    dir = await services.queries.loadDirectory();
    scan = TaskScanValidator(dir);
  });
  tearDownAll(() => services.shutdown());

  String locId(String code) => dir.findLocationByCode(code)!.id;

  group('locations', () {
    test('the right one passes, case does not matter', () {
      final r = scan.location(
        'a-01-01',
        expectedId: locId('A-01-01'),
        role: 'kompletacji',
      );
      expect(r.ok, isTrue);
      expect(r.value!.code, 'A-01-01');
    });

    test('another location says which one was expected', () {
      final r = scan.location(
        'A-01-02',
        expectedId: locId('A-01-01'),
        role: 'kompletacji',
      );
      expect(r.ok, isFalse);
      expect(r.error, contains('To nie jest lokalizacja kompletacji'));
      expect(r.error, contains('A-01-02'));
      expect(r.error, contains('A-01-01'));
    });

    test('unknown and empty codes', () {
      expect(
        scan.location('ZZZ', expectedId: null, role: 'x').error,
        contains('Nie znaleziono lokalizacji'),
      );
      expect(
        scan.location('  ', expectedId: null, role: 'x').error,
        'Zeskanuj lub wpisz kod.',
      );
    });

    test('no expectation: any active location of the warehouse', () {
      expect(scan.location('B-02-02', expectedId: null, role: 'x').ok, isTrue);
    });
  });

  group('products', () {
    test('by barcode and by SKU code', () {
      expect(
        scan.product('5901234500018', expectedVariantId: 'sku-bolt').ok,
        isTrue,
      );
      expect(scan.product('srb-m8', expectedVariantId: 'sku-bolt').ok, isTrue);
    });

    test('a different product names both', () {
      final r = scan.product('NKR-M8', expectedVariantId: 'sku-bolt');
      expect(r.ok, isFalse);
      expect(r.error, contains('To nie jest właściwy towar'));
      expect(r.error, contains('Nakrętka M8'));
      expect(r.error, contains('Śruba M8'));
    });

    test('plan line lookup: not in the task / already done', () {
      const lines = [
        PlanLine(key: 'l1', variantId: 'sku-bolt', quantity: 5),
        PlanLine(key: 'l2', variantId: 'sku-nut', quantity: 5),
      ];
      expect(scan.planLine('SRB-M8', lines).value!.key, 'l1');
      expect(
        scan.planLine('RKW-L', lines).error,
        contains('nie występuje w tym zadaniu'),
      );
      expect(
        scan.planLine('SRB-M8', lines, isOpen: (l) => l.key != 'l1').error,
        contains('już w całości obsłużony'),
      );
    });
  });

  group('packages (SSCC)', () {
    final good = Sscc.generate(companyPrefix: '5901234', serial: 1);
    final other = Sscc.generate(companyPrefix: '5901234', serial: 2);
    final expected = [
      ExpectedPackage(packageId: 'p1', sscc: good),
      ExpectedPackage(packageId: 'p2', sscc: other),
    ];

    test('valid, listed, not yet loaded', () {
      expect(scan.package(good, expected, {}).value!.packageId, 'p1');
      // Labels print the AI "(00)" and spaces: still the same code.
      expect(scan.package('(00) $good', expected, {}).value!.packageId, 'p1');
    });

    test('check digit wrong', () {
      final broken =
          '${good.substring(0, 17)}${(int.parse(good[17]) + 1) % 10}';
      expect(
        scan.package(broken, expected, {}).error,
        contains('nie jest prawidłowy numer SSCC'),
      );
    });

    test('not part of the shipment, loaded twice', () {
      final stranger = Sscc.generate(companyPrefix: '5901234', serial: 77);
      expect(
        scan.package(stranger, expected, {}).error,
        contains('nie należy do tego załadunku'),
      );
      expect(
        scan.package(good, expected, {'p1'}).error,
        contains('jest już załadowana'),
      );
    });

    test('garbage', () {
      expect(scan.package('abc', expected, {}).ok, isFalse);
      expect(scan.package('', expected, {}).error, 'Zeskanuj lub wpisz kod.');
    });
  });

  group('pallet code', () {
    test('free code accepted, planned code must match', () {
      expect(scan.palletCode('PAL-1').value, 'PAL-1');
      expect(scan.palletCode('pal-1', expected: 'PAL-1').ok, isTrue);
      expect(
        scan.palletCode('PAL-2', expected: 'PAL-1').error,
        contains('To nie ta paleta'),
      );
    });
  });

  group('entry validation', () {
    test('transport of a receiving', () {
      expect(
        TaskEntryValidator.transportErrors({}, dispatch: false).keys,
        containsAll([
          'driverName',
          'vehiclePlate',
          'documentNumber',
          'sealIntact',
        ]),
      );
      expect(
        TaskEntryValidator.transportErrors({
          'driverName': 'Jan',
          'vehiclePlate': 'DW 1',
          'documentNumber': 'CMR 1',
          'sealIntact': false,
        }, dispatch: false),
        isEmpty,
      );
    });

    test('transport of a dispatch needs the seal number', () {
      final errors = TaskEntryValidator.transportErrors({
        'driverName': 'Jan',
        'vehiclePlate': 'DW 1',
        'documentNumber': 'WZ 1',
      }, dispatch: true);
      expect(errors.keys, ['sealNumber']);
    });

    test('plate warning ignores spaces and case', () {
      expect(TaskEntryValidator.plateWarning('dw12345', 'DW 12345'), isNull);
      expect(TaskEntryValidator.plateWarning('WX 1', 'DW 12345'), isNotNull);
      expect(TaskEntryValidator.plateWarning('', 'DW 12345'), isNull);
    });

    test('quantities', () {
      expect(TaskEntryValidator.quantity('3', max: 5), isNull);
      expect(TaskEntryValidator.quantity('3,5', max: 5), isNull);
      expect(TaskEntryValidator.quantity('', max: 5), 'Podaj ilość.');
      expect(
        TaskEntryValidator.quantity('0', max: 5),
        contains('większa od zera'),
      );
      expect(TaskEntryValidator.quantity('0', max: 5, allowZero: true), isNull);
      expect(
        TaskEntryValidator.quantity('-1', max: 5, allowZero: true),
        contains('większa od zera'),
      );
      expect(
        TaskEntryValidator.quantity('6', max: 5),
        contains('większa niż 5'),
      );
    });

    test('weight and pallets count are optional', () {
      expect(TaskEntryValidator.weight(''), isNull);
      expect(TaskEntryValidator.weight('2,5'), isNull);
      expect(TaskEntryValidator.weight('0'), isNotNull);
      expect(TaskEntryValidator.palletsCount(''), isNull);
      expect(TaskEntryValidator.palletsCount('3'), isNull);
      expect(TaskEntryValidator.palletsCount('2,5'), isNotNull);
      expect(TaskEntryValidator.palletsCount('-1'), isNotNull);
    });
  });

  test('packing progress: what is packed and what is left', () {
    const lines = [
      PlanLine(key: 'l1', variantId: 'sku-bolt', quantity: 10),
      PlanLine(key: 'l2', variantId: 'sku-nut', quantity: 4),
    ];
    final packages = [
      {
        'contents': [
          {'key': 'l1', 'variantId': 'sku-bolt', 'quantity': 6},
        ],
      },
      {
        'contents': [
          {'key': 'l1', 'variantId': 'sku-bolt', 'quantity': 4},
          {'key': 'l2', 'variantId': 'sku-nut', 'quantity': 1},
        ],
      },
    ];
    final p = PackingProgress(lines, packages);
    expect(p.packedOf(lines[0]), 10);
    expect(p.remaining(lines[0]), 0);
    expect(p.remaining(lines[1]), 3);
    expect(p.complete, isFalse);
    expect(p.anyPacked, isTrue);
    expect(PackingProgress(lines, const []).anyPacked, isFalse);
  });

  group('labels and status mapping', () {
    test('every task type and status has a Polish name', () {
      for (final type in TaskType.all) {
        expect(taskTypeLabel(type), isNot(type), reason: type);
      }
      for (final status in [
        ...TaskStatus.active,
        ...TaskStatus.attention,
        ...TaskStatus.history,
      ]) {
        expect(taskStatusLabel(status), isNot(status), reason: status);
      }
      for (final code in ExceptionCode.all) {
        expect(exceptionCodeLabel(code), isNot(code));
      }
      for (final r in [
        ApprovalReason.damage,
        ApprovalReason.sealBroken,
        ApprovalReason.driverRefused,
        ApprovalReason.discrepancy,
        ApprovalReason.shortPick,
        ApprovalReason.packMismatch,
        ApprovalReason.partialShipment,
        ApprovalReason.unsigned,
        ApprovalReason.restrictedZone,
      ]) {
        expect(approvalReasonLabel(r), isNot(r));
      }
    });

    test('segments: active / attention / history', () {
      expect(segmentOfStatus(TaskStatus.open), WorkSegment.active);
      expect(segmentOfStatus(TaskStatus.inProgress), WorkSegment.active);
      expect(segmentOfStatus(TaskStatus.blocked), WorkSegment.attention);
      expect(
        segmentOfStatus(TaskStatus.awaitingApproval),
        WorkSegment.attention,
      );
      expect(segmentOfStatus(TaskStatus.done), WorkSegment.history);
      expect(segmentOfStatus(TaskStatus.cancelled), WorkSegment.history);
    });

    test('approval reasons: OM sends several, all are listed', () {
      expect(
        approvalReasonsText({
          'reason': 'damage',
          'reasons': ['damage', 'seal_broken', 'driver_refused'],
        }),
        'zgłoszone uszkodzenie, plomba naruszona, kierowca odmówił podpisu',
      );
      expect(
        approvalReasonsText({'reason': 'short_pick'}),
        'niedobór przy zbieraniu',
      );
      expect(approvalReasonsText(null), 'rozbieżność');
    });
  });
}
