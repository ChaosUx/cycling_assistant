import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleConstants {
  BleConstants._();

  static final Guid cscServiceUuid = Guid('00001816-0000-1000-8000-00805f9b34fb');
  static final Guid cscMeasurementUuid = Guid('00002a5b-0000-1000-8000-00805f9b34fb');

  static final Guid heartRateServiceUuid = Guid('0000180d-0000-1000-8000-00805f9b34fb');
  static final Guid heartRateMeasurementUuid = Guid('00002a37-0000-1000-8000-00805f9b34fb');

  static final List<Guid> scanServiceUuids = [
    cscServiceUuid,
    heartRateServiceUuid,
  ];

  static const int cscWheelRevFlag = 0x01;
  static const int cscCrankRevFlag = 0x02;

  /// Default wheel circumference in meters (700x25c tire).
  static const double defaultWheelCircumferenceM = 2.105;

  static const Duration scanTimeout = Duration(seconds: 10);
}
