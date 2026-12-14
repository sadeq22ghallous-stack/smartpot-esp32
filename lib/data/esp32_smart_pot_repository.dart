import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sensor_reading.dart';
import '../models/watering_event.dart';
import 'esp32_packet.dart';
import 'smart_pot_repository.dart';

enum PotStatus {
  disconnected,
  connected,
  stale,
  invalidPacket,
  invalidValues,
  scanning,
  connecting,
  connectionLost,
  dataError,
  connectionFailed,
  waiting,
  connectFirst,
  noReading,
  noPump,
}

class PotException implements Exception {
  const PotException(this.status);
  final PotStatus status;
}

class PotConnection {
  const PotConnection(
    this.status, {
    this.busy = false,
    this.live = false,
    this.sequence,
    this.soilRaw,
  });
  final PotStatus status;
  final bool busy, live;
  final int? sequence, soilRaw;
}

/// Receives real measurements from the ESP32 BLE peripheral.
class Esp32SmartPotRepository implements SmartPotRepository {
  /// With [prefs], readings sampled every [archiveInterval] are kept on the
  /// phone for [archiveLength], so the 7-day chart survives app restarts.
  Esp32SmartPotRepository({this.prefs}) {
    _loadArchive();
  }

  static const archiveKey = 'history.archive.v1';
  static const archiveInterval = Duration(minutes: 5);
  static const archiveLength = Duration(days: 7);

  final SharedPreferences? prefs;

  /// Down-sampled readings from earlier sessions and this one, oldest first.
  final _archive = <SensorReading>[];

  final _readings = StreamController<SensorReading>.broadcast();
  final _states = StreamController<PotConnection>.broadcast();
  final _history = <SensorReading>[];
  PotConnection state = const PotConnection(PotStatus.disconnected);
  SensorReading? _current;
  BluetoothDevice? _device;
  BluetoothCharacteristic? _characteristic;
  StreamSubscription<List<int>>? _notifications;
  StreamSubscription<BluetoothConnectionState>? _connection;
  Timer? _watchdog;
  bool _disposed = false;
  int _epoch = 0;
  int? _lastSequence, _lastUptime;

  Stream<PotConnection> watchConnection() async* {
    yield state;
    yield* _states.stream;
  }

  void _status(PotConnection next) {
    if (_disposed) return;
    state = next;
    _states.add(next);
  }

  void _accept(List<int> bytes) {
    if (_disposed) return;
    try {
      final packet = Esp32Packet.decode(bytes);
      if (packet.simulated) {
        throw const FormatException('invalidPacket');
      }
      // READ and NOTIFY may deliver the same sample. A repeated READ must not
      // make a stalled peripheral look fresh or duplicate its history.
      if (packet.sequence == _lastSequence && packet.uptimeMs == _lastUptime) {
        return;
      }
      _lastSequence = packet.sequence;
      _lastUptime = packet.uptimeMs;
      _current = packet.reading;
      _history.add(packet.reading);
      // Bounded in-memory session history: maximum 24 h at a 2 s cadence.
      if (_history.length > 43200) _history.removeAt(0);
      _archiveReading(packet.reading);
      _readings.add(packet.reading);
      _status(
        PotConnection(
          PotStatus.connected,
          live: true,
          sequence: packet.sequence,
          soilRaw: packet.soilRaw,
        ),
      );
      _watchdog?.cancel();
      _watchdog = Timer(const Duration(seconds: 8), () {
        _status(const PotConnection(PotStatus.stale));
      });
    } on FormatException catch (e) {
      _status(
        PotConnection(
          e.message == 'invalidValues'
              ? PotStatus.invalidValues
              : PotStatus.invalidPacket,
        ),
      );
    }
  }

