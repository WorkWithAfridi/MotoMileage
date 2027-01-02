import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/fuel_math.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_chart.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';
import 'fuel_station_report_view.dart';
import 'month_recap_view.dart';
import 'tips_view.dart';
import 'widgets/app_routes.dart';

/// What the records add up to.
class InsightsView extends StatelessWidget {
  const InsightsView({super.key});

  /// One plain sentence about mileage, comparing the last three tanks with
  /// the ones before them.
  static String summary(List<TankSegment> segments, Units units) {
    if (segments.isEmpty) {
      return 'Log two full tanks in a row and your mileage appears here.'.tx;
    }
    if (segments.length < 6) {
      return 'So far your bike does @mileage.'.txParams({
        'mileage': units.mileage(FuelMath.averageMileage(segments)!),
      });
    }
    final recent = FuelMath.averageMileage(segments.skip(segments.length - 3))!;
    final before = FuelMath.averageMileage(segments.take(segments.length - 3))!;
    final change = recent / before - 1;
    final key = change > 0.04
        ? 'Your last three tanks did @mileage, better than your usual @usual.'
        : change < -0.04
        ? 'Your last three tanks did @mileage, below your usual @usual.'
        : 'Your last three tanks did @mileage, about the same as usual.';
    return key.txParams({
      'mileage': units.mileage(recent),
      'usual': units.mileage(before),
    });
  }

  @override
  Widget build(BuildContext context) {
    final bikes = Get.find<BikeController>();
    final dashboard = Get.find<DashboardController>();
    final fuel = Get.find<FuelController>();
    final settings = Get.find<SettingsController>();

    return Obx(() {
      final units = Units.of(bikes.activeBike);
      final preferences = settings.settings.value;
      final palette = appPaletteOf(context);
      final text = Theme.of(context).textTheme;
      final segments = dashboard.segments;
      final average = dashboard.averageMileage;
      final fuelCost = dashboard.fuelCostPerDistance;
      final trueCost = dashboard.trueCostPerDistance;
      final spending = dashboard.spending;
      Color costColor(CostKind kind) => switch (kind) {
        CostKind.fuel => palette.costFuel,
        CostKind.service => palette.costService,
        CostKind.other => palette.costOther,
      };
      final month = dashboard.currentFigures;
      final months = dashboard.fuelByMonth();
      final best = dashboard.bestTank;
      final priced = fuel.entries
          .where((entry) => (entry.pricePerUnit ?? 0) > 0)
          .toList();
      final perDistance = '${preferences.currencySymbol}/${units.distanceUnit}';

      return PaperScroll(
        storageKey: 'insights-scroll',
        children: [
          PaperHeader(
            title: 'Insights',
            subtitle: bikes.activeBike?.name,
            actions: [
              IconButton(
                tooltip: 'Month in review'.tx,
                onPressed: () => openPage<void>(
                  context,
                  MonthRecapView(month: dashboard.recapMonth),
                ),
                icon: const Icon(Icons.ios_share_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          PaperFigures(
            figures: [
              PaperFigure(
                value: average == null ? '—' : units.number(average, 1),
                unit: average == null ? null : units.mileageUnit,
                label: 'Average mileage',
              ),
              PaperFigure(
                value: fuelCost == null ? '—' : units.number(fuelCost, 2),
                unit: fuelCost == null ? null : perDistance,
                label: 'Fuel cost',
              ),
              PaperFigure(
                value: units.number(month.distance),
                unit: units.distanceUnit,
                label: month.month.month == dashboard.now.month
                    ? 'This month'
                    : AppFormatters.month(month.month),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(summary(segments, units), style: text.titleLarge),
          PaperSection(
            title: 'Fuel by month',
            ruled: false,
            children: [
              if (spending.isEmpty)
                const PaperEmpty(message: 'No fuel logged yet.')
              else
                PaperMonthBars(
                  bars: [
                    for (final item in months)
                      (
                        label: AppFormatters.shortMonth(item.month),
                        amount: item.amount,
                        text: units.number(item.amount),
                      ),
                  ],
                ),
            ],
          ),
          if (spending.isNotEmpty)
            PaperSection(
              title: 'Where it went',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: PaperSplitBar(
                    parts: [
                      for (final kind in CostKind.values)
                        (
                          color: costColor(kind),
                          amount: spending
                              .where((item) => item.kind == kind)
                              .fold(0.0, (sum, item) => sum + item.amount),
                        ),
                    ],
                  ),
                ),
                for (final item in spending)
                  PaperRow(
                    leading: PaperKeyDot(color: costColor(item.kind)),
                    title: item.label.tx,
                    value: AppFormatters.roughMoney(preferences, item.amount),
                  ),
                if (trueCost != null)
                  PaperRow(
                    title: 'Everything included'.tx,
                    subtitle: 'Fuel, services and other costs'.tx,
                    value: '${units.number(trueCost, 2)} $perDistance',
                  ),
              ],
            ),
          if (segments.length >= 2)
            PaperSection(
              title: 'Mileage over time',
              ruled: false,
              children: [
                AppLinePlot(
                  scrollKey: const PageStorageKey('trend-scroll-mileage'),
                  points: [
                    for (final item in segments)
                      AppChartPoint(
                        AppFormatters.dayAndMonth(item.entry.date),
                        item.mileage,
                      ),
                  ],
                  foreground: palette.primaryText,
                  surface: palette.elevatedSurface,
                  unit: units.mileageUnit,
                  precision: 1,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppChartDateRange(
                  first: AppFormatters.date(segments.first.entry.date),
                  last: AppFormatters.date(segments.last.entry.date),
                ),
                if (best != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Divider(height: 1),
                  PaperRow(
                    title: 'Best tank'.tx,
                    subtitle: [
                      AppFormatters.date(best.entry.date),
                      ?best.entry.stationName,
                    ].join(' · '),
                    value: units.mileage(best.mileage),
                  ),
                  const Divider(height: 1),
                ],
              ],
            ),
          if (priced.length >= 2)
            PaperSection(
              title: 'Fuel price',
              ruled: false,
              children: [
                AppLinePlot(
                  scrollKey: const PageStorageKey('trend-scroll-price'),
                  points: [
                    for (final item in priced)
                      AppChartPoint(
                        AppFormatters.dayAndMonth(item.date),
                        item.pricePerUnit!,
                      ),
                  ],
                  foreground: palette.primaryText,
                  line: palette.costFuel,
                  surface: palette.elevatedSurface,
                  unit: '${preferences.currencySymbol}/${units.fuelUnit}',
                  precision: 2,
                ),
              ],
            ),
          PaperSection(
            title: 'More',
            children: [
              PaperRow(
                title: 'Fuel stations'.tx,
                subtitle: 'Where you fill up and what it costs'.tx,
                onTap: () =>
                    openPage<void>(context, const FuelStationReportView()),
              ),
              PaperRow(
                title: 'Tips Library'.tx,
                onTap: () => openPage<void>(context, const TipsView()),
              ),
            ],
          ),
        ],
      );
    });
  }
}
