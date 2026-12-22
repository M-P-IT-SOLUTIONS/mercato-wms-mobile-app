import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../db/database.dart';
import '../model/enums.dart';
import 'stock_overlay.dart';
import 'wms_entity_types.dart';
import 'wms_task_model.dart';

/// Names for ids: locations, SKUs, warehouses, lots. Loaded from the local
/// cache; offline-safe. Used by the UI to show codes instead of UUIDs and to
/// resolve scanned codes (location code, SKU/barcode, lot number) locally.
class WmsDirectory {
  WmsDirectory({
    this.warehouses = const {},
    this.locations = const {},
    this.skus = const {},
    this.lots = const {},
  });

  final Map<String, WmsWarehouseRow> warehouses;
  final Map<String, WmsLocationRow> locations;
  final Map<String, WmsSkuRow> skus;
  final Map<String, WmsLotRow> lots;

  String warehouseName(String? id) =>
      id == null ? '—' : (warehouses[id]?.name ?? _short(id));

  String locationCode(String? id) =>
      id == null ? '—' : (locations[id]?.code ?? _short(id));

  String skuCode(String? id) =>
      id == null ? '—' : (skus[id]?.sku ?? _short(id));

  String skuName(String? id) {
    final sku = id == null ? null : skus[id];
    if (sku == null) return id == null ? '—' : _short(id);
    return sku.name.isEmpty ? (sku.sku ?? _short(sku.id)) : sku.name;
  }

  String lotNumber(String? id) =>
      id == null ? '—' : (lots[id]?.lotNumber ?? _short(id));

  /// Location by (case-insensitive) code, optionally within one warehouse.
  WmsLocationRow? findLocationByCode(String code, {String? warehouseId}) {
    final c = code.trim().toLowerCase();
    if (c.isEmpty) return null;
    for (final l in locations.values) {
      if (l.code.toLowerCase() == c &&
          (warehouseId == null || l.warehouseId == warehouseId)) {
        return l;
      }
    }
    return null;
  }

  /// SKU by SKU code or barcode (case-insensitive).
  WmsSkuRow? findSku(String code) {
    final c = code.trim().toLowerCase();
    if (c.isEmpty) return null;
    for (final s in skus.values) {
      if ((s.sku ?? '').toLowerCase() == c ||
          (s.barcode ?? '').toLowerCase() == c) {
        return s;
      }
    }
    return null;
  }

  /// Lot by number for a variant.
  WmsLotRow? findLot(String variantId, String lotNumber) {
    final n = lotNumber.trim().toLowerCase();
    for (final l in lots.values) {
      if (l.catalogVariantId == variantId && l.lotNumber.toLowerCase() == n) {
        return l;
      }
    }
    return null;
  }

  static String _short(String id) => id.length <= 8 ? id : id.substring(0, 8);
}

/// One entry of the operator's common queue: a putaway task
/// (`wms.putaway_task`) or a universal task (`wms.task`).
class WorkItem {
  WorkItem.putaway(WmsPutawayTaskRow row)
    : id = row.id,
      isPutaway = true,
      taskType = TaskType.putaway,
      status = row.status,
      priority = row.priority,
      createdAt = row.createdAt,
      updatedAt = row.localUpdatedAt,
      syncStatus = row.syncStatus,
      putawayRow = row,
      taskRow = null;

  WorkItem.task(WmsTaskRow row)
    : id = row.id,
      isPutaway = false,
      taskType = row.taskType,
      status = row.status,
      priority = row.priority,
      createdAt = row.createdAt,
      updatedAt = row.localUpdatedAt,
      syncStatus = row.syncStatus,
      putawayRow = null,
      taskRow = row;

  final String id;
  final bool isPutaway;
  final String taskType;
  final String status;
  final int priority;
  final DateTime? createdAt;
  final DateTime updatedAt;
  final EntitySyncStatus syncStatus;
  final WmsPutawayTaskRow? putawayRow;
  final WmsTaskRow? taskRow;

  WorkSegment get segment => segmentOfStatus(status);

  /// The moment used to order equally urgent tasks (the oldest first).
  DateTime get orderTime => createdAt ?? updatedAt;
}

/// Ordering and filtering of the common task queue.
abstract final class WorkQueue {
  /// Most urgent first: `priority` ascending (a smaller number is more
  /// urgent), then creation time (the oldest first), then id (stable).
  static int compareUrgency(WorkItem a, WorkItem b) {
    final byPriority = a.priority.compareTo(b.priority);
    if (byPriority != 0) return byPriority;
    final byTime = a.orderTime.compareTo(b.orderTime);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  }

