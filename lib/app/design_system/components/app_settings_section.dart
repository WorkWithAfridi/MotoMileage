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
    final accent = iconColor ?? palette.primaryAccent;

    return AppSurface(
      backgroundIcon: icon,
      iconColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: icon,
                surface: iconColor == null
                    ? palette.accentSurface
                    : accent.withValues(alpha: 0.14),
                foreground: iconColor == null
                    ? palette.accentForeground
                    : accent,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(
                      title,
                      style: text.titleMedium?.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w800,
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
          const SizedBox(height: AppSpacing.xl),
          ...children,
        ],
      ),
    );
  }
}

/// A full-width action row used inside [AppSettingsSection].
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
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.tonalIcon(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: background ?? palette.accentSurface,
            foregroundColor: color ?? palette.accentForeground,
          ),
          icon: Icon(icon, size: AppIconSize.md),
          label: TrText(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
