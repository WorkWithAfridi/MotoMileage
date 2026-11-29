# Component Contracts

Names follow repository conventions; add only components that earn their place.
Every component must consume `AppPalette` + tokens, support all 14 themes and
both brightness families, disabled/pressed/loading states, text scaling,
responsive layout, and semantics.

| Component | Responsibility | Key API | Status |
|---|---|---|---|
| `AppHeroCard` | Primary mileage metric + total distance + refills + efficiency hint | `metric, unit, totalDistance, refills, onInfoTap` | Phase 2 |
| `AppQuickActionCard` | Circular plus, label, large title, semantic color | `title, label, color group, onTap` | Phase 2 |
| `AppMetricCard` | Compact stat with title/value/subtitle/info | `title, value, subtitle, onInfoTap` | Phase 2 |
| `AppSectionHeader` | Section title + optional trailing action | `title, action` | Phase 2 |
| `AppPageScaffold` | Page padding, SafeArea, scroll, background | `child, padding` | Phase 2 |
| `AppFloatingNavigation` | Pill nav; expanded active tab; icons+labels | `items, selectedIndex, onChanged` | Phase 2 |
| `AppStatusBadge` | Due / approaching / completed with icon + text (not color alone) | `status, label` | Phase 3+ |
| `AppProgressIndicator` | Themed linear progress with semantic color | `progress, color` | Phase 3+ |
| `AppTransactionTile` | Fuel entry hierarchy: cost → qty/odometer → date → secondary | `entry, onEdit, onDelete` | Phase 3 |
| `AppServiceCard` | Maintenance entry with status + progress | `entry, odometer` | Phase 4 |
| `AppVehicleSelector` | Header avatar/name/switch affordance | `bike, onTap` | Phase 2 |
| `AppPrimaryButton` / `AppSecondaryButton` | Full-width themed actions | `label, onPressed, enabled` | Phase 2+ |
| `AppNumericField` | Numeric input with suffix unit + validation | `controller, label, suffix, validator` | Phase 3+ |
| `AppEmptyState` / `AppErrorState` | Icon, title, message, action | `title, message, actionLabel, onAction` | Phase 2+ |
| `AppBottomSheet` | Consistent drag handle + padding + keyboard insets | `child` | Phase 4 |
| `AppConfirmationDialog` | Destructive-safe confirmations | `title, message, confirmLabel, onConfirm` | Phase 4 |
| `AppThemePreview` | Mini hero/action/nav swatches for gallery | `identity, selected` | Phase 4 |

## Non-negotiable behavior

- Reuse existing form sheets and controller calls; components never own data.
- No component may bypass localization.
- Floating nav must respect SafeArea, gesture insets, keyboard visibility,
  back navigation, reduced motion, semantic labels, and 320 dp widths.
