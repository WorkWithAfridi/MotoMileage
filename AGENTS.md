# AGENTS.md

Guidance for AI coding agents working in this repository.

## Project Snapshot

Moto Mileage is an offline-first Flutter app for motorcycle fuel tracking, mileage analytics, maintenance logs, reminders, CSV export, and local JSON backup/restore. It intentionally avoids backend services, accounts, and cloud sync; all app state is local to the device.

Primary stack:

- Flutter with Material 3
- Dart SDK `^3.10.7`
- GetX for state management, navigation, and dependency injection
- `sqflite` as the local database engine
- JSON payloads stored in a SQLite-backed key/value table
- `fl_chart`, `flutter_staggered_grid_view`, `intl`, `uuid`, `path_provider`, and `share_plus`

## Repository Map

- `lib/main.dart` initializes Flutter, `LocalStorageService`, GetX bindings, and `MotoMileageApp`.
- `lib/app/app.dart` defines the root `GetMaterialApp`, theme wiring, and startup gate.
- `lib/app/bindings/initial_binding.dart` owns dependency registration. Add new repositories, services, and controllers here.
- `lib/app/constants.dart` contains storage keys and domain enums.
- `lib/app/models/` contains serializable domain models with `copyWith`, `toMap`, and `fromMap`.
- `lib/app/repositories/` provides persistence abstractions over `LocalStorageService`.
- `lib/app/services/` contains storage, backup, export, and demo-data utilities.
- `lib/app/controllers/` coordinates app state, business rules, and derived metrics.
- `lib/app/views/` contains screens, sheets, and reusable widgets.
- `lib/app/theme/` contains `AppTheme`, which maps the ZORA palette onto Material 3 for light and dark.
- `lib/app/design_system/` contains tokens (including generated ZORA tokens), the `AppPalette` theme extension and shared components.
- `lib/app/utils/` contains formatting and asset helpers.
- `test/` covers controllers, backup, localization and the design system (theme, typography, spacing, flat surfaces); add targeted tests when business logic or shared UI changes.
- Platform folders (`android`, `ios`, `macos`, `linux`, `windows`, `web`) are Flutter-generated unless explicitly changed for platform behavior.

## Architecture Rules

- Keep the existing layer boundaries:
  - Views render UI and call controller methods.
  - Controllers own business logic, reactive state, sorting, recalculation, and workflow coordination.
  - Repositories load and save domain data.
  - Services handle cross-cutting utilities such as storage, backup, CSV export, and demo data.
  - Models stay plain and serializable.
- Use GetX patterns already present in the codebase: `Rx`, `RxList`, `RxnString`, `Obx`, `Get.find`, `Get.put`, and `Get.lazyPut`.
- Register new dependencies in `InitialBinding`; avoid ad hoc instantiation in views.
- Preserve the offline-first/no-account product model unless the task explicitly changes that direction.
- Keep data scoped by bike ID. Fuel logs and maintenance entries use `StorageKeys.fuelLogs(bikeId)` and `StorageKeys.maintenance(bikeId)`.

## Persistence Conventions

`LocalStorageService` opens `motomileage.db` and stores values in the `kv_store` table. Although SQLite is used, most app data is serialized as JSON lists or maps.

When adding persistent data:

- Add constants to `StorageKeys` for shared keys.
- Prefer `setJsonMap`, `getJsonMap`, `setJsonList`, and `getJsonList`.
- Keep model `toMap`/`fromMap` backward tolerant where possible.
- Update backup and restore behavior in `BackupService` when new user data must survive export/import.
- Consider demo data if the new feature affects showcase flows.

## Domain Behavior To Preserve

- Fuel entries are recalculated as a chronological chain after add, edit, or delete.
- The first fuel entry has no trip distance or mileage because there is no prior odometer baseline.
- A valid trip requires the current odometer to be greater than the previous odometer.
- `pricePerUnit` is computed from `totalCost / fuelQuantity` when fuel quantity is positive.
- `costPerDistance` is computed only for valid positive trip distance.
- Maintenance due status depends on `nextDueOdometer` compared with current odometer.
- Deleting a bike must delete bike-scoped fuel and maintenance data.

## UI Guidance

The app follows the **ZORA Design Skill** (v2.1.0, installed at `.agents/skills/zora-studio/`). For UI work read `docs/design/DESIGN_SYSTEM.md`, `docs/design/tokens.json` and the skill's `references/` before changing screens or components.

