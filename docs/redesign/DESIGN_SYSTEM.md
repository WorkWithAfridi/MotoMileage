> **Superseded (2026-12-26):** the app now follows the ZORA black-and-white system. See `docs/design/DESIGN_SYSTEM.md` and `docs/agents/DECISIONS.md`. This folder is kept as history.

# Design System

Location: `lib/app/design_system/`. Adapted to the existing `lib/app/theme/` and
`lib/app/views/` conventions; `AppTheme.fromPreset` stays the public entry point.

## Structure

```
design_system/
  tokens/
    app_metrics.dart      # AppSpacing, AppRadii, AppMotion, AppIconSize
    (typography added in Phase 1 — app_typography.dart)
  theme/
    app_palette.dart      # ThemeExtension with 28 semantic roles
    theme_palettes.dart   # ThemeIdentity + palette factory (14 presets)
  components/             # shared widgets (Phase 2+)
```

## Tokens

- Spacing: 2/4/8/12/16/20/24/32/40/48 dp; screen inset 20 dp; min touch 44 dp.
- Radii: sm 12, md 16, lg 20, xl 24, hero 28, pill 999.
- Motion: press 120 ms, standard 220 ms, navigation 260 ms, large 320 ms;
  `easeOutCubic` default, `easeOutBack` for entry. Reduced-motion aware later.
- Icon sizes: 18/22/28/36.

## Typography

System typeface retained deliberately (see `DECISIONS.md`): preserves glyph
coverage for all 9 languages and offline operation. Scale: hero metric 36–44,
page title 28–32, section 20–24, card title 16–20, body 14–16, label 12–14;
tabular numerals for changing statistics; bold weights for hierarchy.

## Semantic palette roles

`background, surface, elevatedSurface, primaryText, secondaryText, tertiaryText,
outline, primaryAccent, accentSurface, accentForeground, heroBackground,
heroForeground, fuelSurface, fuelForeground, maintenanceSurface,
maintenanceForeground, analyticsSurface, analyticsForeground, expenseSurface,
expenseForeground, navigationBackground, navigationInactive, navigationActive,
success, warning, error, disabled`.

Access via `appPaletteOf(context)`. The fallback palette keeps isolated widget
tests working when a bare `ThemeData` is supplied.

## Default light palette (approved baseline)

Background `#FFFFFF`, secondary surface `#F6F5F8`, primary text `#211D28`,
secondary text `#77727F`; lavender `#B99AF5 / #F2EDFC / #51338D`; warm yellow
`#F9CF65 / #FFF4D8 / #78520B`; sage green `#BFE3CC / #EAF6ED / #39744F`;
sky blue `#BCE4F9 / #EAF6FD / #246E9B`; soft pink `#F5C5DF / #FCECF4 / #A34D7D`;
navigation `#21113F / #39265C / #FFFFFF`.

Non-lavender presets tint these roles with their own accent (light) or build
deep layered surfaces with pastel accents (dark). Status colors never shift meaning.

## Consumption rules

- Feature widgets read `AppPalette` and tokens; no scattered hex colors.
- Use `TrText`/`.tx` for every user-visible string.
- Keep `Obx` scopes small; prefer `const` constructors.
- Lazy-render long lists; avoid fixed heights where content can grow.
