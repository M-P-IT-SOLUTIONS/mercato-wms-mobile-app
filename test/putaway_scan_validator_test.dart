import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/features/putaway/putaway_scan_validator.dart';

WmsLocationRow _loc(
  String id,
  String code,
  String type, {
  String wh = 'wh-1',
  bool active = true,
}) => WmsLocationRow(
  id: id,
  warehouseId: wh,
  code: code,
  type: type,
  isActive: active,
);

WmsSkuRow _sku(String id, String sku, String barcode, String name) => WmsSkuRow(
  id: id,
  sku: sku,
  barcode: barcode,
  name: name,
  isActive: true,
  trackLot: false,
  trackSerial: false,
  trackExpiration: false,
  reorderPoint: 0,
  safetyStock: 0,
);

WmsPutawayTaskRow _task({String? target}) => WmsPutawayTaskRow(
  id: 't1',
  syncStatus: EntitySyncStatus.synced,
  isDeleted: false,
  localUpdatedAt: DateTime(2026, 12, 1),
  warehouseId: 'wh-1',
  sourceLocationId: 'l-recv',
  targetLocationId: target,
  catalogVariantId: 'v-1',
  quantity: 10,
  status: PutawayStatus.inProgress,
  priority: 5,
);

void main() {
  final directory = WmsDirectory(
    locations: {
      for (final l in [
        _loc('l-recv', 'RECV', 'staging'),
        _loc('l-dock', 'DOCK-1', 'dock'),
        _loc('l-a1', 'A-01', 'bin'),
        _loc('l-a2', 'A-02', 'bin'),
        _loc('l-off', 'A-OFF', 'bin', active: false),
        _loc('l-far', 'Z-01', 'bin', wh: 'wh-2'),
      ])
        l.id: l,
    },
    skus: {
      for (final s in [
        _sku('v-1', 'SKU-1', '590001', 'Śruba'),
        _sku('v-2', 'SKU-2', '590002', 'Nakrętka'),
      ])
        s.id: s,
    },
  );

  group('product', () {
    final v = PutawayScanValidator(_task(), directory);

    test('accepts the barcode and the SKU code (case-insensitive)', () {
      expect(v.checkProduct('590001').ok, isTrue);
      expect(v.checkProduct(' sku-1 ').value?.id, 'v-1');
    });

    test('another product is a clear error', () {
      final r = v.checkProduct('590002');
      expect(r.ok, isFalse);
      expect(r.error, contains('To nie jest właściwy towar'));
      expect(r.error, contains('Nakrętka'));
      expect(r.error, contains('Śruba'));
    });

    test('unknown code and empty input', () {
      expect(v.checkProduct('000').error, contains('Nie znaleziono towaru'));
      expect(v.checkProduct('  ').error, contains('Zeskanuj lub wpisz'));
    });
  });

  group('source', () {
    final v = PutawayScanValidator(_task(), directory);

    test('accepts the task source only', () {
      expect(v.checkSource('recv').value?.id, 'l-recv');
      final wrong = v.checkSource('A-01');
      expect(wrong.ok, isFalse);
      expect(wrong.error, contains('lokalizacja źródłowa'));
      expect(wrong.error, contains('RECV'));
    });

    test('unknown or foreign-warehouse location', () {
      expect(v.checkSource('NOPE').error, contains('Nie znaleziono'));
      expect(v.checkSource('Z-01').error, contains('Nie znaleziono'));
    });
  });

  group('target with a fixed target', () {
    final v = PutawayScanValidator(_task(target: 'l-a1'), directory);

    test('must match the task target', () {
      expect(v.checkTarget('A-01').ok, isTrue);
      final wrong = v.checkTarget('A-02');
      expect(wrong.ok, isFalse);
      expect(wrong.error, contains('Zła lokalizacja docelowa'));
      expect(wrong.error, contains('A-01'));
    });
  });

  group('target without a fixed target (null)', () {
    final v = PutawayScanValidator(_task(), directory);

    test('any active bin of the warehouse', () {
      expect(v.checkTarget('A-01').ok, isTrue);
      expect(v.checkTarget('a-02').value?.id, 'l-a2');
    });

    test('staging, dock, source, inactive and foreign are refused', () {
      expect(v.checkTarget('DOCK-1').error, contains('nie może być celem'));
      expect(v.checkTarget('RECV').error, contains('inna niż źródłowa'));
      expect(v.checkTarget('A-OFF').error, contains('nieaktywna'));
      expect(v.checkTarget('Z-01').error, contains('Nie znaleziono'));
    });

    test('another staging area is refused as well', () {
      final dir = WmsDirectory(
        locations: {
          ...directory.locations,
          'l-st2': _loc('l-st2', 'STAGE-2', 'staging'),
        },
        skus: directory.skus,
      );
      final r = PutawayScanValidator(_task(), dir).checkTarget('STAGE-2');
      expect(r.error, contains('strefa buforowa'));
    });
  });
}
