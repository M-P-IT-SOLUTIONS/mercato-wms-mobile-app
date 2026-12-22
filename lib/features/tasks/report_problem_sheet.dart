import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../ui/task_labels.dart';
import '../../ui/terminal_widgets.dart';

/// What the operator typed in the "Zgłoś problem" sheet.
class ProblemReport {
  const ProblemReport(this.code, this.message);

  final String code;
  final String? message;
}

/// Bottom sheet with the problem codes of the contract (§5) and a free text.
/// "Inny problem" needs a description. Returns `null` when cancelled.
Future<ProblemReport?> showReportProblemSheet(BuildContext context) =>
    showModalBottomSheet<ProblemReport>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _ReportProblemSheet(),
    );

class _ReportProblemSheet extends StatefulWidget {
  const _ReportProblemSheet();

  @override
  State<_ReportProblemSheet> createState() => _ReportProblemSheetState();
}

class _ReportProblemSheetState extends State<_ReportProblemSheet> {
  final _message = TextEditingController();
  String? _code;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _send() {
    final code = _code;
    if (code == null) {
      return setState(() => _error = 'Wybierz rodzaj problemu.');
    }
    final text = _message.text.trim();
    if (code == ExceptionCode.other && text.isEmpty) {
      return setState(() => _error = 'Opisz problem.');
    }
    Navigator.of(context).pop(ProblemReport(code, text.isEmpty ? null : text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Zgłoś problem',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Zadanie zostanie zablokowane do decyzji kierownika. '
              'Dotychczasowa praca zostaje zapisana.',
            ),
            const SizedBox(height: 12),
            for (final code in ExceptionCode.all)
              Card(
                color: _code == code
                    ? theme.colorScheme.primaryContainer
                    : null,
                child: ListTile(
                  key: ValueKey('exc-$code'),
                  minVerticalPadding: 14,
                  leading: Icon(
                    _code == code
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(
                    exceptionCodeLabel(code),
                    style: theme.textTheme.titleMedium,
                  ),
                  onTap: () => setState(() {
                    _code = code;
                    _error = null;
                  }),
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('exc-message'),
              controller: _message,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Opis (opcjonalnie)',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              ScanMessage(text: _error!, ok: false),
            ],
            const SizedBox(height: 12),
            BigButton(
              key: const ValueKey('exc-send'),
              icon: Icons.report_problem_outlined,
              label: 'Zgłoś i zablokuj zadanie',
              destructive: true,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