- **Black and white only.** Every app-owned colour is black, white or an equal-channel gray, including focus, status, charts and illustrations made from UI primitives. Only media (the app icon, store badges, screenshots) keeps its own colours. `test/theme_test.dart` fails on any chromatic role.
- **Tokens flow one way:** `docs/design/tokens.json` → `python .agents/skills/zora-studio/scripts/studio.py tokens --tokens docs/design/tokens.json --out lib/app/design_system/tokens/generated --format dart` → `StudioPalettes` (`lib/app/design_system/theme/studio_palettes.dart`) → `AppPalette` ThemeExtension → `AppTheme`. Never edit the generated file; never put raw colours in views or components.
- **Themes:** one design in light and dark, chosen by `AppSettings.themeMode` (System / Light / Dark, default System). Legacy `themePreset` values remain readable only to migrate older settings to the matching brightness.
- **Typography:** Manrope for headings and the hero metric, Inter for body, controls and figures, tabular numerals for compared values. Use `TextTheme` roles and `AppTypography.metric` / `heroMetric`; cap weights at 700.
- **Status without colour:** convey due, overdue, success and errors through wording, glyphs, outlines and position. Use `AppNotice` for attention banners and the outlined status chip in `AppMaintenanceTile`. Charts separate series by lightness steps (`AppChartColors.monoRamp`), gaps and text legends.
- **Primary action is ink:** filled buttons, the FAB and the selected nav indicator use the inverse fill (`primaryAccent` / `onPrimaryAccent`). Secondary actions are outlined or quiet. Keyboard focus must stay visible: ink overlay plus a 2 dp ring (an inset paper ring on ink fills).
- Reuse existing widgets from `lib/app/views/widgets` and `lib/app/design_system/components` before adding new UI primitives: `AppSurface`, `AppIconBadge`, `AppPageHeader`, `AppMetricCard`, `AppNotice`, `AppSettingsSection`, `AppChartCard`.
- Open bike, fuel, and maintenance add/edit flows with `AppFormPage`, using `AppFormIntro`, `AppFormSection`, and the persistent Save/Cancel bar. Use `AppDetailPage` for explanatory content. Both keep app-bar back navigation and keyboard-safe scrolling. Do not use modal bottom sheets for these flows.
- Navigation: the flat docked `AppFloatingNavigation` bar on phones and `AppNavigationRail` from 600 dp; labels always visible.
- Geometry: radii compact 8, control 12, card 16, modal 24, pill. Use semantic `AppSpacing` roles and `AppInsets`: page/card insets 20 px, card/form gaps 16 px, grid gaps 12 px, section gaps 32 px. Let each card own its padding; do not add nested padding or trailing gaps that duplicate it. Touch targets are at least 48 dp.
- Card grids must size every card to the tallest natural card in that entire grid, across all rows. Reuse `AppEqualHeightGrid`; do not use masonry layouts or fixed heights for card grids.
- Keep every surface flat. Do not add elevation, drop shadows, gradients or decorative watermark artwork to cards, navigation, buttons, menus, dialogs, sheets, or suggestions; separate content with the canvas/surface contrast, hairline borders and spacing.
- Motion: 100/180/250/350 ms with the ZORA standard, enter and exit curves (`AppMotion`), no overshoot, and zero duration when the system disables animations.
- Make mobile layouts dense, readable, and practical for repeated logging.
- Promotional screenshots live under `assets/MotoMileage - Promotional Images/`; app store badges live under `assets/png/`.

## Quality Checks

Before handing off code changes, run the relevant checks:

```bash
dart format lib test
flutter analyze
flutter test
```

For platform or dependency work, also run:

```bash
flutter pub get
flutter build apk --debug
flutter build ios --debug --no-codesign
```

Use the narrower set that fits the change when time is limited, and report any checks that could not be run.

## Editing Expectations

- Prefer small, focused changes that follow nearby code style.
- Do not rewrite generated platform files unless the task requires platform configuration.
- Do not introduce network, auth, analytics, or cloud sync dependencies without an explicit product request.
- Avoid unrelated refactors and formatting churn.
- Update README or this file when setup, architecture, or major workflows change.
- Add or update tests when changing calculations, serialization, backup/restore, controller behavior, or data deletion.

