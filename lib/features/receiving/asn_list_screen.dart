import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';
import 'asn_detail_screen.dart';

/// Inbound shipments (ASN) from the local cache.
class AsnListScreen extends StatefulWidget {
  const AsnListScreen({super.key});

  @override
  State<AsnListScreen> createState() => _AsnListScreenState();
}

class _AsnListScreenState extends State<AsnListScreen> {
  bool _showClosed = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Przyjęcia'),
        actions: [
          IconButton(
            tooltip: _showClosed ? 'Ukryj zamknięte' : 'Pokaż zamknięte',
            icon: Icon(
              _showClosed ? Icons.visibility : Icons.visibility_off_outlined,
            ),
            onPressed: () => setState(() => _showClosed = !_showClosed),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: SearchBar(
              hintText: 'Szukaj po numerze awizo',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<WmsAsnRow>>(
        stream: services.queries.watchAsns(),
        builder: (context, snap) {
          var asns = snap.data ?? const <WmsAsnRow>[];
          if (!_showClosed) {
            asns = asns
                .where(
                  (a) =>
                      a.status != AsnStatus.closed &&
                      a.status != AsnStatus.received,
                )
                .toList();
          }
          if (_query.isNotEmpty) {
            asns = asns
                .where(
                  (a) =>
                      (a.referenceNumber ?? '').toLowerCase().contains(_query),
                )
                .toList();
          }
          if (asns.isEmpty) {
            return const EmptyState(
              icon: Icons.move_to_inbox_outlined,
              text: 'Brak dostaw do przyjęcia',
              hint: 'Nowe awizo pojawią się po synchronizacji.',
            );
          }
          return ListView.separated(
            itemCount: asns.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final asn = asns[i];
              return ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text(asn.referenceNumber ?? 'Awizo ${shortId(asn.id)}'),
                subtitle: Text(
                  [
                    directory.warehouseName(asn.warehouseId),
                    if (asn.expectedAt != null)
                      'oczekiwane ${formatDateTime(asn.expectedAt!)}',
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SyncStatusBadge(asn.syncStatus),
                    const SizedBox(width: 8),
                    StatusPill(
                      asnStatusLabel(asn.status),
                      color: asn.status == AsnStatus.closed
                          ? Colors.grey
                          : null,
                    ),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AsnDetailScreen(asnId: asn.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
