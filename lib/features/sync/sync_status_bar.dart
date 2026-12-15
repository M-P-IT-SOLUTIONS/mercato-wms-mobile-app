import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:provider/provider.dart';

import '../../ui/formatting.dart';
import 'sync_controller.dart';
import 'sync_screen.dart';

/// Banner with the current synchronization state. Tap opens the sync screen.
class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncController>();
    final scheme = Theme.of(context).colorScheme;
    final stats = sync.stats;
    final state = sync.state;

    final (IconData icon, String text, Color bg, Color fg) = switch (true) {
      _ when sync.isSyncing => (
        Icons.sync,
        'Synchronizacja…',
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      _ when sync.openConflicts > 0 => (
        Icons.warning_amber_rounded,
        'Konflikty do rozwiązania: ${sync.openConflicts}',
        Colors.orange.shade100,
        Colors.orange.shade900,
      ),
      _ when stats.failed > 0 => (
        Icons.report_gmailerrorred,
        'Zmiany odrzucone przez serwer: ${stats.failed}',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      _ when !sync.deviceOnline => (
        Icons.wifi_off,
        stats.waiting > 0
            ? 'Tryb offline — w kolejce: ${stats.waiting}'
            : 'Tryb offline — pracujesz na danych z urządzenia',
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      _ when state.phase == SyncPhase.authRequired => (
        Icons.lock_outline,
        'Sesja wygasła — zaloguj się ponownie (zmiany są bezpieczne)',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      _ when state.phase == SyncPhase.offline => (
        Icons.cloud_off,
        stats.waiting > 0
            ? 'Serwer nieosiągalny — w kolejce: ${stats.waiting}'
            : 'Serwer nieosiągalny — ponowimy automatycznie',
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      _ when state.phase == SyncPhase.error => (
        Icons.error_outline,
        'Błąd synchronizacji: ${state.lastError ?? '?'}',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      _ when stats.waiting > 0 => (
        Icons.cloud_upload_outlined,
        'Zmiany w kolejce: ${stats.waiting}',
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      _ => (
        Icons.cloud_done_outlined,
        state.lastSyncedAt == null
            ? 'Jeszcze nie synchronizowano'
            : 'Zsynchronizowano o ${formatTime(state.lastSyncedAt!)}',
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
    };

    return Material(
      color: bg,
      child: InkWell(
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              if (sync.isSyncing)
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              else
                Icon(icon, size: 18, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: fg),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}
