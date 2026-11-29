# Theme Inventory

Identifiers are `AppThemePreset` enum names (persisted verbatim in
`AppSettings.themePreset`). Do **not** rename, remove, or reorder — unknown
stored values fall back to `arcticBlue`.

| Identifier | Display label | Accent seed | Brightness | Original card tint | Dual accent |
|---|---|---|---|---|---|
| `midnightTeal` | Midnight Teal | `#0A7E8C` | dark | `#1D2B34` | — |
| `oceanLight` | Ocean Light | `#0A7E8C` | light | `#F4F9FA` | — |
| `forestMist` | Forest Mist | `#2D6A4F` | light | `#F2FAF5` | — |
| `sunsetSand` | Sunset Sand | `#B85C38` | light | `#FFF7F1` | — |
| `royalIndigo` | Royal Indigo | `#4F46E5` | dark | `#1E1B4B` | — |
| `roseBlush` | Rose Blush | `#DB2777` | light | `#FFF1F6` | — |
| `volcanicAsh` | Volcanic Ash | `#7C2D12` | dark | `#292524` | — |
| `arcticBlue` | Arctic Blue | `#0EA5E9` | light | `#F0F9FF` | **default** |
| `emeraldNight` | Emerald Night | `#059669` | dark | `#022C22` | — |
| `citrusPop` | Citrus Pop | `#CA8A04` | light | `#FEFCE8` | — |
| `lavenderHaze` | Lavender Haze | `#8B5CF6` | light | `#F5F3FF` | — |
| `graphiteMono` | Graphite Mono | `#525252` | dark | `#171717` | — |
| `iconEmberTeal` | Ember & Teal | `#ED4C00` | light | `#FFF4EE` | secondary `#14789A` |
| `iconTealEmber` | Teal & Ember | `#14789A` | light | `#EEF8FB` | secondary `#ED4C00` |

Totals: **9 light, 5 dark**. Original labels included "(Dark)" suffixes; the
gallery drops those suffixes because brightness is shown by a badge instead.

## Selection & persistence

- UI: single dropdown (`SettingsView:241–257`) → `SettingsController.updateThemePreset`.
- Model key `themePreset` inside the one `settings` JSON map.
- Legacy `darkMode` migration: `true → arcticBlue`, `false → oceanLight`.
- `app.dart` sets both `theme` and `darkTheme` to `AppTheme.fromPreset(...)` and
  pins `themeMode: ThemeMode.light`: **brightness comes from the preset, not the
  OS**. No independent light/dark toggle exists.

## Redesign contract

Every preset keeps its identifier, accent identity, and fixed brightness. Each
gets a full `AppPalette` (`design_system/theme/app_palette.dart`) covering all
28 semantic roles with light/dark variants. Layout, geometry, typography,
spacing, motion, navigation, and interaction patterns are identical across all
presets. Status colors (success/warning/error/disabled) are shared.

Theme gallery must show mini previews of hero, quick actions, navigation, and
typography for all 14 presets; selection must not lose screen state or data.
