import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Pot'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'My Smart Pot'**
  String get homeTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navCare.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get navCare;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String lastUpdated(String time);

  /// No description provided for @healthHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthHealthy;

  /// No description provided for @healthNeedsWater.
  ///
  /// In en, this message translates to:
  /// **'Needs water'**
  String get healthNeedsWater;

  /// No description provided for @healthAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get healthAttention;

  /// No description provided for @healthHealthyMsg.
  ///
  /// In en, this message translates to:
  /// **'Your plant is happy. All values look good.'**
  String get healthHealthyMsg;

  /// No description provided for @healthNeedsWaterMsg.
  ///
  /// In en, this message translates to:
  /// **'The soil is dry. Time to water.'**
  String get healthNeedsWaterMsg;

  /// No description provided for @healthAttentionMsg.
  ///
  /// In en, this message translates to:
  /// **'Some values are outside the ideal range.'**
  String get healthAttentionMsg;

  /// No description provided for @sensorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get sensorsTitle;

  /// No description provided for @metricSoilMoisture.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture'**
  String get metricSoilMoisture;

  /// No description provided for @metricTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get metricTemperature;

  /// No description provided for @metricLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get metricLight;

  /// No description provided for @metricHumidity.
  ///
  /// In en, this message translates to:
  /// **'Air humidity'**
  String get metricHumidity;

  /// No description provided for @idealRange.
  ///
  /// In en, this message translates to:
  /// **'Target {range}'**
  String idealRange(String range);

  /// No description provided for @statusIdeal.
  ///
  /// In en, this message translates to:
  /// **'Ideal'**
  String get statusIdeal;

  /// No description provided for @statusSlightlyLow.
  ///
  /// In en, this message translates to:
  /// **'Slightly low'**
  String get statusSlightlyLow;

  /// No description provided for @statusSlightlyHigh.
  ///
  /// In en, this message translates to:
  /// **'Slightly high'**
  String get statusSlightlyHigh;

  /// No description provided for @statusLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get statusLow;

  /// No description provided for @statusHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get statusHigh;

  /// No description provided for @statusDark.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get statusDark;

  /// No description provided for @wateringTitle.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get wateringTitle;

  /// No description provided for @lastWatered.
  ///
  /// In en, this message translates to:
  /// **'Last watered {when}'**
  String lastWatered(String when);

  /// No description provided for @neverWatered.
  ///
  /// In en, this message translates to:
  /// **'No watering yet'**
  String get neverWatered;

  /// No description provided for @waterNow.
  ///
  /// In en, this message translates to:
  /// **'Water now'**
  String get waterNow;

  /// No description provided for @wateringInProgress.
  ///
  /// In en, this message translates to:
  /// **'Watering…'**
  String get wateringInProgress;

  /// No description provided for @wateredSnack.
  ///
  /// In en, this message translates to:
  /// **'Your plant has been watered.'**
  String get wateredSnack;

  /// No description provided for @autoWatering.
  ///
  /// In en, this message translates to:
  /// **'Auto watering'**
  String get autoWatering;

  /// No description provided for @autoWateringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Waters when soil moisture drops below {threshold}%'**
  String autoWateringSubtitle(int threshold);

  /// No description provided for @overwaterTitle.
  ///
  /// In en, this message translates to:
  /// **'The soil is still moist'**
  String get overwaterTitle;

  /// No description provided for @overwaterBody.
  ///
  /// In en, this message translates to:
  /// **'Succulents are sensitive to overwatering. Soil moisture is {value}%. Water anyway?'**
  String overwaterBody(String value);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @waterAnyway.
  ///
  /// In en, this message translates to:
  /// **'Water anyway'**
  String get waterAnyway;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @range24h.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get range24h;

  /// No description provided for @range7d.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get range7d;

  /// No description provided for @statMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get statMin;

  /// No description provided for @statAvg.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statAvg;

  /// No description provided for @statMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get statMax;

  /// No description provided for @idealBand.
  ///
  /// In en, this message translates to:
  /// **'Ideal range'**
  String get idealBand;

  /// No description provided for @wateringMarker.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get wateringMarker;

  /// No description provided for @wateringLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Watering log'**
  String get wateringLogTitle;

  /// No description provided for @wateringManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get wateringManual;

  /// No description provided for @wateringAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get wateringAuto;

  /// No description provided for @noWateringYet.
  ///
  /// In en, this message translates to:
  /// **'No watering records yet.'**
  String get noWateringYet;

  /// No description provided for @careTitle.
  ///
  /// In en, this message translates to:
  /// **'Care guide'**
  String get careTitle;

  /// No description provided for @careIntro.
  ///
  /// In en, this message translates to:
  /// **'A small, slow-growing succulent from southern Africa. Its broad, triangular leaves carry raised, pale crosswise ridges that look like an old washboard.'**
  String get careIntro;

  /// No description provided for @careFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get careFamily;

  /// No description provided for @careOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get careOrigin;

  /// No description provided for @careOriginValue.
  ///
  /// In en, this message translates to:
  /// **'Southern Africa'**
  String get careOriginValue;

  /// No description provided for @careCommonName.
  ///
  /// In en, this message translates to:
  /// **'Common name'**
  String get careCommonName;

  /// No description provided for @careLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get careLightTitle;

  /// No description provided for @careLightBody.
  ///
  /// In en, this message translates to:
  /// **'Bright, indirect light. Gentle morning sun is fine; harsh midday sun can turn the leaves red or brown. Too little light makes the rosette stretch and turn pale.'**
  String get careLightBody;

  /// No description provided for @careWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get careWaterTitle;

  /// No description provided for @careWaterBody.
  ///
  /// In en, this message translates to:
  /// **'Water deeply only when the soil is completely dry, then let the excess drain away. In the growing season (spring–autumn) about every 2–3 weeks, in winter once a month or less.'**
  String get careWaterBody;

  /// No description provided for @careSoilTitle.
  ///
  /// In en, this message translates to:
  /// **'Soil & pot'**
  String get careSoilTitle;

  /// No description provided for @careSoilBody.
  ///
  /// In en, this message translates to:
  /// **'A fast-draining cactus/succulent mix with extra pumice or perlite. Always use a pot with a drainage hole.'**
  String get careSoilBody;

  /// No description provided for @careTempTitle.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get careTempTitle;

  /// No description provided for @careTempBody.
  ///
  /// In en, this message translates to:
  /// **'Ideal between 18–27 °C. Not frost-hardy: keep it above 5 °C.'**
  String get careTempBody;

  /// No description provided for @careHumidityTitle.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get careHumidityTitle;

  /// No description provided for @careHumidityBody.
  ///
  /// In en, this message translates to:
  /// **'Prefers dry air, 30–50%. Good air circulation helps prevent rot.'**
  String get careHumidityBody;

  /// No description provided for @careFertilizerTitle.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get careFertilizerTitle;

  /// No description provided for @careFertilizerBody.
  ///
  /// In en, this message translates to:
  /// **'Once a month in spring and summer with a half-strength cactus fertilizer. No feeding in winter.'**
  String get careFertilizerBody;

  /// No description provided for @carePropagationTitle.
  ///
  /// In en, this message translates to:
  /// **'Propagation'**
  String get carePropagationTitle;

  /// No description provided for @carePropagationBody.
  ///
  /// In en, this message translates to:
  /// **'Easily propagated from the offsets (pups) that form around the base. Let the cut dry for a day before planting.'**
  String get carePropagationBody;

  /// No description provided for @carePetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get carePetsTitle;

  /// No description provided for @carePetsBody.
  ///
  /// In en, this message translates to:
  /// **'Haworthia-type succulents are generally considered non-toxic to cats and dogs.'**
  String get carePetsBody;

  /// No description provided for @careProblemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Common problems'**
  String get careProblemsTitle;

  /// No description provided for @careProblemsBody.
  ///
  /// In en, this message translates to:
  /// **'Soft, translucent leaves: overwatering/root rot. Wrinkled leaves: thirst. Red-brown leaves: too much sun. Stretched, pale growth: too little light.'**
  String get careProblemsBody;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'All good! No notifications.'**
  String get noNotifications;

  /// No description provided for @alertLowMoistureTitle.
  ///
  /// In en, this message translates to:
  /// **'The soil is dry'**
  String get alertLowMoistureTitle;

  /// No description provided for @alertLowMoistureBody.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture dropped to {value}%. Time to water.'**
  String alertLowMoistureBody(String value);

  /// No description provided for @alertHighMoistureTitle.
  ///
  /// In en, this message translates to:
  /// **'The soil is too wet'**
  String get alertHighMoistureTitle;

  /// No description provided for @alertHighMoistureBody.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture is {value}%. Risk of root rot; let the soil dry out.'**
  String alertHighMoistureBody(String value);

  /// No description provided for @alertLowTemperatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Too cold'**
  String get alertLowTemperatureTitle;

  /// No description provided for @alertLowTemperatureBody.
  ///
  /// In en, this message translates to:
  /// **'Temperature dropped to {value} °C. Move the plant somewhere warmer.'**
  String alertLowTemperatureBody(String value);

  /// No description provided for @alertHighTemperatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Too hot'**
  String get alertHighTemperatureTitle;

  /// No description provided for @alertHighTemperatureBody.
  ///
  /// In en, this message translates to:
  /// **'Temperature reached {value} °C. Protect it from heat and harsh sun.'**
  String alertHighTemperatureBody(String value);

  /// No description provided for @alertLowLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough light'**
  String get alertLowLightTitle;

  /// No description provided for @alertLowLightBody.
  ///
  /// In en, this message translates to:
  /// **'Light is {value} lx. Move it closer to a bright window.'**
  String alertLowLightBody(String value);

  /// No description provided for @alertHighLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Too much direct sun'**
  String get alertHighLightTitle;

  /// No description provided for @alertHighLightBody.
  ///
  /// In en, this message translates to:
  /// **'Light reached {value} lx. The leaves may scorch; give it some shade.'**
  String alertHighLightBody(String value);

  /// No description provided for @alertHighHumidityTitle.
  ///
  /// In en, this message translates to:
  /// **'Humidity is high'**
  String get alertHighHumidityTitle;

  /// No description provided for @alertHighHumidityBody.
  ///
  /// In en, this message translates to:
  /// **'Air humidity is {value}%. Improve air circulation.'**
  String alertHighHumidityBody(String value);

  /// No description provided for @alertWateredTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant watered'**
  String get alertWateredTitle;

  /// No description provided for @alertWateredManualBody.
  ///
  /// In en, this message translates to:
  /// **'Watered manually. Soil moisture is now {value}%.'**
  String alertWateredManualBody(String value);

  /// No description provided for @alertWateredAutoBody.
  ///
  /// In en, this message translates to:
  /// **'Auto watering ran. Soil moisture is now {value}%.'**
  String alertWateredAutoBody(String value);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @wateringSection.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get wateringSection;

  /// No description provided for @autoWaterThreshold.
  ///
  /// In en, this message translates to:
  /// **'Auto watering threshold'**
  String get autoWaterThreshold;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Plant alerts'**
  String get notificationsEnabled;

  /// No description provided for @notificationsEnabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified when your plant needs attention'**
  String get notificationsEnabledSubtitle;

  /// No description provided for @deviceSection.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceSection;

  /// No description provided for @deviceName.
  ///
  /// In en, this message translates to:
  /// **'Pot'**
  String get deviceName;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connection;

  /// No description provided for @connectionDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo data (no device)'**
  String get connectionDemo;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @bleDisconnected.
  ///
  /// In en, this message translates to:
  /// **'ESP32 not connected'**
  String get bleDisconnected;

  /// No description provided for @bleConnected.
  ///
  /// In en, this message translates to:
  /// **'SmartPot-ESP32 • BLE connected'**
  String get bleConnected;

  /// No description provided for @bleStale.
  ///
  /// In en, this message translates to:
  /// **'Data stream stopped • readings are outdated'**
  String get bleStale;

  /// No description provided for @bleInvalidPacket.
  ///
  /// In en, this message translates to:
  /// **'Invalid SmartPot BLE packet'**
  String get bleInvalidPacket;

  /// No description provided for @bleInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Sensor packet values are out of range'**
  String get bleInvalidValues;

  /// No description provided for @bleScanning.
  ///
  /// In en, this message translates to:
  /// **'Searching for SmartPot…'**
  String get bleScanning;

  /// No description provided for @bleConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to ESP32…'**
  String get bleConnecting;

  /// No description provided for @bleConnectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost • please reconnect'**
  String get bleConnectionLost;

  /// No description provided for @bleDataError.
  ///
  /// In en, this message translates to:
  /// **'Could not receive Bluetooth data. Please reconnect.'**
  String get bleDataError;

  /// No description provided for @bleConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check Bluetooth, device power and permissions, then try again.'**
  String get bleConnectionFailed;

  /// No description provided for @bleWaiting.
  ///
  /// In en, this message translates to:
  /// **'ESP32 not connected • waiting for readings'**
  String get bleWaiting;

  /// No description provided for @bleConnectFirst.
  ///
  /// In en, this message translates to:
  /// **'Connect to ESP32 first'**
  String get bleConnectFirst;

  /// No description provided for @bleNoReading.
  ///
  /// In en, this message translates to:
  /// **'No valid reading received'**
  String get bleNoReading;

  /// No description provided for @bleNoPump.
  ///
  /// In en, this message translates to:
  /// **'No pump is configured for this hardware'**
  String get bleNoPump;

  /// No description provided for @sensorReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read sensors. Check the connection and try again.'**
  String get sensorReadFailed;

  /// No description provided for @bleSensors.
  ///
  /// In en, this message translates to:
  /// **'DHT22 · BH1750 · Capacitive soil moisture'**
  String get bleSensors;

  /// No description provided for @connectEsp32.
  ///
  /// In en, this message translates to:
  /// **'Connect to ESP32'**
  String get connectEsp32;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @waitingSensorData.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sensor data. Connect to ESP32.'**
  String get waitingSensorData;

  /// No description provided for @missingSensorData.
  ///
  /// In en, this message translates to:
  /// **'Sensor data is missing • check connections and calibration.'**
  String get missingSensorData;

  /// No description provided for @sensorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No sensor data'**
  String get sensorUnavailable;

  /// No description provided for @monitoringOnly.
  ///
  /// In en, this message translates to:
  /// **'Sensor monitoring only • No pump/relay is configured. Watering controls are disabled.'**
  String get monitoringOnly;

  /// No description provided for @historyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for at least two valid readings to draw the chart.'**
  String get historyWaiting;

  /// No description provided for @plantDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Succulent plant'**
  String get plantDisplayName;

  /// No description provided for @plantCommonName.
  ///
  /// In en, this message translates to:
  /// **'Fairy washboard'**
  String get plantCommonName;

  /// No description provided for @bleLiveInfo.
  ///
  /// In en, this message translates to:
  /// **'New readings every 2 seconds'**
  String get bleLiveInfo;

  /// No description provided for @bleHint.
  ///
  /// In en, this message translates to:
  /// **'Make sure the pot is switched on and nearby.'**
  String get bleHint;

  /// No description provided for @bleDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Packet #{sequence} • ADC {adc}'**
  String bleDiagnostics(String sequence, String adc);

  /// No description provided for @lastPacket.
  ///
  /// In en, this message translates to:
  /// **'Last packet'**
  String get lastPacket;

  /// No description provided for @historyStorageNote.
  ///
  /// In en, this message translates to:
  /// **'Readings are kept on this phone for 7 days.'**
  String get historyStorageNote;

  /// No description provided for @offlineCareHint.
  ///
  /// In en, this message translates to:
  /// **'While you wait, take a look at the care guide.'**
  String get offlineCareHint;

  /// No description provided for @demoConnection.
  ///
  /// In en, this message translates to:
  /// **'Demo mode • simulated data'**
  String get demoConnection;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
