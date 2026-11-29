# Typography research and implementation

## Decision

Use **Manrope for headings** and **Inter for UI text and numeric summaries**.
The pairing adds personality to the rounded Material 3 surfaces while keeping
frequently scanned fuel records, form fields, and analytics clear. Two fonts have
specific roles; they are not alternated decoratively within a sentence or label.

Candidates considered:

| Option | Assessment for Moto Mileage |
| --- | --- |
| Platform defaults | Familiar and small, but visual identity varies across Android and iOS. |
| Inter alone | Strong compact UI and numeric support; a good functional baseline, with less distinction for headings. |
| Manrope alone | Fits the rounded cards, but using it for every dense label and number reduces the distinction between headings and data. |
| Manrope + Inter | Selected: rounded headings, restrained controls, clear numeric summaries. |

The pairing is a design judgment informed by the app's existing components and
font capabilities, rather than a claim from a user study.

## Rules

- Manrope: page/section headlines and large titles, 20–32 logical pixels.
- Inter: body text, controls, labels, and smaller titles, 11–17 logical pixels.
- Inter: prominent numeric summaries, 36–44 logical pixels, plus shared metric
  cards. Tabular figures keep equally long readings stable as digits change.
- Regular body text, semibold controls, bold headings; reserve extra-bold for
  existing emphasis and major headings.
- Slightly tighter heading tracking; neutral tracking for input and body text.
- Comfortable line heights (1.45–1.5 for body copy), without changing system text
  scaling. Shared components retain their responsive wrapping and equal heights.
- Theme colors remain inherited across every light/dark preset.

Both fonts are local variable TTF assets (about 1 MB combined), with SIL Open Font
Licenses alongside them. There is no font package or runtime download. The full
files retain Latin and Cyrillic coverage for supported European languages.
Chinese, Devanagari, and Bengali use Flutter's platform font fallback; these two
families do not supply those scripts. Fallback appearance varies by platform and
should be checked on target devices when reviewing translations.

Typography lives in `lib/app/design_system/tokens/app_typography.dart`, with
app-wide wiring in `lib/app/theme/app_theme.dart`. Use theme styles and
`AppTypography.metric` for new metric components.

## Primary sources

- [Inter project](https://rsms.me/inter/): screen-focused text designs, tall
  x-height, optical sizes, and tabular number support.
- [Manrope project](https://github.com/googlefonts/manrope): open-source modern
  sans serif with variable weights.
- [Material 3 typography](https://m3.material.io/styles/typography/applying-type):
  semantic display, headline, title, body, and label roles.
- [Apple typography guidance](https://developer.apple.com/design/human-interface-guidelines/typography):
  readable weights and support for larger text settings.
- [Flutter custom fonts](https://docs.flutter.dev/cookbook/design/fonts): bundle
  font assets and declare their families and weights in the pubspec.

Assets sourced from the Google Fonts repository:
[Inter](https://github.com/google/fonts/tree/main/ofl/inter) and
[Manrope](https://github.com/google/fonts/tree/main/ofl/manrope).
