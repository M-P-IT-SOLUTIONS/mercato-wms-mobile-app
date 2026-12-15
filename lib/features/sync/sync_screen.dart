import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/operation_text.dart';
import '../../ui/widgets.dart';
import '../conflicts/conflict_sheet.dart';
import 'sync_controller.dart';

/// Everything about synchronization in one place: state, queue, conflicts and
/// rejected changes.
class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final sync = context.watch<SyncController>();
    final directory = context.watch<DirectoryController>().directory;
    final state = sync.state;

    return Scaffold(
      appBar: AppBar(title: const Text('Synchronizacja')),
      body: StreamBuilder<List<OutboxOperation>>(
        stream: services.engine.outbox.watchRecent(limit: 200),
        builder: (context, snap) {
          final ops = snap.data ?? const <OutboxOperation>[];
          final attention = ops
              .where(
                (o) =>
                    o.status == OutboxStatus.failed ||
                    o.status == OutboxStatus.conflict,
              )
              .toList();
          final queue = ops
              .where(
                (o) =>
                    o.status == OutboxStatus.pending ||
                    o.status == OutboxStatus.inFlight,
              )
              .toList();
          final done = ops
              .where((o) => o.status == OutboxStatus.done)
              .take(20)
              .toList();
          return ListView(
            children: [
              _StatusCard(sync: sync),
              if (attention.isNotEmpty) ...[
                const SectionHeader('Wymaga uwagi'),
                for (final op in attention)
                  _OpTile(op: op, directory: directory, services: services),
              ],
              SectionHeader('Kolejka do wysłania (${queue.length})'),
              if (queue.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Wszystko wysłane.'),
                )
              else
                for (final op in queue)
                  _OpTile(op: op, directory: directory, services: services),
              if (done.isNotEmpty) ...[
                const SectionHeader('Ostatnio wysłane'),
                for (final op in done)
                  _OpTile(op: op, directory: directory, services: services),
              ],
              if (state.lastError != null) ...[
                const SectionHeader('Ostatni błąd'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(state.lastError!),
                ),
              ],
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.sync});

  final SyncController sync;

  @override
  Widget build(BuildContext context) {
    final state = sync.state;
    final result = state.lastResult;
    final label = switch (state.phase) {
      SyncPhase.syncing => 'Trwa synchronizacja…',
      SyncPhase.idle => 'Zsynchronizowano',
      SyncPhase.offline => 'Brak połączenia z serwerem',
      SyncPhase.authRequired => 'Wymagane ponowne logowanie',
      SyncPhase.error => 'Błąd synchronizacji',
    };
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              state.lastSyncedAt == null
                  ? 'Jeszcze nie synchronizowano.'
                  : 'Ostatnia udana synchronizacja: ${formatDateTime(state.lastSyncedAt!)}',
            ),
            if (result != null) ...[
              const SizedBox(height: 4),
              Text(
                describeSyncResult(result),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: sync.isSyncing
                  ? null
                  : () async {
                      final r = await sync.syncNow();
                      if (context.mounted) {
                        showSnack(context, describeSyncResult(r));
                      }
                    },
              icon: const Icon(Icons.sync),
              label: const Text('Synchronizuj teraz'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpTile extends StatelessWidget {
  const _OpTile({
    required this.op,
    required this.directory,
    required this.services,
  });

  final OutboxOperation op;
  final WmsDirectory directory;
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (op.status) {
      OutboxStatus.failed => (Icons.error_outline, scheme.error),
      OutboxStatus.conflict => (
        Icons.warning_amber_rounded,
        Colors.orange.shade800,
      ),
      OutboxStatus.done => (Icons.check_circle_outline, scheme.primary),
      _ => (Icons.schedule, scheme.tertiary),
    };
    final detail = [
      outboxStatusLabel(op.status),
      formatDateTime(op.createdAt),
      if (op.attempts > 0) 'próby: ${op.attempts}',
      if (op.status == OutboxStatus.failed)
        describeOpError(op.lastErrorCode, op.lastErrorMessage),
    ].join(' · ');
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(describeOperation(op, directory)),
      subtitle: Text(detail),
      isThreeLine: op.status == OutboxStatus.failed,
      trailing: switch (op.status) {
        OutboxStatus.conflict => TextButton(
          onPressed: () async {
            final c = await services.engine.openConflictFor(
              op.entityType,
              op.entityId,
            );
            if (c != null && context.mounted) showConflictSheet(context, c);
          },
          child: const Text('Rozwiąż'),
        ),
        OutboxStatus.failed => PopupMenuButton<String>(
          onSelected: (v) async {
            if (v == 'retry') {
              await services.engine.retryFailed(op.entityType, op.entityId);
              services.scheduler.requestSync(ignoreBackoff: true);
            } else {
              await services.engine.discardLocalChanges(
                op.entityType,
                op.entityId,
              );
              services.scheduler.requestSync();
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'retry', child: Text('Ponów')),
            PopupMenuItem(value: 'discard', child: Text('Odrzuć zmiany')),
          ],
        ),
        _ => null,
      },
    );
  }
}
