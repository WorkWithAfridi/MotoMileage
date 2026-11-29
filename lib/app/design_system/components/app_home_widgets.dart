import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';
import '../tokens/app_typography.dart';
import 'app_surface.dart';
import 'app_chart.dart';

/// Section label with an optional trailing action.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    return Row(
      children: [
        Expanded(
          child: TrText(
            title,
            style: text.headlineSmall?.copyWith(
              color: palette.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

/// The primary mileage hero. The decorative arc is intentionally non-numeric:
/// it frames the metric without implying an efficiency rating.
class AppHeroCard extends StatelessWidget {
  const AppHeroCard({
    super.key,
    required this.mileage,
    required this.mileageUnit,
    required this.totalDistance,
    required this.distanceUnit,
    required this.refills,
    this.onInfoTap,
  });

  final String mileage;
  final String mileageUnit;
  final String totalDistance;
  final String distanceUnit;
  final String refills;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: palette.heroBackground,
        borderRadius: BorderRadius.circular(AppRadii.hero),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.hero),
        child: Stack(
          children: [
            Positioned(
              right: -44,
              top: -52,
              child: SizedBox(
                width: 190,
                height: 190,
                child: CustomPaint(
                  painter: _HeroArcPainter(
                    color: palette.primaryAccent.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ),
            Padding(
              padding: AppInsets.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.speed_rounded,
                        size: AppIconSize.md,
                        color: palette.heroForeground,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TrText(
                          'Average Mileage',
                          style: text.titleMedium?.copyWith(
                            color: palette.heroForeground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (onInfoTap != null)
                        _HeroInfoButton(
                          color: palette.heroForeground,
                          onTap: onInfoTap!,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      Text(
                        mileage,
                        style: text.displayMedium?.copyWith(
                          color: palette.heroForeground,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TrText(
                        mileageUnit,
                        style: text.labelLarge?.copyWith(
                          color: palette.heroForeground.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStat(
                          label: 'Total Distance',
                          value: totalDistance,
                          unit: distanceUnit,
                          color: palette.heroForeground,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: palette.heroForeground.withValues(alpha: 0.18),
                      ),
                      Expanded(
                        child: _HeroStat(
                          label: 'Total Refills',
                          value: refills,
                          unit: '',
                          color: palette.heroForeground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroInfoButton extends StatelessWidget {
  const _HeroInfoButton({required this.color, required this.onTap});

  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'How this metric is derived'.tx,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Icon(
            Icons.info_outline_rounded,
            size: AppIconSize.sm,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText(
          label,
          style: text.labelMedium?.copyWith(
            color: color.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metric(
                  text.titleLarge,
                )?.copyWith(color: color),
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.xxs),
              TrText(unit, style: text.labelSmall?.copyWith(color: color)),
            ],
          ],
        ),
      ],
    );
  }
}

/// Warm yellow / sage green quick action card.
class AppQuickActionCard extends StatelessWidget {
  const AppQuickActionCard({
    super.key,
    required this.title,
    required this.caption,
    required this.icon,
    required this.surface,
    required this.foreground,
    required this.onTap,
  });

  final String title;
  final String caption;
  final IconData icon;
  final Color surface;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: Stack(
            children: [
              AppCardWatermark(icon: icon, color: foreground),
              Padding(
                padding: AppInsets.card,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: foreground.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.add_rounded, color: foreground),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TrText(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.82),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    TrText(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact metric used by the monthly overview.
class AppMetricCard extends StatelessWidget {
  const AppMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.surface,
    required this.foreground,
    this.onTap,
    this.onInfoTap,
    this.subtitle,
    this.labelMaxLines = 1,
    this.valueMaxLines = 1,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color surface;
  final Color foreground;
  final VoidCallback? onTap;
  final VoidCallback? onInfoTap;
  final String? subtitle;
  final int labelMaxLines;
  final int valueMaxLines;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppSurface(
      color: surface,
      backgroundIcon: icon,
      iconColor: foreground,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 92),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.textScalerOf(context)
                    .scale(
                      (text.labelMedium?.fontSize ?? 12) *
                          (text.labelMedium?.height ?? 1.3) *
                          labelMaxLines,
                    )
                    .clamp(AppSpacing.controlHeight, double.infinity),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TrText(
                      label,
                      maxLines: labelMaxLines,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(color: foreground),
                    ),
                  ),
                  if (onInfoTap != null)
                    IconButton(
                      tooltip: 'How this metric is derived'.tx,
                      onPressed: onInfoTap,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.info_outline_rounded,
                        size: AppIconSize.sm,
                        color: foreground,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.contentGap),
            Text(
              value,
              maxLines: valueMaxLines,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.metric(
                text.titleLarge,
              )?.copyWith(color: foreground),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TrText(
                subtitle!,
                style: text.bodySmall?.copyWith(color: foreground),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Status-bearing maintenance row. Status is communicated by icon and text as
/// well as color.
class AppMaintenanceTile extends StatelessWidget {
  const AppMaintenanceTile({
    super.key,
    required this.title,
    required this.detail,
    required this.statusLabel,
    required this.statusIcon,
    required this.statusColor,
    this.progress,
    this.onTap,
    this.trailing,
  });

  final String title;
  final String detail;
  final String statusLabel;
  final IconData statusIcon;
  final Color statusColor;
  final double? progress;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    return AppSurface(
      backgroundIcon: Icons.build_rounded,
      iconColor: palette.maintenanceForeground,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(statusIcon, color: statusColor, size: 21),
          ),
          const SizedBox(width: AppSpacing.iconGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TrText(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium?.copyWith(
                          color: palette.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
                const SizedBox(height: AppSpacing.labelGap),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: AppSpacing.xxs),
                      Flexible(
                        child: TrText(
                          statusLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.labelGap),
                TrText(
                  detail,
                  style: text.bodySmall?.copyWith(color: palette.secondaryText),
                ),
                if (progress != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppChartProgress(value: progress!, foreground: statusColor),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroArcPainter extends CustomPainter {
  const _HeroArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0.7, 4.5, false, paint);
  }

  @override
  bool shouldRepaint(covariant _HeroArcPainter oldDelegate) =>
      oldDelegate.color != color;
}
