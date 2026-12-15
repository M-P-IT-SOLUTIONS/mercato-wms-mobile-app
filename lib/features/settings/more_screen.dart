import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/auth_service.dart';
import '../catalog/lots_screen.dart';
import '../catalog/locations_screen.dart';
import '../catalog/reservations_screen.dart';
import '../movements/movements_screen.dart';
import '../sync/sync_controller.dart';
import '../sync/sync_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncController>();
    final auth = context.watch<AuthService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Więcej')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historia ruchów'),
            onTap: () => _open(context, const MovementsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: const Text('Partie i terminy ważności'),
            onTap: () => _open(context, const LotsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_border),
            title: const Text('Rezerwacje'),
            onTap: () => _open(context, const ReservationsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: const Text('Lokalizacje'),
            onTap: () => _open(context, const LocationsScreen()),
          ),
          const Divider(),
          ListTile(
            leading: Badge(
              isLabelVisible: sync.attention > 0,
              label: Text('${sync.attention}'),
              child: const Icon(Icons.sync),
            ),
            title: const Text('Synchronizacja'),
            subtitle: Text(
              sync.stats.waiting > 0
                  ? 'W kolejce: ${sync.stats.waiting}'
                  : 'Wszystko wysłane',
            ),
            onTap: () => _open(context, const SyncScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Ustawienia i konto'),
            subtitle: Text(auth.isDemo ? 'Tryb demo' : (auth.email ?? '')),
            onTap: () => _open(context, const SettingsScreen()),
          ),
        ],
      ),
    );
  }
}
