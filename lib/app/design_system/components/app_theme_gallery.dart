import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../theme/studio_palettes.dart';
import '../tokens/app_metrics.dart';
import 'app_equal_height_grid.dart';

/// Display label for an appearance mode (translation key).
String appThemeModeLabel(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => 'System',
  AppThemeMode.light => 'Light',
  AppThemeMode.dark => 'Dark',
};

/// A selectable appearance mode with a miniature of the app in that mode.
///
/// The system option shows its light and dark halves side by side. Selection
/// is shown with a 2 dp ink outline plus a check icon, not by colour alone.
class AppThemePreview extends StatelessWidget {
  const AppThemePreview({
    super.key,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final label = appThemeModeLabel(mode).tx;
    final radius = BorderRadius.circular(AppRadii.card);

    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: palette.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: AppMotion.durationFor(context, AppMotion.standard),
            curve: AppMotion.standardCurve,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? palette.primaryText : palette.outline,
                width: selected ? AppSpacing.focusOutline : 1,
              ),
            ),
            padding: AppInsets.compact,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.compact),
                  child: SizedBox(
                    height: 88,
                    child: switch (mode) {
                      AppThemeMode.light => _MiniScene(
                        palette: StudioPalettes.light,
                      ),
                      AppThemeMode.dark => _MiniScene(
                        palette: StudioPalettes.dark,
                      ),
                      AppThemeMode.system => Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _MiniScene(palette: StudioPalettes.light),
                          ),
                          Expanded(
                            child: _MiniScene(palette: StudioPalettes.dark),
                          ),
                        ],
                      ),
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          color: palette.primaryText,
                        ),
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: AppIconSize.md,
                      color: selected
                          ? palette.primaryText
                          : palette.borderStrong,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniScene extends StatelessWidget {
  const _MiniScene({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    Widget bar(Color color, {double width = 24, double height = 4}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
        );

    return Container(
      color: palette.background,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: palette.heroBackground,
                borderRadius: BorderRadius.circular(AppRadii.compact),
              ),
              alignment: Alignment.bottomLeft,
              child: bar(palette.heroForeground, width: 28, height: 6),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(AppRadii.compact),
                      ),
                      alignment: Alignment.centerLeft,
                      child: bar(palette.secondaryText, width: 16, height: 3),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// System / Light / Dark appearance picker.
class AppThemeGallery extends StatelessWidget {
  const AppThemeGallery({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppThemeMode selected;
  final ValueChanged<AppThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 21;
    final crossAxisCount = largeText ? 1 : (width >= 360 ? 3 : 2);

    return AppEqualHeightGrid(
      crossAxisCount: crossAxisCount,
      spacing: AppSpacing.gridGap,
      runSpacing: AppSpacing.gridGap,
      children: [
        for (final mode in AppThemeMode.values)
          AppThemePreview(
            mode: mode,
            selected: mode == selected,
            onTap: () => onSelected(mode),
          ),
      ],
    );
  }
}
