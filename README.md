# SmartPot ESP32 — v1.1.0

A Flutter app that monitors temperature, air humidity, light, and soil moisture using the ESP32's built-in Bluetooth Low Energy connection. Turkish and English are supported. Release builds never show sample readings: nothing is displayed until a sensor connection is established. For development without hardware (e.g. the iOS Simulator, which has no Bluetooth), an opt-in demo build uses a simulated pot and is clearly labelled “Demo mode • simulated data”:

```
flutter run --dart-define=DEMO=true
```

## APK installation

1. Download `SmartPot-1.1.0.apk` from the [latest release](https://github.com/alperenozyuksel/smartpot-esp32/releases/latest) and open it on your Android phone.
2. If prompted by Android, allow the app opening the file to install unknown apps.
3. Flash the firmware described below onto the ESP32. Enable Bluetooth on your phone.
4. Tap **Connect to ESP32** and grant Bluetooth/nearby device permissions. Older Android versions may also require location permission and enabled location services.
5. Choose Turkish, English, or System from the language menu in the top-right corner or from Settings. Your preference is saved.

Android 7.0/API 24 and later are supported. The APK is a release-mode build signed with a development key for sideloading. Configure your own permanent release signing key before publishing to the Play Store.

## Hardware and firmware

Board: **NodeMCU-32S / ESP32**. No external Bluetooth module is required.

| Sensor | ESP32 pin |
| --- | --- |
| DHT22 data | GPIO4 |
| BH1750 SDA / SCL | GPIO21 / GPIO22 |
| Capacitive soil moisture sensor AOUT | GPIO34 |
| Power | 3V3 and common GND |

Open [smartpot_ble.ino](firmware/smartpot_ble/smartpot_ble.ino) in the Arduino IDE. Use **Espressif ESP32 4.0.0**, **BH1750 1.3.0**, **DHT sensor library 1.4.7**, and **Adafruit Unified Sensor 1.1.15**. Select NodeMCU-32S and upload the sketch. Set the serial monitor to 115200 baud. The firmware uses the `BLE.h` API from ESP32 core 4.0.

The supplied hardware notes reported a faulty soil sensor, so `SOIL_SENSOR_READY = false` is the default. Replace the sensor, measure its dry/wet ADC values, update `DRY_VALUE` / `WET_VALUE`, and set `SOIL_SENSOR_READY = true` before uploading again. The default values of 3000/1200 are not a substitute for calibrating your own sensor. Invalid readings are displayed as **—**; the other sensors operate independently.

No pump/relay hardware is configured, and no watering commands are sent. History contains only real measurements received during the current session. Up to 43,200 records are kept in memory and cleared when the app closes. Data is marked as stale if no new packet arrives for eight seconds.

## Building from source

Build environment: Flutter 3.50.2, Dart 3.14.2, JDK 21, Android SDK platform 37.0, and NDK 28.2.13676358. Gradle configuration is included in the repository. Machine-specific SDK paths are excluded from Git.

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`. Your SDK/JDK installation must be detected by `flutter doctor`. Signing configuration is in `android/app/build.gradle.kts`.

## Project structure

- `lib/`: UI, BLE connection, packet decoding, and Turkish/English translations.
- `firmware/`: Arduino code that reads the physical sensors.
- `test/`: packet, connection, timeout, UI, and language tests. Test doubles are stored only in `test/support/` and are not included in the app.
- `android/`, `ios/`, `web/`: Flutter platform sources. Android is the distribution target for this release. No iOS `.ipa` has been built or published to TestFlight or the App Store.
- `screenshots/`: reference images of the earlier interface and their test generator; these are not evidence of current physical sensor measurements.
- [BLE protocol](BLUETOOTH_KURULUM.md) and [verification scope](DOGRULAMA.md) (both documents are in Turkish).

## Verification scope

Physical ESP32-to-phone testing has not been performed. See the verification document for the checks completed and their limitations. The soil sensor remains disabled until it is replaced and calibrated, and pump control is not available.

## Attribution and licenses

Original interface: [selinalcinkaya74/smartpot_app](https://github.com/selinalcinkaya74/smartpot_app). This version adds ESP32 BLE integration, bilingual support, and an Android release. The previous Git history has been preserved. No new license has been assigned because the upstream project did not contain an explicit license file; the respective rights remain with their owners.

The `flutter_blue_plus` connection is configured with `License.nonprofit`. Commercial use must comply with the dependency's applicable licensing terms. Other dependencies retain their own licenses.
