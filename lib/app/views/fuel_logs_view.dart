import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/fuel_log_entry.dart';
import '../utils/formatters.dart';
import 'widgets/fuel_entry_form_sheet.dart';

/// Chronological fuel history grouped by calendar month.
///
/// Each transaction has a deliberate hierarchy: cost/mileage first, then fuel
/// quantity and odometer, then date, then secondary details. Editing, deletion
/// and all formatting come from the existing controllers and settings.
class FuelLogsView extends GetView<FuelController> {
  const FuelLogsView({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    final bikeController = Get.find<BikeController>();

    return Obx(() {
      final entries = controller.entriesNewestFirst;
      final palette = appPaletteOf(context);
      final text = Theme.of(context).textTheme;
      final currency = settings.settings.value.currencySymbol;
      final precision = settings.settings.value.decimalPrecision;
      final bike = bikeController.activeBike;
      final distanceUnit = _distanceUnitLabel(bike?.distanceUnit);
      final fuelUnit = _fuelUnitLabel(bike?.fuelUnit);
      final mileageUnit = '$distanceUnit/$fuelUnit';

      if (entries.isEmpty) {
        return _EmptyState(palette: palette, text: text);
      }

      final rows = _buildRows(entries);
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.xxxl,
        ),
        itemCount: rows.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final row = rows[index];
          return switch (row) {
            _MonthHeaderRow() => _monthHeader(
              context: context,
              month: row.date,
              entries: row.entries,
              currency: currency,
              precision: precision,
              fuelUnit: fuelUnit,
              palette: palette,
              text: text,
            ),
            _EntryRow() => _entryCard(
              context: context,
              entry: row.entry,
              currency: currency,
              precision: precision,
              distanceUnit: distanceUnit,
              fuelUnit: fuelUnit,
              mileageUnit: mileageUnit,
              palette: palette,
              text: text,
            ),
            _ => const SizedBox.shrink(),
          };
        },
      );
    });
  }

  List<Object> _buildRows(List<FuelLogEntry> entries) {
    final rows = <Object>[];
    DateTime? currentMonth;
    List<FuelLogEntry> monthEntries = [];

    void flushMonth() {
      if (monthEntries.isEmpty) return;
      rows.add(
        _MonthHeaderRow(
          date: monthEntries.first.date,
          entries: List<FuelLogEntry>.from(monthEntries),
        ),
      );
      monthEntries = [];
    }

    for (final entry in entries) {
      final month = DateTime(entry.date.year, entry.date.month);
      if (currentMonth == null || currentMonth != month) {
        flushMonth();
        currentMonth = month;
      }
      monthEntries.add(entry);
      rows.add(_EntryRow(entry));
    }
    flushMonth();
    return rows;
  }

  Widget _monthHeader({
    required BuildContext context,
    required DateTime month,
    required List<FuelLogEntry> entries,
    required String currency,
    required int precision,
    required String fuelUnit,
    required AppPalette palette,
    required TextTheme text,
  }) {
    final cost = entries.fold<double>(0, (sum, e) => sum + e.totalCost);
    final fuel = entries.fold<double>(0, (sum, e) => sum + e.fuelQuantity);
    final label = DateFormat.MMMM(Get.locale?.toLanguageTag()).format(month);
    final refillWord = 'refills'.tx;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: palette.accentSurface,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.titleMedium?.copyWith(
                      color: palette.accentForeground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TrText(
                    '${entries.length} $refillWord  |  ${AppFormatters.number(fuel, precision: precision)} $fuelUnit',
                    style: text.labelMedium?.copyWith(
                      color: palette.accentForeground.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$currency ${AppFormatters.number(cost, precision: precision)}',
              style: text.titleMedium?.copyWith(
                color: palette.accentForeground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _entryCard({
    required BuildContext context,
    required FuelLogEntry entry,
    required String currency,
    required int precision,
    required String distanceUnit,
    required String fuelUnit,
    required String mileageUnit,
    required AppPalette palette,
    required TextTheme text,
  }) {
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: () => _edit(context, entry),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$currency ${AppFormatters.number(entry.totalCost, precision: precision)}',
                          style: text.headlineSmall?.copyWith(
                            color: palette.primaryText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        TrText(
                          entry.mileage == null
                              ? 'Mileage N/A'
                              : '${AppFormatters.number(entry.mileage!, precision: precision)} $mileageUnit',
                          style: text.bodyMedium?.copyWith(
                            color: palette.primaryAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    position: PopupMenuPosition.under,
                    onSelected: (value) async {
                      if (value == 'edit') {
                        await _edit(context, entry);
                      } else if (value == 'delete') {
                        await controller.deleteEntry(entry.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: TrText('Edit')),
                      PopupMenuItem(value: 'delete', child: TrText('Delete')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    Icons.local_gas_station_outlined,
                    size: AppIconSize.sm,
                    color: palette.fuelForeground,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${AppFormatters.number(entry.fuelQuantity, precision: precision)} $fuelUnit',
                    style: text.bodyMedium?.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Icon(
                    Icons.speed_rounded,
                    size: AppIconSize.sm,
                    color: palette.secondaryText,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      '${AppFormatters.number(entry.odometer, precision: precision)} $distanceUnit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TrText(
                AppFormatters.date(entry.date),
                style: text.labelMedium?.copyWith(color: palette.tertiaryText),
              ),
              if (entry.fuelType != null ||
                  (entry.stationName?.isNotEmpty ?? false) ||
                  (entry.notes?.isNotEmpty ?? false)) ...[
                const SizedBox(height: AppSpacing.sm),
                Divider(height: 1, color: palette.outline),
                const SizedBox(height: AppSpacing.sm),
                if (entry.fuelType != null ||
                    (entry.stationName?.isNotEmpty ?? false))
                  TrText(
                    [
                      if (entry.fuelType != null)
                        'Type: ${entry.fuelType!.name.toUpperCase()}',
                      if (entry.stationName?.isNotEmpty ?? false)
                        'Station: ${entry.stationName}',
                    ].join('  |  '),
                    style: text.bodySmall?.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                if (entry.notes?.isNotEmpty ?? false)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: TrText(
                      'Note: ${entry.notes}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: palette.tertiaryText,
                      ),
                    ),
                  ),
                if (entry.pricePerUnit != null || entry.costPerDistance != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: TrText(
                      [
                        if (entry.pricePerUnit != null)
                          'Price/$fuelUnit: $currency ${AppFormatters.number(entry.pricePerUnit!, precision: precision)}',
                        if (entry.costPerDistance != null)
                          'Cost/$distanceUnit: $currency ${AppFormatters.number(entry.costPerDistance!, precision: precision)}',
                      ].join('  |  '),
                      style: text.labelMedium?.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, FuelLogEntry entry) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => FuelEntryFormSheet(entry: entry),
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) =>
      unit == DistanceUnit.miles ? 'Miles'.tx : 'KM'.tx;

  String _fuelUnitLabel(FuelUnit? unit) =>
      unit == FuelUnit.gallons ? 'Gallons'.tx : 'Liters'.tx;
}

class _MonthHeaderRow {
  const _MonthHeaderRow({required this.date, required this.entries});

  final DateTime date;
  final List<FuelLogEntry> entries;
}

class _EntryRow {
  const _EntryRow(this.entry);

  final FuelLogEntry entry;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.palette, required this.text});

  final AppPalette palette;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: palette.fuelSurface,
              child: Icon(
                Icons.local_gas_station_outlined,
                color: palette.fuelForeground,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TrText(
              'No fuel entries yet.',
              style: text.titleMedium?.copyWith(color: palette.primaryText),
            ),
            const SizedBox(height: AppSpacing.xs),
            TrText(
              'Log your first refuel to start tracking mileage and costs.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: palette.secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}
