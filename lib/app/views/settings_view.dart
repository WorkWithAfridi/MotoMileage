import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/app_tips_database.dart';
import '../design_system/components/app_settings_section.dart';
import '../design_system/components/app_theme_gallery.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/fuel_log_entry.dart';
import '../services/backup_service.dart';
import '../services/csv_export_service.dart';
import '../services/demo_data_service.dart';
import '../services/local_storage_service.dart';
import 'fuel_station_report_view.dart';
import 'onboarding_view.dart';
import 'tips_view.dart';
import 'widgets/app_dropdown_form_field.dart';

/// Settings organized into logical sections. Every control and workflow is the
/// original one; only grouping and presentation changed.
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final fuelController = Get.find<FuelController>();
    final bikeController = Get.find<BikeController>();
    final maintenanceController = Get.find<MaintenanceController>();
    final backupService = Get.find<BackupService>();
    final csvService = Get.find<CsvExportService>();
    final demoDataService = Get.find<DemoDataService>();
    final storageService = Get.find<LocalStorageService>();

    return Obx(() {
      final current = controller.settings.value;
      final palette = appPaletteOf(context);
      final refillDistanceUnit = _distanceUnitLabel(
        current.defaultDistanceUnit,
      );

      return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: ListView(
          key: const PageStorageKey('settings-scroll'),
          padding: AppInsets.tabPage,
          children: [
            AppSettingsSection(
              title: 'Units & Currency',
              icon: Icons.attach_money_rounded,
              subtitle: 'Defaults applied when a new bike is created.',
              children: [
                TextFormField(
                  initialValue: current.currencySymbol,
                  decoration: InputDecoration(
                    labelText: 'Currency Symbol'.tx,
                    prefixIcon: const Icon(Icons.currency_exchange_rounded),
                  ),
                  onChanged: (value) {
                    final trimmed = value.trim();
                    if (trimmed.isEmpty) return;
                    controller.updateCurrencySymbol(trimmed);
                  },
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                AppDropdownFormField<int>(
                  initialValue: current.decimalPrecision,
                  decoration: InputDecoration(
                    labelText: 'Decimal Precision'.tx,
                  ),
                  items: const [0, 1, 2, 3, 4]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: TrText('$value'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.updateDecimalPrecision(value);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                Row(
                  children: [
                    Expanded(
                      child: AppDropdownFormField<DistanceUnit>(
                        initialValue: current.defaultDistanceUnit,
                        decoration: InputDecoration(
                          labelText: 'Default Distance Unit'.tx,
                        ),
                        items: DistanceUnit.values
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: TrText(unit.name.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            controller.updateDefaultDistanceUnit(value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppDropdownFormField<FuelUnit>(
                        initialValue: current.defaultFuelUnit,
                        decoration: InputDecoration(
                          labelText: 'Default Fuel Unit'.tx,
                        ),
                        items: FuelUnit.values
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: TrText(unit.name.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            controller.updateDefaultFuelUnit(value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Language',
              icon: Icons.language_rounded,
              children: [
                AppDropdownFormField<String>(
                  initialValue: AppTranslations.resolveLocale(
                    current.languageCode,
                    Get.deviceLocale,
                  ).languageCode,
                  decoration: InputDecoration(labelText: 'App Language'.tx),
                  items: [
                    ...AppTranslations.supportedLanguageCodes.map(
                      (code) => DropdownMenuItem(
                        value: code,
                        child: TrText(
                          AppTranslations.languageNames[code] ?? code,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    controller.updateLanguageCode(value);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Reminders',
              icon: Icons.notifications_none_rounded,
              children: [
                TextFormField(
                  initialValue: current.refillReminderInterval.toString(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Refill Reminder Interval'.tx,
                    suffixText: refillDistanceUnit,
                    prefixIcon: const Icon(Icons.local_gas_station_outlined),
                  ),
                  onChanged: (value) {
                    final parsed = double.tryParse(value);
                    if (parsed != null && parsed > 0) {
                      controller.updateRefillReminderInterval(parsed);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Appearance',
              icon: Icons.palette_outlined,
              subtitle: 'Choose the look that suits your ride.',
              children: [
                AppThemeGallery(
                  selected: current.themePreset,
                  labelFor: _themePresetLabel,
                  onSelected: controller.updateThemePreset,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Explore',
              icon: Icons.explore_outlined,
              subtitle: 'Local guides and station insights.',
              children: [
                AppSettingsAction(
                  label: 'Open Tips',
                  icon: Icons.menu_book_outlined,
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => const TipsView()));
                  },
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                AppSettingsAction(
                  label: 'Open Fuel Station Report',
                  icon: Icons.local_gas_station_outlined,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const FuelStationReportView(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                TrText(
                  '${AppTipsDatabase.fuelTips.length + AppTipsDatabase.maintenanceTips.length} tips  |  ${_stationCount(fuelController.entries)} stations',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: palette.secondaryText),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Learn',
              icon: Icons.school_outlined,
              subtitle: 'Revisit onboarding walkthrough anytime.',
              children: [
                AppSettingsAction(
                  label: 'Open Onboarding',
                  icon: Icons.explore_outlined,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const OnboardingView(isReplay: true),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Data Management',
              icon: Icons.folder_shared_outlined,
              subtitle: 'Export or restore your local data.',
              children: [
                AppSettingsAction(
                  label: 'Export Current Bike Logs (CSV)',
                  icon: Icons.ios_share_outlined,
                  onPressed: () async {
                    final csv = csvService.buildFuelLogsCsv(
                      fuelController.entries,
                    );
                    final dir = await getTemporaryDirectory();
                    final file = File('${dir.path}/fuel_logs.csv');
                    await file.writeAsString(csv);
                    await SharePlus.instance.share(
                      ShareParams(
                        files: [XFile(file.path)],
                        text: 'Moto Mileage fuel logs CSV export'.tx,
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                AppSettingsAction(
                  label: 'Backup All Data (JSON)',
                  icon: Icons.backup_outlined,
                  onPressed: () async {
                    final json = backupService.exportBackupJson();
                    final dir = await getTemporaryDirectory();
                    final file = File('${dir.path}/motomileage_backup.json');
                    await file.writeAsString(json);
                    await SharePlus.instance.share(
                      ShareParams(
                        files: [XFile(file.path)],
                        text: 'Moto Mileage backup JSON'.tx,
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                AppSettingsAction(
                  label: 'Restore From JSON Text',
                  icon: Icons.restore_page_outlined,
                  onPressed: () => _restoreBackup(
                    context: context,
                    backupService: backupService,
                    controller: controller,
                    bikeController: bikeController,
                    fuelController: fuelController,
                    maintenanceController: maintenanceController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Demo Tools',
              icon: Icons.auto_awesome_outlined,
              iconColor: palette.primaryAccent,
              children: [
                AppSettingsAction(
                  label: 'Load Demo Data',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () async {
                    final shouldPopulate = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        titlePadding: AppInsets.dialogTitle,
                        contentPadding: AppInsets.dialogBody,
                        actionsPadding: AppInsets.dialogActions,
                        iconPadding: AppInsets.dialogIcon,
                        actionsOverflowButtonSpacing: AppSpacing.sm,
                        title: const TrText('Load Demo Data'),
                        content: const TrText(
                          'This will replace your current local data with demo entries. Your current data will be lost forever. Are you sure?',
                        ),
                        actions: [
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const TrText('Replace & Load'),
                          ),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const TrText('Cancel'),
                          ),
                        ],
                      ),
                    );
                    if (shouldPopulate != true) return;
                    await demoDataService.populateDemoData();
                    controller.reload();
                    await bikeController.reload();
                    await fuelController.reloadActiveBike();
                    await maintenanceController.reloadActiveBike();
                    if (!context.mounted) return;
                    showAppMessage(
                      context,
                      'Demo Ready'.tx,
                      'Sample data loaded for testing.'.tx,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            AppSettingsSection(
              title: 'Danger Zone',
              icon: Icons.warning_amber_rounded,
              iconColor: palette.error,
              children: [
                AppSettingsAction(
                  label: 'Reset All Data',
                  icon: Icons.delete_forever_outlined,
                  color: palette.error,
                  background: palette.error.withValues(alpha: 0.12),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        titlePadding: AppInsets.dialogTitle,
                        contentPadding: AppInsets.dialogBody,
                        actionsPadding: AppInsets.dialogActions,
                        iconPadding: AppInsets.dialogIcon,
                        actionsOverflowButtonSpacing: AppSpacing.sm,
                        title: const TrText('Reset All Data'),
                        content: const TrText(
                          'This will permanently delete all bikes, fuel logs, maintenance logs, and settings from this device.',
                        ),
                        actions: [
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const TrText('Reset'),
                          ),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const TrText('Cancel'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;
                    await storageService.clear();
                    controller.reload();
                    await bikeController.reload();
                    await fuelController.reloadActiveBike();
                    await maintenanceController.reloadActiveBike();
                    if (!context.mounted) return;
                    showAppMessage(
                      context,
                      'Data Reset'.tx,
                      'All local app data has been removed.'.tx,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Future<void> _restoreBackup({
    required BuildContext context,
    required BackupService backupService,
    required SettingsController controller,
    required BikeController bikeController,
    required FuelController fuelController,
    required MaintenanceController maintenanceController,
  }) async {
    final textController = TextEditingController();
    final restored = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        titlePadding: AppInsets.dialogTitle,
        contentPadding: AppInsets.dialogBody,
        actionsPadding: AppInsets.dialogActions,
        iconPadding: AppInsets.dialogIcon,
        actionsOverflowButtonSpacing: AppSpacing.sm,
        title: const TrText('Restore Backup'),
        content: TextField(
          controller: textController,
          minLines: 6,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: 'Paste backup JSON'.tx,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const TrText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const TrText('Restore'),
          ),
        ],
      ),
    );
    if (restored != true) return;

    try {
      await backupService.restoreBackupJson(textController.text);
      controller.reload();
      await bikeController.reload();
      await fuelController.reloadActiveBike();
      await maintenanceController.reloadActiveBike();
      if (!context.mounted) return;
      showAppMessage(
        context,
        'Restored'.tx,
        'Backup restored successfully.'.tx,
      );
    } catch (_) {
      if (!context.mounted) return;
      showAppMessage(context, 'Error'.tx, 'Backup JSON is invalid.'.tx);
    }
  }

  int _stationCount(List<FuelLogEntry> entries) {
    return entries
        .map((entry) => entry.stationName?.trim() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .length;
  }

  String _themePresetLabel(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.midnightTeal:
        return 'Midnight Teal (Dark)'.tx;
      case AppThemePreset.oceanLight:
        return 'Ocean Light'.tx;
      case AppThemePreset.forestMist:
        return 'Forest Mist'.tx;
      case AppThemePreset.sunsetSand:
        return 'Sunset Sand'.tx;
      case AppThemePreset.royalIndigo:
        return 'Royal Indigo (Dark)'.tx;
      case AppThemePreset.roseBlush:
        return 'Rose Blush'.tx;
      case AppThemePreset.volcanicAsh:
        return 'Volcanic Ash (Dark)'.tx;
      case AppThemePreset.arcticBlue:
        return 'Arctic Blue'.tx;
      case AppThemePreset.emeraldNight:
        return 'Emerald Night (Dark)'.tx;
      case AppThemePreset.citrusPop:
        return 'Citrus Pop'.tx;
      case AppThemePreset.lavenderHaze:
        return 'Lavender Haze'.tx;
      case AppThemePreset.graphiteMono:
        return 'Graphite Mono (Dark)'.tx;
      case AppThemePreset.iconEmberTeal:
        return 'Ember & Teal'.tx;
      case AppThemePreset.iconTealEmber:
        return 'Teal & Ember'.tx;
      case AppThemePreset.lavenderBloom:
        return 'Lavender Bloom'.tx;
      case AppThemePreset.lavenderNight:
        return 'Lavender Night'.tx;
      case AppThemePreset.mintDaybreak:
        return 'Mint Daybreak'.tx;
    }
  }

  String _distanceUnitLabel(DistanceUnit unit) =>
      unit == DistanceUnit.miles ? 'MILES' : 'KM';
}
