import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import '../conflicts/conflict_sheet.dart';

/// Shows what is wrong with (or waiting for) one record: conflict, rejected
/// operation (with retry / discard) or "queued". Empty when all is synced.
class EntitySyncBanner extends StatelessWidget {
  const EntitySyncBanner({
    super.key,
    required this.entityType,
    required this.entityId,
  });

  final String entityType;
  final String entityId;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    return StreamBuilder<List<OutboxOperation>>(
      stream: services.engine.outbox.watchUnsettledFor(entityType, entityId),
      builder: (context, opsSnap) {
        final ops = opsSnap.data ?? const <OutboxOperation>[];
        if (ops.isEmpty) return const SizedBox.shrink();
        final scheme = Theme.of(context).colorScheme;
        final conflictOp = ops.where((o) => o.status == OutboxStatus.conflict);
        final failedOp = ops.where((o) => o.status == OutboxStatus.failed);

        if (conflictOp.isNotEmpty) {
          return _Banner(
            color: Colors.orange.shade100,
            textColor: Colors.orange.shade900,
            icon: Icons.warning_amber_rounded,
            text: 'Konflikt: stan na serwerze zmienił się. Wybierz, co zrobić.',
            actions: [
              StreamBuilder<SyncConflict?>(
                stream: services.engine.watchOpenConflictFor(
                  entityType,
                  entityId,
                ),
                builder: (context, snap) => FilledButton(
                  onPressed: snap.data == null
                      ? null
                      : () => showConflictSheet(context, snap.data!),
                  child: const Text('Rozwiąż'),
                ),
              ),
            ],
          );
        }
        if (failedOp.isNotEmpty) {
          final op = failedOp.first;
          return _Banner(
            color: scheme.errorContainer,
            textColor: scheme.onErrorContainer,
            icon: Icons.error_outline,
            text:
                'Serwer odrzucił zmianę: ${describeOpError(op.lastErrorCode, op.lastErrorMessage)}',
            actions: [
              TextButton(
                onPressed: () async {
                  final ok = await confirm(
                    context,
                    title: 'Odrzucić zmiany?',
                    message:
                        'Lokalne zmiany tego rekordu zostaną porzucone, '
                        'a stan wróci do tego z serwera.',
                    confirmLabel: 'Odrzuć',
                    destructive: true,
                  );
                  if (!ok) return;
                  await services.engine.discardLocalChanges(
                    entityType,
                    entityId,
                  );
                  services.scheduler.requestSync();
                },
                child: const Text('Odrzuć zmiany'),
              ),
              FilledButton(
                onPressed: () async {
                  await services.engine.retryFailed(entityType, entityId);
                  services.scheduler.requestSync(ignoreBackoff: true);
                },
                child: const Text('Ponów'),
              ),
            ],
          );
        }
        return _Banner(
          color: scheme.tertiaryContainer,
          textColor: scheme.onTertiaryContainer,
          icon: Icons.cloud_upload_outlined,
          text: ops.length == 1
              ? 'Zmiana czeka na wysłanie do serwera.'
              : 'Zmiany czekają na wysłanie (${ops.length}).',
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.color,
    required this.textColor,
    required this.icon,
    required this.text,
    this.actions = const [],
  });

  final Color color;
  final Color textColor;
  final IconData icon;
  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: TextStyle(color: textColor)),
            ),
          ],
        ),
        if (actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: actions,
            ),
          ),
      ],
    ),
  );
}
