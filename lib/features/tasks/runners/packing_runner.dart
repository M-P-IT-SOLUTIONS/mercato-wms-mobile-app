import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../../ui/formatting.dart';
import '../../../ui/task_labels.dart';
import '../../../ui/terminal_widgets.dart';
import '../task_validators.dart';
import 'task_runner.dart';

/// Packing: create packages (SSCC-18 generated on the device), scan products
/// into the open package, choose type and weight, check that everything that
/// was picked is packed.
class PackingRunner extends TaskRunner {
  const PackingRunner({super.key, required super.ctx});

  @override
  State<PackingRunner> createState() => _PackingRunnerState();
}

class _PackingRunnerState extends TaskRunnerState<PackingRunner> {
  late List<Map<String, dynamic>> _packages;
  int? _open; // index of the package being filled
  PlanLine? _scanned;
  final _qty = TextEditingController();
  final _weight = TextEditingController();
  late final SsccGenerator _sscc = SsccGenerator(companyPrefix: ctx.ssccPrefix);

  @override
  void initState() {
    super.initState();
    _packages = [
      for (final p in (ctx.initial['packages'] as List? ?? const []))
        _copyPackage((p as Map).cast<String, dynamic>()),
    ];
    if (_packages.isNotEmpty) _selectPackage(_packages.length - 1);
  }

  static Map<String, dynamic> _copyPackage(Map<String, dynamic> p) => {
    ...p,
    'contents': [
      for (final c in (p['contents'] as List? ?? const []))
        Map<String, dynamic>.from(c as Map),
    ],
  };

