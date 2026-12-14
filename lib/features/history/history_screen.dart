import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/formatters.dart';
import '../../core/plant_profile.dart';
import '../../core/theme/app_theme.dart';
import '../../data/esp32_smart_pot_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/sensor_reading.dart';
import '../../models/watering_event.dart';
import '../../providers/providers.dart';
import '../../core/pot_text.dart';

Color metricColor(Metric metric) => switch (metric) {
  Metric.soilMoisture => AppTheme.waterBlue,
  Metric.temperature => AppTheme.terracotta,
  Metric.light => const Color(0xFFE0A526),
  Metric.humidity => const Color(0xFF6C8EAD),
};

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selection = ref.watch(historySelectionProvider);
    final notifier = ref.read(historySelectionProvider.notifier);
    final history = ref.watch(historyProvider(selection.range));
    // `.value` keeps the last log while the stream reloads, so the list does
    // not blink empty.
    final log = ref.watch(wateringLogProvider).value ?? const <WateringEvent>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(historyProvider(selection.range)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(historyProvider(selection.range).future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _ConnectionStatus(
              connection: ref.watch(connectionProvider).asData?.value,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: Text(
                l10n.historyStorageNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SegmentedButton<HistoryRange>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: HistoryRange.day,
                  label: Text(l10n.range24h),
                ),
                ButtonSegment(
                  value: HistoryRange.week,
                  label: Text(l10n.range7d),
                ),
              ],
              selected: {selection.range},
              onSelectionChanged: (s) => notifier.setRange(s.first),
            ),
            const SizedBox(height: 12),
            // Wrap, not a horizontal scroller: every metric stays visible and
            // chips that do not fit move to the next line.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in Metric.values)
                  ChoiceChip(
                    showCheckmark: false,
                    avatar: Icon(m.icon, size: 18),
                    label: Text(m.label(l10n)),
                    selected: selection.metric == m,
                    onSelected: (_) => notifier.setMetric(m),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // historyProvider re-fetches on every live reading; keep showing
            // the previous chart meanwhile instead of flashing a spinner.
            history.when(
              skipLoadingOnReload: true,
              loading: () => const SizedBox(
                height: 300,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SizedBox(
                height: 300,
                child: Center(child: Text(PotText.error(l10n, e))),
              ),
              data: (readings) => _ChartSection(
                readings: readings
                    .where((r) => r.valueOf(selection.metric).isFinite)
                    .toList(),
                metric: selection.metric,
                range: selection.range,
                waterings: log,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.wateringLogTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (log.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(l10n.noWateringYet),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final e in log.take(10)) _WateringTile(event: e),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChartSection extends StatelessWidget {
  const _ChartSection({
    required this.readings,
    required this.metric,
    required this.range,
    required this.waterings,
  });

  final List<SensorReading> readings;
  final Metric metric;
  final HistoryRange range;
  final List<WateringEvent> waterings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final theme = Theme.of(context);
    if (readings.length < 2) {
      return SizedBox(
        height: 300,
        child: Center(child: Text(l10n.historyWaiting)),
      );
    }

    final values = [for (final r in readings) r.valueOf(metric)];
    // The chart only draws waterings inside the plotted window, so the
    // legend entry is shown only when at least one marker is visible.
    final showWateringLegend =
        metric == Metric.soilMoisture &&
        waterings.any((w) => !w.time.isBefore(readings.first.time));
    final minV = values.reduce(min);
    final maxV = values.reduce(max);
    final avg = values.reduce((a, b) => a + b) / values.length;

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 12),
            child: Column(
              children: [
                SizedBox(
                  height: 240,
                  child: _HistoryChart(
                    readings: readings,
                    metric: metric,
                    range: range,
                    waterings: waterings,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  children: [
                    _Legend(
                      color: StatusColors.forMetric(MetricStatus.ideal)
                          .withValues(alpha: 0.35),
                      label: l10n.idealBand,
                    ),
                    if (showWateringLegend)
                      _Legend(
                        color: AppTheme.waterBlue.withValues(alpha: 0.7),
                        label: l10n.wateringMarker,
                        dashed: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _Stat(label: l10n.statMin, value: fmt.metric(metric, minV)),
            const SizedBox(width: 10),
            _Stat(label: l10n.statAvg, value: fmt.metric(metric, avg)),
            const SizedBox(width: 10),
            _Stat(label: l10n.statMax, value: fmt.metric(metric, maxV)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.idealRange(fmt.idealRange(metric)),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryChart extends StatelessWidget {
  const _HistoryChart({
    required this.readings,
    required this.metric,
    required this.range,
    required this.waterings,
  });

  final List<SensorReading> readings;
  final Metric metric;
  final HistoryRange range;
  final List<WateringEvent> waterings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fmt = Fmt.of(context);
    final color = metricColor(metric);
    final start = readings.first.time;
    double xOf(DateTime t) => t.difference(start).inMilliseconds / 3600000;
    DateTime timeOf(double x) =>
        start.add(Duration(milliseconds: (x * 3600000).round()));

    final spots = [
      for (final r in readings) FlSpot(xOf(r.time), r.valueOf(metric)),
    ];
    final ideal = PlantProfile.rangeOf(metric);
    final values = spots.map((s) => s.y);
    final lo = min(values.reduce(min), ideal.idealMin);
    final hi = max(values.reduce(max), ideal.idealMax);
    // Round the axis to a "nice" step (1, 2, 5 × 10ⁿ) so labels read 10, 20…
    final step = _niceStep((hi - lo) / 4);
    final minY = max(0.0, ((lo - step * 0.3) / step).floor() * step);
    final maxY = ((hi + step * 0.3) / step).ceil() * step;
    final maxX = max(spots.last.x, 0.001);
    final xInterval = maxX < 6
        ? maxX / 3
        : (range == HistoryRange.day ? 6.0 : 24.0);

    final gridColor = theme.colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final compact = NumberFormat.compact(locale: fmt.locale);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        clipData: const FlClipData.all(),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: step,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: gridColor, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        rangeAnnotations: RangeAnnotations(
          horizontalRangeAnnotations: [
            HorizontalRangeAnnotation(
              y1: ideal.idealMin,
              y2: ideal.idealMax,
              color: StatusColors.forMetric(MetricStatus.ideal)
                  .withValues(alpha: 0.12),
            ),
          ],
        ),
        extraLinesData: ExtraLinesData(
          verticalLines: [
            if (metric == Metric.soilMoisture)
              for (final w in waterings)
                if (!w.time.isBefore(start))
                  VerticalLine(
                    x: xOf(w.time),
                    color: AppTheme.waterBlue.withValues(alpha: 0.7),
                    strokeWidth: 1.5,
                    dashArray: [4, 4],
                  ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: step,
              getTitlesWidget: (value, meta) {
                final text = metric == Metric.light
                    ? compact.format(value)
                    : value.toStringAsFixed(0);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    text,
                    style: labelStyle,
                    textAlign: TextAlign.right,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: xInterval,
              getTitlesWidget: (value, meta) {
                if (value > maxX - xInterval * 0.4) {
                  return const SizedBox.shrink();
                }
                final t = timeOf(value);
                final text = maxX < 0.1
                    ? fmt.timeWithSeconds(t)
                    : range == HistoryRange.day
                    ? fmt.time(t)
                    : fmt.weekday(t);
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(text, style: labelStyle),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => theme.colorScheme.inverseSurface,
            getTooltipItems: (touched) => [
              for (final s in touched)
                LineTooltipItem(
                  '${fmt.metric(metric, s.y)}\n${fmt.dateTime(timeOf(s.x))}',
                  TextStyle(
                    color: theme.colorScheme.onInverseSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.2,
            preventCurveOverShooting: true,
            color: color,
            barWidth: 2.6,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.28),
                  color.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

double _niceStep(double rough) {
  if (rough <= 0) return 1;
  final magnitude = pow(10, (log(rough) / ln10).floor()).toDouble();
  for (final m in const [1, 2, 5, 10]) {
    if (rough <= m * magnitude) return m * magnitude;
  }
  return 10 * magnitude;
}

/// Connection state on its own line; problems are coloured so they are not
/// read as part of the page description.
class _ConnectionStatus extends StatelessWidget {
  const _ConnectionStatus({required this.connection});

  final PotConnection? connection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final live = connection?.live ?? false;
    final failed = switch (connection?.status) {
      PotStatus.connectionFailed ||
      PotStatus.connectionLost ||
      PotStatus.dataError ||
      PotStatus.invalidPacket ||
      PotStatus.invalidValues => true,
      _ => false,
    };
    final color = live
        ? theme.colorScheme.primary
        : failed
        ? theme.colorScheme.error
        : Colors.orange.shade800;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          live ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            PotText.connection(l10n, connection),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: live ? null : color,
              fontWeight: live ? null : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dashed)
          // Same look as the chart's watering marker: a thin dashed
          // vertical line, so it is not mistaken for the data line.
          SizedBox(
            width: 14,
            height: 14,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(width: 1.5, height: 3.5, color: color),
              ],
            ),
          )
        else
          Container(
            width: 14,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: Column(
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WateringTile extends StatelessWidget {
  const _WateringTile({required this.event});

  final WateringEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final auto = event.source == WateringSource.auto;
    final valueStyle = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w700);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppTheme.waterBlue.withValues(alpha: 0.14),
        foregroundColor: AppTheme.waterBlue,
        child: Icon(auto ? Icons.autorenew : Icons.water_drop),
      ),
      title: Text(auto ? l10n.wateringAuto : l10n.wateringManual),
      subtitle: Text(fmt.dateTime(event.time)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(fmt.percent(event.moistureBefore), style: valueStyle),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.arrow_forward,
              size: 16,
              color: AppTheme.waterBlue,
            ),
          ),
          Text(fmt.percent(event.moistureAfter), style: valueStyle),
        ],
      ),
    );
  }
}
