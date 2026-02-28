import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:cycling_assistant/core/ble/ble_constants.dart';
import 'package:cycling_assistant/core/ble/ble_service.dart';
import 'package:cycling_assistant/core/ble/sensor_type.dart';
import 'package:cycling_assistant/core/models/sensor_data.dart';
import 'package:cycling_assistant/core/models/sensor_device.dart';

class SensorRepository {
  SensorRepository({BleService? bleService})
      : _ble = bleService ?? BleService.instance;

  final BleService _ble;

  final _connectedDevices = <String, SensorDevice>{};
  final _subscriptions = <String, List<StreamSubscription>>{};

  final _sensorDataController = StreamController<SensorData>.broadcast();
  Stream<SensorData> get sensorDataStream => _sensorDataController.stream;

  final _connectedDevicesController =
      StreamController<List<SensorDevice>>.broadcast();
  Stream<List<SensorDevice>> get connectedDevicesStream =>
      _connectedDevicesController.stream;

  final _disconnectedBySignalLostController =
      StreamController<String>.broadcast();
  Stream<String> get onDisconnectedBySignalLost =>
      _disconnectedBySignalLostController.stream;

  // CSC previous values for delta calculation
  int? _prevWheelRevs;
  int? _prevWheelEventTime;
  int? _prevCrankRevs;
  int? _prevCrankEventTime;

  List<SensorDevice> get connectedDevices => _connectedDevices.values.toList();

  Stream<bool> get isScanningStream => _ble.isScanningStream;

  Stream<List<SensorDevice>> scanForSensors() {
    _ble.startScan();
    return _ble.scanResults.map((results) {
      return results.map((r) {
        final types = _identifySensorTypes(r);
        return SensorDevice(
          device: r.device,
          name: r.device.platformName.isNotEmpty
              ? r.device.platformName
              : 'Unknown Sensor',
          rssi: r.rssi,
          sensorTypes: types,
        );
      }).toList();
    });
  }

  Future<void> stopScan() => _ble.stopScan();

  Future<void> connectSensor(SensorDevice sensor) async {
    final updated = sensor.copyWith(
      connectionState: SensorConnectionState.connecting,
    );
    _connectedDevices[sensor.id] = updated;
    _notifyConnectedDevices();

    try {
      await _ble.connect(sensor.device);
      final services = await _ble.discoverServices(sensor.device);
      final subs = <StreamSubscription>[];

      for (final service in services) {
        if (service.uuid == BleConstants.cscServiceUuid) {
          final char = service.characteristics.firstWhere(
            (c) => c.uuid == BleConstants.cscMeasurementUuid,
            orElse: () => throw StateError('CSC characteristic not found'),
          );
          await _ble.subscribeToCharacteristic(char);
          subs.add(
            _ble.characteristicValueStream(char).listen(_parseCscData),
          );
        }

        if (service.uuid == BleConstants.heartRateServiceUuid) {
          final char = service.characteristics.firstWhere(
            (c) => c.uuid == BleConstants.heartRateMeasurementUuid,
            orElse: () => throw StateError('HR characteristic not found'),
          );
          await _ble.subscribeToCharacteristic(char);
          subs.add(
            _ble.characteristicValueStream(char).listen(_parseHeartRateData),
          );
        }
      }

      // Listen for disconnection
      subs.add(
        _ble.connectionStateStream(sensor.device).listen((state) {
          if (state == BluetoothConnectionState.disconnected) {
            _handleDisconnection(sensor.id);
          }
        }),
      );

      _subscriptions[sensor.id] = subs;

      _connectedDevices[sensor.id] = sensor.copyWith(
        connectionState: SensorConnectionState.connected,
      );
      _notifyConnectedDevices();
    } catch (e) {
      _connectedDevices.remove(sensor.id);
      _notifyConnectedDevices();
      rethrow;
    }
  }

  Future<void> disconnectSensor(String deviceId) async {
    final sensor = _connectedDevices[deviceId];
    if (sensor == null) return;

    _connectedDevices[deviceId] = sensor.copyWith(
      connectionState: SensorConnectionState.disconnecting,
    );
    _notifyConnectedDevices();

    await _cancelSubscriptions(deviceId);
    await _ble.disconnect(sensor.device);

    _connectedDevices.remove(deviceId);
    _notifyConnectedDevices();
  }

  /// Finds a sensor by device ID via a short scan. Returns null if not found or timeout.
  Future<SensorDevice?> findDeviceById(String deviceId) async {
    await _ble.stopScan();
    final completer = Completer<SensorDevice?>();
    StreamSubscription<List<ScanResult>>? sub;
    final timeout = Timer(const Duration(seconds: 14), () {
      if (!completer.isCompleted) {
        sub?.cancel();
        _ble.stopScan();
        completer.complete(null);
      }
    });

    sub = _ble.scanResults.listen((results) async {
      for (final r in results) {
        if (r.device.remoteId.str == deviceId) {
          timeout.cancel();
          sub?.cancel();
          await _ble.stopScan();
          if (!completer.isCompleted) {
            completer.complete(SensorDevice(
              device: r.device,
              name: r.device.platformName.isNotEmpty
                  ? r.device.platformName
                  : 'Unknown Sensor',
              rssi: r.rssi,
              sensorTypes: _identifySensorTypes(r),
            ));
          }
          return;
        }
      }
    });

    await _ble.startScan(timeout: const Duration(seconds: 12));

    try {
      return await completer.future;
    } finally {
      timeout.cancel();
      await sub.cancel();
      await _ble.stopScan();
    }
  }

