import 'package:om_offline_sync/om_offline_sync.dart';

/// Outcome of checking one scanned (or typed) code: either the resolved
/// [value] or a Polish [error] for the operator.
class ScanCheck<T> {
  const ScanCheck.ok(T this.value) : error = null;
  const ScanCheck.error(String this.error) : value = null;

  final T? value;
  final String? error;

  bool get ok => error == null;
}

/// Verifies the scans of a guided putaway against the local cache
/// (`wms.sku`, `wms.location`), so it works offline.
///
/// * product: the code must be the SKU or the barcode of the task's variant;
/// * source: the location with the scanned code must be the task's source;
/// * target: the task's target when it has one; otherwise any active location
///   of the task's warehouse that is not a staging area or a dock (and not the
///   source).
class PutawayScanValidator {
  const PutawayScanValidator(this.task, this.directory);

  final WmsPutawayTaskRow task;
  final WmsDirectory directory;

  /// Location types that are never a putaway destination.
  static const nonStorageTypes = {'staging', 'dock'};

  /// Location types offered when the operator picks a free target.
  static const storageTypes = {'zone', 'aisle', 'rack', 'bin', 'slot'};

  static const _emptyMessage = 'Zeskanuj lub wpisz kod.';

  ScanCheck<WmsSkuRow> checkProduct(String code) {
    if (code.trim().isEmpty) return const ScanCheck.error(_emptyMessage);
    final scanned = directory.findSku(code);
    if (scanned == null) {
      return ScanCheck.error(
        'Nie znaleziono towaru o kodzie „${code.trim()}”.',
      );
    }
    if (scanned.id != task.catalogVariantId) {
      return ScanCheck.error(
        'To nie jest właściwy towar. '
        'Zeskanowano: ${directory.skuName(scanned.id)} (${directory.skuCode(scanned.id)}). '
        'Zadanie dotyczy: ${directory.skuName(task.catalogVariantId)} '
        '(${directory.skuCode(task.catalogVariantId)}).',
      );
    }
    return ScanCheck.ok(scanned);
  }

  ScanCheck<WmsLocationRow> checkSource(String code) {
    final found = _find(code);
    if (found.error != null) return ScanCheck.error(found.error!);
    final location = found.value!;
    if (location.id != task.sourceLocationId) {
      return ScanCheck.error(
        'To nie jest lokalizacja źródłowa. '
        'Zeskanowano: ${location.code}, oczekiwano: '
        '${directory.locationCode(task.sourceLocationId)}.',
      );
    }
    return ScanCheck.ok(location);
  }

  ScanCheck<WmsLocationRow> checkTarget(String code) {
    final found = _find(code);
    if (found.error != null) return ScanCheck.error(found.error!);
    final location = found.value!;
    final fixed = task.targetLocationId;
    if (fixed != null) {
      if (location.id != fixed) {
        return ScanCheck.error(
          'Zła lokalizacja docelowa. '
          'Zeskanowano: ${location.code}, oczekiwano: '
          '${directory.locationCode(fixed)}.',
        );
      }
      if (!location.isActive) {
        return ScanCheck.error('Lokalizacja ${location.code} jest nieaktywna.');
      }
      return ScanCheck.ok(location);
    }
    if (!location.isActive) {
      return ScanCheck.error('Lokalizacja ${location.code} jest nieaktywna.');
    }
    if (location.id == task.sourceLocationId) {
      return const ScanCheck.error(
        'Lokalizacja docelowa musi być inna niż źródłowa.',
      );
    }
    if (nonStorageTypes.contains(location.type)) {
      return ScanCheck.error(
        'Lokalizacja ${location.code} (${_typeName(location.type)}) '
        'nie może być celem odłożenia. Wybierz półkę lub miejsce składowania.',
      );
    }
    return ScanCheck.ok(location);
  }

  ScanCheck<WmsLocationRow> _find(String code) {
    if (code.trim().isEmpty) return const ScanCheck.error(_emptyMessage);
    final location = directory.findLocationByCode(
      code,
      warehouseId: task.warehouseId,
    );
    if (location == null) {
      return ScanCheck.error(
        'Nie znaleziono lokalizacji „${code.trim()}” w tym magazynie.',
      );
    }
    return ScanCheck.ok(location);
  }

  static String _typeName(String type) => switch (type) {
    'dock' => 'rampa',
    'staging' => 'strefa buforowa',
    _ => type,
  };
}
