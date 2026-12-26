# Project design system

Baseline: ZORA Design Skill 2.1.0. If installed locally, read `.agents/skills/zora-studio/references/design-system.md` from the project root. Use the [project token source](tokens.json) to generate platform tokens. Document an existing design authority here if the project already has one.

## Product identity and theme

Moto Mileage is an offline-first motorcycle fuel, mileage and maintenance log for riders who log repeatedly on a phone. Core workflows: log a refuel, record a service, check mileage and spend, switch bikes.

- **Themes:** ZORA light and dark, chosen by `AppSettings.themeMode` (System / Light / Dark, default System). No colour presets.
- **Adapter:** `docs/design/tokens.json` → `lib/app/design_system/tokens/generated/studio_tokens.dart` (generated) → `lib/app/design_system/theme/studio_palettes.dart` → `AppPalette` ThemeExtension → `lib/app/theme/app_theme.dart`.
- **Fonts:** bundled variable Manrope and Inter (`assets/fonts/`, OFL). `FontWeight` maps onto the variable `wght` axis (verified). Chinese, Devanagari and Bengali use platform fallback.
- **Density:** comfortable (48 dp targets, 56 dp rows).
- **Motion:** calm profile.
- **Brand media:** the app icon keeps its colours on splash and onboarding; all UI around it is grayscale.

## Product overrides

None. The token source is the unmodified ZORA 2.1.0 baseline. Feature roles (fuel, maintenance, analytics, expense, warning) all map to neutral roles; see the [decision log](../agents/DECISIONS.md).

Product components: `AppSurface`, `AppIconBadge`, `AppPageHeader`, `AppNotice`, `AppHeroCard` (single inverse panel), `AppMetricCard`, `AppQuickActionCard`, `AppMaintenanceTile`, `AppChartCard` with `AppChartColors.monoRamp`, `AppSettingsSection`, `AppFormPage`, `AppThemeGallery`, `AppFloatingNavigation` (docked bar) and `AppNavigationRail` (≥ 600 dp).

## Screen specifications and verification

Use the [screen template](SCREEN_SPEC_TEMPLATE.md) for changes that affect user flows or states. Record verified device and browser coverage in the [status log](../agents/STATUS.md).
