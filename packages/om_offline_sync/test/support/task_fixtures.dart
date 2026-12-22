import 'package:om_offline_sync/om_offline_sync.dart';

import 'harness.dart';
import 'wms_harness.dart';

const locPick = 'loc-pick'; // staging next to the packing station
const locOut = 'loc-out'; // outbound dock
const locC = 'loc-c01';
const operatorId = 'user-1'; // = FakeWmsServer.userId (the device's user)
const supervisorId = 'user-boss';

/// [seededWmsServer] + a packing staging area, an outbound dock and another
/// bin, with stock for the picking / dispatch scenarios.
FakeWmsServer seededTaskServer(TestTime time) {
  final s = seededWmsServer(time);
  for (final (id, code, type) in [
    (locPick, 'PACK-01', 'staging'),
    (locOut, 'OUT-01', 'dock'),
    (locC, 'C-01', 'bin'),
  ]) {
    s.upsert(WmsEntityTypes.location, id, {
      'warehouseId': wh,
      'code': code,
      'type': type,
      'isActive': true,
    });
  }
  s.setStock(wh, locOut, skuId, 4); // packed goods waiting for the truck
  return s;
}

/// A hand-written signature with a few strokes.
Map<String, dynamic> sig(String role, {String name = 'Jan Kowalski'}) => {
  'role': role,
  'name': name,
  'signedAt': '2026-12-22T08:00:00.000Z',
  'strokes': [
    [
      [10, 20],
      [120, 80],
      [300, 40],
    ],
    [
      [50, 100],
      [400, 120],
    ],
  ],
};

Map<String, dynamic> refusal(
  String role, {
  String reason = 'Nie chce podpisać',
}) => {
  'role': role,
  'name': 'Jan Kowalski',
  'signedAt': '2026-12-22T08:00:00.000Z',
  'refused': true,
  'refusalReason': reason,
};

// ------------------------------------------------------------- plans ----

Map<String, dynamic> receivingPlan({bool requireDriver = true}) => {
  'asnId': asnId,
  'stagingLocationId': locRecv,
  'carrier': 'Trans-Pol',
  'expectedVehiclePlate': 'DW 12345',
  'expectedPallets': 3,
  'requireDriverSignature': requireDriver,
  'autoFollowUp': true,
};

Map<String, dynamic> qualityPlan() => {
  'asnId': asnId,
  'stagingLocationId': locRecv,
  'lines': [
    {
      'key': 'l1',
      'receivingLineId': lineId,
      'variantId': skuId,
      'sku': 'SKU-1',
      'quantity': 20,
    },
  ],
};

Map<String, dynamic> pickingPlan() => {
  'pickToLocationId': locPick,
  'lines': [
    {
      'key': 'l1',
      'variantId': skuId,
      'sku': 'SKU-1',
      'quantity': 6,
      'fromLocationId': locA,
    },
  ],
};

Map<String, dynamic> packingPlan() => {
  'packFromLocationId': locPick,
  'outboundLocationId': locOut,
  'lines': [
    {'key': 'l1', 'variantId': skuId, 'sku': 'SKU-1', 'quantity': 4},
  ],
};

Map<String, dynamic> dispatchPlan() => {
  'outboundLocationId': locOut,
  'carrier': 'Trans-Pol',
  'expectedVehiclePlate': 'DW 12345',
  'expectedPackages': [
    {
      'packageId': 'pkg-1',
      'sscc': Sscc.generate(companyPrefix: '5901234', serial: 1),
      'summary': [
        {'variantId': skuId, 'sku': 'SKU-1', 'quantity': 3},
      ],
    },
    {
      'packageId': 'pkg-2',
      'sscc': Sscc.generate(companyPrefix: '5901234', serial: 2),
      'summary': [
        {'variantId': skuId, 'sku': 'SKU-1', 'quantity': 1},
      ],
    },
  ],
  'requireDriverSignature': true,
};

Map<String, dynamic> transferPlan({
  String unit = 'item',
  bool requireApproval = false,
  String? palletCode,
}) => {
  'unit': unit,
  'fromLocationId': locA,
  'toLocationId': locC,
  'palletCode': ?palletCode,
  'requireApproval': requireApproval,
  'lines': [
    {'key': 'l1', 'variantId': skuId, 'sku': 'SKU-1', 'quantity': 5},
  ],
};

// ----------------------------------------------------------- results ----

Map<String, dynamic> receivingResult({
  bool sealIntact = true,
  List<Map<String, dynamic>> remarks = const [],
  List<Map<String, dynamic>>? signatures,
}) => {
  'transport': {
    'driverName': 'Jan Kowalski',
    'vehiclePlate': 'DW 12345',
    'trailerPlate': 'DW 99887',
    'sealNumber': 'PL-778899',
    'sealIntact': sealIntact,
    'documentNumber': 'CMR/2026/118',
  },
  'palletsCount': 3,
  'remarks': remarks,
  'signatures':
      signatures ?? [sig('receiver', name: 'Operator'), sig('driver')],
};

Map<String, dynamic> qualityResult({
  double counted = 20,
  double rejected = 0,
  String? reason,
}) => {
  'lines': [
    {
      'key': 'l1',
      'countedQty': counted,
      'acceptedQty': counted - rejected,
      'rejectedQty': rejected,
      // OM keeps one status per line: only a fully rejected line is failed.
      'qcStatus': counted > 0 && rejected >= counted ? 'failed' : 'passed',
      'rejectionReason': ?reason,
    },
  ],
};

Map<String, dynamic> pickingResult({double picked = 6, String? shortReason}) =>
    {
      'lines': [
        {
          'key': 'l1',
          'pickedQty': picked,
          'fromLocationId': locA,
          'shortReason': ?shortReason,
        },
      ],
    };

Map<String, dynamic> packingResult({
  double quantity = 4,
  String? sscc,
  List<Map<String, dynamic>>? packages,
}) => {
  'packages':
      packages ??
      [
        {
          'packageId': 'pk-1',
          'sscc': sscc ?? Sscc.generate(companyPrefix: '5901234', serial: 11),
          'type': 'carton',
          'weightKg': 2.5,
          'contents': [
            {'key': 'l1', 'variantId': skuId, 'quantity': quantity},
          ],
        },
      ],
};

Map<String, dynamic> dispatchResult({
  List<String> loaded = const ['pkg-1', 'pkg-2'],
  List<String> missing = const [],
  bool documentsHanded = true,
  List<Map<String, dynamic>>? signatures,
}) => {
  'loaded': loaded,
  'missing': missing,
  'transport': {
    'carrier': 'Trans-Pol',
    'driverName': 'Jan Kowalski',
    'vehiclePlate': 'DW 12345',
    'sealNumber': 'PL-1',
    'documentNumber': 'WZ/77',
  },
  'checklist': {'documentsHanded': documentsHanded},
  'signatures': signatures ?? [sig('driver'), sig('loader', name: 'Ładowacz')],
};

Map<String, dynamic> transferResult({double moved = 5, String? palletCode}) => {
  'lines': [
    {'key': 'l1', 'movedQty': moved},
  ],
  'palletCode': ?palletCode,
};
