part of 'fake_wms_server.dart';

/// `wms.task` part of [FakeWmsServer]: the rules of
/// `docs/wms-tasks-contract.md` (§2 statuses, §3 actions, §4 effects, §6
/// approvals, §7 signatures, §9 sync) as an executable specification.
///
/// Out of scope here: creating tasks from the web wizard (tests and the demo
/// seed them with [FakeWmsServer.addTask]) and the history table
/// (`wms_ops_task_events`).

/// A planned stock effect of a finished task. `effectKey` is deterministic
/// (`taskId:lineKey:kind`), so repeating `complete`/`approve` never books a
/// movement twice.
class _Effect {
  const _Effect({
    required this.key,
    required this.kind,
    required this.variant,
    required this.qty,
    this.from,
    this.to,
    this.lot,
    this.movementType,
    this.referenceType = 'manual',
    this.receivingLineId,
  });

  final String key;
  final String kind;
  final String variant;
  final double qty;
  final String? from;
  final String? to;
  final String? lot;

  /// `null` = the effect is only recorded (no movement).
  final String? movementType;
  final String referenceType;
  final String? receivingLineId;
}

extension FakeWmsTasks on FakeWmsServer {
  static const _lenientActions = {
    WmsCommand.start,
    WmsCommand.complete,
    WmsCommand.reportException,
  };

  String _effectFeature(String taskType) =>
      taskType == TaskType.receiving || taskType == TaskType.quality
      ? WmsPermission.receiveInventory
      : WmsPermission.adjustInventory;

  void _reassign(_Rec rec, String? to) {
    final from = rec.fields['assignedTo'] as String?;
    if (from != null && from != to) rec.formerAssignees.add(from);
    rec.fields['assignedTo'] = to;
  }

