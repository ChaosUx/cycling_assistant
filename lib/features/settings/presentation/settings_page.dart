import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/features/dashboard/presentation/dashboard_page.dart';
import 'package:cycling_assistant/features/settings/providers/settings_providers.dart';

void _showOrientationPicker(BuildContext context, WidgetRef ref) {
  final notifier = ref.read(screenOrientationProvider.notifier);
  final current = ref.read(screenOrientationProvider);

  showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Screen orientation',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final mode in ScreenOrientationMode.values)
            ListTile(
              title: Text(mode.label),
              trailing: mode == current ? const Icon(Icons.check) : null,
              onTap: () {
                notifier.set(mode);
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    ),
  );
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final keepScreenOn = ref.watch(keepScreenOnProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Display',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.brightness_high),
            title: const Text('Keep screen on'),
            subtitle: const Text('Prevent the screen from turning off while riding'),
            value: keepScreenOn,
            onChanged: (_) {
              ref.read(keepScreenOnProvider.notifier).toggle();
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active),
            title: const Text('Run in background'),
            subtitle: const Text(
              'Keep sensor connections when app is in background. Uses a notification; minimal battery impact.',
            ),
            value: ref.watch(runInBackgroundProvider),
            onChanged: (_) {
              ref.read(runInBackgroundProvider.notifier).toggle();
            },
          ),
          ListTile(
            leading: const Icon(Icons.screen_rotation),
            title: const Text('Screen orientation'),
            subtitle: Text(ref.watch(screenOrientationProvider).label),
            onTap: () => _showOrientationPicker(context, ref),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'About',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Cycling Assistant'),
            subtitle: const Text('Version 1.0.0'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Debug',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: const Text('Debug Dashboard'),
            subtitle: const Text('Card-based dashboard for testing'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DashboardPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
