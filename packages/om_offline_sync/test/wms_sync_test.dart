import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:test/test.dart';

import 'support/harness.dart';
import 'support/wms_harness.dart';

void main() {
  late TestTime time;
  late FakeWmsServer server;
  late WmsDevice phone;

  setUp(() async {
    time = TestTime();
    server = seededWmsServer(time);
    phone = WmsDevice(server, time);
    await phone.sync();
  });

  tearDown(() => phone.close());

  group('pull', () {
    test('fills every local cache from the server', () async {
      expect(await phone.db.select(phone.db.wmsWarehouses).get(), hasLength(1));
      expect(await phone.db.select(phone.db.wmsLocations).get(), hasLength(3));
      expect(await phone.db.select(phone.db.wmsSkus).get(), hasLength(1));
      expect(await phone.db.select(phone.db.wmsBalances).get(), hasLength(2));
      expect((await phone.task()).status, PutawayStatus.open);
      expect((await phone.line()).expectedQty, 20);
      expect((await phone.asn()).status, AsnStatus.inTransit);
    });

    test('directory resolves codes and barcodes locally', () async {
      final dir = await phone.queries.loadDirectory();
      expect(dir.findLocationByCode('a-01')?.id, locA);
      expect(dir.findSku('590123')?.id, skuId);
      expect(dir.findSku('sku-1')?.id, skuId);
      expect(dir.locationCode(locRecv), 'RECV');
      expect(dir.skuName(skuId), 'Śruba M8');
    });

    test('incremental pull applies only changes', () async {
      server.setStock(wh, locA, skuId, 12);
      final result = await phone.sync();
      expect(result.pulled, 1);
      final lines = await phone.queries.loadStock();
      expect(lines.firstWhere((l) => l.key.locationId == locA).onHand, 12);
    });
  });

  group('putaway offline', () {
    test(
      'start + complete queued offline, sent in order after reconnect',
      () async {
        phone.goOffline();
        await phone.repo.startPutaway(taskId);
        await phone.repo.completePutaway(
          taskId,
          confirmedQuantity: 5,
          targetLocationId: locB,
        );

        // Optimistic local state.
        final local = await phone.task();
        expect(local.status, PutawayStatus.done);
        expect(local.targetLocationId, locB);
        expect(local.syncStatus, EntitySyncStatus.pending);
        // Two separate commands — nothing was coalesced.
        final ops = await phone.unsettled(WmsEntityTypes.putawayTask, taskId);
        expect(ops.map((o) => o.payload['action']), ['start', 'complete']);

        expect((await phone.sync()).outcome, SyncOutcome.offline);
        expect(server.onHand(wh, locB, skuId), 0);

        phone.goOnline();
        final result = await phone.sync(force: true);
        expect(result.applied, 2);
        expect(result.conflicts, 0);
        expect((await phone.task()).syncStatus, EntitySyncStatus.synced);
        expect(
          server.fieldsOf(WmsEntityTypes.putawayTask, taskId)!['status'],
          PutawayStatus.done,
        );
        // Stock moved on the server and the phone sees the new balances.
        expect(server.onHand(wh, locB, skuId), 5);
        final stock = await phone.queries.loadStock();
        expect(
          stock.firstWhere((l) => l.key.locationId == locB).effectiveOnHand,
          5,
        );
      },
    );

    test(
      'a task taken by someone else is a conflict; keep mine re-sends',
      () async {
        phone.goOffline();
        await phone.repo.startPutaway(taskId);
        // Meanwhile somebody cancels the task on the server.
        server.upsert(WmsEntityTypes.putawayTask, taskId, {
          ...server.fieldsOf(WmsEntityTypes.putawayTask, taskId)!,
          'status': PutawayStatus.cancelled,
        });
        phone.goOnline();
        final result = await phone.sync(force: true);
        expect(result.conflicts, 1);
        expect((await phone.task()).syncStatus, EntitySyncStatus.conflict);

        final conflict = (await phone.engine.watchOpenConflicts().first).single;
        await phone.engine.resolveTakeServer(conflict.id);
        expect((await phone.task()).status, PutawayStatus.cancelled);
        expect(
          await phone.unsettled(WmsEntityTypes.putawayTask, taskId),
          isEmpty,
        );
      },
    );

    test('version conflict: keep mine re-sends the original command', () async {
      server.permissions = {
        ...WmsPermission.manager,
      }; // assigning is a manager's job
      phone.goOffline();
      await phone.repo.assignPutawayToMe(taskId, userId: 'user-1');
      // Somebody changed the priority: version moves on, state stays open.
      server.upsert(WmsEntityTypes.putawayTask, taskId, {
        ...server.fieldsOf(WmsEntityTypes.putawayTask, taskId)!,
        'priority': 9,
      });
      phone.goOnline();
      expect((await phone.sync(force: true)).conflicts, 1);

      final conflict = (await phone.engine.watchOpenConflicts().first).single;
      await phone.engine.resolveKeepLocal(conflict.id);
      final op = (await phone.unsettled(
        WmsEntityTypes.putawayTask,
        taskId,
      )).single;
      expect(op.payload['action'], 'assign'); // the command, not a snapshot
      expect(op.baseVersion, conflict.serverVersion);

      final result = await phone.sync(force: true);
      expect(result.applied, 1);
      final onServer = server.fieldsOf(WmsEntityTypes.putawayTask, taskId)!;
      expect(onServer['assignedTo'], 'user-1');
      expect(onServer['priority'], 9);
    });

    test('rejects completing more than the task quantity locally', () async {
      expect(
        () => phone.repo.completePutaway(
          taskId,
          confirmedQuantity: 6,
          targetLocationId: locB,
        ),
        throwsA(isA<WmsActionException>()),
      );
      expect(
        await phone.unsettled(WmsEntityTypes.putawayTask, taskId),
        isEmpty,
      );
    });

    test(
      'partial putaway leaves a residual task after the next pull',
      () async {
        await phone.repo.completePutaway(
          taskId,
          confirmedQuantity: 3,
          targetLocationId: locB,
        );
        await phone.sync();
        final tasks = await phone.db.select(phone.db.wmsPutawayTasks).get();
        expect(tasks, hasLength(2));
        expect(
          tasks.where((t) => t.status == PutawayStatus.open).single.quantity,
          2,
        );
      },
    );
  });

  group('putaway: operator terminal rules', () {
    Future<void> seedTask(
      String id, {
      String? assignedTo,
      int priority = 5,
      String? createdAt,
      String status = PutawayStatus.open,
    }) async {
      server.upsert(WmsEntityTypes.putawayTask, id, {
        ...server.fieldsOf(WmsEntityTypes.putawayTask, taskId)!,
        'assignedTo': assignedTo,
        'priority': priority,
        'createdAt': createdAt,
        'status': status,
      });
    }

    test('pull maps createdAt, resultMovementId and completedAt', () async {
      final t = await phone.task();
      expect(t.createdAt!.toUtc(), DateTime.utc(2026, 12, 10, 7));
      expect(t.resultMovementId, isNull);
      expect(t.completedAt, isNull);
    });

    test('"my tasks" filter: only mine, urgent first, then oldest', () async {
      await seedTask('t-other', assignedTo: 'user-2', priority: 1);
      await seedTask('t-unassigned', priority: 1);
      await seedTask(
        't-late',
        assignedTo: 'user-1',
        priority: 5,
        createdAt: '2026-12-10T09:00:00.000Z',
      );
      await seedTask(
        't-urgent',
        assignedTo: 'user-1',
        priority: 2,
        createdAt: '2026-12-10T12:00:00.000Z',
      );
      await seedTask(
        't-done',
        assignedTo: 'user-1',
        priority: 1,
        status: PutawayStatus.done,
      );
      await phone.sync();

      final active = await phone.queries
          .watchPutawayTasks(
            statuses: {PutawayStatus.open, PutawayStatus.inProgress},
            assignedTo: 'user-1',
          )
          .first;
      // priority asc; ties by createdAt (task-1 07:00 before t-late 09:00).
      expect(active.map((t) => t.id), ['t-urgent', taskId, 't-late']);

      final history = await phone.queries
          .watchPutawayTasks(
            statuses: {PutawayStatus.done, PutawayStatus.cancelled},
            assignedTo: 'user-1',
          )
          .first;
      expect(history.map((t) => t.id), ['t-done']);
      expect(
        (await phone.queries.watchPutawayTasks().first).length,
        6, // without the filter: everything
      );
    });

    test('complete books the movement; the result arrives with sync', () async {
      await phone.repo.startPutaway(taskId);
      await phone.repo.completePutaway(
        taskId,
        confirmedQuantity: 5,
        targetLocationId: locB,
      );
      var t = await phone.task();
      expect(t.status, PutawayStatus.done);
      expect(t.resultMovementId, isNull); // not synced yet
      expect(t.syncStatus, EntitySyncStatus.pending);

      await phone.sync();
      t = await phone.task();
      expect(t.syncStatus, EntitySyncStatus.synced);
      expect(t.resultMovementId, isNotNull);
      expect(t.completedAt!.toUtc(), time.now.toUtc());
      final movements = await phone.db.select(phone.db.wmsMovements).get();
      expect(movements.map((m) => m.id), contains(t.resultMovementId));
      final movement = movements.firstWhere((m) => m.id == t.resultMovementId);
      expect(movement.type, 'putaway');
      expect(movement.locationToId, locB);
    });

    test('a second "complete" never queues a second operation', () async {
      phone.goOffline();
      await phone.repo.startPutaway(taskId);
      await phone.repo.completePutaway(
        taskId,
        confirmedQuantity: 5,
        targetLocationId: locB,
      );
      await expectLater(
        phone.repo.completePutaway(
          taskId,
          confirmedQuantity: 5,
          targetLocationId: locB,
        ),
        throwsA(isA<WmsActionException>()),
      );
      final ops = await phone.unsettled(WmsEntityTypes.putawayTask, taskId);
      expect(ops.where((o) => o.payload['action'] == 'complete'), hasLength(1));
      expect(ops.last.payload['performedAt'], isNotNull);

      phone.goOnline();
      final before = server.executedOps;
      await phone.sync(force: true);
      expect(server.executedOps - before, 2); // start + complete
      expect(server.onHand(wh, locB, skuId), 5);
    });

    test('an operator cannot assign or cancel: FORBIDDEN', () async {
      await phone.repo.assignPutawayToMe(taskId, userId: 'user-1');
      var result = await phone.sync();
      expect(result.rejected, 1);
      var op = (await phone.unsettled(
        WmsEntityTypes.putawayTask,
        taskId,
      )).single;
      expect(op.status, OutboxStatus.failed);
      expect(op.lastErrorCode, 'FORBIDDEN');
      expect((await phone.task()).syncStatus, EntitySyncStatus.error);
      await phone.engine.discardLocalChanges(
        WmsEntityTypes.putawayTask,
        taskId,
      );

      await phone.sync(force: true);
      await phone.repo.cancelPutaway(taskId);
      result = await phone.sync(force: true);
      expect(result.rejected, 1);
      op = (await phone.unsettled(WmsEntityTypes.putawayTask, taskId)).single;
      expect(op.lastErrorCode, 'FORBIDDEN');
      expect(
        server.fieldsOf(WmsEntityTypes.putawayTask, taskId)!['status'],
        PutawayStatus.open,
      );
    });

    test('start and complete are for the assigned operator only', () async {
      await seedTask('t-other', assignedTo: 'user-2');
      await phone.sync();
      await phone.repo.startPutaway('t-other');
      var result = await phone.sync();
      expect(result.rejected, 1);
      expect(
        (await phone.unsettled(
          WmsEntityTypes.putawayTask,
          't-other',
        )).single.lastErrorCode,
        'FORBIDDEN',
      );

      await seedTask('t-free'); // unassigned: not mine either
      await phone.sync();
      await phone.repo.completePutaway(
        't-free',
        confirmedQuantity: 5,
        targetLocationId: locB,
      );
      result = await phone.sync();
      expect(result.rejected, 1);
      expect(server.onHand(wh, locB, skuId), 0);
    });

    test('a manager can assign, start for others and cancel', () async {
      server.permissions = {...WmsPermission.manager};
      await seedTask('t-free');
      await phone.sync();
      await phone.repo.assignPutawayToMe('t-free', userId: 'user-1');
      await phone.repo.cancelPutaway(taskId);
      final result = await phone.sync();
      expect(result.applied, 2);
      expect(
        server.fieldsOf(WmsEntityTypes.putawayTask, 't-free')!['assignedTo'],
        'user-1',
      );
      expect(
        server.fieldsOf(WmsEntityTypes.putawayTask, taskId)!['status'],
        PutawayStatus.cancelled,
      );
    });

    test('new putaway tasks can be auto-assigned (demo)', () async {
      server.assignNewPutawayTo = 'user-1';
      await phone.repo.receiveLine(
        lineId,
        quantity: 8,
        qcStatus: QcStatus.passed,
        stagingLocationId: locRecv,
      );
      await phone.sync();
      await phone.sync();
      final mine = await phone.queries
          .watchPutawayTasks(assignedTo: 'user-1')
          .first;
      expect(mine, hasLength(2));
      expect(mine.every((t) => t.createdAt != null), isTrue);
    });
  });

  group('receiving offline', () {
    test(
      'two partial receipts send absolute targets and arrive once',
      () async {
        phone.goOffline();
        await phone.repo.receiveLine(
          lineId,
          quantity: 8,
          qcStatus: QcStatus.passed,
          stagingLocationId: locRecv,
        );
        await phone.repo.receiveLine(
          lineId,
          quantity: 4,
          qcStatus: QcStatus.passed,
          stagingLocationId: locRecv,
        );
        expect((await phone.line()).receivedQty, 12);
        final ops = await phone.unsettled(WmsEntityTypes.receivingLine, lineId);
        expect(ops.map((o) => o.payload['targetReceivedQty']), [8, 12]);

        phone.goOnline();
        final result = await phone.sync(force: true);
        expect(result.applied, 2);
        expect(
          server.fieldsOf(WmsEntityTypes.receivingLine, lineId)!['receivedQty'],
          12,
        );
        // Server created putaway tasks for what passed QC.
        expect(server.onHand(wh, locRecv, skuId), 5 + 12);
        expect(
          (await phone.db.select(phone.db.wmsPutawayTasks).get()).length,
          3,
        );
      },
    );

    test('replaying the same batch changes nothing (idempotency)', () async {
      await phone.repo.receiveLine(
        lineId,
        quantity: 8,
        qcStatus: QcStatus.passed,
        stagingLocationId: locRecv,
      );
      final op = (await phone.unsettled(
        WmsEntityTypes.receivingLine,
        lineId,
      )).single;
      await phone.sync();
      final executed = server.executedOps;
      final again = server.push([
        PushOperation(
          opId: op.opId,
          opType: op.opType,
          entityType: op.entityType,
          entityId: op.entityId,
          baseVersion: op.baseVersion,
          payload: op.payload,
          clientTimestamp: op.updatedAt,
        ),
      ]);
      expect(again.results.single.replayed, isTrue);
      expect(server.executedOps, executed);
      expect(server.onHand(wh, locRecv, skuId), 13);
    });

    test('a failed QC needs a reason', () async {
      expect(
        () => phone.repo.receiveLine(
          lineId,
          quantity: 1,
          qcStatus: QcStatus.failed,
        ),
        throwsA(isA<WmsActionException>()),
      );
    });

    test('closing an ASN is queued and confirmed', () async {
      phone.goOffline();
      await phone.repo.closeAsn(asnId, closeWhenShort: true);
      expect((await phone.asn()).status, AsnStatus.closed);
      phone.goOnline();
      await phone.sync(force: true);
      expect((await phone.asn()).syncStatus, EntitySyncStatus.synced);
      expect(server.fieldsOf(WmsEntityTypes.asn, asnId)!['status'], 'closed');
    });
  });

  group('stock operations', () {
    test('overlay shows a pending move, then the server state', () async {
      phone.goOffline();
      await phone.repo.moveStock(
        warehouseId: wh,
        fromLocationId: locA,
        toLocationId: locB,
        catalogVariantId: skuId,
        quantity: 4,
        reason: 'Przesunięcie',
      );
      var stock = await phone.queries.loadStock();
      final a = stock.firstWhere((l) => l.key.locationId == locA);
      final b = stock.firstWhere((l) => l.key.locationId == locB);
      expect(a.effectiveOnHand, 6);
      expect(a.onHand, 10); // server value untouched
      expect(b.effectiveOnHand, 4);
      expect(a.hasPending, isTrue);

      phone.goOnline();
      final result = await phone.sync(force: true);
      expect(result.applied, 1);
      stock = await phone.queries.loadStock();
      expect(stock.firstWhere((l) => l.key.locationId == locA).onHand, 6);
      expect(stock.any((l) => l.hasPending), isFalse);
      expect(await phone.db.select(phone.db.wmsMovements).get(), isNotEmpty);
    });

    test('a rejected operation disappears from the overlay', () async {
      await phone.repo.moveStock(
        warehouseId: wh,
        fromLocationId: locA,
        toLocationId: locB,
        catalogVariantId: skuId,
        quantity: 50, // more than on hand
        reason: 'Za dużo',
      );
      final result = await phone.sync();
      expect(result.rejected, 1);
      final op = (await phone.db.select(phone.db.wmsStockOps).get()).single;
      expect(op.syncStatus, EntitySyncStatus.error);
      final stock = await phone.queries.loadStock();
      expect(stock.any((l) => l.hasPending), isFalse);
      expect(server.onHand(wh, locA, skuId), 10);
    });

    test('adjust, cycle count and receive reach the server', () async {
      await phone.repo.adjustStock(
        warehouseId: wh,
        locationId: locA,
        catalogVariantId: skuId,
        delta: -2,
        reason: 'Uszkodzenie',
      );
      await phone.repo.cycleCount(
        warehouseId: wh,
        locationId: locB,
        catalogVariantId: skuId,
        countedQuantity: 7,
      );
      await phone.repo.receiveStock(
        warehouseId: wh,
        locationId: locA,
        catalogVariantId: skuId,
        quantity: 5,
      );
      final pending = await phone.queries.loadStock();
      expect(
        pending.firstWhere((l) => l.key.locationId == locA).effectiveOnHand,
        13,
      ); // 10 - 2 + 5
      expect(
        pending.firstWhere((l) => l.key.locationId == locB).effectiveOnHand,
        7,
      ); // counted

      final result = await phone.sync();
      expect(result.applied, 3);
      expect(server.onHand(wh, locA, skuId), 13);
      expect(server.onHand(wh, locB, skuId), 7);
    });

    test('operations of different entities never block each other', () async {
      phone.goOffline();
      await phone.repo.adjustStock(
        warehouseId: wh,
        locationId: locA,
        catalogVariantId: skuId,
        delta: -50, // will be rejected
        reason: 'Błąd',
      );
      await phone.repo.startPutaway(taskId);
      phone.goOnline();
      final result = await phone.sync(force: true);
      expect(result.rejected, 1);
      expect(result.applied, 1);
    });

    test('validation: positive quantity and distinct locations', () async {
      expect(
        () => phone.repo.moveStock(
          warehouseId: wh,
          fromLocationId: locA,
          toLocationId: locA,
          catalogVariantId: skuId,
          quantity: 1,
          reason: 'x',
        ),
        throwsA(isA<WmsActionException>()),
      );
      expect(
        () => phone.repo.adjustStock(
          warehouseId: wh,
          locationId: locA,
          catalogVariantId: skuId,
          delta: 0,
          reason: 'x',
        ),
        throwsA(isA<WmsActionException>()),
      );
    });
  });

  group('dashboard', () {
    test('counts open work and low stock from the local cache', () async {
      final stats = await phone.queries.loadDashboard(userId: 'user-1');
      expect(stats.openPutaway, 1);
      expect(stats.expectedAsns, 1);
      expect(stats.openReceivingLines, 1);
      // available 15 across locations > reorder point 5
      expect(stats.lowStockSkus, 0);
    });
  });
}
