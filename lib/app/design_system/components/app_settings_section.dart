import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';

/// A titled group of settings, straight on the canvas.
///
/// Only presentation: all controls and callbacks are supplied by the caller.
class AppSettingsSection extends StatelessWidget {
  const AppSettingsSection({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final List<Widget> children;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: TrText(title, style: text.headlineSmall),
          ),
          if (subtitle != null)
            TrText(
              subtitle!,
              style: text.bodyMedium?.copyWith(color: palette.secondaryText),
            ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

/// A full-width ruled action row used inside [AppSettingsSection].
class AppSettingsAction extends StatelessWidget {
  const AppSettingsAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.detail,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          contentPadding: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(),
          leading: Icon(icon),
          title: TrText(label, style: text.titleMedium),
          subtitle: detail == null
              ? null
              : TrText(
                  detail!,
                  style: text.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: palette.secondaryText,
          ),
          onTap: onPressed,
        ),
      ],
    );
  }
}
