import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../api/contract.dart';
import '../db/database.dart';
import '../model/enums.dart';
import '../sync/entity_handler.dart';
import 'wms_entity_types.dart';
import 'wms_task_model.dart';

// Wire field readers (JSON numbers may arrive as int, double or string).
double _d(Object? v, [double fallback = 0]) => v is num
    ? v.toDouble()
    : (v is String ? double.tryParse(v) ?? fallback : fallback);
double? _dn(Object? v) => v == null ? null : _d(v);
bool _b(Object? v, [bool fallback = false]) => v is bool ? v : fallback;
String? _s(Object? v) => v is String ? v : null;
String _sr(Object? v, [String fallback = '']) => v is String ? v : fallback;
DateTime? _dt(Object? v) => v is String ? DateTime.tryParse(v) : null;
int _i(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

/// A JSON object field: an object, or text holding one (JSON as text).
Map<String, dynamic>? _json(Object? v) {
  if (v is Map) return v.cast<String, dynamic>();
  if (v is String && v.isNotEmpty) {
    try {
      final decoded = jsonDecode(v);
      if (decoded is Map) return decoded.cast<String, dynamic>();
    } on FormatException {
      return null;
    }
  }
  return null;
}

/// Base of the pull-only caches: no local changes, no outbox.
abstract class _PullOnlyHandler implements SyncEntityHandler {
  @override
  bool get pushable => false;

  @override
  bool get commandStyle => false;

  @override
  Future<void> updateMeta(
    String id, {
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? status,
  }) async {}

  @override
  Future<Map<String, dynamic>?> localSnapshot(String id) async => null;
}

class WmsWarehousesHandler extends _PullOnlyHandler {
  WmsWarehousesHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.warehouse;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsWarehouses)
        .insertOnConflictUpdate(
          WmsWarehousesCompanion.insert(
            id: r.id,
            code: _sr(f['code']),
            name: _sr(f['name']),
            isActive: Value(_b(f['isActive'], true)),
            isPrimary: Value(_b(f['isPrimary'])),
            addressLine1: Value(_s(f['addressLine1'])),
            city: Value(_s(f['city'])),
            postalCode: Value(_s(f['postalCode'])),
            country: Value(_s(f['country'])),
            timezone: Value(_s(f['timezone'])),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsWarehouses)..where((t) => t.id.equals(id))).go();
}

class WmsZonesHandler extends _PullOnlyHandler {
  WmsZonesHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.zone;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsZones)
        .insertOnConflictUpdate(
          WmsZonesCompanion.insert(
            id: r.id,
            warehouseId: _sr(f['warehouseId']),
            code: _sr(f['code']),
            name: _sr(f['name']),
            priority: Value(_i(f['priority'])),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsZones)..where((t) => t.id.equals(id))).go();
}

class WmsLocationsHandler extends _PullOnlyHandler {
  WmsLocationsHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.location;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsLocations)
        .insertOnConflictUpdate(
          WmsLocationsCompanion.insert(
            id: r.id,
            warehouseId: _sr(f['warehouseId']),
            code: _sr(f['code']),
            type: _sr(f['type'], 'bin'),
            parentId: Value(_s(f['parentId'])),
            isActive: Value(_b(f['isActive'], true)),
            capacityUnits: Value(_dn(f['capacityUnits'])),
            capacityWeight: Value(_dn(f['capacityWeight'])),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsLocations)..where((t) => t.id.equals(id))).go();
}

class WmsSkusHandler extends _PullOnlyHandler {
  WmsSkusHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.sku;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsSkus)
        .insertOnConflictUpdate(
          WmsSkusCompanion.insert(
            id: r.id,
            productId: Value(_s(f['productId'])),
            sku: Value(_s(f['sku'])),
            name: Value(_sr(f['name'])),
            barcode: Value(_s(f['barcode'])),
            isActive: Value(_b(f['isActive'], true)),
            defaultUom: Value(_s(f['defaultUom'])),
            trackLot: Value(_b(f['trackLot'])),
            trackSerial: Value(_b(f['trackSerial'])),
            trackExpiration: Value(_b(f['trackExpiration'])),
            defaultStrategy: Value(_s(f['defaultStrategy'])),
            reorderPoint: Value(_d(f['reorderPoint'])),
            safetyStock: Value(_d(f['safetyStock'])),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsSkus)..where((t) => t.id.equals(id))).go();
}

