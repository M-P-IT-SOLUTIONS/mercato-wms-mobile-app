import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../app/directory_controller.dart';
import '../../ui/widgets.dart';

/// Overview computed from the local cache (works offline).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  /// Switches the bottom tab (1 = receiving, 2 = tasks, 3 = stock).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final directory = context.watch<DirectoryController>();
    // Task counters are the signed-in user's own, not the whole warehouse's.
    final userId = context.watch<AuthService>().userId;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pulpit'),
        actions: [
          if (directory.multiWarehouse)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${directory.directory.warehouses.length} magazyny',
                ),
              ),
            ),
        ],
      ),
      body: StreamBuilder<WmsDashboardStats>(
        stream: services.queries.watchDashboard(userId: userId),
        builder: (context, snap) {
          final stats = snap.data;
          if (stats == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (directory.directory.skus.isEmpty &&
              directory.directory.locations.isEmpty) {
            return const EmptyState(
              icon: Icons.cloud_download_outlined,
              text: 'Brak danych na urządzeniu',
              hint:
                  'Połącz się z serwerem, aby pobrać dane magazynu. '
                  'Po pierwszej synchronizacji aplikacja działa offline.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  _Tile(
                    icon: Icons.move_to_inbox,
                    value: stats.expectedAsns,
                    label: 'Oczekujące dostawy',
                    onTap: () => onNavigate(1),
                  ),
                  _Tile(
                    icon: Icons.assignment_outlined,
                    value: stats.myActiveTasks,
                    label: 'Moje zadania',
                    onTap: () => onNavigate(2),
                  ),
                  if (stats.myAttentionTasks > 0)
                    _Tile(
                      icon: Icons.fact_check_outlined,
                      value: stats.myAttentionTasks,
                      label: 'Czeka na kierownika',
                      color: Colors.orange.shade800,
                      onTap: () => onNavigate(2),
                    ),
                  _Tile(
                    icon: Icons.trending_down,
                    value: stats.lowStockSkus,
                    label: 'Niski stan',
                    color: stats.lowStockSkus > 0
                        ? Colors.orange.shade800
                        : null,
                    onTap: () => onNavigate(3),
                  ),
                  _Tile(
                    icon: Icons.hourglass_bottom,
                    value: stats.expiringLots + stats.expiredLots,
                    label: 'Partie z kończącą się datą',
                    color: stats.expiredLots > 0
                        ? Theme.of(context).colorScheme.error
                        : (stats.expiringLots > 0
                              ? Colors.orange.shade800
                              : null),
                    onTap: () => onNavigate(4),
                  ),
                ],
              ),
              const SectionHeader('Dzisiaj'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.swap_horiz),
                      title: const Text('Ruchy magazynowe'),
                      trailing: Text('${stats.movementsToday}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.inbox),
                      title: const Text('Pozycje do przyjęcia'),
                      trailing: Text('${stats.openReceivingLines}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.cloud_upload_outlined),
                      title: const Text('Zmiany czekające na wysłanie'),
                      trailing: Text('${stats.pendingOperations}'),
                    ),
                  ],
                ),
              ),
              if (stats.belowSafetySkus > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.warning_amber_rounded),
                      title: Text(
                        '${stats.belowSafetySkus} towar(ów) poniżej zapasu bezpieczeństwa',
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final int value;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: c),
              Text(
                '$value',
                style: theme.textTheme.headlineMedium?.copyWith(color: c),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
