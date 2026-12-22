import 'package:om_offline_sync/om_offline_sync.dart';

/// Id of the signed-in user in demo mode (see `AuthService.userId`).
const demoUserId = 'demo-user';

/// Demo warehouse for the in-app fake server: two warehouses, bins, SKUs with
/// and without lot/serial tracking, balances, ASNs, putaway tasks, lots that
/// are about to expire, reservations and a bit of movement history.
void seedDemoServer(FakeWmsServer s, {DateTime? now}) {
  // The demo user is a plain operator; receiving hands new putaway tasks
  // straight to them, so the demo needs no supervisor.
  s
    ..userId = demoUserId
    ..permissions = {...WmsPermission.operator}
    ..assignNewPutawayTo = demoUserId
    ..assignNewTasksTo = demoUserId;
  final t = (now ?? DateTime.now()).toUtc();
  String iso(Duration offset) => t.add(offset).toIso8601String();

  const main = 'wh-main';
  const cold = 'wh-cold';
  s.upsert(WmsEntityTypes.warehouse, main, {
    'code': 'MAG-1',
    'name': 'Magazyn główny',
    'isActive': true,
    'isPrimary': true,
    'city': 'Wrocław',
    'country': 'PL',
    'timezone': 'Europe/Warsaw',
  });
  s.upsert(WmsEntityTypes.warehouse, cold, {
    'code': 'MAG-2',
    'name': 'Chłodnia',
    'isActive': true,
    'isPrimary': false,
    'city': 'Wrocław',
    'country': 'PL',
  });

  for (final (id, wh, code, name, prio) in [
    ('z-recv', main, 'PRZ', 'Przyjęcia', 0),
    ('z-store', main, 'SKL', 'Składowanie', 1),
    ('z-ship', main, 'WYS', 'Wysyłka', 2),
    ('z-cold', cold, 'CHL', 'Chłodnia', 0),
  ]) {
    s.upsert(WmsEntityTypes.zone, id, {
      'warehouseId': wh,
      'code': code,
      'name': name,
      'priority': prio,
    });
  }

  final locations = <String, String>{}; // code -> id
  void loc(String wh, String code, String type) {
    final id = 'loc-$code'.toLowerCase();
    locations[code] = id;
    s.upsert(WmsEntityTypes.location, id, {
      'warehouseId': wh,
      'code': code,
      'type': type,
      'isActive': true,
      'capacityUnits': type == 'bin' ? 500 : null,
    });
  }

  loc(main, 'PRZ-01', 'staging');
  loc(main, 'RAMPA-1', 'dock');
  for (final aisle in ['A', 'B', 'C']) {
    for (var bay = 1; bay <= 3; bay++) {
      for (var level = 1; level <= 2; level++) {
        loc(main, '$aisle-0$bay-0$level', 'bin');
      }
    }
  }
  loc(main, 'WYS-01', 'staging');
  loc(cold, 'CHL-PRZ', 'staging');
  loc(cold, 'CHL-A-01', 'bin');
  loc(cold, 'CHL-A-02', 'bin');

  // SKUs: (id, sku, name, barcode, lot?, serial?, expiry?, reorder, safety)
  final skus = [
    (
      'sku-bolt',
      'SRB-M8',
      'Śruba M8 x 40 ocynk',
      '5901234500018',
      false,
      false,
      false,
      200.0,
      50.0,
    ),
    (
      'sku-nut',
      'NKR-M8',
      'Nakrętka M8',
      '5901234500025',
      false,
      false,
      false,
      200.0,
      50.0,
    ),
    (
      'sku-gloves',
      'RKW-L',
      'Rękawice robocze L',
      '5901234500032',
      false,
      false,
      false,
      40.0,
      10.0,
    ),
    (
      'sku-paint',
      'FRB-WH',
      'Farba biała 10 l',
      '5901234500049',
      true,
      false,
      true,
      20.0,
      5.0,
    ),
    (
      'sku-glue',
      'KLJ-PU',
      'Klej poliuretanowy 750 ml',
      '5901234500056',
      true,
      false,
      true,
      30.0,
      10.0,
    ),
    (
      'sku-drill',
      'WRT-18',
      'Wiertarka akumulatorowa 18V',
      '5901234500063',
      false,
      true,
      false,
      5.0,
      2.0,
    ),
    (
      'sku-yogurt',
      'JGR-NAT',
      'Jogurt naturalny 400 g',
      '5901234500070',
      true,
      false,
      true,
      60.0,
      20.0,
    ),
  ];
  for (final (id, sku, name, bar, lot, serial, exp, reorder, safety) in skus) {
    s.upsert(WmsEntityTypes.sku, id, {
      'productId': 'prod-$sku',
      'sku': sku,
      'name': name,
      'barcode': bar,
      'isActive': true,
      'defaultUom': 'szt',
      'trackLot': lot,
      'trackSerial': serial,
      'trackExpiration': exp,
      'defaultStrategy': exp ? 'fefo' : 'fifo',
      'reorderPoint': reorder,
      'safetyStock': safety,
    });
  }

  // Lots (some close to expiry).
  for (final (id, variant, sku, number, expiresIn) in [
    (
      'lot-paint-1',
      'sku-paint',
      'FRB-WH',
      'FRB-2611-A',
      const Duration(days: 420),
    ),
    (
      'lot-paint-2',
      'sku-paint',
      'FRB-WH',
      'FRB-2612-B',
      const Duration(days: 600),
    ),
    (
      'lot-glue-1',
      'sku-glue',
      'KLJ-PU',
      'KLJ-2606-X',
      const Duration(days: 12),
    ),
    (
      'lot-glue-2',
      'sku-glue',
      'KLJ-PU',
      'KLJ-2610-Y',
      const Duration(days: 300),
    ),
    ('lot-yog-1', 'sku-yogurt', 'JGR-NAT', 'JGR-1205', const Duration(days: 6)),
    (
      'lot-yog-2',
      'sku-yogurt',
      'JGR-NAT',
      'JGR-1212',
      const Duration(days: 21),
    ),
  ]) {
    s.upsert(WmsEntityTypes.lot, id, {
      'catalogVariantId': variant,
      'sku': sku,
      'lotNumber': number,
      'batchNumber': number,
      'manufacturedAt': iso(const Duration(days: -60)),
      'bestBeforeAt': iso(expiresIn - const Duration(days: 7)),
      'expiresAt': iso(expiresIn),
      'status': 'available',
    });
  }

  // Stock.
  void stock(
    String wh,
    String code,
    String variant,
    double qty, {
    String? lot,
  }) => s.setStock(wh, locations[code]!, variant, qty, lot: lot);
  stock(main, 'A-01-01', 'sku-bolt', 1200);
  stock(main, 'A-01-02', 'sku-bolt', 300);
  stock(main, 'A-02-01', 'sku-nut', 90); // below reorder point
  stock(main, 'A-03-01', 'sku-gloves', 80);
  stock(main, 'B-01-01', 'sku-paint', 24, lot: 'lot-paint-1');
  stock(main, 'B-01-02', 'sku-paint', 40, lot: 'lot-paint-2');
  stock(main, 'B-02-01', 'sku-glue', 18, lot: 'lot-glue-1');
  stock(main, 'B-02-02', 'sku-glue', 60, lot: 'lot-glue-2');
  stock(main, 'C-01-01', 'sku-drill', 3);
  stock(cold, 'CHL-A-01', 'sku-yogurt', 48, lot: 'lot-yog-1');
  stock(cold, 'CHL-A-02', 'sku-yogurt', 120, lot: 'lot-yog-2');
  // Waiting for putaway (tasks below).
  stock(main, 'PRZ-01', 'sku-gloves', 30);
  stock(main, 'PRZ-01', 'sku-bolt', 50);
  stock(main, 'PRZ-01', 'sku-nut', 50);

  // Goods waiting in the packing staging area (WYS-01) and on the outbound
  // dock (RAMPA-1) for the packing and dispatch demo tasks below.
  stock(main, 'WYS-01', 'sku-nut', 8);
  stock(main, 'RAMPA-1', 'sku-gloves', 4);
  stock(main, 'RAMPA-1', 'sku-nut', 8);

  // Reservations.
  s.upsert(WmsEntityTypes.reservation, 'res-1', {
    'warehouseId': main,
    'catalogVariantId': 'sku-bolt',
    'lotId': null,
    'serialNumber': null,
    'quantity': 400,
    'sourceType': 'order',
    'sourceId': 'order-1001',
    'expiresAt': iso(const Duration(days: 3)),
    'status': 'active',
  });
  s.upsert(WmsEntityTypes.reservation, 'res-2', {
    'warehouseId': main,
    'catalogVariantId': 'sku-paint',
    'lotId': 'lot-paint-1',
    'serialNumber': null,
    'quantity': 10,
    'sourceType': 'order',
    'sourceId': 'order-1002',
    'expiresAt': null,
    'status': 'active',
  });

  // ASNs and lines.
  s.upsert(WmsEntityTypes.asn, 'asn-1', {
    'warehouseId': main,
    'vendorId': null,
    'status': AsnStatus.inTransit,
    'expectedAt': iso(const Duration(hours: 3)),
    'referenceNumber': 'PO-2026-0412',
    'notes': 'Dostawa od Fastener Polska. Palety 1–3.',
  });
  for (final (id, variant, qty) in [
    ('line-1', 'sku-bolt', 600),
    ('line-2', 'sku-nut', 600),
    ('line-3', 'sku-gloves', 100),
  ]) {
    s.upsert(WmsEntityTypes.receivingLine, id, {
      'asnId': 'asn-1',
      'catalogVariantId': variant,
      'expectedQty': qty,
      'receivedQty': 0,
      'qcStatus': QcStatus.pending,
      'targetStagingLocationId': locations['PRZ-01'],
    });
  }
  s.upsert(WmsEntityTypes.asn, 'asn-2', {
    'warehouseId': main,
    'status': AsnStatus.inTransit,
    'expectedAt': iso(const Duration(days: 1)),
    'referenceNumber': 'PO-2026-0415',
    'notes': 'Farby i kleje (partie, terminy ważności).',
  });
  for (final (id, variant, qty) in [
    ('line-4', 'sku-paint', 36),
    ('line-5', 'sku-glue', 48),
    ('line-6', 'sku-drill', 4),
  ]) {
    s.upsert(WmsEntityTypes.receivingLine, id, {
      'asnId': 'asn-2',
      'catalogVariantId': variant,
      'expectedQty': qty,
      'receivedQty': 0,
      'qcStatus': QcStatus.pending,
      'targetStagingLocationId': locations['PRZ-01'],
    });
  }
  s.upsert(WmsEntityTypes.asn, 'asn-3', {
    'warehouseId': cold,
    'status': AsnStatus.draft,
    'expectedAt': iso(const Duration(days: 2)),
    'referenceNumber': 'PO-2026-0420',
    'notes': null,
  });
  s.upsert(WmsEntityTypes.receivingLine, 'line-7', {
    'asnId': 'asn-3',
    'catalogVariantId': 'sku-yogurt',
    'expectedQty': 96,
    'receivedQty': 0,
    'qcStatus': QcStatus.pending,
    'targetStagingLocationId': locations['CHL-PRZ'],
  });

  // Putaway tasks. The demo account is a floor operator (`demo-user`): it
  // sees only the tasks assigned to it (a supervisor would hand them out in
  // the web panel), one with a fixed target bin, two where it picks any bin.
  // One more task belongs to a colleague and must not show up.
  void task(
    String id, {
    required String variant,
    required double quantity,
    required String? target,
    required String? assignedTo,
    required int priority,
    required Duration age,
  }) => s.upsert(WmsEntityTypes.putawayTask, id, {
    'warehouseId': main,
    'sourceLocationId': locations['PRZ-01'],
    'targetLocationId': target == null ? null : locations[target],
    'catalogVariantId': variant,
    'lotId': null,
    'serialNumber': null,
    'quantity': quantity,
    'status': PutawayStatus.open,
    'assignedTo': assignedTo,
    'priority': priority,
    'createdAt': iso(-age),
    'resultMovementId': null,
    'completedAt': null,
  });
  task(
    'task-1',
    variant: 'sku-gloves',
    quantity: 30,
    target: null,
    assignedTo: demoUserId,
    priority: 3,
    age: const Duration(hours: 2),
  );
  task(
    'task-2',
    variant: 'sku-bolt',
    quantity: 50,
    target: 'A-01-02',
    assignedTo: demoUserId,
    priority: 5,
    age: const Duration(hours: 1),
  );
  task(
    'task-3',
    variant: 'sku-nut',
    quantity: 40,
    target: null,
    assignedTo: demoUserId,
    priority: 5,
    age: const Duration(minutes: 30),
  );
  task(
    'task-4',
    variant: 'sku-nut',
    quantity: 10,
    target: null,
    assignedTo: 'user-office',
    priority: 1,
    age: const Duration(hours: 3),
  );

  // Universal tasks (`wms.task`): one of every type, assigned to the demo
  // operator. A colleague's task must not show up.
  Map<String, dynamic> line(
    String key,
    String variant,
    String sku,
    num quantity, {
    String? from,
    String? receivingLineId,
  }) => {
    'key': key,
    'variantId': variant,
    'sku': sku,
    'quantity': quantity,
    'fromLocationId': ?(from == null ? null : locations[from]),
    'receivingLineId': ?receivingLineId,
  };
  String sscc(int serial) =>
      Sscc.generate(companyPrefix: '5901234', serial: serial);

  s.addTask(
    'demo-recv',
    type: TaskType.receiving,
    reference: 'PRZ/0412',
    warehouseId: main,
    assignedTo: demoUserId,
    priority: 1,
    createdAt: t.subtract(const Duration(hours: 4)),
    sourceType: 'asn',
    sourceId: 'asn-1',
    sourceRef: 'PO-2026-0412',
    payload: {
      'asnId': 'asn-1',
      'stagingLocationId': locations['PRZ-01'],
      'carrier': 'Trans-Pol',
      'expectedVehiclePlate': 'DW 12345',
      'expectedPallets': 3,
      'requireDriverSignature': true,
      'autoFollowUp': true,
    },
  );
  s.addTask(
    'demo-quality',
    type: TaskType.quality,
    reference: 'KJ/0415',
    warehouseId: main,
    assignedTo: demoUserId,
    priority: 4,
    createdAt: t.subtract(const Duration(hours: 3)),
    sourceType: 'asn',
    sourceId: 'asn-2',
    sourceRef: 'PO-2026-0415',
    payload: {
      'asnId': 'asn-2',
      'stagingLocationId': locations['PRZ-01'],
      'lines': [
        line('l1', 'sku-paint', 'FRB-WH', 36, receivingLineId: 'line-4'),
        line('l2', 'sku-glue', 'KLJ-PU', 48, receivingLineId: 'line-5'),
        line('l3', 'sku-drill', 'WRT-18', 4, receivingLineId: 'line-6'),
      ],
    },
  );
  s.addTask(
    'demo-pick',
    type: TaskType.picking,
    reference: 'KOMP/1001',
    warehouseId: main,
    assignedTo: demoUserId,
    priority: 2,
    createdAt: t.subtract(const Duration(hours: 2, minutes: 30)),
    sourceType: 'order',
    sourceId: 'order-1001',
    sourceRef: 'ZAM-1001',
    payload: {
      'pickToLocationId': locations['WYS-01'],
      'lines': [
        line('l1', 'sku-bolt', 'SRB-M8', 10, from: 'A-01-01'),
        line('l2', 'sku-gloves', 'RKW-L', 5, from: 'A-03-01'),
      ],
    },
  );
  s.addTask(
    'demo-pack',
    type: TaskType.packing,
    reference: 'PAK/1001',
    warehouseId: main,
    assignedTo: demoUserId,
    priority: 3,
    createdAt: t.subtract(const Duration(hours: 2)),
    sourceType: 'order',
    sourceId: 'order-1001',
    sourceRef: 'ZAM-1001',
    payload: {
      'packFromLocationId': locations['WYS-01'],
      'outboundLocationId': locations['RAMPA-1'],
      'lines': [line('l1', 'sku-nut', 'NKR-M8', 8)],
    },
  );
  s.addTask(
    'demo-dispatch',
    type: TaskType.dispatch,
    reference: 'WYS/1001',
    warehouseId: main,
    assignedTo: demoUserId,
    priority: 6,
    createdAt: t.subtract(const Duration(hours: 1, minutes: 30)),
    sourceType: 'order',
    sourceId: 'order-1001',
    sourceRef: 'ZAM-1001',
    payload: {
      'outboundLocationId': locations['RAMPA-1'],
      'carrier': 'Trans-Pol',
      'expectedVehiclePlate': 'DW 54321',
      'requireDriverSignature': true,
      'expectedPackages': [
        {
          'packageId': 'demo-pkg-1',
          'sscc': sscc(101),
          'summary': [
            {'variantId': 'sku-gloves', 'sku': 'RKW-L', 'quantity': 4},
          ],
        },
        {
          'packageId': 'demo-pkg-2',
          'sscc': sscc(102),
          'summary': [
            {'variantId': 'sku-nut', 'sku': 'NKR-M8', 'quantity': 8},
          ],
        },
      ],
    },
  );
  s.addTask(
    'demo-transfer',
    type: TaskType.transfer,
    reference: 'MM/0007',
    warehouseId: main,
    assignedTo: demoUserId,
    priority: 7,
    createdAt: t.subtract(const Duration(hours: 1)),
    payload: {
      'unit': 'item',
      'fromLocationId': locations['A-01-02'],
      'toLocationId': locations['C-02-01'],
      'requireApproval': false,
      'lines': [line('l1', 'sku-bolt', 'SRB-M8', 20)],
    },
  );
  s.addTask(
    'demo-transfer-other',
    type: TaskType.transfer,
    reference: 'MM/0008',
    warehouseId: main,
    assignedTo: 'user-office',
    priority: 1,
    createdAt: t.subtract(const Duration(hours: 5)),
    payload: {
      'unit': 'item',
      'fromLocationId': locations['A-01-01'],
      'toLocationId': locations['C-01-01'],
      'lines': [line('l1', 'sku-bolt', 'SRB-M8', 5)],
    },
  );

  // A little history.
  for (var i = 0; i < 6; i++) {
    s.upsert(WmsEntityTypes.movement, 'mov-seed-$i', {
      'warehouseId': main,
      'locationFromId': i.isEven ? locations['PRZ-01'] : locations['A-01-01'],
      'locationToId': i.isEven ? locations['A-01-01'] : locations['WYS-01'],
      'catalogVariantId': i.isEven ? 'sku-bolt' : 'sku-nut',
      'lotId': null,
      'serialNumber': null,
      'quantity': 20.0 + i * 5,
      'type': i.isEven ? 'putaway' : 'pick',
      'referenceType': 'manual',
      'referenceId': 'seed-$i',
      'performedBy': 'user-office',
      'performedAt': iso(Duration(hours: -(i + 1) * 3)),
      'receivedAt': iso(Duration(hours: -(i + 1) * 3)),
      'reason': null,
      'reasonCode': null,
    });
  }
}
