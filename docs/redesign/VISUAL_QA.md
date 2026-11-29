# Visual QA

## Status: PARTIAL

A real simulator run was performed by the user. It exposed a genuine layout
crash on the new Home screen (see below); this is the first real-device evidence
and it was acted on. Screenshots are still unavailable in this session, so the
visual-fidelity gate remains pending. Compilation is not visual evidence.

### Defect found on simulator and fixed

- `home_view.dart`: a `Row` with `crossAxisAlignment: CrossAxisAlignment.stretch`
  was placed inside a vertically unbounded `ListView`, producing
  `BoxConstraints forces an infinite height` and cascading layout failures.
- Fix: removed the stretch constraint and gave each quick-action card a bounded
  height (168 dp).
- Regression guard: `test/home_view_test.dart` pumps the **real** `HomeView`
  with fake controllers at 320 dp and across all 14 presets, asserting no
  rendering exception. This test would have caught the original defect.

## Required matrix (to run when tooling is available)

- Primary screens: Home, Fuel, Maintenance, Insights, Settings, Onboarding,
  Splash, Tips, Fuel Station Report, all form sheets & dialogs.
- Every one of the 14 themes on Home.
- Dark presets: midnightTeal, royalIndigo, volcanicAsh, emeraldNight,
  graphiteMono; light presets: the other 9.
- Widths: 320, 360, 390, 430, 600+ dp.
- States: empty, populated, large dataset, long bike name, long localized
  string, large currency value, large text scaling.
- Interactions: tab expansion animation, bike switch, sheet open/close.

## Rubric (target ≥ 90/100)

Fidelity 20 · hierarchy 15 · theme consistency 15 · components 10 ·
typography/spacing 10 · navigation 10 · accessibility/responsive 10 ·
performance/motion 5 · coverage 5.

## Release blockers regardless of score

Data loss · broken formulas · missing feature · broken theme · broken
localization · unusable navigation · significant overflow · new critical
analyzer/test failures.
