import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../../ui/formatting.dart';
import '../../../ui/task_labels.dart';
import '../../../ui/terminal_widgets.dart';
import '../../../ui/widgets.dart';
import '../signature_pad.dart';
import '../task_validators.dart';
import 'task_runner.dart';
import 'transport_form.dart';

/// Receiving a delivery from a truck: transport data -> remarks -> signatures
/// (receiver, driver or a documented refusal) -> summary.
class ReceivingRunner extends TaskRunner {
  const ReceivingRunner({super.key, required super.ctx});

  @override
  State<ReceivingRunner> createState() => _ReceivingRunnerState();
}

class _ReceivingRunnerState extends TaskRunnerState<ReceivingRunner> {
  static const _labels = ['Transport', 'Uwagi', 'Podpisy', 'Podsumowanie'];

  late int _step;
  late Map<String, dynamic> _transport;
  int? _pallets;
  late List<Map<String, dynamic>> _remarks;
  late Map<String, Map<String, dynamic>> _signatures; // by role
  Map<String, String> _transportErrors = {};

  String _remarkCode = RemarkCode.damage;
  final _remarkText = TextEditingController();

  @override
  void initState() {
    super.initState();
    final d = ctx.initial;
    _step = (d['step'] as int?) ?? 0;
    _transport = ((d['transport'] as Map?) ?? const {}).cast<String, dynamic>();
    _pallets = d['palletsCount'] as int?;
    _remarks = [
      for (final r in (d['remarks'] as List? ?? const []))
        (r as Map).cast<String, dynamic>(),
    ];
    _signatures = {
      for (final s in (d['signatures'] as List? ?? const []))
        (s as Map)['role'] as String: s.cast<String, dynamic>(),
    };
  }

  @override
  void dispose() {
    _remarkText.dispose();
    super.dispose();
  }

  @override
  Map<String, dynamic> toDraft() => {'step': _step, ..._result()};

