import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/task_labels.dart';
import '../../ui/widgets.dart';
import '../putaway/putaway_detail_screen.dart';
import 'task_detail_screen.dart';

/// "Zadania": the common queue of the signed-in operator: putaway tasks and
/// the universal tasks (receiving, quality, picking, packing, dispatch,
/// transfer), the most urgent first (priority ascending, then the oldest).
/// Segments: active / needs attention (blocked, awaiting approval) / history.
///
/// Reads the local database only, so it works offline.
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  WorkSegment _segment = WorkSegment.active;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final userId = context.watch<AuthService>().userId;
    final directory = context.watch<DirectoryController>().directory;
    return Scaffold(
      appBar: AppBar(title: const Text('Zadania')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: userId == null
                ? _segments(const {})
                : StreamBuilder<Map<WorkSegment, int>>(
                    stream: services.queries.watchWorkCounts(userId),
                    builder: (context, snap) =>
                        _segments(snap.data ?? const {}),
                  ),
          ),
          Expanded(
            child: userId == null
                ? _empty()
                : StreamBuilder<List<WorkItem>>(
                    // Re-created when the segment or the user changes.
                    key: ValueKey('$userId|${_segment.name}'),
                    stream: services.queries.watchWorkQueue(
                      userId: userId,
                      segment: _segment,
                    ),
                    builder: (context, snap) {
                      final items = snap.data ?? const <WorkItem>[];
                      if (items.isEmpty) return _empty();
                      return ListView.builder(
                        key: const ValueKey('task-list'),
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                        itemCount: items.length,
                        itemBuilder: (context, i) =>
                            WorkItemCard(item: items[i], directory: directory),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _segments(Map<WorkSegment, int> counts) =>
      SegmentedButton<WorkSegment>(
        key: const ValueKey('task-segments'),
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        segments: [
          for (final s in WorkSegment.values)
            ButtonSegment(
              value: s,
              label: Text(
                counts[s] == null || counts[s] == 0
                    ? workSegmentLabel(s)
                    : '${workSegmentLabel(s)} (${counts[s]})',
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
            ),
        ],
        selected: {_segment},
        onSelectionChanged: (s) => setState(() => _segment = s.first),
      );

  Widget _empty() => switch (_segment) {
    WorkSegment.active => const EmptyState(
      icon: Icons.assignment_outlined,
      text: 'Brak przypisanych zadań',
      hint:
          'Kierownik przydziela zadania w panelu webowym. '
          'Nowe zadania pojawią się po synchronizacji.',
    ),
    WorkSegment.attention => const EmptyState(
      icon: Icons.fact_check_outlined,
      text: 'Nic nie czeka na kierownika',
      hint: 'Tu są zadania zablokowane oraz czekające na zatwierdzenie.',
    ),
    WorkSegment.history => const EmptyState(
      icon: Icons.history,
      text: 'Brak zakończonych zadań',
      hint: 'Tu pojawią się zadania zakończone i anulowane.',
    ),
  };
}

/// One row of the queue (putaway or universal task).
class WorkItemCard extends StatelessWidget {
  const WorkItemCard({super.key, required this.item, required this.directory});

  final WorkItem item;
  final WmsDirectory directory;

  void _open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => item.isPutaway
          ? PutawayDetailScreen(taskId: item.id)
          : TaskDetailScreen(taskId: item.id),
    ),
  );

  (String title, String subtitle) _texts() {
    final p = item.putawayRow;
    if (p != null) {
      final target = p.targetLocationId == null
          ? 'dowolna lokalizacja'
          : directory.locationCode(p.targetLocationId);
      return (
        '${directory.skuName(p.catalogVariantId)} · ${formatQty(p.quantity)}',
        '${directory.locationCode(p.sourceLocationId)}  →  $target',
      );
    }
    final t = item.taskRow!;
    final plan = TaskPlan(t.taskType, t.payload);
    final title = t.reference.isEmpty ? taskTypeLabel(t.taskType) : t.reference;
    String loc(String? id) => directory.locationCode(id);
    final subtitle = switch (t.taskType) {
      TaskType.receiving => [
        if (plan.carrier != null) plan.carrier!,
        if (plan.expectedVehiclePlate != null) plan.expectedVehiclePlate!,
      ].join(' · '),
      TaskType.quality =>
        '${plan.lines.length} poz. awizo${t.sourceRef == null ? '' : ' · ${t.sourceRef}'}',
      TaskType.picking =>
        '${plan.lines.length} poz. → ${loc(plan.pickToLocationId)}',
      TaskType.packing =>
        '${plan.lines.length} poz. · ${loc(plan.packFromLocationId)}',
      TaskType.dispatch =>
        '${plan.expectedPackages.length} paczek${plan.carrier == null ? '' : ' · ${plan.carrier}'}',
      TaskType.transfer =>
        '${loc(plan.fromLocationId)}  →  ${loc(plan.toLocationId)}',
      _ => '',
    };
    return (title, subtitle);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (title, subtitle) = _texts();
    final color = taskStatusColor(theme.colorScheme, item.status);
    return Card(
      key: ValueKey('work-${item.id}'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(taskTypeIcon(item.taskType), size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                      ],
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
                  StatusPill(
                    taskTypeLabel(item.taskType),
                    color: theme.colorScheme.secondary,
                  ),
                  StatusPill(taskStatusLabel(item.status), color: color),
                  StatusPill(
                    'Priorytet ${item.priority}',
                    color: theme.colorScheme.outline,
                    icon: Icons.flag_outlined,
                  ),
                  if (item.syncStatus != EntitySyncStatus.synced)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SyncStatusIcon(item.syncStatus),
                        const SizedBox(width: 4),
                        Text(
                          syncStatusVisual(item.syncStatus).label,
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
