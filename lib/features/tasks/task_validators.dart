import 'package:om_offline_sync/om_offline_sync.dart';

import '../../ui/formatting.dart';
import '../putaway/putaway_scan_validator.dart';

/// Checks of the scan and entry steps of the universal tasks against the
/// plan (`payload`) and the local cache (`wms.sku`, `wms.location`), so the
/// operator gets an answer at once, offline. The final word belongs to
/// `TaskRules` (before queueing) and to the server.
class TaskScanValidator {
  const TaskScanValidator(this.directory, {this.warehouseId});

  final WmsDirectory directory;
  final String? warehouseId;

  static const _emptyMessage = 'Zeskanuj lub wpisz kod.';

  /// A location scan that has to hit [expectedId]. [role] is the name in the
  /// message: "źródłowa", "docelowa", "kompletacji".
  ScanCheck<WmsLocationRow> location(
    String code, {
    required String? expectedId,
    required String role,
  }) {
    if (code.trim().isEmpty) return const ScanCheck.error(_emptyMessage);
    final found = directory.findLocationByCode(code, warehouseId: warehouseId);
    if (found == null) {
      return ScanCheck.error(
        'Nie znaleziono lokalizacji „${code.trim()}” w tym magazynie.',
      );
    }
    if (!found.isActive) {
      return ScanCheck.error('Lokalizacja ${found.code} jest nieaktywna.');
    }
    if (expectedId != null && found.id != expectedId) {
      return ScanCheck.error(
        'To nie jest lokalizacja $role. Zeskanowano: ${found.code}, '
        'oczekiwano: ${directory.locationCode(expectedId)}.',
      );
    }
    return ScanCheck.ok(found);
  }

  /// A product that has to be [expectedVariantId].
  ScanCheck<WmsSkuRow> product(
    String code, {
    required String expectedVariantId,
  }) {
    if (code.trim().isEmpty) return const ScanCheck.error(_emptyMessage);
    final scanned = directory.findSku(code);
    if (scanned == null) {
      return ScanCheck.error(
        'Nie znaleziono towaru o kodzie „${code.trim()}”.',
      );
    }
    if (scanned.id != expectedVariantId) {
      return ScanCheck.error(
        'To nie jest właściwy towar. '
        'Zeskanowano: ${directory.skuName(scanned.id)} (${directory.skuCode(scanned.id)}). '
        'Oczekiwano: ${directory.skuName(expectedVariantId)} '
        '(${directory.skuCode(expectedVariantId)}).',
      );
    }
    return ScanCheck.ok(scanned);
  }

  /// The plan line of a scanned product: the first of [lines] with that
  /// variant that [isOpen] (default: every line is).
  ScanCheck<PlanLine> planLine(
    String code,
    List<PlanLine> lines, {
    bool Function(PlanLine line)? isOpen,
  }) {
    if (code.trim().isEmpty) return const ScanCheck.error(_emptyMessage);
    final sku = directory.findSku(code);
    if (sku == null) {
      return ScanCheck.error(
        'Nie znaleziono towaru o kodzie „${code.trim()}”.',
      );
    }
    final matching = lines.where((l) => l.variantId == sku.id).toList();
    if (matching.isEmpty) {
      return ScanCheck.error(
        '${directory.skuName(sku.id)} (${directory.skuCode(sku.id)}) '
        'nie występuje w tym zadaniu.',
      );
    }
    final open = matching.where((l) => isOpen?.call(l) ?? true).toList();
    if (open.isEmpty) {
      return ScanCheck.error(
        '${directory.skuName(sku.id)} jest już w całości obsłużony.',
      );
    }
    return ScanCheck.ok(open.first);
  }

  /// A package label of a dispatch: must be one of [expected] and not yet in
  /// [loaded] (package ids).
  ScanCheck<ExpectedPackage> package(
    String code,
    List<ExpectedPackage> expected,
    Set<String> loaded,
  ) {
    if (code.trim().isEmpty) return const ScanCheck.error(_emptyMessage);
    final sscc = Sscc.normalize(code);
    if (!Sscc.isValid(sscc)) {
      return ScanCheck.error(
        'To nie jest prawidłowy numer SSCC (18 cyfr z poprawną cyfrą kontrolną): '
        '„${code.trim()}”.',
      );
    }
    final match = expected.where((p) => p.sscc == sscc).toList();
    if (match.isEmpty) {
      return ScanCheck.error(
        'Paczka ${Sscc.format(sscc)} nie należy do tego załadunku.',
      );
    }
    if (loaded.contains(match.first.packageId)) {
      return ScanCheck.error(
        'Paczka ${Sscc.format(sscc)} jest już załadowana.',
      );
    }
    return ScanCheck.ok(match.first);
  }

