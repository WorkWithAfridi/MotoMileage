import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/settings_controller.dart';
import '../design_system/components/app_detail_page.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/components/app_theme_gallery.dart';
import '../design_system/tokens/app_metrics.dart';

class AppearanceView extends GetView<SettingsController> {
  const AppearanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.settings.value.themeMode;

      return AppDetailPage(
        title: 'Appearance',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppPageHeader(
              title: 'Theme',
              icon: Icons.contrast_rounded,
              description:
                  'Black and white, tuned separately for day and night riding.',
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            AppThemeGallery(
              selected: selected,
              onSelected: controller.updateThemeMode,
            ),
          ],
        ),
      );
    });
  }
}
