# Typography

**Inter** sets everything: titles, body, controls and figures. Hierarchy comes
from size and weight, not from a second family. This replaces the earlier
Manrope and Inter pairing (see the [decision log](agents/DECISIONS.md)).

## Rules

- Hero figure: 72, weight 800, tight tracking (`AppTypography.heroMetric`). One
  per screen; it scales down to fit and never wraps.
- Other figures: `AppTypography.metric`, with the unit set small beside it.
- Titles: weight 800. Row titles and controls: 600 to 700. Body: 400.
- Tabular figures everywhere, so equally long readings line up.
- Body line height stays around 1.45, and system text scaling always applies.
  The one exception is the shared month image, which must look the same for
  every reader.

Inter is a local variable TTF with its SIL Open Font License beside it. There is
no font package or runtime download. It covers Latin and Cyrillic. Chinese,
Devanagari and Bengali use the platform's fallback fonts, so check those
languages on a device.

Styles live in `lib/app/design_system/tokens/app_typography.dart` and are wired
in `lib/app/theme/app_theme.dart`. Home screen widgets load the same file.

Source: [Inter project](https://rsms.me/inter/),
[Google Fonts copy](https://github.com/google/fonts/tree/main/ofl/inter).
