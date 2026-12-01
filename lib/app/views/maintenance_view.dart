import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../design_system/components/app_home_widgets.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/maintenance_entry.dart';
import '../utils/formatters.dart';
import 'maintenance_form_view.dart';

/// Maintenance overview: service health, upcoming work and history.
///
/// Due status continues to come from `MaintenanceController.dueEntries` using
/// the latest odometer from the active bike's fuel logs. Status is conveyed by
/// icon and text as well as color.
class MaintenanceView extends GetView<MaintenanceController> {
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final fuelController = Get.find<FuelController>();
    final bikeController = Get.find<BikeController>();

    return Obx(() {
      final palette = appPaletteOf(context);
      final text = Theme.of(context).textTheme;
      final entries = controller.entries;
      final sortedFuel = fuelController.entriesNewestFirst;
      final latestOdometer = sortedFuel.isEmpty
          ? 0.0
          : sortedFuel.first.odometer;
      final distanceUnit =
          bikeController.activeBike?.distanceUnit == DistanceUnit.miles
          ? 'Miles'.tx
          : 'KM'.tx;
      final precision = 2;
      final due = controller.dueEntries(latestOdometer);
      final dueIds = due.map((entry) => entry.id).toSet();

      return ListView(
        key: const PageStorageKey('maintenance-scroll'),
        padding: AppInsets.tabPage,
        children: [
          if (due.isNotEmpty)
            _HealthBanner(count: due.length, palette: palette, text: text),
          AnimatedSwitcher(
            duration: AppMotion.durationFor(context, AppMotion.standard),
            switchInCurve: AppMotion.standardCurve,
            switchOutCurve: Curves.easeInCubic,
            child: entries.isEmpty
                ? KeyedSubtree(
                    key: const ValueKey('maintenance-empty'),
                    child: _EmptyState(palette: palette, text: text),
                  )
                : KeyedSubtree(
                    key: const ValueKey('maintenance-entries'),
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.cardGap),
                        for (final entry in entries)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.cardGap,
                            ),
                            child: _serviceCard(
                              context: context,
                              entry: entry,
                              isDue: dueIds.contains(entry.id),
                              currentOdometer: latestOdometer,
                              distanceUnit: distanceUnit,
                              precision: precision,
                              palette: palette,
                              text: text,
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      );
    });
  }

  Widget _serviceCard({
    required BuildContext context,
    required MaintenanceEntry entry,
    required bool isDue,
    required double currentOdometer,
    required String distanceUnit,
    required int precision,
    required AppPalette palette,
    required TextTheme text,
  }) {
    final dueAt = entry.nextDueOdometer;
    final completed = dueAt == null;
    final statusLabel = completed
        ? 'Completed'.tx
        : isDue
        ? 'Due'.tx
        : '${AppFormatters.number(dueAt - currentOdometer, precision: precision)} $distanceUnit left';
    final statusIcon = completed
        ? Icons.check_circle_outline_rounded
        : isDue
        ? Icons.warning_amber_rounded
        : Icons.schedule_rounded;
    final statusColor = completed
        ? palette.success
        : isDue
        ? palette.error
        : palette.primaryAccent;
    final progress = !completed && dueAt > 0
        ? (currentOdometer / dueAt).clamp(0.0, 1.0)
        : null;

    final detailBuffer = StringBuffer(AppFormatters.date(entry.date));
    if (!completed) {
      detailBuffer.write(
        '  |  ${'Next due'.tx}: ${AppFormatters.number(dueAt, precision: precision)} $distanceUnit',
      );
    }
    if (entry.notes?.isNotEmpty ?? false) {
      detailBuffer.write('  |  ${'Note'.tx}: ${entry.notes}');
    }

    return Semantics(
      container: true,
      child: AppMaintenanceTile(
        title: entry.customType ?? entry.type.label.tx,
        detail: detailBuffer.toString(),
        statusLabel: statusLabel,
        statusIcon: statusIcon,
        statusColor: statusColor,
        progress: progress,
        trailing: PopupMenuButton<String>(
          position: PopupMenuPosition.under,
          onSelected: (value) async {
            if (value == 'edit') {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => MaintenanceFormView(entry: entry),
                ),
              );
            } else if (value == 'delete') {
              await controller.deleteEntry(entry.id);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: TrText('Edit')),
            PopupMenuItem(value: 'delete', child: TrText('Delete')),
          ],
        ),
      ),
    );
  }

  Widget _HealthBanner({
    required int count,
    required AppPalette palette,
    required TextTheme text,
  }) {
    return Container(
      padding: AppInsets.notice,
      decoration: BoxDecoration(
        color: palette.warningSurface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: palette.warningForeground.withValues(alpha: 0.18),
            child: Icon(
              Icons.warning_amber_rounded,
              color: palette.warningForeground,
              size: AppIconSize.md,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  '$count maintenance reminder(s)',
                  style: text.titleMedium?.copyWith(
                    color: palette.warningForeground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TrText(
                  'Your bike has crossed next due odometer.',
                  style: text.bodySmall?.copyWith(
                    color: palette.warningForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.palette, required this.text});

  final AppPalette palette;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppInsets.emptyState,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: palette.maintenanceSurface,
            child: Icon(
              Icons.build_outlined,
              color: palette.maintenanceForeground,
              size: 32,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TrText(
            'No maintenance entries yet.',
            style: text.titleMedium?.copyWith(color: palette.primaryText),
          ),
          const SizedBox(height: AppSpacing.xs),
          TrText(
            'Record a service to keep track of what your bike needs next.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: palette.secondaryText),
          ),
        ],
      ),
    );
  }
}
