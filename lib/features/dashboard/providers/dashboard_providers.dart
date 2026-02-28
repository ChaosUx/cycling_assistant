import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/core/models/sensor_data.dart';
import 'package:cycling_assistant/features/sensors/providers/sensor_providers.dart';

final sensorDataProvider =
    StateNotifierProvider<SensorDataNotifier, SensorData>((ref) {
  final repo = ref.watch(sensorRepositoryProvider);
  return SensorDataNotifier(repo.sensorDataStream);
});

class SensorDataNotifier extends StateNotifier<SensorData> {
  SensorDataNotifier(Stream<SensorData> stream) : super(SensorData.empty()) {
    _sub = stream.listen(_onData);
  }

  StreamSubscription<SensorData>? _sub;

  void _onData(SensorData incoming) {
    state = SensorData(
      speedKmh: incoming.speedKmh ?? state.speedKmh,
      cadenceRpm: incoming.cadenceRpm ?? state.cadenceRpm,
      heartRateBpm: incoming.heartRateBpm ?? state.heartRateBpm,
      timestamp: incoming.timestamp,
    );
  }

  void reset() {
    state = SensorData.empty();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

class HrReading {
  final int bpm;
  final DateTime time;
  const HrReading(this.bpm, this.time);
}

const int hrHistoryMaxLength = 60;

final heartRateHistoryProvider =
    StateNotifierProvider<HeartRateHistoryNotifier, List<HrReading>>((ref) {
  final repo = ref.watch(sensorRepositoryProvider);
  return HeartRateHistoryNotifier(repo.sensorDataStream);
});

class HeartRateHistoryNotifier extends StateNotifier<List<HrReading>> {
  HeartRateHistoryNotifier(Stream<SensorData> stream) : super([]) {
    _sub = stream.listen(_onData);
  }

  StreamSubscription<SensorData>? _sub;
  final _buffer = Queue<HrReading>();

  void _onData(SensorData incoming) {
    if (incoming.heartRateBpm == null) return;
    final reading = HrReading(incoming.heartRateBpm!, incoming.timestamp);
    _buffer.addLast(reading);
    while (_buffer.length > hrHistoryMaxLength) {
      _buffer.removeFirst();
    }
    state = _buffer.toList();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
