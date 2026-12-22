import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:test/test.dart';

void main() {
  test('v1 (customer_notes) -> v2 (customer_comments)', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    // DDL of the tables that did not change between v1 and v2.
    final reference = OfflineDatabase(NativeDatabase.memory());
    final unchanged = await reference
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE type = 'table' "
          "AND name NOT IN ('customer_comments') AND name NOT LIKE 'wms_%' AND name NOT LIKE 'sqlite_%'",
        )
        .map((r) => r.read<String>('sql'))
        .get();
    await reference.close();

    final db = OfflineDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final ddl in unchanged) {
            raw.execute(ddl);
          }
          raw.execute(
            'CREATE TABLE customer_notes (id TEXT NOT NULL PRIMARY KEY, '
            'customer_id TEXT NOT NULL, body TEXT NOT NULL, author_name TEXT, '
            'server_version TEXT, sync_status TEXT NOT NULL, '
            'is_deleted INTEGER NOT NULL DEFAULT 0, server_updated_at INTEGER, '
            'local_updated_at INTEGER NOT NULL)',
          );
          raw.execute(
            "INSERT INTO customers (id, display_name, kind) "
            "VALUES ('c1', 'ACME', 'company')",
          );
          raw.execute(
            "INSERT INTO customer_notes (id, customer_id, body, sync_status, "
            "local_updated_at) VALUES ('n1', 'c1', 'old', 'pending', 0)",
          );
          raw.execute(
            "INSERT INTO outbox_operations (op_id, op_type, entity_type, "
            "entity_id, payload, status, attempts, created_at, updated_at) "
            "VALUES ('op1', 'create', 'customers.note', 'n1', '{}', "
            "'pending', 0, 0, 0)",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);

    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((r) => r.read<String>('name'))
        .get();
    expect(tables, contains('customer_comments'));
    expect(tables, isNot(contains('customer_notes')));

    // Customers survive, stale outbox entries of the old type are dropped.
    expect(await db.select(db.customers).get(), hasLength(1));
    expect(await db.select(db.outboxOperations).get(), isEmpty);

    // New table is usable, including author_user_id.
    final repo = CustomerCommentsRepository(db);
    final id = await repo.create(customerId: 'c1', body: 'new');
    expect((await repo.getRow(id))!.authorUserId, isNull);
  });

  test('v3 -> v5 adds the putaway result columns, wms_task and keeps rows', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final reference = OfflineDatabase(NativeDatabase.memory());
    final unchanged = await reference
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE type IN ('table', 'index') "
          "AND sql IS NOT NULL AND name != 'wms_putaway_tasks' "
          "AND name NOT LIKE 'sqlite_%' "
          "AND tbl_name NOT IN ('wms_putaway_tasks', 'wms_task')",
        )
        .map((r) => r.read<String>('sql'))
        .get();
    await reference.close();

    final db = OfflineDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final ddl in unchanged) {
            raw.execute(ddl);
          }
          // The v3 shape of the table (no createdAt / result columns).
          raw.execute(
            'CREATE TABLE wms_putaway_tasks (id TEXT NOT NULL PRIMARY KEY, '
            'server_version TEXT, sync_status TEXT NOT NULL, '
            'is_deleted INTEGER NOT NULL DEFAULT 0, server_updated_at INTEGER, '
            'local_updated_at INTEGER NOT NULL, warehouse_id TEXT NOT NULL, '
            'source_location_id TEXT NOT NULL, target_location_id TEXT, '
            'catalog_variant_id TEXT NOT NULL, lot_id TEXT, serial_number TEXT, '
            "quantity REAL NOT NULL, status TEXT NOT NULL DEFAULT 'open', "
            'assigned_to TEXT, priority INTEGER NOT NULL DEFAULT 5)',
          );
          raw.execute(
            "INSERT INTO wms_putaway_tasks (id, sync_status, local_updated_at, "
            "warehouse_id, source_location_id, catalog_variant_id, quantity, "
            "assigned_to) VALUES ('t1', 'synced', 0, 'w', 'l', 'v', 3, 'u1')",
          );
          raw.execute('PRAGMA user_version = 3');
        },
      ),
    );
    addTearDown(db.close);

    final task = await db.select(db.wmsPutawayTasks).getSingle();
    expect(task.assignedTo, 'u1');
    expect(task.createdAt, isNull);
    expect(task.resultMovementId, isNull);
    expect(task.completedAt, isNull);

    // v5: the universal task table (and its indexes) was added.
    expect(await db.select(db.wmsTasks).get(), isEmpty);
    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND tbl_name = 'wms_task'",
        )
        .map((r) => r.read<String>('name'))
        .get();
    expect(
      indexes,
      containsAll(['idx_wms_task_status', 'idx_wms_task_assigned']),
    );

    // The new columns are writable.
    await (db.update(
      db.wmsPutawayTasks,
    )..where((t) => t.id.equals('t1'))).write(
      WmsPutawayTasksCompanion(
        resultMovementId: const Value('mov-1'),
        completedAt: Value(DateTime.utc(2026, 12, 20)),
      ),
    );
    expect(
      (await db.select(db.wmsPutawayTasks).getSingle()).resultMovementId,
      'mov-1',
    );
  });
  test('v4 -> v5 creates wms_task, keeps every other row', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final reference = OfflineDatabase(NativeDatabase.memory());
    final v4 = await reference
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE type IN ('table', 'index') "
          "AND sql IS NOT NULL AND name NOT LIKE 'sqlite_%' "
          "AND tbl_name != 'wms_task'",
        )
        .map((r) => r.read<String>('sql'))
        .get();
    await reference.close();

    final db = OfflineDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final ddl in v4) {
            raw.execute(ddl);
          }
          raw.execute(
            "INSERT INTO wms_putaway_tasks (id, sync_status, local_updated_at, "
            "warehouse_id, source_location_id, catalog_variant_id, quantity, "
            "assigned_to) VALUES ('t1', 'synced', 0, 'w', 'l', 'v', 3, 'u1')",
          );
          raw.execute(
            "INSERT INTO sync_cursors (entity_type, cursor) "
            "VALUES ('wms.putaway_task', 'c1')",
          );
          raw.execute('PRAGMA user_version = 4');
        },
      ),
    );
    addTearDown(db.close);

    expect(await db.select(db.wmsPutawayTasks).get(), hasLength(1));
    expect(
      (await db.select(db.syncCursors).get()).single.cursor,
      'c1',
      reason: 'existing cursors survive',
    );
    expect(await db.select(db.wmsTasks).get(), isEmpty);
    // The new table is usable: JSON fields are stored as text.
    await db
        .into(db.wmsTasks)
        .insert(
          WmsTasksCompanion.insert(
            id: 'x',
            taskType: 'picking',
            payload: {'lines': []},
            result: Value({'a': 1}),
            syncStatus: EntitySyncStatus.synced,
            localUpdatedAt: DateTime.utc(2026, 12, 22),
          ),
        );
    final raw = await db
        .customSelect('SELECT payload, result, status, priority FROM wms_task')
        .getSingle();
    expect(raw.read<String>('payload'), '{"lines":[]}');
    expect(raw.read<String>('result'), '{"a":1}');
    expect(raw.read<String>('status'), 'open');
    expect(raw.read<int>('priority'), 5);
  });
}
