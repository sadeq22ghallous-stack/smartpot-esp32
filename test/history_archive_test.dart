import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartpot_app/data/esp32_smart_pot_repository.dart';

// Same valid sensor frame as production_ble_test.dart.
const _frame = <int>[
  1, 7, 42, 0, 208, 7, 0, 0, 96, 9, //
  148, 17, 192, 212, 1, 0, 240, 10, 192, 9,
];

void main() {
  test('readings are kept on the phone across app restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final first = Esp32SmartPotRepository(prefs: prefs);
    first.receivePacketForTest(_frame);
    final live = (await first.fetchHistory(const Duration(days: 7))).single;
    first.dispose();
    await Future<void>.delayed(Duration.zero); // let the write finish
    expect(prefs.getString(Esp32SmartPotRepository.archiveKey), isNotNull);

    // A new app session, before any reading arrives.
    final second = Esp32SmartPotRepository(prefs: prefs);
    final restored = await second.fetchHistory(const Duration(days: 7));
    expect(restored, hasLength(1));
    expect(
      restored.single.time.millisecondsSinceEpoch,
      live.time.millisecondsSinceEpoch,
    );
    expect(restored.single.soilMoisture, live.soilMoisture);
    expect(restored.single.temperature, closeTo(live.temperature, 1e-9));
    second.dispose();
  });

  test('a corrupt archive is ignored', () async {
    SharedPreferences.setMockInitialValues({
      Esp32SmartPotRepository.archiveKey: 'not json',
    });
    final prefs = await SharedPreferences.getInstance();
    final repo = Esp32SmartPotRepository(prefs: prefs);
    expect(await repo.fetchHistory(const Duration(days: 7)), isEmpty);
    repo.dispose();
  });
}