  Future<void> connect() async {
    if (state.busy || _disposed) return;
    await disconnect();
    final epoch = _epoch;
    _history.clear();
    _current = null;
    _lastSequence = _lastUptime = null;
    _readings.add(
      SensorReading(
        time: DateTime.now(),
        soilMoisture: double.nan,
        temperature: double.nan,
        light: double.nan,
        humidity: double.nan,
      ),
    );
    _status(const PotConnection(PotStatus.scanning, busy: true));
    StreamSubscription<List<ScanResult>>? scan;
    try {
      final found = Completer<BluetoothDevice?>();
      Object? scanError;
      scan = FlutterBluePlus.onScanResults.listen(
        (results) {
          for (final r in results) {
            if (!found.isCompleted) found.complete(r.device);
          }
        },
        onError: (Object e) {
          scanError = e;
          if (!found.isCompleted) found.complete(null);
        },
      );
      // On web this opens the browser's device chooser from the button gesture.
      await FlutterBluePlus.startScan(
        withServices: [Guid(Esp32Packet.serviceUuid)],
        webOptionalServices: [Guid(Esp32Packet.serviceUuid)],
        timeout: const Duration(seconds: 12),
      );
      final device = await found.future.timeout(const Duration(seconds: 15));
      if (device == null) throw StateError('Bluetooth scan failed: $scanError');
      await FlutterBluePlus.stopScan();
      if (_disposed || epoch != _epoch) return;
      _device = device;
      _status(const PotConnection(PotStatus.connecting, busy: true));
      await device.connect(
        license: License.nonprofit,
        timeout: const Duration(seconds: 15),
        mtu: kIsWeb ? null : 23,
      );
      if (_disposed || epoch != _epoch) {
        await device.disconnect();
        return;
      }
      final services = await device.discoverServices();
      final service = services.firstWhere(
        (s) => s.uuid == Guid(Esp32Packet.serviceUuid),
      );
      final characteristic = service.characteristics.firstWhere(
        (c) => c.uuid == Guid(Esp32Packet.readingUuid),
      );
      if (_disposed || epoch != _epoch) return;
      _characteristic = characteristic;
      _connection = device.connectionState.listen((s) {
        if (s == BluetoothConnectionState.disconnected) {
          _watchdog?.cancel();
          _characteristic = null;
          _status(const PotConnection(PotStatus.connectionLost));
        }
      });
      _notifications = characteristic.onValueReceived.listen(
        _accept,
        onError: (Object e) => _status(PotConnection(PotStatus.dataError)),
      );
      await characteristic.setNotifyValue(true);
      _accept(await characteristic.read());
    } catch (e) {
      if (epoch == _epoch && !_disposed) {
        await _releaseBle();
        _status(PotConnection(PotStatus.connectionFailed));
      }
    } finally {
      await scan?.cancel();
      try {
        await FlutterBluePlus.stopScan();
      } catch (_) {}
    }
  }

  Future<void> _releaseBle() async {
    final notifications = _notifications;
    final connection = _connection;
    final device = _device;
    _notifications = null;
    _connection = null;
    _characteristic = null;
    _device = null;
    await notifications?.cancel();
    await connection?.cancel();
    try {
      await device?.disconnect();
    } catch (_) {}
  }

  Future<void> disconnect() async {
    _epoch++;
    _watchdog?.cancel();
    await _releaseBle();
    _status(const PotConnection(PotStatus.waiting));
  }

  @override
  Stream<SensorReading> watchReadings() async* {
    if (_current != null) yield _current!;
    yield* _readings.stream;
  }

  @visibleForTesting
  void receivePacketForTest(List<int> bytes) => _accept(bytes);

  @override
  Stream<List<WateringEvent>> watchWateringLog() => Stream.value(const []);

  /// Saved readings before this session, then this session's full-rate
  /// readings.
  @override
  Future<List<SensorReading>> fetchHistory(Duration range) async {
    final cutoff = DateTime.now().subtract(range);
    final sessionStart = _history.isEmpty ? null : _history.first.time;
    return [
      for (final r in _archive)
        if (!r.time.isBefore(cutoff) &&
            (sessionStart == null || r.time.isBefore(sessionStart)))
          r,
      for (final r in _history)
        if (!r.time.isBefore(cutoff)) r,
    ];
  }

  void _loadArchive() {
    final raw = prefs?.getString(archiveKey);
    if (raw == null) return;
    try {
      final cutoff = DateTime.now().subtract(archiveLength);
      for (final row in jsonDecode(raw) as List<dynamic>) {
        final v = row as List<dynamic>;
        // A missing sensor value is stored as null (JSON has no NaN).
        double d(int i) => (v[i] as num?)?.toDouble() ?? double.nan;
        final r = SensorReading(
          time: DateTime.fromMillisecondsSinceEpoch((v[0] as num).toInt()),
          soilMoisture: d(1),
          temperature: d(2),
          light: d(3),
          humidity: d(4),
        );
        if (!r.time.isBefore(cutoff)) _archive.add(r);
      }
    } catch (_) {
      _archive.clear(); // Corrupt or old format: start over.
    }
  }

  void _archiveReading(SensorReading r) {
    if (_archive.isNotEmpty &&
        r.time.difference(_archive.last.time) < archiveInterval) {
      return;
    }
    _archive.add(r);
    final cutoff = r.time.subtract(archiveLength);
    _archive.removeWhere((a) => a.time.isBefore(cutoff));
    final prefs = this.prefs;
    if (prefs == null) return;
    unawaited(
      prefs.setString(
        archiveKey,
        jsonEncode([
          for (final a in _archive)
            [
              a.time.millisecondsSinceEpoch,
              for (final m in Metric.values)
                a.valueOf(m).isFinite ? a.valueOf(m) : null,
            ],
        ]),
      ),
    );
  }

  @override
  Future<SensorReading> refresh() async {
    final c = _characteristic;
    if (c == null) throw const PotException(PotStatus.connectFirst);
    _accept(await c.read());
    if (_current == null) throw const PotException(PotStatus.noReading);
    return _current!;
  }

  @override
  Future<WateringEvent> water({
    WateringSource source = WateringSource.manual,
  }) => Future.error(const PotException(PotStatus.noPump));
  @override
  void configureAutoWatering({
    required bool enabled,
    required double threshold,
  }) {}
  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    _watchdog?.cancel();
    unawaited(_releaseBle());
    _readings.close();
    _states.close();
  }
}
