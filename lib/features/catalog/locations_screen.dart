import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/directory_controller.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>().directory;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokalizacje'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: SearchBar(
              hintText: 'Szukaj lokalizacji',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<StockLine>>(
        stream: services.queries.watchStock(),
        builder: (context, stockSnap) {
          final stockBy = <String, double>{};
          for (final l in stockSnap.data ?? const <StockLine>[]) {
            stockBy.update(
              l.key.locationId,
              (v) => v + l.effectiveOnHand,
              ifAbsent: () => l.effectiveOnHand,
            );
          }
          final locations =
              directory.locations.values
                  .where(
                    (l) =>
                        _query.isEmpty || l.code.toLowerCase().contains(_query),
                  )
                  .toList()
                ..sort((a, b) => a.code.compareTo(b.code));
          if (locations.isEmpty) {
            return const EmptyState(
              icon: Icons.place_outlined,
              text: 'Brak lokalizacji',
            );
          }
          return ListView.separated(
            itemCount: locations.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final l = locations[i];
              final total = stockBy[l.id] ?? 0;
              return ListTile(
                leading: Icon(l.isActive ? Icons.place_outlined : Icons.block),
                title: Text(l.code),
                subtitle: Text(
                  [
                    locationTypeLabel(l.type),
                    if (directory.warehouses.length > 1)
                      directory.warehouseName(l.warehouseId),
                    if (!l.isActive) 'nieaktywna',
                  ].join(' · '),
                ),
                trailing: Text(total == 0 ? '' : '${formatQty(total)} szt.'),
              );
            },
          );
        },
      ),
    );
  }
}
