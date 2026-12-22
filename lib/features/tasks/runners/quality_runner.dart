import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../../ui/formatting.dart';
import '../../../ui/task_labels.dart';
import '../../../ui/terminal_widgets.dart';
import '../task_validators.dart';
import 'task_runner.dart';

/// Quality control of a delivery: every ASN line is counted and assessed
/// (passed / rejected + reason), goods outside the ASN are added, then the
/// discrepancy summary.
class QualityRunner extends TaskRunner {
  const QualityRunner({super.key, required super.ctx});

  @override
  State<QualityRunner> createState() => _QualityRunnerState();
}

class _QualityRunnerState extends TaskRunnerState<QualityRunner> {
  static const _labels = ['Pozycje', 'Poza awizo', 'Podsumowanie'];

  late int _step;
  late Map<String, Map<String, dynamic>> _lines; // by plan line key
  late List<Map<String, dynamic>> _extras;

  // Line editor.
  String? _activeKey;
  final _counted = TextEditingController();
  final _rejectedQty = TextEditingController();
  final _reason = TextEditingController();
  bool? _passed;

  // Extra editor.
  WmsSkuRow? _extraSku;
  final _extraQty = TextEditingController();

  @override
  void initState() {
    super.initState();
    final d = ctx.initial;
    _step = (d['step'] as int?) ?? 0;
    _lines = {
      for (final l in (d['lines'] as List? ?? const []))
        '${(l as Map)['key']}': l.cast<String, dynamic>(),
    };
    _extras = [
      for (final e in (d['extras'] as List? ?? const []))
        (e as Map).cast<String, dynamic>(),
    ];
  }

  @override
  void dispose() {
    _counted.dispose();
    _rejectedQty.dispose();
    _reason.dispose();
    _extraQty.dispose();
    super.dispose();
  }

  @override
  Map<String, dynamic> toDraft() => {'step': _step, ..._result()};

  Map<String, dynamic> _result() => {
    'lines': [
      for (final l in plan.lines)
        if (_lines[l.key] != null) _lines[l.key]!,
    ],
    'extras': _extras,
  };

  void _go(int step) {
    setState(() {
      _step = step;
      _activeKey = null;
      error = null;
      info = null;
    });
    save();
  }

  String _label(PlanLine l) =>
      '${dir.skuName(l.variantId)} (${l.sku ?? dir.skuCode(l.variantId)})';

  void _open(PlanLine line) {
    final saved = _lines[line.key];
    setState(() {
      _activeKey = line.key;
      _counted.text = saved == null
          ? ''
          : formatQty(saved['countedQty'] as num);
      _rejectedQty.text = saved == null || (saved['rejectedQty'] as num) == 0
          ? ''
          : formatQty(saved['rejectedQty'] as num);
      _reason.text = (saved?['rejectionReason'] as String?) ?? '';
      _passed = saved == null ? null : (saved['rejectedQty'] as num) == 0;
      error = null;
      info = null;
    });
  }

  void _onScanLine(String code) {
    final check = scan.planLine(code, plan.lines);
    if (!check.ok) return fail(check.error!);
    _open(check.value!);
    succeed('${_label(check.value!)} - policz sztuki i oceń jakość.');
  }

  void _saveLine() {
    final line = plan.lineByKey(_activeKey ?? '');
    if (line == null) return;
    final counted = parseQty(_counted.text);
    if (counted == null || counted < 0) {
      return fail('Podaj policzoną ilość (może być 0).');
    }
    if (_passed == null) return fail('Oceń jakość: zgodna albo odrzucona.');
    double rejected = 0;
    if (_passed == false) {
      final r = parseQty(_rejectedQty.text) ?? counted;
      if (r <= 0) return fail('Podaj ilość odrzuconą (większą od zera).');
      if (r > counted) {
        return fail('Odrzucona ilość nie może przekraczać policzonej.');
      }
      if (_reason.text.trim().isEmpty) return fail('Podaj powód odrzucenia.');
      rejected = r;
    }
    setState(() {
      // OM keeps one qcStatus per line: derived from the quantities (a
      // partly rejected line is still `passed`, see TaskResults.qualityLine).
      _lines[line.key] = TaskResults.qualityLine(
        key: line.key,
        counted: counted,
        rejected: rejected,
        rejectionReason: _passed! ? null : _reason.text.trim(),
      );
      _activeKey = null;
      error = null;
      info = 'Zapisano pozycję ${_label(line)}.';
    });
    save();
  }

