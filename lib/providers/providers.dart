import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/alert_text.dart';
import '../core/formatters.dart';
import '../core/plant_profile.dart';
import '../data/esp32_smart_pot_repository.dart';
import '../data/mock_smart_pot_repository.dart';
import '../data/smart_pot_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/app_alert.dart';
import '../models/sensor_reading.dart';
import '../models/watering_event.dart';
import '../services/notification_service.dart';
import 'settings.dart';

export 'settings.dart';

// -----------------------------------------------------------------------------
// Data

/// Real ESP32 BLE readings; tests may override this provider.
final repositoryProvider = Provider<SmartPotRepository>((ref) {
  final SmartPotRepository repo = demoMode
      ? MockSmartPotRepository()
      : Esp32SmartPotRepository(prefs: ref.watch(sharedPreferencesProvider));
  ref.onDispose(repo.dispose);
  ref.listen<AppSettings>(
    settingsProvider,
    (_, s) => repo.configureAutoWatering(
      enabled: s.autoWatering,
      threshold: s.autoWaterThreshold,
    ),
    fireImmediately: true,
  );
  return repo;
});

final connectionProvider = StreamProvider<PotConnection>((ref) {
  final repo = ref.watch(repositoryProvider);
  return repo is Esp32SmartPotRepository
      ? repo.watchConnection()
      : Stream.value(const PotConnection(PotStatus.connected, live: true));
});

final supportsWateringProvider = Provider<bool>(
  (ref) => ref.watch(repositoryProvider) is! Esp32SmartPotRepository,
);

final readingProvider = StreamProvider<SensorReading>(
  (ref) => ref.watch(repositoryProvider).watchReadings(),
);

final wateringLogProvider = StreamProvider<List<WateringEvent>>(
  (ref) => ref.watch(repositoryProvider).watchWateringLog(),
);

enum HistoryRange {
  day(Duration(hours: 24)),
  week(Duration(days: 7));

  const HistoryRange(this.duration);
  final Duration duration;
}

/// Re-fetched whenever the plant is watered.
final historyProvider =
    FutureProvider.family<List<SensorReading>, HistoryRange>((ref, range) {
      ref.watch(wateringLogProvider);
      ref.watch(readingProvider);
      return ref.watch(repositoryProvider).fetchHistory(range.duration);
    });

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

// -----------------------------------------------------------------------------
// UI state

class ShellTabNotifier extends Notifier<int> {
  static const home = 0, history = 1, care = 2, settings = 3;

  @override
  int build() => home;

  void select(int index) => state = index;
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, int>(
  ShellTabNotifier.new,
);

class HistorySelection {
  const HistorySelection({
    this.range = HistoryRange.day,
    this.metric = Metric.soilMoisture,
  });

  final HistoryRange range;
  final Metric metric;
}

class HistorySelectionNotifier extends Notifier<HistorySelection> {
  @override
  HistorySelection build() => const HistorySelection();

  void setRange(HistoryRange range) =>
      state = HistorySelection(range: range, metric: state.metric);

  void setMetric(Metric metric) =>
      state = HistorySelection(range: state.range, metric: metric);
}

final historySelectionProvider =
    NotifierProvider<HistorySelectionNotifier, HistorySelection>(
      HistorySelectionNotifier.new,
    );

/// True while a manual watering started from the app is running.
class WateringController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<WateringEvent?> water() async {
    if (state) return null;
    state = true;
    try {
      return await ref.read(repositoryProvider).water();
    } finally {
      state = false;
    }
  }
}

final wateringControllerProvider = NotifierProvider<WateringController, bool>(
  WateringController.new,
);

// -----------------------------------------------------------------------------
// Alerts

/// In-app notification centre. Turns sensor readings that leave the safe
/// range, and waterings, into [AppAlert]s; critical ones also become system
/// notifications when enabled in settings.
class AlertsNotifier extends Notifier<List<AppAlert>> {
  Set<AlertType> _active = {};
  int? _knownWaterings;
  int _seq = 0;

  /// Live readings wait until the history scan has set [_active]; otherwise
  /// a condition that is already ongoing would be reported twice.
  bool _seeded = false;
  SensorReading? _pending;

  @override
  List<AppAlert> build() {
    ref.listen<AsyncValue<SensorReading>>(readingProvider, (_, next) {
      next.whenData(_onReading);
    });
    ref.listen<AsyncValue<List<WateringEvent>>>(wateringLogProvider, (_, next) {
      next.whenData(_onWateringLog);
    });
    _seedFromHistory();
    return const [];
  }

