import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'controllers/settings_controller.dart';
import 'localization/app_translations.dart';
import 'theme/app_theme.dart';
import 'views/startup_gate_view.dart';

class MotoMileageApp extends StatelessWidget {
  const MotoMileageApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<SettingsController>();

    return Obx(() {
      final settings = settingsController.settings.value;
      final themeMode = AppTheme.themeModeOf(settings.themeMode);
      final locale = AppTranslations.resolveLocale(
        settings.languageCode,
        Get.deviceLocale,
      );
      return GetMaterialApp(
        title: 'Moto Mileage',
        translations: AppTranslations(),
        locale: locale,
        fallbackLocale: const Locale('en'),
        supportedLocales: AppTranslations.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        builder: (context, child) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: theme.colorScheme.surface,
              systemNavigationBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const StartupGateView(),
      );
    });
  }
}