  /// Tries to find and reconnect to a device (e.g. after signal lost or on startup).
  Future<void> tryReconnectDevice(String deviceId) async {
    final device = await findDeviceById(deviceId);
    if (device != null) {
      try {
        await connectSensor(device);
      } catch (_) {
        // Ignore; caller may retry later
      }
    }
  }

  void _handleDisconnection(String deviceId) {
    _cancelSubscriptions(deviceId);
    _connectedDevices.remove(deviceId);
    _notifyConnectedDevices();
    _disconnectedBySignalLostController.add(deviceId);
  }

  Future<void> _cancelSubscriptions(String deviceId) async {
    final subs = _subscriptions.remove(deviceId);
    if (subs != null) {
      for (final sub in subs) {
        await sub.cancel();
      }
    }
  }

  void _parseCscData(List<int> value) {
    if (value.isEmpty) return;
    final data = ByteData.sublistView(Uint8List.fromList(value));
    final flags = data.getUint8(0);
    int offset = 1;

    double? speedKmh;
    int? cadenceRpm;

    if (flags & BleConstants.cscWheelRevFlag != 0) {
      final wheelRevs = data.getUint32(offset, Endian.little);
      offset += 4;
      final wheelEventTime = data.getUint16(offset, Endian.little);
      offset += 2;

      if (_prevWheelRevs != null && _prevWheelEventTime != null) {
        final revDelta = wheelRevs - _prevWheelRevs!;
        var timeDelta = wheelEventTime - _prevWheelEventTime!;
        if (timeDelta < 0) timeDelta += 65536; // 16-bit overflow
        if (timeDelta > 0 && revDelta >= 0) {
          final timeSeconds = timeDelta / 1024.0;
          final distanceM =
              revDelta * BleConstants.defaultWheelCircumferenceM;
          final speedMs = distanceM / timeSeconds;
          speedKmh = speedMs * 3.6;
        }
      }
      _prevWheelRevs = wheelRevs;
      _prevWheelEventTime = wheelEventTime;
    }

    if (flags & BleConstants.cscCrankRevFlag != 0) {
      final crankRevs = data.getUint16(offset, Endian.little);
      offset += 2;
      final crankEventTime = data.getUint16(offset, Endian.little);

      if (_prevCrankRevs != null && _prevCrankEventTime != null) {
        final revDelta = crankRevs - _prevCrankRevs!;
        var timeDelta = crankEventTime - _prevCrankEventTime!;
        if (timeDelta < 0) timeDelta += 65536;
        if (timeDelta > 0 && revDelta >= 0) {
          final timeSeconds = timeDelta / 1024.0;
          cadenceRpm = (revDelta / timeSeconds * 60).round();
        }
      }
      _prevCrankRevs = crankRevs;
      _prevCrankEventTime = crankEventTime;
    }

    if (speedKmh != null || cadenceRpm != null) {
      _sensorDataController.add(SensorData(
        speedKmh: speedKmh,
        cadenceRpm: cadenceRpm,
        timestamp: DateTime.now(),
      ));
    }
  }

  void _parseHeartRateData(List<int> value) {
    if (value.isEmpty) return;
    final flags = value[0];
    final is16Bit = (flags & 0x01) != 0;
    final hr = is16Bit
        ? ByteData.sublistView(Uint8List.fromList(value)).getUint16(1, Endian.little)
        : value[1];

    _sensorDataController.add(SensorData(
      heartRateBpm: hr,
      timestamp: DateTime.now(),
    ));
  }

  Set<SensorType> _identifySensorTypes(ScanResult result) {
    final types = <SensorType>{};
    final serviceUuids = result.advertisementData.serviceUuids;

    for (final uuid in serviceUuids) {
      if (uuid == BleConstants.cscServiceUuid) {
        types.add(SensorType.speed);
        types.add(SensorType.cadence);
      }
      if (uuid == BleConstants.heartRateServiceUuid) {
        types.add(SensorType.heartRate);
      }
    }

    if (types.isEmpty) {
      types.add(SensorType.speed);
    }

    return types;
  }

  void _notifyConnectedDevices() {
    _connectedDevicesController.add(_connectedDevices.values.toList());
  }

  Future<void> dispose() async {
    for (final deviceId in _connectedDevices.keys.toList()) {
      await disconnectSensor(deviceId);
    }
    await _sensorDataController.close();
    await _connectedDevicesController.close();
    await _disconnectedBySignalLostController.close();
  }
}
