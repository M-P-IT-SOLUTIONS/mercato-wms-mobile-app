import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import 'putaway_detail_screen.dart';

/// Tasks for moving received goods from staging to their bins.
class PutawayListScreen extends StatefulWidget {
  const PutawayListScreen({super.key});

  @override
  State<PutawayListScreen> createState() => _PutawayListScreenState();
}

class _PutawayListScreenState extends State<PutawayListScreen> {
  bool _showDone = false;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    final statuses = _showDone
        ? null
        : {PutawayStatus.open, PutawayStatus.inProgress};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Odkładanie'),
        actions: [
          IconButton(
            tooltip: _showDone ? 'Tylko aktywne' : 'Pokaż zakończone',
            icon: Icon(
              _showDone ? Icons.visibility : Icons.visibility_off_outlined,
            ),
            onPressed: () => setState(() => _showDone = !_showDone),
          ),
        ],
      ),
      body: StreamBuilder<List<WmsPutawayTaskRow>>(
        stream: services.queries.watchPutawayTasks(statuses: statuses),
        builder: (context, snap) {
          final tasks = snap.data ?? const <WmsPutawayTaskRow>[];
          if (tasks.isEmpty) {
            return const EmptyState(
              icon: Icons.shelves,
              text: 'Brak zadań odkładania',
              hint: 'Zadania powstają po przyjęciu towaru.',
            );
          }
          return ListView.separated(
            itemCount: tasks.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final t = tasks[i];
              final scheme = Theme.of(context).colorScheme;
              final color = switch (t.status) {
                PutawayStatus.inProgress => scheme.tertiary,
                PutawayStatus.done => scheme.primary,
                PutawayStatus.cancelled => scheme.outline,
                _ => scheme.secondary,
              };
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Text('${t.priority}', style: TextStyle(color: color)),
                ),
                title: Text(
                  '${directory.skuName(t.catalogVariantId)} · ${formatQty(t.quantity)} szt.',
                ),
                subtitle: Text(
                  '${directory.locationCode(t.sourceLocationId)} → '
                  '${t.targetLocationId == null ? 'wybierz półkę' : directory.locationCode(t.targetLocationId)}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SyncStatusBadge(t.syncStatus),
                    const SizedBox(width: 8),
                    StatusPill(putawayStatusLabel(t.status), color: color),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PutawayDetailScreen(taskId: t.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