  OperationResult _task(PushOperation op) {
    if (op.opType != OpType.update) {
      return _rejected(op, 'UNSUPPORTED_OP', 'Only actions are supported');
    }
    final rec = _records[WmsEntityTypes.task]?[op.entityId];
    if (rec == null || rec.deletedAt != null) {
      return _conflict(op, null, 'VERSION_CONFLICT');
    }
    final action = op.payload['action'];
    // The operator's actions are not blocked by an edit of the priority done
    // meanwhile by a supervisor (`requiresVersionCheck: false`).
    if (!_lenientActions.contains(action) && rec.version != op.baseVersion) {
      return _conflict(op, rec, 'VERSION_CONFLICT');
    }
    final f = rec.fields;
    final type = f['taskType'] as String;
    final status = f['status'] as String;
    final mine = f['assignedTo'] == userId;
    final canManage = _can(WmsPermission.opsManage);
    final canExecute = _can(WmsPermission.opsExecute) && mine;
    final nowIso = _clock.now().toUtc().toIso8601String();

    switch (action) {
      case WmsCommand.start:
        if (!(canManage || canExecute)) {
          return _forbidden(op, 'starting this task');
        }
        if (status == TaskStatus.inProgress && (mine || canManage)) {
          return _applied(op, rec); // already running: a no-op success
        }
        if (status != TaskStatus.open) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        f
          ..['status'] = TaskStatus.inProgress
          ..['startedAt'] = nowIso;

      case WmsCommand.reportException:
        if (!canExecute) return _forbidden(op, 'reporting a problem');
        if (!TaskStatus.active.contains(status)) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        final code = op.payload['code'];
        if (!ExceptionCode.all.contains(code)) {
          return _rejected(op, 'VALIDATION_ERROR', 'exception_code_invalid');
        }
        f
          ..['status'] = TaskStatus.blocked
          ..['exception'] = {
            'code': code,
            if (op.payload['message'] != null) 'message': op.payload['message'],
            if (op.payload['lineKey'] != null) 'lineKey': op.payload['lineKey'],
            'reportedBy': userId,
            'reportedAt': nowIso,
          };

      case WmsCommand.complete:
        if (!(canManage || canExecute)) {
          return _forbidden(op, 'completing this task');
        }
        if (!_can(_effectFeature(type))) {
          return _forbidden(op, 'booking the effects of this task');
        }
        if (status == TaskStatus.done) return _applied(op, rec); // idempotent
        if (!TaskStatus.active.contains(status)) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        final raw = op.payload['result'];
        if (raw is! Map) {
          return _rejected(op, 'VALIDATION_ERROR', 'result_required');
        }
        // Detached copy: the fake must not alias the client's maps.
        final result = (jsonDecode(jsonEncode(raw)) as Map)
            .cast<String, dynamic>();
        final plan = (f['payload'] as Map).cast<String, dynamic>();
        final issues = TaskRules.validateResult(type, plan, result);
        if (issues.isNotEmpty) {
          return _rejected(op, 'VALIDATION_ERROR', issues.first.code);
        }
        final reason = TaskRules.approvalReason(type, plan, result);
        result['effects'] = <Map<String, dynamic>>[];
        if (reason == null) {
          final error = _bookEffects(rec, result, performer: userId);
          if (error != null) return _rejected(op, 'BUSINESS_RULE', error);
          f['status'] = TaskStatus.done;
          f['completedAt'] = (result['performedAt'] as String?) ?? nowIso;
        } else {
          f['status'] = TaskStatus.awaitingApproval;
          f['approval'] = {
            // A new completion keeps the history of earlier decisions.
            if ((f['approval'] as Map?)?['history'] != null)
              'history': (f['approval'] as Map)['history'],
            'required': true,
            'reason': reason,
            'reasons': [reason],
            'requestedAt': nowIso,
            'requestedBy': userId,
          };
        }
        f
          ..['result'] = result
          ..['performedBy'] = userId;
        if (reason == null) _followUps(rec);

      case WmsCommand.approve:
        if (!_can(WmsPermission.opsApprove)) return _forbidden(op, 'approving');
        if (status != TaskStatus.awaitingApproval) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        if (f['performedBy'] == userId && !allowSelfApprove) {
          return _forbidden(op, 'approving own work (four eyes)');
        }
        if (op.payload['disposition'] == 'reject') {
          return _reject(op, rec, comment: op.payload['comment'] as String?);
        }
        final result = (f['result'] as Map).cast<String, dynamic>();
        final performer = (f['performedBy'] as String?) ?? userId;
        final error = _bookEffects(rec, result, performer: performer);
        if (error != null) return _rejected(op, 'BUSINESS_RULE', error);
        f
          ..['status'] = TaskStatus.done
          ..['completedAt'] = (result['performedAt'] as String?) ?? nowIso
          ..['approval'] = {
            ...((f['approval'] as Map?)?.cast<String, dynamic>() ?? const {}),
            'decision': 'approved',
            'decidedBy': userId,
            'decidedAt': nowIso,
            'comment': ?op.payload['comment'],
            'disposition': ?op.payload['disposition'],
          };
        _followUps(rec);

      case WmsCommand.reject:
        if (!_can(WmsPermission.opsApprove)) return _forbidden(op, 'rejecting');
        if (status != TaskStatus.awaitingApproval) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        return _reject(op, rec, comment: op.payload['comment'] as String?);

      case WmsCommand.reopen:
        if (!canManage) return _forbidden(op, 'reopening');
        if (status != TaskStatus.blocked) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        f['status'] = TaskStatus.open;
        if (op.payload['unassign'] == true) _reassign(rec, null);

      case WmsCommand.cancel:
        if (!canManage) return _forbidden(op, 'cancelling');
        if (TaskStatus.history.contains(status)) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        f['status'] = TaskStatus.cancelled;

      case WmsCommand.assign:
        if (!canManage) return _forbidden(op, 'assigning');
        if (TaskStatus.history.contains(status)) {
          return _conflict(op, rec, 'STATE_CONFLICT');
        }
        _reassign(rec, (op.payload['assignedTo'] as String?) ?? userId);
        if (op.payload['priority'] is int) {
          f['priority'] = op.payload['priority'];
        }

      default:
        return _rejected(op, 'UNSUPPORTED_OP', 'Unknown action');
    }
    _touch(rec);
    return _applied(op, rec);
  }

  OperationResult _reject(PushOperation op, _Rec rec, {String? comment}) {
    if (comment == null || comment.trim().isEmpty) {
      return _rejected(op, 'VALIDATION_ERROR', 'comment_required');
    }
    final f = rec.fields;
    final approval = ((f['approval'] as Map?)?.cast<String, dynamic>() ?? {});
    final at = _clock.now().toUtc().toIso8601String();
    // Like OM: the rejected result moves to `approval.history[]` and the
    // task's `result` is cleared (the operator works it out again).
    final history = [
      ...((approval['history'] as List?) ?? const []),
      {
        'at': at,
        'by': userId,
        'reason': approval['reason'],
        'decision': 'rejected',
        'comment': comment,
        'previousResult': f['result'],
      },
    ];
    f
      ..['status'] = TaskStatus.inProgress
      ..['completedAt'] = null
      ..['result'] = null
      ..['approval'] = {
        ...approval,
        'history': history,
        'decision': 'rejected',
        'decidedBy': userId,
        'decidedAt': at,
        'comment': comment,
      };
    _touch(rec);
    return _applied(op, rec);
  }

