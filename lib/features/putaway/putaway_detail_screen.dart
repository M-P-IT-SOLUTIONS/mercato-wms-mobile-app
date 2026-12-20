import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import '../scan/pickers.dart';
import '../scan/scanner_page.dart';
import '../sync/entity_sync_banner.dart';
import 'putaway_list_screen.dart' show putawayStatusColor;
import 'putaway_scan_validator.dart';

/// One putaway task as a guided run for a warehouse terminal:
/// start -> product scan -> source scan -> target scan -> quantity -> finish.
///
/// Scan steps take a hardware reader (it types like a keyboard, Enter
/// confirms) as well as the camera. Everything is checked against the local
/// cache, so it works offline; "Zakończ" queues one `complete` operation.
class PutawayDetailScreen extends StatefulWidget {
  const PutawayDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<PutawayDetailScreen> createState() => _PutawayDetailScreenState();
}

enum _Step { product, source, target, confirm }

const _stepLabels = {
  _Step.product: 'Towar',
  _Step.source: 'Źródło',
  _Step.target: 'Cel',
  _Step.confirm: 'Ilość',
};

class _PutawayDetailScreenState extends State<PutawayDetailScreen> {
  final _scan = TextEditingController();
  final _focus = FocusNode();
  final _qty = TextEditingController();

  bool _productOk = false;
  bool _sourceOk = false;
  WmsLocationRow? _target;
  String? _error;
  String? _info;
  bool _busy = false;

  @override
  void dispose() {
    _scan.dispose();
    _focus.dispose();
    _qty.dispose();
    super.dispose();
  }

  _Step get _step {
    if (!_productOk) return _Step.product;
    if (!_sourceOk) return _Step.source;
    if (_target == null) return _Step.target;
    return _Step.confirm;
  }

