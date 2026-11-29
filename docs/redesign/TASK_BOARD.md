# Task Board

Statuses: PENDING · READY · IN_PROGRESS · REVIEW · BLOCKED · COMPLETE.
"Evidence" is command output or file/commit reference; acceptance criteria must
be verified before COMPLETE.

| ID | Agent | Task | Status | Dependencies | Owned files | Acceptance criteria | Evidence | Commit |
|---|---|---|---|---|---|---|---|---|
| A00-01 | A00 | Repository audit + inventories + baseline | COMPLETE | — | `docs/redesign/*` | All inventories + baseline recorded | audit subagents; `flutter analyze` 21 infos; `flutter test` 11 pass | pending |
| A00-02 | A00 | Integration branch, preserve user changes | COMPLETE | A00-01 | git | Branch `redesign/motomileage-v2`; `.vscode/settings.json` untouched | `git status` | pending |
| A01-01 | A01 | Tokens (spacing/radii/motion/icons) | COMPLETE | A00-01 | `design_system/tokens/app_metrics.dart` | Central values, const, documented | file | pending |
| A01-02 | A01 | Semantic palette + 14 preset identities | COMPLETE | A01-01 | `design_system/theme/*` | All 28 roles; every preset; light/dark; fallback | file | pending |
| A01-03 | A01 | Typography scale | COMPLETE | A01-01 | `design_system/tokens/app_typography.dart` | Hero/page/section/body/label scale; tabular numerals | file | pending |
| A01-04 | A01 | Rewrite `AppTheme` on tokens + palette | COMPLETE | A01-02/03 | `app/theme/app_theme.dart` | Preset IDs preserved; all 14 build; widget styles use palette | `flutter analyze` clean | pending |
| A01-05 | A01 | Theme tests | COMPLETE | A01-04 | `test/theme_test.dart` | Every preset produces palette + required brightness | 5 tests pass | pending |
| A02-01 | A02 | Floating navigation component | COMPLETE | G1 | `design_system/components/app_floating_navigation.dart` | Pill, expanded active, SafeArea, semantics, 5 tabs | widget tests pass | pending |
| A02-02 | A02 | Approved Home screen | COMPLETE | A02-01 | `views/home_view.dart` | Header, hero, 2 quick actions, monthly, upcoming maintenance | widget tests pass | pending |
| A02-03 | A02 | Shell wiring (5 tabs, header, FABs, empty state) | COMPLETE | A02-02 | `views/home_shell_view.dart` | All controller calls preserved | analyze + 19 tests pass | pending |
| A03-01 | A03 | Fuel history redesign | COMPLETE | G2 | `fuel_logs_view.dart` | Monthly grouping, cost summary, clear hierarchy, edit/delete kept | analyze clean | pending |
| A04-01 | A04 | Maintenance redesign | COMPLETE | G2 | `maintenance_view.dart`, `AppMaintenanceTile` | Status icon+text+badge, progress, edit/delete kept | analyze clean | pending |
| A05-01 | A05 | Insights theming | IN_PROGRESS | G2 | `dashboard_view.dart` | Hard-coded chart colors removed; full hierarchy redesign pending | analyze clean | pending |
| A06-01a | A06 | Theme appearance gallery | COMPLETE | G1 | `design_system/components/app_theme_gallery.dart`, settings view | 14 mini previews, selection callback, same controller call | widget test pass | pending |
| A06-01b | A06 | Settings section grouping | COMPLETE | A06-01a | settings view, `app_settings_section.dart` | Logical sections (units/currency, language, reminders, appearance, explore, learn, data, danger), same actions | analyze clean | pending |
| A06-02 | A06 | Onboarding + splash redesign | COMPLETE | G1 | `onboarding_view.dart`, `splash_view.dart` | Same 6 pages and timing; palette tokens instead of hard-coded colors | analyze clean | pending |
| A06-02 | A06 | Garage + onboarding + sheets | PENDING | A06-01 | bike form, onboarding, sheets | Same flows, new visuals | — | pending |
| A07-01 | A07 | Visual QA matrix | IN_PROGRESS | device/emulator | `VISUAL_QA.md` | Screenshots per preset/size | Simulator run found + fixed a real layout crash; screenshots still pending | pending |
| A07-02 | A07 | Business-logic regression tests | COMPLETE | G3 | `test/fuel_controller_test.dart`, `test/backup_service_test.dart`, `test/theme_test.dart`, `test/home_components_test.dart`, `test/theme_gallery_test.dart` | Fuel chain, first-entry rule, invalid trip, zero quantity, delete recalc, backup round-trip, theme matrix, component renders | 28 tests pass | pending |
| A07-03 | A07 | Debug platform builds | COMPLETE | G4 | build output | APK + iOS debug builds succeed | `flutter build apk --debug` ✓; `flutter build ios --debug --no-codesign` ✓ | pending |
| A07-04 | A07 | Full workflow regression on device | PENDING | device | manual QA | All workflows exercised with isolated data | — | pending |

## Blockers

- Visual gates are BLOCKED until an emulator/simulator or screenshot tooling is
  confirmed available. No screenshot tooling was found in this session.
- Reference image from the brief was **not attached**; only the written approved
  composition is available. Implementation follows the text baseline.