  /// The items of one [segment], sorted. History is shown the other way
  /// round (the latest change first).
  static List<WorkItem> build({
    required List<WorkItem> items,
    required WorkSegment segment,
  }) {
    final shown = items.where((i) => i.segment == segment).toList();
    if (segment == WorkSegment.history) {
      shown.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } else {
      shown.sort(compareUrgency);
    }
    return shown;
  }
}

/// Numbers for the dashboard (computed from the local cache).
class WmsDashboardStats {
  const WmsDashboardStats({
    this.lowStockSkus = 0,
    this.belowSafetySkus = 0,
    this.expiringLots = 0,
    this.expiredLots = 0,
    this.openPutaway = 0,
    this.inProgressPutaway = 0,
    this.myActiveTasks = 0,
    this.myAttentionTasks = 0,
    this.expectedAsns = 0,
    this.openReceivingLines = 0,
    this.movementsToday = 0,
    this.pendingOperations = 0,
  });

  final int lowStockSkus;
  final int belowSafetySkus;
  final int expiringLots;
  final int expiredLots;

  /// Putaway tasks of the signed-in user (open / in progress).
  final int openPutaway;
  final int inProgressPutaway;

  /// Active tasks (open / in progress) of the signed-in user: putaway and
  /// universal tasks together.
  final int myActiveTasks;

  /// Tasks of the signed-in user that wait for a supervisor (blocked or
  /// awaiting approval).
  final int myAttentionTasks;
  final int expectedAsns;
  final int openReceivingLines;
  final int movementsToday;
  final int pendingOperations;
}

/// Read side of the WMS client. All streams are driven by the local database.
class WmsQueries {
  WmsQueries(this._db, {Clock? clock}) : _clock = clock ?? const Clock();

  final OfflineDatabase _db;
  final Clock _clock;

  /// Re-runs [compute] whenever one of [tables] changes.
  Stream<T> _computed<T>(
    Set<TableInfo<Table, dynamic>> tables,
    Future<T> Function() compute,
  ) async* {
    yield await compute();
    await for (final _ in _db.tableUpdates(
      TableUpdateQuery.onAllTables(tables),
    )) {
      yield await compute();
    }
  }

  // ----------------------------------------------------------- lookups --

  Future<WmsDirectory> loadDirectory() async {
    final warehouses = await _db.select(_db.wmsWarehouses).get();
    final locations = await _db.select(_db.wmsLocations).get();
    final skus = await _db.select(_db.wmsSkus).get();
    final lots = await _db.select(_db.wmsLots).get();
    return WmsDirectory(
      warehouses: {for (final r in warehouses) r.id: r},
      locations: {for (final r in locations) r.id: r},
      skus: {for (final r in skus) r.id: r},
      lots: {for (final r in lots) r.id: r},
    );
  }

  Stream<WmsDirectory> watchDirectory() => _computed({
    _db.wmsWarehouses,
    _db.wmsLocations,
    _db.wmsSkus,
    _db.wmsLots,
  }, loadDirectory);

  // ------------------------------------------------------------- lists --