  void _refocus() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _focus.requestFocus();
  });

  Future<void> _start(AppServices services, String taskId) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await services.repo.startPutaway(taskId);
      _refocus();
    } on WmsActionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onCode(String raw, WmsPutawayTaskRow task, WmsDirectory directory) {
    final validator = PutawayScanValidator(task, directory);
    final code = raw.trim();
    setState(() {
      switch (_step) {
        case _Step.product:
          final r = validator.checkProduct(code);
          _productOk = r.ok;
          _error = r.error;
          _info = r.ok
              ? 'Towar OK: ${directory.skuName(task.catalogVariantId)}'
              : null;
        case _Step.source:
          final r = validator.checkSource(code);
          _sourceOk = r.ok;
          _error = r.error;
          _info = r.ok ? 'Lokalizacja źródłowa OK: ${r.value!.code}' : null;
        case _Step.target:
          final r = validator.checkTarget(code);
          _target = r.value;
          _error = r.error;
          _info = r.ok ? 'Lokalizacja docelowa OK: ${r.value!.code}' : null;
          if (r.ok) _qty.text = formatQty(task.quantity);
        case _Step.confirm:
          break;
      }
      _scan.clear();
    });
    _refocus();
  }

  Future<void> _camera(
    WmsPutawayTaskRow task,
    WmsDirectory directory,
    String title,
  ) async {
    final code = await scanCode(context, title: title);
    if (code == null || !mounted) return;
    _onCode(code, task, directory);
  }

  Future<void> _pickTarget(
    WmsPutawayTaskRow task,
    WmsDirectory directory,
  ) async {
    final picked = await pickLocation(
      context,
      warehouseId: task.warehouseId,
      types: PutawayScanValidator.storageTypes,
      title: 'Lokalizacja docelowa',
    );
    if (picked == null || !mounted) return;
    _onCode(picked.code, task, directory);
  }

  Future<void> _finish(AppServices services, WmsPutawayTaskRow task) async {
    if (_busy) return; // double tap: the second press does nothing
    final qty = parseQty(_qty.text);
    if (qty == null || qty <= 0) {
      setState(() {
        _info = null;
        _error = 'Podaj ilość większą od zera.';
      });
      return;
    }
    if (qty > task.quantity + 0.000001) {
      setState(() {
        _info = null;
        _error =
            'Ilość nie może być większa niż w zadaniu '
            '(${formatQty(task.quantity)}).';
      });
      return;
    }
    final target = _target;
    if (target == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await services.repo.completePutaway(
        task.id,
        confirmedQuantity: qty,
        targetLocationId: target.id,
      );
    } on WmsActionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    final userId = context.watch<AuthService>().userId;
    return StreamBuilder<WmsPutawayTaskRow?>(
      stream: services.queries.watchPutawayTask(widget.taskId),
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
        final active =
            t.status == PutawayStatus.open ||
            t.status == PutawayStatus.inProgress;
        final mine = userId != null && t.assignedTo == userId;
        return Scaffold(
          appBar: AppBar(title: Text(directory.skuCode(t.catalogVariantId))),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              EntitySyncBanner(
                entityType: WmsEntityTypes.putawayTask,
                entityId: t.id,
              ),
              _TaskSummary(task: t, directory: directory),
              if (!active) ...[
                _OutcomeCard(task: t),
                _ResultSection(task: t, directory: directory),
              ] else if (!mine)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'To zadanie jest przypisane do innej osoby.',
                    textAlign: TextAlign.center,
                  ),
                )
              else if (t.status == PutawayStatus.open)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: _BigButton(
                    icon: Icons.play_arrow,
                    label: 'Rozpocznij',
                    onPressed: _busy ? null : () => _start(services, t.id),
                  ),
                )
              else
                ..._guidedRun(services, t, directory),
              if (_error != null &&
                  !(active && mine && t.status != PutawayStatus.open))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _Message(text: _error!, ok: false),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _guidedRun(
    AppServices services,
    WmsPutawayTaskRow t,
    WmsDirectory directory,
  ) {
    final step = _step;
    final targetFixed = t.targetLocationId != null;
    final title = switch (step) {
      _Step.product => 'Zeskanuj towar',
      _Step.source => 'Zeskanuj lokalizację źródłową',
      _Step.target => 'Zeskanuj lokalizację docelową',
      _Step.confirm => 'Potwierdź ilość',
    };
    final expected = switch (step) {
      _Step.product =>
        '${directory.skuName(t.catalogVariantId)} (${directory.skuCode(t.catalogVariantId)})',
      _Step.source => directory.locationCode(t.sourceLocationId),
      _Step.target =>
        targetFixed
            ? directory.locationCode(t.targetLocationId)
            : 'dowolna półka lub miejsce składowania',
      _Step.confirm => null,
    };
    return [
      _StepBar(current: step),
      if (_productOk)
        _DoneTile(
          'Towar',
          '${directory.skuName(t.catalogVariantId)} (${directory.skuCode(t.catalogVariantId)})',
        ),
      if (_sourceOk)
        _DoneTile('Źródło', directory.locationCode(t.sourceLocationId)),
      if (_target != null) _DoneTile('Cel', _target!.code),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Krok ${step.index + 1} z 4: $title',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (expected != null) ...[
              const SizedBox(height: 4),
              Text(
                'Oczekiwane: $expected',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
            const SizedBox(height: 12),
            if (step != _Step.confirm) ...[
              TextField(
                key: ValueKey('scan-${step.name}'),
                controller: _scan,
                focusNode: _focus,
                autofocus: true,
                textInputAction: TextInputAction.done,
                style: Theme.of(context).textTheme.headlineSmall,
                decoration: const InputDecoration(
                  labelText: 'Kod (czytnik, klawiatura lub kamera)',
                  prefixIcon: Icon(Icons.qr_code_2),
                ),
                // A hardware reader types the code and presses Enter.
                onSubmitted: (v) => _onCode(v, t, directory),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _BigButton(
                      icon: Icons.photo_camera_outlined,
                      label: 'Kamera',
                      tonal: true,
                      onPressed: () => _camera(t, directory, title),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigButton(
                      icon: Icons.check,
                      label: 'Zatwierdź',
                      onPressed: () => _onCode(_scan.text, t, directory),
                    ),
                  ),
                ],
              ),
              if (step == _Step.target && !targetFixed)
                TextButton.icon(
                  icon: const Icon(Icons.list),
                  label: const Text('Wybierz z listy'),
                  onPressed: () => _pickTarget(t, directory),
                ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('confirm-qty'),
                      controller: _qty,
                      focusNode: _focus,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        labelText: 'Odłożona ilość',
                        helperText:
                            'W zadaniu: ${formatQty(t.quantity)}. Mniej = odłożenie częściowe.',
                      ),
                      onSubmitted: (_) => _finish(services, t),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filledTonal(
                    tooltip: 'Pełna ilość',
                    iconSize: 32,
                    onPressed: () =>
                        setState(() => _qty.text = formatQty(t.quantity)),
                    icon: const Icon(Icons.restart_alt),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BigButton(
                icon: Icons.task_alt,
                label: 'Zakończ',
                onPressed: _busy ? null : () => _finish(services, t),
              ),
            ],
            if (_info != null && _error == null) ...[
              const SizedBox(height: 12),
              _Message(text: _info!, ok: true),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              _Message(text: _error!, ok: false),
            ],
          ],
        ),
      ),
    ];
  }
}

// ----------------------------------------------------------------- parts --

class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tonal = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(64),
      textStyle: Theme.of(context).textTheme.titleLarge,
    );
    final iconWidget = Icon(icon, size: 28);
    final text = Text(label);
    return tonal
        ? FilledButton.tonalIcon(
            style: style,
            onPressed: onPressed,
            icon: iconWidget,
            label: text,
          )
        : FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: iconWidget,
            label: text,
          );
  }
}

