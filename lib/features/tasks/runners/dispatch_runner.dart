import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../../ui/formatting.dart';
import '../../../ui/task_labels.dart';
import '../../../ui/terminal_widgets.dart';
import '../signature_pad.dart';
import '../task_validators.dart';
import 'task_runner.dart';
import 'transport_form.dart';

/// Loading a truck: scan the SSCC of every package, mark the missing ones,
/// transport + seal data, document checklist, signatures (driver, optional
/// loader).
class DispatchRunner extends TaskRunner {
  const DispatchRunner({super.key, required super.ctx});

  @override
  State<DispatchRunner> createState() => _DispatchRunnerState();
}

class _DispatchRunnerState extends TaskRunnerState<DispatchRunner> {
  static const _labels = ['Paczki', 'Transport', 'Dokumenty', 'Podpisy'];

  late int _step;
  late Set<String> _loaded;
  late Set<String> _missing;
  late Map<String, dynamic> _transport;
  bool? _documents;
  late Map<String, Map<String, dynamic>> _signatures;
  Map<String, String> _transportErrors = {};

  List<ExpectedPackage> get _expected => plan.expectedPackages;

  @override
  void initState() {
    super.initState();
    final d = ctx.initial;
    _step = (d['step'] as int?) ?? 0;
    _loaded = {for (final id in (d['loaded'] as List? ?? const [])) '$id'};
    _missing = {for (final id in (d['missing'] as List? ?? const [])) '$id'};
    _transport = ((d['transport'] as Map?) ?? const {}).cast<String, dynamic>();
    _documents = (d['checklist'] as Map?)?['documentsHanded'] as bool?;
    _signatures = {
      for (final s in (d['signatures'] as List? ?? const []))
        (s as Map)['role'] as String: s.cast<String, dynamic>(),
    };
  }

  @override
  Map<String, dynamic> toDraft() => {'step': _step, ..._result()};

  Map<String, dynamic> _result() => {
    'loaded': [
      for (final p in _expected)
        if (_loaded.contains(p.packageId)) p.packageId,
    ],
    'missing': [
      for (final p in _expected)
        if (_missing.contains(p.packageId)) p.packageId,
    ],
    'transport': _transport,
    'checklist': {'documentsHanded': ?_documents},
    'signatures': _signatures.values.toList(),
  };

  void _go(int step) {
    setState(() {
      _step = step;
      error = null;
      info = null;
    });
    save();
  }

  void _onSscc(String code) {
    final check = scan.package(code, _expected, _loaded);
    if (!check.ok) return fail(check.error!);
    final pkg = check.value!;
    setState(() {
      _loaded.add(pkg.packageId);
      _missing.remove(pkg.packageId);
      error = null;
      info =
          'Załadowano paczkę ${Sscc.format(pkg.sscc)} (${_loaded.length} z ${_expected.length}).';
    });
    save();
  }

  void _toggleMissing(ExpectedPackage p) {
    setState(() {
      if (_missing.contains(p.packageId)) {
        _missing.remove(p.packageId);
      } else {
        _missing.add(p.packageId);
        _loaded.remove(p.packageId);
      }
      error = null;
      info = null;
    });
    save();
  }

  void _unload(ExpectedPackage p) {
    setState(() => _loaded.remove(p.packageId));
    save();
  }

  void _next() {
    switch (_step) {
      case 0:
        final open = _expected
            .where(
              (p) =>
                  !_loaded.contains(p.packageId) &&
                  !_missing.contains(p.packageId),
            )
            .length;
        if (open > 0) {
          return fail(
            'Jeszcze $open paczek: zeskanuj SSCC albo oznacz jako brakujące.',
          );
        }
        _go(1);
      case 1:
        final errors = TaskEntryValidator.transportErrors(
          _transport,
          dispatch: true,
        );
        if (errors.isNotEmpty) {
          setState(() {
            _transportErrors = errors;
            error = 'Uzupełnij dane transportu.';
          });
          return;
        }
        _transportErrors = {};
        _go(2);
      case 2:
        if (_documents == null) {
          return fail('Zaznacz, czy dokumenty zostały wydane kierowcy.');
        }
        _go(3);
    }
  }

  void _sign(String role, Map<String, dynamic>? signature) {
    setState(() {
      if (signature == null) {
        _signatures.remove(role);
      } else {
        _signatures[role] = signature;
      }
      error = null;
    });
    save();
  }

  void _submit() {
    if (_signatures[SignatureRole.driver] == null) {
      return fail('Potrzebny podpis kierowcy albo odmowa z powodem.');
    }
    finish(_result());
  }

