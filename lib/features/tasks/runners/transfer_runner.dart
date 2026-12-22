import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../../ui/formatting.dart';
import '../../../ui/task_labels.dart';
import '../../../ui/terminal_widgets.dart';
import '../task_validators.dart';
import 'task_runner.dart';

/// Transfer between locations. Item mode: source -> goods + quantity ->
/// target. Pallet mode: source -> pallet code -> target (the whole pallet).
class TransferRunner extends TaskRunner {
  const TransferRunner({super.key, required super.ctx});

  @override
  State<TransferRunner> createState() => _TransferRunnerState();
}

class _TransferRunnerState extends TaskRunnerState<TransferRunner> {
  late int _step; // 0 source, 1 goods / pallet, 2 target
  late Map<String, double> _moved; // by line key
  String? _palletCode;
  String? _targetId;
  PlanLine? _scanned;
  final _qty = TextEditingController();

  bool get _pallet => plan.unit == 'pallet';
  String? get _fromId =>
      plan.fromLocationId ??
      (plan.lines.isEmpty ? null : plan.lines.first.fromLocationId);

  @override
  void initState() {
    super.initState();
    final d = ctx.initial;
    _step = (d['step'] as int?) ?? 0;
    _moved = {
      for (final l in (d['lines'] as List? ?? const []))
        '${(l as Map)['key']}': (l['movedQty'] as num).toDouble(),
    };
    _palletCode = d['palletCode'] as String?;
    _targetId = d['actualToLocationId'] as String?;
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  Map<String, dynamic> toDraft() => {'step': _step, ..._result()};

  Map<String, dynamic> _result() => {
    'lines': [
      for (final l in plan.lines)
        if (_moved[l.key] != null) {'key': l.key, 'movedQty': _moved[l.key]},
    ],
    'palletCode': ?_palletCode,
    'actualToLocationId': ?_targetId,
  };

  void _go(int step) {
    setState(() {
      _step = step;
      _scanned = null;
      error = null;
      info = null;
    });
    save();
  }

  bool get _goodsDone => _pallet
      ? _palletCode != null
      : plan.lines.every((l) => _moved[l.key] != null);

  void _onSource(String code) {
    final check = scan.location(code, expectedId: _fromId, role: 'źródłowa');
    if (!check.ok) return fail(check.error!);
    setState(() {
      _step = 1;
      error = null;
      info = 'Lokalizacja źródłowa ${check.value!.code} - OK.';
    });
    save();
  }

  void _onPallet(String code) {
    final check = scan.palletCode(code, expected: plan.palletCode);
    if (!check.ok) return fail(check.error!);
    setState(() {
      _palletCode = check.value;
      for (final l in plan.lines) {
        _moved[l.key] = l.quantity;
      }
      error = null;
      info = 'Paleta ${check.value} - OK. Przenosisz całą paletę.';
    });
    save();
  }

  void _onProduct(String code) {
    final check = scan.planLine(
      code,
      plan.lines,
      isOpen: (l) => _moved[l.key] == null,
    );
    if (!check.ok) return fail(check.error!);
    setState(() {
      _scanned = check.value;
      _qty.text = formatQty(check.value!.quantity);
      error = null;
      info = 'Towar ${dir.skuName(check.value!.variantId)} - OK.';
    });
  }

  void _confirmQty() {
    final line = _scanned;
    if (line == null) return;
    final problem = TaskEntryValidator.quantity(_qty.text, max: line.quantity);
    if (problem != null) return fail(problem);
    setState(() {
      _moved[line.key] = parseQty(_qty.text)!;
      _scanned = null;
      _qty.clear();
      error = null;
      info = 'Zapisano ${dir.skuName(line.variantId)}.';
    });
    save();
  }

  void _onTarget(String code) {
    final check = scan.location(
      code,
      expectedId: plan.toLocationId,
      role: 'docelowa',
    );
    if (!check.ok) return fail(check.error!);
    setState(() {
      _targetId = check.value!.id;
      error = null;
      info = 'Lokalizacja docelowa ${check.value!.code} - OK.';
    });
    save();
  }

  @override
  Widget build(BuildContext context) {
    final labels = ['Źródło', _pallet ? 'Paleta' : 'Towar', 'Cel'];
    final reason = _goodsDone && _targetId != null
        ? TaskRules.approvalReason(
            TaskType.transfer,
            ctx.task.payload,
            _result(),
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepBar(labels: labels, current: _step, onTap: _go),
        RunnerBody(
          children: [
            Text(
              '${dir.locationCode(_fromId)}  →  ${dir.locationCode(plan.toLocationId)}'
              '${_pallet ? '  ·  cała paleta' : ''}',
              key: const ValueKey('transfer-route'),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            switch (_step) {
              0 => _sourceStep(),
              1 => _goodsStep(),
              _ => _targetStep(reason),
            },
            messages(),
            if (_step == 1)
              navRow(
                step: _step,
                onBack: () => _go(0),
                nextLabel: 'Dalej',
                onNext: () {
                  if (!_goodsDone) {
                    return fail(
                      _pallet
                          ? 'Zeskanuj kod palety.'
                          : 'Potwierdź ilość każdej pozycji.',
                    );
                  }
                  _go(2);
                },
              ),
            if (_step == 2)
              navRow(
                step: _step,
                onBack: () => _go(1),
                nextLabel: 'Zakończ przesunięcie',
                nextIcon: Icons.task_alt,
                onNext: busy
                    ? null
                    : () {
                        if (_targetId == null) {
                          return fail('Zeskanuj lokalizację docelową.');
                        }
                        finish(_result());
                      },
              ),
          ],
        ),
      ],
    );
  }

  Widget _sourceStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle('Zeskanuj lokalizację źródłową'),
      const SizedBox(height: 8),
      ScanInput(
        name: 'source',
        onCode: _onSource,
        cameraTitle: 'Skanuj lokalizację',
      ),
    ],
  );

  Widget _goodsStep() {
    if (_pallet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          stepTitle(
            'Zeskanuj kod palety',
            hint: plan.palletCode == null
                ? null
                : 'Oczekiwana: ${plan.palletCode}',
          ),
          const SizedBox(height: 8),
          if (_palletCode != null)
            DoneTile('Paleta', _palletCode!)
          else
            ScanInput(
              name: 'pallet',
              onCode: _onPallet,
              cameraTitle: 'Skanuj paletę',
            ),
          const SizedBox(height: 8),
          for (final l in plan.lines)
            DoneTile(dir.skuName(l.variantId), formatQty(l.quantity)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepTitle(
          'Zeskanuj towar i potwierdź ilość',
          hint: 'Można przenieść mniej niż w planie.',
        ),
        const SizedBox(height: 8),
        if (_scanned == null && !_goodsDone)
          ScanInput(
            name: 'product',
            onCode: _onProduct,
            cameraTitle: 'Skanuj towar',
          )
        else if (_scanned != null) ...[
          DoneTile('Towar', dir.skuName(_scanned!.variantId)),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('moved-qty'),
            controller: _qty,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: Theme.of(context).textTheme.headlineMedium,
            decoration: InputDecoration(
              labelText:
                  'Przenoszona ilość (plan: ${formatQty(_scanned!.quantity)})',
            ),
          ),
          const SizedBox(height: 8),
          BigButton(
            key: const ValueKey('confirm-qty'),
            icon: Icons.check,
            label: 'Potwierdź',
            onPressed: _confirmQty,
          ),
        ],
        const SizedBox(height: 8),
        for (final l in plan.lines)
          DoneTile(
            dir.skuName(l.variantId),
            _moved[l.key] == null
                ? 'do przeniesienia ${formatQty(l.quantity)}'
                : '${formatQty(_moved[l.key]!)} z ${formatQty(l.quantity)}',
          ),
      ],
    );
  }

  Widget _targetStep(String? reason) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle('Zeskanuj lokalizację docelową'),
      const SizedBox(height: 8),
      if (_targetId != null)
        DoneTile('Cel', dir.locationCode(_targetId))
      else
        ScanInput(
          name: 'target',
          onCode: _onTarget,
          cameraTitle: 'Skanuj lokalizację',
        ),
      if (reason != null) ...[
        const SizedBox(height: 12),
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
}
