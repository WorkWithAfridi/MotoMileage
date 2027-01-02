import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/service_plan.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/components/app_notice.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/bike.dart';
import '../models/bike_document.dart';
import '../utils/document_text.dart';
import '../utils/formatters.dart';
import '../utils/service_text.dart';
import '../utils/units.dart';
import 'bike_form_view.dart';
import 'bike_view.dart';
import 'document_form_view.dart';
import 'fuel_entry_form_view.dart';
import 'month_recap_view.dart';
import 'settings_view.dart';
import 'tips_view.dart';
import 'widgets/add_record_menu.dart';
import 'widgets/app_routes.dart';
import 'widgets/bike_switcher.dart';

/// The bike right now: odometer, fuel left, and what needs doing.
class TodayView extends StatelessWidget {
  const TodayView({super.key});

  @override
  Widget build(BuildContext context) {
    final bikes = Get.find<BikeController>();
    final dashboard = Get.find<DashboardController>();
    final settings = Get.find<SettingsController>();

    return Obx(() {
      final bike = bikes.activeBike;
      if (bike == null) return const SizedBox.shrink();
      final units = Units.of(bike);
      final text = Theme.of(context).textTheme;
      final palette = appPaletteOf(context);
      final odometer = dashboard.odometer;
      final latest = dashboard.latestReading;
      final now = dashboard.now;
      final month = dashboard.currentFigures;
      final lastMonth = dashboard.recap(DateTime(now.year, now.month - 1));

      return PaperScroll(
        storageKey: 'today-scroll',
        children: [
          Row(
            children: [
              const Expanded(child: BikeSwitcher()),
              IconButton(
                tooltip: 'Settings'.tx,
                onPressed: () => openPage<void>(context, const SettingsView()),
                icon: const Icon(Icons.settings_outlined),
              ),
              const SizedBox(width: AppSpacing.xs),
              const AddRecordButton(),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          InkWell(
            borderRadius: BorderRadius.circular(AppRadii.control),
            onTap: () => openPage<void>(context, const BikeView()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PaperHeroFigure(
                  // A new bike must show its own figure, not roll to it.
                  key: ValueKey('odometer-${bike.id}'),
                  value: odometer,
                  format: units.number,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  [
                    units.distanceUnit.toUpperCase(),
                    '${bike.manufacturer} ${bike.model}'.trim(),
                    if (latest != null) AppFormatters.dayAndMonth(latest.date),
                  ].join(' · '),
                  style: text.bodyLarge?.copyWith(color: palette.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _Range(bike: bike, dashboard: dashboard, units: units),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            key: const ValueKey('log-fuel'),
            onPressed: () => openPage<void>(context, const FuelEntryFormView()),
            icon: const Icon(Icons.local_gas_station_outlined),
            label: const TrText('Log fuel'),
          ),
          if (dashboard.mileageDropped) ...[
            const SizedBox(height: AppSpacing.lg),
            AppNotice(
              icon: Icons.trending_down_rounded,
              title: 'Mileage has dropped',
              message:
                  'Your last two full tanks went less far than usual. Check tyre pressure, chain and air filter.',
              onTap: () => openPage<void>(context, const TipsView()),
            ),
          ],
          _Attention(dashboard: dashboard, units: units, odometer: odometer),
          PaperSection(
            title: month.month.month == now.month
                ? 'This month'
                : AppFormatters.month(month.month),
            ruled: false,
            children: [
              PaperFigures(
                figures: [
                  PaperFigure(
                    value: units.number(month.distance),
                    unit: units.distanceUnit,
                    label: 'Distance',
                  ),
                  PaperFigure(
                    value: units.number(month.fuelCost),
                    unit: settings.settings.value.currencySymbol,
                    label: 'Fuel cost',
                  ),
                  PaperFigure(
                    value: AppFormatters.count(month.refuels),
                    label: 'Refuels',
                  ),
                ],
              ),
              if (!lastMonth.isEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                const Divider(height: 1),
                PaperRow(
                  title: '@month in review'.txParams({
                    'month': AppFormatters.month(lastMonth.month),
                  }),
                  onTap: () => openPage<void>(
                    context,
                    MonthRecapView(month: lastMonth.month),
                  ),
                ),
                const Divider(height: 1),
              ],
            ],
          ),
        ],
      );
    });
  }
}

class _Range extends StatelessWidget {
  const _Range({
    required this.bike,
    required this.dashboard,
    required this.units,
  });

  final Bike bike;
  final DashboardController dashboard;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    final muted = text.bodyMedium?.copyWith(color: palette.secondaryText);
    final range = dashboard.range;
    if (range != null) {
      return MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About @distance left in the tank'.txParams({
                'distance': units.distance(range.distanceLeft),
              }),
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            PaperShareBar(share: range.fraction, signal: true),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Estimated from your usual @distance a day'.txParams({
                'distance': units.distance(range.dailyDistance),
              }),
              style: muted,
            ),
          ],
        ),
      );
    }
    if (dashboard.latestRefuel == null) {
      return TrText('Log your first refuel to start the record.', style: muted);
    }
    if (bike.tankCapacity == null) {
      return Column(
        children: [
          const Divider(height: 1),
          PaperRow(
            title: 'Add your tank size'.tx,
            subtitle: 'Then the app can estimate how far the tank will go.'.tx,
            onTap: () => openPage<void>(context, BikeFormView(bike: bike)),
          ),
          const Divider(height: 1),
        ],
      );
    }
    return TrText(
      'The range estimate appears after three full tanks.',
      style: muted,
    );
  }
}

