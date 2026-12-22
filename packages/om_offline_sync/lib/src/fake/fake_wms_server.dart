import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';

import '../api/contract.dart';
import '../api/sync_api.dart';
import '../model/enums.dart';
import '../wms/wms_entity_types.dart';
import '../wms/wms_task_model.dart';
import '../wms/wms_task_rules.dart';

part 'fake_wms_server_tasks.dart';

/// Feature ids checked by [FakeWmsServer] (the same names as in Open Mercato).
abstract final class WmsPermission {
  static const view = 'wms.view';
  static const managePutaway = 'wms.manage_putaway';
  static const adjustInventory = 'wms.adjust_inventory';
  static const receiveInventory = 'wms.receive_inventory';
  static const cycleCount = 'wms.cycle_count';
  static const manageAsn = 'wms.manage_asn';

  // Universal tasks (`wms_ops`, contract `docs/wms-tasks-contract.md` §8).
  static const opsView = 'wms_ops.view';
  static const opsCreate = 'wms_ops.create';
  static const opsManage = 'wms_ops.manage';
  static const opsApprove = 'wms_ops.approve';
  static const opsExecute = 'wms_ops.execute';

  /// A warehouse floor worker: works on tasks assigned to them.
  static const operator = {
    view,
    adjustInventory,
    receiveInventory,
    cycleCount,
    opsExecute,
  };

  /// A supervisor: additionally hands out, cancels and approves tasks.
  static const manager = {
    ...operator,
    managePutaway,
    manageAsn,
    opsView,
    opsCreate,
    opsManage,
    opsApprove,
  };
}

/// In-memory implementation of the WMS part of the sync contract
/// (`docs/wms-sync-contract.md`). An executable specification of the backend
/// behavior: used by the tests and by the demo mode of the app (no Open
/// Mercato needed). The real backend is the `mobile_sync` module in the
/// `M-P-IT-SOLUTIONS/mercato-mobile-sync` repository.
class FakeWmsServer {
  FakeWmsServer({Clock? clock}) : _clock = clock ?? const Clock();

  final Clock _clock;
  int _seq = 0;
  final _records = <String, Map<String, _Rec>>{};
  final _operations = <String, _StoredResult>{};

  /// Id of the user behind the token (`performedBy`, `assign` default).
  String userId = 'user-1';

  /// Features of that user. Default: a floor operator, who cannot `assign` or
  /// `cancel` putaway tasks and may `start` / `complete` only tasks assigned
  /// to them. Use [WmsPermission.manager] for a supervisor.
  Set<String> permissions = {...WmsPermission.operator};

  /// Who new putaway tasks (created by receiving) are assigned to. `null` =
  /// unassigned, as in Open Mercato (a supervisor hands them out). The demo
  /// sets it to the demo operator, so that there is no supervisor to wait for.
  String? assignNewPutawayTo;

  /// Who follow-up tasks (quality after receiving, packing after picking) are
  /// assigned to. `null` = unassigned (a supervisor hands them out).
  String? assignNewTasksTo;

  /// Dev switch `WMS_OPS_ALLOW_SELF_APPROVE`: the executor may approve their
  /// own task (the "four eyes" rule is off).
  bool allowSelfApprove = false;

  /// Number of operations actually executed (replays are not counted).
  int executedOps = 0;

  // ------------------------------------------------------------ seeding --

  /// Inserts or replaces a server record (as if created in the OM panel).
  void upsert(String type, String id, Map<String, dynamic> fields) {
    final byId = _records.putIfAbsent(type, () => {});
    byId[id] = _Rec(id, Map.of(fields), ++_seq, _clock.now().toUtc());
  }

  void remove(String type, String id) {
    final rec = _records[type]?[id];
    if (rec == null) return;
    rec
      ..deletedAt = _clock.now().toUtc()
      ..seq = ++_seq;
  }

  Map<String, dynamic>? fieldsOf(String type, String id) =>
      _records[type]?[id]?.fields;

  Iterable<Map<String, dynamic>> all(String type) =>
      (_records[type]?.values ?? const <_Rec>[]).map((r) => r.fields);

