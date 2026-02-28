import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:cycling_assistant/core/ble/sensor_type.dart';

enum SensorConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
}

class SensorDevice {
  final BluetoothDevice device;
  final String name;
  final int rssi;
  final Set<SensorType> sensorTypes;
  final SensorConnectionState connectionState;

  const SensorDevice({
    required this.device,
    required this.name,
    required this.rssi,
    required this.sensorTypes,
    this.connectionState = SensorConnectionState.disconnected,
  });

  String get id => device.remoteId.str;

  SensorDevice copyWith({
    BluetoothDevice? device,
    String? name,
    int? rssi,
    Set<SensorType>? sensorTypes,
    SensorConnectionState? connectionState,
  }) {
    return SensorDevice(
      device: device ?? this.device,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      sensorTypes: sensorTypes ?? this.sensorTypes,
      connectionState: connectionState ?? this.connectionState,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SensorDevice &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
