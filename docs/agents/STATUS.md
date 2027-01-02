# Project status
Track current objective, completed and verified work (with commands or evidence), in-progress slices, open risks, blocking questions and next tasks. Update after each meaningful milestone.

## 2027-01-02 · Paper and orange redesign, 3.3.0+23

**Objective:** rebuild the app in the Track My Hobby style, make every number agree, and add the planned features. Decisions are in `DECISIONS.md`, same date.

### Done
- One calculation layer (`lib/app/calculations/`) for mileage, odometer, range and due jobs; screens, reminders and widgets read from it.
- Tabs Today, Log, Service, Insights; Settings, Bike and Month in review are pushed pages.
- New: service schedules, one-tap service log with undo, costs, notes, odometer readings, papers with expiry, reminders, month picture, service record PDF, full backup, two Android widgets and a Log fuel icon shortcut.
- 277 new strings in all nine languages. Counts use the digits of the chosen language.
- After the first commit: orange overdue wording, cost colours in Insights, and last month's totals while this month is empty.
- Onboarding rewritten around the thinking behind the app, replayable from Settings as "How this app thinks"; new bikes can start from their odometer.
- New icon on every platform: a speedometer of service dots with one orange limit, from `tool/build_icons.py`. Android gets adaptive and themed layers. The Play banner and README cover match.
- Play Store pictures from `test/store_screenshots_test.dart` and `tool/build_store_images.py` (into `build/store/`).
- Release builds stripped the notification icon, so reminders never started; `res/raw/keep.xml` keeps it.

### Verified
- `flutter test` and `flutter analyze` (no errors or warnings), and `flutter build apk --debug`.
- Every screen in nine languages at 320 dp, at 1x and 2x text; tap sizes, labels and flat surfaces.
- On an Android 17 emulator: onboarding, demo data, permission prompt, scheduled alarms, both widgets in light and dark, the widget + and the icon shortcut with the app closed, open on another page, and restored after Android closed it, and Bengali.
- Signed release build on a tablet emulator: first-run onboarding, demo data, Today, Log, Insights and Settings, the notification prompt, scheduling, and a reminder arriving on its date.

### Not verified
- iOS: the code is changed but was not built (needs a Mac). Real phones, and TalkBack by hand.
- Translations by native speakers.

### Next
- Upload 3.3.0 (23) and its pictures to Google Play.
- Optional: remove unused files: `assets/fonts/manrope`, and in `assets/readme/screenshots` `home`, `fuel-history`, `maintenance`, `station-report`, `appearance`, `dashboard` and `fuel-log`.

## 2026-12-26 · ZORA black-and-white redesign

**Objective:** move every screen and shared component onto ZORA 2.1.0 (grayscale, Manrope/Inter, System/Light/Dark).

### Done
- ZORA skill installed (`.agents/skills/zora-studio`, `.claude/skills/zora-studio`) and project kit seeded; `AGENTS.md` UI guidance merged.
- Generated Dart tokens wired through `StudioPalettes` → `AppPalette` → `AppTheme.light()/dark()`; `GetMaterialApp` follows `themeMode`.
- Typography on the ZORA scale; motion/radii/touch-target tokens updated; visible focus (ink overlay + 2 dp ring).
- Components restyled: `AppSurface` (watermarks removed), hero, quick actions, metric cards, maintenance tile, chart card and donut ramp, settings sections, form intro/sections, Appearance picker, docked nav + rail. New `AppNotice`.
- All screens inherit the palette; banners on Home, Insights and Maintenance use `AppNotice`; due status is ink rather than red.
- New strings ("System" and the Appearance description) added to all 9 catalogs.

### Verified (on this branch)
- `flutter test`: 86/86 pass.
- `flutter analyze`: no errors or warnings. Info-level notices remain: the existing Flutter 3.47+ `material.dart` deprecation (now also on the new files) and one `unnecessary_import` in the generated token file.
- Rendered Home, Fuel, Maintenance, Insights, Settings, Appearance, Fuel form, Onboarding and the 1024 dp rail layout in light and dark with bundled fonts (390 dp, 1.0× text) and inspected them.

### Not yet verified
- On-device runs (Android/iOS), TalkBack/VoiceOver, keyboard focus traversal on desktop, 2.0× text on every screen, RTL.
- `flutter build apk --debug` / iOS build not run for this change (no dependency or platform changes).

### Branding (same day)
- New "Counter" app icon: three odometer tiles reading 0 4 2, last tile inverted. Generated from bundled Manrope 700 into every platform icon (Android mipmaps, iOS, macOS, web incl. maskable, Windows `.ico`, `assets/app_icon/*`, `assets/png/{playstore,appstore}.png` used in splash/onboarding). Web manifest colors set to `#161616`.
- README cover (`assets/readme/motomileage-cover.png`) and six screenshots (`assets/readme/screenshots/{home,fuel-history,maintenance,insights,station-report,appearance}.png`) re-rendered from the app widgets with demo data. Play feature graphic at `assets/app_icon/motomileage-cover-1024x500.png`.
- Not verified: launcher icon on a real device or under Android themed-icon masks (no adaptive icon layers yet).

### Next
- Optional: Android adaptive icon (foreground + `#161616` background + monochrome layer) for themed icons.
- Optional: remove stale unreferenced README images (`screenshots/dashboard.png`, `screenshots/fuel-log.png`, `iphone-18-pro-dashboard.png`, `motomileage-cover.svg`).
- Optional: migrate imports to `package:material_ui` in a separate PR.
- Optional: replace the fixed 1.4 s splash delay with "until ready" (needs product approval).
