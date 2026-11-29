# Visual QA

## Status: PENDING (blocked)

No emulator, simulator, or screenshot tooling was available in this session, and
the brief's reference image was not attached. Compilation is **not** visual
evidence. Do not mark visual gates passed until real renders exist.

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
