import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../../ui/formatting.dart';
import '../../../ui/task_labels.dart';
import '../../../ui/terminal_widgets.dart';
import '../task_validators.dart';
import 'task_runner.dart';

/// Picking: a queue of lines. For each: scan the location, scan the product,
/// confirm the quantity (a shortage needs a reason).
class PickingRunner extends TaskRunner {
  const PickingRunner({super.key, required super.ctx});

  @override
  State<PickingRunner> createState() => _PickingRunnerState();
}

enum _Phase { location, product, quantity, shortReason }

class _PickingRunnerState extends TaskRunnerState<PickingRunner> {
  late Map<String, Map<String, dynamic>> _done; // by line key
  _Phase _phase = _Phase.location;
  String? _scannedLocationId;
  double? _pendingQty;
  final _qty = TextEditingController();

  @override
  void initState() {
    super.initState();
    _done = {
      for (final l in (ctx.initial['lines'] as List? ?? const []))
        '${(l as Map)['key']}': l.cast<String, dynamic>(),
    };
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  List<PlanLine> get _queue => plan.lines;
  PlanLine? get _current {
    for (final l in _queue) {
      if (_done[l.key] == null) return l;
    }
    return null;
  }

  @override
  Map<String, dynamic> toDraft() => _result();

  Map<String, dynamic> _result() => {
    'lines': [
      for (final l in _queue)
        if (_done[l.key] != null) _done[l.key]!,
    ],
  };

  void _resetLine() {
    _phase = _Phase.location;
    _scannedLocationId = null;
    _pendingQty = null;
    _qty.clear();
  }

  void _onLocation(String code) {
    final line = _current!;
    final check = scan.location(
      code,
      expectedId: line.fromLocationId,
      role: 'kompletacji',
    );
    if (!check.ok) return fail(check.error!);
    setState(() {
      _scannedLocationId = check.value!.id;
      _phase = _Phase.product;
      _qty.text = formatQty(line.quantity);
      error = null;
      info = 'Lokalizacja ${check.value!.code} - OK.';
    });
  }

  void _onProduct(String code) {
    final line = _current!;
    final check = scan.product(code, expectedVariantId: line.variantId);
    if (!check.ok) return fail(check.error!);
    setState(() {
      _phase = _Phase.quantity;
      error = null;
      info = 'Towar ${dir.skuName(line.variantId)} - OK.';
    });
  }

  void _confirmQty() {
    final line = _current!;
    final problem = TaskEntryValidator.quantity(
      _qty.text,
      max: line.quantity,
      allowZero: true,
    );
    if (problem != null) return fail(problem);
    final q = parseQty(_qty.text)!;
    if (q < line.quantity - 0.000001) {
      setState(() {
        _pendingQty = q;
        _phase = _Phase.shortReason;
        error = null;
        info = null;
      });
      return;
    }
    _record(line, q, null);
  }

  void _shortReason(String reason) {
    final line = _current!;
    _record(line, _pendingQty ?? 0, reason);
  }

  /// "Brak towaru" without a scan: nothing at the location.
  void _noStock() {
    setState(() {
      _pendingQty = 0;
      _phase = _Phase.shortReason;
      error = null;
      info = null;
    });
  }

  void _record(PlanLine line, double picked, String? shortReason) {
    setState(() {
      _done[line.key] = {
        'key': line.key,
        'pickedQty': picked,
        if (_scannedLocationId != null) 'fromLocationId': _scannedLocationId,
        'shortReason': ?shortReason,
      };
      info =
          'Zebrano ${formatQty(picked)} z ${formatQty(line.quantity)} - ${dir.skuName(line.variantId)}.';
      error = null;
      _resetLine();
    });
    save();
  }

  void _undoLast() {
    final done = [
      for (final l in _queue)
        if (_done[l.key] != null) l,
    ];
    if (done.isEmpty) return;
    setState(() {
      _done.remove(done.last.key);
      _resetLine();
      error = null;
      info = null;
    });
    save();
  }

  @override
  Widget build(BuildContext context) {
    final line = _current;
    final total = _queue.length;
    final doneCount = _done.length;
    final reason = line == null
        ? TaskRules.approvalReason(
            TaskType.picking,
            ctx.task.payload,
            _result(),
          )
        : null;
    return RunnerBody(
      children: [
        LinearProgressIndicator(
          value: total == 0 ? 1 : doneCount / total,
          minHeight: 8,
        ),
        const SizedBox(height: 8),
        Text(
          'Pozycja ${line == null ? total : doneCount + 1} z $total · '
          'cel: ${dir.locationCode(plan.pickToLocationId)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        if (line != null) _lineCard(line) else _allDone(reason),
        messages(),
        if (line != null) ...[const SizedBox(height: 12), _phaseBody(line)],
        if (_done.isNotEmpty && line != null)
          TextButton.icon(
            key: const ValueKey('undo-last'),
            onPressed: _undoLast,
            icon: const Icon(Icons.undo),
            label: const Text('Cofnij poprzednią pozycję'),
          ),
        for (final l in _queue)
          if (_done[l.key] != null) _doneTile(l, _done[l.key]!),
        if (line == null) ...[
          const SizedBox(height: 16),
          BigButton(
            key: const ValueKey('finish'),
            icon: Icons.task_alt,
            label: 'Zakończ',
            onPressed: busy ? null : () => finish(_result()),
          ),
          TextButton.icon(
            onPressed: _undoLast,
            icon: const Icon(Icons.undo),
            label: const Text('Cofnij ostatnią pozycję'),
          ),
        ],
      ],
    );
  }

  Widget _lineCard(PlanLine line) => Card(
    color: Theme.of(context).colorScheme.primaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dir.skuName(line.variantId),
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            dir.skuCode(line.variantId),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.place_outlined),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Z lokalizacji: ${line.fromLocationId == null ? 'dowolnej' : dir.locationCode(line.fromLocationId)}',
                  key: const ValueKey('pick-from'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          Text(
            'Zbierz: ${formatQty(line.quantity)}',
            key: const ValueKey('pick-qty'),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
  );

  Widget _phaseBody(PlanLine line) => switch (_phase) {
    _Phase.location => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepTitle('1. Zeskanuj lokalizację'),
        const SizedBox(height: 8),
        ScanInput(
          name: 'location',
          onCode: _onLocation,
          cameraTitle: 'Skanuj lokalizację',
        ),
        const SizedBox(height: 8),
        BigButton(
          key: const ValueKey('no-stock'),
          icon: Icons.report_gmailerrorred,
          label: 'Brak towaru na miejscu',
          destructive: true,
          onPressed: _noStock,
        ),
      ],
    ),
    _Phase.product => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepTitle('2. Zeskanuj towar'),
        const SizedBox(height: 8),
        ScanInput(
          name: 'product',
          onCode: _onProduct,
          cameraTitle: 'Skanuj towar',
        ),
      ],
    ),
    _Phase.quantity => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepTitle('3. Potwierdź ilość'),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('picked-qty'),
          controller: _qty,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: Theme.of(context).textTheme.headlineMedium,
          decoration: InputDecoration(
            labelText: 'Zebrana ilość (plan: ${formatQty(line.quantity)})',
          ),
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const ValueKey('confirm-qty'),
          icon: Icons.check,
          label: 'Potwierdź',
          onPressed: _confirmQty,
        ),
      ],
    ),
    _Phase.shortReason => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepTitle(
          'Niedobór: ${formatQty(_pendingQty ?? 0)} z ${formatQty(line.quantity)}',
          hint: 'Wybierz powód.',
        ),
        const SizedBox(height: 8),
        for (final r in ShortReason.all) ...[
          BigButton(
            key: ValueKey('short-$r'),
            icon: Icons.report_problem_outlined,
            label: shortReasonLabel(r),
            tonal: true,
            onPressed: () => _shortReason(r),
          ),
          const SizedBox(height: 8),
        ],
        TextButton(
          onPressed: () => setState(_resetLine),
          child: const Text('Anuluj'),
        ),
      ],
    ),
  };

  Widget _allDone(String? reason) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ScanMessage(
        text: 'Wszystkie pozycje obsłużone. Sprawdź i zakończ zadanie.',
        ok: true,
      ),
      if (reason != null) ...[
        const SizedBox(height: 8),
        NoteBox(
          key: const ValueKey('approval-note'),
          warning: true,
          icon: Icons.fact_check_outlined,
          text:
              'Wymaga zatwierdzenia kierownika: ${approvalReasonLabel(reason)}.',
        ),
      ],
    ],
  );

  Widget _doneTile(PlanLine l, Map<String, dynamic> r) {
    final picked = (r['pickedQty'] as num).toDouble();
    final short = picked < l.quantity - 0.000001;
    return DoneTile(
      dir.skuCode(l.variantId),
      '${formatQty(picked)} z ${formatQty(l.quantity)}'
      '${short ? ' (${shortReasonLabel(r['shortReason'] as String? ?? '')})' : ''}',
    );
  }
}