class _Attention extends StatelessWidget {
  const _Attention({
    required this.dashboard,
    required this.units,
    required this.odometer,
  });

  final DashboardController dashboard;
  final Units units;
  final double? odometer;

  /// One tap: done now, at the reading on screen. Undo puts it back.
  Future<void> _log(BuildContext context, ServiceStatus status) async {
    final controller = Get.find<MaintenanceController>();
    // Outlives this widget, and still sits below the ScaffoldMessenger.
    final page = Navigator.of(context).context;
    final reading = odometer!;
    final interval = status.schedule?.intervalDistance;
    final id = await controller.addEntry(
      type: status.type,
      customType: status.customType,
      odometer: reading,
      nextDueOdometer: interval == null ? null : reading + interval,
    );
    if (id == null || !page.mounted) return;
    showAppMessage(
      page,
      '',
      '@service logged at @distance'.txParams({
        'service': status.title.tx,
        'distance': units.distance(reading),
      }),
      actionLabel: 'Undo',
      onAction: () => controller.deleteEntry(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = dashboard.services;
    final due = services.where((item) => item.needsAttention).toList();
    final papers = dashboard.documentsNeedingAttention;
    final next = services.firstWhereOrNull(
      (item) => item.state == ServiceState.ok,
    );
    if (due.isEmpty && papers.isEmpty && next == null) {
      return const SizedBox.shrink();
    }
    return PaperSection(
      title: due.isEmpty && papers.isEmpty ? 'Up next' : 'Needs attention',
      children: [
        for (final item in due)
          PaperRow(
            key: ValueKey('attention-${item.key}'),
            title: item.title.tx,
            subtitle: ServiceText.due(item, units),
            urgent: item.state == ServiceState.overdue,
            below: DotMeter(
              progress: item.progress ?? 1,
              overdue: item.state == ServiceState.overdue,
            ),
            trailing: odometer == null
                ? null
                : IconButton(
                    tooltip: 'Mark @service as done'.txParams({
                      'service': item.title.tx,
                    }),
                    onPressed: () => _log(context, item),
                    icon: Icon(
                      Icons.radio_button_unchecked_rounded,
                      size: 30,
                      color: appPaletteOf(context).borderStrong,
                    ),
                  ),
          ),
        for (final BikeDocument paper in papers)
          PaperRow(
            title: paper.title.tx,
            subtitle: DocumentText.expiry(paper, dashboard.now),
            urgent: paper.daysLeft(dashboard.now) < 0,
            trailing: paper.daysLeft(dashboard.now) < 0
                ? const SignalDot()
                : null,
            onTap: () =>
                openPage<void>(context, DocumentFormView(document: paper)),
          ),
        if (due.isEmpty && papers.isEmpty && next != null)
          PaperRow(
            title: next.title.tx,
            subtitle: ServiceText.due(next, units),
            below: DotMeter(progress: next.progress ?? 0),
          ),
      ],
    );
  }
}
