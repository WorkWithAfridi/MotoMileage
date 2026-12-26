import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';

/// A flat Studio panel: surface colour, 16 dp radius, no depth.
///
/// Separation comes from the canvas/surface contrast and spacing. Set
/// [outlined] where a panel sits on a surface rather than the canvas.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.color,
    this.padding = AppInsets.card,
    this.onTap,
    this.radius = AppRadii.card,
    this.outlined = false,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: outlined ? BorderSide(color: palette.outline) : BorderSide.none,
    );
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? palette.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, customBorder: shape, child: content),
    );
  }
}

/// Neutral icon tile used by headers, settings rows and list items.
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
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: surface ?? palette.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadii.control),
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
        const SizedBox(width: AppSpacing.iconGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                title,
                style: text.titleLarge?.copyWith(color: palette.primaryText),
              ),
              if (description != null) ...[
                const SizedBox(height: AppSpacing.labelGap),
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
