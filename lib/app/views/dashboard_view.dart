import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../localization/localized_text.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/components/app_home_widgets.dart';
import '../design_system/components/app_chart.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/components/app_detail_page.dart';
import '../design_system/components/app_equal_height_grid.dart';
import '../design_system/tokens/app_metrics.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/app_tips_database.dart';
import '../models/fuel_log_entry.dart';
import '../utils/formatters.dart';
import 'fuel_station_report_view.dart';
import 'tips_view.dart';
import 'widgets/summary_card.dart';

const double _dashboardSectionSpacing = AppSpacing.sectionGap;
const double _dashboardSubsectionSpacing = AppSpacing.contentGap;
const double _summaryGridSpacing = AppSpacing.gridGap;
const double _summarySingleColumnBreakpoint = 320;
const double _summaryTripleColumnBreakpoint = 900;

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final fuelController = Get.find<FuelController>();
    final bikeController = Get.find<BikeController>();
    final settingsController = Get.find<SettingsController>();

    return Obx(() {
      final palette = appPaletteOf(context);
      final viewportWidth =
          MediaQuery.of(context).size.width - (AppSpacing.screenPadding * 2);
      final summaryCrossAxisCount =
          viewportWidth >= _summaryTripleColumnBreakpoint
          ? 3
          : viewportWidth < _summarySingleColumnBreakpoint
          ? 1
          : 2;
      final currency = settingsController.settings.value.currencySymbol;
      final precision = settingsController.settings.value.decimalPrecision;
      final activeBike = bikeController.activeBike;
      final distanceUnit = _distanceUnitLabel(activeBike?.distanceUnit);
      final fuelUnit = _fuelUnitLabel(activeBike?.fuelUnit);
      final mileageUnit = '${distanceUnit.tx}/${fuelUnit.tx}';
      final costPerDistanceUnit = '$currency/${distanceUnit.tx}';
      final sortedEntries = [...fuelController.entries]
        ..sort((a, b) => a.date.compareTo(b.date));

      final mileageEntries = sortedEntries
          .where((entry) => (entry.mileage ?? 0) > 0)
          .toList();
      final mileageSpots = List<FlSpot>.generate(
        mileageEntries.length,
        (index) => FlSpot(index.toDouble(), mileageEntries[index].mileage!),
      );

      final quantityEntries = sortedEntries
          .where((entry) => entry.fuelQuantity > 0)
          .toList();
      final quantitySpots = List<FlSpot>.generate(
        quantityEntries.length,
        (index) =>
            FlSpot(index.toDouble(), quantityEntries[index].fuelQuantity),
      );

      final costPerDistanceEntries = sortedEntries
          .where((entry) => (entry.costPerDistance ?? 0) > 0)
          .toList();
      final costPerDistanceSpots = List<FlSpot>.generate(
        costPerDistanceEntries.length,
        (index) => FlSpot(
          index.toDouble(),
          costPerDistanceEntries[index].costPerDistance!,
        ),
      );

      final monthlyExpense = <DateTime, double>{};
      for (final entry in sortedEntries) {
        final month = DateTime(entry.date.year, entry.date.month);
        monthlyExpense[month] = (monthlyExpense[month] ?? 0) + entry.totalCost;
      }
      final expenseMonths = monthlyExpense.keys.toList()..sort();
      final fuelTypeCostMap = <String, double>{};
      for (final entry in sortedEntries) {
        final type = entry.fuelType?.name.toUpperCase() ?? 'UNKNOWN';
        fuelTypeCostMap[type] = (fuelTypeCostMap[type] ?? 0) + entry.totalCost;
      }
      final stationSnapshots = _buildStationSnapshots(sortedEntries);
      final tipOfTheDay = _tipOfTheDay();
      final performanceCards = <Widget>[
        SummaryCard(
          title: 'Average Mileage',
          value:
              '${AppFormatters.number(controller.averageMileage, precision: precision)} $mileageUnit',
          onInfoTap: () => _showCardInfo(
            context,
            title: 'Average Mileage',
            description:
                'Average of all valid mileage values from fuel entries after the first one.',
            formula:
                'Mileage per entry = Trip Distance / Fuel Quantity\nAverage Mileage = Sum of valid mileages / Number of valid mileage entries',
          ),
        ),
        SummaryCard(
          title: 'Latest Mileage',
          value:
              '${AppFormatters.number(controller.latestMileage, precision: precision)} $mileageUnit',
          onInfoTap: () => _showCardInfo(
            context,
            title: 'Latest Mileage',
            description:
                'Mileage value from your most recent fuel entry that has a valid trip calculation.',
            formula: 'Latest Mileage = Mileage of most recent valid fuel log',
          ),
        ),
        SummaryCard(
          title: 'Total Distance',
          value:
              '${AppFormatters.number(controller.totalDistance, precision: precision)} $distanceUnit',
        ),
        SummaryCard(
          title: 'Fuel Consumed',
          value:
              '${AppFormatters.number(controller.totalFuelConsumed, precision: precision)} $fuelUnit',
        ),
        SummaryCard(
          title: 'Total Refills',
          value: controller.totalRefills.toString(),
        ),
        SummaryCard(
          title: 'Best / Worst',
          value:
              '${AppFormatters.number(controller.bestMileage, precision: precision)} / ${AppFormatters.number(controller.worstMileage, precision: precision)} $mileageUnit',
        ),
      ];

      final costCards = <Widget>[
        SummaryCard(
          title: 'Fuel Cost',
          value:
              '$currency ${AppFormatters.number(controller.totalFuelCost, precision: precision)}',
        ),
        SummaryCard(
          title: 'This Month',
          value:
              '$currency ${AppFormatters.number(controller.thisMonthExpense, precision: precision)}',
        ),
        SummaryCard(
          title: 'Avg Refill Cost',
          value:
              '$currency ${AppFormatters.number(controller.averageRefillCost, precision: precision)}',
        ),
        SummaryCard(
          title: 'Avg Cost / Distance',
          value:
              '$costPerDistanceUnit ${AppFormatters.number(controller.averageCostPerDistance, precision: precision)}',
          onInfoTap: () => _showCardInfo(
            context,
            title: 'Average Cost per Distance',
            description:
                'Average fuel spending for each distance unit across valid entries.',
            formula:
                'Cost per distance (entry) = Total Cost / Trip Distance\nAverage = Sum of valid cost-per-distance values / Count',
          ),
        ),
        SummaryCard(
          title: 'Last 30 Days',
          value:
              '$currency ${AppFormatters.number(controller.last30DaysExpense, precision: precision)}',
          onInfoTap: () => _showCardInfo(
            context,
            title: 'Last 30 Days Expense',
            description:
                'Total fuel spending from entries in the most recent 30-day window.',
            formula:
                'Last 30 Days Expense = Sum of Total Cost for entries in last 30 days',
          ),
        ),
        SummaryCard(
          title: '30D Change',
          value:
              '${AppFormatters.number(controller.last30DaysExpenseChangePercent, precision: precision)}%',
          subtitle: 'vs previous 30 days',
          onInfoTap: () => _showCardInfo(
            context,
            title: '30-Day Change',
            description:
                'Compares current 30-day fuel expense against the previous 30-day period.',
            formula:
                'Change % = ((Current 30D Expense - Previous 30D Expense) / Previous 30D Expense) x 100',
          ),
        ),
      ];

      final fuelProfileCards = <Widget>[
        SummaryCard(
          title: 'Fuel Consumed',
          value:
              '${AppFormatters.number(controller.totalFuelConsumed, precision: precision)} $fuelUnit',
        ),
        SummaryCard(
          title: 'Avg Trip Distance',
          value:
              '${AppFormatters.number(controller.averageTripDistance, precision: precision)} $distanceUnit',
        ),
      ];

      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: AppMotion.durationFor(context, AppMotion.large),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        ),
        child: ListView(
          key: const PageStorageKey('insights-scroll'),
          padding: AppInsets.tabPage,
          children: [
            if (fuelController.shouldShowRefillReminder)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                child: AppSurface(
                  padding: AppInsets.notice,
                  color: palette.warningSurface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        'Refill Reminder',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: palette.warningForeground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.labelGap),
                      TrText(
                        'Your refill interval threshold has been crossed.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.warningForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            _buildSegmentTitle(context, 'Performance'),
            const SizedBox(height: _dashboardSubsectionSpacing),
            _buildSummarySegment(
              crossAxisCount: summaryCrossAxisCount,
              cards: performanceCards,
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            _buildLineChartSection(
              context: context,
              title: 'Mileage Trend',
              spots: mileageSpots,
              sourceEntries: mileageEntries,
              yAxisTitle: 'Mileage',
              color: palette.analyticsForeground,
              surface: palette.analyticsSurface,
              unit: mileageUnit,
              precision: precision,
              infoDescription:
                  'Shows mileage per refill over time to highlight efficiency trends.',
              infoFormula:
                  'Mileage per entry = Trip Distance / Fuel Quantity\nEach point = one valid fuel log ordered by date',
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            _buildSegmentTitle(context, 'Cost & Spending'),
            const SizedBox(height: _dashboardSubsectionSpacing),
            _buildSummarySegment(
              crossAxisCount: summaryCrossAxisCount,
              cards: costCards,
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            AppChartCard(
              title: 'Monthly Expense',
              icon: Icons.bar_chart_rounded,
              surface: palette.expenseSurface,
              foreground: palette.expenseForeground,
              value:
                  '$currency ${AppFormatters.number(controller.totalFuelCost, precision: precision)}',
              subtitle: 'Total Fuel Cost',
              onInfoTap: () => _showCardInfo(
                context,
                title: 'Monthly Expense',
                description:
                    'Shows how much you spend on fuel each month based on your logged entries.',
                formula:
                    'Monthly Expense = Sum of Total Cost for all entries in that month',
              ),
              child: AppBarPlot(
                points: [
                  for (final month in expenseMonths)
                    AppChartPoint(
                      DateFormat.yMMM(
                        Get.locale?.toLanguageTag(),
                      ).format(month),
                      monthlyExpense[month]!,
                    ),
                ],
                foreground: palette.expenseForeground,
                surface: palette.expenseSurface,
                unit: currency,
                precision: precision,
                scrollKey: const PageStorageKey('monthly-expense-scroll'),
              ),
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            _buildLineChartSection(
              context: context,
              title: 'Cost Per Distance Trend',
              spots: costPerDistanceSpots,
              sourceEntries: costPerDistanceEntries,
              yAxisTitle: 'Cost/Dist',
              color: palette.expenseForeground,
              surface: palette.expenseSurface,
              unit: costPerDistanceUnit,
              precision: precision,
              infoDescription:
                  'Shows fuel cost efficiency over time as cost per distance unit.',
              infoFormula:
                  'Cost per distance (entry) = Total Cost / Trip Distance\nEach point = one valid fuel log ordered by date',
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            _buildSegmentTitle(context, 'Fuel Profile'),
            const SizedBox(height: _dashboardSubsectionSpacing),
            _buildSummarySegment(
              crossAxisCount: summaryCrossAxisCount,
              cards: fuelProfileCards,
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            _buildLineChartSection(
              context: context,
              title: 'Fuel Quantity Trend',
              spots: quantitySpots,
              sourceEntries: quantityEntries,
              yAxisTitle: 'Fuel Qty',
              color: palette.fuelForeground,
              surface: palette.fuelSurface,
              unit: fuelUnit,
              precision: precision,
              infoDescription:
                  'Shows how much fuel is filled on each logged refill over time.',
              infoFormula:
                  'Each point = Fuel Quantity value from one fuel entry, ordered by date',
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            AppChartCard(
              title: 'Fuel Type Cost Split',
              icon: Icons.donut_small_rounded,
              surface: palette.fuelSurface,
              foreground: palette.fuelForeground,
              value:
                  '$currency ${AppFormatters.number(controller.totalFuelCost, precision: precision)}',
              subtitle: 'Total Fuel Cost',
              onInfoTap: () => _showCardInfo(
                context,
                title: 'Fuel Type Cost Split',
                description:
                    'Shows the share of total fuel spending by fuel type.',
                formula:
                    'Type Share % = (Total Cost for Fuel Type / Total Fuel Cost) x 100',
              ),
              child: AppDonutPlot(
                points:
                    (fuelTypeCostMap.entries.toList()
                          ..sort((a, b) => b.value.compareTo(a.value)))
                        .map((entry) => AppChartPoint(entry.key, entry.value))
                        .toList(),
                colors: [
                  palette.fuelForeground,
                  palette.analyticsForeground,
                  palette.expenseForeground,
                  palette.maintenanceForeground,
                  palette.accentForeground,
                  palette.warning,
                ],
                foreground: palette.fuelForeground,
                unit: currency,
                precision: precision,
              ),
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            const AppSectionHeader(title: 'Fuel Station Snapshot'),
            const SizedBox(height: _dashboardSubsectionSpacing),
            InkWell(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const FuelStationReportView(),
                  ),
                );
              },
              child: AppSurface(
                backgroundIcon: Icons.local_gas_station_rounded,
                iconColor: palette.fuelForeground,

                child: stationSnapshots.isEmpty
                    ? const TrText('No station-based entries yet.')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TrText(
                            'Top stations by total spend',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ...stationSnapshots
                              .take(3)
                              .map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TrText(
                                          item.station,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      TrText(
                                        '${item.refills} refills',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      TrText(
                                        '$currency ${AppFormatters.number(item.totalCost, precision: precision)}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          TrText(
                            'Most used station: ${stationSnapshots.first.station}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: _dashboardSectionSpacing),
            const AppSectionHeader(title: 'Tip of the Day'),
            const SizedBox(height: _dashboardSubsectionSpacing),
            InkWell(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              onTap: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const TipsView()));
              },
              child: AppSurface(
                backgroundIcon: Icons.lightbulb_outline_rounded,
                iconColor: palette.maintenanceForeground,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(
                      tipOfTheDay.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TrText(
                      tipOfTheDay.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSummarySegment({
    required int crossAxisCount,
    required List<Widget> cards,
  }) {
    return AppEqualHeightGrid(
      crossAxisCount: crossAxisCount,
      spacing: _summaryGridSpacing,
      runSpacing: _summaryGridSpacing,
      children: cards,
    );
  }

  void _showCardInfo(
    BuildContext context, {
    required String title,
    required String description,
    required String formula,
  }) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => AppDetailPage(
          title: title,
          child: AppSurface(
            backgroundIcon: Icons.insights_rounded,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                TrText(
                  'How this metric is derived',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                TrText(formula, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentTitle(BuildContext context, String title) {
    return AppSectionHeader(title: title);
  }

  Widget _buildLineChartSection({
    required BuildContext context,
    required String title,
    required List<FlSpot> spots,
    required List<FuelLogEntry> sourceEntries,
    required String yAxisTitle,
    required Color color,
    required Color surface,
    required String unit,
    required int precision,
    required String infoDescription,
    required String infoFormula,
  }) {
    return AppChartCard(
      title: title,
      icon: Icons.show_chart_rounded,
      surface: surface,
      foreground: color,
      value:
          '${spots.isEmpty ? '—' : AppFormatters.number(spots.last.y, precision: precision)} ${unit.tx}',
      onInfoTap: () => _showCardInfo(
        context,
        title: title,
        description: infoDescription,
        formula: infoFormula,
      ),
      footer: sourceEntries.isEmpty
          ? null
          : AppChartDateRange(
              first: AppFormatters.date(sourceEntries.first.date),
              last: AppFormatters.date(sourceEntries.last.date),
            ),
      child: AppLinePlot(
        points: [
          for (var index = 0; index < spots.length; index++)
            AppChartPoint(
              AppFormatters.date(sourceEntries[index].date),
              spots[index].y,
            ),
        ],
        foreground: color,
        surface: surface,
        unit: unit.tx,
        precision: precision,
        scrollKey: PageStorageKey('trend-scroll-$yAxisTitle'),
      ),
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) {
    return unit == DistanceUnit.miles ? 'Miles' : 'KM';
  }

  String _fuelUnitLabel(FuelUnit? unit) {
    return unit == FuelUnit.gallons ? 'Gallons' : 'Liters';
  }

  List<_StationSnapshot> _buildStationSnapshots(List<FuelLogEntry> entries) {
    final grouped = <String, List<FuelLogEntry>>{};
    for (final entry in entries) {
      final station = entry.stationName?.trim() ?? '';
      if (station.isEmpty) continue;
      grouped.putIfAbsent(station, () => <FuelLogEntry>[]).add(entry);
    }

    final rows = grouped.entries.map((group) {
      final logs = group.value;
      return _StationSnapshot(
        station: group.key,
        refills: logs.length,
        totalCost: logs.fold(0.0, (sum, item) => sum + item.totalCost),
      );
    }).toList();

    rows.sort((a, b) => b.totalCost.compareTo(a.totalCost));
    return rows;
  }

  AppTip _tipOfTheDay() {
    final allTips = [
      ...AppTipsDatabase.fuelTips,
      ...AppTipsDatabase.maintenanceTips,
    ];
    if (allTips.isEmpty) {
      return const AppTip(
        title: 'No tips available',
        description: 'Tips database is empty.',
      );
    }

    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % allTips.length;
    return allTips[index];
  }
}

class _StationSnapshot {
  const _StationSnapshot({
    required this.station,
    required this.refills,
    required this.totalCost,
  });

  final String station;
  final int refills;
  final double totalCost;
}
