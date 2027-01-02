import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/fuel_math.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';

/// Refuels of the active bike grouped by station, highest spend first.
class FuelStationReportView extends StatelessWidget {
  const FuelStationReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final fuel = Get.find<FuelController>();
    final dashboard = Get.find<DashboardController>();
    return Scaffold(
      appBar: AppBar(title: const TrText('Fuel stations')),
      body: Obx(() {
        final units = Units.of(Get.find<BikeController>().activeBike);
        final settings = Get.find<SettingsController>().settings.value;
        final segments = dashboard.segments;
        final names = <String>{
          for (final entry in fuel.entries) ?entry.stationName,
        };
        final stations = [
          for (final name in names)
            () {
              final logs = fuel.entries
                  .where((entry) => entry.stationName == name)
                  .toList();
              return (
                name: name,
                refuels: logs.length,
                fuel: logs.fold(0.0, (sum, item) => sum + item.fuelQuantity),
                cost: logs.fold(0.0, (sum, item) => sum + item.totalCost),
                last: FuelMath.sorted(logs).last.date,
                mileage: FuelMath.averageMileage(
                  segments.where((item) => item.entry.stationName == name),
                ),
              );
            }(),
        ]..sort((a, b) => b.cost.compareTo(a.cost));

        if (stations.isEmpty) {
          return const PaperScroll(
            children: [
              PaperEmpty(
                message: 'Add a station name to a refuel to compare stations.',
              ),
            ],
          );
        }
        final top = stations.first.cost;
        return PaperScroll(
          storageKey: 'station-report-scroll',
          children: [
            PaperFigures(
              figures: [
                PaperFigure(
                  value: AppFormatters.count(stations.length),
                  label: 'Stations',
                ),
                PaperFigure(
                  value: units.number(
                    stations.fold(0.0, (sum, item) => sum + item.cost),
                  ),
                  unit: settings.currencySymbol,
                  label: 'Total cost',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            for (final item in stations) ...[
              const Divider(height: 1),
              PaperRow(
                title: item.name,
                subtitle: [
                  'Refuels: @count'.txParams({'count': item.refuels}),
                  if (item.fuel > 0)
                    '${AppFormatters.money(settings, item.cost / item.fuel)}/${units.fuelUnit}',
                  if (item.mileage != null) units.mileage(item.mileage!),
                  AppFormatters.date(item.last),
                ].join(' · '),
                value: AppFormatters.roughMoney(settings, item.cost),
                below: PaperShareBar(share: top <= 0 ? 0 : item.cost / top),
              ),
            ],
            const Divider(height: 1),
          ],
        );
      }),
    );
  }
}