  String balanceId(
    String warehouse,
    String location,
    String variant, [
    String? lot,
    String? serial,
  ]) => 'bal:$warehouse|$location|$variant|${lot ?? ''}|${serial ?? ''}';

  double onHand(
    String warehouse,
    String location,
    String variant, [
    String? lot,
    String? serial,
  ]) =>
      (fieldsOf(
                WmsEntityTypes.balance,
                balanceId(warehouse, location, variant, lot, serial),
              )?['quantityOnHand']
              as num?)
          ?.toDouble() ??
      0;

  /// Sets stock directly (a change made in the OM panel / another device).
  void setStock(
    String warehouse,
    String location,
    String variant,
    double quantity, {
    String? lot,
    String? serial,
  }) {
    final id = balanceId(warehouse, location, variant, lot, serial);
    final existing = fieldsOf(WmsEntityTypes.balance, id);
    upsert(WmsEntityTypes.balance, id, {
      'warehouseId': warehouse,
      'locationId': location,
      'catalogVariantId': variant,
      'lotId': lot,
      'serialNumber': serial,
      'quantityOnHand': quantity,
      'quantityReserved': existing?['quantityReserved'] ?? 0,
      'quantityAllocated': existing?['quantityAllocated'] ?? 0,
    });
  }

  // --------------------------------------------------------------- pull --

  PullPage pull(String type, {String? cursor, int limit = 100}) {
    final after = int.tryParse(cursor ?? '') ?? 0;
    final changed =
        (_records[type]?.values ?? const <_Rec>[])
            .where((r) => r.seq > after && _visibleToUser(type, r))
            .toList()
          ..sort((a, b) => a.seq.compareTo(b.seq));
    final page = changed.take(limit).toList();
    return PullPage(
      items: [for (final r in page) _remote(r)],
      nextCursor: page.isEmpty ? cursor : page.last.seq.toString(),
      hasMore: changed.length > limit,
    );
  }

  /// Contract §9 / §11.6: a manager (`wms_ops.manage`) pulls every
  /// `wms.task`, everybody else only the tasks assigned to them (plus the
  /// ones just handed over to somebody else, so the phone drops them).
  bool _visibleToUser(String type, _Rec r) {
    if (type != WmsEntityTypes.task || _can(WmsPermission.opsManage)) {
      return true;
    }
    return r.fields['assignedTo'] == userId ||
        r.formerAssignees.contains(userId);
  }

  RemoteRecord _remote(_Rec r) {
    final f = Map<String, dynamic>.of(r.fields);
    if (r.fields.containsKey('taskType')) _stripStrokes(f);
    if (r.fields['quantityOnHand'] != null) {
      f['quantityAvailable'] =
          (r.fields['quantityOnHand'] as num) -
          ((r.fields['quantityReserved'] as num?) ?? 0) -
          ((r.fields['quantityAllocated'] as num?) ?? 0);
    }
    return RemoteRecord(
      id: r.id,
      version: r.version,
      updatedAt: r.updatedAt,
      deletedAt: r.deletedAt,
      fields: f,
    );
  }

  // --------------------------------------------------------------- push --

  PushResponse push(List<PushOperation> ops) =>
      PushResponse([for (final op in ops) _process(op)]);

  OperationResult _process(PushOperation op) {
    final hash = jsonEncode({
      'opType': op.opType.name,
      'entityType': op.entityType,
      'entityId': op.entityId,
      'baseVersion': op.baseVersion,
      'payload': op.payload,
    });
    final previous = _operations[op.opId];
    if (previous != null) {
      if (previous.hash != hash) {
        return _rejected(op, 'IDEMPOTENCY_KEY_MISMATCH', 'opId reused');
      }
      return previous.result.copyWith(replayed: true);
    }
    final result = switch (op.entityType) {
      WmsEntityTypes.putawayTask => _putaway(op),
      WmsEntityTypes.task => _task(op),
      WmsEntityTypes.receivingLine => _receivingLine(op),
      WmsEntityTypes.asn => _asn(op),
      WmsEntityTypes.stockOp => _stockOp(op),
      _ => _rejected(op, 'READ_ONLY_ENTITY', '${op.entityType} is read-only'),
    };
    _operations[op.opId] = _StoredResult(hash, result);
    if (result.status == OperationStatus.applied) executedOps++;
    return result;
  }

