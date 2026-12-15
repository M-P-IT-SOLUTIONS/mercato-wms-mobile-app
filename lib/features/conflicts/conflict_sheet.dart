import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/operation_text.dart';

Future<void> showConflictSheet(BuildContext context, SyncConflict conflict) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => MultiProvider(
        providers: [
          Provider.value(value: context.read<AppServices>()),
          ChangeNotifierProvider.value(
            value: context.read<DirectoryController>(),
          ),
        ],
        child: ConflictResolutionSheet(conflict: conflict),
      ),
    );

/// Compares what the user did on the device with the current server state and
/// offers the two resolutions (decision D14): send the action again on top of
/// the server state, or accept the server state.
class ConflictResolutionSheet extends StatelessWidget {
  const ConflictResolutionSheet({super.key, required this.conflict});

  final SyncConflict conflict;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    final server = conflict.serverRecord == null
        ? null
        : RemoteRecord.fromJson(conflict.serverRecord!);
    final serverGone = server == null || server.isDeleted;
    final labels = conflictFieldLabels[conflict.entityType] ?? const {};

    Future<void> resolve(Future<void> Function(int) action, String msg) async {
      await action(conflict.id);
      services.scheduler.requestSync();
      if (context.mounted) {
        Navigator.of(context).pop();
        showSnack(context, msg);
      }
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Konflikt', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              serverGone
                  ? 'Ten rekord nie istnieje już na serwerze. Nic nie zostało nadpisane.'
                  : 'Stan na serwerze zmienił się, zanim Twoja akcja do niego dotarła. '
                        'Nic nie zostało nadpisane.',
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<OutboxOperation>>(
              stream: services.engine.outbox.watchUnsettledFor(
                conflict.entityType,
                conflict.entityId,
              ),
              builder: (context, snap) {
                final ops = snap.data ?? const [];
                if (ops.isEmpty) return const SizedBox.shrink();
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Twoje akcje',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        for (final op in ops)
                          Text('• ${describeOperation(op, directory)}'),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            if (labels.isNotEmpty && !serverGone)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Table(
                    columnWidths: const {
                      0: FlexColumnWidth(1.2),
                      1: FlexColumnWidth(1),
                      2: FlexColumnWidth(1),
                    },
                    children: [
                      TableRow(
                        children: [
                          const SizedBox.shrink(),
                          Text(
                            'Na urządzeniu',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            'Na serwerze',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                      for (final entry in labels.entries)
                        TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(entry.value),
                            ),
                            Text(
                              conflictValue(
                                entry.key,
                                conflict.localPayload[entry.key],
                                directory,
                              ),
                            ),
                            Text(
                              conflictValue(
                                entry.key,
                                server.fields[entry.key],
                                directory,
                              ),
                              style: TextStyle(
                                fontWeight:
                                    '${conflict.localPayload[entry.key]}' !=
                                        '${server.fields[entry.key]}'
                                    ? FontWeight.bold
                                    : null,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            if (server?.updatedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Zmiana na serwerze: ${formatDateTime(server!.updatedAt!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 20),
            if (!serverGone)
              FilledButton.icon(
                onPressed: () => resolve(
                  services.engine.resolveKeepLocal,
                  'Twoja akcja zostanie wysłana ponownie',
                ),
                icon: const Icon(Icons.replay),
                label: const Text('Wyślij moją akcję ponownie'),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => resolve(
                services.engine.resolveTakeServer,
                'Przyjęto stan z serwera',
              ),
              icon: const Icon(Icons.cloud_download_outlined),
              label: Text(
                serverGone ? 'Usuń moje zmiany' : 'Weź stan z serwera',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
