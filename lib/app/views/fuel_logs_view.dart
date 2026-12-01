import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/fuel_log_entry.dart';
import '../utils/formatters.dart';
import 'fuel_entry_form_view.dart';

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

      final rows = _buildRows(entries);
      return AnimatedSwitcher(
        duration: AppMotion.durationFor(context, AppMotion.standard),
        switchInCurve: AppMotion.standardCurve,
        switchOutCurve: Curves.easeInCubic,
        child: entries.isEmpty
            ? KeyedSubtree(
                key: const ValueKey('fuel-empty'),
                child: _EmptyState(palette: palette, text: text),
              )
            : KeyedSubtree(
                key: const ValueKey('fuel-entries'),
                child: ListView.separated(
                  key: const PageStorageKey('fuel-scroll'),
                  padding: AppInsets.tabPage,
                  itemCount: rows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.cardGap),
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
                ),
              ),
      );
    });
  }

  List<Object> _buildRows(List<FuelLogEntry> entries) {
    final rows = <Object>[];
    var start = 0;
    while (start < entries.length) {
      final month = DateTime(
        entries[start].date.year,
        entries[start].date.month,
      );
      var end = start + 1;
      while (end < entries.length &&
          entries[end].date.year == month.year &&
          entries[end].date.month == month.month) {
        end++;
      }
      final group = entries.sublist(start, end);
      rows.add(_MonthHeaderRow(date: group.first.date, entries: group));
      rows.addAll(group.map(_EntryRow.new));
      start = end;
    }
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
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Container(
        padding: AppInsets.control,
        decoration: BoxDecoration(
          color: palette.accentSurface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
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
                    '${entries.length} refills  |  ${AppFormatters.number(fuel, precision: precision)} $fuelUnit',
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
    return AppSurface(
      backgroundIcon: Icons.local_gas_station_rounded,
      iconColor: palette.fuelForeground,
      onTap: () => _edit(context, entry),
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
                style: text.bodySmall?.copyWith(color: palette.secondaryText),
              ),
            if (entry.notes?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: TrText(
                  'Note: ${entry.notes}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: palette.tertiaryText),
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
    );
  }

  Future<void> _edit(BuildContext context, FuelLogEntry entry) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => FuelEntryFormView(entry: entry)),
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
        padding: AppInsets.emptyState,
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
