/// Vocabulary and plan accessors of the universal warehouse task
/// (`wms.task`, see `docs/wms-tasks-contract.md` §2, §4–§7).
library;

/// `taskType` (the putaway type lives in `wms.putaway_task`, the rest in
/// `wms.task`).
abstract final class TaskType {
  static const receiving = 'receiving';
  static const quality = 'quality';
  static const putaway = 'putaway';
  static const picking = 'picking';
  static const packing = 'packing';
  static const dispatch = 'dispatch';
  static const transfer = 'transfer';

  /// Types stored as `wms.task` rows.
  static const generic = [
    receiving,
    quality,
    picking,
    packing,
    dispatch,
    transfer,
  ];

  static const all = [
    receiving,
    quality,
    putaway,
    picking,
    packing,
    dispatch,
    transfer,
  ];
}

/// Status of `wms.task` (a putaway task uses the subset open / in_progress /
/// done / cancelled).
abstract final class TaskStatus {
  static const open = 'open';
  static const inProgress = 'in_progress';
  static const blocked = 'blocked';
  static const awaitingApproval = 'awaiting_approval';
  static const done = 'done';
  static const cancelled = 'cancelled';

  /// The operator may work on it.
  static const active = {open, inProgress};

  /// "Needs attention": a supervisor has to act (`blocked`, `awaiting_approval`).
  static const attention = {blocked, awaitingApproval};

  /// Terminal.
  static const history = {done, cancelled};
}

/// Which list segment a status belongs to.
enum WorkSegment { active, attention, history }

WorkSegment segmentOfStatus(String status) {
  if (TaskStatus.attention.contains(status)) return WorkSegment.attention;
  if (TaskStatus.history.contains(status)) return WorkSegment.history;
  return WorkSegment.active;
}

/// `report_exception` codes (§5).
abstract final class ExceptionCode {
  static const missingStock = 'missing_stock';
  static const wrongLocation = 'wrong_location';
  static const damaged = 'damaged';
  static const cannotComplete = 'cannot_complete';
  static const other = 'other';

  static const all = [
    missingStock,
    wrongLocation,
    damaged,
    cannotComplete,
    other,
  ];
}

/// `approval.reason` (§6).
abstract final class ApprovalReason {
  static const damage = 'damage';
  static const sealBroken = 'seal_broken';
  static const driverRefused = 'driver_refused';
  static const discrepancy = 'discrepancy';
  static const shortPick = 'short_pick';
  static const packMismatch = 'pack_mismatch';
  static const partialShipment = 'partial_shipment';
  static const unsigned = 'unsigned';
  static const restrictedZone = 'restricted_zone';
}

abstract final class SignatureRole {
  static const driver = 'driver';
  static const receiver = 'receiver';
  static const loader = 'loader';

  static const all = [driver, receiver, loader];
}

/// `result.remarks[].code` of a receiving task.
abstract final class RemarkCode {
  static const damage = 'damage';
  static const shortage = 'shortage';
  static const overage = 'overage';
  static const other = 'other';

  static const all = [damage, shortage, overage, other];
}

/// `result.packages[].type` of a packing task.
abstract final class PackageType {
  static const carton = 'carton';
  static const pallet = 'pallet';
  static const other = 'other';

  static const all = [carton, pallet, other];
}

/// Short-pick reasons (picking, §4).
abstract final class ShortReason {
  static const missingStock = 'missing_stock';
  static const damaged = 'damaged';
  static const other = 'other';

  static const all = [missingStock, damaged, other];
}

/// A line of a task plan (`payload.lines[]`).
class PlanLine {
  const PlanLine({
    required this.key,
    required this.variantId,
    required this.quantity,
    this.sku,
    this.lotId,
    this.fromLocationId,
    this.toLocationId,
    this.receivingLineId,
  });

  factory PlanLine.fromJson(Map<String, dynamic> json) => PlanLine(
    key: _str(json['key']) ?? '',
    variantId: _str(json['variantId']) ?? '',
    quantity: _num(json['quantity']),
    sku: _str(json['sku']),
    lotId: _str(json['lotId']),
    fromLocationId: _str(json['fromLocationId']),
    toLocationId: _str(json['toLocationId']),
    receivingLineId: _str(json['receivingLineId']),
  );

  final String key;
  final String variantId;
  final double quantity;
  final String? sku;
  final String? lotId;
  final String? fromLocationId;
  final String? toLocationId;
  final String? receivingLineId;
}

/// An expected package of a dispatch task (`payload.expectedPackages[]`).
class ExpectedPackage {
  const ExpectedPackage({
    required this.packageId,
    required this.sscc,
    this.packingTaskId,
    this.summary = const [],
  });

  factory ExpectedPackage.fromJson(Map<String, dynamic> json) =>
      ExpectedPackage(
        packageId: _str(json['packageId']) ?? '',
        sscc: _str(json['sscc']) ?? '',
        packingTaskId: _str(json['packingTaskId']),
        summary: [
          for (final e in (json['summary'] as List? ?? const []))
            if (e is Map) PlanLine.fromJson(e.cast<String, dynamic>()),
        ],
      );

  final String packageId;
  final String sscc;
  final String? packingTaskId;

  /// Contents (`variantId`, `quantity`); `key` is empty.
  final List<PlanLine> summary;
}

/// Typed read access to a task's `payload` (the plan).
class TaskPlan {
  const TaskPlan(this.taskType, this.payload);

  final String taskType;
  final Map<String, dynamic> payload;

  String? get asnId => _str(payload['asnId']);
  String? get stagingLocationId => _str(payload['stagingLocationId']);
  String? get dockLocationId => _str(payload['dockLocationId']);
  String? get quarantineLocationId => _str(payload['quarantineLocationId']);
  String? get carrier => _str(payload['carrier']);
  String? get expectedVehiclePlate => _str(payload['expectedVehiclePlate']);
  int? get expectedPallets => (payload['expectedPallets'] as num?)?.toInt();
  bool get requireDriverSignature => payload['requireDriverSignature'] != false;
  bool get autoFollowUp => payload['autoFollowUp'] != false;
  String? get salesOrderId => _str(payload['salesOrderId']);
  String? get salesOrderNumber => _str(payload['salesOrderNumber']);
  String? get pickToLocationId => _str(payload['pickToLocationId']);
  String? get packFromLocationId => _str(payload['packFromLocationId']);
  String? get outboundLocationId => _str(payload['outboundLocationId']);
  String? get pickingTaskId => _str(payload['pickingTaskId']);

  /// `item` or `pallet` (transfer).
  String get unit => _str(payload['unit']) == 'pallet' ? 'pallet' : 'item';
  String? get fromLocationId => _str(payload['fromLocationId']);
  String? get toLocationId => _str(payload['toLocationId']);
  String? get palletCode => _str(payload['palletCode']);
  bool get requireApproval => payload['requireApproval'] == true;

  List<PlanLine> get lines => [
    for (final e in (payload['lines'] as List? ?? const []))
      if (e is Map) PlanLine.fromJson(e.cast<String, dynamic>()),
  ];

  List<ExpectedPackage> get expectedPackages => [
    for (final e in (payload['expectedPackages'] as List? ?? const []))
      if (e is Map) ExpectedPackage.fromJson(e.cast<String, dynamic>()),
  ];

  PlanLine? lineByKey(String key) {
    for (final l in lines) {
      if (l.key == key) return l;
    }
    return null;
  }
}

String? _str(Object? v) => v is String && v.isNotEmpty ? v : null;
double _num(Object? v) =>
    v is num ? v.toDouble() : (v is String ? double.tryParse(v) ?? 0 : 0);
