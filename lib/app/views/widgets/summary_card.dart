import 'package:flutter/material.dart';

import '../../design_system/theme/app_palette.dart';
import '../../design_system/components/app_home_widgets.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.onInfoTap,
  });

  final String title;
  final String value;
  final String? subtitle;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final key = title.toLowerCase();
    final isMileage = key.contains('mileage') || key.contains('best / worst');
    final isExpense =
        key.contains('cost') ||
        key.contains('expense') ||
        key.contains('month') ||
        key.contains('days') ||
        key.contains('change');
    final isDistance =
        !isExpense && (key.contains('distance') || key.contains('trip'));
    final isFuel =
        !isExpense && (key.contains('fuel') || key.contains('refill'));
    final icon = isMileage
        ? Icons.speed_rounded
        : isExpense
        ? Icons.payments_rounded
        : isDistance
        ? Icons.route_rounded
        : isFuel
        ? Icons.local_gas_station_rounded
        : Icons.insights_rounded;
    final surface = isMileage
        ? palette.heroBackground
        : isExpense
        ? palette.expenseSurface
        : isDistance
        ? palette.analyticsSurface
        : isFuel
        ? palette.fuelSurface
        : palette.maintenanceSurface;
    final accent = isMileage
        ? palette.heroForeground
        : isExpense
        ? palette.expenseForeground
        : isDistance
        ? palette.analyticsForeground
        : isFuel
        ? palette.fuelForeground
        : palette.maintenanceForeground;
    return AppMetricCard(
      label: title,
      value: value,
      icon: icon,
      surface: surface,
      foreground: accent,
      subtitle: subtitle,
      onInfoTap: onInfoTap,
      labelMaxLines: 2,
      valueMaxLines: 3,
    );
  }
}
