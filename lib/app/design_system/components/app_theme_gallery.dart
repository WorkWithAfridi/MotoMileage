import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../theme/theme_palettes.dart';
import '../tokens/app_metrics.dart';
import 'app_equal_height_grid.dart';

/// Miniature appearance preview for a theme preset.
///
/// The preview uses the preset's own palette (not the currently active theme),
/// so users can see its hero, quick-action and navigation treatment before
/// selecting it.
class AppThemePreview extends StatelessWidget {
  const AppThemePreview({
    super.key,
    required this.identity,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeIdentity identity;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ThemePalettes.forPreset(
      identity.preset,
      brightness: identity.brightness,
    );
    final text = Theme.of(context).textTheme;
    final brightnessLabel = identity.isDark ? 'Dark'.tx : 'Light'.tx;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: AnimatedContainer(
            duration: AppMotion.durationFor(context, AppMotion.standard),
            curve: AppMotion.standardCurve,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: selected
                    ? palette.primaryAccent
                    : palette.outline.withValues(alpha: 0.5),
                width: selected ? 2 : 1,
              ),
            ),
            child: Padding(
              padding: AppInsets.compact,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MiniScene(palette: palette),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TrText(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(
                            color: palette.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox.square(
                        dimension: AppIconSize.md,
                        child: AnimatedSwitcher(
                          duration: AppMotion.durationFor(
                            context,
                            AppMotion.press,
                          ),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                              ),
                          child: selected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  key: const ValueKey('selected'),
                                  size: AppIconSize.md,
                                  color: palette.primaryAccent,
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('unselected'),
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  TrText(
                    brightnessLabel,
                    style: text.labelSmall?.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ],
              ),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        height: 76,
        color: palette.background,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: palette.heroBackground,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Aa',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: palette.heroForeground,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.fuelSurface,
                        borderRadius: BorderRadius.circular(AppRadii.xs),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.maintenanceSurface,
                        borderRadius: BorderRadius.circular(AppRadii.xs),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: palette.navigationBackground,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 4,
                    backgroundColor: palette.primaryAccent,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    width: 18,
                    height: 3,
                    decoration: BoxDecoration(
                      color: palette.navigationInactive,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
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

/// Grid of theme presets with their persistent identifiers preserved.
class AppThemeGallery extends StatelessWidget {
  const AppThemeGallery({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.labelFor,
    this.identities,
  });

  final AppThemePreset selected;
  final ValueChanged<AppThemePreset> onSelected;
  final String Function(AppThemePreset preset) labelFor;
  final List<ThemeIdentity>? identities;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 600 ? 3 : 2;

    return AppEqualHeightGrid(
      crossAxisCount: crossAxisCount,
      spacing: AppSpacing.gridGap,
      runSpacing: AppSpacing.gridGap,
      children: [
        for (final identity in identities ?? ThemeIdentities.all)
          AppThemePreview(
            identity: identity,
            label: labelFor(identity.preset),
            selected:
                identity.preset == ThemeIdentities.canonicalPreset(selected),
            onTap: () => onSelected(identity.preset),
          ),
      ],
    );
  }
}
