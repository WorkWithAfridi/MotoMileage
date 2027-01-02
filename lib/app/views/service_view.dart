import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/service_plan.dart';
import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../utils/formatters.dart';
import '../utils/service_text.dart';
import '../utils/units.dart';
import 'maintenance_form_view.dart';
import 'schedule_form_view.dart';
import 'widgets/app_routes.dart';

/// One row per job, most urgent first, with its history inside.
class ServiceView extends StatefulWidget {
  const ServiceView({super.key});

  @override
  State<ServiceView> createState() => _ServiceViewState();
}

class _ServiceViewState extends State<ServiceView> {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final bikes = Get.find<BikeController>();
    final dashboard = Get.find<DashboardController>();

    return Obx(() {
      final units = Units.of(bikes.activeBike);
      final services = dashboard.services;
      final overdue = services
          .where((item) => item.state == ServiceState.overdue)
          .length;
      final distances = [
        for (final item in services)
          if ((item.remainingDistance ?? 0) > 0) item.remainingDistance!,
      ]..sort();

      return PaperScroll(
        storageKey: 'service-scroll',
        children: [
          PaperHeader(
            title: 'Service',
            subtitle: bikes.activeBike?.name,
            actions: [
              PaperCircleButton(
                icon: Icons.add_rounded,
                tooltip: 'Log service',
                onPressed: () =>
                    openPage<void>(context, const MaintenanceFormView()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          PaperFigures(
            figures: [
              PaperFigure(
                value: AppFormatters.count(overdue),
                label: 'Overdue',
                signal: overdue > 0,
              ),
              PaperFigure(
                value: distances.isEmpty ? '—' : units.number(distances.first),
                unit: distances.isEmpty ? null : units.distanceUnit,
                label: 'To the next service',
              ),
              PaperFigure(
                value: AppFormatters.count(services.length),
                label: 'Jobs tracked',
              ),
            ],
          ),
          PaperSection(
            title: 'Jobs',
            action: TextButton(
              onPressed: () =>
                  openPage<void>(context, const ScheduleFormView()),
              child: const TrText('Plan a service'),
            ),
            children: [
              if (services.isEmpty)
                const PaperEmpty(
                  message:
                      'Plan an oil change or a chain lube and the app counts down for you.',
                ),
              for (final item in services)
                _ServiceTile(
                  key: ValueKey('service-${item.key}'),
                  status: item,
                  units: units,
                  open: _open == item.key,
                  onToggle: () => setState(
                    () => _open = _open == item.key ? null : item.key,
                  ),
                ),
            ],
          ),
        ],
      );
    });
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    super.key,
    required this.status,
    required this.units,
    required this.open,
    required this.onToggle,
  });

  final ServiceStatus status;
  final Units units;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: palette.secondaryText);
    final settings = Get.find<SettingsController>().settings.value;
    final duration = AppMotion.durationFor(context, AppMotion.navigation);
    final last = ServiceText.last(status, units);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: PaperRow(
            title: status.title.tx,
            subtitle: ServiceText.due(status, units),
            urgent: status.state == ServiceState.overdue,
            below: status.progress == null
                ? null
                : DotMeter(
                    progress: status.progress!,
                    overdue: status.state == ServiceState.overdue,
                  ),
            trailing: AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: duration,
              child: Icon(
                Icons.expand_more_rounded,
                color: palette.secondaryText,
              ),
            ),
            onTap: onToggle,
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: AppMotion.standardCurve,
          alignment: Alignment.topCenter,
          child: !open
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(ServiceText.interval(status, units), style: muted),
                      if (last != null) Text(last, style: muted),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.controlHeight,
                              ),
                            ),
                            onPressed: () => openPage<void>(
                              context,
                              MaintenanceFormView(
                                type: status.type,
                                customType:
                                    status.type == MaintenanceType.custom
                                    ? status.customType
                                    : null,
                              ),
                            ),
                            child: const TrText('Log it'),
                          ),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.controlHeight,
                              ),
                            ),
                            onPressed: () => openPage<void>(
                              context,
                              ScheduleFormView(status: status),
                            ),
                            child: const TrText('Edit schedule'),
                          ),
                        ],
                      ),
                      if (status.history.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        TrText('History', style: text.titleSmall),
                        for (final entry in status.history)
                          PaperRow(
                            title: AppFormatters.date(entry.date),
                            subtitle: [
                              units.distance(entry.odometer),
                              ?entry.workshop,
                              ?entry.parts,
                            ].join(' · '),
                            value: entry.cost == null
                                ? null
                                : AppFormatters.roughMoney(
                                    settings,
                                    entry.cost!,
                                  ),
                            onTap: () => openPage<void>(
                              context,
                              MaintenanceFormView(entry: entry),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
