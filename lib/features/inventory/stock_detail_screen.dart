import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import 'stock_action_sheet.dart';

/// One SKU: where it is, how much, with actions per line.
class StockDetailScreen extends StatelessWidget {
  const StockDetailScreen({super.key, required this.variantId});

  final String variantId;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    final sku = directory.skus[variantId];
    return Scaffold(
      appBar: AppBar(title: Text(directory.skuCode(variantId))),
      body: StreamBuilder<List<StockLine>>(
        stream: services.queries.watchStock(),
        builder: (context, snap) {
          final lines =
              (snap.data ?? const <StockLine>[])
                  .where((l) => l.key.variantId == variantId)
                  .toList()
                ..sort(
                  (a, b) => directory
                      .locationCode(a.key.locationId)
                      .compareTo(directory.locationCode(b.key.locationId)),
                );
          final onHand = lines.fold<double>(0, (a, l) => a + l.effectiveOnHand);
          final reserved = lines.fold<double>(
            0,
            (a, l) => a + l.reserved + l.allocated,
          );
          final available = lines.fold<double>(
            0,
            (a, l) => a + l.effectiveAvailable,
          );
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  directory.skuName(variantId),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              InfoRow('Kod kreskowy', sku?.barcode ?? '—'),
              InfoRow(
                'Stan',
                '${formatQty(onHand)} ${sku?.defaultUom ?? 'szt.'}',
              ),
              InfoRow('Zarezerwowane', formatQty(reserved)),
              InfoRow('Dostępne', formatQty(available)),
              if (sku != null && sku.reorderPoint > 0)
                InfoRow('Punkt zamówienia', formatQty(sku.reorderPoint)),
              if (sku != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      if (sku.trackLot)
                        const StatusPill('partie', icon: Icons.label_outline),
                      if (sku.trackSerial)
                        const StatusPill('numery seryjne', icon: Icons.tag),
                      if (sku.trackExpiration)
                        const StatusPill(
                          'data ważności',
                          icon: Icons.hourglass_bottom,
                        ),
                    ],
                  ),
                ),
              const SectionHeader('Lokalizacje'),
              if (lines.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Brak zapasów tego towaru.'),
                ),
              for (final l in lines) _LineTile(line: l, directory: directory),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, required this.directory});

  final StockLine line;
  final WmsDirectory directory;

  @override
  Widget build(BuildContext context) {
    final key = line.key;
    final lot = key.lotId == null ? null : directory.lots[key.lotId];
    final now = DateTime.now();
    final expiry = lot?.expiresAt;
    final expired = expiry != null && expiry.isBefore(now);
    final soon =
        expiry != null &&
        !expired &&
        expiry.isBefore(now.add(const Duration(days: 30)));
    return ListTile(
      leading: const Icon(Icons.place_outlined),
      title: Text(directory.locationCode(key.locationId)),
      subtitle: Text(
        [
          if (lot != null) 'partia ${lot.lotNumber}',
          if (expiry != null) expiryLabel(expiry, now),
          if (key.serialNumber != null) 'S/N ${key.serialNumber}',
          if (line.reserved + line.allocated > 0)
            'rezerwacje ${formatQty(line.reserved + line.allocated)}',
        ].join(' · '),
        style: expired
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : (soon ? TextStyle(color: Colors.orange.shade800) : null),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (line.hasPending)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Tooltip(
                message: 'Na serwerze: ${formatQty(line.onHand)}',
                child: Icon(
                  Icons.cloud_upload_outlined,
                  size: 18,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
              ),
            ),
          Text(
            formatQty(line.effectiveOnHand),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          PopupMenuButton<String>(
            onSelected: (kind) =>
                showStockActionSheet(context, kind: kind, line: line),
            itemBuilder: (_) => const [
              PopupMenuItem(value: StockOpKind.move, child: Text('Przesuń')),
              PopupMenuItem(
                value: StockOpKind.adjust,
                child: Text('Koryguj stan'),
              ),
              PopupMenuItem(
                value: StockOpKind.cycleCount,
                child: Text('Inwentaryzacja'),
              ),
              PopupMenuItem(
                value: StockOpKind.receive,
                child: Text('Przyjmij więcej'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
