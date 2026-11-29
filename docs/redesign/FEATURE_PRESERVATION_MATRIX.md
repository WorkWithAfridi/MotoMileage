# Feature Preservation Matrix

Legend: **KEEP** = must remain unchanged; **REDESIGN** = new presentation, same
behavior; **MOVE** = reachable from a different place but not removed.

| Feature | Status | Where it lives today | Redesign handling |
|---|---|---|---|
| Bike create/edit/delete/switch | REDESIGN | `HomeShellView` app bar + `BikeFormSheet` | Header avatar/name with switch affordance; same sheets & controller calls |
| Fuel logging | REDESIGN | `FuelEntryFormSheet` + FAB | Home quick action + Fuel tab FAB; same sheet |
| Fuel history | REDESIGN | `FuelLogsView` | Transaction-history hierarchy; same edit/delete |
| Fuel recalculation chain | KEEP | `FuelController._persistWithRecalculation` | Untouched |
| Trip/mileage/price/cost formulas | KEEP | Fuel controller + demo service | Untouched |
| Maintenance logging | REDESIGN | `MaintenanceFormSheet` + FAB | Home quick action + Maintenance tab FAB |
| Maintenance due status | KEEP | `MaintenanceController.dueEntries` | New status visual, same rule |
| Refill reminder | KEEP | `FuelController.shouldShowRefillReminder` | Status visual, same threshold |
| Analytics (all charts & metrics) | MOVE | `DashboardView` | Retained in new **Insights** tab; no metric removed |
| Currency symbol / precision | KEEP | `SettingsController` | New settings grouping, same fields |
| Distance/fuel unit defaults | KEEP | per-bike + settings | New settings grouping; no conversion added |
| Localization (9 languages) | KEEP | `AppTranslations`, `TrText` | Every visible string stays wrapped in `TrText`/`.tx` |
| 14 theme presets & persistence | REDESIGN | `AppTheme.fromPreset` | Same identifiers, semantic palette per preset |
| Theme selection | REDESIGN | dropdown in `SettingsView` | Premium gallery; same controller call |
| Offline storage / SQLite | KEEP | `LocalStorageService` | Untouched |
| CSV export | REDESIGN | `CsvExportService` + settings action | Same service, redesigned appearance |
| JSON backup/restore | REDESIGN | `BackupService` + paste dialog | Same service & payload, redesigned flow |
| Demo data | KEEP | `DemoDataService` | Same seeding; redesigned entry point |
| Onboarding (6 pages) | REDESIGN | `OnboardingView` | Same flow, new visual system |
| Splash / startup gate | REDESIGN | `StartupGateView` + `SplashView` | Same timing & routing |
| Tips library | REDESIGN | `TipsView` | Same data & navigation |
| Fuel station report | REDESIGN | `FuelStationReportView` | Same grouping & math |
| Dialogs / sheets / menus | REDESIGN | various | Shared design-system components |
| Notifications | N/A | none exist | Do not add |

## Release blockers (must never regress)

Data loss · broken formulas · missing feature · broken theme · broken
localization · unusable navigation · significant overflow · new analyzer/test errors.