  @override
  void dispose() {
    _qty.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Map<String, dynamic> toDraft() => _result();

  Map<String, dynamic> _result() => {'packages': _packages};

  PackingProgress get _progress => PackingProgress(plan.lines, _packages);

  void _selectPackage(int? index) {
    _open = index;
    _scanned = null;
    _qty.clear();
    final w = index == null ? null : _packages[index]['weightKg'];
    _weight.text = w is num ? formatQty(w) : '';
  }

  void _newPackage() {
    final taken = {for (final p in _packages) p['sscc'] as String};
    final sscc = _sscc.next(taken: taken);
    setState(() {
      _packages.add({
        'packageId': newUuid(),
        'sscc': sscc,
        'type': PackageType.carton,
        'contents': <Map<String, dynamic>>[],
      });
      _selectPackage(_packages.length - 1);
      error = null;
      info =
          'Utworzono paczkę ${Sscc.format(sscc)}. Zeskanuj towary do tej paczki.';
    });
    save();
  }

  void _onProduct(String code) {
    if (_open == null) return fail('Najpierw utwórz paczkę.');
    final progress = _progress;
    final check = scan.planLine(
      code,
      plan.lines,
      isOpen: (l) => progress.remaining(l) > 0.000001,
    );
    if (!check.ok) return fail(check.error!);
    final line = check.value!;
    setState(() {
      _scanned = line;
      _qty.text = formatQty(progress.remaining(line));
      error = null;
      info =
          '${dir.skuName(line.variantId)}: do spakowania ${formatQty(progress.remaining(line))}.';
    });
  }

  void _addToPackage() {
    final line = _scanned;
    if (line == null || _open == null) return;
    final remaining = _progress.remaining(line);
    final problem = TaskEntryValidator.quantity(_qty.text, max: remaining);
    if (problem != null) return fail(problem);
    final q = parseQty(_qty.text)!;
    final contents = (_packages[_open!]['contents'] as List)
        .cast<Map<String, dynamic>>();
    final existing = contents.where((c) => c['key'] == line.key).toList();
    setState(() {
      if (existing.isNotEmpty) {
        existing.first['quantity'] = (existing.first['quantity'] as num) + q;
      } else {
        contents.add({
          'key': line.key,
          'variantId': line.variantId,
          'quantity': q,
        });
      }
      _scanned = null;
      _qty.clear();
      error = null;
      info =
          'Dodano ${formatQty(q)} × ${dir.skuName(line.variantId)} do paczki.';
    });
    save();
  }

  void _removeContent(int pkg, int index) {
    setState(() {
      (_packages[pkg]['contents'] as List).removeAt(index);
      error = null;
      info = null;
    });
    save();
  }

  void _removePackage(int index) {
    setState(() {
      _packages.removeAt(index);
      _selectPackage(_packages.isEmpty ? null : _packages.length - 1);
      error = null;
      info = null;
    });
    save();
  }

  void _setWeight(String text) {
    if (_open == null) return;
    final w = parseQty(text);
    if (w != null && w > 0) {
      _packages[_open!]['weightKg'] = w;
    } else {
      _packages[_open!].remove('weightKg');
    }
    save(soon: true);
  }

  void _finish() {
    if (_packages.isEmpty) return fail('Dodaj co najmniej jedną paczkę.');
    if (_packages.any((p) => (p['contents'] as List).isEmpty)) {
      return fail('Paczka nie może być pusta. Dodaj towary albo usuń paczkę.');
    }
    final badWeight = _packages
        .map(
          (p) => TaskEntryValidator.weight(
            p['weightKg'] is num ? formatQty(p['weightKg'] as num) : '',
          ),
        )
        .whereType<String>();
    if (badWeight.isNotEmpty) return fail(badWeight.first);
    finish(_result());
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final reason = _packages.isEmpty
        ? null
        : TaskRules.approvalReason(
            TaskType.packing,
            ctx.task.payload,
            _result(),
          );
    return RunnerBody(
      children: [
        stepTitle(
          'Do spakowania',
          hint:
              'Z: ${dir.locationCode(plan.packFromLocationId)} · '
              'wysyłka: ${dir.locationCode(plan.outboundLocationId)}',
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final l in plan.lines)
                ListTile(
                  key: ValueKey('plan-${l.key}'),
                  dense: true,
                  leading: Icon(
                    progress.remaining(l) <= 0.000001
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: progress.remaining(l) <= 0.000001
                        ? Colors.green.shade700
                        : null,
                  ),
                  title: Text(dir.skuName(l.variantId)),
                  subtitle: Text(dir.skuCode(l.variantId)),
                  trailing: Text(
                    '${formatQty(progress.packedOf(l))} / ${formatQty(l.quantity)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const ValueKey('new-package'),
          icon: Icons.add_box_outlined,
          label: 'Nowa paczka',
          tonal: true,
          onPressed: _newPackage,
        ),
        for (final (i, p) in _packages.indexed) _packageCard(i, p),
        messages(),
        if (reason != null) ...[
          const SizedBox(height: 12),
          NoteBox(
            key: const ValueKey('approval-note'),
            warning: true,
            icon: Icons.fact_check_outlined,
            text:
                'Wymaga zatwierdzenia kierownika: ${approvalReasonLabel(reason)}. '
                'Zostało do spakowania: ${_remainingText(progress)}.',
          ),
        ],
        const SizedBox(height: 16),
        BigButton(
          key: const ValueKey('finish'),
          icon: Icons.task_alt,
          label: 'Zakończ pakowanie',
          onPressed: busy ? null : _finish,
        ),
      ],
    );
  }

  String _remainingText(PackingProgress p) {
    final parts = [
      for (final l in plan.lines)
        if (p.remaining(l) > 0.000001)
          '${formatQty(p.remaining(l))} × ${dir.skuCode(l.variantId)}',
    ];
    return parts.isEmpty ? 'nic (nadwyżka)' : parts.join(', ');
  }

  Widget _packageCard(int i, Map<String, dynamic> p) {
    final open = _open == i;
    final contents = (p['contents'] as List).cast<Map<String, dynamic>>();
    return Card(
      key: ValueKey('package-$i'),
      margin: const EdgeInsets.only(top: 12),
      shape: open
          ? RoundedRectangleBorder(
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Paczka ${i + 1}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!open)
                  TextButton(
                    key: ValueKey('open-package-$i'),
                    onPressed: () => setState(() => _selectPackage(i)),
                    child: const Text('Otwórz'),
                  ),
                IconButton(
                  key: ValueKey('remove-package-$i'),
                  tooltip: 'Usuń paczkę',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removePackage(i),
                ),
              ],
            ),
            SelectableText(
              Sscc.format(p['sscc'] as String),
              key: ValueKey('sscc-$i'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            for (final (ci, c) in contents.indexed)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(dir.skuName(c['variantId'] as String?)),
                subtitle: Text(dir.skuCode(c['variantId'] as String?)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatQty(c['quantity'] as num),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      tooltip: 'Usuń pozycję',
                      icon: const Icon(Icons.close),
                      onPressed: () => _removeContent(i, ci),
                    ),
                  ],
                ),
              ),
            if (contents.isEmpty) const Text('Paczka jest pusta.'),
            if (open) ...[
              const Divider(),
              SegmentedButton<String>(
                key: const ValueKey('package-type'),
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                segments: [
                  for (final t in PackageType.all)
                    ButtonSegment(value: t, label: Text(packageTypeLabel(t))),
                ],
                selected: {p['type'] as String},
                onSelectionChanged: (s) {
                  setState(() => p['type'] = s.first);
                  save();
                },
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('package-weight'),
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Waga paczki (kg, opcjonalnie)',
                ),
                onChanged: _setWeight,
              ),
              const SizedBox(height: 12),
              if (_scanned == null)
                ScanInput(
                  name: 'product',
                  onCode: _onProduct,
                  cameraTitle: 'Skanuj towar',
                  label: 'Towar do paczki (kod)',
                  autofocus: false,
                )
              else ...[
                DoneTile('Towar', dir.skuName(_scanned!.variantId)),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('pack-qty'),
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: Theme.of(context).textTheme.headlineSmall,
                  decoration: const InputDecoration(
                    labelText: 'Ilość w paczce',
                  ),
                ),
                const SizedBox(height: 8),
                BigButton(
                  key: const ValueKey('pack-add'),
                  icon: Icons.add,
                  label: 'Dodaj do paczki',
                  onPressed: _addToPackage,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
