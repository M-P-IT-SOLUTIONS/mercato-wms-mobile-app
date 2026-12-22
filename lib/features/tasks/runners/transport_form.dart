import 'package:flutter/material.dart';

import '../task_validators.dart';

/// Transport data of a receiving / dispatch task (§4): driver, plates,
/// seal, document number (+ pallets count for receiving, carrier for
/// dispatch).
///
/// Reports every change as the wire map `transport` and the optional pallets
/// count.
class TransportForm extends StatefulWidget {
  const TransportForm({
    super.key,
    required this.initial,
    required this.dispatch,
    required this.onChanged,
    this.errors = const {},
    this.expectedPlate,
    this.expectedPallets,
    this.initialPallets,
    this.carrierHint,
  });

  final Map<String, dynamic> initial;

  /// Dispatch: seal number required + carrier field; receiving: seal state
  /// (`sealIntact`) + pallets count.
  final bool dispatch;
  final void Function(Map<String, dynamic> transport, int? pallets) onChanged;
  final Map<String, String> errors;
  final String? expectedPlate;
  final int? expectedPallets;
  final int? initialPallets;
  final String? carrierHint;

  @override
  State<TransportForm> createState() => _TransportFormState();
}

class _TransportFormState extends State<TransportForm> {
  late final _driver = _ctl('driverName');
  late final _plate = _ctl('vehiclePlate');
  late final _trailer = _ctl('trailerPlate');
  late final _seal = _ctl('sealNumber');
  late final _document = _ctl('documentNumber');
  late final _carrier = _ctl('carrier', fallback: widget.carrierHint);
  late final _pallets = TextEditingController(
    text: widget.initialPallets?.toString() ?? '',
  );
  bool? _sealIntact;

  TextEditingController _ctl(String key, {String? fallback}) =>
      TextEditingController(
        text: (widget.initial[key] as String?) ?? fallback ?? '',
      );

  @override
  void initState() {
    super.initState();
    _sealIntact = widget.initial['sealIntact'] as bool?;
  }

  @override
  void dispose() {
    for (final c in [
      _driver,
      _plate,
      _trailer,
      _seal,
      _document,
      _carrier,
      _pallets,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _emit() {
    String? opt(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final transport = <String, dynamic>{
      'driverName': _driver.text.trim(),
      'vehiclePlate': _plate.text.trim(),
      'trailerPlate': ?opt(_trailer),
      'sealNumber': widget.dispatch ? _seal.text.trim() : opt(_seal),
      'documentNumber': _document.text.trim(),
      if (widget.dispatch) 'carrier': ?opt(_carrier),
      if (!widget.dispatch) 'sealIntact': ?_sealIntact,
    }..removeWhere((_, v) => v == null);
    widget.onChanged(transport, int.tryParse(_pallets.text.trim()));
  }

  Widget _field(
    String key,
    String label,
    TextEditingController c, {
    TextInputType? type,
    bool caps = true,
    String? helper,
    String? error,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      key: ValueKey('field-$key'),
      controller: c,
      keyboardType: type,
      textCapitalization: caps
          ? TextCapitalization.characters
          : TextCapitalization.words,
      style: Theme.of(context).textTheme.titleLarge,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        errorText: error,
      ),
      onChanged: (_) {
        setState(() {});
        _emit();
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final e = widget.errors;
    final plateWarning = TaskEntryValidator.plateWarning(
      _plate.text,
      widget.expectedPlate,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.dispatch)
          _field(
            'carrier',
            'Przewoźnik',
            _carrier,
            caps: false,
            error: e['carrier'],
          ),
        _field(
          'driverName',
          'Kierowca (imię i nazwisko)',
          _driver,
          caps: false,
          error: e['driverName'],
        ),
        _field(
          'vehiclePlate',
          'Numer rejestracyjny pojazdu',
          _plate,
          helper: widget.expectedPlate == null
              ? null
              : 'Oczekiwany: ${widget.expectedPlate}',
          error: e['vehiclePlate'],
        ),
        if (plateWarning != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              plateWarning,
              key: const ValueKey('plate-warning'),
              style: TextStyle(color: Colors.orange.shade900),
            ),
          ),
        _field('trailerPlate', 'Numer naczepy (opcjonalnie)', _trailer),
        _field(
          'sealNumber',
          widget.dispatch ? 'Numer plomby' : 'Numer plomby (opcjonalnie)',
          _seal,
          error: e['sealNumber'],
        ),
        if (!widget.dispatch) ...[
          Text('Stan plomby', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          SegmentedButton<bool>(
            key: const ValueKey('seal-state'),
            showSelectedIcon: false,
            emptySelectionAllowed: true,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: Theme.of(context).textTheme.titleMedium,
            ),
            segments: const [
              ButtonSegment(value: true, label: Text('Nienaruszona')),
              ButtonSegment(value: false, label: Text('Naruszona / brak')),
            ],
            selected: {?_sealIntact},
            onSelectionChanged: (s) {
              setState(() => _sealIntact = s.isEmpty ? null : s.first);
              _emit();
            },
          ),
          if (e['sealIntact'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                e['sealIntact']!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (_sealIntact == false)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Naruszona plomba wymaga zatwierdzenia kierownika.',
                style: TextStyle(color: Colors.orange.shade900),
              ),
            ),
          const SizedBox(height: 12),
        ],
        _field(
          'documentNumber',
          widget.dispatch
              ? 'Numer dokumentu (WZ / CMR)'
              : 'Numer dokumentu (CMR / WZ)',
          _document,
          error: e['documentNumber'],
        ),
        if (!widget.dispatch)
          _field(
            'palletsCount',
            'Liczba palet',
            _pallets,
            type: TextInputType.number,
            caps: false,
            helper: widget.expectedPallets == null
                ? null
                : 'Oczekiwano: ${widget.expectedPallets}',
            error: e['palletsCount'],
          ),
      ],
    );
  }
}