  @override
  Widget build(BuildContext context) {
    final reason = TaskRules.approvalReason(
      TaskType.dispatch,
      ctx.task.payload,
      _result(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepBar(labels: _labels, current: _step, onTap: _go),
        RunnerBody(
          children: [
            switch (_step) {
              0 => _packagesStep(),
              1 => _transportStep(),
              2 => _documentsStep(),
              _ => _signaturesStep(reason),
            },
            messages(),
            navRow(
              step: _step,
              onBack: () => _go(_step - 1),
              nextLabel: _step < 3 ? 'Dalej' : 'Zakończ załadunek',
              nextIcon: _step < 3 ? Icons.arrow_forward : Icons.task_alt,
              onNext: _step < 3 ? _next : (busy ? null : _submit),
            ),
          ],
        ),
      ],
    );
  }

  Widget _packagesStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle(
        'Załadowano ${_loaded.length} z ${_expected.length}',
        hint: 'Zeskanuj etykietę SSCC każdej paczki.',
      ),
      const SizedBox(height: 12),
      ScanInput(name: 'sscc', onCode: _onSscc, cameraTitle: 'Skanuj SSCC'),
      const SizedBox(height: 12),
      for (final p in _expected) _packageTile(p),
    ],
  );

  Widget _packageTile(ExpectedPackage p) {
    final loaded = _loaded.contains(p.packageId);
    final missing = _missing.contains(p.packageId);
    final contents = p.summary
        .map(
          (l) =>
              '${formatQty(l.quantity)} × ${l.sku ?? dir.skuCode(l.variantId)}',
        )
        .join(', ');
    return Card(
      key: ValueKey('pkg-${p.packageId}'),
      child: ListTile(
        minVerticalPadding: 10,
        leading: Icon(
          loaded
              ? Icons.check_circle
              : missing
              ? Icons.error_outline
              : Icons.inventory_2_outlined,
          color: loaded
              ? Colors.green.shade700
              : missing
              ? Theme.of(context).colorScheme.error
              : null,
        ),
        title: Text(Sscc.format(p.sscc)),
        subtitle: Text(
          '${loaded
              ? 'Załadowana'
              : missing
              ? 'BRAKUJE'
              : 'Do załadowania'}'
          '${contents.isEmpty ? '' : ' · $contents'}',
        ),
        trailing: loaded
            ? IconButton(
                tooltip: 'Cofnij załadunek',
                icon: const Icon(Icons.undo),
                onPressed: () => _unload(p),
              )
            : TextButton(
                key: ValueKey('missing-${p.packageId}'),
                onPressed: () => _toggleMissing(p),
                child: Text(missing ? 'Jednak jest' : 'Brakuje'),
              ),
      ),
    );
  }

  Widget _transportStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle('Transport i plomba'),
      const SizedBox(height: 12),
      TransportForm(
        initial: _transport,
        dispatch: true,
        errors: _transportErrors,
        expectedPlate: plan.expectedVehiclePlate,
        carrierHint: plan.carrier,
        onChanged: (t, _) {
          _transport = t;
          save(soon: true);
        },
      ),
    ],
  );

  Widget _documentsStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle('Lista kontrolna dokumentów'),
      const SizedBox(height: 8),
      Text(
        'Dokumenty (WZ / CMR) wydane kierowcy?',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      SegmentedButton<bool>(
        key: const ValueKey('documents-handed'),
        showSelectedIcon: false,
        emptySelectionAllowed: true,
        style: SegmentedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: Theme.of(context).textTheme.titleMedium,
        ),
        segments: const [
          ButtonSegment(value: true, label: Text('Tak')),
          ButtonSegment(value: false, label: Text('Nie')),
        ],
        selected: {?_documents},
        onSelectionChanged: (v) {
          setState(() {
            _documents = v.isEmpty ? null : v.first;
            error = null;
          });
          save();
        },
      ),
      if (_documents == false)
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: NoteBox(
            warning: true,
            text: 'Brak dokumentów wymaga zatwierdzenia kierownika.',
          ),
        ),
    ],
  );

  Widget _signaturesStep(String? reason) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle(
        'Podpisy',
        hint: 'Kierowca podpisuje odbiór; ładujący opcjonalnie.',
      ),
      const SizedBox(height: 8),
      SignatureTile(
        role: SignatureRole.driver,
        defaultName: (_transport['driverName'] as String?) ?? '',
        signature: _signatures[SignatureRole.driver],
        canRefuse: true,
        onChanged: (s) => _sign(SignatureRole.driver, s),
      ),
      SignatureTile(
        role: SignatureRole.loader,
        defaultName: ctx.operatorName,
        signature: _signatures[SignatureRole.loader],
        optional: true,
        onChanged: (s) => _sign(SignatureRole.loader, s),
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
}
