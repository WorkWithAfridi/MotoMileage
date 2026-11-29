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
| `flutter analyze` | 21 infos, 0 errors | pending | pending |
| `flutter test` | 11 pass | pending | pending |
| Theme matrix (14 presets build) | n/a | pending | pending |
| Data/formula tests | no coverage | pending | pending |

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
