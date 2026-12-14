import '../data/esp32_smart_pot_repository.dart';
import '../data/mock_smart_pot_repository.dart';
import '../l10n/app_localizations.dart';

/// Resolve text at render time so language changes preserve the BLE session.
class PotText {
  static String connection(AppLocalizations l10n, PotConnection? connection) =>
      demoMode
      ? l10n.demoConnection
      : status(l10n, connection?.status ?? PotStatus.disconnected);

  static String error(AppLocalizations l10n, Object error) =>
      error is PotException
      ? status(l10n, error.status)
      : l10n.sensorReadFailed;

  static String status(AppLocalizations l, PotStatus s) => switch (s) {
    PotStatus.disconnected => l.bleDisconnected,
    PotStatus.connected => l.bleConnected,
    PotStatus.stale => l.bleStale,
    PotStatus.invalidPacket => l.bleInvalidPacket,
    PotStatus.invalidValues => l.bleInvalidValues,
    PotStatus.scanning => l.bleScanning,
    PotStatus.connecting => l.bleConnecting,
    PotStatus.connectionLost => l.bleConnectionLost,
    PotStatus.dataError => l.bleDataError,
    PotStatus.connectionFailed => l.bleConnectionFailed,
    PotStatus.waiting => l.bleWaiting,
    PotStatus.connectFirst => l.bleConnectFirst,
    PotStatus.noReading => l.bleNoReading,
    PotStatus.noPump => l.bleNoPump,
  };
}
