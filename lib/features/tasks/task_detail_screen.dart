import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_config.dart';
import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/task_labels.dart';
import '../../ui/terminal_widgets.dart';
import '../../ui/widgets.dart';
import '../sync/entity_sync_banner.dart';
import 'report_problem_sheet.dart';
import 'runners/dispatch_runner.dart';
import 'runners/packing_runner.dart';
import 'runners/picking_runner.dart';
import 'runners/quality_runner.dart';
import 'runners/receiving_runner.dart';
import 'runners/task_runner.dart';
import 'runners/transfer_runner.dart';

/// One universal task (`wms.task`): plan summary, "Rozpocznij", the guided
/// run of its type with "Zgłoś problem", and the outcome after "Zakończ".
class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _start(AppServices services, String id) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await services.repo.startTask(id);
    } on WmsActionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _report(AppServices services, String id) async {
    final report = await showReportProblemSheet(context);
    if (report == null || !mounted) return;
    try {
      await services.repo.reportTaskException(
        id,
        code: report.code,
        message: report.message,
      );
    } on WmsActionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    final auth = context.watch<AuthService>();
    final config = services.config;
    return StreamBuilder<WmsTaskRow?>(
      stream: services.queries.watchTask(widget.taskId),
      builder: (context, snap) {
        final t = snap.data;
        if (t == null) {
          return Scaffold(
            appBar: AppBar(),
            body: snap.connectionState == ConnectionState.waiting
                ? const Center(child: CircularProgressIndicator())
                : const EmptyState(
                    icon: Icons.search_off,
                    text: 'Zadanie nie istnieje',
                  ),
          );
        }
        final mine = auth.userId != null && t.assignedTo == auth.userId;
        final canWork =
            t.status == TaskStatus.open || t.status == TaskStatus.inProgress;
        return Scaffold(
          appBar: AppBar(title: Text(taskTypeLabel(t.taskType))),
          body: ListView(
            key: const ValueKey('task-detail'),
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              EntitySyncBanner(entityType: WmsEntityTypes.task, entityId: t.id),
              TaskSummaryCard(task: t, directory: directory),
              if (t.status == TaskStatus.inProgress &&
                  t.approval?['decision'] == 'rejected')
                _RejectedBanner(approval: t.approval!),
              if (!canWork) ...[
                TaskOutcomeCard(task: t),
                TaskResultSection(task: t, directory: directory),
              ] else if (!mine)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'To zadanie jest przypisane do innej osoby.',
                    textAlign: TextAlign.center,
                  ),
                )
              else if (t.status == TaskStatus.open)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: BigButton(
                    key: const ValueKey('start-task'),
                    icon: Icons.play_arrow,
                    label: 'Rozpocznij',
                    onPressed: _busy ? null : () => _start(services, t.id),
                  ),
                )
              else ...[
                _runner(services, t, directory, auth, config),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: BigButton(
                    key: const ValueKey('report-problem'),
                    icon: Icons.report_problem_outlined,
                    label: 'Zgłoś problem',
                    destructive: true,
                    onPressed: () => _report(services, t.id),
                  ),
                ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: ScanMessage(text: _error!, ok: false),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _runner(
    AppServices services,
    WmsTaskRow t,
    WmsDirectory directory,
    AuthService auth,
    AppConfig config,
  ) {
    final ctx = TaskRunnerContext(
      task: t,
      directory: directory,
      operatorName: _operatorName(auth),
      ssccPrefix: config.ssccCompanyPrefix,
      onComplete: (result) => services.repo.completeTask(t.id, result: result),
      onDraft: (draft) => services.repo.saveTaskDraft(t.id, draft),
    );
    final key = ValueKey('runner-${t.id}');
    return switch (t.taskType) {
      TaskType.receiving => ReceivingRunner(key: key, ctx: ctx),
      TaskType.quality => QualityRunner(key: key, ctx: ctx),
      TaskType.picking => PickingRunner(key: key, ctx: ctx),
      TaskType.packing => PackingRunner(key: key, ctx: ctx),
      TaskType.dispatch => DispatchRunner(key: key, ctx: ctx),
      TaskType.transfer => TransferRunner(key: key, ctx: ctx),
      _ => const Padding(
        padding: EdgeInsets.all(16),
        child: NoteBox(
          warning: true,
          text:
              'Ten typ zadania nie ma jeszcze ekranu w tej wersji aplikacji. '
              'Zgłoś problem, aby przekazać zadanie kierownikowi.',
        ),
      ),
    };
  }

  static String _operatorName(AuthService auth) {
    final email = auth.email;
    if (email == null || email.isEmpty) return '';
    final local = email.split('@').first;
    return local.isEmpty ? '' : local;
  }
}

// ----------------------------------------------------------------- parts --

/// Header card: type, reference, status, priority and the plan in words.
class TaskSummaryCard extends StatelessWidget {
  const TaskSummaryCard({
    super.key,
    required this.task,
    required this.directory,
  });

  final WmsTaskRow task;
  final WmsDirectory directory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = TaskPlan(task.taskType, task.payload);
    final facts = _planFacts(plan);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(taskTypeIcon(task.taskType), size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      task.reference.isEmpty
                          ? taskTypeLabel(task.taskType)
                          : task.reference,
                      key: const ValueKey('task-reference'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (task.sourceRef != null)
                Text(
                  'Dokument: ${task.sourceRef}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  StatusPill(
                    taskTypeLabel(task.taskType),
                    color: theme.colorScheme.secondary,
                  ),
                  StatusPill(
                    taskStatusLabel(task.status),
                    color: taskStatusColor(theme.colorScheme, task.status),
                  ),
                  StatusPill(
                    'Priorytet ${task.priority}',
                    color: theme.colorScheme.outline,
                    icon: Icons.flag_outlined,
                  ),
                ],
              ),
              if (facts.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final f in facts)
                  Text(f, style: theme.textTheme.titleMedium),
              ],
              if (plan.lines.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final l in plan.lines)
                  Text(
                    '${formatQty(l.quantity)} × ${directory.skuName(l.variantId)} '
                    '(${l.sku ?? directory.skuCode(l.variantId)})',
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<String> _planFacts(TaskPlan plan) {
    String loc(String? id) => directory.locationCode(id);
    return switch (task.taskType) {
      TaskType.receiving => [
        if (plan.carrier != null) 'Przewoźnik: ${plan.carrier}',
        if (plan.expectedVehiclePlate != null)
          'Pojazd: ${plan.expectedVehiclePlate}',
        if (plan.stagingLocationId != null)
          'Rampa / bufor: ${loc(plan.stagingLocationId)}',
      ],
      TaskType.quality => [
        if (plan.stagingLocationId != null)
          'Towar w: ${loc(plan.stagingLocationId)}',
      ],
      TaskType.picking => ['Dostarcz do: ${loc(plan.pickToLocationId)}'],
      TaskType.packing => [
        'Pakuj z: ${loc(plan.packFromLocationId)}',
        'Wysyłka: ${loc(plan.outboundLocationId)}',
      ],
      TaskType.dispatch => [
        if (plan.carrier != null) 'Przewoźnik: ${plan.carrier}',
        if (plan.expectedVehiclePlate != null)
          'Pojazd: ${plan.expectedVehiclePlate}',
        'Paczek: ${plan.expectedPackages.length}',
      ],
      TaskType.transfer => [
        '${loc(plan.fromLocationId)}  →  ${loc(plan.toLocationId)}'
            '${plan.unit == 'pallet' ? ' (cała paleta)' : ''}',
      ],
      _ => const [],
    };
  }
}

/// After a supervisor sent the task back (`reject`): why, and that the work
/// continues with the earlier entries.
class _RejectedBanner extends StatelessWidget {
  const _RejectedBanner({required this.approval});

  final Map<String, dynamic> approval;

  @override
  Widget build(BuildContext context) {
    final comment = approval['comment'] as String?;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: NoteBox(
        key: const ValueKey('rejected-banner'),
        warning: true,
        icon: Icons.undo,
        text:
            'Kierownik odrzucił wynik i zwrócił zadanie do poprawy'
            '${comment == null || comment.isEmpty ? '.' : ': „$comment”.'}'
            ' Popraw dane i zakończ ponownie (podpisy trzeba złożyć jeszcze raz).',
      ),
    );
  }
}

/// What happened to a task that is no longer workable.
class TaskOutcomeCard extends StatelessWidget {
  const TaskOutcomeCard({super.key, required this.task});

  final WmsTaskRow task;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reasonText = approvalReasonsText(task.approval);
    final exception = task.exception;
    final syncStatus = task.syncStatus;
    final (
      IconData icon,
      String title,
      String text,
      Color bg,
      Color fg,
    ) = switch ((task.status, syncStatus)) {
      (TaskStatus.cancelled, _) => (
        Icons.block,
        'Anulowane',
        'Kierownik anulował to zadanie.',
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      (_, EntitySyncStatus.error) => (
        Icons.error_outline,
        'Błąd operacji',
        'Serwer nie przyjął tej operacji. Szczegóły są w komunikacie powyżej.',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      (_, EntitySyncStatus.conflict) => (
        Icons.warning_amber_rounded,
        'Konflikt stanu',
        'Zadanie zmieniło się na serwerze. Rozwiąż konflikt w komunikacie powyżej.',
        Colors.orange.shade100,
        Colors.orange.shade900,
      ),
      (TaskStatus.blocked, EntitySyncStatus.pending) => (
        Icons.cloud_upload_outlined,
        'Oczekuje na synchronizację',
        'Zgłoszony problem zapisany na urządzeniu. Zadanie zablokuje się na serwerze po wysłaniu.',
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      (TaskStatus.blocked, _) => (
        Icons.report_problem_outlined,
        'Zablokowane',
        'Zgłoszono problem: ${_exceptionText(exception)}. '
            'Kierownik zdecyduje: ponownie otworzy zadanie (wrócisz do pracy z zapisanymi danymi) albo je anuluje.',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      (_, EntitySyncStatus.pending) => (
        Icons.cloud_upload_outlined,
        'Oczekuje na synchronizację',
        task.status == TaskStatus.awaitingApproval
            ? 'Zakończone na urządzeniu. Po wysłaniu zadanie trafi do zatwierdzenia przez kierownika'
                  ' ($reasonText).'
            : 'Zakończone na urządzeniu. Skutki magazynowe powstaną po wysłaniu do serwera.',
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      (TaskStatus.awaitingApproval, _) => (
        Icons.hourglass_top,
        'Czeka na zatwierdzenie kierownika',
        'Powód: $reasonText. '
            'Ruchy magazynowe powstaną po zatwierdzeniu.',
        Colors.orange.shade100,
        Colors.orange.shade900,
      ),
      _ => (
        Icons.check_circle,
        'Zakończone',
        'Zadanie wykonane i zaksięgowane.',
        Colors.green.shade100,
        Colors.green.shade900,
      ),
    };
    return Container(
      key: const ValueKey('outcome'),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(text, style: TextStyle(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _exceptionText(Map<String, dynamic>? e) {
    if (e == null) return 'brak szczegółów';
    final code = exceptionCodeLabel('${e['code']}');
    final message = e['message'] as String?;
    return message == null || message.isEmpty ? code : '$code: $message';
  }
}

/// "Wynik": the key numbers of what was sent and the effects booked.
class TaskResultSection extends StatelessWidget {
  const TaskResultSection({
    super.key,
    required this.task,
    required this.directory,
  });

  final WmsTaskRow task;
  final WmsDirectory directory;

  @override
  Widget build(BuildContext context) {
    final result = task.result;
    if (result == null ||
        (task.status != TaskStatus.done &&
            task.status != TaskStatus.awaitingApproval)) {
      return const SizedBox.shrink();
    }
    final waiting = task.syncStatus == EntitySyncStatus.pending;
    final effects = [
      for (final e in (result['effects'] as List? ?? const []))
        if (e is Map) e.cast<String, dynamic>(),
    ];
    final completedAt =
        task.completedAt ?? DateTime.tryParse('${result['performedAt']}');
    return Column(
      key: const ValueKey('result'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Wynik'),
        ..._facts(result).map((f) => InfoRow(f.$1, f.$2)),
        InfoRow(
          'Czas',
          completedAt == null ? '—' : formatDateTime(completedAt),
        ),
        InfoRow(
          'Ruchy i skutki',
          effects.isNotEmpty
              ? '${effects.length}'
              : waiting
              ? 'po synchronizacji'
              : task.status == TaskStatus.awaitingApproval
              ? 'po zatwierdzeniu'
              : 'brak',
        ),
        for (final e in effects)
          InfoRow(
            _effectLabel('${e['kind']}'),
            e['movementId'] != null
                ? 'ruch ${shortId('${e['movementId']}')}'
                : 'odnotowano',
          ),
      ],
    );
  }

  List<(String, String)> _facts(Map<String, dynamic> r) {
    List<Map<String, dynamic>> maps(Object? v) => [
      for (final e in (v as List? ?? const []))
        if (e is Map) e.cast<String, dynamic>(),
    ];
    double sum(Iterable<Map<String, dynamic>> l, String k) =>
        l.fold(0.0, (n, e) => n + ((e[k] as num?)?.toDouble() ?? 0));
    switch (task.taskType) {
      case TaskType.receiving:
        final t = (r['transport'] as Map?)?.cast<String, dynamic>() ?? {};
        return [
          (
            'Kierowca',
            '${t['driverName'] ?? '—'} · ${t['vehiclePlate'] ?? '—'}',
          ),
          ('Dokument', '${t['documentNumber'] ?? '—'}'),
          ('Uwagi', '${maps(r['remarks']).length}'),
          ('Podpisy', '${maps(r['signatures']).length}'),
        ];
      case TaskType.quality:
        final lines = maps(r['lines']);
        return [
          ('Przyjęto', formatQty(sum(lines, 'acceptedQty'))),
          ('Odrzucono', formatQty(sum(lines, 'rejectedQty'))),
          ('Poza awizo', '${maps(r['extras']).length}'),
        ];
      case TaskType.picking:
        return [('Zebrano', formatQty(sum(maps(r['lines']), 'pickedQty')))];
      case TaskType.packing:
        final packages = maps(r['packages']);
        return [
          ('Paczek', '${packages.length}'),
          for (final p in packages) ('SSCC', Sscc.format('${p['sscc']}')),
        ];
      case TaskType.dispatch:
        return [
          ('Załadowano', '${(r['loaded'] as List? ?? const []).length} paczek'),
          ('Brakuje', '${(r['missing'] as List? ?? const []).length} paczek'),
        ];
      case TaskType.transfer:
        return [
          ('Przeniesiono', formatQty(sum(maps(r['lines']), 'movedQty'))),
          (
            'Do',
            directory.locationCode(
              (r['actualToLocationId'] as String?) ??
                  TaskPlan(task.taskType, task.payload).toLocationId,
            ),
          ),
        ];
    }
    return const [];
  }

  static String _effectLabel(String kind) => switch (kind) {
    'receive' => 'Przyjęcie na stan',
    'reject' => 'Odrzucenie (kwarantanna)',
    'pick' => 'Zebranie',
    'pack' => 'Spakowanie',
    'ship' => 'Wysyłka',
    'transfer' => 'Przesunięcie',
    _ => kind,
  };
}