  // ------------------------------------------------------------ effects --

  List<_Effect> _planEffects(
    String taskId,
    String type,
    Map<String, dynamic> plan,
    Map<String, dynamic> result,
  ) {
    final p = TaskPlan(type, plan);
    final lines = [
      for (final l in (result['lines'] as List? ?? const []))
        (l as Map).cast<String, dynamic>(),
    ];
    final effects = <_Effect>[];
    switch (type) {
      case TaskType.quality:
        for (final l in lines) {
          final line = p.lineByKey('${l['key']}');
          if (line == null) continue;
          final accepted = (l['acceptedQty'] as num).toDouble();
          if (accepted > 0) {
            effects.add(
              _Effect(
                key: '$taskId:${line.key}:receive',
                kind: 'receive',
                variant: line.variantId,
                qty: accepted,
                lot: line.lotId,
                to: p.stagingLocationId,
                movementType: 'receipt',
                referenceType: 'asn',
                receivingLineId: line.receivingLineId,
              ),
            );
          }
          // Like the backend (contract §11.3): rejected pieces of a passed
          // line are only recorded in the result; a fully failed line is an
          // audit-only receipt (`qc_fail`, no stock).
          final counted = (l['countedQty'] as num).toDouble();
          if (counted > 0 && accepted <= 0) {
            effects.add(
              _Effect(
                key: '$taskId:${line.key}:qc_fail',
                kind: 'qc_fail',
                variant: line.variantId,
                qty: counted,
              ),
            );
          }
        }
      case TaskType.picking:
        for (final l in lines) {
          final line = p.lineByKey('${l['key']}');
          final picked = (l['pickedQty'] as num).toDouble();
          if (line == null || picked <= 0) continue;
          effects.add(
            _Effect(
              key: '$taskId:${line.key}:pick',
              kind: 'pick',
              variant: line.variantId,
              qty: picked,
              lot: line.lotId,
              from: (l['fromLocationId'] as String?) ?? line.fromLocationId,
              to: p.pickToLocationId,
              movementType: 'pick',
              referenceType: p.salesOrderId != null ? 'so' : 'manual',
            ),
          );
        }
      case TaskType.packing:
        for (final pkg in (result['packages'] as List? ?? const [])) {
          final m = (pkg as Map).cast<String, dynamic>();
          for (final c in (m['contents'] as List)) {
            final cm = (c as Map).cast<String, dynamic>();
            effects.add(
              _Effect(
                key: '$taskId:${m['packageId']}-${cm['key']}:pack',
                kind: 'pack',
                variant: cm['variantId'] as String,
                qty: (cm['quantity'] as num).toDouble(),
                from: p.packFromLocationId,
                to: p.outboundLocationId,
                movementType: 'pack',
              ),
            );
          }
        }
      case TaskType.dispatch:
        final loaded = {
          for (final id in (result['loaded'] as List? ?? const [])) '$id',
        };
        for (final pkg in p.expectedPackages) {
          if (!loaded.contains(pkg.packageId)) continue;
          for (final (i, c) in pkg.summary.indexed) {
            effects.add(
              _Effect(
                key: '$taskId:${pkg.packageId}-$i:ship',
                kind: 'ship',
                variant: c.variantId,
                qty: c.quantity,
                from: p.outboundLocationId,
                movementType: 'ship',
                referenceType: p.salesOrderId != null ? 'so' : 'manual',
              ),
            );
          }
        }
      case TaskType.transfer:
        for (final l in lines) {
          final line = p.lineByKey('${l['key']}');
          final moved = (l['movedQty'] as num).toDouble();
          if (line == null || moved <= 0) continue;
          effects.add(
            _Effect(
              key: '$taskId:${line.key}:transfer',
              kind: 'transfer',
              variant: line.variantId,
              qty: moved,
              lot: line.lotId,
              from: p.fromLocationId,
              to: (result['actualToLocationId'] as String?) ?? p.toLocationId,
              movementType: 'transfer',
              referenceType: 'transfer',
            ),
          );
        }
      default:
        break; // receiving: a document and a history entry only
    }
    return effects;
  }

