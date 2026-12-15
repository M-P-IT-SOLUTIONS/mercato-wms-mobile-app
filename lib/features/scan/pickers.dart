import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import 'scanner_page.dart';

/// Searchable list of locations. Returns the chosen location.
Future<WmsLocationRow?> pickLocation(
  BuildContext context, {
  String? warehouseId,
  Set<String>? types,
  String title = 'Wybierz lokalizację',
}) {
  final directory = context.read<DirectoryController>().directory;
  final all =
      directory.locations.values
          .where(
            (l) =>
                l.isActive &&
                (warehouseId == null || l.warehouseId == warehouseId) &&
                (types == null || types.contains(l.type)),
          )
          .toList()
        ..sort((a, b) => a.code.compareTo(b.code));
  return _pickFrom<WmsLocationRow>(
    context,
    title: title,
    items: all,
    label: (l) => l.code,
    subtitle: (l) => locationTypeLabel(l.type),
    searchText: (l) => l.code,
  );
}

/// Searchable list of SKUs (code, name, barcode).
Future<WmsSkuRow?> pickSku(
  BuildContext context, {
  String title = 'Wybierz towar',
}) {
  final directory = context.read<DirectoryController>().directory;
  final all = directory.skus.values.where((s) => s.isActive).toList()
    ..sort((a, b) => (a.sku ?? '').compareTo(b.sku ?? ''));
  return _pickFrom<WmsSkuRow>(
    context,
    title: title,
    items: all,
    label: (s) => s.name.isEmpty ? (s.sku ?? '?') : s.name,
    subtitle: (s) => [s.sku, s.barcode].whereType<String>().join(' · '),
    searchText: (s) => '${s.sku} ${s.name} ${s.barcode ?? ''}',
  );
}

/// Lots of one variant.
Future<WmsLotRow?> pickLot(
  BuildContext context, {
  required String variantId,
  String title = 'Wybierz partię',
}) {
  final directory = context.read<DirectoryController>().directory;
  final all =
      directory.lots.values
          .where((l) => l.catalogVariantId == variantId)
          .toList()
        ..sort(
          (a, b) => (a.expiresAt ?? DateTime(9999)).compareTo(
            b.expiresAt ?? DateTime(9999),
          ),
        );
  return _pickFrom<WmsLotRow>(
    context,
    title: title,
    items: all,
    label: (l) => l.lotNumber,
    subtitle: (l) => l.expiresAt == null
        ? 'bez terminu ważności'
        : 'ważna do ${formatDate(l.expiresAt!)}',
    searchText: (l) => l.lotNumber,
  );
}

Future<T?> _pickFrom<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) label,
  required String Function(T) subtitle,
  required String Function(T) searchText,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (ctx) => _PickerSheet<T>(
    title: title,
    items: items,
    label: label,
    subtitle: subtitle,
    searchText: searchText,
  ),
);

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.items,
    required this.label,
    required this.subtitle,
    required this.searchText,
  });

  final String title;
  final List<T> items;
  final String Function(T) label;
  final String Function(T) subtitle;
  final String Function(T) searchText;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final shown = q.isEmpty
        ? widget.items
        : widget.items
              .where((i) => widget.searchText(i).toLowerCase().contains(q))
              .toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: widget.title,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: shown.isEmpty
                    ? const Center(child: Text('Brak wyników'))
                    : ListView.builder(
                        itemCount: shown.length,
                        itemBuilder: (_, i) {
                          final item = shown[i];
                          return ListTile(
                            title: Text(widget.label(item)),
                            subtitle: Text(widget.subtitle(item)),
                            onTap: () => Navigator.pop(context, item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field that holds a location: type or scan its code, or pick from a list.
class LocationField extends StatefulWidget {
  const LocationField({
    super.key,
    required this.label,
    required this.warehouseId,
    required this.value,
    required this.onChanged,
    this.types,
    this.excludeId,
    this.errorText,
  });

  final String label;
  final String? warehouseId;
  final String? value;
  final ValueChanged<WmsLocationRow?> onChanged;
  final Set<String>? types;
  final String? excludeId;
  final String? errorText;

  @override
  State<LocationField> createState() => _LocationFieldState();
}

class _LocationFieldState extends State<LocationField> {
  final _controller = TextEditingController();
  String? _problem;

  @override
  void initState() {
    super.initState();
    _syncText();
  }

  @override
  void didUpdateWidget(LocationField old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _syncText();
  }

  void _syncText() {
    final directory = context.read<DirectoryController>().directory;
    final id = widget.value;
    if (id == null) {
      if (_problem == null) _controller.clear();
    } else {
      _controller.text = directory.locationCode(id);
      _problem = null;
    }
  }

  void _resolve(String code) {
    final directory = context.read<DirectoryController>().directory;
    final found = directory.findLocationByCode(
      code,
      warehouseId: widget.warehouseId,
    );
    setState(() {
      if (code.trim().isEmpty) {
        _problem = null;
        widget.onChanged(null);
      } else if (found == null) {
        _problem = 'Nie znaleziono lokalizacji „${code.trim()}”';
        widget.onChanged(null);
      } else if (!found.isActive) {
        _problem = 'Lokalizacja ${found.code} jest nieaktywna';
        widget.onChanged(null);
      } else if (found.id == widget.excludeId) {
        _problem = 'Wybierz inną lokalizację';
        widget.onChanged(null);
      } else {
        _problem = null;
        widget.onChanged(found);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    textInputAction: TextInputAction.done,
    decoration: InputDecoration(
      labelText: widget.label,
      border: const OutlineInputBorder(),
      errorText: _problem ?? widget.errorText,
      suffixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Skanuj',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () async {
              final code = await scanCode(context, title: widget.label);
              if (code == null) return;
              _controller.text = code;
              _resolve(code);
            },
          ),
          IconButton(
            tooltip: 'Wybierz z listy',
            icon: const Icon(Icons.list),
            onPressed: () async {
              final picked = await pickLocation(
                context,
                warehouseId: widget.warehouseId,
                types: widget.types,
                title: widget.label,
              );
              if (picked == null) return;
              _controller.text = picked.code;
              _resolve(picked.code);
            },
          ),
        ],
      ),
    ),
    onChanged: (text) {
      // Silent exact match while typing, so the form works without Enter.
      final directory = context.read<DirectoryController>().directory;
      final found = directory.findLocationByCode(
        text,
        warehouseId: widget.warehouseId,
      );
      final ok =
          found != null && found.isActive && found.id != widget.excludeId;
      if (_problem != null) setState(() => _problem = null);
      widget.onChanged(ok ? found : null);
    },
    onSubmitted: _resolve,
    onEditingComplete: () => _resolve(_controller.text),
  );
}
