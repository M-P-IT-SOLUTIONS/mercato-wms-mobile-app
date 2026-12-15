import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../scan/pickers.dart';
import '../scan/scanner_page.dart';

/// Opens the form for a stock operation (`StockOpKind.*`). With [line] the
/// form is pre-filled for that stock line.
Future<void> showStockActionSheet(
  BuildContext context, {
  required String kind,
  StockLine? line,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => MultiProvider(
    providers: [
      Provider.value(value: context.read<AppServices>()),
      ChangeNotifierProvider.value(value: context.read<DirectoryController>()),
    ],
    child: StockActionSheet(kind: kind, line: line),
  ),
);

class StockActionSheet extends StatefulWidget {
  const StockActionSheet({super.key, required this.kind, this.line});

  final String kind;
  final StockLine? line;

  @override
  State<StockActionSheet> createState() => _StockActionSheetState();
}

class _StockActionSheetState extends State<StockActionSheet> {
  final _qty = TextEditingController();
  final _reason = TextEditingController();
  final _lot = TextEditingController();
  final _serial = TextEditingController();
  final _skuText = TextEditingController();
  String? _warehouseId;
  String? _variantId;
  String? _lotId;
  String? _fromId;
  String? _toId;
  String? _error;
  bool _busy = false;
  bool _negative = false; // adjust: decrease

  String get kind => widget.kind;

  @override
  void initState() {
    super.initState();
    final line = widget.line;
    if (line != null) {
      _warehouseId = line.key.warehouseId;
      _variantId = line.key.variantId;
      _lotId = line.key.lotId;
      _serial.text = line.key.serialNumber ?? '';
      if (kind == StockOpKind.move) {
        _fromId = line.key.locationId;
      } else if (kind != StockOpKind.receive) {
        _fromId = line.key.locationId;
      } else {
        _toId = line.key.locationId;
      }
      if (kind == StockOpKind.cycleCount) {
        _qty.text = formatQty(line.effectiveOnHand);
      }
    }
  }

  @override
  void dispose() {
    _qty.dispose();
    _reason.dispose();
    _lot.dispose();
    _serial.dispose();
    _skuText.dispose();
    super.dispose();
  }

  String get _title => switch (kind) {
    StockOpKind.move => 'Przesunięcie',
    StockOpKind.adjust => 'Korekta stanu',
    StockOpKind.cycleCount => 'Inwentaryzacja',
    _ => 'Przyjęcie towaru',
  };

  Future<void> _submit() async {
    final directory = context.read<DirectoryController>().directory;
    final services = context.read<AppServices>();
    final variantId = _variantId;
    if (variantId == null) {
      setState(() => _error = 'Wybierz towar.');
      return;
    }
    final location =
        directory.locations[kind == StockOpKind.receive ? _toId : _fromId];
    final warehouseId = _warehouseId ?? location?.warehouseId;
    if (warehouseId == null || location == null) {
      setState(() => _error = 'Wybierz lokalizację.');
      return;
    }
    final qty = parseQty(_qty.text);
    if (qty == null) {
      setState(() => _error = 'Podaj ilość.');
      return;
    }
    final sku = directory.skus[variantId];
    final lotNumber = _lot.text.trim();
    final lotId =
        _lotId ??
        (lotNumber.isEmpty
            ? null
            : directory.findLot(variantId, lotNumber)?.id);
    final serial = _serial.text.trim().isEmpty ? null : _serial.text.trim();
    if (sku?.trackLot == true &&
        lotId == null &&
        lotNumber.isEmpty &&
        kind == StockOpKind.receive) {
      setState(() => _error = 'Ten towar wymaga numeru partii.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = services.repo;
      switch (kind) {
        case StockOpKind.move:
          final to = _toId;
          if (to == null) {
            throw const WmsActionException('Wybierz lokalizację docelową.');
          }
          await repo.moveStock(
            warehouseId: warehouseId,
            fromLocationId: location.id,
            toLocationId: to,
            catalogVariantId: variantId,
            lotId: lotId,
            serialNumber: serial,
            quantity: qty,
            reason: _reason.text.trim().isEmpty ? 'Przesunięcie' : _reason.text,
          );
        case StockOpKind.adjust:
          await repo.adjustStock(
            warehouseId: warehouseId,
            locationId: location.id,
            catalogVariantId: variantId,
            lotId: lotId,
            serialNumber: serial,
            delta: _negative ? -qty.abs() : qty.abs(),
            reason: _reason.text,
          );
        case StockOpKind.cycleCount:
          await repo.cycleCount(
            warehouseId: warehouseId,
            locationId: location.id,
            catalogVariantId: variantId,
            lotId: lotId,
            serialNumber: serial,
            countedQuantity: qty,
          );
        default:
          await repo.receiveStock(
            warehouseId: warehouseId,
            locationId: location.id,
            catalogVariantId: variantId,
            lotId: lotId,
            lotNumber: lotNumber,
            serialNumber: serial,
            quantity: qty,
            reason: _reason.text,
          );
      }
      if (mounted) {
        Navigator.pop(context);
        showSnack(
          context,
          '$_title zapisane na urządzeniu — zostanie wysłane przy najbliższej synchronizacji.',
        );
      }
    } on WmsActionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseSku() async {
    final picked = await pickSku(context);
    if (picked == null) return;
    setState(() {
      _variantId = picked.id;
      _lotId = null;
      _skuText.text = '${picked.sku ?? ''} ${picked.name}'.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final directory = context.watch<DirectoryController>().directory;
    final theme = Theme.of(context);
    final sku = _variantId == null ? null : directory.skus[_variantId];
    final fixed = widget.line != null;
    if (_variantId != null && _skuText.text.isEmpty) {
      _skuText.text = directory.skuName(_variantId);
    }
    final locationLabel = switch (kind) {
      StockOpKind.move => 'Z lokalizacji',
      StockOpKind.receive => 'Do lokalizacji',
      _ => 'Lokalizacja',
    };
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_title, style: theme.textTheme.titleLarge),
                    if (widget.line != null)
                      Text(
                        'Teraz w ${directory.locationCode(widget.line!.key.locationId)}: '
                        '${formatQty(widget.line!.effectiveOnHand)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _skuText,
                      readOnly: true,
                      enabled: !fixed,
                      decoration: InputDecoration(
                        labelText: 'Towar',
                        suffixIcon: fixed
                            ? null
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.qr_code_scanner),
                                    onPressed: () async {
                                      final code = await scanCode(
                                        context,
                                        title: 'Skanuj towar',
                                      );
                                      final found = code == null
                                          ? null
                                          : directory.findSku(code);
                                      if (found != null) {
                                        setState(() {
                                          _variantId = found.id;
                                          _lotId = null;
                                          _skuText.text =
                                              '${found.sku ?? ''} ${found.name}'
                                                  .trim();
                                        });
                                      } else if (code != null && mounted) {
                                        setState(
                                          () => _error =
                                              'Nie znaleziono towaru „$code”.',
                                        );
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.list),
                                    onPressed: _chooseSku,
                                  ),
                                ],
                              ),
                      ),
                      onTap: fixed ? null : _chooseSku,
                    ),
                    const SizedBox(height: 12),
                    LocationField(
                      label: locationLabel,
                      warehouseId: _warehouseId,
                      value: kind == StockOpKind.receive ? _toId : _fromId,
                      onChanged: (l) => setState(() {
                        if (kind == StockOpKind.receive) {
                          _toId = l?.id;
                        } else {
                          _fromId = l?.id;
                        }
                        _warehouseId ??= l?.warehouseId;
                      }),
                    ),
                    if (kind == StockOpKind.move) ...[
                      const SizedBox(height: 12),
                      LocationField(
                        label: 'Do lokalizacji',
                        warehouseId: _warehouseId,
                        value: _toId,
                        excludeId: _fromId,
                        onChanged: (l) => _toId = l?.id,
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (kind == StockOpKind.adjust)
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                            value: false,
                            icon: Icon(Icons.add),
                            label: Text('Zwiększ'),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: Icon(Icons.remove),
                            label: Text('Zmniejsz'),
                          ),
                        ],
                        selected: {_negative},
                        onSelectionChanged: (s) =>
                            setState(() => _negative = s.first),
                      ),
                    if (kind == StockOpKind.adjust) const SizedBox(height: 12),
                    TextField(
                      controller: _qty,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: switch (kind) {
                          StockOpKind.cycleCount => 'Policzona ilość',
                          StockOpKind.adjust => 'Wielkość korekty',
                          _ => 'Ilość',
                        },
                      ),
                    ),
                    if (sku?.trackLot == true ||
                        sku?.trackExpiration == true) ...[
                      const SizedBox(height: 12),
                      if (_lotId != null)
                        InputChip(
                          label: Text('Partia ${directory.lotNumber(_lotId)}'),
                          onDeleted: widget.line == null
                              ? () => setState(() => _lotId = null)
                              : null,
                        )
                      else if (kind == StockOpKind.receive)
                        TextField(
                          controller: _lot,
                          decoration: const InputDecoration(
                            labelText: 'Numer partii',
                          ),
                        )
                      else
                        OutlinedButton.icon(
                          icon: const Icon(Icons.label_outline),
                          label: const Text('Wybierz partię'),
                          onPressed: () async {
                            final lot = await pickLot(
                              context,
                              variantId: _variantId!,
                            );
                            if (lot != null) setState(() => _lotId = lot.id);
                          },
                        ),
                    ],
                    if (sku?.trackSerial == true) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _serial,
                        decoration: const InputDecoration(
                          labelText: 'Numer seryjny',
                        ),
                      ),
                    ],
                    if (kind != StockOpKind.cycleCount) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _reason,
                        decoration: InputDecoration(
                          labelText: kind == StockOpKind.adjust
                              ? 'Powód korekty'
                              : 'Powód (opcjonalnie)',
                        ),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: FilledButton.icon(
                onPressed: _busy ? null : _submit,
                icon: const Icon(Icons.check),
                label: const Text('Zapisz'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
