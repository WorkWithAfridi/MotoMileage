import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../calculations/fuel_math.dart';
import '../calculations/reminder_plan.dart';
import '../calculations/service_plan.dart';
import '../design_system/theme/studio_palettes.dart';
import '../design_system/theme/app_palette.dart';
import '../localization/app_translations.dart';
import '../repositories/fuel_repository.dart';
import '../repositories/maintenance_repository.dart';
import '../repositories/records_repository.dart';
import '../services/backup_service.dart';
import '../services/demo_data_service.dart';
import '../services/home_widget_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../utils/service_text.dart';
import '../utils/units.dart';
import 'bike_controller.dart';
import 'dashboard_controller.dart';
import 'fuel_controller.dart';
import 'maintenance_controller.dart';
import 'records_controller.dart';
import 'settings_controller.dart';

/// Actions that replace the whole data set, and the one place that pushes
/// changes out to notifications and home screen widgets.
class AppDataController extends GetxController {
  AppDataController({
    required this.storage,
    required this.backup,
    required this.demo,
    required this.notifications,
    required this.widgets,
    required this.settings,
    required this.bikes,
    required this.fuel,
    required this.maintenance,
    required this.records,
    required this.dashboard,
  });

  final LocalStorageService storage;
  final BackupService backup;
  final DemoDataService demo;
  final NotificationService notifications;
  final HomeWidgetService widgets;
  final SettingsController settings;
  final BikeController bikes;
  final FuelController fuel;
  final MaintenanceController maintenance;
  final RecordsController records;
  final DashboardController dashboard;

  Timer? _pending;

  @override
  void onInit() {
    super.onInit();
    everAll([
      settings.settings,
      bikes.bikes,
      bikes.activeBikeId,
      fuel.entries,
      maintenance.entries,
      maintenance.schedules,
      records.notes,
      records.documents,
    ], (_) => scheduleSync());
  }

  @override
  void onClose() {
    _pending?.cancel();
    super.onClose();
  }

  Future<void> reloadAll() async {
    settings.reload();
    await bikes.reload();
    await fuel.reloadActiveBike();
    await maintenance.reloadActiveBike();
    await records.reloadActiveBike();
  }

  Future<void> loadDemoData() async {
    await demo.populateDemoData();
    await reloadAll();
  }

  Future<void> restoreBackup(BackupPreview preview) async {
    await backup.restore(preview);
    await reloadAll();
  }

  Future<void> resetAll() async {
    await storage.clear();
    await reloadAll();
  }

  /// One save touches several lists, so wait for them to settle.
  void scheduleSync() {
    _pending?.cancel();
    _pending = Timer(const Duration(milliseconds: 400), sync);
  }

  Future<void> sync() async {
    try {
      await notifications.sync(
        ReminderPlan.build(
          settings: settings.settings.value,
          bikes: _reminderInputs(),
          now: DateTime.now(),
        ),
      );
      await widgets.sync(_widgetSnapshot());
    } catch (error) {
      // Records are already saved; a launcher or alarm problem must not
      // surface as a failed save.
      debugPrint('Could not update reminders or widgets: $error');
    }
  }

  /// Reads every bike, not only the active one.
  List<BikeReminderInput> _reminderInputs() {
    final fuelRepository = Get.find<FuelRepository>();
    final serviceRepository = Get.find<MaintenanceRepository>();
    final recordsRepository = Get.find<RecordsRepository>();
    final now = DateTime.now();
    return [
      for (final bike in bikes.bikes)
        () {
          final entries = serviceRepository.loadEntries(bike.id);
          final readings = DashboardController.readingsOf(
            fuel: fuelRepository.loadFuelLogs(bike.id),
            services: entries,
            notes: recordsRepository.loadNotes(bike.id),
          );
          final latest = DashboardController.latestOf(readings);
          return BikeReminderInput(
            bikeId: bike.id,
            bikeName: bike.name,
            isActive: bike.id == bikes.activeBikeId.value,
            services: ServicePlan.build(
              entries: entries,
              schedules: serviceRepository.schedulesOf(bike.id),
              odometer: latest?.odometer,
              now: now,
            ),
            documents: recordsRepository.loadDocuments(bike.id),
            dailyDistance: FuelMath.dailyDistance(readings),
            lastReading: latest?.date,
          );
        }(),
    ];
  }

  Map<String, Object?> _widgetSnapshot() {
    final bike = bikes.activeBike;
    final units = Units.of(bike);
    final average = dashboard.averageMileage;
    final range = dashboard.range;
    Map<String, int> colors(AppPalette palette) => {
      'paper': palette.background.toARGB32(),
      'ink': palette.primaryText.toARGB32(),
      'muted': palette.secondaryText.toARGB32(),
      'rule': palette.outline.toARGB32(),
      'signal': palette.signal.toARGB32(),
      'signalText': palette.signalText.toARGB32(),
    };
    return {
      'themeMode': settings.settings.value.themeMode.name,
      'colors': {
        'light': colors(StudioPalettes.light),
        'dark': colors(StudioPalettes.dark),
      },
      'bike': bike?.name,
      'odometer': dashboard.odometer == null
          ? null
          : units.distance(dashboard.odometer!),
      'average': average == null ? null : units.number(average, 1),
      'mileageUnit': units.mileageUnit,
      'range': range == null
          ? null
          : 'About @distance left'.txParams({
              'distance': units.distance(range.distanceLeft),
            }),
      'empty': 'Open the app to add a bike.'.tx,
      'noServices': 'No services planned yet.'.tx,
      'noAverage': 'Log two full tanks to see this.'.tx,
      'averageLabel': 'Average mileage'.tx,
      'logFuel': 'Log fuel'.tx,
      'services': [
        for (final item
            in dashboard.services
                .where((item) => item.state != ServiceState.unscheduled)
                .take(4))
          {
            'title': item.title.tx,
            'detail': ServiceText.due(item, units),
            'progress': item.progress ?? 0,
            'overdue': item.state == ServiceState.overdue,
          },
      ],
    };
  }
}
