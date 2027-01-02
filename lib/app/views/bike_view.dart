import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/milestones.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/records_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/bike.dart';
import '../services/service_record_service.dart';
import '../utils/document_text.dart';
import '../utils/formatters.dart';
import '../utils/share_utils.dart';
import '../utils/units.dart';
import 'bike_form_view.dart';
import 'document_form_view.dart';
import 'widgets/app_routes.dart';
import 'widgets/bike_selector_menu.dart';
import 'widgets/milestone_celebration.dart';

/// Everything about one bike that is not a log entry.
class BikeView extends StatefulWidget {
  const BikeView({super.key});

  @override
  State<BikeView> createState() => _BikeViewState();
}

class _BikeViewState extends State<BikeView> {
  final _bikes = Get.find<BikeController>();
  final _dashboard = Get.find<DashboardController>();
  late DateTime _month = DateTime(_dashboard.now.year, _dashboard.now.month);
  bool _sharing = false;

  Future<void> _share(Bike bike) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await Get.find<ServiceRecordService>().build(
        bike: bike,
        entries: Get.find<MaintenanceController>().entries,
        odometer: _dashboard.odometer,
        settings: Get.find<SettingsController>().settings.value,
        now: _dashboard.now,
      );
      await shareBytes(bytes, 'service_record.pdf');
    } catch (_) {
      if (mounted) {
        showAppMessage(context, '', 'The service record could not be made.');
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _delete(Bike bike) async {
    final confirmed = await confirmBikeDeletion(context, bikeName: bike.name);
    if (!confirmed || !mounted) return;
    Navigator.of(context).pop();
    await _bikes.deleteBike(bike.id);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bike = _bikes.activeBike;
      if (bike == null) return const Scaffold();
      final units = Units.of(bike);
      final settings = Get.find<SettingsController>().settings.value;
      final text = Theme.of(context).textTheme;
      final palette = appPaletteOf(context);
      final records = Get.find<RecordsController>();
      final now = _dashboard.now;
      final next = Milestones.nextOdometer(_dashboard.odometer);
      final thisMonth = DateTime(now.year, now.month);
      void step(int months) =>
          setState(() => _month = DateTime(_month.year, _month.month + months));

      return Scaffold(
        appBar: AppBar(
          title: Text(bike.name),
          actions: [
            IconButton(
              tooltip: 'Edit Bike'.tx,
              onPressed: () =>
                  openPage<void>(context, BikeFormView(bike: bike)),
              icon: const Icon(Icons.edit_outlined),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: PaperScroll(
          storageKey: 'bike-scroll',
          children: [
            Text(
              [
                '${bike.manufacturer} ${bike.model}'.trim(),
                if (bike.year != null) '${bike.year}',
              ].join(' · '),
              style: text.bodyLarge?.copyWith(color: palette.secondaryText),
            ),
            const SizedBox(height: AppSpacing.xl),
            PaperFigures(
              figures: [
                PaperFigure(
                  value: units.number(_dashboard.trackedDistance),
                  unit: units.distanceUnit,
                  label: 'Distance tracked',
                ),
                PaperFigure(
                  value: AppFormatters.count(
                    Get.find<FuelController>().entries.length,
                  ),
                  label: 'Refuels',
                ),
                PaperFigure(
                  value: bike.tankCapacity == null
                      ? '—'
                      : units.number(bike.tankCapacity!, 1),
                  unit: bike.tankCapacity == null ? null : units.fuelUnit,
                  label: 'Tank size',
                ),
              ],
            ),
            PaperSection(
              title: 'Days with a log',
              ruled: false,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppFormatters.month(_month),
                        style: text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Previous month'.tx,
                      onPressed: () => step(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    IconButton(
                      tooltip: 'Next month'.tx,
                      onPressed: _month.isBefore(thisMonth)
                          ? () => step(1)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                DotCalendar(
                  month: _month,
                  filled: _dashboard.loggedDays(_month),
                  today: now,
                ),
                const SizedBox(height: AppSpacing.sm),
                TrText(
                  'Filled days have a record. They are logs, not rides.',
                  style: text.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
            PaperSection(
              title: 'Papers',
              action: TextButton(
                onPressed: () =>
                    openPage<void>(context, const DocumentFormView()),
                child: const TrText('Add a paper'),
              ),
              children: [
                if (records.documents.isEmpty)
                  const PaperEmpty(
                    message:
                        'Keep the expiry dates of your insurance and registration here.',
                  ),
                for (final paper in records.documents)
                  PaperRow(
                    title: paper.title.tx,
                    subtitle: DocumentText.expiry(paper, now),
                    urgent: paper.daysLeft(now) < 0,
                    trailing: paper.daysLeft(now) <= paper.reminderDays
                        ? const SignalDot()
                        : null,
                    onTap: () => openPage<void>(
                      context,
                      DocumentFormView(document: paper),
                    ),
                  ),
              ],
            ),
            PaperSection(
              title: 'Milestones',
              children: [
                if (next != null)
                  PaperRow(
                    title: milestoneText(next, units),
                    subtitle: '@distance to go'.txParams({
                      'distance': units.distance(
                        next.value - _dashboard.odometer!,
                      ),
                    }),
                  ),
                for (final item in _dashboard.milestones)
                  PaperRow(
                    title: milestoneText(item, units),
                    subtitle: AppFormatters.date(item.reachedOn!),
                    trailing: const Icon(Icons.check_rounded),
                  ),
                if (next == null && _dashboard.milestones.isEmpty)
                  const PaperEmpty(
                    message: 'The first one comes with the first records.',
                  ),
              ],
            ),
            if (bike.purchaseDate != null || bike.purchasePrice != null)
              PaperSection(
                title: 'Bought',
                children: [
                  PaperRow(
                    title: bike.purchaseDate == null
                        ? 'Price paid'.tx
                        : AppFormatters.date(bike.purchaseDate!),
                    value: bike.purchasePrice == null
                        ? null
                        : AppFormatters.roughMoney(
                            settings,
                            bike.purchasePrice!,
                          ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.sectionGap),
            FilledButton.icon(
              onPressed: _sharing ? null : () => _share(bike),
              icon: const Icon(Icons.ios_share_rounded),
              label: const TrText('Share service record (PDF)'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => openPage<void>(context, const BikeFormView()),
              child: const TrText('Add another bike'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => _delete(bike),
              child: const TrText('Delete Bike'),
            ),
          ],
        ),
      );
    });
  }
}
