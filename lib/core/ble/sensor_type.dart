import 'package:flutter/material.dart';

enum SensorType {
  speed,
  cadence,
  heartRate;

  String get label {
    switch (this) {
      case SensorType.speed:
        return 'Speed';
      case SensorType.cadence:
        return 'Cadence';
      case SensorType.heartRate:
        return 'Heart Rate';
    }
  }

  String get unit {
    switch (this) {
      case SensorType.speed:
        return 'km/h';
      case SensorType.cadence:
        return 'rpm';
      case SensorType.heartRate:
        return 'bpm';
    }
  }

  IconData get icon {
    switch (this) {
      case SensorType.speed:
        return Icons.speed;
      case SensorType.cadence:
        return Icons.rotate_right;
      case SensorType.heartRate:
        return Icons.favorite;
    }
  }
}
