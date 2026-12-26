import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';

/// Attention notice: outlined in the strong border so it reads as a
/// status message without colour. Pass already-localised or translation-key
/// text. When [onTap] is set, a chevron shows that the notice opens a page.
class AppNotice extends StatelessWidget {
  const AppNotice({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.card),
      side: BorderSide(color: palette.borderStrong),
    );
    final content = Padding(
      padding: AppInsets.notice,
      child: Row(
        children: [
          Icon(icon, color: palette.primaryText, size: AppIconSize.lg),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  title,
                  style: text.titleSmall?.copyWith(color: palette.primaryText),
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  TrText(
                    message!,
                    style: text.bodySmall?.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: palette.secondaryText),
        ],
      ),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: palette.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(onTap: onTap, customBorder: shape, child: content),
      ),
    );
  }
}
