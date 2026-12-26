import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../localization/localized_text.dart';
import '../../utils/formatters.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';
import '../tokens/app_typography.dart';
import 'app_surface.dart';

/// Monochrome series colours: ink stepping toward the subtle surface.
///
/// Studio monochrome has no hues, so categorical charts separate series by
/// lightness, segment gaps and their always-visible text legend.
abstract final class AppChartColors {
  static List<Color> monoRamp(AppPalette palette, int count) {
    const steps = [0.0, 0.32, 0.52, 0.68, 0.8, 0.9];
    return [
      for (var i = 0; i < count; i++)
        Color.lerp(
          palette.primaryText,
          palette.surfaceSubtle,
          steps[i % steps.length],
        )!,
    ];
  }
}

/// Chart card on the neutral surface; plots draw in ink.
class AppChartCard extends StatelessWidget {
  const AppChartCard({
    super.key,
    required this.title,
    required this.icon,
    required this.surface,
    required this.foreground,
    required this.child,
    this.value,
    this.subtitle,
    this.footer,
    this.onInfoTap,
  });

  final String title;
  final IconData icon;
  final Color surface;
  final Color foreground;
  final String? value;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppPageHeader(title: title, icon: icon),
              ),
              if (onInfoTap != null)
                IconButton(
                  tooltip: 'How this metric is derived'.tx,
                  onPressed: onInfoTap,
                  color: palette.secondaryText,
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    size: AppIconSize.md,
                  ),
                ),
            ],
          ),
          if (value != null) ...[
            const SizedBox(height: AppSpacing.contentGap),
            Text(
              value!,
              style: AppTypography.metric(
                text.headlineMedium,
              )?.copyWith(color: palette.primaryText),
            ),
          ],
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.labelGap),
            TrText(
              subtitle!,
              style: text.bodySmall?.copyWith(color: palette.secondaryText),
            ),
          ],
          const SizedBox(height: AppSpacing.contentGap),
          child,
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.sm),
            DefaultTextStyle(
              style: text.bodySmall!.copyWith(color: palette.secondaryText),
              child: footer!,
            ),
          ],
        ],
      ),
    );
  }
}

class AppChartPoint {
  const AppChartPoint(this.label, this.value);
  final String label;
  final double value;
}

/// The reference line treatment: straight lines, round dots, translucent fill,
/// horizontal grid lines and a zero baseline. Long histories remain pannable.
class AppLinePlot extends StatelessWidget {
  const AppLinePlot({
    super.key,
    required this.points,
    required this.foreground,
    required this.surface,
    required this.unit,
    required this.precision,
    this.scrollKey,
  });
  final List<AppChartPoint> points;
  final Color foreground;
  final Color surface;
  final String unit;
  final int precision;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return AppChartEmpty(foreground: foreground);
    final maxY = math.max(0.0, points.map((p) => p.value).reduce(math.max));
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: points
          .map(
            (p) =>
                '${p.label}: ${AppFormatters.number(p.value, precision: precision)} $unit',
          )
          .join('; '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 164,
          child: _ChartViewport(
            foreground: foreground,
            peak: maxY,
            contentWidth: points.length * 56.0,
            scrollKey: scrollKey,
            scrollable: scrollKey != null,
            builder: (width) {
              Widget plot(double width) => SizedBox(
                width: width,
                child: LineChart(
                  duration: AppMotion.durationFor(context, AppMotion.standard),
                  LineChartData(
                    minX: 0,
                    maxX: math.max(1, points.length - 1).toDouble(),
                    minY: 0,
                    maxY: AppChartStyle.limit(maxY),
                    borderData: FlBorderData(show: false),
                    gridData: AppChartStyle.grid(foreground, maxY),
                    titlesData: AppChartStyle.titles(),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => surface,
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipItems: (spots) => spots
                            .map(
                              (spot) => LineTooltipItem(
                                '${points[spot.x.toInt()].label}\n${AppFormatters.number(spot.y, precision: precision)} $unit',
                                text.bodySmall!.copyWith(color: foreground),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < points.length; i++)
                            FlSpot(i.toDouble(), points[i].value),
                        ],
                        color: foreground,
                        barWidth: 3,
                        isCurved: false,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: foreground.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                  ),
                ),
              );
              return plot(width);
            },
          ),
        ),
      ),
    );
  }
}

