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
            style: text.headlineSmall?.copyWith(color: palette.primaryText),
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

/// The primary mileage hero: the one inverse (ink) panel on Home. Manrope
/// tabular figures carry the reading; there is no decorative artwork.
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
      child: Padding(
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
                    fontWeight: FontWeight.w700,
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
                const SizedBox(width: AppSpacing.lg),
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
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: AppSpacing.minTouchTarget,
          child: Icon(
            Icons.info_outline_rounded,
            size: AppIconSize.md,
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
            color: color.withValues(alpha: 0.8),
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

/// Quick-add action: neutral surface, ink icon disc, title and caption.
///
/// [surface] and [foreground] are kept for API compatibility; the Studio
/// monochrome palette resolves both to neutral roles.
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
    final palette = appPaletteOf(context);
    final radius = BorderRadius.circular(AppRadii.card);
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Material(
        color: palette.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: AppInsets.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.primaryAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: AppIconSize.md,
                        color: palette.onPrimaryAccent,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.add_rounded,
                      size: AppIconSize.lg,
                      color: palette.secondaryText,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                TrText(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(color: palette.primaryText),
                ),
                const SizedBox(height: AppSpacing.xxs),
                TrText(
                  caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: palette.secondaryText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact metric: label, tabular value and optional context line.
///
/// [surface] and [foreground] are retained for API compatibility; Studio
/// monochrome renders every metric on the neutral surface with ink text.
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
    final palette = appPaletteOf(context);
    return AppSurface(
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
                      style: text.labelMedium?.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ),
                  if (onInfoTap != null)
                    IconButton(
                      tooltip: 'How this metric is derived'.tx,
                      onPressed: onInfoTap,
                      constraints: const BoxConstraints.tightFor(
                        width: AppSpacing.minTouchTarget,
                        height: AppSpacing.minTouchTarget,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.info_outline_rounded,
                        size: AppIconSize.md,
                        color: palette.secondaryText,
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
              )?.copyWith(color: palette.primaryText),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TrText(
                subtitle!,
                style: text.bodySmall?.copyWith(color: palette.secondaryText),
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

/// Status-bearing maintenance row. Status is carried by icon and label; the
/// chip is outlined in [statusColor] so it never relies on hue alone.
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
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Icon(statusIcon, color: statusColor, size: AppIconSize.md),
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
                    border: Border.all(color: statusColor),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        statusIcon,
                        size: AppIconSize.sm,
                        color: statusColor,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Flexible(
                        child: TrText(
                          statusLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(color: statusColor),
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
