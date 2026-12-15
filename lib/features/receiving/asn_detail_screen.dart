import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import '../scan/scanner_page.dart';
import '../sync/entity_sync_banner.dart';
import 'receive_line_sheet.dart';

class AsnDetailScreen extends StatelessWidget {
  const AsnDetailScreen({super.key, required this.asnId});

  final String asnId;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    return StreamBuilder<WmsAsnRow?>(
      stream: services.queries.watchAsn(asnId),
      builder: (context, asnSnap) {
        final asn = asnSnap.data;
        if (asn == null) {
          return Scaffold(
            appBar: AppBar(),
            body: asnSnap.connectionState == ConnectionState.waiting
                ? const Center(child: CircularProgressIndicator())
                : const EmptyState(
                    icon: Icons.search_off,
                    text: 'Awizo nie istnieje',
                  ),
          );
        }
        return StreamBuilder<List<WmsReceivingLineRow>>(
          stream: services.queries.watchReceivingLines(asnId: asnId),
          builder: (context, linesSnap) {
            final lines = linesSnap.data ?? const <WmsReceivingLineRow>[];
            final closed =
                asn.status == AsnStatus.closed ||
                asn.status == AsnStatus.received;
            final short = lines.any((l) => l.receivedQty < l.expectedQty);
            return Scaffold(
              appBar: AppBar(
                title: Text(asn.referenceNumber ?? 'Awizo'),
                actions: [
                  if (!closed)
                    IconButton(
                      tooltip: 'Skanuj towar',
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: () => _scanToReceive(context, asn, lines),
                    ),
                ],
              ),
              body: ListView(
                children: [
                  EntitySyncBanner(
                    entityType: WmsEntityTypes.asn,
                    entityId: asn.id,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        InfoRow('Status', asnStatusLabel(asn.status)),
                        InfoRow(
                          'Magazyn',
                          directory.warehouseName(asn.warehouseId),
                        ),
                        if (asn.expectedAt != null)
                          InfoRow(
                            'Oczekiwane',
                            formatDateTime(asn.expectedAt!),
                          ),
                        if ((asn.notes ?? '').isNotEmpty)
                          InfoRow('Uwagi', asn.notes!),
                      ],
                    ),
                  ),
                  const SectionHeader('Pozycje'),
                  if (lines.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('To awizo nie ma pozycji.'),
                    ),
                  for (final line in lines)
                    _LineTile(
                      line: line,
                      directory: directory,
                      enabled: !closed,
                      onTap: () =>
                          showReceiveLineSheet(context, line: line, asn: asn),
                    ),
                  if (!closed && lines.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.done_all),
                        label: const Text('Zamknij awizo'),
                        onPressed: () => _close(context, services, asn, short),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _scanToReceive(
    BuildContext context,
    WmsAsnRow asn,
    List<WmsReceivingLineRow> lines,
  ) async {
    final directory = context.read<DirectoryController>().directory;
    final code = await scanCode(context, title: 'Skanuj towar');
    if (code == null || !context.mounted) return;
    final sku = directory.findSku(code);
    final line = sku == null
        ? null
        : lines.where((l) => l.catalogVariantId == sku.id).firstOrNull;
    if (line == null) {
      showSnack(
        context,
        sku == null
            ? 'Nie znaleziono towaru o kodzie „$code”.'
            : 'Towar ${sku.sku} nie występuje na tym awizo.',
      );
      return;
    }
    await showReceiveLineSheet(context, line: line, asn: asn);
  }

  Future<void> _close(
    BuildContext context,
    AppServices services,
    WmsAsnRow asn,
    bool short,
  ) async {
    final ok = await confirm(
      context,
      title: 'Zamknąć awizo?',
      message: short
          ? 'Niektóre pozycje nie zostały przyjęte w całości. '
                'Awizo zostanie zamknięte z niedoborem.'
          : 'Wszystkie pozycje zostały przyjęte. Zamknąć awizo?',
      confirmLabel: 'Zamknij',
    );
    if (!ok) return;
    try {
      await services.repo.closeAsn(asn.id, closeWhenShort: short);
      if (context.mounted) showSnack(context, 'Zamknięcie awizo zapisane.');
    } on WmsActionException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.line,
    required this.directory,
    required this.enabled,
    required this.onTap,
  });

  final WmsReceivingLineRow line;
  final WmsDirectory directory;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final received = line.receivedQty;
    final expected = line.expectedQty;
    final progress = expected <= 0
        ? 1.0
        : (received / expected).clamp(0.0, 1.0);
    final complete = received >= expected;
    final failed = line.qcStatus == QcStatus.failed;
    return ListTile(
      enabled: enabled,
      onTap: onTap,
      title: Text(directory.skuName(line.catalogVariantId)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              directory.skuCode(line.catalogVariantId),
              if ((line.lotNumber ?? '').isNotEmpty) 'partia ${line.lotNumber}',
              if (line.qcStatus != QcStatus.pending)
                qcStatusLabel(line.qcStatus),
            ].join(' · '),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            color: failed ? Colors.red : null,
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SyncStatusBadge(line.syncStatus),
          const SizedBox(width: 8),
          Text(
            '${formatQty(received)} / ${formatQty(expected)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: complete ? Theme.of(context).colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
