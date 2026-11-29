import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_home_widgets.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/bike.dart';
import '../models/maintenance_entry.dart';
import '../utils/formatters.dart';
import 'widgets/bike_form_sheet.dart';
import 'widgets/bike_selector_menu.dart';
import 'widgets/fuel_entry_form_sheet.dart';
import 'widgets/maintenance_form_sheet.dart';

/// Approved home composition: header, mileage hero, quick actions, monthly
/// overview and upcoming maintenance.
///
/// All values come from existing controllers. No calculation is re-implemented
/// here; the view only formats and groups existing data.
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

      final now = DateTime.now();
      final thisMonth = fuelController.entries
          .where(
            (entry) =>
                entry.date.year == now.year && entry.date.month == now.month,
          )
          .toList();
      final monthDistance = thisMonth.fold<double>(
        0,
        (sum, entry) => sum + (entry.tripDistance ?? 0),
      );
      final monthCost = thisMonth.fold<double>(
        0,
        (sum, entry) => sum + entry.totalCost,
      );
      final monthFuel = thisMonth.fold<double>(
        0,
        (sum, entry) => sum + entry.fuelQuantity,
      );
      final monthCostPerDistance = monthDistance > 0
          ? monthCost / monthDistance
          : 0.0;

      final latestOdometer = fuelController.entriesNewestFirst.isEmpty
          ? 0.0
          : fuelController.entriesNewestFirst.first.odometer;
      final dueEntries = maintenanceController.dueEntries(latestOdometer);
      final dueIds = dueEntries.map((entry) => entry.id).toSet();
      final upcomingEntries =
          maintenanceController.entries
              .where(
                (entry) =>
                    entry.nextDueOdometer != null && !dueIds.contains(entry.id),
              )
              .toList()
            ..sort((a, b) => a.nextDueOdometer!.compareTo(b.nextDueOdometer!));
      final maintenanceItems = <MaintenanceEntry>[
        ...dueEntries,
        ...upcomingEntries,
      ].take(3).toList();

      final width = MediaQuery.of(context).size.width;
      final metricColumns = width >= 600 ? 4 : 2;
      final availableWidth = width - (AppSpacing.screenPadding * 2);
      final metricWidth =
          (availableWidth - (AppSpacing.sm * (metricColumns - 1))) /
          metricColumns;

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
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.md,
                AppSpacing.screenPadding,
                128,
              ),
              children: [
                const SizedBox(height: AppSpacing.lg),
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
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: _buildReminderBanner(context, palette, text),
                  ),
                AppHeroCard(
                  mileage: AppFormatters.number(
                    dashboardController.averageMileage,
                    precision: precision,
                  ),
                  mileageUnit: mileageUnit,
                  totalDistance: AppFormatters.number(
                    dashboardController.totalDistance,
                    precision: precision,
                  ),
                  distanceUnit: distanceUnit,
                  refills: dashboardController.totalRefills.toString(),
                  onInfoTap: () => _showMetricInfo(context),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                AppSectionHeader(title: 'Quick Actions'.tx),
                const SizedBox(height: AppSpacing.md),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 140),
                          child: AppQuickActionCard(
                            title: 'Log Refuel'.tx,
                            caption: 'Fuel'.tx,
                            icon: Icons.local_gas_station_rounded,
                            surface: palette.fuelSurface,
                            foreground: palette.fuelForeground,
                            onTap: () => showModalBottomSheet<void>(
                              context: context,
                              showDragHandle: true,
                              isScrollControlled: true,
                              builder: (_) => const FuelEntryFormSheet(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 140),
                          child: AppQuickActionCard(
                            title: 'Record Service'.tx,
                            caption: 'Maintenance'.tx,
                            icon: Icons.build_rounded,
                            surface: palette.maintenanceSurface,
                            foreground: palette.maintenanceForeground,
                            onTap: () => showModalBottomSheet<void>(
                              context: context,
                              showDragHandle: true,
                              isScrollControlled: true,
                              builder: (_) => const MaintenanceFormSheet(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                AppSectionHeader(title: 'This Month'.tx),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _metric(
                      width: metricWidth,
                      label: 'Fuel Cost'.tx,
                      value:
                          '$currency ${AppFormatters.number(monthCost, precision: precision)}',
                      icon: Icons.payments_rounded,
                      surface: palette.expenseSurface,
                      foreground: palette.expenseForeground,
                    ),
                    _metric(
                      width: metricWidth,
                      label: 'Distance'.tx,
                      value:
                          '${AppFormatters.number(monthDistance, precision: precision)} $distanceUnit',
                      icon: Icons.route_rounded,
                      surface: palette.analyticsSurface,
                      foreground: palette.analyticsForeground,
                    ),
                    _metric(
                      width: metricWidth,
                      label: 'Fuel Consumed'.tx,
                      value:
                          '${AppFormatters.number(monthFuel, precision: precision)} $fuelUnit',
                      icon: Icons.local_gas_station_outlined,
                      surface: palette.fuelSurface,
                      foreground: palette.fuelForeground,
                    ),
                    _metric(
                      width: metricWidth,
                      label: 'Cost per Distance'.tx,
                      value:
                          '$currency/${distanceUnit.toLowerCase()} ${AppFormatters.number(monthCostPerDistance, precision: precision)}',
                      icon: Icons.savings_outlined,
                      surface: palette.accentSurface,
                      foreground: palette.accentForeground,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxxl),
                AppSectionHeader(title: 'Upcoming Maintenance'.tx),
                const SizedBox(height: AppSpacing.md),
                if (maintenanceItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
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
                            currentOdometer: latestOdometer,
                            isDue: dueIds.contains(entry.id),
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
              showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (_) => const BikeFormSheet(),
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
                await showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  builder: (_) => BikeFormSheet(bike: activeBike),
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
      padding: const EdgeInsets.all(AppSpacing.md),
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
    required double width,
    required String label,
    required String value,
    required IconData icon,
    required Color surface,
    required Color foreground,
  }) {
    return SizedBox(
      width: width,
      child: AppMetricCard(
        label: label,
        value: value,
        icon: icon,
        surface: surface,
        foreground: foreground,
      ),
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
    final statusLabel = isDue ? 'Due'.tx : 'Upcoming'.tx;
    final statusColor = isDue ? palette.error : palette.success;
    final statusIcon = isDue
        ? Icons.warning_amber_rounded
        : Icons.check_circle_outline_rounded;
    final detail = dueAt == null
        ? 'No due odometer'.tx
        : isDue
        ? '${AppFormatters.number(dueAt.abs(), precision: precision)} $distanceUnit'
        : '${AppFormatters.number(remaining.abs(), precision: precision)} $distanceUnit left';

    return AppMaintenanceTile(
      title: entry.customType ?? entry.type.label.tx,
      detail: detail,
      statusLabel: statusLabel,
      statusIcon: statusIcon,
      statusColor: statusColor,
    );
  }

  void _showMetricInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
            AppSpacing.screenPadding,
            AppSpacing.xxxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                'Average Mileage',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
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
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) =>
      unit == DistanceUnit.miles ? 'Miles'.tx : 'KM'.tx;

  String _fuelUnitLabel(FuelUnit? unit) =>
      unit == FuelUnit.gallons ? 'Gallons'.tx : 'Liters'.tx;
}