class AppBarPlot extends StatelessWidget {
  const AppBarPlot({
    super.key,
    required this.points,
    required this.foreground,
    required this.surface,
    required this.unit,
    required this.precision,
    this.scrollKey,
  });
  final List<AppChartPoint> points;
  final Color foreground;
  final Color surface;
  final String unit;
  final int precision;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return AppChartEmpty(foreground: foreground);
    final maxY = math.max(0.0, points.map((p) => p.value).reduce(math.max));
    final text = Theme.of(context).textTheme;
    final labelHeight = MediaQuery.textScalerOf(context).scale(30);
    return Semantics(
      label: points
          .map(
            (p) =>
                '${p.label}: $unit ${AppFormatters.number(p.value, precision: precision)}',
          )
          .join('; '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 164 + labelHeight,
          child: _ChartViewport(
            foreground: foreground,
            peak: maxY,
            bottomInset: labelHeight,
            contentWidth:
                points.length * MediaQuery.textScalerOf(context).scale(76),
            scrollable: true,
            scrollKey: scrollKey,
            builder: (width) => SizedBox(
              width: width,
              child: BarChart(
                duration: AppMotion.durationFor(context, AppMotion.standard),
                BarChartData(
                  minY: 0,
                  maxY: AppChartStyle.limit(maxY),
                  borderData: FlBorderData(show: false),
                  gridData: AppChartStyle.grid(foreground, maxY),
                  titlesData: AppChartStyle.titles().copyWith(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: labelHeight,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= points.length)
                            return const SizedBox.shrink();
                          return SideTitleWidget(
                            meta: meta,
                            fitInside: SideTitleFitInsideData.fromTitleMeta(
                              meta,
                            ),
                            child: Text(
                              points[index].label,
                              style: text.labelSmall?.copyWith(
                                color: foreground,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => surface,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          BarTooltipItem(
                            '${points[group.x].label}\n$unit ${AppFormatters.number(rod.toY, precision: precision)}',
                            text.bodySmall!.copyWith(color: foreground),
                          ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < points.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: points[i].value,
                            color: foreground,
                            width: 18,
                            borderRadius: BorderRadius.circular(AppRadii.xs),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared drawing rules keep chart axes and visual weight consistent.
abstract final class AppChartStyle {
  static double limit(double peak) => peak > 0 ? peak * 1.2 : 1;

  static FlGridData grid(Color color, double peak) => FlGridData(
    drawVerticalLine: false,
    horizontalInterval: limit(peak) / 4,
    getDrawingHorizontalLine: (_) =>
        FlLine(color: color.withValues(alpha: 0.12), strokeWidth: 1),
  );

  static FlTitlesData titles() => const FlTitlesData(
    topTitles: AxisTitles(),
    rightTitles: AxisTitles(),
    bottomTitles: AxisTitles(),
    leftTitles: AxisTitles(),
  );

  static String axisLabel(double value, double peak) {
    if (value.abs() >= 10000)
      return NumberFormat.compact(
        locale: Get.locale?.toLanguageTag(),
      ).format(value);
    final precision = peak <= 0
        ? 2
        : (2 - math.log(peak) / math.ln10).ceil().clamp(0, 12);
    return AppFormatters.number(value, precision: precision);
  }
}

/// Keep the scale visible while users pan through long histories.
class _ChartViewport extends StatelessWidget {
  const _ChartViewport({
    required this.foreground,
    required this.peak,
    required this.contentWidth,
    required this.scrollable,
    required this.builder,
    this.scrollKey,
    this.bottomInset = 0,
  });
  final Color foreground;
  final double peak;
  final double contentWidth;
  final bool scrollable;
  final double bottomInset;
  final Key? scrollKey;
  final Widget Function(double width) builder;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: MediaQuery.textScalerOf(context).scale(42),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset, right: AppSpacing.sm),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 4; i >= 0; i--)
                Text(
                  AppChartStyle.axisLabel(
                    AppChartStyle.limit(peak) * i / 4,
                    peak,
                  ),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: foreground),
                ),
            ],
          ),
        ),
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (!scrollable) return builder(constraints.maxWidth);
            return SingleChildScrollView(
              key: scrollKey,
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: builder(math.max(contentWidth, constraints.maxWidth)),
            );
          },
        ),
      ),
    ],
  );
}

class AppChartEmpty extends StatelessWidget {
  const AppChartEmpty({
    super.key,
    required this.foreground,
    this.message = 'Not enough data',
  });
  final Color foreground;
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: TrText(
      message,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: foreground),
    ),
  );
}

/// Comparison and service bars share the charts' rounded, low-contrast track.
class AppChartProgress extends StatelessWidget {
  const AppChartProgress({
    super.key,
    required this.value,
    required this.foreground,
  });
  final double value;
  final Color foreground;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: LinearProgressIndicator(
        value: value.isFinite ? value.clamp(0, 1) : 0,
        minHeight: AppSpacing.sm,
        color: foreground,
        backgroundColor: foreground.withValues(alpha: 0.1),
      ),
    ),
  );
}

class AppChartDateRange extends StatelessWidget {
  const AppChartDateRange({super.key, required this.first, required this.last});
  final String first;
  final String last;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.lg,
    runSpacing: AppSpacing.xs,
    children: [Text(first), if (last != first) Text('→ $last')],
  );
}

class AppDonutPlot extends StatelessWidget {
  const AppDonutPlot({
    super.key,
    required this.points,
    required this.colors,
    required this.foreground,
    required this.unit,
    required this.precision,
  });
  final List<AppChartPoint> points;
  final List<Color> colors;
  final Color foreground;
  final String unit;
  final int precision;

  @override
  Widget build(BuildContext context) {
    final values = points.where((point) => point.value > 0).toList();
    final total = values.fold(0.0, (sum, point) => sum + point.value);
    if (total <= 0) return AppChartEmpty(foreground: foreground);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: 180,
            child: LayoutBuilder(
              builder: (context, constraints) => PieChart(
                duration: AppMotion.durationFor(context, AppMotion.standard),
                PieChartData(
                  centerSpaceRadius: math.min(46, constraints.maxWidth * 0.18),
                  sectionsSpace: 3,
                  sections: [
                    for (var i = 0; i < values.length; i++)
                      PieChartSectionData(
                        value: values[i].value,
                        color: colors[i % colors.length],
                        radius: math.min(34, constraints.maxWidth * 0.14),
                        showTitle: false,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < values.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i < values.length - 1 ? AppSpacing.sm : 0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors[i % colors.length],
                      shape: BoxShape.circle,
                      border: Border.all(color: foreground, width: 1),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${values[i].label.tx} · ${AppFormatters.number(values[i].value / total * 100, precision: 1)}%\n$unit ${AppFormatters.number(values[i].value, precision: precision)}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
