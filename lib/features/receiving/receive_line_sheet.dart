import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../scan/pickers.dart';
import '../scan/scanner_page.dart';
import '../sync/entity_sync_banner.dart';

Future<void> showReceiveLineSheet(
  BuildContext context, {
  required WmsReceivingLineRow line,
  required WmsAsnRow asn,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => MultiProvider(
    providers: [
      Provider.value(value: context.read<AppServices>()),
      ChangeNotifierProvider.value(value: context.read<DirectoryController>()),
    ],
    child: ReceiveLineSheet(line: line, asn: asn),
  ),
);

/// Receives a quantity on one ASN line. Works offline: the quantity is added
/// to the local line at once and the server gets the new absolute total.
class ReceiveLineSheet extends StatefulWidget {
  const ReceiveLineSheet({super.key, required this.line, required this.asn});

  final WmsReceivingLineRow line;
  final WmsAsnRow asn;

  @override
  State<ReceiveLineSheet> createState() => _ReceiveLineSheetState();
}

class _ReceiveLineSheetState extends State<ReceiveLineSheet> {
  late final TextEditingController _qty;
  final _lot = TextEditingController();
  final _serials = TextEditingController();
  final _reason = TextEditingController();
  String _qc = QcStatus.passed;
  String? _stagingId;
  String? _error;
  bool _busy = false;

  WmsReceivingLineRow get line => widget.line;

  @override
  void initState() {
    super.initState();
    final remaining = (line.expectedQty - line.receivedQty).clamp(
      0.0,
      double.infinity,
    );
    _qty = TextEditingController(
      text: remaining > 0 ? formatQty(remaining) : '',
    );
    _stagingId = line.targetStagingLocationId;
  }

  @override
  void dispose() {
    _qty.dispose();
    _lot.dispose();
    _serials.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _save(WmsSkuRow? sku) async {
    final qty = parseQty(_qty.text);
    if (qty == null || qty <= 0) {
      setState(() => _error = 'Podaj ilość większą od zera.');
      return;
    }
    final serials = _serials.text
        .split(RegExp(r'[\s,;]+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (sku?.trackSerial == true) {
      if (serials.length != qty.round() || qty != qty.roundToDouble()) {
        setState(
          () => _error =
              'Podaj dokładnie ${formatQty(qty)} numerów seryjnych (podano ${serials.length}).',
        );
        return;
      }
      if (serials.toSet().length != serials.length) {
        setState(() => _error = 'Numery seryjne nie mogą się powtarzać.');
        return;
      }
    }
    if (sku?.trackLot == true &&
        _lot.text.trim().isEmpty &&
        (line.lotNumber ?? '').isEmpty) {
      setState(() => _error = 'Ten towar wymaga numeru partii.');
      return;
    }
    final total = line.receivedQty + qty;
    if (total > line.expectedQty * 1.0001) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Nadwyżka'),
          content: Text(
            'Przyjmujesz ${formatQty(total)} szt., a oczekiwano ${formatQty(line.expectedQty)} szt. '
            'Kontynuować?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Anuluj'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Przyjmij'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final services = context.read<AppServices>();
    final directory = context.read<DirectoryController>().directory;
    try {
      final lotNumber = _lot.text.trim();
      await services.repo.receiveLine(
        line.id,
        quantity: qty,
        qcStatus: _qc,
        stagingLocationId: _stagingId,
        lotNumber: lotNumber.isEmpty ? null : lotNumber,
        lotId: lotNumber.isEmpty
            ? null
            : directory.findLot(line.catalogVariantId, lotNumber)?.id,
        serialNumbers: serials.isEmpty ? null : serials,
        rejectionReason: _qc == QcStatus.failed ? _reason.text : null,
      );
      if (mounted) {
        Navigator.pop(context);
        showSnack(
          context,
          'Przyjęto ${formatQty(qty)} szt. — zapisane na urządzeniu.',
        );
      }
    } on WmsActionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final directory = context.watch<DirectoryController>().directory;
    final sku = directory.skus[line.catalogVariantId];
    final theme = Theme.of(context);
    final needsLot = sku?.trackLot == true || sku?.trackExpiration == true;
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
                    Text(
                      directory.skuName(line.catalogVariantId),
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      '${directory.skuCode(line.catalogVariantId)} · przyjęto ${formatQty(line.receivedQty)} '
                      'z ${formatQty(line.expectedQty)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    EntitySyncBanner(
                      entityType: WmsEntityTypes.receivingLine,
                      entityId: line.id,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _qty,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText:
                            'Przyjmowana ilość${sku?.defaultUom == null ? '' : ' (${sku!.defaultUom})'}',
                        suffixIcon: IconButton(
                          tooltip: 'Skanuj kod towaru (+1)',
                          icon: const Icon(Icons.qr_code_scanner),
                          onPressed: () async {
                            final code = await scanCode(
                              context,
                              title: 'Skanuj towar',
                            );
                            if (code == null) return;
                            final found = directory.findSku(code);
                            if (found?.id == line.catalogVariantId) {
                              final cur = parseQty(_qty.text) ?? 0;
                              setState(() => _qty.text = formatQty(cur + 1));
                            } else if (mounted) {
                              setState(() => _error = 'To nie jest ten towar.');
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: QcStatus.passed,
                          icon: Icon(Icons.check_circle_outline),
                          label: Text('Kontrola OK'),
                        ),
                        ButtonSegment(
                          value: QcStatus.failed,
                          icon: Icon(Icons.cancel_outlined),
                          label: Text('Odrzucone'),
                        ),
                      ],
                      selected: {_qc},
                      onSelectionChanged: (s) => setState(() => _qc = s.first),
                    ),
                    if (_qc == QcStatus.failed) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _reason,
                        decoration: const InputDecoration(
                          labelText: 'Powód odrzucenia',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    LocationField(
                      label: 'Lokalizacja przyjęcia',
                      warehouseId: widget.asn.warehouseId,
                      value: _stagingId,
                      onChanged: (l) => _stagingId = l?.id,
                    ),
                    if (needsLot) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _lot,
                        decoration: InputDecoration(
                          labelText: 'Numer partii',
                          helperText: (line.lotNumber ?? '').isEmpty
                              ? null
                              : 'Poprzednio: ${line.lotNumber}',
                        ),
                      ),
                    ],
                    if (sku?.trackSerial == true) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _serials,
                        minLines: 2,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Numery seryjne',
                          helperText:
                              'Oddziel spacją, przecinkiem lub nową linią.',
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
                onPressed: _busy ? null : () => _save(sku),
                icon: const Icon(Icons.check),
                label: const Text('Przyjmij'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
