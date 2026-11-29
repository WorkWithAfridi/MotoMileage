# Handoff

## Current state

- Branch: `redesign/motomileage-v2` (from `master`, commit `b6a11eb`).
- Preserved user change: `.vscode/settings.json` (uncommitted, untouched).
- Phase 0 COMPLETE: audits, inventories, baseline, plan, ownership, task board.
- Phase 1 IN PROGRESS: tokens + semantic palette implemented; typography,
  `AppTheme` rewrite, and theme tests still to land.
- Phase 2+ PENDING.

## Files created so far

- `docs/redesign/*.md` (this document set).
- `lib/app/design_system/tokens/app_metrics.dart`.
- `lib/app/design_system/theme/app_palette.dart`.
- `lib/app/design_system/theme/theme_palettes.dart`.

## Resume instructions for the next agent

1. Read `MASTER_PLAN.md`, `DECISIONS.md`, `DESIGN_SYSTEM.md`, `TASK_BOARD.md`.
2. Do **not** re-audit the whole repository; use `REPOSITORY_AUDIT.md`.
3. Continue the first IN_PROGRESS/PENDING task whose dependencies are complete.
4. After each coherent change: `dart format`, `flutter analyze`, `flutter test`,
   inspect the diff, commit, update the task board and this handoff.
5. Never merge to `master` or push remotely without explicit approval.

## Known blockers / limitations

- No emulator/simulator/screenshot tooling → visual gates pending; see `VISUAL_QA.md`.
- Brief's reference image not attached → implemented from written composition only.
- Harness cannot run the full isolated-worktree agent fleet → sequential work.
- `flutter/material.dart` deprecation infos are pre-existing; do not "fix" them
  by adding new dependencies.
