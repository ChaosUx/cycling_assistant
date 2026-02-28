import 'package:flutter/material.dart';
import 'package:cycling_assistant/features/dashboard/presentation/cluster_dashboard_page.dart';
import 'package:cycling_assistant/features/sensors/presentation/sensors_page.dart';
import 'package:cycling_assistant/features/settings/presentation/settings_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _pages = [
    ClusterDashboardPage(),
    SensorsPage(),
    SettingsPage(),
  ];

  static const _labels = ['Dashboard', 'Sensors', 'Settings'];
  static const _icons = [
    Icons.dashboard,
    Icons.bluetooth_connected,
    Icons.settings,
  ];

  void _openMenu(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.6;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Menu',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < _pages.length; i++) ...[
                    ListTile(
                      leading: Icon(_icons[i]),
                      title: Text(_labels[i]),
                      selected: _currentIndex == i,
                      onTap: () {
                        setState(() => _currentIndex = i);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 12,
            child: Material(
              color: _currentIndex == 0
                  ? Colors.white.withValues(alpha: 0.18)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () => _openMenu(context),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    Icons.settings,
                    size: 24,
                    color: _currentIndex == 0
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
