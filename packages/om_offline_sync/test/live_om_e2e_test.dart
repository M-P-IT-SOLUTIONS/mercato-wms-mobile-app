// End-to-end check of the six universal task types against a running Open
// Mercato (modules `wms`, `wms_ops`, `mobile_sync`). Skipped unless
// OM_LIVE_URL is set:
//
//   OM_LIVE_URL=http://localhost:3000 dart test test/live_om_e2e_test.dart --timeout 5m
//
// Accounts: operator@acme.com / supervisor@acme.com (password
// `Demo-Wms-2026!`, made by seed-putaway-demo.mjs of the repo
// mercato-mobile-sync) and admin@acme.com (`secret`).
//
// The "phone" is the real client: SyncEngine + WmsRepository on an in-memory
// database; the operator works with the same calls the UI makes (`startTask`,
// `completeTask`) and the `result` has the shape the runners of
// `lib/features/tasks/runners/*` build (see the `*Result` helpers below, they
// copy `_result()` of every runner; signatures are `HandSignature.toJson()`,
// SSCC numbers come from `SsccGenerator`). The supervisor and the admin work
// through the web API (`/api/wms_ops/tasks`). Own data: warehouse `E2E-WMS`,
// ASN numbers `E2E-...`; every run adds a fresh set and works on differences.
@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:test/test.dart';
import 'package:uuid/uuid.dart';

final _url = Platform.environment['OM_LIVE_URL'];
const _uuid = Uuid();

Future<String> _login(String email, String password) async {
  final r = await Dio(BaseOptions(validateStatus: (_) => true)).post<dynamic>(
    '$_url/api/auth/login',
    data: {'email': email, 'password': password, 'remember': 'true'},
    options: Options(contentType: Headers.formUrlEncodedContentType),
  );
  final token = (r.data as Map)['token'] as String?;
  if (token == null) throw TestFailure('login of $email failed: ${r.data}');
  return token;
}

String _subject(String token) {
  final payload = base64Url.normalize(token.split('.')[1]);
  return (jsonDecode(utf8.decode(base64Url.decode(payload))) as Map)['sub']
      as String;
}

num _num(Object? v) => v is num ? v : num.parse('$v');

