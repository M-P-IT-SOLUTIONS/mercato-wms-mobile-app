import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    return Scaffold(
      appBar: AppBar(title: const Text('Rezerwacje')),
      body: StreamBuilder<List<WmsReservationRow>>(
        stream: services.queries.watchReservations(),
        builder: (context, snap) {
          final items = snap.data ?? const <WmsReservationRow>[];
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.bookmark_border,
              text: 'Brak aktywnych rezerwacji',
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = items[i];
              return ListTile(
                leading: const Icon(Icons.bookmark_border),
                title: Text(
                  '${formatQty(r.quantity)} szt. ${directory.skuName(r.catalogVariantId)}',
                ),
                subtitle: Text(
                  [
                    '${r.sourceType} ${r.sourceId}',
                    if (r.lotId != null)
                      'partia ${directory.lotNumber(r.lotId)}',
                    if (r.expiresAt != null) 'do ${formatDate(r.expiresAt!)}',
                  ].join(' · '),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
