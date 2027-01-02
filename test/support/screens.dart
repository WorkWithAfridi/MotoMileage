import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/controllers/dashboard_controller.dart';
import 'package:motomileage/app/controllers/fuel_controller.dart';
import 'package:motomileage/app/controllers/maintenance_controller.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/records_controller.dart';
import 'package:motomileage/app/views/appearance_view.dart';
import 'package:motomileage/app/views/bike_form_view.dart';
import 'package:motomileage/app/views/bike_view.dart';
import 'package:motomileage/app/views/document_form_view.dart';
import 'package:motomileage/app/views/expense_form_view.dart';
import 'package:motomileage/app/views/fuel_entry_form_view.dart';
import 'package:motomileage/app/views/fuel_station_report_view.dart';
import 'package:motomileage/app/views/insights_view.dart';
import 'package:motomileage/app/views/log_view.dart';
import 'package:motomileage/app/views/maintenance_form_view.dart';
import 'package:motomileage/app/views/month_recap_view.dart';
import 'package:motomileage/app/views/note_form_view.dart';
import 'package:motomileage/app/views/onboarding_view.dart';
import 'package:motomileage/app/views/schedule_form_view.dart';
import 'package:motomileage/app/views/service_view.dart';
import 'package:motomileage/app/views/settings_view.dart';
import 'package:motomileage/app/views/tips_view.dart';
import 'package:motomileage/app/views/today_view.dart';

/// Every screen, as the app opens it. Needs demo data.
Map<String, Widget Function()> allScreens() => {
  'today': () => const Scaffold(body: TodayView()),
  'service': () => const Scaffold(body: ServiceView()),
  'log': () => const Scaffold(body: LogView()),
  'insights': () => const Scaffold(body: InsightsView()),
  'bike': () => const BikeView(),
  'recap': () => MonthRecapView(month: Get.find<DashboardController>().now),
  'settings': () => const SettingsView(),
  'appearance': () => const AppearanceView(),
  'stations': () => const FuelStationReportView(),
  'tips': () => const TipsView(),
  'onboarding': () => const OnboardingView(),
  'fuel_new': () => const FuelEntryFormView(),
  'fuel_edit': () =>
      FuelEntryFormView(entry: Get.find<FuelController>().entries.first),
  'service_new': () => const MaintenanceFormView(),
  'service_edit': () => MaintenanceFormView(
    entry: Get.find<MaintenanceController>().entries.first,
  ),
  'schedule': () =>
      ScheduleFormView(status: Get.find<DashboardController>().services.first),
  'expense': () => ExpenseFormView(
    expense: Get.find<RecordsController>().expenses.firstOrNull,
  ),
  'note': () =>
      NoteFormView(note: Get.find<RecordsController>().notes.firstOrNull),
  'reading': () => const NoteFormView(reading: true),
  'document': () => DocumentFormView(
    document: Get.find<RecordsController>().documents.firstOrNull,
  ),
  'bike_new': () => const BikeFormView(),
  'bike_edit': () => BikeFormView(bike: Get.find<BikeController>().activeBike),
};