  OperationResult _rejected(PushOperation op, String code, String message) =>
      OperationResult(
        opId: op.opId,
        status: OperationStatus.rejected,
        entityId: op.entityId,
        error: OperationError(code: code, message: message),
      );

  OperationResult _conflict(PushOperation op, _Rec? current, String code) =>
      OperationResult(
        opId: op.opId,
        status: OperationStatus.conflict,
        entityId: op.entityId,
        error: OperationError(code: code, message: code),
        serverVersion: current?.version,
        serverRecord: current == null ? null : _remote(current),
      );

  OperationResult _applied(PushOperation op, _Rec rec) => OperationResult(
    opId: op.opId,
    status: OperationStatus.applied,
    entityId: op.entityId,
    newVersion: rec.version,
    record: _remote(rec),
  );

  void _touch(_Rec rec) {
    rec
      ..seq = ++_seq
      ..updatedAt = _clock.now().toUtc();
  }

  // ----------------------------------------------------------- putaway --

  OperationResult _forbidden(PushOperation op, String what) =>
      _rejected(op, 'FORBIDDEN', 'Missing permission for $what');

  bool _can(String feature) => permissions.contains(feature);

  OperationResult _putaway(PushOperation op) {
    if (op.opType != OpType.update) {
      return _rejected(op, 'UNSUPPORTED_OP', 'Only actions are supported');
    }
    final rec = _records[WmsEntityTypes.putawayTask]?[op.entityId];
    if (rec == null || rec.deletedAt != null) {
      return _conflict(op, null, 'VERSION_CONFLICT');
    }
    if (rec.version != op.baseVersion) {
      return _conflict(op, rec, 'VERSION_CONFLICT');
    }
    final f = rec.fields;
    final status = f['status'] as String;
    final live =
        status == PutawayStatus.open || status == PutawayStatus.inProgress;
    final manager = _can(WmsPermission.managePutaway);
    final mine = f['assignedTo'] == userId;
    switch (op.payload['action']) {
      case WmsCommand.assign:
        if (!manager) return _forbidden(op, 'assigning putaway tasks');
        if (!live) return _conflict(op, rec, 'STATE_CONFLICT');
        f['assignedTo'] = op.payload['assignedTo'] ?? userId;
      case WmsCommand.start:
        if (!manager && !(_can(WmsPermission.adjustInventory) && mine)) {
          return _forbidden(op, 'starting this putaway task');
        }
        if (!live) return _conflict(op, rec, 'STATE_CONFLICT');
        f['status'] = PutawayStatus.inProgress;
      case WmsCommand.cancel:
        if (!manager) return _forbidden(op, 'cancelling putaway tasks');
        if (!live) return _conflict(op, rec, 'STATE_CONFLICT');
        f['status'] = PutawayStatus.cancelled;
      case WmsCommand.complete:
        if (!_can(WmsPermission.adjustInventory) || !(manager || mine)) {
          return _forbidden(op, 'completing this putaway task');
        }
        if (!live) return _conflict(op, rec, 'STATE_CONFLICT');
        final qty = (op.payload['confirmedQuantity'] as num).toDouble();
        final taskQty = (f['quantity'] as num).toDouble();
        if (qty <= 0 || qty > taskQty + 0.000001) {
          return _rejected(op, 'VALIDATION_ERROR', 'invalid_putaway_quantity');
        }
        final warehouse = f['warehouseId'] as String;
        final variant = f['catalogVariantId'] as String;
        final lot = (op.payload['lotId'] ?? f['lotId']) as String?;
        final target = op.payload['targetLocationId'] as String;
        final performedAt =
            (op.payload['performedAt'] as String?) ??
            _clock.now().toUtc().toIso8601String();
        final error = _move(
          warehouse,
          f['sourceLocationId'] as String,
          target,
          variant,
          lot,
          null,
          qty,
          type: 'putaway',
          referenceId: op.entityId,
        );
        if (error != null) return _rejected(op, 'BUSINESS_RULE', error);
        f
          ..['status'] = PutawayStatus.done
          ..['targetLocationId'] = target
          ..['quantity'] = qty
          ..['resultMovementId'] = 'mov-$_movementCounter'
          ..['completedAt'] = performedAt;
        if (taskQty - qty > 0.000001) {
          upsert(WmsEntityTypes.putawayTask, '${op.entityId}-residual', {
            ...f,
            'status': PutawayStatus.open,
            'quantity': taskQty - qty,
            'targetLocationId': null,
            'createdAt': _clock.now().toUtc().toIso8601String(),
            'resultMovementId': null,
            'completedAt': null,
          });
        }
      default:
        return _rejected(op, 'UNSUPPORTED_OP', 'Unknown action');
    }
    _touch(rec);
    return _applied(op, rec);
  }

