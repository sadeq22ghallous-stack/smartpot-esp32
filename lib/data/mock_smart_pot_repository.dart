import 'dart:async';
import 'dart:math';

import '../models/sensor_reading.dart';
import '../models/watering_event.dart';
import 'smart_pot_repository.dart';

/// `flutter run --dart-define=DEMO=true` swaps the ESP32 for this simulated
/// pot with a pump, e.g. to try the app in the iOS Simulator (no Bluetooth).
const demoMode = bool.fromEnvironment('DEMO');

/// Simulated pot used until the hardware/backend exists.
///
/// - Builds 7 days of hourly history with a fixed seed.
/// - Emits a live reading every [tickInterval]; soil dries out quickly
///   (about 1% per minute) so the demo visibly changes.
/// - Temperature, light and humidity follow the time of day.
class MockSmartPotRepository implements SmartPotRepository {
  MockSmartPotRepository({
    DateTime Function()? clock,
    Duration? tickInterval = const Duration(seconds: 3),
    this.pumpDuration = const Duration(seconds: 2),
    this.latency = const Duration(milliseconds: 250),
    int seed = 42,
    double? initialSoilMoisture,
  }) : _clock = clock ?? DateTime.now,
       _random = Random(seed) {
    _generateHistory();
    if (initialSoilMoisture != null) {
      _current = _current.copyWith(soilMoisture: initialSoilMoisture);
    }
    if (tickInterval != null) {
      _timer = Timer.periodic(tickInterval, (_) => _tick());
    }
  }

  static const historyLength = Duration(days: 7);

  final DateTime Function() _clock;
  final Random _random;
  final Duration pumpDuration;
  final Duration latency;

  final _readings = StreamController<SensorReading>.broadcast();
  final _wateringLog = StreamController<List<WateringEvent>>.broadcast();

  final List<SensorReading> _history = [];
  final List<WateringEvent> _events = []; // newest first
  late SensorReading _current;
  Timer? _timer;
  Future<WateringEvent>? _pumping;
  bool _disposed = false;

  bool _autoWatering = false;
  double _autoThreshold = 10;

  SensorReading get current => _current;
  List<WateringEvent> get events => List.unmodifiable(_events);

  // ---------------------------------------------------------------------------
  // SmartPotRepository

  @override
  Stream<SensorReading> watchReadings() async* {
    yield _current;
    yield* _readings.stream;
  }

  @override
  Stream<List<WateringEvent>> watchWateringLog() async* {
    yield List.unmodifiable(_events);
    yield* _wateringLog.stream;
  }

  @override
  Future<List<SensorReading>> fetchHistory(Duration range) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final cutoff = _clock().subtract(range);
    return [..._history.where((r) => !r.time.isBefore(cutoff)), _current];
  }

  @override
  Future<SensorReading> refresh() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    _tick();
    return _current;
  }

  @override
  Future<WateringEvent> water({WateringSource source = WateringSource.manual}) {
    return _pumping ??= _runPump(source).whenComplete(() => _pumping = null);
  }

  @override
  void configureAutoWatering({
    required bool enabled,
    required double threshold,
  }) {
    _autoWatering = enabled;
    _autoThreshold = threshold;
    _maybeAutoWater();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _readings.close();
    _wateringLog.close();
  }

  // ---------------------------------------------------------------------------
  // Simulation

  Future<WateringEvent> _runPump(WateringSource source) async {
    final before = _current.soilMoisture;
    if (pumpDuration > Duration.zero) {
      await Future<void>.delayed(pumpDuration);
    }
    final after = min(85.0, before + 30 + _random.nextDouble() * 4);
    final now = _clock();
    final event = WateringEvent(
      time: now,
      source: source,
      moistureBefore: before,
      moistureAfter: after,
    );
    _events.insert(0, event);
    _current = _current.copyWith(
      time: now,
      soilMoisture: after,
      humidity: min(90.0, _current.humidity + 4),
    );
    if (!_disposed) {
      _wateringLog.add(List.unmodifiable(_events));
      _readings.add(_current);
    }
    return event;
  }

  void _tick() {
    if (_disposed) return;
    final now = _clock();
    final previous = _current;
    _current = SensorReading(
      time: now,
      soilMoisture: max(
        0,
        previous.soilMoisture - 0.03 - _random.nextDouble() * 0.03,
      ),
      temperature: _drift(previous.temperature, _temperatureAt(now), 0.15),
      light: max(0, _lightAt(now) * (0.92 + _random.nextDouble() * 0.16)),
      humidity: _drift(previous.humidity, _humidityAt(now), 0.2),
    );

    // Keep the hourly history growing while the app is open.
    if (_history.isEmpty ||
        now.difference(_history.last.time) >= const Duration(hours: 1)) {
      _history.add(_current);
      final cutoff = now.subtract(historyLength);
      _history.removeWhere((r) => r.time.isBefore(cutoff));
    }

    _readings.add(_current);
    _maybeAutoWater();
  }

  void _maybeAutoWater() {
    if (_disposed || !_autoWatering || _pumping != null) return;
    if (_current.soilMoisture < _autoThreshold) {
      unawaited(water(source: WateringSource.auto));
    }
  }

  void _generateHistory() {
    final now = _clock();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
    ).subtract(historyLength);
    var moisture = 30.0;
    for (var t = start; t.isBefore(now); t = t.add(const Duration(hours: 1))) {
      moisture -= 0.2 + _random.nextDouble() * 0.08;
      var humidity = _humidityAt(t) + _noise(2);
      if (moisture < 12) {
        final after = 43 + _random.nextDouble() * 3;
        _events.insert(
          0,
          WateringEvent(
            time: t,
            source: WateringSource.auto,
            moistureBefore: moisture,
            moistureAfter: after,
          ),
        );
        moisture = after;
        humidity += 4;
      }
      _history.add(
        SensorReading(
          time: t,
          soilMoisture: moisture,
          temperature: _temperatureAt(t) + _noise(0.6),
          light: max(0, _lightAt(t) * (0.8 + _random.nextDouble() * 0.35)),
          humidity: humidity,
        ),
      );
    }
    _current = _history.last.copyWith(time: now);
  }

  double _hourOf(DateTime t) => t.hour + t.minute / 60 + t.second / 3600;

  /// 18.5â€“25.5 Â°C, warmest around 15:00.
  double _temperatureAt(DateTime t) =>
      22 + 3.5 * sin((_hourOf(t) - 9) / 24 * 2 * pi);

  /// Indoor window light: dark at night, about 16 000 lx at midday.
  double _lightAt(DateTime t) {
    final h = _hourOf(t);
    if (h < 6.5 || h > 19.5) return 5 + _random.nextDouble() * 20;
    return 16000 * pow(sin(pi * (h - 6.5) / 13), 1.2).toDouble();
  }

  /// 36â€“48 %, most humid in the early morning.
  double _humidityAt(DateTime t) =>
      42 - 6 * sin((_hourOf(t) - 9) / 24 * 2 * pi);

  double _drift(double from, double target, double noise) =>
      from + (target - from) * 0.2 + _noise(noise);

  double _noise(double amplitude) => (_random.nextDouble() * 2 - 1) * amplitude;
}
