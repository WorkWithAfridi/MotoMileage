# MotoMileage 2.0 — Master Plan

## Mission

Modernize the existing production MotoMileage Flutter app into a premium,
soft-minimalist motorcycle companion. Preserve **all** existing functionality,
data, themes, languages, preferences, and offline behavior. Adapt the redesign
to the existing GetX + sqflite architecture; do not replace it.

## Guiding constraints

- Offline-first, no accounts, no network dependencies, no new permissions.
- Existing calculation formulas are immutable (see `REPOSITORY_AUDIT.md`).
- Existing theme preset identifiers and stored values remain valid.
- Existing language codes and translation catalog remain unchanged.
- Changes land on `redesign/motomileage-v2`; never merge to `master` without
  explicit user approval; never push without authorization.

## Phase status

| Phase | Gate | Status | Notes |
|---|---|---|---|
| 0 Discovery | G0 | **COMPLETE** | Audits + inventories + baseline recorded |
| 1 Design system foundation | G1 | **COMPLETE** | Tokens, palette, typography, 14 themes, theme tests |
| 2 Reference implementation | G2 | **COMPLETE (code + widget tests)** | Home + floating nav + 5-tab shell; screenshot gate still pending |
| 3 Parallel feature redesign | G3 | IN PROGRESS | Fuel + Maintenance COMPLETE; Insights theming partial, full hierarchy pending |
| 4 Supporting experiences | G4 | IN PROGRESS | Gallery, settings grouping, onboarding/splash COMPLETE; secondary screens + sheets pending |
| 5 Quality & stabilization | G5 | PARTIAL | Theme matrix + business-logic/widget tests pass; golden tests, visual QA and release build pending |

## Execution strategy

This harness supports a limited native exploration subagent, not the full
multi-worktree agent fleet described in the brief. Work therefore proceeds as
sequential, coherent commits in one integration branch, using the audit
subagents' findings as the A00/A01 inputs. Feature ownership from
`AGENT_OWNERSHIP.md` is retained as the contract for any future delegated work.

## Definition of done

See `HANDOFF.md`. Gates are only marked passed when their validation evidence
exists. Visual validation requires a device/emulator; if unavailable it stays
explicitly pending (`VISUAL_QA.md`).
