import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/settings_controller.dart';
import '../design_system/components/app_detail_page.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/components/app_theme_gallery.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/theme/theme_palettes.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';

class AppearanceView extends GetView<SettingsController> {
  const AppearanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = ThemeIdentities.canonicalPreset(
        controller.settings.value.themePreset,
      );
      final identity = ThemeIdentities.of(selected);
      final palette = appPaletteOf(context);
      final text = Theme.of(context).textTheme;

      return AppDetailPage(
        title: 'Appearance',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              title: 'Choose your palette',
              icon: Icons.palette_outlined,
              description:
                  'Distinct colorways for time in the garage and out on the road.',
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            AppSurface(
              color: palette.accentSurface,
              child: Row(
                children: [
                  AppIconBadge(
                    icon: Icons.check_rounded,
                    surface: palette.surface,
                    foreground: palette.accentForeground,
                  ),
                  const SizedBox(width: AppSpacing.iconGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText(
                          'Current palette',
                          style: text.bodySmall?.copyWith(
                            color: palette.accentForeground,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        TrText(
                          identity.label,
                          style: text.titleMedium?.copyWith(
                            color: palette.accentForeground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TrText(
                    identity.isDark ? 'Dark' : 'Light',
                    style: text.labelMedium?.copyWith(
                      color: palette.accentForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            AppThemeGallery(
              selected: selected,
              identities: ThemeIdentities.current,
              labelFor: (preset) => ThemeIdentities.of(preset).label,
              onSelected: controller.updateThemePreset,
            ),
          ],
        ),
      );
    });
  }
}