  Map<String, dynamic> _result() => {
    'transport': _transport,
    'palletsCount': ?_pallets,
    'remarks': _remarks,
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

  void _next() {
    switch (_step) {
      case 0:
        final errors = TaskEntryValidator.transportErrors(
          _transport,
          dispatch: false,
        );
        if (errors.isNotEmpty) {
          setState(() {
            _transportErrors = errors;
            error = 'Uzupełnij dane transportu.';
          });
          return;
        }
        _transportErrors = {};
        _go(1);
      case 1:
        _go(2);
      case 2:
        final needDriver = plan.requireDriverSignature;
        if (_signatures[SignatureRole.receiver] == null) {
          return fail('Odbiorca musi się podpisać.');
        }
        if (needDriver && _signatures[SignatureRole.driver] == null) {
          return fail('Potrzebny podpis kierowcy albo odmowa z powodem.');
        }
        _go(3);
    }
  }

  void _addRemark() {
    final text = _remarkText.text.trim();
    if (text.isEmpty) return fail('Opisz uwagę.');
    setState(() {
      _remarks.add({'code': _remarkCode, 'text': text});
      _remarkText.clear();
      error = null;
    });
    save();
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

  @override
  Widget build(BuildContext context) {
    final reason = TaskRules.approvalReason(
      TaskType.receiving,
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
              0 => _transportStep(),
              1 => _remarksStep(),
              2 => _signaturesStep(),
              _ => _summaryStep(reason),
            },
            messages(),
            if (_step < 3)
              navRow(
                step: _step,
                onBack: () => _go(_step - 1),
                nextLabel: 'Dalej',
                onNext: _next,
              )
            else
              navRow(
                step: _step,
                onBack: () => _go(_step - 1),
                nextLabel: 'Zakończ',
                nextIcon: Icons.task_alt,
                onNext: busy ? null : () => finish(_result()),
              ),
          ],
        ),
      ],
    );
  }

  String? _hint() {
    final parts = [
      if (plan.carrier != null) 'Przewoźnik: ${plan.carrier}',
      if (ctx.task.sourceRef != null) 'Awizo: ${ctx.task.sourceRef}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _transportStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle('Dane transportu', hint: _hint()),
      const SizedBox(height: 12),
      TransportForm(
        initial: _transport,
        dispatch: false,
        errors: _transportErrors,
        expectedPlate: plan.expectedVehiclePlate,
        expectedPallets: plan.expectedPallets,
        initialPallets: _pallets,
        onChanged: (t, p) {
          _transport = t;
          _pallets = p;
          save(soon: true);
        },
      ),
    ],
  );

  Widget _remarksStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle(
        'Uwagi do dostawy',
        hint: 'Uszkodzenie, niedobór lub nadwyżka. Można pominąć.',
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final code in RemarkCode.all)
            ChoiceChip(
              key: ValueKey('remark-$code'),
              label: Text(
                remarkCodeLabel(code),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              selected: _remarkCode == code,
              onSelected: (_) => setState(() => _remarkCode = code),
            ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('remark-text'),
        controller: _remarkText,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Opis uwagi'),
      ),
      const SizedBox(height: 12),
      BigButton(
        key: const ValueKey('remark-add'),
        icon: Icons.add_comment_outlined,
        label: 'Dodaj uwagę',
        tonal: true,
        onPressed: _addRemark,
      ),
      if (_remarks.isNotEmpty) ...[
        const SizedBox(height: 12),
        for (final (i, r) in _remarks.indexed)
          Card(
            child: ListTile(
              leading: Icon(
                r['code'] == RemarkCode.damage
                    ? Icons.report_problem_outlined
                    : Icons.notes,
              ),
              title: Text(remarkCodeLabel(r['code'] as String)),
              subtitle: Text('${r['text']}'),
              trailing: IconButton(
                tooltip: 'Usuń uwagę',
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  setState(() => _remarks.removeAt(i));
                  save();
                },
              ),
            ),
          ),
      ],
      if (_remarks.any((r) => r['code'] == RemarkCode.damage) ||
          _transport['sealIntact'] == false) ...[
        const SizedBox(height: 8),
        const NoteBox(
          warning: true,
          icon: Icons.fact_check_outlined,
          text:
              'Uszkodzenie lub naruszona plomba: zadanie trafi do zatwierdzenia przez kierownika.',
        ),
      ],
    ],
  );

  Widget _signaturesStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      stepTitle(
        'Podpisy',
        hint:
            'Podpisuje odbiorca i kierowca (kierowca może odmówić z powodem).',
      ),
      const SizedBox(height: 8),
      SignatureTile(
        role: SignatureRole.receiver,
        defaultName: ctx.operatorName,
        signature: _signatures[SignatureRole.receiver],
        onChanged: (s) => _sign(SignatureRole.receiver, s),
      ),
      SignatureTile(
        role: SignatureRole.driver,
        defaultName: (_transport['driverName'] as String?) ?? '',
        signature: _signatures[SignatureRole.driver],
        canRefuse: true,
        optional: !plan.requireDriverSignature,
        onChanged: (s) => _sign(SignatureRole.driver, s),
      ),
    ],
  );

  Widget _summaryStep(String? reason) {
    final t = _transport;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepTitle('Podsumowanie'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                InfoRow('Kierowca', '${t['driverName']}'),
                InfoRow('Pojazd', '${t['vehiclePlate']}'),
                if (t['trailerPlate'] != null)
                  InfoRow('Naczepa', '${t['trailerPlate']}'),
                InfoRow(
                  'Plomba',
                  '${t['sealNumber'] ?? '—'} · '
                      '${t['sealIntact'] == true ? 'nienaruszona' : 'NARUSZONA'}',
                ),
                InfoRow('Dokument', '${t['documentNumber']}'),
                InfoRow('Palety', _pallets?.toString() ?? '—'),
                InfoRow(
                  'Uwagi',
                  _remarks.isEmpty ? 'brak' : '${_remarks.length}',
                ),
                InfoRow(
                  'Odbiorca',
                  _signatureLine(_signatures[SignatureRole.receiver]),
                ),
                InfoRow(
                  'Kierowca',
                  _signatureLine(_signatures[SignatureRole.driver]),
                ),
              ],
            ),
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

  String _signatureLine(Map<String, dynamic>? s) {
    if (s == null) return 'brak';
    if (s['refused'] == true) return 'odmowa: ${s['refusalReason']}';
    final at = DateTime.tryParse('${s['signedAt']}');
    return '${s['name']}${at == null ? '' : ' · ${formatDateTime(at)}'}';
  }
}
