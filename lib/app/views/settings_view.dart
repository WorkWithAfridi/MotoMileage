import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/app_data_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/components/app_settings_section.dart';
import '../design_system/components/app_theme_gallery.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../models/app_settings.dart';
import '../services/backup_service.dart';
import '../services/csv_export_service.dart';
import '../services/home_widget_service.dart';
import '../utils/share_utils.dart';
import 'appearance_view.dart';
import 'onboarding_view.dart';
import 'tips_view.dart';
import 'widgets/app_dropdown_form_field.dart';
import 'widgets/app_routes.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _controller = Get.find<SettingsController>();
  final _data = Get.find<AppDataController>();
  late final _currency = TextEditingController(
    text: _controller.settings.value.currencySymbol,
  );

  @override
  void dispose() {
    _currency.dispose();
    super.dispose();
  }

  /// The system asks for permission only when a reminder is first turned on.
  Future<void> _setReminder(bool value, AppSettings next) async {
    if (value && !await _data.notifications.requestPermission()) {
      if (!mounted) return;
      showAppMessage(
        context,
        '',
        'Notifications are off for this app. Turn them on in the phone settings.',
      );
      return;
    }
    await _controller.updateSettings(next);
  }

  Future<void> _pin(HomeWidgetKind kind) async {
    await _data.sync();
    final asked = await _data.widgets.pin(kind);
    if (!asked && mounted) {
      showAppMessage(
        context,
        '',
        'Long-press your home screen and choose Widgets to add it.',
      );
    }
  }

  Future<void> _backup() => shareBytes(
    utf8.encode(_data.backup.exportBackupJson()),
    'motomileage_backup.json',
  );

  Future<void> _exportCsv() => shareBytes(
    utf8.encode(
      Get.find<CsvExportService>().buildFuelLogsCsv(
        Get.find<FuelController>().entries,
      ),
    ),
    'fuel_logs.csv',
  );

  Future<void> _restore() async {
    final BackupPreview preview;
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'JSON',
            extensions: ['json'],
            // Some file apps report a shared .json as plain text or bytes.
            mimeTypes: [
              'application/json',
              'text/plain',
              'application/octet-stream',
            ],
            uniformTypeIdentifiers: ['public.json', 'public.plain-text'],
          ),
        ],
      );
      if (file == null) return;
      preview = _data.backup.read(utf8.decode(await file.readAsBytes()));
    } on BackupException catch (error) {
      if (mounted) showAppMessage(context, '', error.message);
      return;
    } catch (_) {
      if (mounted) {
        showAppMessage(context, '', BackupException.unreadable.message);
      }
      return;
    }
    if (!mounted) return;
    final confirmed = await confirmAppAction(
      context,
      title: 'Replace everything?',
      message:
          'Bikes: @bikes. Refuels: @fuel. Services: @services. Other records: @others. They replace what is on this phone now.'
              .txParams({
                'bikes': preview.bikes,
                'fuel': preview.fuelLogs,
                'services': preview.services,
                'others': preview.others,
              }),
      confirmLabel: 'Restore',
    );
    if (!confirmed) return;
    try {
      await _data.restoreBackup(preview);
      if (mounted) {
        showAppMessage(context, '', 'Backup restored successfully.');
      }
    } catch (_) {
      if (mounted) {
        showAppMessage(
          context,
          '',
          'The backup could not be restored. Your data was not changed.',
        );
      }
    }
  }

  Future<void> _loadDemo() async {
    final confirmed = await confirmAppAction(
      context,
      title: 'Load Demo Data',
      message:
          'This will replace your current local data with demo entries. Your current data will be lost forever. Are you sure?',
      confirmLabel: 'Replace & Load',
    );
    if (!confirmed) return;
    await _data.loadDemoData();
    if (mounted) {
      showAppMessage(context, '', 'Sample data loaded for testing.');
    }
  }

  Future<void> _reset() async {
    final confirmed = await confirmAppAction(
      context,
      title: 'Reset All Data',
      message:
          'This will permanently delete all bikes, logs, papers, and settings from this device.',
      confirmLabel: 'Reset',
    );
    if (!confirmed) return;
    await _data.resetAll();
    if (mounted) {
      showAppMessage(context, '', 'All local app data has been removed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TrText('Settings')),
      body: Obx(() {
        final current = _controller.settings.value;
        return PaperScroll(
          storageKey: 'settings-scroll',
          children: [
            AppSettingsSection(
              title: 'Look and language',
              children: [
                AppSettingsAction(
                  label: 'Appearance',
                  icon: Icons.contrast_rounded,
                  detail: appThemeModeLabel(current.themeMode),
                  onPressed: () =>
                      openPage<void>(context, const AppearanceView()),
                ),
                const SizedBox(height: AppSpacing.md),
                AppDropdownFormField<String>(
                  initialValue: AppTranslations.resolveLocale(
                    current.languageCode,
                    Get.deviceLocale,
                  ).languageCode,
                  decoration: InputDecoration(labelText: 'App Language'.tx),
                  items: [
                    for (final code in AppTranslations.supportedLanguageCodes)
                      DropdownMenuItem(
                        value: code,
                        child: Text(
                          AppTranslations.languageNames[code] ?? code,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) _controller.updateLanguageCode(value);
                  },
                ),
              ],
            ),
            AppSettingsSection(
              title: 'Reminders',
              subtitle: 'Made on this phone. Nothing is sent anywhere.',
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const TrText('Services coming up'),
                  value: current.serviceReminders,
                  onChanged: (value) => _setReminder(
                    value,
                    current.copyWith(serviceReminders: value),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const TrText('Papers about to expire'),
                  value: current.documentReminders,
                  onChanged: (value) => _setReminder(
                    value,
                    current.copyWith(documentReminders: value),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const TrText('Odometer check-in'),
                  subtitle: const TrText('After two weeks without a reading.'),
                  value: current.odometerCheckIn,
                  onChanged: (value) => _setReminder(
                    value,
                    current.copyWith(odometerCheckIn: value),
                  ),
                ),
              ],
            ),
            if (_data.widgets.isSupported)
              AppSettingsSection(
                title: 'Home screen',
                children: [
                  AppSettingsAction(
                    label: 'Add the service widget',
                    icon: Icons.widgets_outlined,
                    detail: 'Next services, with a + for fuel',
                    onPressed: () => _pin(HomeWidgetKind.service),
                  ),
                  AppSettingsAction(
                    label: 'Add the mileage widget',
                    icon: Icons.speed_outlined,
                    detail: 'Average mileage and range',
                    onPressed: () => _pin(HomeWidgetKind.mileage),
                  ),
                ],
              ),
            AppSettingsSection(
              title: 'Units & Currency',
              subtitle: 'Defaults applied when a new bike is created.',
              children: [
                AppFormFieldRow(
                  children: [
                    TextField(
                      controller: _currency,
                      decoration: InputDecoration(
                        labelText: 'Currency Symbol'.tx,
                      ),
                      onChanged: (value) {
                        final trimmed = value.trim();
                        if (trimmed.isEmpty) return;
                        _controller.updateCurrencySymbol(trimmed);
                      },
                    ),
                    AppDropdownFormField<int>(
                      initialValue: current.decimalPrecision,
                      decoration: InputDecoration(
                        labelText: 'Decimal Precision'.tx,
                      ),
                      items: [
                        for (final value in const [0, 1, 2, 3, 4])
                          DropdownMenuItem(value: value, child: Text('$value')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _controller.updateDecimalPrecision(value);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                AppFormFieldRow(
                  children: [
                    AppDropdownFormField<DistanceUnit>(
                      initialValue: current.defaultDistanceUnit,
                      decoration: InputDecoration(labelText: 'Distance'.tx),
                      items: [
                        for (final unit in DistanceUnit.values)
                          DropdownMenuItem(
                            value: unit,
                            child: TrText(unit.name.toUpperCase()),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _controller.updateDefaultDistanceUnit(value);
                        }
                      },
                    ),
                    AppDropdownFormField<FuelUnit>(
                      initialValue: current.defaultFuelUnit,
                      decoration: InputDecoration(labelText: 'Fuel'.tx),
                      items: [
                        for (final unit in FuelUnit.values)
                          DropdownMenuItem(
                            value: unit,
                            child: TrText(unit.name.toUpperCase()),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _controller.updateDefaultFuelUnit(value);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            AppSettingsSection(
              title: 'Your data',
              subtitle: 'It lives on this phone only, so keep a backup.',
              children: [
                AppSettingsAction(
                  label: 'Backup All Data (JSON)',
                  icon: Icons.backup_outlined,
                  onPressed: _backup,
                ),
                AppSettingsAction(
                  label: 'Restore from a backup file',
                  icon: Icons.restore_page_outlined,
                  detail: 'You see what is inside before anything changes.',
                  onPressed: _restore,
                ),
                AppSettingsAction(
                  label: 'Export Current Bike Logs (CSV)',
                  icon: Icons.table_chart_outlined,
                  onPressed: _exportCsv,
                ),
                AppSettingsAction(
                  label: 'Load Demo Data',
                  icon: Icons.play_arrow_rounded,
                  onPressed: _loadDemo,
                ),
                AppSettingsAction(
                  label: 'Reset All Data',
                  icon: Icons.delete_forever_outlined,
                  onPressed: _reset,
                ),
              ],
            ),
            AppSettingsSection(
              title: 'Learn',
              children: [
                AppSettingsAction(
                  label: 'Open Tips',
                  icon: Icons.menu_book_outlined,
                  onPressed: () => openPage<void>(context, const TipsView()),
                ),
                AppSettingsAction(
                  label: 'How this app thinks',
                  icon: Icons.explore_outlined,
                  onPressed: () => openPage<void>(
                    context,
                    const OnboardingView(isReplay: true),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