/// Unambiguous OK (green, check) / error (red, cross) message.
class _Message extends StatelessWidget {
  const _Message({required this.text, required this.ok});

  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = ok ? Colors.green.shade100 : scheme.errorContainer;
    final fg = ok ? Colors.green.shade900 : scheme.onErrorContainer;
    return Container(
      key: ValueKey(ok ? 'scan-ok' : 'scan-error'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ok ? Icons.check_circle : Icons.cancel, color: fg, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskSummary extends StatelessWidget {
  const _TaskSummary({required this.task, required this.directory});

  final WmsPutawayTaskRow task;
  final WmsDirectory directory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sku = directory.skus[task.catalogVariantId];
    final target = task.targetLocationId == null
        ? 'dowolna lokalizacja'
        : directory.locationCode(task.targetLocationId);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                directory.skuName(task.catalogVariantId),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                directory.skuCode(task.catalogVariantId),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${formatQty(task.quantity)} ${sku?.defaultUom ?? 'szt.'}',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${directory.locationCode(task.sourceLocationId)}  →  $target',
                style: theme.textTheme.titleLarge,
              ),
              if (task.lotId != null)
                Text('Partia: ${directory.lotNumber(task.lotId)}'),
              if (task.serialNumber != null)
                Text('Nr seryjny: ${task.serialNumber}'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  StatusPill(
                    putawayStatusLabel(task.status),
                    color: putawayStatusColor(theme.colorScheme, task.status),
                  ),
                  StatusPill(
                    'Priorytet ${task.priority}',
                    color: theme.colorScheme.outline,
                    icon: Icons.flag_outlined,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.current});

  final _Step current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          for (final s in _Step.values)
            Expanded(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: s.index < current.index
                        ? Colors.green.shade600
                        : s == current
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    foregroundColor: s.index <= current.index
                        ? Colors.white
                        : scheme.outline,
                    child: s.index < current.index
                        ? const Icon(Icons.check, size: 20)
                        : Text('${s.index + 1}'),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _stepLabels[s]!,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: s == current ? FontWeight.w800 : null,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DoneTile extends StatelessWidget {
  const _DoneTile(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Row(
      children: [
        Icon(Icons.check_circle, color: Colors.green.shade700),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

/// State of a finished task: done and confirmed, waiting for the server,
/// rejected / in conflict, or cancelled.
class _OutcomeCard extends StatelessWidget {
  const _OutcomeCard({required this.task});

  final WmsPutawayTaskRow task;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (
      IconData icon,
      String title,
      String text,
      Color bg,
      Color fg,
    ) = switch ((task.status, task.syncStatus)) {
      (PutawayStatus.cancelled, _) => (
        Icons.block,
        'Anulowane',
        'Kierownik anulował to zadanie. Towar pozostaje w strefie buforowej.',
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      (_, EntitySyncStatus.pending) => (
        Icons.cloud_upload_outlined,
        'Oczekuje na synchronizację',
        'Odłożenie zapisane na urządzeniu. Ruch magazynowy powstanie po wysłaniu do serwera.',
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      (_, EntitySyncStatus.error) => (
        Icons.error_outline,
        'Błąd operacji',
        'Odłożenie nie zostało zaksięgowane na serwerze. Szczegóły są w komunikacie powyżej.',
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
      _ => (
        Icons.check_circle,
        'Zakończone',
        'Odłożenie zostało zaksięgowane.',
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
}

/// "Wynik" of a `done` task: the booked movement and when.
class _ResultSection extends StatelessWidget {
  const _ResultSection({required this.task, required this.directory});

  final WmsPutawayTaskRow task;
  final WmsDirectory directory;

  @override
  Widget build(BuildContext context) {
    if (task.status != PutawayStatus.done) return const SizedBox.shrink();
    final waiting = task.syncStatus == EntitySyncStatus.pending;
    final failed =
        task.syncStatus == EntitySyncStatus.error ||
        task.syncStatus == EntitySyncStatus.conflict;
    final movement = task.resultMovementId;
    final completedAt = task.completedAt;
    return Column(
      key: const ValueKey('result'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Wynik'),
        InfoRow(
          'Odłożono',
          '${formatQty(task.quantity)} → ${directory.locationCode(task.targetLocationId)}',
        ),
        InfoRow(
          'Ruch magazynowy',
          movement != null
              ? shortId(movement)
              : waiting
              ? 'po synchronizacji'
              : failed
              ? 'brak (operacja niezaksięgowana)'
              : '—',
        ),
        InfoRow(
          'Czas',
          completedAt != null
              ? formatDateTime(completedAt)
              : waiting
              ? 'po synchronizacji'
              : '—',
        ),
      ],
    );
  }
}
