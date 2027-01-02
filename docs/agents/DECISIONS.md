# Decisions
Add dated entries with decision, status (proposed/accepted/superseded), context, alternatives, rationale, affected files and validation. Record product-specific ZORA overrides here.

## 2027-01-02 · Onboarding explains the thinking, not the features

- **Status:** accepted (owner: "I want the user to understand the thinking and mindset behind the app").
- **Decision:** five pages, one belief each, with something to see or try: small numbers say a lot; full tank to full tank is the honest measure; the app does the remembering; calm by design (no streaks, no made-up numbers, no account); start with one number. The examples use the real components and rules (`onboarding_ideas.dart`) and are always metric.
- **Consequence:** these are promises. A feature that adds streaks, unlabelled estimates or an account contradicts page four; change the page or do not ship it.
- **With it:** the new bike form asks for the odometer (optional) and saves it as that bike's first reading, so Today does not open on a dash.

## 2027-01-02 · Looser use of colour

- **Status:** accepted (owner: the paper design "need not be followed strictly", then approved these three changes).
- **Decision:** overdue and expired wording is orange (`signalText`, darker in light mode to reach 4.5:1); Insights uses three cost colours; Today and Insights show last month until this month has a distance or a refuel.
- **Rationale:** overdue jobs were easy to miss, Insights was hard to scan, and every month opened with a row of zeros.
- **App icon:** the "Counter" tiles are replaced by a gauge made of seven service dots, the last one signal orange, on paper. Change it in `tool/build_icons.py` and run that, never the image files.
- **Supersedes:** "never text" and "one chromatic role" in the entry below.

## 2027-01-02 · Paper and one signal orange

- **Status:** accepted (owner request: "Go with paper and orange, four tabs", then "Go with the new design sense from the example screenshots and implement all of it").
- **Context:** the owner's Track My Hobby app sets the direction: warm paper, heavy Inter numerals, hairlines, dots and a single orange. The grayscale version read as generic, and its numbers disagreed between screens.
- **Decision:**
  - Product override of ZORA's grayscale rule. `tokens.json` 3.0.0 has palette `paper-signal`: warm paper canvas, ink text and one chromatic role, `signal`.
  - Signal orange marks only three things: today, something overdue or expiring, and the live bike. It is never text, a button fill or a chart series. Words always carry the same meaning.
  - Inter for everything; Manrope is no longer bundled.
  - Four tabs: Today, Log, Service, Insights. Settings and the Bike page are pushed routes.
  - Rows and hairlines on the canvas replace cards. `AppSurface`, the hero and metric cards and the donut chart are gone.
- **Numbers:** mileage is measured between full tanks; the average is total distance over total fuel; the odometer is the highest reading in any record; a job is due by distance or time, whichever comes first. All of it lives in `lib/app/calculations/`, and every screen, reminder and widget reads from there.
- **Left out on purpose:** streaks, GPS tracking, accounts, cloud sync, document scans and document numbers.
- **Service record PDF:** pages are drawn by Flutter and embedded as images, so Bengali, Hindi, Chinese and Russian text is shaped correctly offline. The text in the file cannot be selected.
- **Translations:** new strings are written by hand in `tool/translations/paper.txt`; no text was sent to a translation service. Native speakers have not reviewed them.
- **Supersedes:** the colour, typography, navigation and component parts of the 2026-12-26 entry. Flat surfaces, motion, geometry and accessibility rules stay.

## 2026-12-26 · Adopt ZORA Design Skill 2.1.0 (black and white)

- **Status:** partly superseded by 2027-01-02 (owner request: "only black and white as per Zora Studio theme").
- **Context:** Moto Mileage shipped 8 tinted colour presets (default "Pitlane" dark orange), pastel feature surfaces and large watermark icons. ZORA requires black, white and equal-channel gray for all app-owned UI, including focus, status and charts.
- **Decision:**
  - Token source `docs/design/tokens.json` is the unmodified ZORA 2.1.0 baseline (`"palette": "grayscale"`). Dart roles are generated into `lib/app/design_system/tokens/generated/studio_tokens.dart`; `StudioPalettes` maps them onto the existing `AppPalette` extension so views kept their role names.
  - **No product colour overrides.** All feature roles (fuel, maintenance, analytics, expense, warning) resolve to `surfaceSubtle` with ink text. The hero is the single inverse panel per screen.
  - Theme choice becomes `AppSettings.themeMode` (System / Light / Dark, default System). Colour presets are retired from the UI; `themePreset` stays in the settings map so old settings and backups migrate to the brightness the rider had (dark presets → Dark, light → Light, legacy `darkMode` flag honoured).
  - Status is carried by wording and glyphs (`AppNotice`, outlined status chip), not hue. Errors use ink text plus the field's message.
  - Charts use ink strokes; categorical series use a lightness ramp (`AppChartColors.monoRamp`) with outlined legend dots and text labels.
  - Navigation: the floating pill becomes a flat docked bar with always-visible labels; `NavigationRail` from 600 dp.
  - Geometry and motion follow ZORA: radii 8/12/16/24/pill, 48 dp targets, 100/180/250/350 ms, no overshoot.
  - Surfaces stay flat (no overlay shadow) to keep the existing flat-design contract and tests; ZORA permits but does not require overlay shadows.
- **Alternatives rejected:** a coloured domain accent (orange "Pitlane"), and keeping the tinted presets restyled. Both conflict with the grayscale rule.
- **Media exception:** the app icon (`assets/png/playstore.png`) keeps its colours as product media on splash and onboarding.
- **Validation:** `test/theme_test.dart` asserts every palette role has equal RGB channels, that generated Dart tokens match `tokens.json`, AA contrast pairs, visible focus, flat surfaces and settings migration.
- **Supersedes:** `docs/redesign/` colour, typography and navigation decisions (D05–D07). That folder is kept as history.
