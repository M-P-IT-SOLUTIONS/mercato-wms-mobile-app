import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import '../scan/pickers.dart';
import '../sync/entity_sync_banner.dart';

class PutawayDetailScreen extends StatefulWidget {
  const PutawayDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<PutawayDetailScreen> createState() => _PutawayDetailScreenState();
}

class _PutawayDetailScreenState extends State<PutawayDetailScreen> {
  final _qty = TextEditingController();
  bool _qtyInit = false;
  String? _targetId;
  String? _error;

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    try {
      await action();
      if (mounted && done != null) showSnack(context, done);
    } on WmsActionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    final userId = context.read<AuthService>().userId;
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
        if (!_qtyInit) {
          _qty.text = formatQty(t.quantity);
          _targetId = t.targetLocationId;
          _qtyInit = true;
        }
        final active =
            t.status == PutawayStatus.open ||
            t.status == PutawayStatus.inProgress;
        final mine = userId != null && t.assignedTo == userId;
        final sku = directory.skus[t.catalogVariantId];
        return Scaffold(
          appBar: AppBar(
            title: Text(directory.skuCode(t.catalogVariantId)),
            actions: [
              if (active)
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v != 'cancel') return;
                    final ok = await confirm(
                      context,
                      title: 'Anulować zadanie?',
                      message: 'Towar pozostanie w strefie buforowej.',
                      confirmLabel: 'Anuluj zadanie',
                      destructive: true,
                    );
                    if (ok) {
                      await _run(
                        () => services.repo.cancelPutaway(t.id),
                        done: 'Anulowanie zapisane.',
                      );
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'cancel',
                      child: Text('Anuluj zadanie'),
                    ),
                  ],
                ),
            ],
          ),
          body: ListView(
            children: [
              EntitySyncBanner(
                entityType: WmsEntityTypes.putawayTask,
                entityId: t.id,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    InfoRow('Towar', directory.skuName(t.catalogVariantId)),
                    InfoRow('Status', putawayStatusLabel(t.status)),
                    InfoRow('Skąd', directory.locationCode(t.sourceLocationId)),
                    InfoRow(
                      'Ilość',
                      '${formatQty(t.quantity)} ${sku?.defaultUom ?? 'szt.'}',
                    ),
                    if (t.lotId != null)
                      InfoRow('Partia', directory.lotNumber(t.lotId)),
                    if (t.serialNumber != null)
                      InfoRow('Nr seryjny', t.serialNumber!),
                    InfoRow('Priorytet', '${t.priority}'),
                    if (t.assignedTo != null)
                      InfoRow(
                        'Przypisane',
                        mine ? 'do mnie' : 'do innej osoby',
                      ),
                  ],
                ),
              ),
              if (active) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LocationField(
                        label: 'Lokalizacja docelowa',
                        warehouseId: t.warehouseId,
                        value: _targetId,
                        excludeId: t.sourceLocationId,
                        onChanged: (l) => _targetId = l?.id,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _qty,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Odłożona ilość',
                          helperText:
                              'Mniej niż w zadaniu = odłożenie częściowe',
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (t.assignedTo == null && userId != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.person_add_alt),
                            label: const Text('Przejmij zadanie'),
                            onPressed: () => _run(
                              () => services.repo.assignPutawayToMe(
                                t.id,
                                userId: userId,
                              ),
                              done: 'Zadanie przypisane do Ciebie.',
                            ),
                          ),
                        ),
                      if (t.status == PutawayStatus.open)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Rozpocznij'),
                            onPressed: () =>
                                _run(() => services.repo.startPutaway(t.id)),
                          ),
                        ),
                      FilledButton.icon(
                        icon: const Icon(Icons.check),
                        label: const Text('Zakończ odkładanie'),
                        onPressed: () {
                          final qty = parseQty(_qty.text);
                          if (qty == null || qty <= 0) {
                            setState(
                              () => _error = 'Podaj ilość większą od zera.',
                            );
                            return;
                          }
                          final target = _targetId;
                          if (target == null) {
                            setState(
                              () => _error = 'Wybierz lokalizację docelową.',
                            );
                            return;
                          }
                          setState(() => _error = null);
                          _run(
                            () => services.repo.completePutaway(
                              t.id,
                              confirmedQuantity: qty,
                              targetLocationId: target,
                            ),
                            done: 'Odłożenie zapisane na urządzeniu.',
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
