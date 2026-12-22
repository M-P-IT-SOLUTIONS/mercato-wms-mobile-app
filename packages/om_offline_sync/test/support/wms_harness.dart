import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import 'harness.dart';

const wh = 'wh-1';
const locRecv = 'loc-recv';
const locA = 'loc-a01';
const locB = 'loc-b01';
const skuId = 'sku-1';
const asnId = 'asn-1';
const lineId = 'line-1';
const taskId = 'task-1';

/// Server with a small warehouse: staging + two bins, one SKU, one ASN, one
/// putaway task.
FakeWmsServer seededWmsServer(TestTime time) {
  final s = FakeWmsServer(clock: time.clock);
  s.upsert(WmsEntityTypes.warehouse, wh, {
    'code': 'MAIN',
    'name': 'Magazyn główny',
    'isActive': true,
    'isPrimary': true,
  });
  for (final (id, code, type) in [
    (locRecv, 'RECV', 'staging'),
    (locA, 'A-01', 'bin'),
    (locB, 'B-01', 'bin'),
  ]) {
    s.upsert(WmsEntityTypes.location, id, {
      'warehouseId': wh,
      'code': code,
      'type': type,
      'isActive': true,
    });
  }
  s.upsert(WmsEntityTypes.sku, skuId, {
    'sku': 'SKU-1',
    'name': 'Śruba M8',
    'barcode': '590123',
    'isActive': true,
    'trackLot': false,
    'trackSerial': false,
    'trackExpiration': false,
    'reorderPoint': 5,
    'safetyStock': 2,
  });
  s.setStock(wh, locA, skuId, 10);
  s.setStock(wh, locRecv, skuId, 5);
  s.upsert(WmsEntityTypes.asn, asnId, {
    'warehouseId': wh,
    'status': AsnStatus.inTransit,
    'expectedAt': '2026-12-10T08:00:00.000Z',
    'referenceNumber': 'PO-1',
  });
  s.upsert(WmsEntityTypes.receivingLine, lineId, {
    'asnId': asnId,
    'catalogVariantId': skuId,
    'expectedQty': 20,
    'receivedQty': 0,
    'qcStatus': QcStatus.pending,
    'targetStagingLocationId': locRecv,
  });
  s.upsert(WmsEntityTypes.putawayTask, taskId, {
    'warehouseId': wh,
    'sourceLocationId': locRecv,
    'targetLocationId': null,
    'catalogVariantId': skuId,
    'quantity': 5,
    'status': PutawayStatus.open,
    'assignedTo': 'user-1', // the device's user (FakeWmsServer.userId)
    'priority': 5,
    'createdAt': '2026-12-10T07:00:00.000Z',
    'resultMovementId': null,
    'completedAt': null,
  });
  return s;
}

/// One device with the WMS handlers, backed by [FakeWmsApi].
class WmsDevice {
  WmsDevice(this.server, this.time, {QueryExecutor? executor}) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = OfflineDatabase(executor ?? NativeDatabase.memory());
    api = FakeWmsApi(server);
    engine = SyncEngine(
      database: db,
      api: api,
      clock: time.clock,
      backoff: BackoffPolicy(jitter: 0),
      handlers: wmsHandlers(db, clock: time.clock),
    );
    repo = WmsRepository(db, clock: time.clock);
    queries = WmsQueries(db, clock: time.clock);
  }

  final FakeWmsServer server;
  final TestTime time;
  late final OfflineDatabase db;
  late final FakeWmsApi api;
  late final SyncEngine engine;
  late final WmsRepository repo;
  late final WmsQueries queries;

  Future<SyncRunResult> sync({bool force = false}) =>
      engine.syncNow(ignoreBackoff: force);

  void goOffline() => api.mode = FakeWmsNetwork.offline;
  void goOnline() => api.mode = FakeWmsNetwork.online;

  Future<WmsPutawayTaskRow> task([String id = taskId]) => (db.select(
    db.wmsPutawayTasks,
  )..where((t) => t.id.equals(id))).getSingle();

  Future<WmsTaskRow> wmsTask(String id) =>
      (db.select(db.wmsTasks)..where((t) => t.id.equals(id))).getSingle();

  Future<WmsReceivingLineRow> line([String id = lineId]) => (db.select(
    db.wmsReceivingLines,
  )..where((t) => t.id.equals(id))).getSingle();

  Future<WmsAsnRow> asn([String id = asnId]) =>
      (db.select(db.wmsAsns)..where((t) => t.id.equals(id))).getSingle();

  Future<List<OutboxOperation>> unsettled(String type, String id) =>
      engine.outbox.unsettledFor(type, id);

  Future<void> close() async {
    await engine.dispose();
    await db.close();
  }
}
