// Live check of the Flutter sync client against a running Open Mercato with
// the `wms` and `mobile_sync` modules. Skipped unless OM_LIVE_URL is set:
//
//   OM_LIVE_URL=http://localhost:3000 dart test test/live_om_test.dart
//
// Run `node test/live/mobile-sync-wms-check.mjs` (repo mercato-mobile-sync) once first: it seeds a
// warehouse (MSYNC) with an ASN, locations and stock.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:test/test.dart';

final _url = Platform.environment['OM_LIVE_URL'];
final _email = Platform.environment['OM_LIVE_EMAIL'] ?? 'admin@acme.com';
final _password = Platform.environment['OM_LIVE_PASSWORD'] ?? 'secret';

void main() {
  late OfflineDatabase db;
  late SyncEngine engine;
  late WmsRepository repo;
  late WmsQueries queries;
  late String token;

  setUp(() async {
    final login = await Dio(BaseOptions(validateStatus: (_) => true))
        .post<dynamic>(
          '$_url/api/auth/login',
          data: {'email': _email, 'password': _password, 'remember': 'true'},
          options: Options(contentType: Headers.formUrlEncodedContentType),
        );
    token = (login.data as Map)['token'] as String;
    db = OfflineDatabase(NativeDatabase.memory());
    engine = SyncEngine(
      database: db,
      api: HttpSyncApi.create(
        baseUrl: _url!,
        tokenProvider: () async => token,
        timeout: const Duration(seconds: 90),
      ),
      handlers: wmsHandlers(db),
      pullPageSize: 200,
      maxPullPages: 200,
    );
    repo = WmsRepository(db);
    queries = WmsQueries(db);
  });

  tearDown(() async {
    await engine.dispose();
    await db.close();
  });

  /// Creates an in-transit ASN (one line) and a putaway task through the
  /// standard OM API, in the MSYNC warehouse seeded by the backend check.
  Future<void> seedAsnAndTask() async {
    final dio = Dio(
      BaseOptions(
        baseUrl: _url!,
        headers: {'authorization': 'Bearer $token'},
        validateStatus: (_) => true,
      ),
    );
    final wh = (await db.select(db.wmsWarehouses).get()).firstWhere(
      (w) => w.code == 'MSYNC',
    );
    final locs = (await db.select(db.wmsLocations).get())
        .where((l) => l.warehouseId == wh.id)
        .toList();
    String loc(String code) => locs.firstWhere((l) => l.code == code).id;
    final sku = (await db.select(db.wmsSkus).get()).first;
    final asn = await dio.post<dynamic>(
      '/api/wms/asns',
      data: {
        'warehouseId': wh.id,
        'status': 'in_transit',
        'expectedAt': DateTime.now()
            .add(const Duration(days: 1))
            .toUtc()
            .toIso8601String(),
        'referenceNumber': 'LIVE-${DateTime.now().millisecondsSinceEpoch}',
        'lines': [
          {
            'catalogVariantId': sku.id,
            'expectedQty': 5,
            'targetStagingLocationId': loc('MSYNC-STG'),
          },
        ],
      },
    );
    expect(asn.statusCode, lessThan(300), reason: '${asn.data}');
    // Best effort: needs stock in MSYNC-A1 (the backend check leaves some).
    await dio.post<dynamic>(
      '/api/wms/putaway-tasks/create-from-balance',
      data: {
        'warehouseId': wh.id,
        'sourceLocationId': loc('MSYNC-A1'),
        'targetLocationId': loc('MSYNC-B1'),
        'catalogVariantId': sku.id,
        'quantity': 1,
      },
    );
  }

  test(
    'pull fills the WMS caches from the real server',
    () async {
      final result = await engine.syncNow();
      expect(result.outcome, SyncOutcome.success, reason: '${result.outcome}');
      expect(await db.select(db.wmsWarehouses).get(), isNotEmpty);
      expect(await db.select(db.wmsLocations).get(), isNotEmpty);
      expect(await db.select(db.wmsSkus).get(), isNotEmpty);
      expect(await db.select(db.wmsBalances).get(), isNotEmpty);
      // A second pull is incremental and changes nothing.
      final again = await engine.syncNow();
      expect(again.pulled, 0);
    },
    skip: _url == null ? 'set OM_LIVE_URL' : false,
  );

  test(
    'receiving a line, a stock adjustment and putaway round-trip',
    () async {
      await engine.syncNow();
      await seedAsnAndTask();
      await engine.syncNow(ignoreBackoff: true);

      // --- receive on an open ASN line
      final asns = await db.select(db.wmsAsns).get();
      final open = asns.where(
        (a) => a.status != AsnStatus.closed && a.status != AsnStatus.received,
      );
      final lines = await db.select(db.wmsReceivingLines).get();
      final line = lines.firstWhere(
        (l) =>
            open.any((a) => a.id == l.asnId) && l.receivedQty < l.expectedQty,
        orElse: () =>
            throw TestFailure('no open ASN line (run the backend check first)'),
      );
      final before = line.receivedQty;
      final staging = (await db.select(db.wmsLocations).get()).firstWhere(
        (l) =>
            l.warehouseId ==
                asns.firstWhere((a) => a.id == line.asnId).warehouseId &&
            l.type == 'staging',
      );
      await repo.receiveLine(
        line.id,
        quantity: 1,
        qcStatus: QcStatus.passed,
        stagingLocationId: staging.id,
      );
      var result = await engine.syncNow(ignoreBackoff: true);
      expect(result.outcome, SyncOutcome.success, reason: '${result.outcome}');
      final failedOps = (await engine.outbox.watchRecent(limit: 20).first)
          .where((o) => o.status == OutboxStatus.failed)
          .map(
            (o) =>
                '${o.entityType} ${o.lastErrorCode} ${o.lastErrorMessage} ${o.payload}',
          )
          .toList();
      expect(result.rejected, 0, reason: 'receive rejected: $failedOps');
      expect(result.conflicts, 0);
      final after = await (db.select(
        db.wmsReceivingLines,
      )..where((t) => t.id.equals(line.id))).getSingle();
      expect(after.receivedQty, before + 1);
      expect(after.syncStatus, EntitySyncStatus.synced);

      // --- adjust stock +1 where there is stock
      final balances = await db.select(db.wmsBalances).get();
      final balance = balances.firstWhere((b) => b.quantityOnHand > 0);
      await repo.adjustStock(
        warehouseId: balance.warehouseId,
        locationId: balance.locationId,
        catalogVariantId: balance.catalogVariantId,
        lotId: balance.lotId,
        serialNumber: balance.serialNumber,
        delta: 1,
        reason: 'Test klienta mobilnego',
      );
      final pending = await queries.loadStock();
      expect(pending.any((l) => l.hasPending), isTrue);
      result = await engine.syncNow(ignoreBackoff: true);
      expect(result.rejected, 0, reason: 'adjust rejected');
      final stock = await queries.loadStock();
      expect(stock.any((l) => l.hasPending), isFalse);
      final updated = (await db.select(db.wmsBalances).get()).firstWhere(
        (b) => b.id == balance.id,
      );
      expect(updated.quantityOnHand, balance.quantityOnHand + 1);

      // --- putaway (if a task is open)
      final tasks = (await db.select(db.wmsPutawayTasks).get())
          .where(
            (t) =>
                t.status == PutawayStatus.open ||
                t.status == PutawayStatus.inProgress,
          )
          .toList();
      if (tasks.isNotEmpty) {
        final task = tasks.first;
        final target = (await db.select(db.wmsLocations).get()).firstWhere(
          (l) =>
              l.warehouseId == task.warehouseId &&
              l.id != task.sourceLocationId &&
              l.type == 'bin',
          orElse: () => throw TestFailure('no target bin'),
        );
        await repo.startPutaway(task.id);
        await repo.completePutaway(
          task.id,
          confirmedQuantity: task.quantity,
          targetLocationId: target.id,
        );
        result = await engine.syncNow(ignoreBackoff: true);
        expect(result.rejected, 0, reason: 'putaway rejected');
        expect(result.conflicts, 0);
        final done = await (db.select(
          db.wmsPutawayTasks,
        )..where((t) => t.id.equals(task.id))).getSingle();
        expect(done.status, PutawayStatus.done);
      }
    },
    skip: _url == null ? 'set OM_LIVE_URL' : false,
  );
}