class WmsLotsHandler extends _PullOnlyHandler {
  WmsLotsHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.lot;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsLots)
        .insertOnConflictUpdate(
          WmsLotsCompanion.insert(
            id: r.id,
            catalogVariantId: _sr(f['catalogVariantId']),
            sku: Value(_s(f['sku'])),
            lotNumber: _sr(f['lotNumber']),
            batchNumber: Value(_s(f['batchNumber'])),
            manufacturedAt: Value(_dt(f['manufacturedAt'])),
            bestBeforeAt: Value(_dt(f['bestBeforeAt'])),
            expiresAt: Value(_dt(f['expiresAt'])),
            status: Value(_sr(f['status'], 'available')),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsLots)..where((t) => t.id.equals(id))).go();
}

class WmsBalancesHandler extends _PullOnlyHandler {
  WmsBalancesHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.balance;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    final onHand = _d(f['quantityOnHand']);
    final reserved = _d(f['quantityReserved']);
    final allocated = _d(f['quantityAllocated']);
    await _db
        .into(_db.wmsBalances)
        .insertOnConflictUpdate(
          WmsBalancesCompanion.insert(
            id: r.id,
            warehouseId: _sr(f['warehouseId']),
            locationId: _sr(f['locationId']),
            catalogVariantId: _sr(f['catalogVariantId']),
            lotId: Value(_s(f['lotId'])),
            serialNumber: Value(_s(f['serialNumber'])),
            quantityOnHand: Value(onHand),
            quantityReserved: Value(reserved),
            quantityAllocated: Value(allocated),
            quantityAvailable: Value(
              f['quantityAvailable'] == null
                  ? onHand - reserved - allocated
                  : _d(f['quantityAvailable']),
            ),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsBalances)..where((t) => t.id.equals(id))).go();
}

class WmsReservationsHandler extends _PullOnlyHandler {
  WmsReservationsHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.reservation;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsReservations)
        .insertOnConflictUpdate(
          WmsReservationsCompanion.insert(
            id: r.id,
            warehouseId: _sr(f['warehouseId']),
            catalogVariantId: _sr(f['catalogVariantId']),
            lotId: Value(_s(f['lotId'])),
            serialNumber: Value(_s(f['serialNumber'])),
            quantity: _d(f['quantity']),
            sourceType: _sr(f['sourceType'], 'manual'),
            sourceId: _sr(f['sourceId']),
            expiresAt: Value(_dt(f['expiresAt'])),
            status: Value(_sr(f['status'], 'active')),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsReservations)..where((t) => t.id.equals(id))).go();
}

class WmsMovementsHandler extends _PullOnlyHandler {
  WmsMovementsHandler(this._db);
  final OfflineDatabase _db;

  @override
  String get entityType => WmsEntityTypes.movement;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsMovements)
        .insertOnConflictUpdate(
          WmsMovementsCompanion.insert(
            id: r.id,
            warehouseId: _sr(f['warehouseId']),
            locationFromId: Value(_s(f['locationFromId'])),
            locationToId: Value(_s(f['locationToId'])),
            catalogVariantId: _sr(f['catalogVariantId']),
            lotId: Value(_s(f['lotId'])),
            serialNumber: Value(_s(f['serialNumber'])),
            quantity: _d(f['quantity']),
            type: _sr(f['type'], 'adjust'),
            referenceType: Value(_sr(f['referenceType'], 'manual')),
            referenceId: Value(_s(f['referenceId'])),
            performedBy: Value(_s(f['performedBy'])),
            performedAt:
                _dt(f['performedAt']) ?? r.updatedAt ?? DateTime.now().toUtc(),
            receivedAt: Value(_dt(f['receivedAt'])),
            reason: Value(_s(f['reason'])),
            reasonCode: Value(_s(f['reasonCode'])),
            serverVersion: Value(r.version),
            serverUpdatedAt: Value(r.updatedAt),
          ),
        );
  }

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsMovements)..where((t) => t.id.equals(id))).go();
}

