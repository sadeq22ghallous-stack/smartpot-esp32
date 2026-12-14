// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Pot';

  @override
  String get homeTitle => 'My Smart Pot';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navCare => 'Care';

  @override
  String get navSettings => 'Settings';

  @override
  String lastUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get healthHealthy => 'Healthy';

  @override
  String get healthNeedsWater => 'Needs water';

  @override
  String get healthAttention => 'Needs attention';

  @override
  String get healthHealthyMsg => 'Your plant is happy. All values look good.';

  @override
  String get healthNeedsWaterMsg => 'The soil is dry. Time to water.';

  @override
  String get healthAttentionMsg => 'Some values are outside the ideal range.';

  @override
  String get sensorsTitle => 'Sensors';

  @override
  String get metricSoilMoisture => 'Soil moisture';

  @override
  String get metricTemperature => 'Temperature';

  @override
  String get metricLight => 'Light';

  @override
  String get metricHumidity => 'Air humidity';

  @override
  String idealRange(String range) {
    return 'Target $range';
  }

  @override
  String get statusIdeal => 'Ideal';

  @override
  String get statusSlightlyLow => 'Slightly low';

  @override
  String get statusSlightlyHigh => 'Slightly high';

  @override
  String get statusLow => 'Low';

  @override
  String get statusHigh => 'High';

  @override
  String get statusDark => 'Night';

  @override
  String get wateringTitle => 'Watering';

  @override
  String lastWatered(String when) {
    return 'Last watered $when';
  }

  @override
  String get neverWatered => 'No watering yet';

  @override
  String get waterNow => 'Water now';

  @override
  String get wateringInProgress => 'Watering…';

  @override
  String get wateredSnack => 'Your plant has been watered.';

  @override
  String get autoWatering => 'Auto watering';

  @override
  String autoWateringSubtitle(int threshold) {
    return 'Waters when soil moisture drops below $threshold%';
  }

  @override
  String get overwaterTitle => 'The soil is still moist';

  @override
  String overwaterBody(String value) {
    return 'Succulents are sensitive to overwatering. Soil moisture is $value%. Water anyway?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get waterAnyway => 'Water anyway';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get range24h => '24 hours';

  @override
  String get range7d => '7 days';

  @override
  String get statMin => 'Min';

  @override
  String get statAvg => 'Average';

  @override
  String get statMax => 'Max';

  @override
  String get idealBand => 'Ideal range';

  @override
  String get wateringMarker => 'Watering';

  @override
  String get wateringLogTitle => 'Watering log';

  @override
  String get wateringManual => 'Manual';

  @override
  String get wateringAuto => 'Automatic';

  @override
  String get noWateringYet => 'No watering records yet.';

  @override
  String get careTitle => 'Care guide';

  @override
  String get careIntro =>
      'A small, slow-growing succulent from southern Africa. Its broad, triangular leaves carry raised, pale crosswise ridges that look like an old washboard.';

  @override
  String get careFamily => 'Family';

  @override
  String get careOrigin => 'Origin';

  @override
  String get careOriginValue => 'Southern Africa';

  @override
  String get careCommonName => 'Common name';

  @override
  String get careLightTitle => 'Light';

  @override
  String get careLightBody =>
      'Bright, indirect light. Gentle morning sun is fine; harsh midday sun can turn the leaves red or brown. Too little light makes the rosette stretch and turn pale.';

  @override
  String get careWaterTitle => 'Watering';

  @override
  String get careWaterBody =>
      'Water deeply only when the soil is completely dry, then let the excess drain away. In the growing season (spring–autumn) about every 2–3 weeks, in winter once a month or less.';

  @override
  String get careSoilTitle => 'Soil & pot';

  @override
  String get careSoilBody =>
      'A fast-draining cactus/succulent mix with extra pumice or perlite. Always use a pot with a drainage hole.';

  @override
  String get careTempTitle => 'Temperature';

  @override
  String get careTempBody =>
      'Ideal between 18–27 °C. Not frost-hardy: keep it above 5 °C.';

  @override
  String get careHumidityTitle => 'Humidity';

  @override
  String get careHumidityBody =>
      'Prefers dry air, 30–50%. Good air circulation helps prevent rot.';

  @override
  String get careFertilizerTitle => 'Fertilizer';

  @override
  String get careFertilizerBody =>
      'Once a month in spring and summer with a half-strength cactus fertilizer. No feeding in winter.';

  @override
  String get carePropagationTitle => 'Propagation';

  @override
  String get carePropagationBody =>
      'Easily propagated from the offsets (pups) that form around the base. Let the cut dry for a day before planting.';

  @override
  String get carePetsTitle => 'Pets';

  @override
  String get carePetsBody =>
      'Haworthia-type succulents are generally considered non-toxic to cats and dogs.';

  @override
  String get careProblemsTitle => 'Common problems';

  @override
  String get careProblemsBody =>
      'Soft, translucent leaves: overwatering/root rot. Wrinkled leaves: thirst. Red-brown leaves: too much sun. Stretched, pale growth: too little light.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get clearAll => 'Clear all';

  @override
  String get noNotifications => 'All good! No notifications.';

  @override
  String get alertLowMoistureTitle => 'The soil is dry';

  @override
  String alertLowMoistureBody(String value) {
    return 'Soil moisture dropped to $value%. Time to water.';
  }

  @override
  String get alertHighMoistureTitle => 'The soil is too wet';

  @override
  String alertHighMoistureBody(String value) {
    return 'Soil moisture is $value%. Risk of root rot; let the soil dry out.';
  }

  @override
  String get alertLowTemperatureTitle => 'Too cold';

  @override
  String alertLowTemperatureBody(String value) {
    return 'Temperature dropped to $value °C. Move the plant somewhere warmer.';
  }

  @override
  String get alertHighTemperatureTitle => 'Too hot';

  @override
  String alertHighTemperatureBody(String value) {
    return 'Temperature reached $value °C. Protect it from heat and harsh sun.';
  }

  @override
  String get alertLowLightTitle => 'Not enough light';

  @override
  String alertLowLightBody(String value) {
    return 'Light is $value lx. Move it closer to a bright window.';
  }

  @override
  String get alertHighLightTitle => 'Too much direct sun';

  @override
  String alertHighLightBody(String value) {
    return 'Light reached $value lx. The leaves may scorch; give it some shade.';
  }

  @override
  String get alertHighHumidityTitle => 'Humidity is high';

  @override
  String alertHighHumidityBody(String value) {
    return 'Air humidity is $value%. Improve air circulation.';
  }

  @override
  String get alertWateredTitle => 'Plant watered';

  @override
  String alertWateredManualBody(String value) {
    return 'Watered manually. Soil moisture is now $value%.';
  }

  @override
  String alertWateredAutoBody(String value) {
    return 'Auto watering ran. Soil moisture is now $value%.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get wateringSection => 'Watering';

  @override
  String get autoWaterThreshold => 'Auto watering threshold';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get notificationsEnabled => 'Plant alerts';

  @override
  String get notificationsEnabledSubtitle =>
      'Get notified when your plant needs attention';

  @override
  String get deviceSection => 'Device';

  @override
  String get deviceName => 'Pot';

  @override
  String get connection => 'Connection';

  @override
  String get connectionDemo => 'Demo data (no device)';

  @override
  String get aboutSection => 'About';

  @override
  String get version => 'Version';

  @override
  String get bleDisconnected => 'ESP32 not connected';

  @override
  String get bleConnected => 'SmartPot-ESP32 • BLE connected';

  @override
  String get bleStale => 'Data stream stopped • readings are outdated';

  @override
  String get bleInvalidPacket => 'Invalid SmartPot BLE packet';

  @override
  String get bleInvalidValues => 'Sensor packet values are out of range';

  @override
  String get bleScanning => 'Searching for SmartPot…';

  @override
  String get bleConnecting => 'Connecting to ESP32…';

  @override
  String get bleConnectionLost => 'Connection lost • please reconnect';

  @override
  String get bleDataError =>
      'Could not receive Bluetooth data. Please reconnect.';

  @override
  String get bleConnectionFailed =>
      'Could not connect. Check Bluetooth, device power and permissions, then try again.';

  @override
  String get bleWaiting => 'ESP32 not connected • waiting for readings';

  @override
  String get bleConnectFirst => 'Connect to ESP32 first';

  @override
  String get bleNoReading => 'No valid reading received';

  @override
  String get bleNoPump => 'No pump is configured for this hardware';

  @override
  String get sensorReadFailed =>
      'Could not read sensors. Check the connection and try again.';

  @override
  String get bleSensors => 'DHT22 · BH1750 · Capacitive soil moisture';

  @override
  String get connectEsp32 => 'Connect to ESP32';

  @override
  String get stop => 'Stop';

  @override
  String get waitingSensorData => 'Waiting for sensor data. Connect to ESP32.';

  @override
  String get missingSensorData =>
      'Sensor data is missing • check connections and calibration.';

  @override
  String get sensorUnavailable => 'No sensor data';

  @override
  String get monitoringOnly =>
      'Sensor monitoring only • No pump/relay is configured. Watering controls are disabled.';

  @override
  String get historyWaiting =>
      'Waiting for at least two valid readings to draw the chart.';

  @override
  String get plantDisplayName => 'Succulent plant';

  @override
  String get plantCommonName => 'Fairy washboard';

  @override
  String get bleLiveInfo => 'New readings every 2 seconds';

  @override
  String get bleHint => 'Make sure the pot is switched on and nearby.';

  @override
  String bleDiagnostics(String sequence, String adc) {
    return 'Packet #$sequence • ADC $adc';
  }

  @override
  String get lastPacket => 'Last packet';

  @override
  String get historyStorageNote =>
      'Readings are kept on this phone for 7 days.';

  @override
  String get offlineCareHint =>
      'While you wait, take a look at the care guide.';

  @override
  String get demoConnection => 'Demo mode • simulated data';
}
