import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dashboard/dashboard_screen.dart';
import '../inventory/stock_screen.dart';
import '../receiving/asn_list_screen.dart';
import '../settings/more_screen.dart';
import '../sync/sync_controller.dart';
import '../sync/sync_status_bar.dart';
import '../tasks/task_list_screen.dart';

/// Bottom navigation + the sync status banner on every tab.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final attention = context.select<SyncController, int>((s) => s.attention);
    final tabs = <Widget>[
      DashboardScreen(onNavigate: goTo),
      const AsnListScreen(),
      const TaskListScreen(),
      const StockScreen(),
      const MoreScreen(),
    ];
    return Scaffold(
      body: Column(
        children: [
          SafeArea(bottom: false, child: const SyncStatusBar()),
          // The banner already sits below the status bar; the tab app bars
          // must not add that inset a second time.
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: IndexedStack(index: _index, children: tabs),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: goTo,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Pulpit',
          ),
          const NavigationDestination(
            icon: Icon(Icons.move_to_inbox_outlined),
            selectedIcon: Icon(Icons.move_to_inbox),
            label: 'Przyjęcia',
          ),
          const NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Zadania',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Zapasy',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: attention > 0,
              label: Text('$attention'),
              child: const Icon(Icons.more_horiz),
            ),
            label: 'Więcej',
          ),
        ],
      ),
    );
  }
}
