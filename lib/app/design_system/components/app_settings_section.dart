import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';
import 'app_surface.dart';

/// A grouped settings section with an iconic header and consistent geometry.
///
/// Only presentation: all controls and callbacks are supplied by the caller.
class AppSettingsSection extends StatelessWidget {
  const AppSettingsSection({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    this.subtitle,
    this.iconColor,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;
  final String? subtitle;
  final Color? iconColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;

    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: icon,
                foreground: iconColor ?? palette.primaryText,
              ),
              const SizedBox(width: AppSpacing.iconGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(
                      title,
                      style: text.titleLarge?.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxs),
                        child: TrText(
                          subtitle!,
                          style: text.bodySmall?.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: AppSpacing.contentGap),
          ...children,
        ],
      ),
    );
  }
}

/// A full-width action row used inside [AppSettingsSection].
///
/// Neutral tonal fill; pass [color] (e.g. the error role) for destructive
/// actions. [background] is kept for API compatibility and ignored.
class AppSettingsAction extends StatelessWidget {
  const AppSettingsAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
    this.background,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return SizedBox(
      width: double.infinity,
      child: FilledButton.tonalIcon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: palette.surfaceSubtle,
          foregroundColor: color ?? palette.primaryText,
        ),
        icon: Icon(icon, size: AppIconSize.md),
        label: TrText(label, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}
