import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/auth/login_screen.dart';
import '../features/home/home_shell.dart';
import '../features/sync/sync_controller.dart';
import 'app_services.dart';
import 'auth_service.dart';
import 'directory_controller.dart';

class WmsApp extends StatefulWidget {
  const WmsApp({super.key, required this.services});

  final AppServices services;

  @override
  State<WmsApp> createState() => _WmsAppState();
}

class _WmsAppState extends State<WmsApp> {
  late final AppLifecycleListener _lifecycle;
  late final DirectoryController _directory;
  late final SyncController _sync;

  @override
  void initState() {
    super.initState();
    _directory = DirectoryController(widget.services.queries);
    _sync = SyncController(widget.services);
    // Coming back from the background is one of the sync moments: the phone
    // may have been offline (or the server changed) for a long time.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (widget.services.auth.isLoggedIn) {
          widget.services.scheduler.requestSync(ignoreBackoff: true);
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _directory.dispose();
    _sync.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF1B6B5A);
    return MultiProvider(
      providers: [
        Provider<AppServices>.value(value: widget.services),
        ChangeNotifierProvider.value(value: widget.services.auth),
        ChangeNotifierProvider<DirectoryController>.value(value: _directory),
        ChangeNotifierProvider<SyncController>.value(value: _sync),
      ],
      child: MaterialApp(
        title: 'WMS Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: seed),
          useMaterial3: true,
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

/// Login screen until there is a session; then the app.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    return auth.isLoggedIn && !auth.needsLogin
        ? const HomeShell()
        : const LoginScreen();
  }
}
