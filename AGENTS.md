# AGENTS.md

Guidance for AI coding agents working in this repository.

## Project Snapshot

Moto Mileage is an offline-first Flutter app for motorcycle fuel tracking, mileage analytics, service schedules, papers, costs, local reminders, Android home screen widgets, CSV/PDF export, and local JSON backup/restore. It intentionally avoids backend services, accounts, and cloud sync; all app state is local to the device.

Primary stack:

- Flutter with Material 3
- Dart SDK `^3.10.7`
- GetX for state management, navigation, and dependency injection
- `sqflite` as the local database engine
- JSON payloads stored in a SQLite-backed key/value table
- `fl_chart`, `intl`, `uuid`, `path_provider`, `share_plus`, `file_selector`, `flutter_local_notifications`, and `timezone`

## Repository Map

- `lib/main.dart` initializes Flutter, `LocalStorageService`, GetX bindings, and `MotoMileageApp`.
- `lib/app/app.dart` defines the root `GetMaterialApp`, theme wiring, and startup gate.
- `lib/app/bindings/initial_binding.dart` owns dependency registration. Add new repositories, services, and controllers here.
- `lib/app/constants.dart` contains storage keys and domain enums.
- `lib/app/calculations/` contains pure functions for mileage, range, service due state, reminders and milestones. Screens, notifications and widgets must read figures from here (through `DashboardController`) so they never disagree.
- `lib/app/models/` contains serializable domain models with `copyWith`, `toMap`, and `fromMap`.
- `lib/app/repositories/` provides persistence abstractions over `LocalStorageService`.
- `lib/app/services/` contains storage, backup, CSV and PDF export, notifications, the home widget bridge, and demo data.
- `lib/app/controllers/` coordinates app state, business rules, and derived metrics. `AppDataController` replaces whole data sets and pushes changes to reminders and widgets.
- `lib/app/views/` contains screens, sheets, and reusable widgets.
- `lib/app/theme/` contains `AppTheme`, which maps the palette onto Material 3 for light and dark.
- `lib/app/design_system/` contains tokens (including generated ones), the `AppPalette` theme extension and shared components.
- `lib/app/utils/` contains formatting, units and shared wording for due and expiry states.
- `test/` covers calculations, controllers, backup, rider flows, localization, and every screen at 320 dp in nine languages at 1x and 2x text. Use `test/support/harness.dart`, and add new screens to `test/support/screens.dart`; add targeted tests when business logic or shared UI changes.
- `android/app/src/main/kotlin/` contains the home screen widgets. They draw the last snapshot from `AppDataController`; keep its JSON keys and `WidgetStore.kt` in step (`test/flows_test.dart` checks them).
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
- Keep data scoped by bike ID. Add every new bike-scoped key to `StorageKeys.bikeScoped`, which bike deletion uses.

## Persistence Conventions

`LocalStorageService` opens `motomileage.db` and stores values in the `kv_store` table. Although SQLite is used, most app data is serialized as JSON lists or maps.

When adding persistent data:

- Add constants to `StorageKeys` for shared keys.
- Prefer `setJsonMap`, `getJsonMap`, `setJsonList`, and `getJsonList`.
- Keep model `toMap`/`fromMap` backward tolerant where possible.
- Update backup and restore behavior in `BackupService` when new user data must survive export/import.
- Consider demo data if the new feature affects showcase flows.

## Domain Behavior To Preserve

- Derived fuel fields are recalculated for the whole chain after add, edit, or delete.
- Mileage and cost per distance exist only on a full tank that closes a stretch from an earlier full tank. Partial refuels add to the next full tank; a missed refuel breaks the chain once.
- Average mileage is total distance over total fuel, never the mean of the tanks.
- The odometer is the highest reading in any record: fuel, service or note.
- A service schedule is due by distance or months, whichever comes first, and counts from the latest log of that job. "Soon" starts at 90%.
- A missing schedules key means "derive them from old `nextDueOdometer` values"; an empty list means the rider removed them. Keep that difference in backups.
- Reading a backup must never write. Restoring replaces everything in one transaction or changes nothing. Version 1 files must keep working.
- Notification permission is requested only when a rider turns a reminder on. Notification text holds no costs.
- Deleting a bike must delete all its bike-scoped data.

## UI Guidance

The app uses its own **paper and signal** look on top of the ZORA Design Skill (`.agents/skills/zora-studio/`). Read `docs/design/DESIGN_SYSTEM.md` and `docs/design/tokens.json` before changing screens or components; where they differ from ZORA, they win.

- **Colour has two jobs.** `palette.signal` (orange) marks only today, something overdue or expiring, and the live bike; `signalText` is its readable step for overdue and expired wording. `costFuel`, `costService` and `costOther` fill marks in the Insights charts. Everything else is warm paper and ink. Never use these for button fills. `test/theme_test.dart` checks the roles.
- **Tokens flow one way:** `docs/design/tokens.json` → `python .agents/skills/zora-studio/scripts/studio.py tokens --tokens docs/design/tokens.json --out lib/app/design_system/tokens/generated --format dart` → `StudioPalettes` (`lib/app/design_system/theme/studio_palettes.dart`) → `AppPalette` ThemeExtension → `AppTheme`. Never edit the generated file; never put raw colours in views or components.
- **Themes:** one design in light and dark, chosen by `AppSettings.themeMode` (System / Light / Dark, default System). Legacy `themePreset` values remain readable only to migrate older settings to the matching brightness.
- **Typography:** Inter for everything, weights up to 800, tabular numerals. Use `TextTheme` roles and `AppTypography.metric` / `heroMetric`. One large number leads each screen.
- **Status in words:** orange only repeats what the text already says. Use `ServiceText` and `DocumentText` for due and expiry wording.
- **Strings:** add new ones to `tool/translations/paper.txt` in all nine languages, then run `python tool/build_translations.py`. Nothing is sent to a translation service.
- **Primary action is ink:** filled buttons, the FAB and the selected nav indicator use the inverse fill (`primaryAccent` / `onPrimaryAccent`). Secondary actions are outlined or quiet. Keyboard focus must stay visible: ink overlay plus a 2 dp ring (an inset paper ring on ink fills).
- Reuse the blocks in `lib/app/design_system/components/app_paper.dart` and `lib/app/views/widgets` before adding new ones. Put rows and hairlines straight on the canvas; do not wrap sections in cards.
- Open add/edit flows with `AppFormPage`, `AppFormSection`, and the persistent Save/Cancel bar. Use `AppDetailPage` for explanatory content. Do not use modal bottom sheets for these flows.
- Navigation: the flat docked `AppFloatingNavigation` bar on phones and `AppNavigationRail` from 600 dp; labels always visible. Tabs are Today, Log, Service and Insights; Settings and the Bike page are pushed.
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