  // --------------------------------------------------------- receiving --

  OperationResult _receivingLine(PushOperation op) {
    if (op.opType != OpType.update ||
        op.payload['action'] != WmsCommand.receive) {
      return _rejected(op, 'UNSUPPORTED_OP', 'Only receive is supported');
    }
    final rec = _records[WmsEntityTypes.receivingLine]?[op.entityId];
    if (rec == null || rec.deletedAt != null) {
      return _conflict(op, null, 'VERSION_CONFLICT');
    }
    if (rec.version != op.baseVersion) {
      return _conflict(op, rec, 'VERSION_CONFLICT');
    }
    final f = rec.fields;
    final asn = _records[WmsEntityTypes.asn]?[f['asnId']];
    if (asn != null &&
        (asn.fields['status'] == AsnStatus.closed ||
            asn.fields['status'] == AsnStatus.received)) {
      return _conflict(op, rec, 'STATE_CONFLICT');
    }
    final target = (op.payload['targetReceivedQty'] as num?)?.toDouble();
    if (target == null) {
      return _rejected(op, 'VALIDATION_ERROR', 'target_received_qty_required');
    }
    final current = (f['receivedQty'] as num).toDouble();
    final apply = target - current;
    final qc = op.payload['qcStatus'] as String;
    if (apply > 0) {
      f
        ..['receivedQty'] = target
        ..['qcStatus'] = qc;
      if (op.payload['lotNumber'] != null) {
        f['lotNumber'] = op.payload['lotNumber'];
      }
      if (op.payload['serialNumbers'] != null) {
        f['serialNumbers'] = [
          ...((f['serialNumbers'] as List?) ?? const []),
          ...(op.payload['serialNumbers'] as List),
        ];
      }
      if (op.payload['rejectionReason'] != null) {
        f['rejectionReason'] = op.payload['rejectionReason'];
      }
      final staging =
          (op.payload['targetStagingLocationId'] ??
                  f['targetStagingLocationId'])
              as String?;
      if (qc == QcStatus.passed && staging != null) {
        final asnFields = asn?.fields ?? const {};
        final warehouse = (asnFields['warehouseId'] ?? '') as String;
        final variant = f['catalogVariantId'] as String;
        _add(warehouse, staging, variant, null, null, apply);
        _movement(
          warehouse: warehouse,
          to: staging,
          variant: variant,
          qty: apply,
          type: 'receipt',
          referenceId: op.entityId,
        );
        upsert(WmsEntityTypes.putawayTask, 'put-${op.opId}', {
          'warehouseId': warehouse,
          'sourceLocationId': staging,
          'targetLocationId': null,
          'catalogVariantId': variant,
          'lotId': null,
          'serialNumber': null,
          'quantity': apply,
          'status': PutawayStatus.open,
          'assignedTo': assignNewPutawayTo,
          'priority': 5,
          'createdAt': _clock.now().toUtc().toIso8601String(),
          'resultMovementId': null,
          'completedAt': null,
        });
      }
      if (asn != null && asn.fields['status'] != AsnStatus.received) {
        // Whole ASN received -> status `received`.
        final lines = (_records[WmsEntityTypes.receivingLine]?.values ?? [])
            .where((l) => l.fields['asnId'] == f['asnId']);
        if (lines.every(
          (l) =>
              (l.fields['receivedQty'] as num) >=
              (l.fields['expectedQty'] as num),
        )) {
          asn.fields['status'] = AsnStatus.received;
          _touch(asn);
        }
      }
    }
    _touch(rec);
    return _applied(op, rec);
  }

