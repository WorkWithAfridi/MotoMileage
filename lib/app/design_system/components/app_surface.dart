import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';

/// A flat, rounded panel. Separation comes from color and spacing, never depth.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.onTap,
    this.radius = AppRadii.lg,
    this.backgroundIcon,
    this.iconColor,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final IconData? backgroundIcon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? appPaletteOf(context).surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            if (backgroundIcon != null)
              AppCardWatermark(
                icon: backgroundIcon!,
                color: iconColor ?? appPaletteOf(context).primaryAccent,
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Decorative background artwork, excluded from reading order and hit testing.
class AppCardWatermark extends StatelessWidget {
  const AppCardWatermark({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -12,
      bottom: -16,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Icon(icon, size: 112, color: color.withValues(alpha: 0.07)),
        ),
      ),
    );
  }
}

/// The same soft icon treatment used by home actions and maintenance rows.
class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    this.surface,
    this.foreground,
  });

  final IconData icon;
  final Color? surface;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return Container(
      width: AppSpacing.minTouchTarget,
      height: AppSpacing.minTouchTarget,
      decoration: BoxDecoration(
        color: surface ?? palette.accentSurface,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Icon(
        icon,
        size: AppIconSize.md,
        color: foreground ?? palette.accentForeground,
      ),
    );
  }
}

/// Shared heading for sheets and secondary pages.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    required this.icon,
    this.description,
    this.surface,
    this.foreground,
  });

  final String title;
  final IconData icon;
  final String? description;
  final Color? surface;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconBadge(icon: icon, surface: surface, foreground: foreground),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                title,
                style: text.headlineSmall?.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: AppSpacing.xs),
                TrText(
                  description!,
                  style: text.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