  Stream<List<WmsWarehouseRow>> watchWarehouses() => (_db.select(
    _db.wmsWarehouses,
  )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();

  Stream<List<WmsLocationRow>> watchLocations({String? warehouseId}) {
    final q = _db.select(_db.wmsLocations);
    if (warehouseId != null) q.where((t) => t.warehouseId.equals(warehouseId));
    q.orderBy([(t) => OrderingTerm.asc(t.code)]);
    return q.watch();
  }

  Stream<List<WmsZoneRow>> watchZones({String? warehouseId}) {
    final q = _db.select(_db.wmsZones);
    if (warehouseId != null) q.where((t) => t.warehouseId.equals(warehouseId));
    q.orderBy([
      (t) => OrderingTerm.asc(t.priority),
      (t) => OrderingTerm.asc(t.code),
    ]);
    return q.watch();
  }

  Stream<List<WmsLotRow>> watchLots() =>
      (_db.select(_db.wmsLots)..orderBy([
            (t) => OrderingTerm.asc(t.expiresAt),
            (t) => OrderingTerm.asc(t.lotNumber),
          ]))
          .watch();

  Stream<List<WmsReservationRow>> watchReservations({bool activeOnly = true}) {
    final q = _db.select(_db.wmsReservations);
    if (activeOnly) q.where((t) => t.status.equals('active'));
    q.orderBy([(t) => OrderingTerm.desc(t.serverUpdatedAt)]);
    return q.watch();
  }

  Stream<List<WmsMovementRow>> watchMovements({int limit = 300}) =>
      (_db.select(_db.wmsMovements)
            ..orderBy([(t) => OrderingTerm.desc(t.performedAt)])
            ..limit(limit))
          .watch();

  Stream<List<WmsAsnRow>> watchAsns() => (_db.select(
    _db.wmsAsns,
  )..orderBy([(t) => OrderingTerm.asc(t.expectedAt)])).watch();

  Stream<WmsAsnRow?> watchAsn(String id) => (_db.select(
    _db.wmsAsns,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<WmsReceivingLineRow>> watchReceivingLines({String? asnId}) {
    final q = _db.select(_db.wmsReceivingLines);
    if (asnId != null) q.where((t) => t.asnId.equals(asnId));
    return q.watch();
  }

  Stream<WmsReceivingLineRow?> watchReceivingLine(String id) => (_db.select(
    _db.wmsReceivingLines,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Putaway tasks, most urgent first: `priority` ascending, then creation
  /// time (the oldest first). [assignedTo] limits the list to one operator's
  /// tasks ("my tasks").
  Stream<List<WmsPutawayTaskRow>> watchPutawayTasks({
    Set<String>? statuses,
    String? assignedTo,
  }) {
    final q = _db.select(_db.wmsPutawayTasks);
    q.where((t) {
      Expression<bool> cond = const Constant(true);
      if (statuses != null) cond = cond & t.status.isIn(statuses);
      if (assignedTo != null) cond = cond & t.assignedTo.equals(assignedTo);
      return cond;
    });
    q.orderBy([
      (t) => OrderingTerm.asc(t.priority),
      (t) => OrderingTerm.asc(t.createdAt),
      (t) => OrderingTerm.asc(t.localUpdatedAt),
    ]);
    return q.watch();
  }

  Stream<WmsPutawayTaskRow?> watchPutawayTask(String id) => (_db.select(
    _db.wmsPutawayTasks,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<WmsTaskRow?> watchTask(String id) => (_db.select(
    _db.wmsTasks,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Every task assigned to [userId] (putaway + universal), unsorted.
  Future<List<WorkItem>> loadWorkItems(String userId) async {
    final putaway = await (_db.select(
      _db.wmsPutawayTasks,
    )..where((t) => t.assignedTo.equals(userId))).get();
    final tasks = await (_db.select(
      _db.wmsTasks,
    )..where((t) => t.assignedTo.equals(userId))).get();
    return [
      for (final p in putaway) WorkItem.putaway(p),
      for (final t in tasks) WorkItem.task(t),
    ];
  }

  /// The common queue ("Zadania") of one user for one list [segment]: only
  /// tasks assigned to that user, most urgent first.
  Stream<List<WorkItem>> watchWorkQueue({
    required String userId,
    required WorkSegment segment,
  }) => _computed({_db.wmsPutawayTasks, _db.wmsTasks}, () async {
    final items = await loadWorkItems(userId);
    return WorkQueue.build(items: items, segment: segment);
  });

  /// Number of tasks of [userId] per list segment (segment tab badges).
  Stream<Map<WorkSegment, int>> watchWorkCounts(String userId) =>
      _computed({_db.wmsPutawayTasks, _db.wmsTasks}, () async {
        final items = await loadWorkItems(userId);
        return {
          for (final s in WorkSegment.values)
            s: items.where((i) => i.segment == s).length,
        };
      });

  Stream<List<WmsSkuRow>> watchSkus() => (_db.select(
    _db.wmsSkus,
  )..orderBy([(t) => OrderingTerm.asc(t.sku)])).watch();

  // ------------------------------------------------------------- stock --

  /// Server balances with pending local operations layered on top.
  Future<List<StockLine>> loadStock({String? warehouseId}) async {
    final balances =
        await (_db.select(_db.wmsBalances)..where(
              (t) => warehouseId == null
                  ? const Constant(true)
                  : t.warehouseId.equals(warehouseId),
            ))
            .get();
    final ops = await _db.select(_db.wmsStockOps).get();
    final lines = StockOverlay.compute(balances, ops);
    return warehouseId == null
        ? lines
        : lines.where((l) => l.key.warehouseId == warehouseId).toList();
  }

  Stream<List<StockLine>> watchStock({String? warehouseId}) => _computed({
    _db.wmsBalances,
    _db.wmsStockOps,
  }, () => loadStock(warehouseId: warehouseId));

  /// Effective on-hand at one location for a variant/lot (0 when absent).
  Future<double> effectiveOnHand({
    required String warehouseId,
    required String locationId,
    required String variantId,
    String? lotId,
    String? serialNumber,
  }) async {
    final key = StockKey(
      warehouseId: warehouseId,
      locationId: locationId,
      variantId: variantId,
      lotId: lotId,
      serialNumber: serialNumber,
    );
    final lines = await loadStock(warehouseId: warehouseId);
    for (final l in lines) {
      if (l.key == key) return l.effectiveOnHand;
    }
    return 0;
  }

  // --------------------------------------------------------- dashboard --

  /// [userId]: the signed-in user; the task counters only count tasks
  /// assigned to them (`null` = no user, so no tasks).
  Stream<WmsDashboardStats> watchDashboard({
    String? userId,
    Duration expiryHorizon = const Duration(days: 30),
  }) => _computed({
    _db.wmsBalances,
    _db.wmsSkus,
    _db.wmsLots,
    _db.wmsPutawayTasks,
    _db.wmsTasks,
    _db.wmsAsns,
    _db.wmsReceivingLines,
    _db.wmsMovements,
    _db.wmsStockOps,
    _db.outboxOperations,
  }, () => loadDashboard(userId: userId, expiryHorizon: expiryHorizon));

  Future<WmsDashboardStats> loadDashboard({
    String? userId,
    Duration expiryHorizon = const Duration(days: 30),
  }) async {
    final now = _clock.now();
    final skus = await _db.select(_db.wmsSkus).get();
    final stock = await loadStock();
    final availableBySku = <String, double>{};
    for (final line in stock) {
      availableBySku.update(
        line.key.variantId,
        (v) => v + line.effectiveAvailable,
        ifAbsent: () => line.effectiveAvailable,
      );
    }
    var low = 0;
    var belowSafety = 0;
    for (final sku in skus) {
      final available = availableBySku[sku.id] ?? 0;
      if (sku.reorderPoint > 0 && available <= sku.reorderPoint) low++;
      if (sku.safetyStock > 0 && available < sku.safetyStock) belowSafety++;
    }

    final lots = await _db.select(_db.wmsLots).get();
    final horizon = now.add(expiryHorizon);
    var expiring = 0;
    var expired = 0;
    for (final lot in lots) {
      final e = lot.expiresAt;
      if (e == null) continue;
      if (e.isBefore(now)) {
        expired++;
      } else if (e.isBefore(horizon)) {
        expiring++;
      }
    }

    // Task counters are the signed-in user's own (a colleague's tasks are
    // not theirs to do).
    final work = userId == null
        ? const <WorkItem>[]
        : await loadWorkItems(userId);
    final tasks = [
      for (final w in work)
        if (w.isPutaway) w.putawayRow!,
    ];
    final asns = await _db.select(_db.wmsAsns).get();
    final lines = await _db.select(_db.wmsReceivingLines).get();
    final openAsnIds = {
      for (final a in asns)
        if (a.status == AsnStatus.draft || a.status == AsnStatus.inTransit)
          a.id,
    };
    final startOfDay = DateTime(now.year, now.month, now.day);
    final movementsToday =
        await (_db.selectOnly(_db.wmsMovements)
              ..addColumns([_db.wmsMovements.id.count()])
              ..where(
                _db.wmsMovements.performedAt.isBiggerOrEqualValue(startOfDay),
              ))
            .map((r) => r.read(_db.wmsMovements.id.count()) ?? 0)
            .getSingle();

    final waiting =
        await (_db.selectOnly(_db.outboxOperations)
              ..addColumns([_db.outboxOperations.seq.count()])
              ..where(
                _db.outboxOperations.status.isIn([
                  OutboxStatus.pending.name,
                  OutboxStatus.inFlight.name,
                ]),
              ))
            .map((r) => r.read(_db.outboxOperations.seq.count()) ?? 0)
            .getSingle();

    return WmsDashboardStats(
      lowStockSkus: low,
      belowSafetySkus: belowSafety,
      expiringLots: expiring,
      expiredLots: expired,
      openPutaway: tasks.where((t) => t.status == PutawayStatus.open).length,
      inProgressPutaway: tasks
          .where((t) => t.status == PutawayStatus.inProgress)
          .length,
      myActiveTasks: work.where((w) => w.segment == WorkSegment.active).length,
      myAttentionTasks: work
          .where((w) => w.segment == WorkSegment.attention)
          .length,
      expectedAsns: openAsnIds.length,
      openReceivingLines: lines
          .where(
            (l) =>
                openAsnIds.contains(l.asnId) && l.receivedQty < l.expectedQty,
          )
          .length,
      movementsToday: movementsToday,
      pendingOperations: waiting,
    );
  }
}
