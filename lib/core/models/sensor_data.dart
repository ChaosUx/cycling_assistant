class SensorData {
  final double? speedKmh;
  final int? cadenceRpm;
  final int? heartRateBpm;
  final DateTime timestamp;

  const SensorData({
    this.speedKmh,
    this.cadenceRpm,
    this.heartRateBpm,
    required this.timestamp,
  });

  SensorData copyWith({
    double? speedKmh,
    int? cadenceRpm,
    int? heartRateBpm,
    DateTime? timestamp,
  }) {
    return SensorData(
      speedKmh: speedKmh ?? this.speedKmh,
      cadenceRpm: cadenceRpm ?? this.cadenceRpm,
      heartRateBpm: heartRateBpm ?? this.heartRateBpm,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  static SensorData empty() => SensorData(timestamp: DateTime.now());
}
