import 'package:flutter/material.dart';

import '../localization/localized_text.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../models/fuel_log_entry.dart';
import '../design_system/components/app_home_widgets.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../utils/formatters.dart';

class FuelStationReportView extends GetView<FuelController> {
  const FuelStationReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final bikeController = Get.find<BikeController>();
    final settingsController = Get.find<SettingsController>();

    return Scaffold(
      appBar: AppBar(
        title: const TrText('Fuel Station Report'),
        actions: [
          IconButton(
            tooltip: 'How this report works'.tx,
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showReportInfo(context),
          ),
        ],
      ),
      body: Obx(() {
        final bike = bikeController.activeBike;
        final entries = controller.entries;
        final currency = settingsController.settings.value.currencySymbol;
        final precision = settingsController.settings.value.decimalPrecision;
        final fuelUnit = _fuelUnitLabel(bike?.fuelUnit);
        final distanceUnit = _distanceUnitLabel(bike?.distanceUnit);
        final mileageUnit = '$distanceUnit/$fuelUnit';

        if (bike == null) {
          return const Center(
            child: TrText('Select a bike to view station report.'),
          );
        }

        if (entries.isEmpty) {
          return const Center(
            child: TrText('No fuel logs available for station report.'),
          );
        }

        final reportRows = _buildReportRows(entries);
        if (reportRows.isEmpty) {
          return const Center(
            child: TrText('No station names found in fuel entries.'),
          );
        }

        final mostUsed = reportRows.reduce(
          (a, b) => a.refills >= b.refills ? a : b,
        );
        final highestSpend = reportRows.reduce(
          (a, b) => a.totalCost >= b.totalCost ? a : b,
        );
        final bestMileage = reportRows
            .where((item) => item.averageMileage != null)
            .fold<_StationReportRow?>(null, (best, current) {
              if (best == null) return current;
              return (current.averageMileage ?? 0) > (best.averageMileage ?? 0)
                  ? current
                  : best;
            });
        final maxCost = reportRows
            .map((item) => item.totalCost)
            .reduce((a, b) => a > b ? a : b);

        final palette = appPaletteOf(context);
        final text = Theme.of(context).textTheme;
        final highlights = [
          (
            'Stations',
            reportRows.length.toString(),
            Icons.local_gas_station_rounded,
            palette.fuelSurface,
            palette.fuelForeground,
          ),
          (
            'Most Used',
            mostUsed.station,
            Icons.repeat_rounded,
            palette.analyticsSurface,
            palette.analyticsForeground,
          ),
          (
            'Highest Spend',
            highestSpend.station,
            Icons.payments_rounded,
            palette.expenseSurface,
            palette.expenseForeground,
          ),
          if (bestMileage != null)
            (
              'Best Avg Mileage',
              bestMileage.station,
              Icons.speed_rounded,
              palette.heroBackground,
              palette.heroForeground,
            ),
        ];

        return ListView(
          key: const PageStorageKey('station-report-scroll'),
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            const AppSectionHeader(title: 'Overview'),
            const SizedBox(height: AppSpacing.xxl),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 600 ? 4 : 2;
                final width = (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
                return Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final item in highlights)
                      SizedBox(width: width, child: AppMetricCard(
                        label: item.$1,
                        value: item.$2,
                        icon: item.$3,
                        surface: item.$4,
                        foreground: item.$5,
                        labelMaxLines: 2,
                        valueMaxLines: 3,
                      )),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xxl),
            const AppSectionHeader(title: 'Stations'),
            const SizedBox(height: AppSpacing.md),
            for (final row in reportRows)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppSurface(
                  backgroundIcon: Icons.local_gas_station_rounded,
                  iconColor: palette.fuelForeground,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppIconBadge(
                            icon: Icons.local_gas_station_rounded,
                            surface: palette.fuelSurface,
                            foreground: palette.fuelForeground,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.station,
                                  style: text.titleMedium?.copyWith(
                                    color: palette.primaryText,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                TrText(
                                  'Last refill: ${AppFormatters.date(row.lastRefill)}',
                                  style: text.bodySmall?.copyWith(
                                    color: palette.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      LinearProgressIndicator(
                        value: maxCost <= 0 ? 0 : row.totalCost / maxCost,
                        minHeight: AppSpacing.sm,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        color: palette.expenseForeground,
                        backgroundColor: palette.expenseSurface,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _metricChip(
                            context,
                            'Refills',
                            row.refills.toString(),
                          ),
                          _metricChip(
                            context,
                            'Fuel',
                            '${AppFormatters.number(row.totalFuel, precision: precision)} $fuelUnit',
                          ),
                          _metricChip(
                            context,
                            'Cost',
                            '$currency ${AppFormatters.number(row.totalCost, precision: precision)}',
                          ),
                          _metricChip(
                            context,
                            'Avg Price/$fuelUnit',
                            '$currency ${AppFormatters.number(row.averagePricePerUnit, precision: precision)}',
                          ),
                          if (row.totalDistance > 0)
                            _metricChip(
                              context,
                              'Distance',
                              '${AppFormatters.number(row.totalDistance, precision: precision)} $distanceUnit',
                            ),
                          _metricChip(
                            context,
                            'Avg Mileage',
                            row.averageMileage == null
                                ? 'N/A'
                                : '${AppFormatters.number(row.averageMileage!, precision: precision)} $mileageUnit',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  List<_StationReportRow> _buildReportRows(List<FuelLogEntry> entries) {
    final grouped = <String, List<FuelLogEntry>>{};
    for (final entry in entries) {
      final station = entry.stationName?.trim();
      if (station == null || station.isEmpty) {
        continue;
      }
      grouped.putIfAbsent(station, () => <FuelLogEntry>[]).add(entry);
    }

    final rows = grouped.entries.map((group) {
      final logs = group.value..sort((a, b) => a.date.compareTo(b.date));
      final refills = logs.length;
      final totalFuel = logs.fold(0.0, (sum, e) => sum + e.fuelQuantity);
      final totalCost = logs.fold(0.0, (sum, e) => sum + e.totalCost);
      final totalDistance = logs.fold(
        0.0,
        (sum, e) => sum + (e.tripDistance ?? 0),
      );
      final mileageValues = logs
          .where((e) => e.mileage != null && e.mileage! > 0)
          .map((e) => e.mileage!)
          .toList();
      final averageMileage = mileageValues.isEmpty
          ? null
          : mileageValues.reduce((a, b) => a + b) / mileageValues.length;
      final avgPricePerUnit = totalFuel > 0 ? totalCost / totalFuel : 0.0;
      final lastRefill = logs.last.date;

      return _StationReportRow(
        station: group.key,
        refills: refills,
        totalFuel: totalFuel,
        totalCost: totalCost,
        totalDistance: totalDistance,
        averageMileage: averageMileage,
        averagePricePerUnit: avgPricePerUnit,
        lastRefill: lastRefill,
      );
    }).toList();

    rows.sort((a, b) => b.totalCost.compareTo(a.totalCost));
    return rows;
  }

  Widget _metricChip(BuildContext context, String label, String value) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    return AppSurface(
      color: palette.elevatedSurface,
      radius: AppRadii.md,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TrText(
            label,
            style: text.labelMedium?.copyWith(color: palette.secondaryText),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: text.titleSmall?.copyWith(
              color: palette.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) {
    return unit == DistanceUnit.miles ? 'Miles' : 'KM';
  }

  String _fuelUnitLabel(FuelUnit? unit) {
    return unit == FuelUnit.gallons ? 'Gallons' : 'Liters';
  }

  void _showReportInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              AppSpacing.xxl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppPageHeader(
                  title: 'How Station Report Is Calculated',
                  icon: Icons.local_gas_station_rounded,
                ),
                const SizedBox(height: 10),
                TrText(
                  'Each station groups entries by Station Name from fuel logs of the active bike only.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                TrText(
                  'Metrics',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                TrText(
                  'Refills: Number of entries for that station.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TrText(
                  'Fuel: Sum of Fuel Quantity across that station.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TrText(
                  'Cost: Sum of Total Cost across that station.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TrText(
                  'Avg Price/Unit: Total Cost / Total Fuel.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TrText(
                  'Distance: Sum of Trip Distance where available.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TrText(
                  'Avg Mileage: Average of valid mileage values for that station.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TrText(
                  'Last Refill: Latest date among entries for that station.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                TrText(
                  'Stations are sorted by total spend (highest first).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StationReportRow {
  const _StationReportRow({
    required this.station,
    required this.refills,
    required this.totalFuel,
    required this.totalCost,
    required this.totalDistance,
    required this.averageMileage,
    required this.averagePricePerUnit,
    required this.lastRefill,
  });

  final String station;
  final int refills;
  final double totalFuel;
  final double totalCost;
  final double totalDistance;
  final double? averageMileage;
  final double averagePricePerUnit;
  final DateTime lastRefill;
}
