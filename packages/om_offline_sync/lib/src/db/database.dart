import 'package:drift/drift.dart';

import '../model/enums.dart';
import '../wms/wms_tables.dart';
import 'converters.dart';
import 'tables.dart';

export '../wms/wms_tables.dart';
export 'tables.dart';

part 'database.g.dart';

/// Local database — the single source of truth for the UI.
///
/// The executor is injected: `drift_flutter` on devices,
/// `NativeDatabase.memory()` in tests.
@DriftDatabase(
  tables: [
    Customers,
    CustomerComments,
    OutboxOperations,
    SyncConflicts,
    SyncCursors,
    WmsWarehouses,
    WmsZones,
    WmsLocations,
    WmsSkus,
    WmsLots,
    WmsBalances,
    WmsReservations,
    WmsMovements,
    WmsAsns,
    WmsReceivingLines,
    WmsPutawayTasks,
    WmsStockOps,
  ],
)
class OfflineDatabase extends _$OfflineDatabase {
  OfflineDatabase(super.executor);

  /// v1: `customer_notes` (`customers.note`, `author_name`).
  /// v2: `customer_comments` (`customers.comment`, `author_user_id`) —
  ///     aligned with OM `CustomerComment`.
  /// v3: WMS tables (`wms_*`), see `docs/wms-sync-contract.md`.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // PoC-only data from before the rename: the old entity type no longer
        // exists on the server, so it is dropped instead of being migrated.
        await m.deleteTable('customer_notes');
        await m.createTable(customerComments);
        await m.createIndex(idxCustomerCommentsCustomer);
        for (final table in ['outbox_operations', 'sync_conflicts']) {
          await customStatement('DELETE FROM $table WHERE entity_type = ?', [
            'customers.note',
          ]);
        }
        await customStatement(
          'DELETE FROM sync_cursors WHERE entity_type = ?',
          ['customers.note'],
        );
      }
      if (from < 3) {
        for (final table in <TableInfo<Table, Object?>>[
          wmsWarehouses,
          wmsZones,
          wmsLocations,
          wmsSkus,
          wmsLots,
          wmsBalances,
          wmsReservations,
          wmsMovements,
          wmsAsns,
          wmsReceivingLines,
          wmsPutawayTasks,
          wmsStockOps,
        ]) {
          await m.createTable(table);
        }
        for (final index in allSchemaEntities.whereType<Index>()) {
          if (index.entityName.startsWith('idx_wms_')) {
            await m.createIndex(index);
          }
        }
      }
    },
  );
}
