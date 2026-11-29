import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_home_widgets.dart';
import '../design_system/components/app_home_insights.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/components/app_detail_page.dart';
import '../design_system/components/app_equal_height_grid.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/bike.dart';
import '../models/maintenance_entry.dart';
import '../utils/formatters.dart';
import 'bike_form_view.dart';
import 'widgets/bike_selector_menu.dart';
import 'fuel_entry_form_view.dart';
import 'maintenance_form_view.dart';

/// Active-bike overview with recent efficiency, fuel spending, and service
/// priorities derived by DashboardController from existing local records.
class HomeView extends StatelessWidget {
  HomeView({super.key});

  final GlobalKey _bikeSelectorKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final bikeController = Get.find<BikeController>();
    final fuelController = Get.find<FuelController>();
    final maintenanceController = Get.find<MaintenanceController>();
    final settingsController = Get.find<SettingsController>();
    final dashboardController = Get.find<DashboardController>();

    return Obx(() {
      final palette = appPaletteOf(context);
      final text = Theme.of(context).textTheme;
      final activeBike = bikeController.activeBike;
      final currency = settingsController.settings.value.currencySymbol;
      final precision = settingsController.settings.value.decimalPrecision;
      final distanceUnit = _distanceUnitLabel(activeBike?.distanceUnit);
      final fuelUnit = _fuelUnitLabel(activeBike?.fuelUnit);
      final mileageUnit = '$distanceUnit/$fuelUnit';

      final overview = dashboardController.homeOverview(
        maintenance: maintenanceController.entries,
      );
      final latestOdometer = overview.currentOdometer;
      final maintenanceItems = overview.maintenance;
      final width = MediaQuery.of(context).size.width;
      final largeText = MediaQuery.textScalerOf(context).scale(14) > 21;
      final metricColumns = width >= 600
          ? (largeText ? 2 : 4)
          : (largeText ? 1 : 2);

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.xs,
              AppSpacing.screenPadding,
              AppSpacing.sm,
            ),
            child: _buildHeader(
              context: context,
              bikeController: bikeController,
              activeBike: activeBike,
              palette: palette,
              text: text,
            ),
          ),
          Expanded(
            child: ListView(
              key: const PageStorageKey('home-scroll'),
              padding: AppInsets.tabPage,
              children: [
                AppSectionHeader(title: 'My Garage'.tx),
                const SizedBox(height: AppSpacing.xs),
                TrText(
                  'Your ride at a glance',
                  style: text.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (fuelController.shouldShowRefillReminder)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                    child: _buildReminderBanner(context, palette, text),
                  ),
                if (overview.dueCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                    child: AppSurface(
                      key: const ValueKey('home-maintenance-alert'),
                      padding: AppInsets.notice,
                      color: palette.warningSurface,
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => MaintenanceFormView(
                            entry: maintenanceItems.first,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: palette.warningForeground,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${'Maintenance'.tx} · ${'Due'.tx}: ${overview.dueCount}',
                                  style: text.titleSmall?.copyWith(
                                    color: palette.warningForeground,
                                  ),
                                ),
                                TrText(
                                  maintenanceItems.first.customType ??
                                      maintenanceItems.first.type.label,
                                  style: text.bodySmall?.copyWith(
                                    color: palette.warningForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: palette.warningForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
                AppHeroCard(
                  mileage: overview.averageMileage == null
                      ? '—'
                      : AppFormatters.number(
                          overview.averageMileage!,
                          precision: precision,
                        ),
                  mileageUnit: mileageUnit,
                  totalDistance: AppFormatters.number(
                    overview.totalDistance,
                    precision: precision,
                  ),
                  distanceUnit: distanceUnit,
                  refills: overview.refillCount.toString(),
                  onInfoTap: () => _showMetricInfo(context),
                ),
                if (overview.validMileageCount == 0) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TrText(
                    activeBike == null
                        ? 'Add a bike to start tracking your rides.'
                        : overview.refillCount == 0
                        ? 'First refill sets your odometer baseline.'
                        : 'Log two refills to start your mileage trend.',
                    style: text.bodySmall?.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ],
                if (activeBike == null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(builder: (_) => const BikeFormView()),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const TrText('Add Your First Bike'),
                  ),
                ],
                const SizedBox(height: AppSpacing.sectionGap),
                AppSectionHeader(title: 'Quick Actions'.tx),
                const SizedBox(height: AppSpacing.contentGap),
                AppEqualHeightGrid(
                  crossAxisCount: largeText ? 1 : 2,
                  children: [
                    AppQuickActionCard(
                      title: 'Log Refuel'.tx,
                      caption: 'Fuel'.tx,
                      icon: Icons.local_gas_station_rounded,
                      surface: palette.fuelSurface,
                      foreground: palette.fuelForeground,
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => activeBike == null
                              ? const BikeFormView()
                              : const FuelEntryFormView(),
                        ),
                      ),
                    ),
                    AppQuickActionCard(
                      title: 'Record Service'.tx,
                      caption: 'Maintenance'.tx,
                      icon: Icons.build_rounded,
                      surface: palette.maintenanceSurface,
                      foreground: palette.maintenanceForeground,
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => activeBike == null
                              ? const BikeFormView()
                              : const MaintenanceFormView(),
                        ),
                      ),
                    ),
                  ],
                ),
                if (overview.latestRefill != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  HomeLatestRefillCard(
                    overview: overview,
                    currency: currency,
                    distanceUnit: distanceUnit,
                    fuelUnit: fuelUnit,
                    precision: precision,
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            FuelEntryFormView(entry: overview.latestRefill),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sectionGap),
                HomeMileageTrendCard(
                  overview: overview,
                  unit: mileageUnit,
                  precision: precision,
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                AppSectionHeader(title: 'This Month'.tx),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${DateFormat.yMMMM(Get.locale?.toLanguageTag()).format(overview.month)} · ${overview.monthRefills} ${'Refills'.tx}',
                  style: text.bodySmall?.copyWith(color: palette.secondaryText),
                ),
                const SizedBox(height: AppSpacing.contentGap),
                AppEqualHeightGrid(
                  crossAxisCount: metricColumns,
                  spacing: AppSpacing.gridGap,
                  runSpacing: AppSpacing.gridGap,
                  children: [
                    _metric(
                      label: 'Fuel Cost'.tx,
                      value:
                          '$currency ${AppFormatters.number(overview.monthCost, precision: precision)}',
                      icon: Icons.payments_rounded,
                      surface: palette.expenseSurface,
                      foreground: palette.expenseForeground,
                    ),
                    _metric(
                      label: 'Distance'.tx,
                      value:
                          '${AppFormatters.number(overview.monthDistance, precision: precision)} $distanceUnit',
                      icon: Icons.route_rounded,
                      surface: palette.analyticsSurface,
                      foreground: palette.analyticsForeground,
                    ),
                    _metric(
                      label: 'Fuel Purchased'.tx,
                      value:
                          '${AppFormatters.number(overview.monthFuel, precision: precision)} $fuelUnit',
                      icon: Icons.local_gas_station_outlined,
                      surface: palette.fuelSurface,
                      foreground: palette.fuelForeground,
                    ),
                    AppMetricCard(
                      subtitle:
                          'Cost uses refills with a valid trip distance.'.tx,
                      label: 'Cost per Distance'.tx,
                      value: overview.monthCostPerDistance == null
                          ? '—'
                          : '$currency/${distanceUnit.toLowerCase()} ${AppFormatters.number(overview.monthCostPerDistance!, precision: precision)}',
                      icon: Icons.savings_outlined,
                      surface: palette.accentSurface,
                      foreground: palette.accentForeground,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                HomeFuelSpendCard(
                  overview: overview,
                  currency: currency,
                  precision: precision,
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                AppSectionHeader(title: 'Upcoming Maintenance'.tx),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${'Due'.tx}: ${overview.dueCount} · ${'Recorded Odometer'.tx}: ${latestOdometer == null ? '—' : AppFormatters.number(latestOdometer, precision: precision)} $distanceUnit',
                  style: text.bodySmall?.copyWith(color: palette.secondaryText),
                ),
                const SizedBox(height: AppSpacing.xs),
                TrText(
                  'Based on logged odometer readings.',
                  style: text.bodySmall?.copyWith(color: palette.secondaryText),
                ),
                const SizedBox(height: AppSpacing.contentGap),
                if (maintenanceItems.isEmpty)
                  Container(
                    padding: AppInsets.card,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    child: TrText(
                      'No upcoming maintenance',
                      style: text.bodyMedium?.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  )
                else
                  Column(
                    children: [
                      for (final entry in maintenanceItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _maintenanceTile(
                            context: context,
                            entry: entry,
                            currentOdometer: latestOdometer ?? 0,
                            isDue:
                                latestOdometer != null &&
                                entry.nextDueOdometer! <= latestOdometer,
                            distanceUnit: distanceUnit,
                            palette: palette,
                            precision: precision,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildHeader({
    required BuildContext context,
    required BikeController bikeController,
    required Bike? activeBike,
    required AppPalette palette,
    required TextTheme text,
  }) {
    final name = activeBike == null
        ? 'Select Bike'.tx
        : '${activeBike.name} (${activeBike.model})';

    return Row(
      children: [
        Semantics(
          label: 'My motorcycle'.tx,
          child: CircleAvatar(
            radius: 26,
            backgroundColor: palette.accentSurface,
            child: Icon(
              Icons.two_wheeler_rounded,
              color: palette.primaryAccent,
              size: 26,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                'My motorcycle',
                style: text.labelMedium?.copyWith(color: palette.secondaryText),
              ),
              InkWell(
                key: _bikeSelectorKey,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                onTap: () async {
                  final selected = await showBikeSelectorMenu(
                    context: context,
                    anchorKey: _bikeSelectorKey,
                    bikeController: bikeController,
                    activeBikeId: activeBike?.id,
                  );
                  if (selected != null) {
                    await bikeController.setActiveBike(selected);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: TrText(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleLarge?.copyWith(
                            color: palette.primaryText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.expand_more_rounded,
                        size: AppIconSize.md,
                        color: palette.primaryAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Add Bike'.tx,
          child: IconButton(
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const BikeFormView()),
              );
            },
            icon: const Icon(Icons.add_circle_outline_rounded),
            color: palette.primaryAccent,
          ),
        ),
        if (activeBike != null)
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'edit') {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => BikeFormView(bike: activeBike),
                  ),
                );
              }
              if (value == 'delete') {
                final confirmed = await confirmBikeDeletion(
                  context,
                  bikeName: activeBike.name,
                );
                if (confirmed) {
                  await bikeController.deleteBike(activeBike.id);
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: TrText('Edit Bike')),
              PopupMenuItem(value: 'delete', child: TrText('Delete Bike')),
            ],
          ),
      ],
    );
  }

  Widget _buildReminderBanner(
    BuildContext context,
    AppPalette palette,
    TextTheme text,
  ) {
    return Container(
      padding: AppInsets.notice,
      decoration: BoxDecoration(
        color: palette.analyticsSurface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_gas_station_outlined,
            color: palette.analyticsForeground,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Refill Reminder',
                  style: text.titleSmall?.copyWith(
                    color: palette.analyticsForeground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TrText(
                  'Your refill interval threshold has been crossed.',
                  style: text.bodySmall?.copyWith(
                    color: palette.analyticsForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric({
    required String label,
    required String value,
    required IconData icon,
    required Color surface,
    required Color foreground,
  }) {
    return AppMetricCard(
      label: label,
      value: value,
      icon: icon,
      surface: surface,
      foreground: foreground,
    );
  }

  Widget _maintenanceTile({
    required BuildContext context,
    required MaintenanceEntry entry,
    required double currentOdometer,
    required bool isDue,
    required String distanceUnit,
    required AppPalette palette,
    required int precision,
  }) {
    final dueAt = entry.nextDueOdometer;
    final remaining = dueAt == null ? 0.0 : dueAt - currentOdometer;
    final statusLabel = remaining < 0
        ? 'Overdue'.tx
        : isDue
        ? 'Due'.tx
        : 'Upcoming'.tx;
    final statusColor = isDue ? palette.error : palette.success;
    final statusIcon = isDue
        ? Icons.warning_amber_rounded
        : Icons.check_circle_outline_rounded;
    final detail = dueAt == null
        ? 'No due odometer'.tx
        : isDue
        ? remaining == 0
              ? '${'Due at'.tx}: ${AppFormatters.number(dueAt, precision: precision)} $distanceUnit'
              : '${'Overdue'.tx}: ${AppFormatters.number(remaining.abs(), precision: precision)} $distanceUnit'
        : '${'Remaining'.tx}: ${AppFormatters.number(remaining.abs(), precision: precision)} $distanceUnit';

    return AppMaintenanceTile(
      title: entry.customType ?? entry.type.label.tx,
      detail: detail,
      statusLabel: statusLabel,
      statusIcon: statusIcon,
      statusColor: statusColor,
      progress: dueAt != null && dueAt > entry.odometer
          ? ((currentOdometer - entry.odometer) / (dueAt - entry.odometer))
                .clamp(0, 1)
          : null,
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => MaintenanceFormView(entry: entry)),
      ),
    );
  }

  void _showMetricInfo(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => AppDetailPage(
          title: 'Average Mileage',
          child: AppSurface(
            backgroundIcon: Icons.speed_rounded,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Average of all valid mileage values from fuel entries after the first one.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                TrText(
                  'Mileage per entry = Trip Distance / Fuel Quantity\nAverage Mileage = Sum of valid mileages / Number of valid mileage entries',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) =>
      unit == DistanceUnit.miles ? 'Miles'.tx : 'KM'.tx;

  String _fuelUnitLabel(FuelUnit? unit) =>
      unit == FuelUnit.gallons ? 'Gallons'.tx : 'Liters'.tx;
}
