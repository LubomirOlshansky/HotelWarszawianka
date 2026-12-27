# ADR-0003: Auto draws its level's own image scale; no sharp ×1 start

- Status: accepted
- Date: 2026-12-06
- PRs: #1413 (removes loop G1b's "sharp start")
- Area: performance
- Owner: game/scripts/tiers.gd (`image_scale`), game/scripts/settings.gd
- Guards: check_tiers.gd (Auto's image on all 40 iPhone ids fits its level's pixel budget; `view.stretch_shrink` set only from `Tiers.image_scale` or `--lines=`); verify step `phonebench` (tools/check_phone_bench.py, floors in tools/phone_bench.json: iPhone 11 Auto/High ≥ 55 fps, 1 % low ≥ 36)

## Context
G1b made Auto draw High at the screen's own ×1 on the iPhone 11 and SE 2/3 (1792×828, 1.48 MP
against High's 0.96 MP budget) and fall back to ×2 only on the launch after a struggling session,
retrying ×1 after two calm sessions. The city outgrew ×1: F's iPhone 11 bench gave 35.2 fps at ×1
and 60.0 at ×2 (main bd236443, back to back).

## Decision
Auto and every level picked by hand draw `Tiers.image_scale`. The full ×1 picture is the player's
choice only (Obraz → Pełny). The session tally stays as a `--governor=log` diagnostic.

## Consequences
- The iPhone 11 picture is softer at Auto; it holds 60 fps.
- No per-session image switching: the image a player sees no longer changes between launches.
- A device bench below its floor fails the build gate, so a heavier city shows up as a red step.

## Revisit when
A live in-session quality rescue exists (quality plan rows 4-8), or the ×1 frame is cut enough to
fit the budget.

## History
- 2026-12-06: written (backfilled from #1413).
- 2026-12-10: accepted (#1413 merged).
