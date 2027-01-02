# Project design system

Baseline: ZORA Design Skill 2.1.0. If installed locally, read `.agents/skills/zora-studio/references/design-system.md` from the project root. Use the [project token source](tokens.json) to generate platform tokens. Document an existing design authority here if the project already has one.

## Product identity and theme

Moto Mileage is an offline-first motorcycle fuel, mileage and maintenance log for riders who log repeatedly on a phone. Core workflows: log a refuel, record a service, check mileage and spend, switch bikes.

- **Look:** warm paper, ink, heavy numerals, hairlines and dots. One number leads each screen.
- **Themes:** light paper and dark ink, chosen by `AppSettings.themeMode` (System / Light / Dark, default System).
- **Adapter:** `docs/design/tokens.json` → `lib/app/design_system/tokens/generated/studio_tokens.dart` (generated) → `lib/app/design_system/theme/studio_palettes.dart` → `AppPalette` ThemeExtension → `lib/app/theme/app_theme.dart`.
- **Font:** bundled variable Inter (`assets/fonts/inter`, OFL), up to weight 800, tabular figures. Chinese, Devanagari and Bengali use platform fallback.
- **Density:** comfortable (48 dp targets, 56 dp rows).
- **Motion:** calm profile.

## Product overrides

The palette replaces ZORA's grayscale; see the [decision log](../agents/DECISIONS.md). ZORA still governs spacing, touch targets, motion, flat surfaces and accessibility.

**Signal orange** has three jobs: today, something overdue or expiring, and the live bike. Use `SignalDot`, the last ring of `DotMeter`, today's ring in `DotCalendar` or the range bar. Never use it for button fills or chart series, and always say the same thing in words. Overdue and expired wording uses `signalText`, its darker step (`PaperRow.urgent`).

**Cost colours** (`costFuel` blue, `costService` green, `costOther` plum) fill marks in the Insights charts and nothing else. Each always means the same kind of cost and sits next to a label; text stays ink. They were checked for colour-blind separation on both canvases, so re-check any change.

**Empty months:** when this month has no distance or refuel yet, Today and Insights show last month under its name (`DashboardController.currentFigures`).

**Building blocks** (`lib/app/design_system/components/app_paper.dart`): `PaperScroll`, `PaperHeader`, `PaperSection`, `PaperRow`, `PaperFigures`, `PaperHeroFigure`, `DotMeter`, `DotCalendar`, `PaperChips`, `PaperMonthBars`, `PaperShareBar`, `PaperSplitBar`, `PaperEmpty`. Others: `AppFormPage` with `AppFormSection` and `AppNumberField`, `AppSettingsSection`, `AppNotice`, `AppLinePlot`, `AppThemeGallery`, `AppFloatingNavigation` (docked bar) and `AppNavigationRail` (≥ 600 dp).

**Dots** mean progress or days, never decoration. Ten dots are one service interval; a ring after them means overdue. Calendar dots are days with a log, and the screen says they are not rides.

## Screen specifications and verification

Use the [screen template](SCREEN_SPEC_TEMPLATE.md) for changes that affect user flows or states. Record verified device and browser coverage in the [status log](../agents/STATUS.md).