  /// A pallet carrier code; when the plan names one, it must match.
  ScanCheck<String> palletCode(String code, {String? expected}) {
    final c = code.trim();
    if (c.isEmpty) return const ScanCheck.error(_emptyMessage);
    if (expected != null && c.toLowerCase() != expected.toLowerCase()) {
      return ScanCheck.error(
        'To nie ta paleta. Zeskanowano: $c, oczekiwano: $expected.',
      );
    }
    return ScanCheck.ok(expected ?? c);
  }
}

/// Validation of typed values (the forms and quantity fields).
abstract final class TaskEntryValidator {
  /// A required text field is filled.
  static bool filled(String? v) => v != null && v.trim().isNotEmpty;

  /// Receiving / dispatch transport form: the errors, field by field.
  /// [sealRequired]: dispatch needs the seal number; for receiving the seal
  /// state (`sealIntact`) must be chosen instead.
  static Map<String, String> transportErrors(
    Map<String, dynamic> transport, {
    required bool dispatch,
  }) {
    final errors = <String, String>{};
    if (!filled(transport['driverName'] as String?)) {
      errors['driverName'] = 'Podaj imię i nazwisko kierowcy.';
    }
    if (!filled(transport['vehiclePlate'] as String?)) {
      errors['vehiclePlate'] = 'Podaj numer rejestracyjny.';
    }
    if (!filled(transport['documentNumber'] as String?)) {
      errors['documentNumber'] = dispatch
          ? 'Podaj numer dokumentu (WZ/CMR).'
          : 'Podaj numer dokumentu (CMR/WZ).';
    }
    if (dispatch) {
      if (!filled(transport['sealNumber'] as String?)) {
        errors['sealNumber'] = 'Podaj numer plomby.';
      }
    } else if (transport['sealIntact'] is! bool) {
      errors['sealIntact'] = 'Zaznacz stan plomby.';
    }
    return errors;
  }

  /// "Oczekiwano DW 12345": a plate that differs from the plan (a warning,
  /// not an error: the truck may have been swapped).
  static String? plateWarning(String? typed, String? expected) {
    if (expected == null || !filled(typed)) return null;
    String norm(String s) => s.replaceAll(RegExp(r'\s'), '').toUpperCase();
    return norm(typed!) == norm(expected)
        ? null
        : 'Numer rejestracyjny różni się od planowanego ($expected).';
  }

  /// Quantity in `[min, max]` typed by the operator. `null` = ok.
  static String? quantity(
    String text, {
    required double max,
    double min = 0,
    bool allowZero = false,
  }) {
    final q = parseQty(text);
    if (q == null) return 'Podaj ilość.';
    if (q < 0 || (!allowZero && q <= 0)) {
      return 'Ilość musi być większa od zera.';
    }
    if (q < min) return 'Ilość nie może być mniejsza niż ${formatQty(min)}.';
    if (q > max + 0.000001) {
      return 'Ilość nie może być większa niż ${formatQty(max)}.';
    }
    return null;
  }

  /// Weight of a package (optional): empty = none.
  static String? weight(String text) {
    if (text.trim().isEmpty) return null;
    final w = parseQty(text);
    return w == null || w <= 0 ? 'Waga musi być większa od zera.' : null;
  }

  /// Pallets count (optional whole number): empty = none.
  static String? palletsCount(String text) {
    if (text.trim().isEmpty) return null;
    final n = int.tryParse(text.trim());
    return n == null || n < 0 ? 'Podaj całkowitą liczbę palet.' : null;
  }
}

/// How much of every plan line is already in [packages] and what is left.
class PackingProgress {
  PackingProgress(this.lines, List<Map<String, dynamic>> packages)
    : packed = TaskRules.packedByKey(packages);

  final List<PlanLine> lines;
  final Map<String, double> packed;

  double packedOf(PlanLine l) => packed[l.key] ?? 0;
  double remaining(PlanLine l) => (l.quantity - packedOf(l)).clamp(0, 1e12);

  bool get complete => lines.every((l) => remaining(l) <= 0.000001);
  bool get anyPacked => packed.values.any((v) => v > 0);
}
