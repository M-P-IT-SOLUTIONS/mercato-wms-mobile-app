import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import '../scan/scanner_page.dart';
import 'stock_action_sheet.dart';
import 'stock_detail_screen.dart';

/// Stock per SKU (sum over locations), including operations that are still
/// waiting to be sent.
class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _query = '';
  bool _onlyLow = false;
  String? _warehouseId;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final dirController = context.watch<DirectoryController>();
    final directory = dirController.directory;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zapasy'),
        actions: [
          IconButton(
            tooltip: 'Tylko niski stan',
            icon: Icon(
              _onlyLow ? Icons.trending_down : Icons.trending_down_outlined,
            ),
            isSelected: _onlyLow,
            onPressed: () => setState(() => _onlyLow = !_onlyLow),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: SearchBar(
              controller: _search,
              hintText: 'Szukaj towaru, SKU, kodu',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              trailing: [
                IconButton(
                  tooltip: 'Skanuj',
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () async {
                    final code = await scanCode(context, title: 'Skanuj towar');
                    if (code == null) return;
                    _search.text = code;
                    setState(() => _query = code.trim().toLowerCase());
                  },
                ),
              ],
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showStockActionSheet(context, kind: StockOpKind.receive),
        icon: const Icon(Icons.add_box_outlined),
        label: const Text('Przyjmij towar'),
      ),
      body: Column(
        children: [
          if (dirController.multiWarehouse)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Wszystkie magazyny'),
                      selected: _warehouseId == null,
                      onSelected: (_) => setState(() => _warehouseId = null),
                    ),
                  ),
                  for (final w in directory.warehouses.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(w.name),
                        selected: _warehouseId == w.id,
                        onSelected: (_) => setState(() => _warehouseId = w.id),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<List<StockLine>>(
              stream: services.queries.watchStock(warehouseId: _warehouseId),
              builder: (context, snap) {
                final lines = snap.data ?? const <StockLine>[];
                final bySku = <String, List<StockLine>>{};
                for (final l in lines) {
                  bySku.putIfAbsent(l.key.variantId, () => []).add(l);
                }
                var ids = bySku.keys.toList()
                  ..sort(
                    (a, b) =>
                        directory.skuCode(a).compareTo(directory.skuCode(b)),
                  );
                if (_query.isNotEmpty) {
                  final exact = directory.findSku(_query);
                  ids = ids.where((id) {
                    if (exact != null) return id == exact.id;
                    final s = directory.skus[id];
                    return '${s?.sku} ${s?.name} ${s?.barcode}'
                        .toLowerCase()
                        .contains(_query);
                  }).toList();
                }
                if (_onlyLow) {
                  ids = ids.where((id) {
                    final s = directory.skus[id];
                    final total = bySku[id]!.fold<double>(
                      0,
                      (a, l) => a + l.effectiveAvailable,
                    );
                    return s != null &&
                        s.reorderPoint > 0 &&
                        total <= s.reorderPoint;
                  }).toList();
                }
                if (ids.isEmpty) {
                  return const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    text: 'Brak pozycji',
                    hint: 'Zmień filtr albo poczekaj na synchronizację.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: ids.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final id = ids[i];
                    final group = bySku[id]!;
                    final sku = directory.skus[id];
                    final onHand = group.fold<double>(
                      0,
                      (a, l) => a + l.effectiveOnHand,
                    );
                    final available = group.fold<double>(
                      0,
                      (a, l) => a + l.effectiveAvailable,
                    );
                    final pending = group.any((l) => l.hasPending);
                    final low =
                        sku != null &&
                        sku.reorderPoint > 0 &&
                        available <= sku.reorderPoint;
                    return ListTile(
                      title: Text(directory.skuName(id)),
                      subtitle: Text(
                        '${directory.skuCode(id)} · ${group.length} lok. · dostępne ${formatQty(available)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (pending)
                            Tooltip(
                              message: 'Zawiera zmiany czekające na wysłanie',
                              child: Icon(
                                Icons.cloud_upload_outlined,
                                size: 18,
                                color: Theme.of(context).colorScheme.tertiary,
                              ),
                            ),
                          if (low)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.trending_down,
                                size: 18,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          const SizedBox(width: 8),
                          Text(
                            formatQty(onHand),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => StockDetailScreen(variantId: id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
