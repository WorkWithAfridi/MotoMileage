# Screen Inventory

Source: `lib/app/views/`. "New" marks redesign-created widgets.

| # | Screen / widget | File | Purpose | Redesign target |
|---|---|---|---|---|
| 1 | `StartupGateView` | `views/startup_gate_view.dart` | Root gate; 1400 ms splash then `Get.offAll` | New visual, same flow |
| 2 | `SplashView` | `views/splash_view.dart` | Branded loading (embedded in #1) | New visual |
| 3 | `OnboardingView` | `views/onboarding_view.dart` | 6-page walkthrough, `PageController` | New visual, same pages |
| 4 | `HomeShellView` | `views/home_shell_view.dart` | App shell: header, 4 tabs, FAB, bottom nav, empty state | New header + floating nav; 5 tabs |
| 5 | `DashboardView` | `views/dashboard_view.dart` | 14 cards + 5 charts + station snapshot + tip | **Moved to Insights tab**; metrics preserved |
| 6 | `HomeView` (New) | `views/home_view.dart` | Approved composition: hero mileage, quick actions, monthly overview, upcoming maintenance | Build in Phase 2 |
| 7 | `FuelLogsView` | `views/fuel_logs_view.dart` | Chronological fuel history + edit/delete | Phase 3 |
| 8 | `MaintenanceView` | `views/maintenance_view.dart` | Service history + due banner + edit/delete | Phase 4 |
| 9 | `SettingsView` | `views/settings_view.dart` | Preferences, data tools, demo, reset | Phase 4/6 |
| 10 | `TipsView` | `views/tips_view.dart` | Tips library, segmented fuel/maintenance | Phase 4 |
| 11 | `FuelStationReportView` | `views/fuel_station_report_view.dart` | Per-station spend/mileage report | Phase 4 |
| 12 | `BikeFormSheet` | `views/widgets/bike_form_sheet.dart` | Add/edit bike bottom sheet | Phase 4/6 |
| 13 | `FuelEntryFormSheet` | `views/widgets/fuel_entry_form_sheet.dart` | Add/edit fuel bottom sheet | Phase 3 |
| 14 | `MaintenanceFormSheet` | `views/widgets/maintenance_form_sheet.dart` | Add/edit service bottom sheet | Phase 4 |
| 15 | `AppDropdownFormField<T>` | `views/widgets/app_dropdown_form_field.dart` | Themed menu picker | Shared component |
| 16 | `SummaryCard` | `views/widgets/summary_card.dart` | Metric card (dashboard only) | Replaced by `AppMetricCard` |
| 17 | `AppFloatingNavigation` (New) | `design_system/components/` | Pill nav, expanded active tab | Build in Phase 2 |

## Navigation destinations (current → redesigned)

Current 4: Dashboard, Fuel, Maintenance, Settings.
Redesigned 5: **Home (new)**, Fuel, Maintenance, **Insights (existing Dashboard)**,
Settings. No destination removed; the new Home tab is added and analytics are
preserved in Insights.

## Supporting surfaces to apply design system to

Empty states (no bikes / no logs / no stations / not enough data), error states
(restore failure), loading (splash), search/filter (none today), date pickers,
confirmation dialogs (restore/demo/reset), info bottom sheets, snackbars,
validation messages, theme gallery (new), responsive breakpoints 320/360/390/
430/600+ dp.
