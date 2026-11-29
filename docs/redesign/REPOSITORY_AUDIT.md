# Repository Audit (baseline — 2026-11-29)

All findings read directly from source. Absolute root:
`/Users/kyoto/Developer/MotoMileage`.

## Stack & versions

- Flutter `3.50.0` stable, Dart `3.14.0`; SDK constraint `^3.10.7`; app `1.1.1+4`.
- Dependencies: `get ^4.7.3`, `sqflite ^2.4.6`, `path ^1.9.1`, `intl ^0.20.2`,
  `uuid ^4.5.3`, `path_provider ^2.1.5`, `share_plus ^13.3.1`,
  `fl_chart ^1.3.1`, `flutter_staggered_grid_view ^0.7.0`,
  `flutter_localizations` (sdk).
- No localization generator package; `translations.g.dart` is hand-wired GetX data.
- No font assets, no notification packages, no network/auth/analytics packages.

## Architecture

- `main.dart` initializes `LocalStorageService` (singleton, permanent) then
  `InitialBinding.dependencies()` then `runApp(MotoMileageApp)`.
- GetX DI: repositories/services `lazyPut(fenix: true)`; controllers `put(permanent: true)`.
- Navigation: no named routes. `StartupGateView` is `home:`; three `Get.offAll`
  transitions (startup → onboarding/home, onboarding → home); secondary screens
  via `Navigator.push(MaterialPageRoute)`.
- State: `RxList`/`Rx`/`RxnString`, `Obx`, `GetView<T>`, `Get.find`.
- Persistence: `motomileage.db`, single `kv_store(key TEXT PRIMARY KEY, value TEXT)`
  table, version 1, no `onUpgrade`. JSON lists/maps stored as text; all rows cached
  in memory at startup.

## Screen inventory

See `SCREEN_INVENTORY.md`. Summary: startup gate + embedded splash, 6-page
onboarding, home shell (4 tabs), 2 pushed detail screens (Tips, Fuel Station
Report), 4 form/bottom sheets (bike, fuel, maintenance) plus info sheets.

## Theme inventory

14 presets, 9 light / 5 dark, default `arcticBlue`. See `THEME_INVENTORY.md`.

## Localization

9 languages: `en, zh, hi, es, fr, bn, pt, ru, id`. ~725 keys per locale with
regex-based parameterized translations. `TrText` / `'key'.tx`. Resolution:
saved code → device locale → `en`; region subtags intentionally dropped.

## Preferences

- Currency: free-text prefix string (default `USD`).
- Decimal precision: 0–4 (default 2).
- Distance unit `km|miles`, fuel unit `liters|gallons`: **defaults applied only
  on bike creation**; actual units are per-bike. No conversions anywhere.
- Refill reminder interval: `double` (default 250), pure in-app computation.
- Theme preset persisted by enum name; legacy `darkMode` migration exists.
- `onboardingSeen` bool; `activeBikeId`.

## Data & calculations (immutable)

- Chronological fuel recalculation on add/edit/delete: sort by date then
  odometer; first entry clears trip/mileage/costPerDistance; later entries:
  `trip = current.odometer - previous.odometer`, valid only when `> 0`;
  `mileage = trip / fuelQuantity` when valid & quantity > 0;
  `costPerDistance = totalCost / trip` when valid;
  `pricePerUnit = totalCost / fuelQuantity` when quantity > 0.
- Duplicate implementation in `demo_data_service._withCalculatedFields`
  (date-only sort) must stay in sync.
- Maintenance due: `nextDueOdometer != null && currentOdometer >= nextDue`.
- Dashboard metrics: simple aggregates over stored derived fields; see
  `dashboard_controller.dart:14–141`.
- Backup payload: `bikes`, `active_bike_id`, `settings`, `fuelLogs`, `maintenance`.
  Restore clears all storage first (including `onboardingSeen`) and does not
  recalculate. CSV export: 8 localized columns, active bike only. No CSV import.

## Baseline health

- `flutter analyze`: 21 **pre-existing** `deprecated_member_use` infos only
  (Flutter 3.50 deprecates `flutter/material.dart` in favor of `material_ui`);
  no warnings/errors.
- `flutter test`: 11 tests pass (3 files). Coverage gaps: fuel recalculation,
  backup/restore, CSV, dashboard metrics, deletion cascade — no regression net.
- Git: clean except pre-existing uncommitted `.vscode/settings.json` (preserved).
  Integration branch `redesign/motomileage-v2` created from `master`.
- No emulator/screenshot tooling verified — visual gates pending.

## Risks

1. Two calculation copies; changing one breaks parity.
2. Derived fields are stored, not computed on load; stale backups possible.
3. `clearX` flags in `copyWith` are load-bearing.
4. Dashboard view (1208 lines) recomputes charts inline; controller helpers unused.
5. Tab switching via `AnimatedSwitcher` discards per-tab scroll state.
6. Hard-coded chart colors bypass theming.
