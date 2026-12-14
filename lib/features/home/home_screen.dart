import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatters.dart';
import '../../core/plant_profile.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/plant.dart';
import '../../models/sensor_reading.dart';
import '../../providers/providers.dart';
import '../../core/pot_text.dart';
import '../notifications/notifications_screen.dart';
import 'widgets/health_chip.dart';
import 'widgets/connection_card.dart';
import 'widgets/language_menu.dart';
import 'widgets/plant_illustration.dart';
import 'widgets/sensor_card.dart';
import 'widgets/watering_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final readingAsync = ref.watch(readingProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: const [
          LanguageMenu(),
          _NotificationBell(),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: ConnectionCard(),
          ),
          Expanded(
            child: readingAsync.when(
              loading: () => ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: const [_OfflinePlantCard()],
              ),
              error: (e, _) => Center(child: Text(PotText.error(l10n, e))),
              data: (reading) => RefreshIndicator(
                onRefresh: () async {
                  try {
                    await ref.read(repositoryProvider).refresh();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(PotText.error(l10n, e))),
                      );
                    }
                  }
                },
                child: LayoutBuilder(
                  builder: (context, constraints) => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (constraints.maxWidth >= 760)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: _PlantCard(reading: reading),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.sensorsTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  _SensorGrid(reading: reading),
                                  const SizedBox(height: 14),
                                  WateringCard(reading: reading),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _PlantCard(reading: reading),
                        const SizedBox(height: 22),
                        Text(
                          l10n.sensorsTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        _SensorGrid(reading: reading),
                        const SizedBox(height: 22),
                        WateringCard(reading: reading),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantCard extends ConsumerWidget {
  const _PlantCard({required this.reading});

  final SensorReading reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final health = PlantProfile.evaluate(reading);
    final isWatering = ref.watch(wateringControllerProvider);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
              theme.cardTheme.color ?? theme.colorScheme.surface,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            children: [
              Row(
                children: [
                  _PulseDot(
                    color:
                        (ref.watch(connectionProvider).asData?.value.live ??
                            false)
                        ? const Color(0xFF3E9B57)
                        : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      PotText.connection(
                        l10n,
                        ref.watch(connectionProvider).asData?.value,
                      ),
                      style: theme.textTheme.labelMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    l10n.lastUpdated(Fmt.of(context).time(reading.time)),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 170,
                child: PlantIllustration(
                  vitality: PlantProfile.vitality(reading.soilMoisture),
                  watering: isWatering,
                  ledColor: StatusColors.forHealth(health),
                ),
              ),
              Text(
                l10n.plantDisplayName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                myPlant.species,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              HealthChip(health: health),
              const SizedBox(height: 8),
              Text(
                Metric.values.any((m) => !reading.valueOf(m).isFinite)
                    ? l10n.missingSensorData
                    : HealthChip.message(l10n, health),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown before the first reading arrives, so the screen is not empty: the
/// plant itself, what the app is waiting for, and a way to the care guide.
class _OfflinePlantCard extends ConsumerWidget {
  const _OfflinePlantCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(
          children: [
            const SizedBox(
              height: 170,
              child: PlantIllustration(animate: false),
            ),
            Text(
              l10n.plantDisplayName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              myPlant.species,
              style: theme.textTheme.titleMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.waitingSensorData,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.offlineCareHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => ref
                  .read(shellTabProvider.notifier)
                  .select(ShellTabNotifier.care),
              icon: const Icon(Icons.spa_outlined),
              label: Text(l10n.careTitle),
            ),
          ],
        ),
      ),
    );
  }
}

class _SensorGrid extends ConsumerWidget {
  const _SensorGrid({required this.reading});

  final SensorReading reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openHistory(Metric metric) {
      ref.read(historySelectionProvider.notifier).setMetric(metric);
      ref.read(shellTabProvider.notifier).select(ShellTabNotifier.history);
    }

    Widget card(Metric m) => Expanded(
      child: SensorCard(
        metric: m,
        reading: reading,
        onTap: () => openHistory(m),
      ),
    );

    Widget row(Metric a, Metric b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [card(a), const SizedBox(width: 12), card(b)],
      ),
    );

    return Column(
      children: [
        row(Metric.soilMoisture, Metric.temperature),
        const SizedBox(height: 12),
        row(Metric.light, Metric.humidity),
      ],
    );
  }
}

class _NotificationBell extends ConsumerWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadAlertCountProvider);
    return IconButton(
      key: const Key('notificationBell'),
      tooltip: AppLocalizations.of(context).notificationsTitle,
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
      ),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

/// Softly pulsing "connected" dot.
class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color});

  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}
