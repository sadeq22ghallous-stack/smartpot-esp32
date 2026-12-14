// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Akıllı Saksı';

  @override
  String get homeTitle => 'Akıllı Saksım';

  @override
  String get navHome => 'Anasayfa';

  @override
  String get navHistory => 'Geçmiş';

  @override
  String get navCare => 'Bakım';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String lastUpdated(String time) {
    return 'Güncellendi $time';
  }

  @override
  String get healthHealthy => 'Sağlıklı';

  @override
  String get healthNeedsWater => 'Su gerekiyor';

  @override
  String get healthAttention => 'Dikkat';

  @override
  String get healthHealthyMsg => 'Bitkin mutlu. Tüm değerler yolunda.';

  @override
  String get healthNeedsWaterMsg => 'Toprak kurudu. Sulama zamanı.';

  @override
  String get healthAttentionMsg => 'Bazı değerler ideal aralığın dışında.';

  @override
  String get sensorsTitle => 'Sensörler';

  @override
  String get metricSoilMoisture => 'Toprak nemi';

  @override
  String get metricTemperature => 'Sıcaklık';

  @override
  String get metricLight => 'Işık';

  @override
  String get metricHumidity => 'Hava nemi';

  @override
  String idealRange(String range) {
    return 'Hedef $range';
  }

  @override
  String get statusIdeal => 'İdeal';

  @override
  String get statusSlightlyLow => 'Biraz düşük';

  @override
  String get statusSlightlyHigh => 'Biraz yüksek';

  @override
  String get statusLow => 'Düşük';

  @override
  String get statusHigh => 'Yüksek';

  @override
  String get statusDark => 'Gece';

  @override
  String get wateringTitle => 'Sulama';

  @override
  String lastWatered(String when) {
    return 'Son sulama: $when';
  }

  @override
  String get neverWatered => 'Henüz sulanmadı';

  @override
  String get waterNow => 'Şimdi Sula';

  @override
  String get wateringInProgress => 'Sulanıyor…';

  @override
  String get wateredSnack => 'Bitkin sulandı.';

  @override
  String get autoWatering => 'Otomatik sulama';

  @override
  String autoWateringSubtitle(int threshold) {
    return 'Toprak nemi %$threshold altına düşünce sular';
  }

  @override
  String get overwaterTitle => 'Toprak hâlâ nemli';

  @override
  String overwaterBody(String value) {
    return 'Sukulentler fazla sudan zarar görür. Toprak nemi %$value. Yine de sulansın mı?';
  }

  @override
  String get cancel => 'Vazgeç';

  @override
  String get waterAnyway => 'Yine de sula';

  @override
  String get justNow => 'az önce';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dakika önce',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saat önce',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün önce',
    );
    return '$_temp0';
  }

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get range24h => '24 saat';

  @override
  String get range7d => '7 gün';

  @override
  String get statMin => 'En düşük';

  @override
  String get statAvg => 'Ortalama';

  @override
  String get statMax => 'En yüksek';

  @override
  String get idealBand => 'İdeal aralık';

  @override
  String get wateringMarker => 'Sulama';

  @override
  String get wateringLogTitle => 'Sulama kayıtları';

  @override
  String get wateringManual => 'Manuel';

  @override
  String get wateringAuto => 'Otomatik';

  @override
  String get noWateringYet => 'Henüz sulama kaydı yok.';

  @override
  String get careTitle => 'Bakım rehberi';

  @override
  String get careIntro =>
      'Güney Afrika kökenli, küçük ve yavaş büyüyen bir sukulent. Geniş, üçgen yapraklarındaki kabarık, açık renkli enine çizgiler eski bir çamaşır tahtasını andırır.';

  @override
  String get careFamily => 'Familya';

  @override
  String get careOrigin => 'Köken';

  @override
  String get careOriginValue => 'Güney Afrika';

  @override
  String get careCommonName => 'Yaygın adı';

  @override
  String get careLightTitle => 'Işık';

  @override
  String get careLightBody =>
      'Parlak, dolaylı ışık sever. Hafif sabah güneşi uygundur; sert öğle güneşi yaprakları kızartıp kahverengileştirebilir. Az ışıkta rozet uzar ve solgunlaşır.';

  @override
  String get careWaterTitle => 'Sulama';

  @override
  String get careWaterBody =>
      'Yalnızca toprak tamamen kuruduğunda bol sulayın ve fazla suyun akmasını sağlayın. Büyüme döneminde (ilkbahar–sonbahar) yaklaşık 2–3 haftada bir, kışın ayda bir veya daha seyrek.';

  @override
  String get careSoilTitle => 'Toprak ve saksı';

  @override
  String get careSoilBody =>
      'Ponza veya perlit eklenmiş, hızlı drene olan kaktüs/sukulent toprağı. Mutlaka drenaj delikli saksı kullanın.';

  @override
  String get careTempTitle => 'Sıcaklık';

  @override
  String get careTempBody =>
      'İdeal aralık 18–27 °C. Dona dayanıksızdır: 5 °C\'nin altında bırakmayın.';

  @override
  String get careHumidityTitle => 'Nem';

  @override
  String get careHumidityBody =>
      'Kuru havayı sever, %30–50. İyi hava sirkülasyonu çürümeyi önler.';

  @override
  String get careFertilizerTitle => 'Gübre';

  @override
  String get careFertilizerBody =>
      'İlkbahar ve yaz aylarında ayda bir, yarı dozda kaktüs gübresi. Kışın gübre vermeyin.';

  @override
  String get carePropagationTitle => 'Çoğaltma';

  @override
  String get carePropagationBody =>
      'Dibinde oluşan yavru sürgünlerden kolayca çoğaltılır. Ayırdığınız yavrunun kesik yerini bir gün kurutup öyle dikin.';

  @override
  String get carePetsTitle => 'Evcil hayvanlar';

  @override
  String get carePetsBody =>
      'Haworthia türü sukulentler genellikle kedi ve köpekler için toksik kabul edilmez.';

  @override
  String get careProblemsTitle => 'Sık görülen sorunlar';

  @override
  String get careProblemsBody =>
      'Yumuşak, şeffaflaşan yapraklar: fazla su/kök çürümesi. Buruşuk yapraklar: susuzluk. Kızıl-kahve yapraklar: fazla güneş. Uzayan, solgun büyüme: yetersiz ışık.';

  @override
  String get notificationsTitle => 'Bildirimler';

  @override
  String get markAllRead => 'Tümünü okundu say';

  @override
  String get clearAll => 'Tümünü temizle';

  @override
  String get noNotifications => 'Her şey yolunda! Bildirim yok.';

  @override
  String get alertLowMoistureTitle => 'Toprak kurudu';

  @override
  String alertLowMoistureBody(String value) {
    return 'Toprak nemi %$value seviyesine düştü. Sulama zamanı.';
  }

  @override
  String get alertHighMoistureTitle => 'Toprak çok ıslak';

  @override
  String alertHighMoistureBody(String value) {
    return 'Toprak nemi %$value. Kök çürümesi riski var; toprağın kurumasını bekleyin.';
  }

  @override
  String get alertLowTemperatureTitle => 'Çok soğuk';

  @override
  String alertLowTemperatureBody(String value) {
    return 'Sıcaklık $value °C\'ye düştü. Bitkiyi daha sıcak bir yere alın.';
  }

  @override
  String get alertHighTemperatureTitle => 'Çok sıcak';

  @override
  String alertHighTemperatureBody(String value) {
    return 'Sıcaklık $value °C\'ye ulaştı. Sıcaktan ve sert güneşten koruyun.';
  }

  @override
  String get alertLowLightTitle => 'Işık yetersiz';

  @override
  String alertLowLightBody(String value) {
    return 'Işık $value lx. Bitkiyi aydınlık bir pencereye yaklaştırın.';
  }

  @override
  String get alertHighLightTitle => 'Fazla doğrudan güneş';

  @override
  String alertHighLightBody(String value) {
    return 'Işık $value lx\'e ulaştı. Yapraklar yanabilir; biraz gölge sağlayın.';
  }

  @override
  String get alertHighHumidityTitle => 'Hava nemi yüksek';

  @override
  String alertHighHumidityBody(String value) {
    return 'Hava nemi %$value. Hava sirkülasyonunu artırın.';
  }

  @override
  String get alertWateredTitle => 'Bitki sulandı';

  @override
  String alertWateredManualBody(String value) {
    return 'Elle sulandı. Toprak nemi şimdi %$value.';
  }

  @override
  String alertWateredAutoBody(String value) {
    return 'Otomatik sulama çalıştı. Toprak nemi şimdi %$value.';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get appearanceSection => 'Görünüm';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get wateringSection => 'Sulama';

  @override
  String get autoWaterThreshold => 'Otomatik sulama eşiği';

  @override
  String get notificationsSection => 'Bildirimler';

  @override
  String get notificationsEnabled => 'Bitki uyarıları';

  @override
  String get notificationsEnabledSubtitle =>
      'Bitkinin ilgiye ihtiyacı olduğunda bildirim al';

  @override
  String get deviceSection => 'Cihaz';

  @override
  String get deviceName => 'Saksı';

  @override
  String get connection => 'Bağlantı';

  @override
  String get connectionDemo => 'Demo verisi (cihaz yok)';

  @override
  String get aboutSection => 'Hakkında';

  @override
  String get version => 'Sürüm';

  @override
  String get bleDisconnected => 'ESP32 bağlı değil';

  @override
  String get bleConnected => 'SmartPot-ESP32 • BLE bağlı';

  @override
  String get bleStale => 'Veri akışı durdu • son ölçümler eski';

  @override
  String get bleInvalidPacket => 'Geçersiz SmartPot BLE paketi';

  @override
  String get bleInvalidValues => 'Sensör paketi aralık dışında';

  @override
  String get bleScanning => 'SmartPot aranıyor…';

  @override
  String get bleConnecting => 'ESP32 bağlantısı kuruluyor…';

  @override
  String get bleConnectionLost => 'Bağlantı koptu • yeniden bağlanın';

  @override
  String get bleDataError => 'Bluetooth verisi alınamadı. Yeniden bağlanın.';

  @override
  String get bleConnectionFailed =>
      'Bağlanılamadı. Bluetooth, cihaz gücü ve izinleri kontrol edip tekrar deneyin.';

  @override
  String get bleWaiting => 'ESP32 bağlı değil • ölçüm bekleniyor';

  @override
  String get bleConnectFirst => 'Önce ESP32’ye bağlanın';

  @override
  String get bleNoReading => 'Geçerli ölçüm alınamadı';

  @override
  String get bleNoPump => 'Bu donanımda pompa tanımlı değil';

  @override
  String get sensorReadFailed =>
      'Ölçüm alınamadı. Bağlantıyı kontrol edip tekrar deneyin.';

  @override
  String get bleSensors => 'DHT22 · BH1750 · Kapasitif toprak nemi';

  @override
  String get connectEsp32 => 'ESP32’ye bağlan';

  @override
  String get stop => 'Durdur';

  @override
  String get waitingSensorData =>
      'Sensör verisi bekleniyor. ESP32’ye bağlanın.';

  @override
  String get missingSensorData =>
      'Sensör verisi eksik • bağlantıları ve kalibrasyonu kontrol edin.';

  @override
  String get sensorUnavailable => 'Sensör verisi yok';

  @override
  String get monitoringOnly =>
      'Yalnızca sensör izleme • Bu donanımda pompa/röle tanımlı değil. Sulama kontrolü kapalı.';

  @override
  String get historyWaiting =>
      'Grafik için en az iki geçerli ölçüm bekleniyor.';

  @override
  String get plantDisplayName => 'Sukulent';

  @override
  String get plantCommonName => 'Çamaşır tahtası sukulenti';

  @override
  String get bleLiveInfo => 'Ölçümler 2 saniyede bir güncellenir';

  @override
  String get bleHint => 'Saksının açık ve yakında olduğundan emin olun.';

  @override
  String bleDiagnostics(String sequence, String adc) {
    return 'Paket #$sequence • ADC $adc';
  }

  @override
  String get lastPacket => 'Son paket';

  @override
  String get historyStorageNote => 'Ölçümler bu telefonda 7 gün saklanır.';

  @override
  String get offlineCareHint => 'Beklerken bakım rehberine göz atabilirsiniz.';

  @override
  String get demoConnection => 'Demo modu • sahte veri';
}
