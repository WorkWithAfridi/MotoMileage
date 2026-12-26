# Decisions
Add dated entries with decision, status (proposed/accepted/superseded), context, alternatives, rationale, affected files and validation. Record product-specific ZORA overrides here.

## 2026-12-26 · Adopt ZORA Design Skill 2.1.0 (black and white)

- **Status:** accepted (owner request: "only black and white as per Zora Studio theme").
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
