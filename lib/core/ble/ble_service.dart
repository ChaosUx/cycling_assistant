import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:cycling_assistant/core/ble/ble_constants.dart';

class BleService {
  BleService._();
  static final BleService instance = BleService._();

  bool get isScanning => FlutterBluePlus.isScanningNow;

  Stream<bool> get isScanningStream => FlutterBluePlus.isScanning;

  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.onScanResults;

  Future<bool> get isSupported async {
    return await FlutterBluePlus.isSupported;
  }

  Stream<BluetoothAdapterState> get adapterState {
    return FlutterBluePlus.adapterState;
  }

  Future<void> startScan({Duration? timeout}) async {
    await FlutterBluePlus.startScan(
      withServices: BleConstants.scanServiceUuids,
      timeout: timeout ?? BleConstants.scanTimeout,
      androidUsesFineLocation: true,
    );
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  Future<void> connect(BluetoothDevice device) async {
    await device.connect(license: License.free, autoConnect: false);
  }

  Future<void> disconnect(BluetoothDevice device) async {
    await device.disconnect();
  }

  Future<List<BluetoothService>> discoverServices(
    BluetoothDevice device,
  ) async {
    return await device.discoverServices();
  }

  Stream<BluetoothConnectionState> connectionStateStream(
    BluetoothDevice device,
  ) {
    return device.connectionState;
  }

  Future<void> subscribeToCharacteristic(
    BluetoothCharacteristic characteristic,
  ) async {
    await characteristic.setNotifyValue(true);
  }

  Future<void> unsubscribeFromCharacteristic(
    BluetoothCharacteristic characteristic,
  ) async {
    await characteristic.setNotifyValue(false);
  }

  Stream<List<int>> characteristicValueStream(
    BluetoothCharacteristic characteristic,
  ) {
    return characteristic.onValueReceived;
  }
}
