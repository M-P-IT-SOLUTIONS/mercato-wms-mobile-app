import '../db/database.dart';
import '../model/enums.dart';
import 'wms_entity_types.dart';

/// Identity of a stock line: where, what, which lot/serial.
class StockKey {
  const StockKey({
    required this.warehouseId,
    required this.locationId,
    required this.variantId,
    this.lotId,
    this.serialNumber,
  });

  final String warehouseId;
  final String locationId;
  final String variantId;
  final String? lotId;
  final String? serialNumber;

  @override
  bool operator ==(Object other) =>
      other is StockKey &&
      other.warehouseId == warehouseId &&
      other.locationId == locationId &&
      other.variantId == variantId &&
      other.lotId == lotId &&
      other.serialNumber == serialNumber;

  @override
  int get hashCode =>
      Object.hash(warehouseId, locationId, variantId, lotId, serialNumber);
}

/// Stock of one key: server state plus the effect of operations that are
/// still waiting to be confirmed.
class StockLine {
  const StockLine({
    required this.key,
    required this.onHand,
    required this.reserved,
    required this.allocated,
    required this.pendingDelta,
  });

  final StockKey key;

  /// Server values (last pulled).
  final double onHand;
  final double reserved;
  final double allocated;

  /// Sum of pending local operations (can be negative).
  final double pendingDelta;

  double get serverAvailable => onHand - reserved - allocated;
  double get effectiveOnHand => onHand + pendingDelta;
  double get effectiveAvailable => serverAvailable + pendingDelta;
  bool get hasPending => pendingDelta != 0;
}

/// Layers not yet confirmed `wms.stock_op` operations on top of the server
/// balances, so that the UI shows what the user already did offline without
/// the app ever writing to the balance cache.
///
/// Only operations in `pending`/`conflict` state count. Rejected ones
/// (`error`) are excluded, so a rejection restores the server view at once;
/// confirmed ones (`synced`) are already in the balances (or will be after
/// the pull that follows in the same sync cycle).
abstract final class StockOverlay {
  static const _countedStatuses = {
    EntitySyncStatus.pending,
    EntitySyncStatus.conflict,
  };

  static List<StockLine> compute(
    Iterable<WmsBalanceRow> balances,
    Iterable<WmsStockOpRow> operations,
  ) {
    final server = <StockKey, WmsBalanceRow>{};
    for (final b in balances) {
      server[_key(
            b.warehouseId,
            b.locationId,
            b.catalogVariantId,
            b.lotId,
            b.serialNumber,
          )] =
          b;
    }
    final delta = <StockKey, double>{};
    final pending =
        operations
            .where(
              (o) => !o.isDeleted && _countedStatuses.contains(o.syncStatus),
            )
            .toList()
          ..sort((a, b) => a.localUpdatedAt.compareTo(b.localUpdatedAt));

    double current(StockKey key) =>
        (server[key]?.quantityOnHand ?? 0) + (delta[key] ?? 0);
    void add(StockKey key, double value) =>
        delta[key] = (delta[key] ?? 0) + value;

    for (final op in pending) {
      final p = op.payload;
      final warehouse = p['warehouseId'] as String?;
      final variant = p['catalogVariantId'] as String?;
      if (warehouse == null || variant == null) continue;
      final lot = p['lotId'] as String?;
      final serial = p['serialNumber'] as String?;
      StockKey at(String? location) =>
          _key(warehouse, location ?? '', variant, lot, serial);
      switch (op.kind) {
        case StockOpKind.move:
          final qty = _num(p['quantity']);
          add(at(p['fromLocationId'] as String?), -qty);
          add(at(p['toLocationId'] as String?), qty);
        case StockOpKind.adjust:
          add(at(p['locationId'] as String?), _num(p['delta']));
        case StockOpKind.receive:
          add(at(p['locationId'] as String?), _num(p['quantity']));
        case StockOpKind.cycleCount:
          if (p['autoAdjust'] == false) break;
          final key = at(p['locationId'] as String?);
          add(key, _num(p['countedQuantity']) - current(key));
      }
    }

    final keys = {...server.keys, ...delta.keys};
    final lines = [
      for (final key in keys)
        StockLine(
          key: key,
          onHand: server[key]?.quantityOnHand ?? 0,
          reserved: server[key]?.quantityReserved ?? 0,
          allocated: server[key]?.quantityAllocated ?? 0,
          pendingDelta: delta[key] ?? 0,
        ),
    ];
    return lines;
  }

  static StockKey _key(
    String warehouse,
    String location,
    String variant,
    String? lot,
    String? serial,
  ) => StockKey(
    warehouseId: warehouse,
    locationId: location,
    variantId: variant,
    lotId: (lot == null || lot.isEmpty) ? null : lot,
    serialNumber: (serial == null || serial.isEmpty) ? null : serial,
  );

  static double _num(Object? v) => v is num ? v.toDouble() : 0;
}