  /// Books the effects of a finished task once. Returns an error code (and
  /// books nothing) when stock is missing.
  String? _bookEffects(
    _Rec rec,
    Map<String, dynamic> result, {
    required String performer,
  }) {
    final f = rec.fields;
    final warehouse = (f['warehouseId'] as String?) ?? '';
    final done = {
      for (final e in (result['effects'] as List? ?? const []))
        (e as Map)['effectKey'],
    };
    final todo = [
      for (final e in _planEffects(
        rec.id,
        f['taskType'] as String,
        (f['payload'] as Map).cast<String, dynamic>(),
        result,
      ))
        if (!done.contains(e.key)) e,
    ];
    // Check everything first, so a failure leaves the stock untouched.
    final stock = <String, double>{};
    String key(String loc, _Effect e) => '$loc|${e.variant}|${e.lot ?? ''}';
    for (final e in todo) {
      if (e.movementType == null || e.from == null) continue;
      final k = key(e.from!, e);
      final have = stock[k] ?? onHand(warehouse, e.from!, e.variant, e.lot);
      if (have < e.qty) return 'insufficient_stock';
      stock[k] = have - e.qty;
      if (e.to != null) {
        final kt = key(e.to!, e);
        stock[kt] =
            (stock[kt] ?? onHand(warehouse, e.to!, e.variant, e.lot)) + e.qty;
      }
    }
    final effects = (result['effects'] as List).cast<Map<String, dynamic>>();
    for (final e in todo) {
      String? movementId;
      if (e.movementType != null) {
        if (e.from != null && e.to != null) {
          _move(
            warehouse,
            e.from!,
            e.to!,
            e.variant,
            e.lot,
            null,
            e.qty,
            type: e.movementType!,
            referenceId: rec.id,
            referenceType: e.referenceType,
            performer: performer,
          );
        } else {
          final loc = (e.to ?? e.from)!;
          _add(
            warehouse,
            loc,
            e.variant,
            e.lot,
            null,
            e.to != null ? e.qty : -e.qty,
          );
          _movement(
            warehouse: warehouse,
            to: e.to,
            from: e.from,
            variant: e.variant,
            lot: e.lot,
            qty: e.qty,
            type: e.movementType!,
            referenceId: rec.id,
            referenceType: e.referenceType,
            performer: performer,
          );
        }
        movementId = 'mov-$_movementCounter';
      }
      effects.add({
        'effectKey': e.key,
        'kind': e.kind,
        'movementId': ?movementId,
        'at': _clock.now().toUtc().toIso8601String(),
      });
      if (e.kind == 'receive') _afterReceive(rec, e, warehouse);
    }
    return null;
  }

  /// A received quality line: the ASN line moves on and OM creates a putaway
  /// task for the accepted quantity (`wms.asns.receive-line`).
  void _afterReceive(_Rec rec, _Effect e, String warehouse) {
    final line = _records[WmsEntityTypes.receivingLine]?[e.receivingLineId];
    if (line != null) {
      line.fields
        ..['receivedQty'] =
            ((line.fields['receivedQty'] as num?) ?? 0).toDouble() + e.qty
        ..['qcStatus'] = QcStatus.passed;
      _touch(line);
    }
    upsert(WmsEntityTypes.putawayTask, 'put-${e.key}', {
      'warehouseId': warehouse,
      'sourceLocationId': e.to,
      'targetLocationId': null,
      'catalogVariantId': e.variant,
      'lotId': e.lot,
      'serialNumber': null,
      'quantity': e.qty,
      'status': PutawayStatus.open,
      'assignedTo': assignNewPutawayTo,
      'priority': 5,
      'createdAt': _clock.now().toUtc().toIso8601String(),
      'resultMovementId': null,
      'completedAt': null,
    });
  }

