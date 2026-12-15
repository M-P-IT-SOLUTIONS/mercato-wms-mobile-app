import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../ui/formatting.dart';
import '../../ui/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final auth = context.watch<AuthService>();
    final session = auth.session;
    return Scaffold(
      appBar: AppBar(title: const Text('Ustawienia')),
      body: ListView(
        children: [
          const SectionHeader('Konto'),
          InfoRow('Tryb', auth.isDemo ? 'Demo (bez serwera)' : 'Open Mercato'),
          if (!auth.isDemo) InfoRow('Serwer', session?.baseUrl ?? '—'),
          InfoRow('Użytkownik', auth.email ?? '—'),
          const SectionHeader('Dane na urządzeniu'),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Pobierz dane od nowa'),
            subtitle: const Text(
              'Czyści lokalną kopię i pobiera ją z serwera. '
              'Wymaga połączenia.',
            ),
            onTap: () async {
              final unsynced = await services.unsyncedCount();
              if (!context.mounted) return;
              if (unsynced > 0) {
                showSnack(
                  context,
                  'Najpierw wyślij zmiany z kolejki ($unsynced) — w przeciwnym razie zostałyby utracone.',
                );
                return;
              }
              final ok = await confirm(
                context,
                title: 'Pobrać dane od nowa?',
                message:
                    'Lokalna kopia zostanie usunięta i pobrana ponownie z serwera.',
                confirmLabel: 'Pobierz',
              );
              if (ok) await services.resetLocalData();
            },
          ),
          const SectionHeader('Sesja'),
          ListTile(
            leading: Icon(
              Icons.logout,
              color: Theme.of(context).colorScheme.error,
            ),
            title: const Text('Wyloguj'),
            onTap: () async {
              final unsynced = await services.unsyncedCount();
              if (!context.mounted) return;
              final ok = await confirm(
                context,
                title: 'Wylogować?',
                message: unsynced > 0
                    ? 'Masz $unsynced niewysłanych zmian. Zostaną na urządzeniu i '
                          'wyślą się po ponownym zalogowaniu na to samo konto.'
                    : 'Dane zostaną na urządzeniu.',
                confirmLabel: 'Wyloguj',
                destructive: true,
              );
              if (!ok) return;
              await services.logout();
              if (context.mounted) {
                Navigator.of(context).popUntil((r) => r.isFirst);
              }
            },
          ),
          const SectionHeader('O aplikacji'),
          const InfoRow('Wersja', '1.0.0'),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Text(
              'Aplikacja działa na kopii danych zapisanej na urządzeniu. '
              'Zmiany trafiają do kolejki i są wysyłane automatycznie: po zalogowaniu, '
              'gdy wróci połączenie, po każdej zmianie, po powrocie do aplikacji '
              'i co minutę podczas pracy.',
            ),
          ),
        ],
      ),
    );
  }
}