  void _onScanExtra(String code) {
    final sku = dir.findSku(code);
    if (sku == null) {
      return fail('Nie znaleziono towaru o kodzie „${code.trim()}”.');
    }
    setState(() {
      _extraSku = sku;
      error = null;
      info = 'Towar spoza awizo: ${dir.skuName(sku.id)}. Podaj ilość.';
    });
  }

  void _addExtra() {
    final sku = _extraSku;
    if (sku == null) return fail('Najpierw zeskanuj towar.');
    final problem = TaskEntryValidator.quantity(_extraQty.text, max: 1e9);
    if (problem != null) return fail(problem);
    setState(() {
      _extras.add({
        'variantId': sku.id,
        'quantity': parseQty(_extraQty.text),
        if ((sku.barcode ?? '').isNotEmpty) 'barcode': sku.barcode,
      });
      _extraSku = null;
      _extraQty.clear();
      error = null;
      info = 'Dodano towar spoza awizo.';
    });
    save();
  }

  void _next() {
    if (_step == 0) {
      final missing = plan.lines.where((l) => _lines[l.key] == null).toList();
      if (missing.isNotEmpty) {
        return fail(
          'Nie sprawdzono jeszcze: ${missing.map((l) => l.sku ?? dir.skuCode(l.variantId)).join(', ')}.',
        );
      }
    }
    _go(_step + 1);
  }

