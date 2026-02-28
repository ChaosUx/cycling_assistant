import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/core/ble/ble_service.dart';
import 'package:cycling_assistant/core/database/database_service.dart';
import 'package:cycling_assistant/core/models/sensor_device.dart';
import 'package:cycling_assistant/features/sensors/data/sensor_repository.dart';

final sensorRepositoryProvider = Provider<SensorRepository>((ref) {
  final repo = SensorRepository();
  ref.onDispose(() => repo.dispose());
  return repo;
});

/// Persisted list of device IDs to auto-reconnect (on startup and after signal lost).
final savedSensorIdsProvider =
    AsyncNotifierProvider<SavedSensorIdsNotifier, List<String>>(
  SavedSensorIdsNotifier.new,
);

class SavedSensorIdsNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    return DatabaseService.instance.getSavedSensorIds();
  }

  Future<void> add(String deviceId) async {
    final current = state.valueOrNull ?? [];
    if (current.contains(deviceId)) return;
    final next = [...current, deviceId];
    await DatabaseService.instance.setSavedSensorIds(next);
    state = AsyncValue.data(next);
  }

  Future<void> remove(String deviceId) async {
    final current = state.valueOrNull ?? [];
    final next = current.where((id) => id != deviceId).toList();
    await DatabaseService.instance.setSavedSensorIds(next);
    state = AsyncValue.data(next);
  }
}

final bluetoothAdapterStateProvider =
    StreamProvider<BluetoothAdapterState>((ref) {
  return BleService.instance.adapterState;
});

final isScanningProvider = StreamProvider<bool>((ref) {
  final repo = ref.watch(sensorRepositoryProvider);
  return repo.isScanningStream;
});

final scanResultsProvider =
    StateNotifierProvider<ScanResultsNotifier, List<SensorDevice>>((ref) {
  final repo = ref.watch(sensorRepositoryProvider);
  return ScanResultsNotifier(repo);
});

class ScanResultsNotifier extends StateNotifier<List<SensorDevice>> {
  ScanResultsNotifier(this._repo) : super([]);

  final SensorRepository _repo;
  StreamSubscription<List<SensorDevice>>? _scanSub;

  Future<void> startScan() async {
    state = [];
    _scanSub?.cancel();
    _scanSub = _repo.scanForSensors().listen((devices) {
      state = devices;
    });
  }

  Future<void> stopScan() async {
    await _repo.stopScan();
    _scanSub?.cancel();
    _scanSub = null;
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    super.dispose();
  }
}

final connectedDevicesProvider =
    StateNotifierProvider<ConnectedDevicesNotifier, List<SensorDevice>>((ref) {
  final repo = ref.watch(sensorRepositoryProvider);
  final savedIds = ref.read(savedSensorIdsProvider.notifier);
  return ConnectedDevicesNotifier(repo, savedIds);
});

class ConnectedDevicesNotifier extends StateNotifier<List<SensorDevice>> {
  ConnectedDevicesNotifier(this._repo, this._savedIds) : super([]) {
    _sub = _repo.connectedDevicesStream.listen((devices) {
      state = devices;
    });
  }

  final SensorRepository _repo;
  final SavedSensorIdsNotifier _savedIds;
  StreamSubscription<List<SensorDevice>>? _sub;

  Future<void> connect(SensorDevice device) async {
    await _repo.connectSensor(device);
    await _savedIds.add(device.id);
  }

  Future<void> disconnect(String deviceId) async {
    await _savedIds.remove(deviceId);
    await _repo.disconnectSensor(deviceId);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
