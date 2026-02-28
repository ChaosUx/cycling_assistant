import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:cycling_assistant/core/database/database_service.dart';

enum ScreenOrientationMode {
  auto,
  portrait,
  landscape;

  static ScreenOrientationMode fromString(String? value) {
    switch (value) {
      case 'portrait':
        return ScreenOrientationMode.portrait;
      case 'landscape':
        return ScreenOrientationMode.landscape;
      default:
        return ScreenOrientationMode.auto;
    }
  }

  String get value {
    switch (this) {
      case ScreenOrientationMode.auto:
        return 'auto';
      case ScreenOrientationMode.portrait:
        return 'portrait';
      case ScreenOrientationMode.landscape:
        return 'landscape';
    }
  }

  List<DeviceOrientation> get orientations {
    switch (this) {
      case ScreenOrientationMode.auto:
        return [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ];
      case ScreenOrientationMode.portrait:
        return [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ];
      case ScreenOrientationMode.landscape:
        return [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ];
    }
  }

  String get label {
    switch (this) {
      case ScreenOrientationMode.auto:
        return 'Auto';
      case ScreenOrientationMode.portrait:
        return 'Portrait';
      case ScreenOrientationMode.landscape:
        return 'Landscape';
    }
  }
}

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService.instance;
});

final keepScreenOnProvider =
    StateNotifierProvider<KeepScreenOnNotifier, bool>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return KeepScreenOnNotifier(db);
});

class KeepScreenOnNotifier extends StateNotifier<bool> {
  KeepScreenOnNotifier(this._db) : super(false) {
    _loadFromDb();
  }

  final DatabaseService _db;

  Future<void> _loadFromDb() async {
    final value = await _db.getSetting('keep_screen_on');
    if (value != null) {
      state = value == 'true';
      await _applyWakelock();
    }
  }

  Future<void> toggle() async {
    state = !state;
    await _persist();
    await _applyWakelock();
  }

  Future<void> _persist() async {
    await _db.setSetting('keep_screen_on', state.toString());
  }

  Future<void> _applyWakelock() async {
    if (state) {
      await WakelockPlus.enable();
    } else {
      await WakelockPlus.disable();
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }
}

final runInBackgroundProvider =
    StateNotifierProvider<RunInBackgroundNotifier, bool>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return RunInBackgroundNotifier(db);
});

class RunInBackgroundNotifier extends StateNotifier<bool> {
  RunInBackgroundNotifier(this._db) : super(true) {
    _loadFromDb();
  }

  final DatabaseService _db;

  Future<void> _loadFromDb() async {
    final value = await _db.getSetting('run_in_background');
    if (value != null) {
      state = value == 'true';
    }
  }

  Future<void> toggle() async {
    state = !state;
    await _db.setSetting('run_in_background', state.toString());
  }
}

final screenOrientationProvider =
    StateNotifierProvider<ScreenOrientationNotifier, ScreenOrientationMode>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return ScreenOrientationNotifier(db);
});

class ScreenOrientationNotifier extends StateNotifier<ScreenOrientationMode> {
  ScreenOrientationNotifier(this._db) : super(ScreenOrientationMode.auto) {
    _loadFromDb();
  }

  final DatabaseService _db;

  Future<void> _loadFromDb() async {
    final value = await _db.getSetting('screen_orientation');
    state = ScreenOrientationMode.fromString(value);
    _apply();
  }

  Future<void> set(ScreenOrientationMode mode) async {
    state = mode;
    await _db.setSetting('screen_orientation', mode.value);
    _apply();
  }

  void _apply() {
    SystemChrome.setPreferredOrientations(state.orientations);
  }
}
