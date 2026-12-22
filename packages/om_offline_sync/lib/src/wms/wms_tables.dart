import 'package:drift/drift.dart';

import '../db/converters.dart';
import '../db/tables.dart';

// Local tables of the WMS mobile client. Wire names: docs/wms-sync-contract.md.
//
// * Pull-only caches (no sync metadata): warehouses, zones, locations, SKUs,
//   lots, balances, reservations, movements.
// * Entities with local changes (`SyncMetadataColumns`): ASNs, receiving
//   lines, putaway tasks, stock operations.

/// `wms.warehouse` (read-only cache).
@DataClassName('WmsWarehouseRow')
class WmsWarehouses extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  TextColumn get addressLine1 => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get postalCode => text().nullable()();
  TextColumn get country => text().nullable()();
  TextColumn get timezone => text().nullable()();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.zone` (read-only cache).
@DataClassName('WmsZoneRow')
@TableIndex(name: 'idx_wms_zones_warehouse', columns: {#warehouseId})
class WmsZones extends Table {
  TextColumn get id => text()();
  TextColumn get warehouseId => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.location` (read-only cache).
@DataClassName('WmsLocationRow')
@TableIndex(name: 'idx_wms_locations_warehouse', columns: {#warehouseId})
@TableIndex(name: 'idx_wms_locations_code', columns: {#code})
class WmsLocations extends Table {
  TextColumn get id => text()();
  TextColumn get warehouseId => text()();
  TextColumn get code => text()();

  /// `zone` `aisle` `rack` `bin` `slot` `dock` `staging`.
  TextColumn get type => text()();
  TextColumn get parentId => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  RealColumn get capacityUnits => real().nullable()();
  RealColumn get capacityWeight => real().nullable()();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.sku` (read-only cache): a catalog variant joined with its inventory
/// profile. `id` is the catalog variant id.
@DataClassName('WmsSkuRow')
@TableIndex(name: 'idx_wms_skus_sku', columns: {#sku})
@TableIndex(name: 'idx_wms_skus_barcode', columns: {#barcode})
class WmsSkus extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().nullable()();
  TextColumn get sku => text().nullable()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get barcode => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get defaultUom => text().nullable()();
  BoolColumn get trackLot => boolean().withDefault(const Constant(false))();
  BoolColumn get trackSerial => boolean().withDefault(const Constant(false))();
  BoolColumn get trackExpiration =>
      boolean().withDefault(const Constant(false))();
  TextColumn get defaultStrategy => text().nullable()();
  RealColumn get reorderPoint => real().withDefault(const Constant(0))();
  RealColumn get safetyStock => real().withDefault(const Constant(0))();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.lot` (read-only cache).
@DataClassName('WmsLotRow')
@TableIndex(name: 'idx_wms_lots_variant', columns: {#catalogVariantId})
@TableIndex(name: 'idx_wms_lots_number', columns: {#lotNumber})
class WmsLots extends Table {
  TextColumn get id => text()();
  TextColumn get catalogVariantId => text()();
  TextColumn get sku => text().nullable()();
  TextColumn get lotNumber => text()();
  TextColumn get batchNumber => text().nullable()();
  DateTimeColumn get manufacturedAt => dateTime().nullable()();
  DateTimeColumn get bestBeforeAt => dateTime().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();

  /// `available` `hold` `quarantine` `expired`.
  TextColumn get status => text().withDefault(const Constant('available'))();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.balance` (read-only cache) — server stock per location/variant/lot.
/// Pending local operations are layered on top by `StockOverlay`.
@DataClassName('WmsBalanceRow')
@TableIndex(name: 'idx_wms_balances_location', columns: {#locationId})
@TableIndex(name: 'idx_wms_balances_variant', columns: {#catalogVariantId})
class WmsBalances extends Table {
  TextColumn get id => text()();
  TextColumn get warehouseId => text()();
  TextColumn get locationId => text()();
  TextColumn get catalogVariantId => text()();
  TextColumn get lotId => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  RealColumn get quantityOnHand => real().withDefault(const Constant(0))();
  RealColumn get quantityReserved => real().withDefault(const Constant(0))();
  RealColumn get quantityAllocated => real().withDefault(const Constant(0))();
  RealColumn get quantityAvailable => real().withDefault(const Constant(0))();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.reservation` (read-only cache).
@DataClassName('WmsReservationRow')
@TableIndex(name: 'idx_wms_reservations_variant', columns: {#catalogVariantId})
class WmsReservations extends Table {
  TextColumn get id => text()();
  TextColumn get warehouseId => text()();
  TextColumn get catalogVariantId => text()();
  TextColumn get lotId => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  RealColumn get quantity => real()();

  /// `order` `transfer` `manual`.
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  DateTimeColumn get expiresAt => dateTime().nullable()();

  /// `active` `released` `fulfilled`.
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.movement` (read-only cache) — stock movement ledger.
@DataClassName('WmsMovementRow')
@TableIndex(name: 'idx_wms_movements_performed', columns: {#performedAt})
@TableIndex(name: 'idx_wms_movements_variant', columns: {#catalogVariantId})
class WmsMovements extends Table {
  TextColumn get id => text()();
  TextColumn get warehouseId => text()();
  TextColumn get locationFromId => text().nullable()();
  TextColumn get locationToId => text().nullable()();
  TextColumn get catalogVariantId => text()();
  TextColumn get lotId => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  RealColumn get quantity => real()();

  /// `receipt` `putaway` `pick` `pack` `ship` `adjust` `transfer`
  /// `cycle_count` `return_receive`.
  TextColumn get type => text()();
  TextColumn get referenceType =>
      text().withDefault(const Constant('manual'))();
  TextColumn get referenceId => text().nullable()();
  TextColumn get performedBy => text().nullable()();
  DateTimeColumn get performedAt => dateTime()();
  DateTimeColumn get receivedAt => dateTime().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get reasonCode => text().nullable()();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.asn` — advance shipping notice. Pull + local `close`.
@DataClassName('WmsAsnRow')
@TableIndex(name: 'idx_wms_asns_status', columns: {#status})
class WmsAsns extends Table with SyncMetadataColumns {
  TextColumn get warehouseId => text()();
  TextColumn get vendorId => text().nullable()();

  /// `draft` `in_transit` `received` `closed` (server-defined).
  TextColumn get status => text()();
  DateTimeColumn get expectedAt => dateTime().nullable()();
  TextColumn get referenceNumber => text().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.receiving_line` — ASN line. Pull + local `receive`.
@DataClassName('WmsReceivingLineRow')
@TableIndex(name: 'idx_wms_receiving_lines_asn', columns: {#asnId})
class WmsReceivingLines extends Table with SyncMetadataColumns {
  TextColumn get asnId => text()();
  TextColumn get catalogVariantId => text()();
  RealColumn get expectedQty => real()();
  RealColumn get receivedQty => real().withDefault(const Constant(0))();
  TextColumn get lotNumber => text().nullable()();
  TextColumn get serialNumbers =>
      text().map(const JsonStringListConverter()).nullable()();

  /// `pending` `passed` `failed`.
  TextColumn get qcStatus => text().withDefault(const Constant('pending'))();
  TextColumn get targetStagingLocationId => text().nullable()();
  TextColumn get rejectionReason => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.putaway_task` — pull + local `assign`/`start`/`complete`/`cancel`.
@DataClassName('WmsPutawayTaskRow')
@TableIndex(name: 'idx_wms_putaway_status', columns: {#status})
class WmsPutawayTasks extends Table with SyncMetadataColumns {
  TextColumn get warehouseId => text()();
  TextColumn get sourceLocationId => text()();
  TextColumn get targetLocationId => text().nullable()();
  TextColumn get catalogVariantId => text()();
  TextColumn get lotId => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  RealColumn get quantity => real()();

  /// `open` `in_progress` `done` `cancelled`.
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get assignedTo => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(5))();

  /// Server creation time (tie-breaker of the work list); added in schema v4.
  DateTimeColumn get createdAt => dateTime().nullable()();

  /// Movement booked by `complete` (the result of a `done` task), if any.
  TextColumn get resultMovementId => text().nullable()();

  /// When the task was completed (movement time on the server).
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.task` — universal warehouse task (receiving, quality, picking,
/// packing, dispatch, transfer). Pull + local `start` / `complete` /
/// `report_exception`; contract `docs/wms-tasks-contract.md`. JSON fields are
/// stored as text. Added in schema v5.
@DataClassName('WmsTaskRow')
@TableIndex(name: 'idx_wms_task_status', columns: {#status})
@TableIndex(name: 'idx_wms_task_assigned', columns: {#assignedTo})
class WmsTasks extends Table with SyncMetadataColumns {
  @override
  String get tableName => 'wms_task';

  /// `receiving` `quality` `picking` `packing` `dispatch` `transfer`.
  TextColumn get taskType => text()();

  /// `open` `in_progress` `blocked` `awaiting_approval` `done` `cancelled`.
  TextColumn get status => text().withDefault(const Constant('open'))();

  /// Smaller = more urgent.
  IntColumn get priority => integer().withDefault(const Constant(5))();
  TextColumn get reference => text().withDefault(const Constant(''))();
  TextColumn get warehouseId => text().nullable()();
  TextColumn get assignedTo => text().nullable()();
  TextColumn get sourceType => text().nullable()();
  TextColumn get sourceId => text().nullable()();
  TextColumn get sourceRef => text().nullable()();
  TextColumn get parentTaskId => text().nullable()();

  /// The plan (shape depends on `taskType`).
  TextColumn get payload => text().map(const JsonMapConverter())();

  /// What the operator sent (+ effects set by the server). The server never
  /// returns signature strokes.
  TextColumn get result => text().map(const JsonMapConverter()).nullable()();

  /// Last reported problem.
  TextColumn get exception => text().map(const JsonMapConverter()).nullable()();

  /// Approval requirement / decision of the supervisor.
  TextColumn get approval => text().map(const JsonMapConverter()).nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Local only: the operator's unfinished run (scans, entries, signatures),
  /// so leaving the screen or restarting the app loses nothing.
  TextColumn get localDraft =>
      text().map(const JsonMapConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `wms.stock_op` — one-off stock operation created on the device
/// (`move`, `adjust`, `cycle_count`, `receive`). Push only; `id` doubles as
/// the OM `referenceId`.
@DataClassName('WmsStockOpRow')
@TableIndex(name: 'idx_wms_stock_ops_status', columns: {#syncStatus})
class WmsStockOps extends Table with SyncMetadataColumns {
  /// `move` `adjust` `cycle_count` `receive`.
  TextColumn get kind => text()();

  /// Wire payload of the operation (the same map that goes to the outbox).
  TextColumn get payload => text().map(const JsonMapConverter())();

  /// Server result (`movementIds`, `varianceQty`) once confirmed.
  TextColumn get result => text().map(const JsonMapConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
