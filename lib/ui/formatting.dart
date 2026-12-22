import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

String _two(int v) => v.toString().padLeft(2, '0');

String formatTime(DateTime t) {
  final l = t.toLocal();
  return '${_two(l.hour)}:${_two(l.minute)}:${_two(l.second)}';
}

String formatDateTime(DateTime t) {
  final l = t.toLocal();
  return '${_two(l.day)}.${_two(l.month)} ${_two(l.hour)}:${_two(l.minute)}';
}

String formatDate(DateTime t) {
  final l = t.toLocal();
  return '${_two(l.day)}.${_two(l.month)}.${l.year}';
}

/// Quantity without a trailing ".0".
String formatQty(num value) {
  final v = value.toDouble();
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
}

/// Parses a quantity typed by the user ("1,5" and "1.5" both work).
double? parseQty(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

String shortId(String id) => id.length <= 8 ? id : id.substring(0, 8);

/// "in 3 days" / "2 days ago" style label for expiry dates.
String expiryLabel(DateTime expiresAt, DateTime now) {
  final days = DateTime(
    expiresAt.year,
    expiresAt.month,
    expiresAt.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (days < 0) return 'wygasła ${-days} dn. temu';
  if (days == 0) return 'wygasa dziś';
  return 'wygasa za $days dn.';
}

/// Icon + label for an entity sync status.
({IconData icon, String label, Color Function(ColorScheme) color})
syncStatusVisual(EntitySyncStatus status) => switch (status) {
  EntitySyncStatus.synced => (
    icon: Icons.cloud_done_outlined,
    label: 'Zsynchronizowano',
    color: (c) => c.primary,
  ),
  EntitySyncStatus.pending => (
    icon: Icons.cloud_upload_outlined,
    label: 'Czeka na wysłanie',
    color: (c) => c.tertiary,
  ),
  EntitySyncStatus.conflict => (
    icon: Icons.warning_amber_rounded,
    label: 'Konflikt',
    color: (_) => Colors.orange.shade800,
  ),
  EntitySyncStatus.error => (
    icon: Icons.error_outline,
    label: 'Odrzucone przez serwer',
    color: (c) => c.error,
  ),
};

String opTypeLabel(OpType t) => switch (t) {
  OpType.create => 'utworzenie',
  OpType.update => 'zmiana',
  OpType.delete => 'usunięcie',
};

String outboxStatusLabel(OutboxStatus s) => switch (s) {
  OutboxStatus.pending => 'oczekuje',
  OutboxStatus.inFlight => 'w trakcie',
  OutboxStatus.done => 'wysłana',
  OutboxStatus.failed => 'odrzucona',
  OutboxStatus.conflict => 'konflikt',
  OutboxStatus.discarded => 'porzucona',
};

String putawayStatusLabel(String status) => switch (status) {
  PutawayStatus.open => 'Otwarte',
  PutawayStatus.inProgress => 'W toku',
  PutawayStatus.done => 'Zakończone',
  PutawayStatus.cancelled => 'Anulowane',
  _ => status,
};

String asnStatusLabel(String status) => switch (status) {
  AsnStatus.draft => 'Szkic',
  AsnStatus.inTransit => 'W drodze',
  AsnStatus.received => 'Przyjęte',
  AsnStatus.closed => 'Zamknięte',
  _ => status,
};

String qcStatusLabel(String status) => switch (status) {
  QcStatus.pending => 'Do kontroli',
  QcStatus.passed => 'Kontrola OK',
  QcStatus.failed => 'Odrzucone',
  _ => status,
};

String movementTypeLabel(String type) => switch (type) {
  'receipt' => 'Przyjęcie',
  'putaway' => 'Odłożenie',
  'pick' => 'Kompletacja',
  'pack' => 'Pakowanie',
  'ship' => 'Wysyłka',
  'adjust' => 'Korekta',
  'transfer' => 'Przesunięcie',
  'cycle_count' => 'Inwentaryzacja',
  'return_receive' => 'Zwrot',
  _ => type,
};

IconData movementTypeIcon(String type) => switch (type) {
  'receipt' => Icons.move_to_inbox,
  'putaway' => Icons.shelves,
  'pick' => Icons.shopping_basket_outlined,
  'pack' => Icons.inventory_2_outlined,
  'ship' => Icons.local_shipping_outlined,
  'adjust' => Icons.tune,
  'transfer' => Icons.swap_horiz,
  'cycle_count' => Icons.fact_check_outlined,
  'return_receive' => Icons.assignment_return_outlined,
  _ => Icons.sync_alt,
};

String locationTypeLabel(String type) => switch (type) {
  'zone' => 'Strefa',
  'aisle' => 'Aleja',
  'rack' => 'Regał',
  'bin' => 'Półka',
  'slot' => 'Miejsce',
  'dock' => 'Rampa',
  'staging' => 'Strefa buforowa',
  _ => type,
};

String stockOpKindLabel(String kind) => switch (kind) {
  StockOpKind.move => 'Przesunięcie',
  StockOpKind.adjust => 'Korekta',
  StockOpKind.cycleCount => 'Inwentaryzacja',
  StockOpKind.receive => 'Przyjęcie towaru',
  _ => kind,
};

/// Human text for a server error code stored with a failed operation.
String describeOpError(String? code, String? message) {
  final raw = (message ?? '').toLowerCase();
  if (raw.contains('insufficient_stock')) {
    return 'Za mały stan magazynowy w lokalizacji źródłowej.';
  }
  if (raw.contains('invalid_location') || raw.contains('inactive_location')) {
    return 'Lokalizacja jest nieprawidłowa lub nieaktywna.';
  }
  if (raw.contains('duplicate_serial')) {
    return 'Numer seryjny już istnieje.';
  }
  if (raw.contains('putaway_quantity_exceeds_task')) {
    return 'Ilość przekracza ilość zadania.';
  }
  if (raw.contains('signature')) {
    return 'Podpis jest nieprawidłowy lub go brakuje: ${message ?? ''}';
  }
  if (raw.contains('four_eyes') || raw.contains('self_approve')) {
    return 'Zadania nie może zatwierdzić jego wykonawca.';
  }
  return switch (code) {
    'FORBIDDEN' => 'Brak uprawnień do tej operacji.',
    'READ_ONLY_ENTITY' || 'UNSUPPORTED_OP' => 'Operacja nie jest dostępna.',
    'UNKNOWN_ENTITY_TYPE' =>
      'Serwer nie obsługuje tej operacji (stara wersja modułu).',
    'IDEMPOTENCY_KEY_MISMATCH' => 'Błąd identyfikatora operacji.',
    'VALIDATION_ERROR' =>
      'Serwer odrzucił dane: ${message ?? 'błąd walidacji'}',
    'STATE_CONFLICT' => 'Stan na serwerze zmienił się w międzyczasie.',
    'BUSINESS_RULE' => 'Reguła biznesowa: ${message ?? ''}',
    'network' => 'Brak połączenia.',
    'server' => 'Błąd serwera.',
    'auth' => 'Wymagane logowanie.',
    _ => message ?? code ?? 'nieznany błąd',
  };
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String describeSyncResult(SyncRunResult r) {
  final parts = <String>[
    if (r.applied > 0) 'wysłano: ${r.applied}',
    if (r.replayed > 0) 'powtórzone: ${r.replayed}',
    if (r.conflicts > 0) 'konflikty: ${r.conflicts}',
    if (r.rejected > 0) 'odrzucone: ${r.rejected}',
    if (r.pulled > 0) 'pobrano: ${r.pulled}',
  ];
  final head = switch (r.outcome) {
    SyncOutcome.success => 'Synchronizacja zakończona',
    SyncOutcome.offline => 'Brak połączenia z serwerem',
    SyncOutcome.authRequired => 'Wymagane ponowne logowanie',
    SyncOutcome.serverError => 'Błąd serwera — ponowimy później',
    SyncOutcome.error => 'Błąd synchronizacji',
  };
  return parts.isEmpty ? head : '$head (${parts.join(', ')})';
}
