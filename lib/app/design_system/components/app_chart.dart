import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../localization/localized_text.dart';
import '../../utils/formatters.dart';
import '../tokens/app_metrics.dart';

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
    this.line,
    this.scrollKey,
  });
  final List<AppChartPoint> points;
  final Color foreground;

  /// Colour of the plotted line. Text and grid stay in [foreground].
  final Color? line;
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
                        color: line ?? foreground,
                        barWidth: 3,
                        isCurved: false,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: (line ?? foreground).withValues(alpha: 0.08),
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
    if (value.abs() >= 10000) {
      return NumberFormat.compact(
        locale: Get.locale?.toLanguageTag(),
      ).format(value);
    }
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
  });
  final Color foreground;
  final double peak;
  final double contentWidth;
  final bool scrollable;
  final Key? scrollKey;
  final Widget Function(double width) builder;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: MediaQuery.textScalerOf(context).scale(42),
        child: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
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
