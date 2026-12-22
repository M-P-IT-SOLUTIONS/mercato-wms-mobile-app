/// Wire names of the WMS entity types (see `docs/wms-sync-contract.md`).
abstract final class WmsEntityTypes {
  static const warehouse = 'wms.warehouse';
  static const zone = 'wms.zone';
  static const location = 'wms.location';
  static const sku = 'wms.sku';
  static const lot = 'wms.lot';
  static const balance = 'wms.balance';
  static const reservation = 'wms.reservation';
  static const asn = 'wms.asn';
  static const receivingLine = 'wms.receiving_line';
  static const putawayTask = 'wms.putaway_task';

  /// Universal warehouse task (`docs/wms-tasks-contract.md`).
  static const task = 'wms.task';
  static const movement = 'wms.movement';
  static const stockOp = 'wms.stock_op';
}

/// Commands (`payload.action`) of command-style updates.
abstract final class WmsCommand {
  static const assign = 'assign';
  static const start = 'start';
  static const complete = 'complete';
  static const cancel = 'cancel';
  static const receive = 'receive';
  static const close = 'close';
  static const reportException = 'report_exception';
  static const approve = 'approve';
  static const reject = 'reject';
  static const reopen = 'reopen';
}

/// `payload.kind` of `wms.stock_op`.
abstract final class StockOpKind {
  static const move = 'move';
  static const adjust = 'adjust';
  static const cycleCount = 'cycle_count';
  static const receive = 'receive';
}

abstract final class PutawayStatus {
  static const open = 'open';
  static const inProgress = 'in_progress';
  static const done = 'done';
  static const cancelled = 'cancelled';
}

abstract final class AsnStatus {
  static const draft = 'draft';
  static const inTransit = 'in_transit';
  static const received = 'received';
  static const closed = 'closed';
}

abstract final class QcStatus {
  static const pending = 'pending';
  static const passed = 'passed';
  static const failed = 'failed';
}
