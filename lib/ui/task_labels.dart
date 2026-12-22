import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

/// Polish names, icons and colors of the universal tasks (contract §2, §4–§6).

String taskTypeLabel(String type) => switch (type) {
  TaskType.receiving => 'Przyjęcie dostawy',
  TaskType.quality => 'Kontrola jakości',
  TaskType.putaway => 'Odkładanie',
  TaskType.picking => 'Kompletacja',
  TaskType.packing => 'Pakowanie',
  TaskType.dispatch => 'Załadunek',
  TaskType.transfer => 'Przesunięcie',
  _ => type,
};

IconData taskTypeIcon(String type) => switch (type) {
  TaskType.receiving => Icons.local_shipping_outlined,
  TaskType.quality => Icons.fact_check_outlined,
  TaskType.putaway => Icons.shelves,
  TaskType.picking => Icons.shopping_basket_outlined,
  TaskType.packing => Icons.inventory_2_outlined,
  TaskType.dispatch => Icons.outbox_outlined,
  TaskType.transfer => Icons.swap_horiz,
  _ => Icons.assignment_outlined,
};

/// Status of a task (also valid for the putaway subset).
String taskStatusLabel(String status) => switch (status) {
  TaskStatus.open => 'Otwarte',
  TaskStatus.inProgress => 'W toku',
  TaskStatus.blocked => 'Zablokowane',
  TaskStatus.awaitingApproval => 'Czeka na zatwierdzenie',
  TaskStatus.done => 'Zakończone',
  TaskStatus.cancelled => 'Anulowane',
  _ => status,
};

Color taskStatusColor(ColorScheme scheme, String status) => switch (status) {
  TaskStatus.inProgress => scheme.tertiary,
  TaskStatus.blocked => scheme.error,
  TaskStatus.awaitingApproval => Colors.orange.shade800,
  TaskStatus.done => scheme.primary,
  TaskStatus.cancelled => scheme.outline,
  _ => scheme.secondary,
};

String workSegmentLabel(WorkSegment s) => switch (s) {
  WorkSegment.active => 'Aktywne',
  WorkSegment.attention => 'Wymagają uwagi',
  WorkSegment.history => 'Historia',
};

String exceptionCodeLabel(String code) => switch (code) {
  ExceptionCode.missingStock => 'Brak towaru',
  ExceptionCode.wrongLocation => 'Błędna lokalizacja',
  ExceptionCode.damaged => 'Towar uszkodzony',
  ExceptionCode.cannotComplete => 'Nie mogę wykonać zadania',
  ExceptionCode.other => 'Inny problem',
  _ => code,
};

String approvalReasonLabel(String reason) => switch (reason) {
  ApprovalReason.damage => 'zgłoszone uszkodzenie',
  ApprovalReason.sealBroken => 'plomba naruszona',
  ApprovalReason.driverRefused => 'kierowca odmówił podpisu',
  ApprovalReason.discrepancy => 'rozbieżność z awizo',
  ApprovalReason.shortPick => 'niedobór przy zbieraniu',
  ApprovalReason.packMismatch => 'spakowano inaczej niż zebrano',
  ApprovalReason.partialShipment => 'wysyłka częściowa (brakujące paczki)',
  ApprovalReason.unsigned => 'brak podpisu lub dokumentów',
  ApprovalReason.restrictedZone => 'strefa wymagająca zgody',
  _ => reason,
};

String remarkCodeLabel(String code) => switch (code) {
  RemarkCode.damage => 'Uszkodzenie',
  RemarkCode.shortage => 'Niedobór',
  RemarkCode.overage => 'Nadwyżka',
  RemarkCode.other => 'Inne',
  _ => code,
};

String packageTypeLabel(String type) => switch (type) {
  PackageType.carton => 'Karton',
  PackageType.pallet => 'Paleta',
  PackageType.other => 'Inne',
  _ => type,
};

String shortReasonLabel(String reason) => switch (reason) {
  ShortReason.missingStock => 'Brak towaru',
  ShortReason.damaged => 'Uszkodzony',
  ShortReason.other => 'Inny powód',
  _ => reason,
};

String signatureRoleLabel(String role) => switch (role) {
  SignatureRole.driver => 'Kierowca',
  SignatureRole.receiver => 'Odbiorca',
  SignatureRole.loader => 'Ładujący',
  _ => role,
};

/// All reasons of an approval record: OM sends `reasons` (every rule that
/// fired) next to the main `reason`.
String approvalReasonsText(Map<String, dynamic>? approval) {
  if (approval == null) return 'rozbieżność';
  final reasons = [
    for (final r in (approval['reasons'] as List? ?? const []))
      if (r is String) r,
  ];
  if (reasons.isEmpty && approval['reason'] is String) {
    reasons.add(approval['reason'] as String);
  }
  return reasons.isEmpty
      ? 'rozbieżność'
      : reasons.map(approvalReasonLabel).join(', ');
}