// ------------------------------------------------- entities with changes --

/// ASN: pull + local `close` command.
class WmsAsnsHandler implements SyncEntityHandler {
  WmsAsnsHandler(this._db, {Clock? clock}) : _clock = clock ?? const Clock();
  final OfflineDatabase _db;
  final Clock _clock;

  @override
  String get entityType => WmsEntityTypes.asn;

  @override
  bool get pushable => true;

  @override
  bool get commandStyle => true;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsAsns)
        .insertOnConflictUpdate(
          WmsAsnsCompanion.insert(
            id: r.id,
            warehouseId: _sr(f['warehouseId']),
            vendorId: Value(_s(f['vendorId'])),
            status: _sr(f['status'], AsnStatus.draft),
            expectedAt: Value(_dt(f['expectedAt'])),
            referenceNumber: Value(_s(f['referenceNumber'])),
            notes: Value(_s(f['notes'])),
            serverVersion: Value(r.version),
            syncStatus: EntitySyncStatus.synced,
            isDeleted: const Value(false),
            serverUpdatedAt: Value(r.updatedAt),
            localUpdatedAt: r.updatedAt ?? _clock.now(),
          ),
        );
  }

  @override
  Future<void> updateMeta(
    String id, {
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? status,
  }) => (_db.update(_db.wmsAsns)..where((t) => t.id.equals(id))).write(
    WmsAsnsCompanion(
      serverVersion: serverVersion,
      syncStatus: status == null ? const Value.absent() : Value(status),
    ),
  );

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsAsns)..where((t) => t.id.equals(id))).go();

  @override
  Future<Map<String, dynamic>?> localSnapshot(String id) async {
    final row = await (_db.select(
      _db.wmsAsns,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : {'status': row.status};
  }
}

/// Receiving line: pull + local `receive` command.
class WmsReceivingLinesHandler implements SyncEntityHandler {
  WmsReceivingLinesHandler(this._db, {Clock? clock})
    : _clock = clock ?? const Clock();
  final OfflineDatabase _db;
  final Clock _clock;

  @override
  String get entityType => WmsEntityTypes.receivingLine;

  @override
  bool get pushable => true;

  @override
  bool get commandStyle => true;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    final serials = f['serialNumbers'];
    await _db
        .into(_db.wmsReceivingLines)
        .insertOnConflictUpdate(
          WmsReceivingLinesCompanion.insert(
            id: r.id,
            asnId: _sr(f['asnId']),
            catalogVariantId: _sr(f['catalogVariantId']),
            expectedQty: _d(f['expectedQty']),
            receivedQty: Value(_d(f['receivedQty'])),
            lotNumber: Value(_s(f['lotNumber'])),
            serialNumbers: Value(
              serials is List ? serials.map((e) => '$e').toList() : null,
            ),
            qcStatus: Value(_sr(f['qcStatus'], QcStatus.pending)),
            targetStagingLocationId: Value(_s(f['targetStagingLocationId'])),
            rejectionReason: Value(_s(f['rejectionReason'])),
            serverVersion: Value(r.version),
            syncStatus: EntitySyncStatus.synced,
            isDeleted: const Value(false),
            serverUpdatedAt: Value(r.updatedAt),
            localUpdatedAt: r.updatedAt ?? _clock.now(),
          ),
        );
  }

  @override
  Future<void> updateMeta(
    String id, {
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? status,
  }) =>
      (_db.update(_db.wmsReceivingLines)..where((t) => t.id.equals(id))).write(
        WmsReceivingLinesCompanion(
          serverVersion: serverVersion,
          syncStatus: status == null ? const Value.absent() : Value(status),
        ),
      );

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsReceivingLines)..where((t) => t.id.equals(id))).go();

  @override
  Future<Map<String, dynamic>?> localSnapshot(String id) async {
    final row = await (_db.select(
      _db.wmsReceivingLines,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : {'receivedQty': row.receivedQty, 'qcStatus': row.qcStatus};
  }
}

/// Putaway task: pull + local `assign`/`start`/`complete`/`cancel` commands.
class WmsPutawayTasksHandler implements SyncEntityHandler {
  WmsPutawayTasksHandler(this._db, {Clock? clock})
    : _clock = clock ?? const Clock();
  final OfflineDatabase _db;
  final Clock _clock;

  @override
  String get entityType => WmsEntityTypes.putawayTask;

  @override
  bool get pushable => true;

  @override
  bool get commandStyle => true;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    await _db
        .into(_db.wmsPutawayTasks)
        .insertOnConflictUpdate(
          WmsPutawayTasksCompanion.insert(
            id: r.id,
            warehouseId: _sr(f['warehouseId']),
            sourceLocationId: _sr(f['sourceLocationId']),
            targetLocationId: Value(_s(f['targetLocationId'])),
            catalogVariantId: _sr(f['catalogVariantId']),
            lotId: Value(_s(f['lotId'])),
            serialNumber: Value(_s(f['serialNumber'])),
            quantity: _d(f['quantity']),
            status: Value(_sr(f['status'], PutawayStatus.open)),
            assignedTo: Value(_s(f['assignedTo'])),
            priority: Value(_i(f['priority'], 5)),
            createdAt: Value(_dt(f['createdAt'])),
            resultMovementId: Value(_s(f['resultMovementId'])),
            completedAt: Value(_dt(f['completedAt'])),
            serverVersion: Value(r.version),
            syncStatus: EntitySyncStatus.synced,
            isDeleted: const Value(false),
            serverUpdatedAt: Value(r.updatedAt),
            localUpdatedAt: r.updatedAt ?? _clock.now(),
          ),
        );
  }

  @override
  Future<void> updateMeta(
    String id, {
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? status,
  }) => (_db.update(_db.wmsPutawayTasks)..where((t) => t.id.equals(id))).write(
    WmsPutawayTasksCompanion(
      serverVersion: serverVersion,
      syncStatus: status == null ? const Value.absent() : Value(status),
    ),
  );

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsPutawayTasks)..where((t) => t.id.equals(id))).go();

  @override
  Future<Map<String, dynamic>?> localSnapshot(String id) async {
    final row = await (_db.select(
      _db.wmsPutawayTasks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : {
            'status': row.status,
            'targetLocationId': row.targetLocationId,
            'quantity': row.quantity,
          };
  }
}

/// Universal task (`wms.task`): pull + local `start` / `complete` /
/// `report_exception` commands. JSON fields are stored as text; the draft of
/// an unfinished run is local only and survives a pull.
class WmsTasksHandler implements SyncEntityHandler {
  WmsTasksHandler(this._db, {Clock? clock}) : _clock = clock ?? const Clock();
  final OfflineDatabase _db;
  final Clock _clock;

  @override
  String get entityType => WmsEntityTypes.task;

  @override
  bool get pushable => true;

  @override
  bool get commandStyle => true;

  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    final status = _sr(f['status'], TaskStatus.open);
    await _db
        .into(_db.wmsTasks)
        .insertOnConflictUpdate(
          WmsTasksCompanion.insert(
            id: r.id,
            taskType: _sr(f['taskType']),
            status: Value(status),
            priority: Value(_i(f['priority'], 5)),
            reference: Value(_sr(f['reference'])),
            warehouseId: Value(_s(f['warehouseId'])),
            assignedTo: Value(_s(f['assignedTo'])),
            sourceType: Value(_s(f['sourceType'])),
            sourceId: Value(_s(f['sourceId'])),
            sourceRef: Value(_s(f['sourceRef'])),
            parentTaskId: Value(_s(f['parentTaskId'])),
            payload: _json(f['payload']) ?? const {},
            result: Value(_json(f['result'])),
            exception: Value(_json(f['exception'])),
            approval: Value(_json(f['approval'])),
            createdAt: Value(_dt(f['createdAt'])),
            startedAt: Value(_dt(f['startedAt'])),
            completedAt: Value(_dt(f['completedAt'])),
            // The draft only makes sense while the work can go on (a blocked
            // task may be reopened by the supervisor).
            localDraft:
                status == TaskStatus.inProgress ||
                    status == TaskStatus.open ||
                    status == TaskStatus.blocked
                ? const Value.absent()
                : const Value(null),
            serverVersion: Value(r.version),
            syncStatus: EntitySyncStatus.synced,
            isDeleted: const Value(false),
            serverUpdatedAt: Value(r.updatedAt),
            localUpdatedAt: r.updatedAt ?? _clock.now(),
          ),
        );
  }

  @override
  Future<void> updateMeta(
    String id, {
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? status,
  }) => (_db.update(_db.wmsTasks)..where((t) => t.id.equals(id))).write(
    WmsTasksCompanion(
      serverVersion: serverVersion,
      syncStatus: status == null ? const Value.absent() : Value(status),
    ),
  );

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsTasks)..where((t) => t.id.equals(id))).go();

  @override
  Future<Map<String, dynamic>?> localSnapshot(String id) async {
    final row = await (_db.select(
      _db.wmsTasks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : {
            'status': row.status,
            'assignedTo': row.assignedTo,
            'priority': row.priority,
          };
  }
}

/// Stock operation: created on the device, confirmed by the server.
class WmsStockOpsHandler implements SyncEntityHandler {
  WmsStockOpsHandler(this._db, {Clock? clock})
    : _clock = clock ?? const Clock();
  final OfflineDatabase _db;
  final Clock _clock;

  @override
  String get entityType => WmsEntityTypes.stockOp;

  @override
  bool get pushable => true;

  @override
  bool get commandStyle => true;

  /// Stores the server confirmation. The payload stays as created locally
  /// (the server record only carries `kind` and the result).
  @override
  Future<void> applyRemote(RemoteRecord r) async {
    if (r.isDeleted) return removeLocal(r.id);
    final f = r.fields;
    final result = <String, dynamic>{
      'movementIds': f['movementIds'] ?? const [],
      if (f['varianceQty'] != null) 'varianceQty': f['varianceQty'],
    };
    final existing = await (_db.select(
      _db.wmsStockOps,
    )..where((t) => t.id.equals(r.id))).getSingleOrNull();
    if (existing == null) {
      // Operation made on another device (never expected today): keep a stub.
      await _db
          .into(_db.wmsStockOps)
          .insert(
            WmsStockOpsCompanion.insert(
              id: r.id,
              kind: _sr(f['kind']),
              payload: const {},
              result: Value(result),
              serverVersion: Value(r.version),
              syncStatus: EntitySyncStatus.synced,
              serverUpdatedAt: Value(r.updatedAt),
              localUpdatedAt: r.updatedAt ?? _clock.now(),
            ),
          );
      return;
    }
    await (_db.update(_db.wmsStockOps)..where((t) => t.id.equals(r.id))).write(
      WmsStockOpsCompanion(
        result: Value(result),
        serverVersion: Value(r.version),
        syncStatus: const Value(EntitySyncStatus.synced),
        serverUpdatedAt: Value(r.updatedAt),
      ),
    );
  }

  @override
  Future<void> updateMeta(
    String id, {
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? status,
  }) => (_db.update(_db.wmsStockOps)..where((t) => t.id.equals(id))).write(
    WmsStockOpsCompanion(
      serverVersion: serverVersion,
      syncStatus: status == null ? const Value.absent() : Value(status),
    ),
  );

  @override
  Future<void> removeLocal(String id) =>
      (_db.delete(_db.wmsStockOps)..where((t) => t.id.equals(id))).go();

  @override
  Future<Map<String, dynamic>?> localSnapshot(String id) async {
    final row = await (_db.select(
      _db.wmsStockOps,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : {'kind': row.kind, ...row.payload};
  }
}

/// All WMS handlers in pull order (parents before children).
List<SyncEntityHandler> wmsHandlers(OfflineDatabase db, {Clock? clock}) => [
  WmsWarehousesHandler(db),
  WmsZonesHandler(db),
  WmsLocationsHandler(db),
  WmsSkusHandler(db),
  WmsLotsHandler(db),
  WmsBalancesHandler(db),
  WmsReservationsHandler(db),
  WmsAsnsHandler(db, clock: clock),
  WmsReceivingLinesHandler(db, clock: clock),
  WmsPutawayTasksHandler(db, clock: clock),
  WmsTasksHandler(db, clock: clock),
  WmsMovementsHandler(db),
  WmsStockOpsHandler(db, clock: clock),
];
