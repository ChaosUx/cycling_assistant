import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/core/auto_connect/auto_connect_binder.dart';
import 'package:cycling_assistant/core/background/foreground_service_binder.dart';
import 'package:cycling_assistant/core/theme/app_theme.dart';
import 'package:cycling_assistant/features/settings/providers/settings_providers.dart';
import 'package:cycling_assistant/shell/app_shell.dart';

class CyclingAssistantApp extends ConsumerWidget {
  const CyclingAssistantApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(screenOrientationProvider);
    return ForegroundServiceBinder(
      child: AutoConnectBinder(
        child: MaterialApp(
          title: 'Cycling Assistant',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: const AppShell(),
        ),
      ),
    );
  }
}
