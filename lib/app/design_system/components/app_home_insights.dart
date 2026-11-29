import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../localization/localized_text.dart';
import '../../models/home_overview.dart';
import '../../utils/formatters.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';
import '../tokens/app_typography.dart';
import 'app_surface.dart';
import 'app_chart.dart';

class HomeMileageTrendCard extends StatelessWidget {
  const HomeMileageTrendCard({
    super.key,
    required this.overview,
    required this.unit,
    required this.precision,
  });

  final HomeOverview overview;
  final String unit;
  final int precision;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final entries = overview.mileageTrend;
    final change = overview.mileageChangePercent;
    final latest = entries.isEmpty ? null : entries.last.mileage;
    String number(double value) =>
        AppFormatters.number(value, precision: precision);
    return AppChartCard(
      title: 'Recent Mileage',
      icon: Icons.show_chart_rounded,
      surface: palette.analyticsSurface,
      foreground: palette.analyticsForeground,
      value: '${latest == null ? '—' : number(latest)} $unit',
      subtitle: change == null
          ? null
          : '${change > 0 ? '+' : ''}${AppFormatters.number(change, precision: 1)}% · ${'Compared with previous refill'.tx}',
      footer: entries.length < 2
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppChartDateRange(
                  first: AppFormatters.date(entries.first.date),
                  last: AppFormatters.date(entries.last.date),
                ),
                const SizedBox(height: AppSpacing.labelGap),
                Text('${entries.length} ${'Recent valid refills'.tx}'),
              ],
            ),
      child: entries.length < 2
          ? AppChartEmpty(
              foreground: palette.analyticsForeground,
              message: entries.isEmpty
                  ? 'Log two refills to start your mileage trend.'
                  : 'Add another valid refill to see a trend.',
            )
          : AppLinePlot(
              points: [
                for (final entry in entries)
                  AppChartPoint(AppFormatters.date(entry.date), entry.mileage!),
              ],
              foreground: palette.analyticsForeground,
              surface: palette.analyticsSurface,
              unit: unit,
              precision: precision,
            ),
    );
  }
}

class HomeFuelSpendCard extends StatelessWidget {
  const HomeFuelSpendCard({
    super.key,
    required this.overview,
    required this.currency,
    required this.precision,
  });

  final HomeOverview overview;
  final String currency;
  final int precision;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final maxCost = overview.monthlySpending
        .map((month) => month.cost)
        .reduce((a, b) => a > b ? a : b);
    final locale = Get.locale?.toLanguageTag();
    return AppChartCard(
      title: 'Fuel Spending',
      icon: Icons.bar_chart_rounded,
      surface: palette.expenseSurface,
      foreground: palette.expenseForeground,
      value:
          '$currency ${AppFormatters.number(overview.monthlySpending.fold(0.0, (sum, month) => sum + month.cost), precision: precision)}',
      subtitle: 'Last 6 months · fuel only',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, month) in overview.monthlySpending.indexed) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    DateFormat.yMMM(locale).format(month.month),
                    style: text.bodySmall?.copyWith(
                      color: palette.expenseForeground,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '$currency ${AppFormatters.number(month.cost, precision: precision)}',
                    textAlign: TextAlign.end,
                    style: AppTypography.metric(
                      text.bodyMedium,
                    )?.copyWith(color: palette.expenseForeground),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.labelGap),
            AppChartProgress(
              value: maxCost > 0 ? month.cost / maxCost : 0,
              foreground: palette.expenseForeground,
            ),
            if (index < overview.monthlySpending.length - 1)
              const SizedBox(height: AppSpacing.contentGap),
          ],
          if (maxCost <= 0)
            AppChartEmpty(
              foreground: palette.expenseForeground,
              message: 'No fuel spending recorded in this period.',
            ),
        ],
      ),
    );
  }
}

class HomeLatestRefillCard extends StatelessWidget {
  const HomeLatestRefillCard({
    super.key,
    required this.overview,
    required this.currency,
    required this.distanceUnit,
    required this.fuelUnit,
    required this.precision,
    required this.onTap,
  });

  final HomeOverview overview;
  final String currency;
  final String distanceUnit;
  final String fuelUnit;
  final int precision;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final entry = overview.latestRefill;
    if (entry == null) return const SizedBox.shrink();
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    String number(double value) =>
        AppFormatters.number(value, precision: precision);
    return AppSurface(
      backgroundIcon: Icons.local_gas_station_rounded,
      iconColor: palette.fuelForeground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPageHeader(
            title: 'Latest Refill',
            icon: Icons.local_gas_station_rounded,
            description: AppFormatters.date(entry.date),
            surface: palette.fuelSurface,
            foreground: palette.fuelForeground,
          ),
          const SizedBox(height: AppSpacing.contentGap),
          Text(
            '$currency ${number(entry.totalCost)} · ${number(entry.fuelQuantity)} $fuelUnit',
            style: AppTypography.metric(
              text.titleLarge,
            )?.copyWith(color: palette.primaryText),
          ),
          if (entry.stationName != null) ...[
            const SizedBox(height: AppSpacing.labelGap),
            Text(
              entry.stationName!,
              style: text.bodyMedium?.copyWith(color: palette.secondaryText),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${'Odometer'.tx}: ${number(entry.odometer)} $distanceUnit',
            style: text.bodySmall?.copyWith(color: palette.secondaryText),
          ),
          if (entry.pricePerUnit != null) ...[
            const SizedBox(height: AppSpacing.labelGap),
            Text(
              '${'Fuel Price'.tx}: $currency ${number(entry.pricePerUnit!)}/$fuelUnit',
              style: text.bodySmall?.copyWith(color: palette.secondaryText),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.edit_outlined),
            label: const TrText('Edit Fuel Entry'),
          ),
        ],
      ),
    );
  }
}
