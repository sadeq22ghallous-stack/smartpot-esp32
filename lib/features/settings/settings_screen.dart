import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/providers.dart';
import '../../core/pot_text.dart';
import '../home/widgets/connection_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  // Keep in sync with `version:` in pubspec.yaml.
  static const appVersion = '1.1.0';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final connection = ref.watch(connectionProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const ConnectionCard(),
          _Section(
            title: l10n.appearanceSection,
            children: [
              _Labeled(
                label: l10n.language,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: 'system',
                      label: Text(l10n.languageSystem),
                    ),
                    const ButtonSegment(value: 'tr', label: Text('Türkçe')),
                    const ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {settings.languageCode ?? 'system'},
                  onSelectionChanged: (s) => notifier.setLanguage(
                    s.first == 'system' ? null : s.first,
                  ),
                ),
              ),
              _Labeled(
                label: l10n.theme,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                      icon: const Icon(Icons.brightness_auto_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                      icon: const Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                      icon: const Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (s) => notifier.setThemeMode(s.first),
                ),
              ),
            ],
          ),
          _Section(
            title: l10n.wateringSection,
            children: [
              SwitchListTile.adaptive(
                title: Text(l10n.autoWatering),
                subtitle: Text(
                  l10n.autoWateringSubtitle(
                    settings.autoWaterThreshold.round(),
                  ),
                ),
                value:
                    ref.watch(supportsWateringProvider) &&
                    settings.autoWatering,
                onChanged: ref.watch(supportsWateringProvider)
                    ? notifier.setAutoWatering
                    : null,
              ),
              ListTile(
                enabled: settings.autoWatering,
                title: Text(l10n.autoWaterThreshold),
                trailing: Text(
                  fmt.percent(settings.autoWaterThreshold),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Slider.adaptive(
                min: 5,
                max: 30,
                divisions: 25,
                value: settings.autoWaterThreshold,
                label: fmt.percent(settings.autoWaterThreshold),
                onChanged:
                    ref.watch(supportsWateringProvider) && settings.autoWatering
                    ? notifier.setAutoWaterThreshold
                    : null,
              ),
            ],
          ),
          _Section(
            title: l10n.notificationsSection,
            children: [
              SwitchListTile.adaptive(
                title: Text(l10n.notificationsEnabled),
                subtitle: Text(l10n.notificationsEnabledSubtitle),
                value: settings.notificationsEnabled,
                onChanged: (enabled) async {
                  notifier.setNotificationsEnabled(enabled);
                  if (enabled) {
                    await ref
                        .read(notificationServiceProvider)
                        .requestPermission();
                  }
                },
              ),
            ],
          ),
          _Section(
            title: l10n.deviceSection,
            children: [
              ListTile(
                leading: const Icon(Icons.yard_outlined),
                title: Text(l10n.deviceName),
                trailing: const Text('SmartPot #1'),
              ),
              ListTile(
                leading: const Icon(Icons.wifi_tethering),
                title: Text(l10n.connection),
                subtitle: Text(PotText.connection(l10n, connection)),
              ),
              ListTile(
                leading: const Icon(Icons.sensors),
                title: Text(l10n.sensorsTitle),
                subtitle: Text(l10n.bleSensors),
              ),
              if (connection?.sequence != null)
                ListTile(
                  leading: const Icon(Icons.memory),
                  title: Text(l10n.lastPacket),
                  subtitle: Text(
                    l10n.bleDiagnostics(
                      '${connection!.sequence}',
                      '${connection.soilRaw}',
                    ),
                  ),
                ),
            ],
          ),
          _Section(
            title: l10n.aboutSection,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.version),
                trailing: const Text(appVersion),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: children),
            ),
          ),
        ],
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: child),
        ],
      ),
    );
  }
}
