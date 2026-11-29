# Architecture & Design Decisions

| # | Decision | Rationale | Consequences |
|---|---|---|---|
| D01 | Keep GetX + sqflite architecture; redesign only presentation | Brief forbids framework swaps; lowers regression risk | Controllers/repositories untouched |
| D02 | Integrate on local branch `redesign/motomileage-v2`; no push/merge | Preserves user changes; requires explicit approval | Work isolated from `master` |
| D03 | Add new **Home** tab; move existing Dashboard analytics to **Insights** tab | Home must follow approved composition; analytics must not be deleted | Nav grows 4→5; no destination removed |
| D04 | Sequential implementation instead of multi-worktree agent fleet | Harness cannot run the requested isolated fleet reliably | Ownership matrix retained as contract |
| D05 | Retain system typeface instead of bundling Plus Jakarta Sans | No font assets available; offline + 9-language glyph coverage take priority | Typography identity comes from scale/weight; font swap remains a future option |
| D06 | Keep brightness bound to theme preset (no OS follow / new toggle) | No such setting exists today; adding one is scope creep | Both light/dark palettes provided per preset for future use |
| D07 | Central `AppPalette` ThemeExtension with 28 semantic roles | One contract for 14 themes; avoids scattered colors | `appPaletteOf(context)` accessor with test fallback |
| D08 | `AppTheme.fromPreset` API preserved | `app.dart` and all tests depend on it | Internal rewrite only |
| D09 | Calendar-month monthly overview uses existing controllers (no new dates logic) | Preserves calculation semantics | Uses `DashboardController`/`FuelController` getters |
| D10 | Historical comparison shown only with sufficient real data | Brief forbids invented comparisons | Guarded by entry-count/period checks |
| D11 | No changes to backup payload or DB schema | Brief forbids format breaks | New UI only; no new persistent data |
| D12 | SVG/CustomPainter illustrations only; no remote images | Offline requirement | Use simple themed vector shapes via `CustomPainter` |
| D13 | New Home labels use `.tx` with English fallback until catalog entries land | All 9 catalogs share identical key sets; adding keys is a separate translation task | New labels read English in non-English locales until translations are added — tracked as a Phase 4 task |
