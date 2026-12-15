import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';

class LotsScreen extends StatelessWidget {
  const LotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Partie i terminy ważności')),
      body: StreamBuilder<List<WmsLotRow>>(
        stream: services.queries.watchLots(),
        builder: (context, snap) {
          final lots = [...?snap.data]
            ..sort(
              (a, b) => (a.expiresAt ?? DateTime(9999)).compareTo(
                b.expiresAt ?? DateTime(9999),
              ),
            );
          if (lots.isEmpty) {
            return const EmptyState(
              icon: Icons.label_outline,
              text: 'Brak partii',
            );
          }
          return ListView.separated(
            itemCount: lots.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final lot = lots[i];
              final expiry = lot.expiresAt;
              final expired = expiry != null && expiry.isBefore(now);
              final soon =
                  expiry != null &&
                  !expired &&
                  expiry.isBefore(now.add(const Duration(days: 30)));
              final color = expired
                  ? Theme.of(context).colorScheme.error
                  : (soon ? Colors.orange.shade800 : null);
              return ListTile(
                title: Text(
                  '${lot.lotNumber} · ${directory.skuName(lot.catalogVariantId)}',
                ),
                subtitle: Text(
                  expiry == null
                      ? 'bez terminu ważności'
                      : '${formatDate(expiry)} · ${expiryLabel(expiry, now)}',
                  style: TextStyle(color: color),
                ),
                trailing: lot.status == 'available'
                    ? null
                    : StatusPill(lot.status, color: Colors.grey),
              );
            },
          );
        },
      ),
    );
  }
}
