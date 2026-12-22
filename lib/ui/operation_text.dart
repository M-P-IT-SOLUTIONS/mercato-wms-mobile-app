import 'package:om_offline_sync/om_offline_sync.dart';

import 'formatting.dart';
import 'task_labels.dart';

/// One-line Polish description of a queued operation (sync screen, conflicts).
String describeOperation(OutboxOperation op, WmsDirectory d) {
  final p = op.payload;
  switch (op.entityType) {
    case WmsEntityTypes.putawayTask:
      return switch (p['action']) {
        WmsCommand.assign => 'Przejęcie zadania odłożenia',
        WmsCommand.start => 'Rozpoczęcie odkładania',
        WmsCommand.complete =>
          'Odłożenie ${formatQty((p['confirmedQuantity'] as num?) ?? 0)} szt. '
              '→ ${d.locationCode(p['targetLocationId'] as String?)}',
        WmsCommand.cancel => 'Anulowanie zadania odłożenia',
        _ => 'Zadanie odłożenia',
      };
    case WmsEntityTypes.task:
      return switch (p['action']) {
        WmsCommand.start => 'Rozpoczęcie zadania',
        WmsCommand.complete => 'Zakończenie zadania',
        WmsCommand.reportException =>
          'Zgłoszenie problemu: ${exceptionCodeLabel('${p['code']}')}',
        WmsCommand.approve => 'Zatwierdzenie zadania',
        WmsCommand.reject => 'Odrzucenie zadania',
        WmsCommand.reopen => 'Ponowne otwarcie zadania',
        WmsCommand.cancel => 'Anulowanie zadania',
        WmsCommand.assign => 'Przejęcie zadania',
        _ => 'Zadanie',
      };
    case WmsEntityTypes.receivingLine:
      final qc = p['qcStatus'] == QcStatus.failed ? ' (odrzucone)' : '';
      return 'Przyjęcie ${formatQty((p['receivedQty'] as num?) ?? 0)} szt.$qc';
    case WmsEntityTypes.asn:
      return 'Zamknięcie awizo';
    case WmsEntityTypes.stockOp:
      return describeStockOp(p['kind'] as String? ?? '', p, d);
  }
  return '${opTypeLabel(op.opType)} ${op.entityType}';
}

String describeStockOp(String kind, Map<String, dynamic> p, WmsDirectory d) {
  final sku = d.skuCode(p['catalogVariantId'] as String?);
  String q(String key) => formatQty((p[key] as num?) ?? 0);
  return switch (kind) {
    StockOpKind.move =>
      'Przesunięcie ${q('quantity')} szt. $sku: '
          '${d.locationCode(p['fromLocationId'] as String?)} → '
          '${d.locationCode(p['toLocationId'] as String?)}',
    StockOpKind.adjust =>
      'Korekta ${((p['delta'] as num?) ?? 0) > 0 ? '+' : ''}${q('delta')} szt. '
          '$sku w ${d.locationCode(p['locationId'] as String?)}',
    StockOpKind.cycleCount =>
      'Inwentaryzacja $sku w ${d.locationCode(p['locationId'] as String?)}: '
          '${q('countedQuantity')} szt.',
    StockOpKind.receive =>
      'Przyjęcie ${q('quantity')} szt. $sku do ${d.locationCode(p['locationId'] as String?)}',
    _ => 'Operacja magazynowa',
  };
}

/// Polish labels of the fields shown when comparing a conflict.
const conflictFieldLabels = <String, Map<String, String>>{
  WmsEntityTypes.putawayTask: {
    'status': 'Status',
    'assignedTo': 'Przypisane do',
    'targetLocationId': 'Lokalizacja docelowa',
    'quantity': 'Ilość',
    'priority': 'Priorytet',
  },
  WmsEntityTypes.task: {
    'status': 'Status',
    'assignedTo': 'Przypisane do',
    'priority': 'Priorytet',
  },
  WmsEntityTypes.receivingLine: {
    'receivedQty': 'Przyjęto',
    'qcStatus': 'Kontrola jakości',
    'lotNumber': 'Partia',
  },
  WmsEntityTypes.asn: {'status': 'Status'},
  WmsEntityTypes.stockOp: {'kind': 'Operacja'},
};

String conflictValue(String key, Object? value, WmsDirectory d) {
  if (value == null) return '—';
  if (key == 'targetLocationId') return d.locationCode(value as String);
  if (key == 'status' && value is String) {
    return switch (value) {
      PutawayStatus.open => 'Otwarte',
      PutawayStatus.inProgress => 'W toku',
      PutawayStatus.done => 'Zakończone',
      PutawayStatus.cancelled => 'Anulowane',
      TaskStatus.blocked => 'Zablokowane',
      TaskStatus.awaitingApproval => 'Czeka na zatwierdzenie',
      AsnStatus.draft => 'Szkic',
      AsnStatus.inTransit => 'W drodze',
      AsnStatus.received => 'Przyjęte',
      AsnStatus.closed => 'Zamknięte',
      _ => value,
    };
  }
  if (key == 'qcStatus' && value is String) return qcStatusLabel(value);
  if (key == 'kind' && value is String) return stockOpKindLabel(value);
  if (value is num) return formatQty(value);
  return '$value';
}
