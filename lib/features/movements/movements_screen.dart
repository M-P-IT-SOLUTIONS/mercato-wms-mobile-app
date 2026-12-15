import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/operation_text.dart';
import '../../ui/widgets.dart';

/// Server movement history, with operations that are still queued on top.
class MovementsScreen extends StatelessWidget {
  const MovementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    return Scaffold(
      appBar: AppBar(title: const Text('Historia ruchów')),
      body: StreamBuilder<List<WmsStockOpRow>>(
        stream: services.repo.watchStockOps(),
        builder: (context, opsSnap) {
          final queued = (opsSnap.data ?? const <WmsStockOpRow>[])
              .where((o) => o.syncStatus != EntitySyncStatus.synced)
              .toList();
          return StreamBuilder<List<WmsMovementRow>>(
            stream: services.queries.watchMovements(),
            builder: (context, snap) {
              final movements = snap.data ?? const <WmsMovementRow>[];
              if (movements.isEmpty && queued.isEmpty) {
                return const EmptyState(
                  icon: Icons.history,
                  text: 'Brak ruchów',
                  hint: 'Historia pojawi się po synchronizacji.',
                );
              }
              return ListView(
                children: [
                  if (queued.isNotEmpty) ...[
                    const SectionHeader('Czeka na wysłanie'),
                    for (final op in queued)
                      ListTile(
                        leading: SyncStatusIcon(op.syncStatus),
                        title: Text(
                          describeStockOp(op.kind, op.payload, directory),
                        ),
                        subtitle: Text(formatDateTime(op.localUpdatedAt)),
                      ),
                    const SectionHeader('Zatwierdzone'),
                  ],
                  for (final m in movements)
                    ListTile(
                      leading: Icon(movementTypeIcon(m.type)),
                      title: Text(
                        '${movementTypeLabel(m.type)} · ${formatQty(m.quantity)} szt. '
                        '${directory.skuCode(m.catalogVariantId)}',
                      ),
                      subtitle: Text(
                        [
                          '${directory.locationCode(m.locationFromId)} → ${directory.locationCode(m.locationToId)}',
                          formatDateTime(m.performedAt),
                          if ((m.reason ?? '').isNotEmpty) m.reason!,
                        ].join(' · '),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
