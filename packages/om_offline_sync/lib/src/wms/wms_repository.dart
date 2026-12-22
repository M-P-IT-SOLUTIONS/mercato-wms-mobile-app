import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/database.dart';
import '../model/enums.dart';
import '../outbox/outbox_store.dart';
import 'wms_entity_types.dart';
import 'wms_task_model.dart';
import 'wms_task_rules.dart';

/// Thrown when a local action is not allowed in the current local state
/// (the server would reject it anyway). The message is user-facing (Polish).
class WmsActionException implements Exception {
  const WmsActionException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Local-first WMS actions. Every action writes the local row (optimistic
/// state) and queues the matching outbox operation in ONE transaction.
///
/// Stock is never modified locally: stock operations are stored as
/// `wms.stock_op` rows and layered over server balances by `StockOverlay`.
class WmsRepository {
  WmsRepository(this._db, {Clock? clock, Uuid? uuid, this.onLocalChange})
    : _clock = clock ?? const Clock(),
      _uuid = uuid ?? const Uuid(),
      _outbox = OutboxStore(_db, clock: clock, uuid: uuid);

  final OfflineDatabase _db;
  final Clock _clock;
  final Uuid _uuid;
  final OutboxStore _outbox;

  /// Called after every committed local change (e.g. to request a sync).
  void Function()? onLocalChange;

  // ----------------------------------------------------------- putaway --

  /// Takes the task for [userId] (assigned to the current user).
  Future<void> assignPutawayToMe(String taskId, {required String userId}) =>
      _putaway(
        taskId,
        command: WmsCommand.assign,
        payload: const {},
        allowed: const {PutawayStatus.open, PutawayStatus.inProgress},
        apply: (row) => WmsPutawayTasksCompanion(assignedTo: Value(userId)),
      );

  Future<void> startPutaway(String taskId) => _putaway(
    taskId,
    command: WmsCommand.start,
    payload: const {},
    allowed: const {PutawayStatus.open, PutawayStatus.inProgress},
    apply: (row) =>
        const WmsPutawayTasksCompanion(status: Value(PutawayStatus.inProgress)),
  );

  /// Confirms the putaway: [confirmedQuantity] goes to [targetLocationId].
  /// A quantity lower than the task quantity leaves a residual task on the
  /// server (it arrives with the next pull).
  Future<void> completePutaway(
    String taskId, {
    required double confirmedQuantity,
    required String targetLocationId,
    String? lotId,
    String? reason,
  }) async {
    await _putaway(
      taskId,
      command: WmsCommand.complete,
      payload: {
        'confirmedQuantity': confirmedQuantity,
        'targetLocationId': targetLocationId,
        'lotId': ?lotId,
        'reason': ?reason,
        'performedAt': _clock.now().toUtc().toIso8601String(),
      },
      allowed: const {PutawayStatus.open, PutawayStatus.inProgress},
      validate: (row) {
        if (!(confirmedQuantity > 0)) {
          throw const WmsActionException('Ilość musi być większa od zera.');
        }
        if (confirmedQuantity > row.quantity + 0.000001) {
          throw const WmsActionException(
            'Ilość nie może przekraczać ilości zadania.',
          );
        }
      },
      apply: (row) => WmsPutawayTasksCompanion(
        status: const Value(PutawayStatus.done),
        targetLocationId: Value(targetLocationId),
        quantity: Value(confirmedQuantity),
        lotId: lotId == null ? const Value.absent() : Value(lotId),
      ),
    );
  }

  Future<void> cancelPutaway(String taskId) => _putaway(
    taskId,
    command: WmsCommand.cancel,
    payload: const {},
    allowed: const {PutawayStatus.open, PutawayStatus.inProgress},
    apply: (row) =>
        const WmsPutawayTasksCompanion(status: Value(PutawayStatus.cancelled)),
  );

  Future<void> _putaway(
    String taskId, {
    required String command,
    required Map<String, dynamic> payload,
    required Set<String> allowed,
    required WmsPutawayTasksCompanion Function(WmsPutawayTaskRow row) apply,
    void Function(WmsPutawayTaskRow row)? validate,
  }) async {
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.wmsPutawayTasks,
      )..where((t) => t.id.equals(taskId))).getSingleOrNull();
      if (row == null) {
        throw const WmsActionException('Nie znaleziono zadania odłożenia.');
      }
      if (!allowed.contains(row.status)) {
        throw const WmsActionException(
          'To zadanie jest już zakończone lub anulowane.',
        );
      }
      validate?.call(row);
      await _outbox.enqueue(
        opType: OpType.update,
        entityType: WmsEntityTypes.putawayTask,
        entityId: taskId,
        payload: {'action': command, ...payload},
        baseVersion: row.serverVersion,
        coalesce: false,
      );
      await (_db.update(
        _db.wmsPutawayTasks,
      )..where((t) => t.id.equals(taskId))).write(
        apply(row).copyWith(
          syncStatus: Value(
            await _outbox.hasConflict(WmsEntityTypes.putawayTask, taskId)
                ? EntitySyncStatus.conflict
                : EntitySyncStatus.pending,
          ),
          localUpdatedAt: Value(_clock.now()),
        ),
      );
    });
    onLocalChange?.call();
  }

  // ------------------------------------------------------ universal tasks --

  /// Starts a `wms.task` (`start`). Idempotent for a task already in progress.
  Future<void> startTask(String taskId) => _task(
    taskId,
    command: WmsCommand.start,
    payload: const {},
    allowed: TaskStatus.active,
    apply: (row) => WmsTasksCompanion(
      status: const Value(TaskStatus.inProgress),
      startedAt: row.startedAt == null
          ? Value(_clock.now().toUtc())
          : const Value.absent(),
    ),
  );

  /// Completes a `wms.task` with the operator's [result] (`complete`).
  ///
  /// The result is checked against the plan with the same rules as the
  /// server (`TaskRules`); an invalid one throws [WmsActionException] with a
  /// Polish message. The local status is predicted the same way the server
  /// decides: `awaiting_approval` for a discrepancy, otherwise `done`; the
  /// server answer (with effects) replaces it after synchronization.
  Future<void> completeTask(
    String taskId, {
    required Map<String, dynamic> result,
  }) async {
    final performedAt = _clock.now().toUtc().toIso8601String();
    final body = {'performedAt': performedAt, ...result};
    await _task(
      taskId,
      command: WmsCommand.complete,
      payload: {'result': body},
      allowed: TaskStatus.active,
      validate: (row) {
        final issues = TaskRules.validateResult(
          row.taskType,
          row.payload,
          body,
        );
        if (issues.isNotEmpty) throw WmsActionException(issues.first.message);
      },
      apply: (row) {
        final reason = TaskRules.approvalReason(
          row.taskType,
          row.payload,
          body,
        );
        return WmsTasksCompanion(
          status: Value(
            reason == null ? TaskStatus.done : TaskStatus.awaitingApproval,
          ),
          result: Value(body),
          // A new completion replaces an earlier (rejected) decision.
          approval: reason == null
              ? const Value(null)
              : Value({
                  'required': true,
                  'reason': reason,
                  'requestedAt': performedAt,
                }),
          completedAt: reason == null
              ? Value(DateTime.parse(performedAt))
              : const Value.absent(),
          localDraft: const Value(null),
        );
      },
    );
  }

  /// Reports a problem (`report_exception`): the task becomes `blocked`
  /// until a supervisor reopens or cancels it.
  Future<void> reportTaskException(
    String taskId, {
    required String code,
    String? message,
    String? lineKey,
  }) async {
    if (!ExceptionCode.all.contains(code)) {
      throw const WmsActionException('Wybierz rodzaj problemu.');
    }
    final text = message?.trim();
    if (code == ExceptionCode.other && (text == null || text.isEmpty)) {
      throw const WmsActionException('Opisz problem.');
    }
    final reportedAt = _clock.now().toUtc().toIso8601String();
    await _task(
      taskId,
      command: WmsCommand.reportException,
      payload: {
        'code': code,
        if (text != null && text.isNotEmpty) 'message': text,
        'lineKey': ?lineKey,
      },
      allowed: TaskStatus.active,
      apply: (row) => WmsTasksCompanion(
        status: const Value(TaskStatus.blocked),
        exception: Value({
          'code': code,
          if (text != null && text.isNotEmpty) 'message': text,
          'lineKey': ?lineKey,
          'reportedAt': reportedAt,
        }),
      ),
    );
  }

  /// Stores (or clears, with `null`) the operator's unfinished run. Local
  /// only: nothing is queued.
  Future<void> saveTaskDraft(String taskId, Map<String, dynamic>? draft) =>
      (_db.update(_db.wmsTasks)..where(
            (t) =>
                t.id.equals(taskId) &
                t.status.isIn([...TaskStatus.active, TaskStatus.blocked]),
          ))
          .write(WmsTasksCompanion(localDraft: Value(draft)));

  Future<void> _task(
    String taskId, {
    required String command,
    required Map<String, dynamic> payload,
    required Set<String> allowed,
    required WmsTasksCompanion Function(WmsTaskRow row) apply,
    void Function(WmsTaskRow row)? validate,
  }) async {
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.wmsTasks,
      )..where((t) => t.id.equals(taskId))).getSingleOrNull();
      if (row == null) {
        throw const WmsActionException('Nie znaleziono zadania.');
      }
      if (!allowed.contains(row.status)) {
        throw WmsActionException(switch (row.status) {
          TaskStatus.blocked =>
            'Zadanie jest zablokowane. Czeka na decyzję kierownika.',
          TaskStatus.awaitingApproval =>
            'Zadanie czeka na zatwierdzenie kierownika.',
          _ => 'To zadanie jest już zakończone lub anulowane.',
        });
      }
      validate?.call(row);
      await _outbox.enqueue(
        opType: OpType.update,
        entityType: WmsEntityTypes.task,
        entityId: taskId,
        payload: {'action': command, ...payload},
        baseVersion: row.serverVersion,
        coalesce: false,
      );
      await (_db.update(_db.wmsTasks)..where((t) => t.id.equals(taskId))).write(
        apply(row).copyWith(
          syncStatus: Value(
            await _outbox.hasConflict(WmsEntityTypes.task, taskId)
                ? EntitySyncStatus.conflict
                : EntitySyncStatus.pending,
          ),
          localUpdatedAt: Value(_clock.now()),
        ),
      );
    });
    onLocalChange?.call();
  }

  // --------------------------------------------------------- receiving --

  /// Receives [quantity] on ASN line [lineId]. The server gets the absolute
  /// target total (`targetReceivedQty`), which makes retries safe.
  Future<void> receiveLine(
    String lineId, {
    required double quantity,
    required String qcStatus,
    String? stagingLocationId,
    String? lotNumber,
    String? lotId,
    List<String>? serialNumbers,
    String? rejectionReason,
  }) async {
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.wmsReceivingLines,
      )..where((t) => t.id.equals(lineId))).getSingleOrNull();
      if (row == null) {
        throw const WmsActionException('Nie znaleziono pozycji przyjęcia.');
      }
      if (!(quantity > 0)) {
        throw const WmsActionException('Ilość musi być większa od zera.');
      }
      if (qcStatus != QcStatus.passed && qcStatus != QcStatus.failed) {
        throw const WmsActionException('Wybierz wynik kontroli jakości.');
      }
      if (qcStatus == QcStatus.failed &&
          (rejectionReason == null || rejectionReason.trim().isEmpty)) {
        throw const WmsActionException('Podaj powód odrzucenia.');
      }
      final asn = await (_db.select(
        _db.wmsAsns,
      )..where((t) => t.id.equals(row.asnId))).getSingleOrNull();
      if (asn != null &&
          (asn.status == AsnStatus.closed ||
              asn.status == AsnStatus.received)) {
        throw const WmsActionException('Awizo jest już zamknięte.');
      }
      // The server requires a staging location (`staging_location_required`).
      final staging = stagingLocationId ?? row.targetStagingLocationId;
      if (staging == null || staging.isEmpty) {
        throw const WmsActionException('Wybierz lokalizację przyjęcia.');
      }
      final target = row.receivedQty + quantity;
      await _outbox.enqueue(
        opType: OpType.update,
        entityType: WmsEntityTypes.receivingLine,
        entityId: lineId,
        payload: {
          'action': WmsCommand.receive,
          'receivedQty': quantity,
          'targetReceivedQty': target,
          'qcStatus': qcStatus,
          'targetStagingLocationId': staging,
          'lotId': ?lotId,
          if (lotNumber != null && lotNumber.isNotEmpty) 'lotNumber': lotNumber,
          if (serialNumbers != null && serialNumbers.isNotEmpty)
            'serialNumbers': serialNumbers,
          if (rejectionReason != null && rejectionReason.trim().isNotEmpty)
            'rejectionReason': rejectionReason.trim(),
          'receivedAt': _clock.now().toUtc().toIso8601String(),
        },
        baseVersion: row.serverVersion,
        coalesce: false,
      );
      final serials = [...?row.serialNumbers, ...?serialNumbers];
      await (_db.update(
        _db.wmsReceivingLines,
      )..where((t) => t.id.equals(lineId))).write(
        WmsReceivingLinesCompanion(
          receivedQty: Value(target),
          qcStatus: Value(qcStatus),
          lotNumber: lotNumber == null || lotNumber.isEmpty
              ? const Value.absent()
              : Value(lotNumber),
          serialNumbers: serials.isEmpty
              ? const Value.absent()
              : Value(serials),
          targetStagingLocationId: Value(staging),
          rejectionReason: rejectionReason == null
              ? const Value.absent()
              : Value(rejectionReason.trim()),
          syncStatus: Value(
            await _outbox.hasConflict(WmsEntityTypes.receivingLine, lineId)
                ? EntitySyncStatus.conflict
                : EntitySyncStatus.pending,
          ),
          localUpdatedAt: Value(_clock.now()),
        ),
      );
    });
    onLocalChange?.call();
  }

  /// Closes the ASN (`closeWhenShort`: also when lines are short).
  Future<void> closeAsn(String asnId, {bool closeWhenShort = false}) async {
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.wmsAsns,
      )..where((t) => t.id.equals(asnId))).getSingleOrNull();
      if (row == null) {
        throw const WmsActionException('Nie znaleziono awizo.');
      }
      if (row.status == AsnStatus.closed) {
        throw const WmsActionException('Awizo jest już zamknięte.');
      }
      await _outbox.enqueue(
        opType: OpType.update,
        entityType: WmsEntityTypes.asn,
        entityId: asnId,
        payload: {'action': WmsCommand.close, 'closeWhenShort': closeWhenShort},
        baseVersion: row.serverVersion,
        coalesce: false,
      );
      await (_db.update(_db.wmsAsns)..where((t) => t.id.equals(asnId))).write(
        WmsAsnsCompanion(
          status: const Value(AsnStatus.closed),
          syncStatus: Value(
            await _outbox.hasConflict(WmsEntityTypes.asn, asnId)
                ? EntitySyncStatus.conflict
                : EntitySyncStatus.pending,
          ),
          localUpdatedAt: Value(_clock.now()),
        ),
      );
    });
    onLocalChange?.call();
  }

  // ------------------------------------------------------- stock ops --

  Future<String> moveStock({
    required String warehouseId,
    required String fromLocationId,
    required String toLocationId,
    required String catalogVariantId,
    String? lotId,
    String? serialNumber,
    required double quantity,
    required String reason,
    String? reasonCode,
  }) {
    if (fromLocationId == toLocationId) {
      throw const WmsActionException(
        'Lokalizacja źródłowa i docelowa muszą się różnić.',
      );
    }
    if (!(quantity > 0)) {
      throw const WmsActionException('Ilość musi być większa od zera.');
    }
    return _stockOp(StockOpKind.move, {
      'warehouseId': warehouseId,
      'fromLocationId': fromLocationId,
      'toLocationId': toLocationId,
      'catalogVariantId': catalogVariantId,
      'lotId': ?lotId,
      'serialNumber': ?serialNumber,
      'quantity': quantity,
      'reason': _reason(reason),
      'reasonCode': ?reasonCode,
    });
  }

  Future<String> adjustStock({
    required String warehouseId,
    required String locationId,
    required String catalogVariantId,
    String? lotId,
    String? serialNumber,
    required double delta,
    required String reason,
    String? reasonCode,
  }) {
    if (delta == 0) {
      throw const WmsActionException('Korekta nie może wynosić zero.');
    }
    return _stockOp(StockOpKind.adjust, {
      'warehouseId': warehouseId,
      'locationId': locationId,
      'catalogVariantId': catalogVariantId,
      'lotId': ?lotId,
      'serialNumber': ?serialNumber,
      'delta': delta,
      'reason': _reason(reason),
      'reasonCode': ?reasonCode,
    });
  }

  Future<String> cycleCount({
    required String warehouseId,
    required String locationId,
    required String catalogVariantId,
    String? lotId,
    String? serialNumber,
    required double countedQuantity,
    bool autoAdjust = true,
    String reason = 'Inwentaryzacja cykliczna',
  }) {
    if (countedQuantity < 0) {
      throw const WmsActionException('Policzona ilość nie może być ujemna.');
    }
    return _stockOp(StockOpKind.cycleCount, {
      'warehouseId': warehouseId,
      'locationId': locationId,
      'catalogVariantId': catalogVariantId,
      'lotId': ?lotId,
      'serialNumber': ?serialNumber,
      'countedQuantity': countedQuantity,
      'autoAdjust': autoAdjust,
      'reason': _reason(reason),
    });
  }

  Future<String> receiveStock({
    required String warehouseId,
    required String locationId,
    required String catalogVariantId,
    String? lotId,
    String? lotNumber,
    String? serialNumber,
    required double quantity,
    String? reason,
    String? reasonCode,
  }) {
    if (!(quantity > 0)) {
      throw const WmsActionException('Ilość musi być większa od zera.');
    }
    return _stockOp(StockOpKind.receive, {
      'warehouseId': warehouseId,
      'locationId': locationId,
      'catalogVariantId': catalogVariantId,
      'lotId': ?lotId,
      if (lotNumber != null && lotNumber.isNotEmpty) 'lotNumber': lotNumber,
      'serialNumber': ?serialNumber,
      'quantity': quantity,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      'reasonCode': ?reasonCode,
      'receivedAt': _clock.now().toUtc().toIso8601String(),
    });
  }

  String _reason(String reason) {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) throw const WmsActionException('Podaj powód.');
    return trimmed;
  }

  /// Returns the operation id (= OM `referenceId`).
  Future<String> _stockOp(String kind, Map<String, dynamic> params) async {
    final id = _uuid.v4();
    await _db.transaction(() async {
      final now = _clock.now();
      final payload = {'kind': kind, ...params};
      await _db
          .into(_db.wmsStockOps)
          .insert(
            WmsStockOpsCompanion.insert(
              id: id,
              kind: kind,
              payload: params,
              syncStatus: EntitySyncStatus.pending,
              localUpdatedAt: now,
            ),
          );
      await _outbox.enqueue(
        opType: OpType.create,
        entityType: WmsEntityTypes.stockOp,
        entityId: id,
        payload: payload,
        baseVersion: null,
        coalesce: false,
      );
    });
    onLocalChange?.call();
    return id;
  }

  /// Local stock operations, newest first (for the "my operations" view).
  Stream<List<WmsStockOpRow>> watchStockOps({int limit = 100}) =>
      (_db.select(_db.wmsStockOps)
            ..orderBy([(t) => OrderingTerm.desc(t.localUpdatedAt)])
            ..limit(limit))
          .watch();

  /// Removes confirmed stock operations older than [age] (housekeeping).
  Future<int> pruneConfirmedStockOps({
    Duration age = const Duration(days: 7),
  }) =>
      (_db.delete(_db.wmsStockOps)..where(
            (t) =>
                t.syncStatus.equalsValue(EntitySyncStatus.synced) &
                t.localUpdatedAt.isSmallerThanValue(_clock.now().subtract(age)),
          ))
          .go();
}