  /// receiving -> quality, picking -> packing (unless `autoFollowUp: false`).
  void _followUps(_Rec rec) {
    final f = rec.fields;
    final type = f['taskType'] as String;
    final plan = (f['payload'] as Map).cast<String, dynamic>();
    final p = TaskPlan(type, plan);
    if (!p.autoFollowUp) return;
    final result = (f['result'] as Map).cast<String, dynamic>();
    if (type == TaskType.receiving) {
      final id = '${rec.id}-quality';
      if (_records[WmsEntityTypes.task]?[id] != null) return;
      final asnLines = [
        for (final e
            in (_records[WmsEntityTypes.receivingLine] ?? const {}).entries)
          if (e.value.fields['asnId'] == p.asnId) e,
      ];
      if (asnLines.isEmpty) return;
      addTask(
        id,
        type: TaskType.quality,
        reference: 'QUAL-${rec.id}',
        warehouseId: f['warehouseId'] as String?,
        assignedTo: assignNewTasksTo,
        sourceType: 'asn',
        sourceId: p.asnId,
        sourceRef: f['sourceRef'] as String?,
        parentTaskId: rec.id,
        payload: {
          'asnId': p.asnId,
          'stagingLocationId': p.stagingLocationId,
          'lines': [
            for (final (i, e) in asnLines.indexed)
              {
                'key': 'l${i + 1}',
                'receivingLineId': e.key,
                'variantId': e.value.fields['catalogVariantId'],
                'quantity': e.value.fields['expectedQty'],
              },
          ],
          'autoFollowUp': true,
        },
      );
    } else if (type == TaskType.picking) {
      final id = '${rec.id}-packing';
      if (_records[WmsEntityTypes.task]?[id] != null) return;
      final byKey = {
        for (final l in (result['lines'] as List))
          '${(l as Map)['key']}': (l['pickedQty'] as num).toDouble(),
      };
      final lines = [
        for (final l in p.lines)
          if ((byKey[l.key] ?? 0) > 0)
            {
              'key': l.key,
              'variantId': l.variantId,
              'sku': l.sku,
              'quantity': byKey[l.key],
            },
      ];
      if (lines.isEmpty) return;
      addTask(
        id,
        type: TaskType.packing,
        reference: 'PACK-${rec.id}',
        warehouseId: f['warehouseId'] as String?,
        assignedTo: assignNewTasksTo,
        sourceType: f['sourceType'] as String?,
        sourceId: f['sourceId'] as String?,
        sourceRef: f['sourceRef'] as String?,
        parentTaskId: rec.id,
        payload: {
          'pickingTaskId': rec.id,
          'packFromLocationId': p.pickToLocationId,
          'outboundLocationId': p.outboundLocationId ?? p.pickToLocationId,
          'lines': lines,
        },
      );
    }
  }

  /// Removes signature strokes: the phone never gets them (§7).
  void _stripStrokes(Map<String, dynamic> fields) {
    final result = fields['result'];
    if (result is! Map) return;
    final copy = Map<String, dynamic>.of(result.cast<String, dynamic>());
    final signatures = copy['signatures'];
    if (signatures is List) {
      copy['signatures'] = [
        for (final s in signatures)
          if (s is Map)
            {
              for (final e in s.entries)
                if (e.key != 'strokes') e.key: e.value,
            },
      ];
    }
    fields['result'] = copy;
  }

  // ---------------------------------------------------- seeding / helpers --

  /// Inserts a task as if it had been created in the web panel.
  void addTask(
    String id, {
    required String type,
    required Map<String, dynamic> payload,
    String? reference,
    String status = TaskStatus.open,
    String? assignedTo,
    int priority = 5,
    String? warehouseId,
    DateTime? createdAt,
    String? sourceType,
    String? sourceId,
    String? sourceRef,
    String? parentTaskId,
  }) {
    upsert(WmsEntityTypes.task, id, {
      'taskType': type,
      'status': status,
      'priority': priority,
      'reference': reference ?? id,
      'warehouseId': warehouseId,
      'assignedTo': assignedTo,
      'sourceType': sourceType,
      'sourceId': sourceId,
      'sourceRef': sourceRef,
      'parentTaskId': parentTaskId,
      'payload': payload,
      'result': null,
      'exception': null,
      'approval': null,
      'performedBy': null,
      'createdAt': (createdAt ?? _clock.now()).toUtc().toIso8601String(),
      'startedAt': null,
      'completedAt': null,
    });
  }

  /// An action of another user (a supervisor in the web panel / on another
  /// device), executed with that user's identity and permissions. Returns the
  /// operation result.
  OperationResult actAs(
    String actorId,
    Set<String> actorPermissions,
    String taskId,
    String action, {
    Map<String, dynamic> payload = const {},
  }) {
    final savedUser = userId;
    final savedPermissions = permissions;
    userId = actorId;
    permissions = actorPermissions;
    try {
      final rec = _records[WmsEntityTypes.task]![taskId]!;
      return push([
        PushOperation(
          opId: 'act-${++_actSeq}',
          opType: OpType.update,
          entityType: WmsEntityTypes.task,
          entityId: taskId,
          baseVersion: rec.version,
          payload: {'action': action, ...payload},
          clientTimestamp: _clock.now().toUtc(),
        ),
      ]).results.single;
    } finally {
      userId = savedUser;
      permissions = savedPermissions;
    }
  }
}
