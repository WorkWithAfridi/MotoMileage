# Agent Ownership

This harness cannot run the full isolated-worktree agent fleet from the brief.
The ownership matrix is retained as the contract for sequential work and any
future delegated threads. A00 is the integration owner (this session).

| ID | Ownership | Files (owned) | Depends on |
|---|---|---|---|
| A00 | Architecture, integration, regression | `docs/redesign/*`, branch/commits, `app.dart` wiring | — |
| A01 | Design system + themes | `lib/app/design_system/**`, `lib/app/theme/app_theme.dart`, theme tests | A00 audit |
| A02 | Home + navigation | `lib/app/views/home_view.dart`, `home_shell_view.dart`, nav component | A01 (G1) |
| A03 | Fuel experience | `fuel_logs_view.dart`, `fuel_entry_form_sheet.dart`, fuel tests | G2 |
| A04 | Maintenance experience | `maintenance_view.dart`, `maintenance_form_sheet.dart` | G2 |
| A05 | Analytics | `dashboard_view.dart` (Insights), chart styling | G2 |
| A06 | Garage, settings, onboarding | `settings_view.dart`, `onboarding_view.dart`, `bike_form_sheet.dart`, gallery | G1/G2 |
| A07 | QA / design review | `test/**`, `docs/redesign/VISUAL_QA.md`, `REGRESSION_REPORT.md` | G3 |

Rules: no agent edits files outside its ownership without A00 coordination; all
consume the same design system; no duplicate component implementations; no merge
to `master` or remote push without explicit approval.

## Current session mapping

A00 + A01 executed so far; A02 begins after G1. Later phases are queued in
`TASK_BOARD.md` and are not claimed complete until their tests/evidence exist.