  OperationResult _asn(PushOperation op) {
    if (op.opType != OpType.update ||
        op.payload['action'] != WmsCommand.close) {
      return _rejected(op, 'UNSUPPORTED_OP', 'Only close is supported');
    }
    final rec = _records[WmsEntityTypes.asn]?[op.entityId];
    if (rec == null || rec.deletedAt != null) {
      return _conflict(op, null, 'VERSION_CONFLICT');
    }
    if (rec.version != op.baseVersion) {
      return _conflict(op, rec, 'VERSION_CONFLICT');
    }
    if (rec.fields['status'] == AsnStatus.closed) {
      return _conflict(op, rec, 'STATE_CONFLICT');
    }
    rec.fields['status'] = AsnStatus.closed;
    _touch(rec);
    return _applied(op, rec);
  }

  // --------------------------------------------------------- stock ops --

  OperationResult _stockOp(PushOperation op) {
    if (op.opType != OpType.create) {
      return _rejected(op, 'UNSUPPORTED_OP', 'Stock operations are immutable');
    }
    final existing = _records[WmsEntityTypes.stockOp]?[op.entityId];
    if (existing != null) return _conflict(op, existing, 'VERSION_CONFLICT');
    final p = op.payload;
    final warehouse = p['warehouseId'] as String;
    final variant = p['catalogVariantId'] as String;
    final lot = p['lotId'] as String?;
    final serial = p['serialNumber'] as String?;
    final movementsBefore = _records[WmsEntityTypes.movement]?.length ?? 0;
    double? variance;
    String? error;
    switch (p['kind']) {
      case StockOpKind.move:
        error = _move(
          warehouse,
          p['fromLocationId'] as String,
          p['toLocationId'] as String,
          variant,
          lot,
          serial,
          (p['quantity'] as num).toDouble(),
          type: 'transfer',
          referenceId: op.entityId,
        );
      case StockOpKind.adjust:
        final delta = (p['delta'] as num).toDouble();
        final location = p['locationId'] as String;
        if (onHand(warehouse, location, variant, lot, serial) + delta < 0) {
          error = 'insufficient_stock';
        } else {
          _add(warehouse, location, variant, lot, serial, delta);
          _movement(
            warehouse: warehouse,
            to: delta > 0 ? location : null,
            from: delta < 0 ? location : null,
            variant: variant,
            lot: lot,
            serial: serial,
            qty: delta.abs(),
            type: 'adjust',
            referenceId: op.entityId,
          );
        }
      case StockOpKind.cycleCount:
        final location = p['locationId'] as String;
        final counted = (p['countedQuantity'] as num).toDouble();
        variance = counted - onHand(warehouse, location, variant, lot, serial);
        if (p['autoAdjust'] != false && variance != 0) {
          _add(warehouse, location, variant, lot, serial, variance);
          _movement(
            warehouse: warehouse,
            to: variance > 0 ? location : null,
            from: variance < 0 ? location : null,
            variant: variant,
            lot: lot,
            serial: serial,
            qty: variance.abs(),
            type: 'cycle_count',
            referenceId: op.entityId,
          );
        }
      case StockOpKind.receive:
        final location = p['locationId'] as String;
        final qty = (p['quantity'] as num).toDouble();
        _add(warehouse, location, variant, lot, serial, qty);
        _movement(
          warehouse: warehouse,
          to: location,
          variant: variant,
          lot: lot,
          serial: serial,
          qty: qty,
          type: 'receipt',
          referenceId: op.entityId,
        );
      default:
        return _rejected(op, 'VALIDATION_ERROR', 'Unknown kind');
    }
    if (error != null) return _rejected(op, 'BUSINESS_RULE', error);
    final movementIds =
        (_records[WmsEntityTypes.movement]?.keys ?? const <String>[])
            .skip(movementsBefore)
            .toList();
    upsert(WmsEntityTypes.stockOp, op.entityId, {
      'kind': p['kind'],
      'movementIds': movementIds,
      'varianceQty': ?variance,
    });
    return _applied(op, _records[WmsEntityTypes.stockOp]![op.entityId]!);
  }