  void markRead(String id) =>
      state = [for (final a in state) a.id == id ? a.copyWith(read: true) : a];

  void markAllRead() => state = [for (final a in state) a.copyWith(read: true)];

  void clear() => state = const [];

  // ---------------------------------------------------------------------------

  AppAlert _alert(
    AlertType type,
    DateTime time,
    double value, {
    bool read = false,
  }) {
    return AppAlert(
      id: '${type.name}-${time.microsecondsSinceEpoch}-${_seq++}',
      type: type,
      time: time,
      value: value,
      read: read,
    );
  }

  void _add(Iterable<AppAlert> alerts) {
    if (alerts.isEmpty) return;
    state = [...state, ...alerts]..sort((a, b) => b.time.compareTo(a.time));
  }

  static double _valueFor(AlertType type, SensorReading r) => switch (type) {
    AlertType.lowMoisture ||
    AlertType.highMoisture ||
    AlertType.wateredManual ||
    AlertType.wateredAuto => r.soilMoisture,
    AlertType.lowTemperature || AlertType.highTemperature => r.temperature,
    AlertType.lowLight || AlertType.highLight => r.light,
    AlertType.highHumidity => r.humidity,
  };

  /// Past problems, already read, so the list is not empty on first launch.
  Future<void> _seedFromHistory() async {
    final seeded = <AppAlert>[];
    var previous = <AlertType>{};
    try {
      final history = await ref
          .read(repositoryProvider)
          .fetchHistory(HistoryRange.week.duration);
      // The last entry is the live reading; the reading stream reports it.
      final past = history.length > 1
          ? history.sublist(0, history.length - 1)
          : const <SensorReading>[];
      for (final r in past) {
        final now = PlantProfile.alertsFor(r);
        for (final type in now.difference(previous)) {
          seeded.add(_alert(type, r.time, _valueFor(type, r), read: true));
        }
        previous = now;
      }
    } finally {
      _active = previous;
      _seeded = true;
      _add(seeded);
      final pending = _pending;
      _pending = null;
      if (pending != null) _onReading(pending);
    }
  }

  void _onReading(SensorReading reading) {
    if (!_seeded) {
      _pending = reading;
      return;
    }
    final now = PlantProfile.alertsFor(reading);
    final fresh = now.difference(_active);
    _active = now;
    final alerts = [
      for (final type in fresh)
        _alert(type, reading.time, _valueFor(type, reading)),
    ];
    _add(alerts);
    _notify(alerts.where((a) => a.type.isCritical));
  }

  void _onWateringLog(List<WateringEvent> log) {
    final known = _knownWaterings;
    _knownWaterings = log.length;
    if (known == null) {
      // Baseline: past waterings are history, not news.
      _add([
        for (final e in log)
          _alert(_typeOf(e), e.time, e.moistureAfter, read: true),
      ]);
      return;
    }
    if (log.length <= known) return;
    final fresh = [
      for (final e in log.take(log.length - known))
        _alert(_typeOf(e), e.time, e.moistureAfter),
    ];
    _add(fresh);
    _notify(fresh.where((a) => a.type == AlertType.wateredAuto));
  }

  static AlertType _typeOf(WateringEvent e) => e.source == WateringSource.auto
      ? AlertType.wateredAuto
      : AlertType.wateredManual;

  void _notify(Iterable<AppAlert> alerts) {
    final settings = ref.read(settingsProvider);
    if (!settings.notificationsEnabled || alerts.isEmpty) return;
    final l10n = lookupAppLocalizations(_resolveLocale(settings.locale));
    final fmt = Fmt(l10n.localeName);
    final service = ref.read(notificationServiceProvider);
    for (final a in alerts) {
      service.show(
        id: a.id.hashCode & 0x7fffffff,
        title: AlertText.title(l10n, a.type),
        body: AlertText.body(l10n, fmt, a),
      );
    }
  }

  static Locale _resolveLocale(Locale? preferred) {
    const supported = AppLocalizations.supportedLocales;
    final candidates = [?preferred, ...PlatformDispatcher.instance.locales];
    for (final c in candidates) {
      for (final s in supported) {
        if (s.languageCode == c.languageCode) return s;
      }
    }
    return supported.first;
  }
}

final alertsProvider = NotifierProvider<AlertsNotifier, List<AppAlert>>(
  AlertsNotifier.new,
);

final unreadAlertCountProvider = Provider<int>(
  (ref) => ref.watch(alertsProvider).where((a) => !a.read).length,
);
