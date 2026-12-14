import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartpot_app/app.dart';

import 'support/mock_smart_pot_repository.dart';

import 'package:smartpot_app/providers/providers.dart';
import 'package:smartpot_app/services/notification_service.dart';

class _SilentNotifications implements NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {}
}

Future<MockSmartPotRepository> _pumpApp(
  WidgetTester tester, {
  String language = 'tr',
  Duration latency = Duration.zero,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({'settings.language': language});
  final prefs = await SharedPreferences.getInstance();
  final repo = MockSmartPotRepository(
    tickInterval: null,
    pumpDuration: const Duration(milliseconds: 200),
    latency: latency,
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(_SilentNotifications()),
        repositoryProvider.overrideWith((ref) {
          ref.onDispose(repo.dispose);
          return repo;
        }),
      ],
      child: const SmartPotApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  return repo;
}

void main() {
  testWidgets('home shows the plant and its species', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Akıllı Saksım'), findsOneWidget);
    expect(find.text('Sukulent'), findsOneWidget);
    expect(find.text('Haworthiopsis limifolia'), findsOneWidget);
    expect(find.text('Toprak nemi'), findsOneWidget);
    expect(find.text('Sıcaklık'), findsOneWidget);
    expect(find.text('Işık'), findsOneWidget);
    expect(find.text('Hava nemi'), findsOneWidget);
  });

  testWidgets('"Şimdi Sula" waters the plant', (tester) async {
    final repo = await _pumpApp(tester);
    final before = repo.current.soilMoisture;

    final button = find.byKey(const Key('waterNowButton'));
    // The button sits below the fold of the lazily built list.
    await tester.scrollUntilVisible(
      button,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(button);
    await tester.pump();

    // Moist soil asks for confirmation first.
    if (find.text('Yine de sula').evaluate().isNotEmpty) {
      await tester.tap(find.text('Yine de sula'));
      await tester.pump();
    }

    expect(find.text('Sulanıyor…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 50));

    expect(repo.current.soilMoisture, greaterThan(before));
    expect(find.text('Bitkin sulandı.'), findsOneWidget);
    expect(find.text('Şimdi Sula'), findsOneWidget);
  });

  testWidgets('language can be switched to English', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Ayarlar'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Settings'), findsWidgets);
    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('My Smart Pot'), findsOneWidget);
    expect(find.text('Soil moisture'), findsOneWidget);
    expect(find.text('Succulent plant'), findsOneWidget);
  });

  testWidgets('history keeps the chart while live readings arrive', (
    tester,
  ) async {
    const latency = Duration(milliseconds: 300);
    final repo = await _pumpApp(tester, latency: latency);

    await tester.tap(find.text('Geçmiş'));
    await tester.pump();
    await tester.pump(latency);
    await tester.pump();
    expect(find.byType(LineChart), findsOneWidget);

    // A new reading makes historyProvider re-fetch; while that fetch is
    // pending the previous chart must stay instead of a spinner.
    final tick = repo.refresh();
    await tester.pump(latency);
    await tick;
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(LineChart), findsOneWidget);

    await tester.pump(latency);
    await tester.pump();
    expect(find.byType(LineChart), findsOneWidget);
  });
}
