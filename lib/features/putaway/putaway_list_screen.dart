import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import 'putaway_detail_screen.dart';

/// "Moje zadania": the putaway tasks assigned to the signed-in operator.
///
/// Tasks are handed out by a supervisor in the web panel; the operator only
/// works on them (start -> scans -> confirm). The list reads the local
/// database only, so it works offline.
class PutawayListScreen extends StatefulWidget {
  const PutawayListScreen({super.key});

  @override
  State<PutawayListScreen> createState() => _PutawayListScreenState();
}

class _PutawayListScreenState extends State<PutawayListScreen> {
  bool _history = false;

  static const _activeStatuses = {PutawayStatus.open, PutawayStatus.inProgress};
  static const _historyStatuses = {PutawayStatus.done, PutawayStatus.cancelled};

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final userId = context.watch<AuthService>().userId;
    final directory = context.watch<DirectoryController>().directory;
    return Scaffold(
      appBar: AppBar(title: const Text('Moje zadania')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              segments: const [
                ButtonSegment(value: false, label: Text('Aktywne')),
                ButtonSegment(value: true, label: Text('Historia')),
              ],
              selected: {_history},
              onSelectionChanged: (s) => setState(() => _history = s.first),
            ),
          ),
          Expanded(
            child: userId == null
                ? _empty()
                : StreamBuilder<List<WmsPutawayTaskRow>>(
                    // Re-created when the filter or the user changes.
                    key: ValueKey('$userId|$_history'),
                    stream: services.queries.watchPutawayTasks(
                      statuses: _history ? _historyStatuses : _activeStatuses,
                      assignedTo: userId,
                    ),
                    builder: (context, snap) {
                      final tasks = snap.data ?? const <WmsPutawayTaskRow>[];
                      if (tasks.isEmpty) return _empty();
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                        itemCount: tasks.length,
                        itemBuilder: (context, i) =>
                            _TaskCard(task: tasks[i], directory: directory),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _empty() => _history
      ? const EmptyState(
          icon: Icons.history,
          text: 'Brak zakończonych zadań',
          hint: 'Tu pojawią się zadania zakończone i anulowane.',
        )
      : const EmptyState(
          icon: Icons.shelves,
          text: 'Brak przypisanych zadań',
          hint:
              'Kierownik przydziela zadania w panelu webowym. '
              'Nowe zadania pojawią się po synchronizacji.',
        );
}

Color putawayStatusColor(ColorScheme scheme, String status) => switch (status) {
  PutawayStatus.inProgress => scheme.tertiary,
  PutawayStatus.done => scheme.primary,
  PutawayStatus.cancelled => scheme.outline,
  _ => scheme.secondary,
};

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.directory});

  final WmsPutawayTaskRow task;
  final WmsDirectory directory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = putawayStatusColor(theme.colorScheme, task.status);
    final sku = directory.skus[task.catalogVariantId];
    final target = task.targetLocationId == null
        ? 'dowolna lokalizacja'
        : directory.locationCode(task.targetLocationId);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PutawayDetailScreen(taskId: task.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          directory.skuName(task.catalogVariantId),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          directory.skuCode(task.catalogVariantId),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${formatQty(task.quantity)} ${sku?.defaultUom ?? 'szt.'}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${directory.locationCode(task.sourceLocationId)}  →  $target',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusPill(putawayStatusLabel(task.status), color: color),
                  StatusPill(
                    'Priorytet ${task.priority}',
                    color: theme.colorScheme.outline,
                    icon: Icons.flag_outlined,
                  ),
                  if (task.syncStatus != EntitySyncStatus.synced)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SyncStatusIcon(task.syncStatus),
                        const SizedBox(width: 4),
                        Text(
                          syncStatusVisual(task.syncStatus).label,
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
