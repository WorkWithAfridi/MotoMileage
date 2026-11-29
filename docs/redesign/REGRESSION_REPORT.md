# Regression Report

## Baseline (pre-redesign)

- `flutter analyze`: 21 `deprecated_member_use` **infos** (Flutter 3.50
  deprecating `package:flutter/material.dart`); no errors/warnings. Pre-existing.
- `flutter test`: 11 passed / 0 failed.
- Git: clean except uncommitted `.vscode/settings.json` (preserved).

## Current status

Phase 1 foundation added. Analyzer/test re-run required after each gate; record
results below before marking a gate passed.

| Check | Baseline | After Phase 1 | After Phase 2 |
|---|---|---|---|
| `flutter analyze` | 21 infos, 0 errors | 0 errors/warnings | 0 errors/warnings |
| `flutter test` | 11 pass | 16 pass | 28 pass (after Phase 4/5) |
| Theme matrix (14 presets build) | n/a | unit test pass | widget test pass (all 14) |
| Fuel recalculation | no coverage | — | 5 tests pass |
| Backup export/restore | no coverage | — | 3 tests pass |

No calculation, model, repository, or service file has been modified by the
redesign; all changes are presentation-layer only.

`dart format --output=none --set-exit-if-changed` reports 5 pre-existing files
(dashboard_controller.dart, app_tips_database.dart, bike.dart,
fuel_log_entry.dart, backup_service.dart); left untouched to avoid churn.

Real simulator run (user, 2026-11-29): exposed a Home-screen layout crash caused
by a stretch `Row` in an unbounded `ListView`. Fixed and guarded by
`test/home_view_test.dart`. All 30 tests now pass.

Platform verification (Phase 5):
- `flutter build apk --debug`: **success** (`app-debug.apk`).
- `flutter build ios --debug --no-codesign`: **success** (`Runner.app`).

No signing or platform configuration was modified.

## Workflows to verify before release

Create/edit/delete/switch bike · log/edit/delete fuel · mileage calc ·
log/edit/delete maintenance · due status · analytics metrics · theme switch ·
unit change (creation defaults) · language switch · settings persistence ·
CSV export · JSON backup/restore · demo load · onboarding · navigation/back.
Use isolated test data; never overwrite production data.

## Not yet covered by automated tests

Fuel recalculation chain, first-entry rule, pricePerUnit/costPerDistance,
refill reminder, backup payload round-trip, CSV, demo data, bike-delete cascade,
dashboard metrics, legacy `darkMode` migration, model backward compatibility.
These gaps are a pre-existing risk; new tests are added as phases land.