  @override
  Widget build(BuildContext context) {
    final reason = _lines.length == plan.lines.length
        ? TaskRules.approvalReason(
            TaskType.quality,
            ctx.task.payload,
            _result(),
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepBar(labels: _labels, current: _step, onTap: _go),
        RunnerBody(
          children: [
            switch (_step) {
              0 => _linesStep(),
              1 => _extrasStep(),
              _ => _summaryStep(reason),
            },
            messages(),
            navRow(
              step: _step,
              onBack: () => _go(_step - 1),
              nextLabel: _step < 2 ? 'Dalej' : 'Zakończ',
              nextIcon: _step < 2 ? Icons.arrow_forward : Icons.task_alt,
              onNext: _step < 2
                  ? _next
                  : (busy ? null : () => finish(_result())),
            ),
          ],
        ),
      ],
    );
  }

  Widget _linesStep() {
    final active = plan.lineByKey(_activeKey ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepTitle(
          'Pozycje awizo',
          hint: 'Zeskanuj towar albo wybierz pozycję z listy.',
        ),
        const SizedBox(height: 12),
        if (active == null) ...[
          ScanInput(
            name: 'product',
            onCode: _onScanLine,
            cameraTitle: 'Skanuj towar',
          ),
          const SizedBox(height: 12),
        ],
        for (final l in plan.lines) _lineTile(l, selected: l.key == _activeKey),
        if (active != null) ...[const SizedBox(height: 12), _editor(active)],
      ],
    );
  }

  Widget _lineTile(PlanLine l, {required bool selected}) {
    final r = _lines[l.key];
    final done = r != null;
    final diff =
        done &&
        ((r['countedQty'] as num) != l.quantity ||
            (r['rejectedQty'] as num) > 0);
    return Card(
      key: ValueKey('line-${l.key}'),
      color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
      child: ListTile(
        minVerticalPadding: 12,
        leading: Icon(
          done
              ? (diff ? Icons.warning_amber : Icons.check_circle)
              : Icons.radio_button_unchecked,
          color: done
              ? (diff ? Colors.orange.shade800 : Colors.green.shade700)
              : null,
        ),
        title: Text(_label(l)),
        subtitle: Text(
          done
              ? 'Policzono ${formatQty(r['countedQty'] as num)} z ${formatQty(l.quantity)}'
                    '${(r['rejectedQty'] as num) > 0 ? ' · odrzucono ${formatQty(r['rejectedQty'] as num)}' : ''}'
              : 'Oczekiwano ${formatQty(l.quantity)}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(l),
      ),
    );
  }

  Widget _editor(PlanLine line) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _label(line),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text('Oczekiwano: ${formatQty(line.quantity)}'),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('counted-qty'),
            controller: _counted,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: Theme.of(context).textTheme.headlineSmall,
            decoration: const InputDecoration(labelText: 'Policzona ilość'),
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            key: const ValueKey('qc-status'),
            showSelectedIcon: false,
            emptySelectionAllowed: true,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: Theme.of(context).textTheme.titleMedium,
            ),
            segments: const [
              ButtonSegment(value: true, label: Text('Zgodna')),
              ButtonSegment(value: false, label: Text('Odrzucona')),
            ],
            selected: {?_passed},
            onSelectionChanged: (s) =>
                setState(() => _passed = s.isEmpty ? null : s.first),
          ),
          if (_passed == false) ...[
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('rejected-qty'),
              controller: _rejectedQty,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Ilość odrzucona',
                helperText: 'Puste = cała policzona ilość',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('rejection-reason'),
              controller: _reason,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Powód odrzucenia'),
            ),
          ],
          const SizedBox(height: 16),
          BigButton(
            key: const ValueKey('save-line'),
            icon: Icons.check,
            label: 'Zapisz pozycję',
            onPressed: _saveLine,
          ),
        ],
      ),
    ),
  );

  Widget _extrasStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle(
        'Towar spoza awizo',
        hint:
            'Zeskanuj towar, którego nie było na awizo. Jeśli nic takiego nie ma, kliknij Dalej.',
      ),
      const SizedBox(height: 12),
      if (_extraSku == null)
        ScanInput(
          name: 'extra',
          onCode: _onScanExtra,
          cameraTitle: 'Skanuj towar',
        )
      else ...[
        DoneTile('Towar', dir.skuName(_extraSku!.id)),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('extra-qty'),
          controller: _extraQty,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: Theme.of(context).textTheme.headlineSmall,
          decoration: const InputDecoration(labelText: 'Ilość'),
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const ValueKey('extra-add'),
          icon: Icons.add,
          label: 'Dodaj pozycję',
          onPressed: _addExtra,
        ),
      ],
      const SizedBox(height: 12),
      for (final (i, e) in _extras.indexed)
        Card(
          child: ListTile(
            leading: const Icon(Icons.add_box_outlined),
            title: Text(dir.skuName(e['variantId'] as String?)),
            subtitle: Text(
              'Ilość ${formatQty(e['quantity'] as num)} · poza awizo',
            ),
            trailing: IconButton(
              tooltip: 'Usuń',
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                setState(() => _extras.removeAt(i));
                save();
              },
            ),
          ),
        ),
    ],
  );

  Widget _summaryStep(String? reason) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle('Podsumowanie rozbieżności'),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            for (final l in plan.lines)
              () {
                final r = _lines[l.key];
                final counted = (r?['countedQty'] as num?)?.toDouble();
                final diff = counted == null ? null : counted - l.quantity;
                return ListTile(
                  title: Text(_label(l)),
                  subtitle: Text(
                    r == null
                        ? 'Nie sprawdzono'
                        : 'Awizo ${formatQty(l.quantity)} · policzono ${formatQty(counted!)} · '
                              'przyjęto ${formatQty(r['acceptedQty'] as num)} · odrzucono ${formatQty(r['rejectedQty'] as num)}',
                  ),
                  trailing: diff == null || diff == 0
                      ? Icon(Icons.check_circle, color: Colors.green.shade700)
                      : Text(
                          '${diff > 0 ? '+' : ''}${formatQty(diff)}',
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                );
              }(),
            for (final e in _extras)
              ListTile(
                title: Text(dir.skuName(e['variantId'] as String?)),
                subtitle: const Text('Poza awizo'),
                trailing: Text('+${formatQty(e['quantity'] as num)}'),
              ),
          ],
        ),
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
