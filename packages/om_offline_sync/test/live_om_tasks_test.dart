// Live check of the universal tasks (`wms.task`) against a running Open
// Mercato with `wms`, `wms_ops` and `mobile_sync`. Skipped unless OM_LIVE_URL
// is set:
//
//   OM_LIVE_URL=http://localhost:3000 dart test test/live_om_tasks_test.dart
//
// Needs the accounts operator@acme.com / supervisor@acme.com (password
// `Demo-Wms-2026!`) and admin@acme.com (`secret`), plus the warehouse
// MSYNC-TASKS with stock in MSYNC-T-A1 (both made by
// `node test/live/wms-tasks-check.mjs` of the repo mercato-mobile-sync).
//
// The "phone" is the real Flutter sync client (SyncEngine + WmsRepository on
// an in-memory database); the supervisor works through the web API.
@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:test/test.dart';

final _url = Platform.environment['OM_LIVE_URL'];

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

void main() {
  if (_url == null) {
    test('live wms.task checks', () {}, skip: 'set OM_LIVE_URL');
    return;
  }

  late String operatorToken;
  late String operatorId;
  late Dio supervisor;
  late Dio admin;
  late OfflineDatabase db;
  late SyncEngine engine;
  late WmsRepository repo;
  late String warehouseId;
  late String fromId;
  late String toId;
  late String variantId;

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

  setUpAll(() async {
    operatorToken = await _login('operator@acme.com', 'Demo-Wms-2026!');
    operatorId = _subject(operatorToken);
    supervisor = client(await _login('supervisor@acme.com', 'Demo-Wms-2026!'));
    admin = client(await _login('admin@acme.com', 'secret'));
    final wh =
        items(
          await admin.get<dynamic>(
            '/api/wms/warehouses',
            queryParameters: {'search': 'MSYNC-TASKS', 'pageSize': 100},
          ),
        ).cast<Map>().firstWhere(
          (w) => w['code'] == 'MSYNC-TASKS',
          orElse: () => throw TestFailure('run wms-tasks-check.mjs first'),
        );
    warehouseId = wh['id'] as String;
    final locations = items(
      await admin.get<dynamic>(
        '/api/wms/locations',
        queryParameters: {'warehouseId': warehouseId, 'pageSize': 100},
      ),
    ).cast<Map>();
    String loc(String code) =>
        locations.firstWhere((l) => l['code'] == code)['id'] as String;
    fromId = loc('MSYNC-T-A1');
    toId = loc('MSYNC-T-B1');
    final balances = items(
      await admin.get<dynamic>(
        '/api/wms/inventory/balances',
        queryParameters: {
          'warehouseId': warehouseId,
          'locationId': fromId,
          'pageSize': 100,
        },
      ),
    ).cast<Map>();
    final stocked = balances.firstWhere(
      (b) =>
          num.parse('${b['quantity_on_hand'] ?? b['quantityOnHand'] ?? 0}') >=
          5,
      orElse: () => throw TestFailure('no stock in MSYNC-T-A1'),
    );
    variantId =
        (stocked['catalog_variant_id'] ?? stocked['catalogVariantId'])
            as String;
  });

  setUp(() async {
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

  tearDown(() async {
    await engine.dispose();
    await db.close();
  });

  Future<String> createTransfer({
    int quantity = 1,
    bool requireApproval = false,
  }) async {
    final r = await supervisor.post<dynamic>(
      '/api/wms_ops/tasks',
      data: {
        'taskType': 'transfer',
        'warehouseId': warehouseId,
        'unit': 'item',
        'fromLocationId': fromId,
        'toLocationId': toId,
        'lines': [
          {'variantId': variantId, 'quantity': quantity},
        ],
        'assignedTo': operatorId,
        'priority': 1,
        'requireApproval': requireApproval,
      },
    );
    expect(r.statusCode, 201, reason: '${r.data}');
    return (r.data as Map)['id'] as String;
  }

  Future<Response<dynamic>> webAction(
    Dio as,
    String id,
    String action, {
    Map<String, dynamic> fields = const {},
  }) => as.post<dynamic>(
    '/api/wms_ops/tasks/$id/actions',
    data: {'taskType': 'transfer', 'action': action, ...fields},
  );

  Future<WmsTaskRow> row(String id) =>
      (db.select(db.wmsTasks)..where((t) => t.id.equals(id))).getSingle();

  Future<void> sync() async {
    final r = await engine.syncNow(ignoreBackoff: true);
    expect(r.outcome, SyncOutcome.success, reason: '$r');
  }

  Map<String, dynamic> transferResult(num moved) => {
    'lines': [
      {'key': 'l1', 'movedQty': moved},
    ],
    'actualToLocationId': toId,
  };

  test('pull: tasks of the operator land typed, queue is sorted', () async {
    await sync();
    final all = await db.select(db.wmsTasks).get();
    expect(all, isNotEmpty);
    // OM may also hand out tasks of colleagues / unassigned ones: the app
    // must show (and count) only the signed-in user's own.
    expect(all.every((t) => t.payload.isNotEmpty), isTrue);
    final queries = WmsQueries(db);
    final items = await queries.loadWorkItems(operatorId);
    expect(
      items.where((i) => !i.isPutaway),
      hasLength(all.where((t) => t.assignedTo == operatorId).length),
    );
    final active = WorkQueue.build(items: items, segment: WorkSegment.active);
    for (var i = 1; i < active.length; i++) {
      expect(WorkQueue.compareUrgency(active[i - 1], active[i]), lessThan(1));
    }
    final stats = await queries.loadDashboard(userId: operatorId);
    expect(stats.myActiveTasks, active.length);
    expect((await queries.loadDashboard()).myActiveTasks, 0);
  });

  test('transfer: offline start + complete, one sync, stock moved', () async {
    final id = await createTransfer(quantity: 2);
    await sync();
    var t = await row(id);
    expect(t.status, TaskStatus.open);
    expect(TaskPlan(t.taskType, t.payload).lines.single.key, 'l1');

    await repo.startTask(id);
    await repo.completeTask(id, result: transferResult(2));
    t = await row(id);
    expect(t.status, TaskStatus.done); // predicted locally
    expect(t.syncStatus, EntitySyncStatus.pending);

    await sync();
    t = await row(id);
    expect(t.syncStatus, EntitySyncStatus.synced, reason: t.status);
    expect(t.status, TaskStatus.done);
    final effects = (t.result!['effects'] as List);
    expect(effects, hasLength(1));
    expect((effects.single as Map)['movementId'], isNotNull);
  });

  test('exception -> blocked on the server, supervisor reopens it, '
      'the draft survives', () async {
    final id = await createTransfer();
    await sync();
    await repo.startTask(id);
    await repo.saveTaskDraft(id, {
      'step': 1,
      'lines': [
        {'key': 'l1', 'movedQty': 1},
      ],
    });
    await repo.reportTaskException(
      id,
      code: ExceptionCode.missingStock,
      message: 'Pusta lokalizacja',
    );
    expect((await row(id)).status, TaskStatus.blocked);
    await sync();
    var t = await row(id);
    expect(t.status, TaskStatus.blocked);
    expect(t.exception!['code'], ExceptionCode.missingStock);
    expect(t.syncStatus, EntitySyncStatus.synced);
    expect(t.localDraft, isNotNull, reason: 'the draft is kept while blocked');

    final reopen = await webAction(
      supervisor,
      id,
      'reopen',
      fields: {'comment': 'towar jest'},
    );
    expect(reopen.statusCode, 200, reason: '${reopen.data}');
    await sync();
    t = await row(id);
    expect(t.status, anyOf(TaskStatus.open, TaskStatus.inProgress));
    expect(t.localDraft, isNotNull);
  });

  test('approval: awaiting -> rejected by the supervisor -> corrected -> '
      'approved by another manager', () async {
    final id = await createTransfer(requireApproval: true);
    await sync();
    await repo.startTask(id);
    await repo.completeTask(id, result: transferResult(1));
    expect((await row(id)).status, TaskStatus.awaitingApproval);
    await sync();
    var t = await row(id);
    expect(t.status, TaskStatus.awaitingApproval);
    expect(t.approval!['reason'], ApprovalReason.restrictedZone);
    expect(t.syncStatus, EntitySyncStatus.synced);

    final rejected = await webAction(
      supervisor,
      id,
      'reject',
      fields: {'comment': 'Policz jeszcze raz'},
    );
    expect(rejected.statusCode, 200, reason: '${rejected.data}');
    await sync();
    t = await row(id);
    expect(t.status, TaskStatus.inProgress);
    expect(t.approval!['decision'], 'rejected');
    expect(t.approval!['comment'], 'Policz jeszcze raz');

    await repo.completeTask(id, result: transferResult(1));
    await sync();
    t = await row(id);
    expect(t.status, TaskStatus.awaitingApproval);

    final approved = await webAction(admin, id, 'approve');
    expect(approved.statusCode, 200, reason: '${approved.data}');
    await sync();
    t = await row(id);
    expect(t.status, TaskStatus.done);
    expect((t.result!['effects'] as List), hasLength(1));
  });
}
