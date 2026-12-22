import 'dart:convert';

import 'package:drift/drift.dart' show Variable;

import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:test/test.dart';

import 'support/harness.dart';
import 'support/task_fixtures.dart';
import 'support/wms_harness.dart';

void main() {
  late TestTime time;
  late FakeWmsServer server;
  late WmsDevice phone;

  /// The device's user (`user-1`) has every task; `t-other` is a colleague's.
  void seedTasks() {
    server
      ..addTask(
        't-recv',
        type: 'receiving',
        reference: 'RECV-1',
        payload: receivingPlan(),
        assignedTo: operatorId,
        warehouseId: wh,
        priority: 4,
      )
      ..addTask(
        't-qual',
        type: 'quality',
        reference: 'QUAL-1',
        payload: qualityPlan(),
        assignedTo: operatorId,
        warehouseId: wh,
        priority: 6,
      )
      ..addTask(
        't-pick',
        type: 'picking',
        reference: 'PICK-1',
        payload: pickingPlan(),
        assignedTo: operatorId,
        warehouseId: wh,
        priority: 1,
      )
      ..addTask(
        't-pack',
        type: 'packing',
        reference: 'PACK-1',
        payload: packingPlan(),
        assignedTo: operatorId,
        warehouseId: wh,
        priority: 5,
      )
      ..addTask(
        't-disp',
        type: 'dispatch',
        reference: 'DISP-1',
        payload: dispatchPlan(),
        assignedTo: operatorId,
        warehouseId: wh,
        priority: 5,
      )
      ..addTask(
        't-move',
        type: 'transfer',
        reference: 'TRAN-1',
        payload: transferPlan(),
        assignedTo: operatorId,
        warehouseId: wh,
        priority: 5,
      )
      ..addTask(
        't-other',
        type: 'picking',
        reference: 'PICK-9',
        payload: pickingPlan(),
        assignedTo: 'colleague',
        warehouseId: wh,
      );
  }

  setUp(() async {
    time = TestTime();
    server = seededTaskServer(time);
    seedTasks();
    phone = WmsDevice(server, time);
    await phone.sync();
  });

  tearDown(() => phone.close());

  Map<String, dynamic> onServer(String id) =>
      server.fieldsOf(WmsEntityTypes.task, id)!;

  /// A supervisor acts on the web panel / another device.
  OperationResult boss(
    String id,
    String action, {
    Map<String, dynamic> payload = const {},
  }) => server.actAs(
    supervisorId,
    WmsPermission.manager,
    id,
    action,
    payload: payload,
  );

  Future<void> startAndComplete(String id, Map<String, dynamic> result) async {
    await phone.repo.startTask(id);
    await phone.repo.completeTask(id, result: result);
  }

  group('pull', () {
    test('every task arrives as a row with JSON fields as maps', () async {
      final rows = await phone.db.select(phone.db.wmsTasks).get();
      // The colleague's task (t-other) is not handed to this operator
      // (contract §11.7 d): 6 tasks of the seed are theirs.
      expect(rows, hasLength(6));
      expect(rows.map((r) => r.id), isNot(contains('t-other')));
      expect(rows.every((r) => r.assignedTo == operatorId), isTrue);
      final pick = await phone.wmsTask('t-pick');
      expect(pick.taskType, 'picking');
      expect(pick.status, TaskStatus.open);
      expect(pick.priority, 1);
      expect(pick.reference, 'PICK-1');
      expect(pick.assignedTo, operatorId);
      expect(pick.payload['pickToLocationId'], locPick);
      expect(TaskPlan('picking', pick.payload).lines.single.quantity, 6);
      expect(pick.result, isNull);
      expect(pick.createdAt, isNotNull);
      expect(pick.syncStatus, EntitySyncStatus.synced);
    });

    test('the table is called wms_task', () async {
      final tables = await phone.db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((r) => r.read<String>('name'))
          .get();
      expect(tables, contains('wms_task'));
    });

    test('incremental: only changed tasks are fetched again', () async {
      expect((await phone.sync()).pulled, 0);
      onServer('t-move')['priority'] = 2;
      server.upsert(WmsEntityTypes.task, 't-move', onServer('t-move'));
      final result = await phone.sync();
      expect(result.pulled, 1);
      expect((await phone.wmsTask('t-move')).priority, 2);
    });

    test('a task deleted on the server disappears', () async {
      server.remove(WmsEntityTypes.task, 't-move');
      await phone.sync();
      expect(await phone.db.select(phone.db.wmsTasks).get(), hasLength(5));
    });

    test(
      'a manager pulls the tasks of everybody, unassigned ones too',
      () async {
        server
          ..userId = supervisorId
          ..permissions = {...WmsPermission.manager};
        final managerPhone = WmsDevice(server, time);
        addTearDown(managerPhone.close);
        await managerPhone.sync();
        final rows = await managerPhone.db
            .select(managerPhone.db.wmsTasks)
            .get();
        expect(rows.map((r) => r.id), contains('t-other'));
        expect(rows, hasLength(7));
      },
    );

    test('a task handed over to somebody else reaches its former assignee '
        'with the new owner, and the queue drops it', () async {
      expect(
        boss('t-move', 'assign', payload: {'assignedTo': 'colleague'}).status,
        OperationStatus.applied,
      );
      await phone.sync();
      expect((await phone.wmsTask('t-move')).assignedTo, 'colleague');
      final items = await phone.queries.loadWorkItems(operatorId);
      expect(items.map((i) => i.id), isNot(contains('t-move')));
    });
  });

  group('work queue', () {
    test(
      'only my tasks, putaway and universal together, by priority then age',
      () async {
        final active = await phone.queries
            .watchWorkQueue(userId: operatorId, segment: WorkSegment.active)
            .first;
        expect(active.map((i) => i.id), [
          't-pick', // priority 1
          't-recv', // 4
          // priority 5, the oldest first: the universal tasks were created
          // (2026-11-25) before the putaway task (2026-12-10); same age: by id
          't-disp',
          't-move',
          't-pack',
          taskId,
          't-qual', // 6
        ]);
        expect(active.where((i) => i.isPutaway).map((i) => i.id), [taskId]);
        expect(active.any((i) => i.id == 't-other'), isFalse);
      },
    );

    test('segments follow the status: attention and history', () async {
      await phone.repo.startTask('t-pick');
      await phone.repo.reportTaskException(
        't-pick',
        code: ExceptionCode.missingStock,
      );
      await startAndComplete('t-move', transferResult());
      await startAndComplete(
        't-qual',
        qualityResult(counted: 15),
      ); // -> approval
      final attention = await phone.queries
          .watchWorkQueue(userId: operatorId, segment: WorkSegment.attention)
          .first;
      expect(attention.map((i) => i.id), unorderedEquals(['t-pick', 't-qual']));
      final history = await phone.queries
          .watchWorkQueue(userId: operatorId, segment: WorkSegment.history)
          .first;
      expect(history.map((i) => i.id), ['t-move']);
      final counts = await phone.queries.watchWorkCounts(operatorId).first;
      expect(counts[WorkSegment.attention], 2);
      expect(counts[WorkSegment.history], 1);
      expect(counts[WorkSegment.active], 4); // recv, pack, disp + putaway
    });

    test('dashboard counts only the user\'s tasks (Sprint I bug)', () async {
      server.upsert(WmsEntityTypes.putawayTask, 'put-colleague', {
        'warehouseId': wh,
        'sourceLocationId': locRecv,
        'catalogVariantId': skuId,
        'quantity': 1,
        'status': PutawayStatus.open,
        'assignedTo': 'colleague',
        'priority': 5,
        'createdAt': '2026-12-10T07:00:00.000Z',
      });
      await phone.sync();
      final mine = await phone.queries.loadDashboard(userId: operatorId);
      expect(mine.openPutaway, 1); // not 2: the colleague's one is not mine
      expect(mine.myActiveTasks, 7); // 1 putaway + 6 universal
      expect(mine.myAttentionTasks, 0);
      final nobody = await phone.queries.loadDashboard(userId: 'nobody');
      expect(nobody.openPutaway, 0);
      expect(nobody.myActiveTasks, 0);
      expect((await phone.queries.loadDashboard()).myActiveTasks, 0);
    });
  });

  group('start / complete / report_exception offline', () {
    test('commands queue offline, state is local at once, then sync', () async {
      phone.goOffline();
      await startAndComplete('t-move', transferResult());

      final local = await phone.wmsTask('t-move');
      expect(local.status, TaskStatus.done);
      expect(local.syncStatus, EntitySyncStatus.pending);
      expect(local.startedAt, isNotNull);
      expect(local.result!['performedAt'], isNotNull);
      final ops = await phone.unsettled(WmsEntityTypes.task, 't-move');
      expect(ops.map((o) => o.payload['action']), ['start', 'complete']);
      expect(ops.last.payload['result'], isA<Map>());
      expect((await phone.sync()).outcome, SyncOutcome.offline);
      expect(onServer('t-move')['status'], TaskStatus.open);

      phone.goOnline();
      final result = await phone.sync(force: true);
      expect(result.applied, 2);
      expect(result.rejected, 0);
      final synced = await phone.wmsTask('t-move');
      expect(synced.syncStatus, EntitySyncStatus.synced);
      expect(synced.status, TaskStatus.done);
      // Effects were booked once, with a deterministic key.
      final effects = (synced.result!['effects'] as List).cast<Map>();
      expect(effects.single['effectKey'], 't-move:l1:transfer');
      expect(effects.single['movementId'], startsWith('mov-'));
      expect(server.onHand(wh, locA, skuId), 5);
      expect(server.onHand(wh, locC, skuId), 5);
      final movement = server.all(WmsEntityTypes.movement).last;
      expect(movement['type'], 'transfer');
      expect(movement['referenceType'], 'transfer');
      expect(movement['referenceId'], 't-move');
      expect(movement['performedBy'], operatorId);
    });

    test('picking books pick movements from the planned location', () async {
      await startAndComplete('t-pick', pickingResult());
      await phone.sync();
      expect(server.onHand(wh, locA, skuId), 4);
      expect(server.onHand(wh, locPick, skuId), 6);
      expect(server.all(WmsEntityTypes.movement).last['type'], 'pick');
      expect(onServer('t-pick')['status'], TaskStatus.done);
      // follow-up: a packing task (unassigned by default)
      final packing = server.fieldsOf(WmsEntityTypes.task, 't-pick-packing')!;
      expect(packing['taskType'], 'packing');
      expect(packing['assignedTo'], isNull);
      expect(packing['parentTaskId'], 't-pick');
      expect(
        TaskPlan(
          'packing',
          (packing['payload'] as Map).cast(),
        ).lines.single.quantity,
        6,
      );
    });

    test(
      'packing books pack movements; dispatch ships only loaded packages',
      () async {
        server.setStock(wh, locPick, skuId, 4);
        await startAndComplete('t-pack', packingResult());
        await startAndComplete(
          't-disp',
          dispatchResult(loaded: ['pkg-1'], missing: ['pkg-2']),
        );
        final result = await phone.sync();
        expect(result.rejected, 0, reason: '$result');
        expect(
          server.all(WmsEntityTypes.movement).where((m) => m['type'] == 'pack'),
          hasLength(1),
        );
        // Packing moved 4 PACK -> OUT (OUT had 4 -> 8).
        expect(server.onHand(wh, locOut, skuId), 8);
        expect(server.onHand(wh, locPick, skuId), 0);
        final disp = await phone.wmsTask('t-disp');
        // Partial shipment: waits for the supervisor, nothing shipped yet.
        expect(disp.status, TaskStatus.awaitingApproval);
        expect(disp.approval!['reason'], ApprovalReason.partialShipment);
        expect(
          server.all(WmsEntityTypes.movement).where((m) => m['type'] == 'ship'),
          isEmpty,
        );
        // The supervisor accepts the partial shipment: only pkg-1 (3 pcs) ships.
        expect(boss('t-disp', 'approve').status, OperationStatus.applied);
        expect(server.onHand(wh, locOut, skuId), 5);
        final ship = server
            .all(WmsEntityTypes.movement)
            .singleWhere((m) => m['type'] == 'ship');
        expect(ship['locationFromId'], locOut);
        expect(ship['quantity'], 3);
      },
    );

    test('receiving writes no stock but spawns a quality task', () async {
      server.assignNewTasksTo = operatorId;
      await startAndComplete('t-recv', receivingResult());
      await phone.sync();
      expect((await phone.wmsTask('t-recv')).status, TaskStatus.done);
      expect(server.all(WmsEntityTypes.movement), isEmpty);
      await phone.sync();
      final quality = await phone.wmsTask('t-recv-quality');
      expect(quality.taskType, 'quality');
      expect(quality.parentTaskId, 't-recv');
      expect(
        TaskPlan('quality', quality.payload).lines.single.receivingLineId,
        lineId,
      );
      // autoFollowUp: false switches it off
      server.addTask(
        't-recv2',
        type: 'receiving',
        payload: {...receivingPlan(), 'autoFollowUp': false},
        assignedTo: operatorId,
        warehouseId: wh,
      );
      await phone.sync();
      await startAndComplete('t-recv2', receivingResult());
      await phone.sync();
      expect(server.fieldsOf(WmsEntityTypes.task, 't-recv2-quality'), isNull);
    });

    test(
      'quality without discrepancy receives the line and creates putaway',
      () async {
        await startAndComplete('t-qual', qualityResult());
        await phone.sync();
        expect((await phone.wmsTask('t-qual')).status, TaskStatus.done);
        expect(server.onHand(wh, locRecv, skuId), 25); // 5 + 20
        expect(
          server.fieldsOf(WmsEntityTypes.receivingLine, lineId)!['receivedQty'],
          20,
        );
        expect(
          server
              .all(WmsEntityTypes.putawayTask)
              .where((t) => t['quantity'] == 20),
          hasLength(1),
        );
      },
    );

    test('report_exception blocks the task; a supervisor reopens it', () async {
      phone.goOffline();
      await phone.repo.startTask('t-pick');
      await phone.repo.reportTaskException(
        't-pick',
        code: ExceptionCode.missingStock,
        message: 'Pusta półka',
        lineKey: 'l1',
      );
      final local = await phone.wmsTask('t-pick');
      expect(local.status, TaskStatus.blocked);
      expect(local.exception!['code'], 'missing_stock');
      expect(local.syncStatus, EntitySyncStatus.pending);
      // A blocked task cannot be worked on.
      expect(
        () => phone.repo.startTask('t-pick'),
        throwsA(isA<WmsActionException>()),
      );
      expect(
        () => phone.repo.completeTask('t-pick', result: pickingResult()),
        throwsA(isA<WmsActionException>()),
      );

      phone.goOnline();
      expect((await phone.sync(force: true)).applied, 2);
      expect(onServer('t-pick')['status'], TaskStatus.blocked);
      expect(
        (onServer('t-pick')['exception'] as Map)['reportedBy'],
        operatorId,
      );
      expect((await phone.wmsTask('t-pick')).exception!['lineKey'], 'l1');

      expect(boss('t-pick', 'reopen').status, OperationStatus.applied);
      await phone.sync();
      final reopened = await phone.wmsTask('t-pick');
      expect(reopened.status, TaskStatus.open);
      // ... and the operator can continue.
      await startAndComplete('t-pick', pickingResult());
      expect((await phone.sync()).rejected, 0);
      expect(onServer('t-pick')['status'], TaskStatus.done);
    });

    test(
      'report_exception needs a valid code (and text for "other")',
      () async {
        expect(
          () => phone.repo.reportTaskException('t-pick', code: 'oops'),
          throwsA(isA<WmsActionException>()),
        );
        expect(
          () => phone.repo.reportTaskException(
            't-pick',
            code: ExceptionCode.other,
          ),
          throwsA(isA<WmsActionException>()),
        );
        expect(await phone.unsettled(WmsEntityTypes.task, 't-pick'), isEmpty);
      },
    );

    test('start twice is a no-op success', () async {
      await phone.repo.startTask('t-move');
      await phone.sync();
      await phone.repo.startTask('t-move');
      final result = await phone.sync();
      expect(result.rejected, 0);
      expect(result.conflicts, 0);
      expect(onServer('t-move')['status'], TaskStatus.inProgress);
    });
  });

  group('approvals', () {
    test(
      'discrepancy: awaiting approval (predicted locally), approved by another user',
      () async {
        phone.goOffline();
        await startAndComplete('t-qual', qualityResult(counted: 18));
        final local = await phone.wmsTask('t-qual');
        expect(local.status, TaskStatus.awaitingApproval);
        expect(local.approval!['reason'], ApprovalReason.discrepancy);
        expect(local.syncStatus, EntitySyncStatus.pending);

        phone.goOnline();
        await phone.sync(force: true);
        expect(onServer('t-qual')['status'], TaskStatus.awaitingApproval);
        expect(
          server.onHand(wh, locRecv, skuId),
          5,
          reason: 'no stock before approval',
        );
        expect(server.all(WmsEntityTypes.movement), isEmpty);

        final approved = boss(
          't-qual',
          'approve',
          payload: {'comment': 'OK', 'disposition': 'accept_actual'},
        );
        expect(
          approved.status,
          OperationStatus.applied,
          reason: '${approved.error}',
        );
        expect(
          server.onHand(wh, locRecv, skuId),
          23,
        ); // 5 + 18 actually counted
        final movement = server.all(WmsEntityTypes.movement).single;
        expect(
          movement['performedBy'],
          operatorId,
          reason: 'the operator is the performer',
        );
        expect((onServer('t-qual')['approval'] as Map)['decision'], 'approved');
        await phone.sync();
        final done = await phone.wmsTask('t-qual');
        expect(done.status, TaskStatus.done);
        expect(done.approval!['decidedBy'], supervisorId);
      },
    );

    test('four eyes: the performer cannot approve their own task', () async {
      await startAndComplete('t-qual', qualityResult(counted: 18));
      await phone.sync();
      final own = server.actAs(
        operatorId,
        WmsPermission.manager,
        't-qual',
        'approve',
      );
      expect(own.status, OperationStatus.rejected);
      expect(own.error!.code, 'FORBIDDEN');
      expect(onServer('t-qual')['status'], TaskStatus.awaitingApproval);
      server.allowSelfApprove = true; // WMS_OPS_ALLOW_SELF_APPROVE (dev)
      expect(
        server
            .actAs(operatorId, WmsPermission.manager, 't-qual', 'approve')
            .status,
        OperationStatus.applied,
      );
    });

    test('an operator cannot approve (no wms_ops.approve)', () async {
      await startAndComplete('t-qual', qualityResult(counted: 18));
      await phone.sync();
      final r = server.actAs(
        'someone',
        WmsPermission.operator,
        't-qual',
        'approve',
      );
      expect(r.error!.code, 'FORBIDDEN');
    });

    test('reject returns the task to the operator with a comment', () async {
      await startAndComplete(
        't-pick',
        pickingResult(picked: 4, shortReason: ShortReason.missingStock),
      );
      await phone.sync();
      expect(
        (await phone.wmsTask('t-pick')).approval!['reason'],
        ApprovalReason.shortPick,
      );
      expect(
        boss('t-pick', 'reject').error!.code,
        'VALIDATION_ERROR',
        reason: 'comment is required',
      );
      expect(
        boss(
          't-pick',
          'reject',
          payload: {'comment': 'Sprawdź regał B'},
        ).status,
        OperationStatus.applied,
      );
      await phone.sync();
      final back = await phone.wmsTask('t-pick');
      expect(back.status, TaskStatus.inProgress);
      expect(back.approval!['decision'], 'rejected');
      expect(back.approval!['comment'], 'Sprawdź regał B');
      expect(back.result, isNull, reason: 'like OM: cleared on reject');
      final previous =
          ((back.approval!['history'] as List).single as Map)['previousResult']
              as Map;
      expect(
        previous['lines'],
        isNotEmpty,
        reason: 'the earlier result is kept for correcting it',
      );
      expect(server.all(WmsEntityTypes.movement), isEmpty);

      // The operator corrects and completes again.
      await phone.repo.completeTask('t-pick', result: pickingResult());
      expect((await phone.wmsTask('t-pick')).status, TaskStatus.done);
      expect((await phone.wmsTask('t-pick')).approval, isNull);
      expect((await phone.sync()).rejected, 0);
      expect(onServer('t-pick')['status'], TaskStatus.done);
      expect(server.onHand(wh, locPick, skuId), 6);
    });

    test(
      'driver refusing the signature goes to approval with the reason',
      () async {
        await startAndComplete(
          't-recv',
          receivingResult(signatures: [sig('receiver'), refusal('driver')]),
        );
        await phone.sync();
        final row = await phone.wmsTask('t-recv');
        expect(row.status, TaskStatus.awaitingApproval);
        expect(row.approval!['reason'], ApprovalReason.driverRefused);
        expect(
          server.fieldsOf(WmsEntityTypes.task, 't-recv-quality'),
          isNull,
          reason: 'follow-up only after approval',
        );
        expect(boss('t-recv', 'approve').status, OperationStatus.applied);
        expect(
          server.fieldsOf(WmsEntityTypes.task, 't-recv-quality'),
          isNotNull,
        );
      },
    );
  });

  group('server rules', () {
    test('signature strokes are never sent to the phone', () async {
      await startAndComplete('t-recv', receivingResult());
      expect(
        ((await phone.wmsTask('t-recv')).result!['signatures'] as List)
            .first['strokes'],
        isNotNull,
        reason: 'locally the preview needs them',
      );
      await phone.sync();
      final synced = await phone.wmsTask('t-recv');
      for (final s in (synced.result!['signatures'] as List).cast<Map>()) {
        expect(s.containsKey('strokes'), isFalse);
        expect(s['name'], isNotEmpty);
        expect(s['role'], isNotEmpty);
      }
      // ... while the server keeps them.
      final stored =
          (onServer('t-recv')['result'] as Map)['signatures'] as List;
      expect((stored.first as Map)['strokes'], isNotEmpty);
    });

    test('an invalid result is refused locally and by the server', () async {
      final noReceiver = receivingResult(signatures: [sig('driver')]);
      await phone.repo.startTask('t-recv');
      await expectLater(
        phone.repo.completeTask('t-recv', result: noReceiver),
        throwsA(
          isA<WmsActionException>().having(
            (e) => e.message,
            'message',
            contains('odbiorcy'),
          ),
        ),
      );
      expect(
        (await phone.unsettled(
          WmsEntityTypes.task,
          't-recv',
        )).map((o) => o.payload['action']),
        ['start'],
      );

      // Bypassing the client check: the server answers VALIDATION_ERROR.
      final response = server.push([
        PushOperation(
          opId: 'raw-1',
          opType: OpType.update,
          entityType: WmsEntityTypes.task,
          entityId: 't-recv',
          baseVersion: null,
          payload: {'action': 'complete', 'result': noReceiver},
          clientTimestamp: DateTime.utc(2026, 12, 22),
        ),
      ]);
      expect(response.results.single.status, OperationStatus.rejected);
      expect(response.results.single.error!.code, 'VALIDATION_ERROR');
      expect(
        response.results.single.error!.message,
        'receiver_signature_required',
      );
    });

    test(
      'FORBIDDEN without the execute feature: rejected, shown as an error',
      () async {
        server.permissions = {WmsPermission.view};
        await startAndComplete('t-move', transferResult());
        final result = await phone.sync();
        expect(result.rejected, greaterThanOrEqualTo(1));
        final row = await phone.wmsTask('t-move');
        expect(row.syncStatus, EntitySyncStatus.error);
        final failed = (await phone.engine.outbox.watchRecent(limit: 10).first)
            .where((o) => o.status == OutboxStatus.failed);
        expect(failed.first.lastErrorCode, 'FORBIDDEN');
        expect(server.onHand(wh, locC, skuId), 0);
      },
    );

    test(
      'FORBIDDEN: a task assigned to somebody else cannot be started or completed',
      () async {
        // The task was the operator's, started offline; meanwhile the
        // supervisor handed it over to a colleague.
        phone.goOffline();
        await phone.repo.startTask('t-move');
        boss('t-move', 'assign', payload: {'assignedTo': 'colleague'});
        phone.goOnline();
        final r = await phone.sync();
        expect(r.rejected, 1);
        expect(
          (await phone.engine.outbox.watchRecent(limit: 5).first)
              .first
              .lastErrorCode,
          'FORBIDDEN',
        );
        expect(onServer('t-move')['status'], TaskStatus.open);
      },
    );

    test(
      'FORBIDDEN for the effects: picking needs wms.adjust_inventory',
      () async {
        server.permissions = {WmsPermission.view, WmsPermission.opsExecute};
        await startAndComplete('t-pick', pickingResult());
        await phone.sync();
        expect(
          (await phone.wmsTask('t-pick')).syncStatus,
          EntitySyncStatus.error,
        );
      },
    );

    test(
      'STATE_CONFLICT: cancelled while the operator worked offline',
      () async {
        phone.goOffline();
        await startAndComplete('t-move', transferResult());
        expect(boss('t-move', 'cancel').status, OperationStatus.applied);
        phone.goOnline();
        final result = await phone.sync(force: true);
        expect(result.conflicts, greaterThanOrEqualTo(1));
        expect(
          (await phone.wmsTask('t-move')).syncStatus,
          EntitySyncStatus.conflict,
        );
        final conflict = (await phone.engine.watchOpenConflicts().first).first;
        expect(conflict.entityType, WmsEntityTypes.task);
        expect(conflict.serverRecord!['status'], TaskStatus.cancelled);
        await phone.engine.resolveTakeServer(conflict.id);
        expect((await phone.wmsTask('t-move')).status, TaskStatus.cancelled);
        expect(await phone.unsettled(WmsEntityTypes.task, 't-move'), isEmpty);
        expect(server.onHand(wh, locC, skuId), 0);
      },
    );

    test('BUSINESS_RULE: not enough stock, nothing is booked', () async {
      server.setStock(wh, locA, skuId, 2); // 6 to pick
      await startAndComplete('t-pick', pickingResult());
      final result = await phone.sync();
      expect(result.rejected, 1);
      final failed = (await phone.engine.outbox.watchRecent(limit: 5).first)
          .firstWhere((o) => o.status == OutboxStatus.failed);
      expect(failed.lastErrorCode, 'BUSINESS_RULE');
      expect(failed.lastErrorMessage, 'insufficient_stock');
      expect(server.onHand(wh, locPick, skuId), 0);
      expect(server.all(WmsEntityTypes.movement), isEmpty);
      expect(onServer('t-pick')['status'], TaskStatus.inProgress);
      expect(
        (await phone.wmsTask('t-pick')).syncStatus,
        EntitySyncStatus.error,
      );
    });

    test(
      'complete is idempotent: a repeated complete books no second movement',
      () async {
        await startAndComplete('t-move', transferResult());
        await phone.sync();
        final moves = server.all(WmsEntityTypes.movement).length;
        expect(moves, 1);
        for (var i = 0; i < 2; i++) {
          final r = server.push([
            PushOperation(
              opId: 'again-$i',
              opType: OpType.update,
              entityType: WmsEntityTypes.task,
              entityId: 't-move',
              baseVersion: null,
              payload: {'action': 'complete', 'result': transferResult()},
              clientTimestamp: DateTime.utc(2026, 12, 22),
            ),
          ]);
          expect(r.results.single.status, OperationStatus.applied);
        }
        expect(server.all(WmsEntityTypes.movement), hasLength(moves));
        expect(server.onHand(wh, locC, skuId), 5);
      },
    );

    test('the same opId is replayed with the stored answer', () async {
      await phone.repo.startTask('t-move');
      final op = (await phone.unsettled(WmsEntityTypes.task, 't-move')).single;
      final wire = PushOperation(
        opId: op.opId,
        opType: op.opType,
        entityType: op.entityType,
        entityId: op.entityId,
        baseVersion: op.baseVersion,
        payload: op.payload,
        clientTimestamp: op.updatedAt,
      );
      final first = server.push([wire]).results.single;
      final second = server.push([wire]).results.single;
      expect(first.replayed, isFalse);
      expect(second.replayed, isTrue);
    });

    test(
      'a supervisor editing the priority does not turn start/complete into a conflict',
      () async {
        phone.goOffline();
        await startAndComplete('t-move', transferResult());
        onServer('t-move')['priority'] = 1;
        server.upsert(WmsEntityTypes.task, 't-move', onServer('t-move'));
        phone.goOnline();
        final result = await phone.sync(force: true);
        expect(result.conflicts, 0);
        expect(result.applied, 2);
        expect(onServer('t-move')['status'], TaskStatus.done);
      },
    );

    test('a stale version is a conflict for non-lenient actions', () async {
      server.permissions = {...WmsPermission.manager};
      final stale = server.push([
        PushOperation(
          opId: 'old-1',
          opType: OpType.update,
          entityType: WmsEntityTypes.task,
          entityId: 't-move',
          baseVersion: 'v0',
          payload: {'action': 'cancel'},
          clientTimestamp: DateTime.utc(2026, 12, 22),
        ),
      ]);
      expect(stale.results.single.status, OperationStatus.conflict);
      expect(stale.results.single.error!.code, 'VERSION_CONFLICT');
      expect(onServer('t-move')['status'], TaskStatus.open);
    });
  });

  group('local draft', () {
    test(
      'survives a pull while in progress and is dropped when done',
      () async {
        await phone.repo.startTask('t-pick');
        await phone.repo.saveTaskDraft('t-pick', {
          'step': 2,
          'lines': {'l1': 3},
        });
        expect((await phone.wmsTask('t-pick')).localDraft, {
          'step': 2,
          'lines': {'l1': 3},
        });
        await phone.sync(); // start applied; a pull replaces the row
        final row = await phone.wmsTask('t-pick');
        expect(row.status, TaskStatus.inProgress);
        expect(
          row.localDraft,
          isNotNull,
          reason: 'the pull must not wipe the unfinished run',
        );
        await phone.repo.completeTask('t-pick', result: pickingResult());
        expect((await phone.wmsTask('t-pick')).localDraft, isNull);
      },
    );

    test('the draft is JSON text and a big signature fits', () async {
      await phone.repo.startTask('t-recv');
      final draft = {
        'signatures': [sig('driver')],
        'step': 3,
      };
      await phone.repo.saveTaskDraft('t-recv', draft);
      final raw = await phone.db
          .customSelect(
            'SELECT local_draft FROM wms_task WHERE id = ?',
            variables: [Variable.withString('t-recv')],
          )
          .getSingle();
      expect(jsonDecode(raw.read<String>('local_draft')), draft);
    });
  });
}