void main() {
  if (_url == null) {
    test('live end-to-end task checks', () {}, skip: 'set OM_LIVE_URL');
    return;
  }

  late String operatorToken;
  late String operatorId;
  late String supervisorId;
  late String adminId;
  late Dio operatorHttp;
  late Dio supervisor;
  late Dio admin;
  late OfflineDatabase db;
  late SyncEngine engine;
  late WmsRepository repo;
  late String warehouseId;
  final loc = <String, String>{};
  late String vA;
  late String vB;
  final ssccGenerator = SsccGenerator(companyPrefix: '9876543');

  Dio client(String token) => Dio(
    BaseOptions(
      baseUrl: _url!,
      headers: {'authorization': 'Bearer $token'},
      validateStatus: (_) => true,
    ),
  );

  List<dynamic> items(Response<dynamic> r) =>
      ((r.data as Map)['items'] ?? (r.data as Map)['data'] ?? const [])
          as List<dynamic>;

  Future<Response<dynamic>> web(
    Dio as,
    String method,
    String path, {
    Object? data,
  }) => as.request<dynamic>(
    '/api/wms_ops$path',
    data: data,
    options: Options(method: method),
  );

  // ---------------------------------------------------------------- seed --

  Future<String> ensure(
    String path,
    Map<String, dynamic> query,
    bool Function(Map) match,
    Map<String, dynamic> body,
  ) async {
    final found = items(
      await admin.get<dynamic>(path, queryParameters: query),
    ).cast<Map>().where(match);
    if (found.isNotEmpty) return found.first['id'] as String;
    final r = await admin.post<dynamic>(path, data: body);
    if ((r.statusCode ?? 500) >= 300) throw TestFailure('POST $path ${r.data}');
    final data = r.data as Map;
    return (data['id'] ?? (data['result'] as Map?)?['id']) as String;
  }

  Future<void> receiveStock(String code, String variantId, num qty) async {
    final r = await admin.post<dynamic>(
      '/api/mobile_sync/push',
      data: {
        'operations': [
          {
            'opId': _uuid.v4(),
            'opType': 'create',
            'entityType': 'wms.stock_op',
            'entityId': _uuid.v4(),
            'baseVersion': null,
            'clientTimestamp': DateTime.now().toUtc().toIso8601String(),
            'payload': {
              'kind': 'receive',
              'warehouseId': warehouseId,
              'catalogVariantId': variantId,
              'locationId': loc[code],
              'quantity': qty,
              'reason': 'e2e seed',
            },
          },
        ],
      },
    );
    final status =
        (((r.data as Map)['results'] as List).first as Map)['status'];
    if (status != 'applied') throw TestFailure('stock seed failed: ${r.data}');
  }

  Future<String> newAsn(List<(String, int)> lines) async {
    final r = await admin.post<dynamic>(
      '/api/wms/asns',
      data: {
        'warehouseId': warehouseId,
        'status': 'in_transit',
        'expectedAt': DateTime.now()
            .add(const Duration(days: 1))
            .toUtc()
            .toIso8601String(),
        'referenceNumber': 'E2E-${_uuid.v4().substring(0, 8).toUpperCase()}',
        'lines': [
          for (final (variant, qty) in lines)
            {
              'catalogVariantId': variant,
              'expectedQty': qty,
              'targetStagingLocationId': loc['E2E-STG'],
            },
        ],
      },
    );
    final data = r.data as Map;
    final id =
        data['id'] ?? data['asnId'] ?? (data['result'] as Map?)?['asnId'];
    if (id == null) throw TestFailure('ASN create failed: ${r.data}');
    return id as String;
  }

  Future<Map<String, dynamic>> asnInfo(String asnId) async {
    final r = await web(
      supervisor,
      'GET',
      '/lookups/asns?pageSize=100&status=draft,in_transit,received',
    );
    return items(r).cast<Map>().firstWhere((a) => a['id'] == asnId).cast();
  }

  Future<num> onHand(String code, String variantId) async {
    final r = await web(
      supervisor,
      'GET',
      '/lookups/balances?warehouseId=$warehouseId&locationId=${loc[code]}'
          '&variantId=$variantId&includeEmpty=true&pageSize=100',
    );
    return items(
      r,
    ).cast<Map>().fold<num>(0, (sum, b) => sum + _num(b['onHand']));
  }

  Future<List<Map<String, dynamic>>> movements(Iterable<String> ids) async {
    if (ids.isEmpty) return const [];
    final r = await admin.get<dynamic>(
      '/api/wms/inventory/movements',
      queryParameters: {'ids': ids.join(','), 'pageSize': 100},
    );
    return items(r).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> detail(String type, String id) async {
    final r = await web(supervisor, 'GET', '/tasks/$type/$id');
    expect(r.statusCode, 200, reason: '${r.data}');
    return (r.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> serverTask(String type, String id) async =>
      ((await detail(type, id))['task'] as Map).cast<String, dynamic>();

  Future<Response<dynamic>> webAction(
    Dio as,
    String type,
    String id,
    String action, {
    Map<String, dynamic> fields = const {},
  }) => web(
    as,
    'POST',
    '/tasks/$id/actions',
    data: {'taskType': type, 'action': action, ...fields},
  );

  Future<String> createTask(Map<String, dynamic> body) async {
    final r = await web(
      supervisor,
      'POST',
      '/tasks',
      data: {'warehouseId': warehouseId, 'assignedTo': operatorId, ...body},
    );
    expect(r.statusCode, 201, reason: '${r.data}');
    return (r.data as Map)['id'] as String;
  }

  /// The id of the follow-up task a finished task created.
  Future<String> followUpOf(String type, String id, String followType) async {
    final events = ((await detail(type, id))['events'] as List).cast<Map>();
    final e = events.firstWhere(
      (e) => e['eventType'] == 'follow_up_created',
      orElse: () => throw TestFailure('no follow-up of $type $id'),
    );
    expect((e['data'] as Map)['taskType'], followType);
    return (e['data'] as Map)['taskId'] as String;
  }

  Iterable<String> movementIdsOf(Map<String, dynamic> result) => [
    for (final e in (result['effects'] as List? ?? const []))
      ...((e as Map)['movementIds'] as List? ?? [e['movementId']])
          .whereType<String>(),
  ];

  // --------------------------------------------------------------- phone --

  Future<SyncRunResult> sync({bool cleanly = true}) async {
    final r = await engine.syncNow(ignoreBackoff: true);
    expect(r.outcome, SyncOutcome.success, reason: '$r');
    if (cleanly) {
      expect(r.rejected, 0, reason: 'an operation was rejected: $r');
      expect(r.conflicts, 0, reason: 'an operation conflicted: $r');
    }
    return r;
  }

  Future<WmsTaskRow> row(String id) =>
      (db.select(db.wmsTasks)..where((t) => t.id.equals(id))).getSingle();

  /// What the app does: sync, `startTask`, `completeTask(result)`, sync.
  /// Returns the locally predicted status and the row after the sync.
  Future<(String, WmsTaskRow)> runOnPhone(
    String id,
    Map<String, dynamic> result, {
    bool start = true,
  }) async {
    await sync();
    final before = await row(id);
    expect(before.assignedTo, operatorId);
    if (start && before.status == TaskStatus.open) await repo.startTask(id);
    await repo.completeTask(id, result: result);
    final predicted = (await row(id)).status;
    expect((await row(id)).syncStatus, EntitySyncStatus.pending);
    await sync();
    final after = await row(id);
    expect(after.syncStatus, EntitySyncStatus.synced, reason: after.status);
    return (predicted, after);
  }

  /// `TaskRunnerContext.initial`: the run a runner starts from after a
  /// rejection (the draft, else the result, else the rejected result kept in
  /// `approval.history[].previousResult`; without effects / signatures).
  Map<String, dynamic> initialRun(WmsTaskRow t) {
    Map<String, dynamic> copy(Map<String, dynamic> m) =>
        (jsonDecode(jsonEncode(m)) as Map).cast<String, dynamic>();
    final draft = t.localDraft;
    if (draft != null) return copy(draft);
    Map<String, dynamic>? previous;
    final history = t.approval?['history'];
    if (history is List) {
      for (final entry in history.reversed) {
        final p = entry is Map ? entry['previousResult'] : null;
        if (p is Map) {
          previous = p.cast<String, dynamic>();
          break;
        }
      }
    }
    final result = t.result ?? previous;
    if (result == null) return {};
    return copy(result)
      ..remove('effects')
      ..remove('exceptions')
      ..remove('signatures')
      ..remove('performedAt');
  }

  /// A second `complete` of a finished task, pushed raw (as a phone with a
  /// stale queue would): the server must answer with the same state and book
  /// nothing again.
  Future<Map<String, dynamic>> pushCompleteAgain(
    String id,
    Map<String, dynamic> result,
  ) async {
    final r = await operatorHttp.post<dynamic>(
      '/api/mobile_sync/push',
      data: {
        'operations': [
          {
            'opId': _uuid.v4(),
            'opType': 'update',
            'entityType': 'wms.task',
            'entityId': id,
            'baseVersion': null,
            'clientTimestamp': DateTime.now().toUtc().toIso8601String(),
            'payload': {
              'action': 'complete',
              'result': {
                'performedAt': DateTime.now().toUtc().toIso8601String(),
                ...result,
              },
            },
          },
        ],
      },
    );
    return (((r.data as Map)['results'] as List).first as Map)
        .cast<String, dynamic>();
  }

  // ----------------------------------------- result shapes of the runners --

  Map<String, dynamic> sign(String role, String name) {
    final s = HandSignature(
      role: role,
      name: name,
      signedAt: DateTime.now().toUtc(),
      strokes: const [
        [
          [10, 20],
          [250, 180],
          [500, 60],
        ],
        [
          [300, 300],
          [320, 310],
        ],
      ],
    );
    expect(s.validate(), isNull);
    return s.toJson();
  }

  Map<String, dynamic> refuse(String role, String name, String reason) {
    final s = HandSignature.refusal(
      role: role,
      name: name,
      signedAt: DateTime.now().toUtc(),
      reason: reason,
    );
    expect(s.validate(), isNull);
    return s.toJson();
  }

  /// `TransportForm._emit` (receiving: seal state; dispatch: seal number,
  /// carrier). Empty optional fields are dropped.
  Map<String, dynamic> transportOf({
    bool dispatch = false,
    bool sealIntact = true,
  }) => {
    'driverName': 'Jan Kierowca',
    'vehiclePlate': 'WX 12345',
    'trailerPlate': 'WX 54321',
    'sealNumber': 'S-${_uuid.v4().substring(0, 5)}',
    'documentNumber':
        '${dispatch ? 'WZ' : 'CMR'}-${_uuid.v4().substring(0, 6)}',
    if (dispatch) 'carrier': 'DPD',
    if (!dispatch) 'sealIntact': sealIntact,
  };

  // `ReceivingRunner._result()`
  Map<String, dynamic> receivingResult({
    required Map<String, dynamic> transport,
    int? pallets,
    List<Map<String, dynamic>> remarks = const [],
    required List<Map<String, dynamic>> signatures,
  }) => {
    'transport': transport,
    'palletsCount': ?pallets,
    'remarks': remarks,
    'signatures': signatures,
  };

  // `QualityRunner._result()` (lines through `TaskResults.qualityLine`)
  Map<String, dynamic> qualityResult(
    List<Map<String, dynamic>> lines, {
    List<Map<String, dynamic>> extras = const [],
  }) => {'lines': lines, 'extras': extras};

  // `PickingRunner._record` + `_result()`
  Map<String, dynamic> pickedLine(
    PlanLine line,
    double picked, {
    String? shortReason,
  }) => {
    'key': line.key,
    'pickedQty': picked,
    'fromLocationId': line.fromLocationId,
    'shortReason': ?shortReason,
  };

  // `PackingRunner` (`_newPackage`, `_addToPackage`, weight, type)
  Map<String, dynamic> newPackage({
    required String type,
    double? weightKg,
    required List<(PlanLine, double)> contents,
  }) => {
    'packageId': newUuid(),
    'sscc': ssccGenerator.next(),
    'type': type,
    'weightKg': ?weightKg,
    'contents': [
      for (final (line, qty) in contents)
        {'key': line.key, 'variantId': line.variantId, 'quantity': qty},
    ],
  };

  // `DispatchRunner._result()`
  Map<String, dynamic> dispatchResult(
    WmsTaskRow t, {
    Set<String> missing = const {},
    required bool documentsHanded,
    required List<Map<String, dynamic>> signatures,
  }) {
    final expected = TaskPlan(t.taskType, t.payload).expectedPackages;
    return {
      'loaded': [
        for (final p in expected)
          if (!missing.contains(p.packageId)) p.packageId,
      ],
      'missing': [
        for (final p in expected)
          if (missing.contains(p.packageId)) p.packageId,
      ],
      'transport': transportOf(dispatch: true),
      'checklist': {'documentsHanded': documentsHanded},
      'signatures': signatures,
    };
  }

  // `TransferRunner._result()`
  Map<String, dynamic> transferResult(
    Map<String, double> moved, {
    String? palletCode,
    String? actualTo,
  }) => {
    'lines': [
      for (final e in moved.entries) {'key': e.key, 'movedQty': e.value},
    ],
    'palletCode': ?palletCode,
    'actualToLocationId': ?actualTo,
  };

  PlanLine planLine(WmsTaskRow t, String variantId) => TaskPlan(
    t.taskType,
    t.payload,
  ).lines.firstWhere((l) => l.variantId == variantId);

  // --------------------------------------------------------------- setup --

  setUpAll(() async {
    operatorToken = await _login('operator@acme.com', 'Demo-Wms-2026!');
    operatorId = _subject(operatorToken);
    operatorHttp = client(operatorToken);
    final supervisorToken = await _login(
      'supervisor@acme.com',
      'Demo-Wms-2026!',
    );
    supervisorId = _subject(supervisorToken);
    supervisor = client(supervisorToken);
    final adminToken = await _login('admin@acme.com', 'secret');
    adminId = _subject(adminToken);
    admin = client(adminToken);

    warehouseId = await ensure(
      '/api/wms/warehouses',
      {'search': 'E2E-WMS', 'pageSize': 100},
      (w) => w['code'] == 'E2E-WMS',
      {'name': 'E2E tasks warehouse', 'code': 'E2E-WMS', 'isActive': true},
    );
    for (final (code, type) in [
      ('E2E-STG', 'staging'),
      ('E2E-A1', 'bin'),
      ('E2E-A2', 'bin'),
      ('E2E-B1', 'bin'),
      ('E2E-PICK', 'staging'),
      ('E2E-OUT', 'dock'),
      ('E2E-Q', 'bin'),
    ]) {
      loc[code] = await ensure(
        '/api/wms/locations',
        {'warehouseId': warehouseId, 'pageSize': 100},
        (l) => l['code'] == code,
        {
          'warehouseId': warehouseId,
          'code': code,
          'type': type,
          'isActive': true,
        },
      );
    }
    final variants =
        items(
          await web(supervisor, 'GET', '/lookups/variants?pageSize=100'),
        ).cast<Map>().where((v) {
          final sku = '${v['sku']}';
          return RegExp(r'^[A-Z]').hasMatch(sku) && !sku.startsWith('SERV');
        }).toList();
    expect(variants.length, greaterThanOrEqualTo(2));
    vA = variants[0]['id'] as String;
    vB = variants[1]['id'] as String;
    await receiveStock('E2E-A1', vA, 40);
    await receiveStock('E2E-A1', vB, 40);
    await receiveStock('E2E-A2', vA, 20);

    db = OfflineDatabase(NativeDatabase.memory());
    engine = SyncEngine(
      database: db,
      api: HttpSyncApi.create(
        baseUrl: _url!,
        tokenProvider: () async => operatorToken,
        timeout: const Duration(seconds: 90),
      ),
      handlers: wmsHandlers(db),
      pullPageSize: 200,
      maxPullPages: 200,
    );
    repo = WmsRepository(db);
  });

  tearDownAll(() async {
    await engine.dispose();
    await db.close();
  });

  // ---------------------------------------------------------------- tests --

  test('pull: the operator gets only own tasks, a manager gets all', () async {
    final others = await createTask({
      'taskType': 'transfer',
      'unit': 'item',
      'fromLocationId': loc['E2E-A1'],
      'toLocationId': loc['E2E-B1'],
      'lines': [
        {'variantId': vA, 'quantity': 1},
      ],
      'assignedTo': supervisorId,
    });
    final unassigned = await createTask({
      'taskType': 'transfer',
      'unit': 'item',
      'fromLocationId': loc['E2E-A1'],
      'toLocationId': loc['E2E-B1'],
      'lines': [
        {'variantId': vA, 'quantity': 1},
      ],
      'assignedTo': null,
    });
    final mine = await createTask({
      'taskType': 'transfer',
      'unit': 'item',
      'fromLocationId': loc['E2E-A1'],
      'toLocationId': loc['E2E-B1'],
      'lines': [
        {'variantId': vA, 'quantity': 1},
      ],
    });
    await sync();
    final all = await db.select(db.wmsTasks).get();
    expect(all.map((t) => t.id), contains(mine));
    expect(all.map((t) => t.id), isNot(contains(others)));
    expect(all.map((t) => t.id), isNot(contains(unassigned)));
    // Everything else on the phone is a task handed over FROM the operator
    // (earlier runs of this test do that at the end): the row arrives with the
    // new owner so that the queue drops it. Check a sample in the history.
    final foreign = all.where((t) => t.assignedTo != operatorId).toList();
    for (final t in foreign.take(5)) {
      final events = ((await detail(t.taskType, t.id))['events'] as List)
          .cast<Map>();
      expect(
        events.any(
          (e) =>
              e['eventType'] == 'assigned' &&
              (e['data'] as Map)['from'] == operatorId,
        ),
        isTrue,
        reason:
            'the operator pull returned ${t.reference} (assigned to '
            '${t.assignedTo}) that was never theirs',
      );
    }

    // A manager (wms_ops.manage) pulls everything.
    for (final http in [supervisor, admin]) {
      final ids = <String>{};
      String? cursor;
      for (var i = 0; i < 100; i++) {
        final r = await http.get<dynamic>(
          '/api/mobile_sync/pull',
          queryParameters: {
            'entityType': 'wms.task',
            'limit': 200,
            'since': ?cursor,
          },
        );
        expect(r.statusCode, 200, reason: '${r.data}');
        ids.addAll(items(r).map((e) => (e as Map)['id'] as String));
        cursor = (r.data as Map)['nextCursor'] as String?;
        if ((r.data as Map)['hasMore'] != true) break;
      }
      expect(ids, containsAll([others, unassigned, mine]));
    }

    // Handing the task over to somebody else: the phone learns it (the row
    // changes owner, so the queue of the operator drops it).
    final re = await webAction(
      supervisor,
      'transfer',
      mine,
      'assign',
      fields: {'assignedTo': supervisorId},
    );
    expect(re.statusCode, 200, reason: '${re.data}');
    await sync();
    expect((await row(mine)).assignedTo, supervisorId);
    final queue = await WmsQueries(db).loadWorkItems(operatorId);
    expect(queue.map((i) => i.id), isNot(contains(mine)));
    for (final id in [others, unassigned, mine]) {
      await webAction(supervisor, 'transfer', id, 'cancel');
    }
  });

  test(
    'transfer (item): partial move offline, one sync, booked once',
    () async {
      final id = await createTask({
        'taskType': 'transfer',
        'unit': 'item',
        'fromLocationId': loc['E2E-A1'],
        'toLocationId': loc['E2E-B1'],
        'lines': [
          {'variantId': vA, 'quantity': 3},
        ],
        'priority': 1,
      });
      final fromBefore = await onHand('E2E-A1', vA);
      final toBefore = await onHand('E2E-B1', vA);
      // movedQty 2 of 3 (partial is allowed for items), actualToLocationId =
      // the scanned target (the app only lets the planned one through).
      final (predicted, t) = await runOnPhone(
        id,
        transferResult({'l1': 2}, actualTo: loc['E2E-B1']),
      );
      expect(predicted, TaskStatus.done);
      expect(t.status, TaskStatus.done);
      expect(t.approval, isNull);
      final effects = t.result!['effects'] as List;
      expect(effects, hasLength(1));
      expect(t.result!['effectsState'], 'applied');
      expect(await onHand('E2E-A1', vA), fromBefore - 2);
      expect(await onHand('E2E-B1', vA), toBefore + 2);

      final server = await serverTask('transfer', id);
      expect(server['status'], 'done');
      expect(server['performedBy'], operatorId);
      final mv = await movements(movementIdsOf(t.result!));
      expect(mv, hasLength(1));
      expect(mv.single['type'], 'transfer');
      expect(_num(mv.single['quantity']), 2);
      expect(mv.single['location_from_id'], loc['E2E-A1']);
      expect(mv.single['location_to_id'], loc['E2E-B1']);
      expect(mv.single['performed_by'], operatorId);

      // Repeated sync and a repeated complete change nothing.
      await sync();
      final again = await pushCompleteAgain(id, transferResult({'l1': 2}));
      expect(again['status'], 'applied', reason: '$again');
      expect(await onHand('E2E-B1', vA), toBefore + 2);
      expect(await onHand('E2E-A1', vA), fromBefore - 2);
      final mv2 = await movements(movementIdsOf(t.result!));
      expect(mv2, hasLength(1));
      await sync();
      expect((await row(id)).result!['effects'], hasLength(1));
    },
  );

  test('transfer (pallet) with approval: reject -> corrected -> approve, '
      'stock moves only after the approval', () async {
    final palletCode = 'PAL-${_uuid.v4().substring(0, 6).toUpperCase()}';
    final id = await createTask({
      'taskType': 'transfer',
      'unit': 'pallet',
      'palletCode': palletCode,
      'fromLocationId': loc['E2E-A1'],
      'toLocationId': loc['E2E-Q'],
      'lines': [
        {'variantId': vA, 'quantity': 2},
        {'variantId': vB, 'quantity': 3},
      ],
      'requireApproval': true,
    });
    final qBeforeA = await onHand('E2E-Q', vA);
    final qBeforeB = await onHand('E2E-Q', vB);
    final moved = {'l1': 2.0, 'l2': 3.0};
    final (predicted, t) = await runOnPhone(
      id,
      transferResult(moved, palletCode: palletCode, actualTo: loc['E2E-Q']),
    );
    expect(predicted, TaskStatus.awaitingApproval);
    expect(t.status, TaskStatus.awaitingApproval);
    expect(t.approval!['reason'], ApprovalReason.restrictedZone);
    expect(await onHand('E2E-Q', vA), qBeforeA, reason: 'no move before OK');

    final rejected = await webAction(
      supervisor,
      'transfer',
      id,
      'reject',
      fields: {'comment': 'Sprawdź kod palety'},
    );
    expect(rejected.statusCode, 200, reason: '${rejected.data}');
    await sync();
    var back = await row(id);
    expect(back.status, TaskStatus.inProgress);
    expect(back.approval!['decision'], 'rejected');
    expect(back.approval!['comment'], 'Sprawdź kod palety');
    final initial = initialRun(back);
    expect(initial['palletCode'], palletCode, reason: '${back.approval}');
    expect((initial['lines'] as List).map((l) => (l as Map)['movedQty']), [
      2,
      3,
    ]);
    expect(initial['actualToLocationId'], loc['E2E-Q']);
    expect(initial.containsKey('effects'), isFalse);

    await repo.completeTask(
      id,
      result: transferResult(
        moved,
        palletCode: palletCode,
        actualTo: loc['E2E-Q'],
      ),
    );
    await sync();
    back = await row(id);
    expect(back.status, TaskStatus.awaitingApproval);
    expect(await onHand('E2E-Q', vA), qBeforeA);

    final approved = await webAction(
      admin,
      'transfer',
      id,
      'approve',
      fields: {'comment': 'OK'},
    );
    expect(approved.statusCode, 200, reason: '${approved.data}');
    expect(await onHand('E2E-Q', vA), qBeforeA + 2);
    expect(await onHand('E2E-Q', vB), qBeforeB + 3);
    final replay = await webAction(admin, 'transfer', id, 'approve');
    expect(replay.statusCode, 200, reason: '${replay.data}');
    expect(await onHand('E2E-Q', vA), qBeforeA + 2, reason: 'approve twice');
    await sync();
    back = await row(id);
    expect(back.status, TaskStatus.done);
    expect(back.approval!['decision'], 'approved');
    expect(back.approval!['decidedBy'], adminId);
    expect(back.result!['effects'], hasLength(2));
    final server = await serverTask('transfer', id);
    expect(server['performedBy'], operatorId);
    expect(server['performedBy'], isNot(adminId));
  });

  test('receiving (clean) -> quality: discrepancy rejected, recounted, '
      'approved; stock booked by OM', () async {
    final asn = await newAsn([(vA, 6), (vB, 4)]);
    final asnNumber = (await asnInfo(asn))['number'];
    final rcId = await createTask({
      'taskType': 'receiving',
      'asnId': asn,
      'stagingLocationId': loc['E2E-STG'],
      'expectedPallets': 2,
      'carrier': 'DB Schenker',
    });
    final (predicted, rc) = await runOnPhone(
      rcId,
      receivingResult(
        transport: transportOf(),
        pallets: 2,
        remarks: const [
          {'code': 'other', 'text': 'Folia lekko naddarta'},
        ],
        signatures: [
          sign(SignatureRole.receiver, 'Operator E2E'),
          sign(SignatureRole.driver, 'Jan Kierowca'),
        ],
      ),
    );
    expect(predicted, TaskStatus.done);
    expect(rc.status, TaskStatus.done);
    expect(rc.approval, isNull);
    final rcServer = await detail('receiving', rcId);
    final signatures =
        ((rcServer['task'] as Map)['result'] as Map)['signatures'] as List;
    expect(
      signatures.every((s) => ((s as Map)['strokes'] as List).isNotEmpty),
      isTrue,
      reason: 'the web keeps the full signatures',
    );
    expect(
      (rc.result!['signatures'] as List).every(
        (s) => !(s as Map).containsKey('strokes'),
      ),
      isTrue,
      reason: 'the phone never gets the strokes back',
    );

    // quality follow-up: unassigned, same ASN, lines from the ASN
    final qcId = await followUpOf('receiving', rcId, 'quality');
    final qcServer = await serverTask('quality', qcId);
    expect(qcServer['status'], 'open');
    expect(qcServer['assignedTo'], isNull);
    expect(qcServer['parentTaskId'], rcId);
    expect(qcServer['sourceRef'], asnNumber);
    final assign = await webAction(
      supervisor,
      'quality',
      qcId,
      'assign',
      fields: {'assignedTo': operatorId},
    );
    expect(assign.statusCode, 200, reason: '${assign.data}');
    await sync();
    var qc = await row(qcId);
    expect(qc.parentTaskId, rcId);
    final lineA = planLine(qc, vA);
    final lineB = planLine(qc, vB);
    expect([lineA.quantity, lineB.quantity], [6, 4]);

    final stgA = await onHand('E2E-STG', vA);
    final stgB = await onHand('E2E-STG', vB);
    // First count: B one piece rejected (partial -> stays `passed`) and an
    // item outside the ASN => discrepancy.
    final (predictedQc, awaiting) = await runOnPhone(
      qcId,
      qualityResult(
        [
          TaskResults.qualityLine(key: lineA.key, counted: 6),
          TaskResults.qualityLine(
            key: lineB.key,
            counted: 4,
            rejected: 1,
            rejectionReason: 'zgnieciony karton',
          ),
        ],
        extras: [
          {'variantId': vA, 'quantity': 1.0},
        ],
      ),
    );
    expect(predictedQc, TaskStatus.awaitingApproval);
    expect(awaiting.status, TaskStatus.awaitingApproval);
    expect(awaiting.approval!['reason'], ApprovalReason.discrepancy);
    expect(await onHand('E2E-STG', vA), stgA, reason: 'nothing before OK');

    final rej = await webAction(
      supervisor,
      'quality',
      qcId,
      'reject',
      fields: {'comment': 'Obca paczka nie należy do tej dostawy'},
    );
    expect(rej.statusCode, 200, reason: '${rej.data}');
    await sync();
    qc = await row(qcId);
    expect(qc.status, TaskStatus.inProgress);
    expect(qc.result, isNull);
    final initial = initialRun(qc);
    final initialLines = (initial['lines'] as List).cast<Map>();
    expect(initialLines, hasLength(2));
    expect(initialLines[1]['rejectedQty'], 1);
    expect(initialLines[1]['rejectionReason'], 'zgnieciony karton');
    expect((initial['extras'] as List), hasLength(1));

    // Recount without the extra item; the rejected piece remains.
    await repo.completeTask(
      qcId,
      result: qualityResult([
        TaskResults.qualityLine(key: lineA.key, counted: 6),
        TaskResults.qualityLine(
          key: lineB.key,
          counted: 4,
          rejected: 1,
          rejectionReason: 'zgnieciony karton',
        ),
      ]),
    );
    await sync();
    expect((await row(qcId)).status, TaskStatus.awaitingApproval);

    final ok = await webAction(
      admin,
      'quality',
      qcId,
      'approve',
      fields: {'disposition': 'accept_actual', 'comment': 'przyjmuję'},
    );
    expect(ok.statusCode, 200, reason: '${ok.data}');
    expect(await onHand('E2E-STG', vA), stgA + 6);
    expect(await onHand('E2E-STG', vB), stgB + 3, reason: '4 counted - 1 rej.');
    final info = await asnInfo(asn);
    final asnLines = (info['lines'] as List).cast<Map>();
    expect(
      {for (final l in asnLines) l['variantId']: _num(l['receivedQty'])},
      {vA: 6, vB: 3},
    );
    expect(asnLines.every((l) => l['qcStatus'] == 'passed'), isTrue);

    await sync();
    qc = await row(qcId);
    expect(qc.status, TaskStatus.done);
    expect(qc.approval!['disposition'], 'accept_actual');
    final effects = (qc.result!['effects'] as List).cast<Map>();
    expect(effects, hasLength(2));
    final mv = await movements(movementIdsOf(qc.result!));
    expect(mv.map((m) => _num(m['quantity'])).toList()..sort(), [3, 6]);
    expect(mv.every((m) => m['location_to_id'] == loc['E2E-STG']), isTrue);
    expect(mv.every((m) => m['performed_by'] == operatorId), isTrue);

    // approving again / a stale complete: same state, no second receipt
    final again = await webAction(admin, 'quality', qcId, 'approve');
    expect(again.statusCode, 200, reason: '${again.data}');
    final stale = await pushCompleteAgain(
      qcId,
      qualityResult([
        TaskResults.qualityLine(key: lineA.key, counted: 6),
        TaskResults.qualityLine(
          key: lineB.key,
          counted: 4,
          rejected: 1,
          rejectionReason: 'zgnieciony karton',
        ),
      ]),
    );
    expect(stale['status'], 'applied', reason: '$stale');
    expect(await onHand('E2E-STG', vA), stgA + 6);
    expect(await onHand('E2E-STG', vB), stgB + 3);
    expect((await movements(movementIdsOf(qc.result!))), hasLength(2));
  });

  test('quality: inconsistent quantities are refused (422), a clean count '
      'completes at once', () async {
    final asn = await newAsn([(vB, 3)]);
    final qcId = await createTask({
      'taskType': 'quality',
      'asnId': asn,
      'stagingLocationId': loc['E2E-STG'],
    });
    await sync();
    final qc = await row(qcId);
    final line = planLine(qc, vB);
    await repo.startTask(qcId);
    await sync();

    // The app refuses these locally (TaskRules); a stale / foreign client
    // pushing them raw gets VALIDATION_ERROR from the server, nothing booked.
    for (final bad in [
      // accepted + rejected != counted
      {
        'key': line.key,
        'countedQty': 3,
        'acceptedQty': 3,
        'rejectedQty': 1,
        'qcStatus': 'passed',
        'rejectionReason': 'x',
      },
      // `failed` with accepted pieces
      {
        'key': line.key,
        'countedQty': 3,
        'acceptedQty': 2,
        'rejectedQty': 1,
        'qcStatus': 'failed',
        'rejectionReason': 'x',
      },
      // rejected pieces without a reason
      {
        'key': line.key,
        'countedQty': 3,
        'acceptedQty': 2,
        'rejectedQty': 1,
        'qcStatus': 'passed',
      },
    ]) {
      final r = await pushCompleteAgain(qcId, {
        'lines': [bad],
      });
      expect(r['status'], 'rejected', reason: '$bad -> $r');
      expect((r['error'] as Map)['code'], 'VALIDATION_ERROR');
    }
    expect((await serverTask('quality', qcId))['status'], 'in_progress');

    final stg = await onHand('E2E-STG', vB);
    final (predicted, t) = await runOnPhone(
      qcId,
      qualityResult([TaskResults.qualityLine(key: line.key, counted: 3)]),
    );
    expect(predicted, TaskStatus.done);
    expect(t.status, TaskStatus.done);
    expect(t.approval, isNull);
    expect(await onHand('E2E-STG', vB), stg + 3);
    final effects = (t.result!['effects'] as List).cast<Map>();
    expect(effects, hasLength(1));
    expect(effects.single['putawayTaskIds'], isNotEmpty);
  });

  test('receiving with damage, broken seal and a refusing driver: '
      'awaiting -> rejected -> re-signed -> approved', () async {
    final asn = await newAsn([(vA, 2)]);
    final id = await createTask({
      'taskType': 'receiving',
      'asnId': asn,
      'stagingLocationId': loc['E2E-STG'],
      'autoFollowUp': false,
    });
    final transport = transportOf(sealIntact: false);
    final remarks = [
      {'code': 'damage', 'text': 'Uszkodzona paleta'},
    ];
    final (predicted, t) = await runOnPhone(
      id,
      receivingResult(
        transport: transport,
        remarks: remarks,
        signatures: [
          sign(SignatureRole.receiver, 'Operator E2E'),
          refuse(SignatureRole.driver, 'Jan Kierowca', 'Spieszy się'),
        ],
      ),
    );
    expect(predicted, TaskStatus.awaitingApproval);
    expect(t.status, TaskStatus.awaitingApproval);
    expect(t.approval!['reason'], ApprovalReason.damage);
    expect(
      t.approval!['reasons'],
      containsAll([
        ApprovalReason.damage,
        ApprovalReason.sealBroken,
        ApprovalReason.driverRefused,
      ]),
    );
    final refusal = (t.result!['signatures'] as List).cast<Map>().firstWhere(
      (s) => s['role'] == 'driver',
    );
    expect(refusal['refused'], true);
    expect(refusal['refusalReason'], 'Spieszy się');

    final rej = await webAction(
      supervisor,
      'receiving',
      id,
      'reject',
      fields: {'comment': 'Kierowca musi się podpisać'},
    );
    expect(rej.statusCode, 200, reason: '${rej.data}');
    await sync();
    final back = await row(id);
    expect(back.status, TaskStatus.inProgress);
    expect(back.result, isNull);
    expect(back.approval!['decision'], 'rejected');
    final initial = initialRun(back);
    expect((initial['transport'] as Map)['driverName'], 'Jan Kierowca');
    expect((initial['transport'] as Map)['sealIntact'], false);
    expect((initial['remarks'] as List), hasLength(1));
    expect(
      initial.containsKey('signatures'),
      isFalse,
      reason: 'the strokes are not returned: both have to sign again',
    );

    // The same run, now the driver signs (the seal is still broken).
    await repo.completeTask(
      id,
      result: receivingResult(
        transport: initial['transport'] as Map<String, dynamic>,
        pallets: initial['palletsCount'] as int?,
        remarks: (initial['remarks'] as List).cast<Map<String, dynamic>>(),
        signatures: [
          sign(SignatureRole.receiver, 'Operator E2E'),
          sign(SignatureRole.driver, 'Jan Kierowca'),
        ],
      ),
    );
    await sync();
    expect((await row(id)).approval!['reason'], ApprovalReason.damage);
    expect((await row(id)).status, TaskStatus.awaitingApproval);

    final ok = await webAction(
      admin,
      'receiving',
      id,
      'approve',
      fields: {'comment': 'przyjęte z adnotacją'},
    );
    expect(ok.statusCode, 200, reason: '${ok.data}');
    await sync();
    final done = await row(id);
    expect(done.status, TaskStatus.done);
    expect(done.approval!['decidedBy'], adminId);
    final server = await detail('receiving', id);
    expect((server['task'] as Map)['performedBy'], operatorId);
    expect(
      (server['events'] as List).any(
        (e) => (e as Map)['eventType'] == 'follow_up_created',
      ),
      isFalse,
      reason: 'autoFollowUp=false creates no quality task',
    );
  });

  test('picking -> packing -> dispatch: ledger and chain', () async {
    final pickA = await onHand('E2E-PICK', vA);
    final pickB = await onHand('E2E-PICK', vB);
    final a1A = await onHand('E2E-A1', vA);
    final a1B = await onHand('E2E-A1', vB);
    final outA = await onHand('E2E-OUT', vA);
    final outB = await onHand('E2E-OUT', vB);

    // ---- picking (full) ----
    final pkId = await createTask({
      'taskType': 'picking',
      'pickToLocationId': loc['E2E-PICK'],
      'outboundLocationId': loc['E2E-OUT'],
      'lines': [
        {'variantId': vA, 'quantity': 5, 'fromLocationId': loc['E2E-A1']},
        {'variantId': vB, 'quantity': 2, 'fromLocationId': loc['E2E-A1']},
      ],
    });
    await sync();
    var pk = await row(pkId);
    final plan = TaskPlan(pk.taskType, pk.payload);
    final (predictedPk, pkDone) = await runOnPhone(pkId, {
      'lines': [for (final l in plan.lines) pickedLine(l, l.quantity)],
    });
    expect(predictedPk, TaskStatus.done);
    expect(pkDone.status, TaskStatus.done);
    expect(pkDone.approval, isNull);
    expect(
      (pkDone.result!['effects'] as List).where(
        (e) => (e as Map)['kind'] == 'pick',
      ),
      hasLength(2),
    );
    expect(await onHand('E2E-A1', vA), a1A - 5);
    expect(await onHand('E2E-A1', vB), a1B - 2);
    expect(await onHand('E2E-PICK', vA), pickA + 5);
    expect(await onHand('E2E-PICK', vB), pickB + 2);
    final pickMoves = await movements(movementIdsOf(pkDone.result!));
    expect(pickMoves, hasLength(2));
    expect(
      pickMoves.every(
        (m) =>
            m['location_from_id'] == loc['E2E-A1'] &&
            m['location_to_id'] == loc['E2E-PICK'],
      ),
      isTrue,
    );
    expect(pickMoves.every((m) => m['performed_by'] == operatorId), isTrue);
    // stale complete again: nothing is picked twice
    final pkAgain = await pushCompleteAgain(pkId, {
      'lines': [for (final l in plan.lines) pickedLine(l, l.quantity)],
    });
    expect(pkAgain['status'], 'applied', reason: '$pkAgain');
    expect(await onHand('E2E-PICK', vA), pickA + 5);

    // ---- packing (follow-up of the picking) ----
    final pcId = await followUpOf('picking', pkId, 'packing');
    final pcServer = await serverTask('packing', pcId);
    expect(pcServer['parentTaskId'], pkId);
    expect(pcServer['assignedTo'], isNull);
    expect(
      (await webAction(
        supervisor,
        'packing',
        pcId,
        'assign',
        fields: {'assignedTo': operatorId},
      )).statusCode,
      200,
    );
    await sync();
    final pc = await row(pcId);
    final packPlan = TaskPlan(pc.taskType, pc.payload);
    expect(packPlan.packFromLocationId, loc['E2E-PICK']);
    expect(packPlan.outboundLocationId, loc['E2E-OUT']);
    final pA = packPlan.lines.firstWhere((l) => l.variantId == vA);
    final pB = packPlan.lines.firstWhere((l) => l.variantId == vB);
    final pkg1 = newPackage(
      type: PackageType.carton,
      weightKg: 4.5,
      contents: [(pA, 3), (pB, 2)],
    );
    final pkg2 = newPackage(type: PackageType.pallet, contents: [(pA, 2)]);
    expect(Sscc.isValid(pkg1['sscc'] as String), isTrue);
    final (predictedPc, pcDone) = await runOnPhone(pcId, {
      'packages': [pkg1, pkg2],
    });
    expect(predictedPc, TaskStatus.done);
    expect(pcDone.status, TaskStatus.done, reason: '${pcDone.approval}');
    expect(await onHand('E2E-OUT', vA), outA + 5);
    expect(await onHand('E2E-OUT', vB), outB + 2);
    expect(await onHand('E2E-PICK', vA), pickA);
    final packed = (pcDone.result!['packages'] as List).cast<Map>();
    expect(packed.map((p) => p['sscc']), [pkg1['sscc'], pkg2['sscc']]);
    expect((packed.first['contents'] as List).first['variantId'], vA);
    final packMoves = await movements(movementIdsOf(pcDone.result!));
    expect(packMoves.map((m) => m['type']).toSet(), {'pack'});
    expect(
      packMoves.every(
        (m) =>
            m['location_from_id'] == loc['E2E-PICK'] &&
            m['location_to_id'] == loc['E2E-OUT'],
      ),
      isTrue,
    );

    // ---- dispatch (created in the wizard from the ready packages) ----
    final ready = items(
      await web(
        supervisor,
        'GET',
        '/lookups/packages?warehouseId=$warehouseId&pageSize=100',
      ),
    ).cast<Map>();
    final readyIds = ready.map((p) => p['packageId']).toList();
    expect(readyIds, containsAll([pkg1['packageId'], pkg2['packageId']]));
    final dsId = await createTask({
      'taskType': 'dispatch',
      'carrier': 'DPD',
      'expectedPackages': [
        {'packageId': pkg1['packageId']},
        {'packageId': pkg2['packageId']},
      ],
    });
    await sync();
    final ds = await row(dsId);
    final expected = TaskPlan(ds.taskType, ds.payload).expectedPackages;
    expect(expected.map((p) => p.sscc), [pkg1['sscc'], pkg2['sscc']]);
    expect(expected.every((p) => p.packingTaskId == pcId), isTrue);
    final loadedResult = dispatchResult(
      ds,
      documentsHanded: true,
      signatures: [
        sign(SignatureRole.driver, 'Jan Kierowca'),
        sign(SignatureRole.loader, 'Operator E2E'),
      ],
    );
    final (predictedDs, dsDone) = await runOnPhone(dsId, loadedResult);
    expect(predictedDs, TaskStatus.done);
    expect(dsDone.status, TaskStatus.done, reason: '${dsDone.approval}');
    expect(dsDone.result!['missing'], isEmpty);
    expect(await onHand('E2E-OUT', vA), outA, reason: 'goods left the dock');
    expect(await onHand('E2E-OUT', vB), outB);
    final shipMoves = await movements(movementIdsOf(dsDone.result!));
    expect(shipMoves, hasLength(3), reason: 'one per package content line');
    expect(shipMoves.map((m) => m['type']).toSet(), {'adjust'});
    expect(shipMoves.map((m) => _num(m['quantity']).abs()).toList()..sort(), [
      2,
      2,
      3,
    ]);
    expect(shipMoves.every((m) => _num(m['quantity']) < 0), isTrue);
    expect(shipMoves.every((m) => m['reason_code'] == 'SHIPPED'), isTrue);
    final again = await pushCompleteAgain(dsId, loadedResult);
    expect(again['status'], 'applied', reason: '$again');
    expect(await onHand('E2E-OUT', vA), outA);
    expect(await movements(movementIdsOf(dsDone.result!)), hasLength(3));
    // the packages are no longer offered for another dispatch
    final readyAfter = items(
      await web(
        supervisor,
        'GET',
        '/lookups/packages?warehouseId=$warehouseId&pageSize=100',
      ),
    ).cast<Map>().map((p) => p['packageId']);
    expect(readyAfter, isNot(contains(pkg1['packageId'])));
  });

  test('picking short: awaiting_approval (short_pick), approved, picked '
      'quantity moved once', () async {
    final id = await createTask({
      'taskType': 'picking',
      'pickToLocationId': loc['E2E-PICK'],
      'lines': [
        {'variantId': vB, 'quantity': 6, 'fromLocationId': loc['E2E-A1']},
      ],
      'autoFollowUp': false,
    });
    await sync();
    final pk = await row(id);
    final line = TaskPlan(pk.taskType, pk.payload).lines.single;
    final before = await onHand('E2E-PICK', vB);
    final (predicted, t) = await runOnPhone(id, {
      'lines': [pickedLine(line, 4, shortReason: ShortReason.missingStock)],
    });
    expect(predicted, TaskStatus.awaitingApproval);
    expect(t.status, TaskStatus.awaitingApproval);
    expect(t.approval!['reason'], ApprovalReason.shortPick);
    expect(await onHand('E2E-PICK', vB), before);
    final ok = await webAction(supervisor, 'picking', id, 'approve');
    expect(ok.statusCode, 200, reason: '${ok.data}');
    expect(await onHand('E2E-PICK', vB), before + 4);
    expect(
      (await webAction(supervisor, 'picking', id, 'approve')).statusCode,
      200,
    );
    expect(await onHand('E2E-PICK', vB), before + 4, reason: 'approve twice');
    await sync();
    final done = await row(id);
    expect(done.status, TaskStatus.done);
    expect(done.result!['effects'], hasLength(1));
    expect((await serverTask('picking', id))['performedBy'], operatorId);
  });

  test('packing + dispatch where the driver refuses to sign: driver_refused, '
      'approved, goods leave once', () async {
    final out = await onHand('E2E-OUT', vA);
    final a2 = await onHand('E2E-A2', vA);
    final pcId = await createTask({
      'taskType': 'packing',
      'packFromLocationId': loc['E2E-A2'],
      'outboundLocationId': loc['E2E-OUT'],
      'lines': [
        {'variantId': vA, 'quantity': 2},
      ],
    });
    await sync();
    final pc = await row(pcId);
    final line = TaskPlan(pc.taskType, pc.payload).lines.single;
    final pkg = newPackage(type: PackageType.carton, contents: [(line, 2)]);
    final (_, pcDone) = await runOnPhone(pcId, {
      'packages': [pkg],
    });
    expect(pcDone.status, TaskStatus.done, reason: '${pcDone.approval}');
    expect(await onHand('E2E-A2', vA), a2 - 2);
    expect(await onHand('E2E-OUT', vA), out + 2);

    final dsId = await createTask({
      'taskType': 'dispatch',
      'expectedPackages': [
        {'packageId': pkg['packageId']},
      ],
    });
    await sync();
    final ds = await row(dsId);
    final result = dispatchResult(
      ds,
      documentsHanded: true,
      signatures: [
        refuse(SignatureRole.driver, 'Jan Kierowca', 'Odmówił podpisu'),
        sign(SignatureRole.loader, 'Operator E2E'),
      ],
    );
    final (predicted, t) = await runOnPhone(dsId, result);
    expect(predicted, TaskStatus.awaitingApproval);
    expect(t.status, TaskStatus.awaitingApproval);
    expect(
      TaskRules.approvalReason(ds.taskType, ds.payload, result),
      t.approval!['reason'],
      reason: 'the phone predicts the reason the server sets',
    );
    expect(t.approval!['reason'], ApprovalReason.driverRefused);
    expect(await onHand('E2E-OUT', vA), out + 2, reason: 'nothing shipped yet');

    final ok = await webAction(
      admin,
      'dispatch',
      dsId,
      'approve',
      fields: {'comment': 'Zgoda'},
    );
    expect(ok.statusCode, 200, reason: '${ok.data}');
    expect(await onHand('E2E-OUT', vA), out);
    expect(
      (await webAction(admin, 'dispatch', dsId, 'approve')).statusCode,
      200,
    );
    expect(await onHand('E2E-OUT', vA), out, reason: 'approve twice');
    await sync();
    final done = await row(dsId);
    expect(done.status, TaskStatus.done);
    expect(done.approval!['decidedBy'], adminId);
    final mv = await movements(movementIdsOf(done.result!));
    expect(mv, hasLength(1));
    expect(_num(mv.single['quantity']), -2);
  });
}