  String? _move(
    String warehouse,
    String from,
    String to,
    String variant,
    String? lot,
    String? serial,
    double qty, {
    required String type,
    required String referenceId,
    String referenceType = 'manual',
    String? performer,
  }) {
    if (onHand(warehouse, from, variant, lot, serial) < qty) {
      return 'insufficient_stock';
    }
    _add(warehouse, from, variant, lot, serial, -qty);
    _add(warehouse, to, variant, lot, serial, qty);
    _movement(
      warehouse: warehouse,
      from: from,
      to: to,
      variant: variant,
      lot: lot,
      serial: serial,
      qty: qty,
      type: type,
      referenceId: referenceId,
      referenceType: referenceType,
      performer: performer,
    );
    return null;
  }

  void _add(
    String warehouse,
    String location,
    String variant,
    String? lot,
    String? serial,
    double delta,
  ) => setStock(
    warehouse,
    location,
    variant,
    onHand(warehouse, location, variant, lot, serial) + delta,
    lot: lot,
    serial: serial,
  );

  int _movementCounter = 0;
  int _actSeq = 0;

  void _movement({
    required String warehouse,
    String? from,
    String? to,
    required String variant,
    String? lot,
    String? serial,
    required double qty,
    required String type,
    required String referenceId,
    String referenceType = 'manual',
    String? performer,
  }) {
    final id = 'mov-${++_movementCounter}';
    upsert(WmsEntityTypes.movement, id, {
      'warehouseId': warehouse,
      'locationFromId': from,
      'locationToId': to,
      'catalogVariantId': variant,
      'lotId': lot,
      'serialNumber': serial,
      'quantity': qty,
      'type': type,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'performedBy': performer ?? userId,
      'performedAt': _clock.now().toUtc().toIso8601String(),
      'receivedAt': _clock.now().toUtc().toIso8601String(),
      'reason': null,
      'reasonCode': null,
    });
  }
}

class _Rec {
  _Rec(this.id, this.fields, this.seq, this.updatedAt);

  final String id;
  final Map<String, dynamic> fields;
  int seq;
  DateTime updatedAt;
  DateTime? deletedAt;

  /// Users the task was assigned to before (they still get the updates).
  final formerAssignees = <String>{};

  String get version => 'v$seq';
}

class _StoredResult {
  _StoredResult(this.hash, this.result);
  final String hash;
  final OperationResult result;
}

/// Network behavior of [FakeWmsApi].
enum FakeWmsNetwork { online, offline }

/// [SyncApi] backed by a [FakeWmsServer], with an on/off switch.
class FakeWmsApi implements SyncApi {
  FakeWmsApi(
    this.server, {
    this.latency = Duration.zero,
    bool Function()? isReachable,
  }) : _isReachable = isReachable;

  final FakeWmsServer server;
  final Duration latency;
  final bool Function()? _isReachable;

  FakeWmsNetwork mode = FakeWmsNetwork.online;

  int pushCalls = 0;
  int pullCalls = 0;

  Future<void> _gate() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (mode == FakeWmsNetwork.offline || !(_isReachable?.call() ?? true)) {
      throw const SyncNetworkException('offline (fake)');
    }
  }

  @override
  Future<PushResponse> push(List<PushOperation> operations) async {
    await _gate();
    pushCalls++;
    return server.push(operations);
  }

  @override
  Future<PullPage> pull(
    String entityType, {
    String? cursor,
    int limit = 100,
  }) async {
    await _gate();
    pullCalls++;
    return server.pull(entityType, cursor: cursor, limit: limit);
  }
}
