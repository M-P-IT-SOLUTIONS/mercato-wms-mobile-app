import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../../ui/terminal_widgets.dart';
import '../task_validators.dart';

/// Everything a type-specific run needs from the task screen.
class TaskRunnerContext {
  const TaskRunnerContext({
    required this.task,
    required this.directory,
    required this.operatorName,
    required this.ssccPrefix,
    required this.onComplete,
    required this.onDraft,
  });

  final WmsTaskRow task;
  final WmsDirectory directory;

  /// Name for the signature of the receiver / loader (the signed-in user).
  final String operatorName;

  /// 7-digit company prefix of generated SSCC numbers.
  final String ssccPrefix;

  /// Queues `complete`; throws `WmsActionException` with a Polish message
  /// when the result is not acceptable.
  final Future<void> Function(Map<String, dynamic> result) onComplete;

  /// Stores the unfinished run (local only).
  final void Function(Map<String, dynamic> draft) onDraft;

  TaskPlan get plan => TaskPlan(task.taskType, task.payload);

  /// The run to continue: the saved draft; after a supervisor's rejection the
  /// earlier result (without signatures: the server never returns strokes, so
  /// they have to be signed again).
  Map<String, dynamic> get initial {
    final draft = task.localDraft;
    if (draft != null) return _copy(draft);
    final result = task.result ?? _previousResult;
    if (result == null) return {};
    return _copy(result)
      ..remove('effects')
      ..remove('exceptions')
      ..remove('signatures')
      ..remove('performedAt');
  }

  /// What the supervisor sent back: the server keeps the rejected result in
  /// `approval.history[].previousResult` and clears `result`.
  Map<String, dynamic>? get _previousResult {
    final history = task.approval?['history'];
    if (history is! List) return null;
    for (final entry in history.reversed) {
      final previous = entry is Map ? entry['previousResult'] : null;
      if (previous is Map) return previous.cast<String, dynamic>();
    }
    return null;
  }

  static Map<String, dynamic> _copy(Map<String, dynamic> m) =>
      (jsonDecode(jsonEncode(m)) as Map).cast<String, dynamic>();
}

/// A guided run of one task type.
abstract class TaskRunner extends StatefulWidget {
  const TaskRunner({super.key, required this.ctx});

  final TaskRunnerContext ctx;
}

/// Shared state: messages, busy flag, debounced draft saving, scan checks.
abstract class TaskRunnerState<W extends TaskRunner> extends State<W> {
  Timer? _debounce;
  String? error;
  String? info;
  bool busy = false;

  TaskRunnerContext get ctx => widget.ctx;
  TaskPlan get plan => ctx.plan;
  WmsDirectory get dir => ctx.directory;
  TaskScanValidator get scan =>
      TaskScanValidator(dir, warehouseId: ctx.task.warehouseId);

  /// The run so far, in the shape of the result plus `step` etc.
  Map<String, dynamic> toDraft();

  /// Saves the draft: now, or after a short pause (typing).
  void save({bool soon = false}) {
    _debounce?.cancel();
    if (soon) {
      _debounce = Timer(const Duration(milliseconds: 500), _flush);
    } else {
      _flush();
    }
  }

  void _flush() {
    _debounce?.cancel();
    ctx.onDraft(toDraft());
  }

  @override
  void dispose() {
    // Do not lose the last entries when leaving the screen.
    if (_debounce?.isActive ?? false) _flush();
    _debounce?.cancel();
    super.dispose();
  }

  void fail(String message) => setState(() {
    error = message;
    info = null;
  });

  void succeed(String message) => setState(() {
    info = message;
    error = null;
  });

  void clearMessages() => setState(() {
    info = null;
    error = null;
  });

  /// Sends the result: shows the validation error of the repository.
  Future<void> finish(Map<String, dynamic> result) async {
    if (busy) return; // a double tap sends nothing twice
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ctx.onComplete(result);
    } on WmsActionException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// OK / error message of the last action.
  Widget messages() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (info != null && error == null) ...[
        const SizedBox(height: 12),
        ScanMessage(text: info!, ok: true),
      ],
      if (error != null) ...[
        const SizedBox(height: 12),
        ScanMessage(text: error!, ok: false),
      ],
    ],
  );

  /// "Wstecz" + "Dalej" row of a stepper.
  Widget navRow({
    required int step,
    required VoidCallback? onBack,
    required String nextLabel,
    required VoidCallback? onNext,
    IconData nextIcon = Icons.arrow_forward,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Row(
      children: [
        if (step > 0) ...[
          Expanded(
            child: BigButton(
              key: const ValueKey('nav-back'),
              icon: Icons.arrow_back,
              label: 'Wstecz',
              tonal: true,
              onPressed: onBack,
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 2,
          child: BigButton(
            key: const ValueKey('nav-next'),
            icon: nextIcon,
            label: nextLabel,
            onPressed: onNext,
          ),
        ),
      ],
    ),
  );

  /// A heading of the current step.
  Widget stepTitle(String title, {String? hint}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      if (hint != null) ...[
        const SizedBox(height: 4),
        Text(hint, style: Theme.of(context).textTheme.titleMedium),
      ],
    ],
  );
}

/// Wraps a runner's body: padding + column.
class RunnerBody extends StatelessWidget {
  const RunnerBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}
