# ADR-0042: The player's car has two levels of detail, rich on High and above, swapped only when the car stands still

- Status: proposed (lands with #1687)
- Date: 2026-12-18
- PRs: #1687
- Area: performance
- Owner: game/scripts/models.gd (`player_meshes`, `RICH_BODIES`, `has_rich_body`, the rich cache), game/scripts/car.gd (`detail_pending`), game/scripts/main.gd (`_set_quality`)
- Guards: check_garage (3 meshes per car at both levels, rich bodies at most 10,000 triangles, stock triangle counts pinned, cars without a rich body byte-identical at High, showroom equals High, rich body built once, swap waits while driving and happens when stopped)

## Context
F (17-18 Dec) wants the garage cars modelled in much more detail. The phone's frame grows with draw calls,
not triangles, and only one player car is on screen, but a rich body takes ~30 ms of GDScript to build on a
desktop CPU, more on a weak phone, and Auto's live steps (ADR-0035) can cross High during a drive.

## Decision
- Each shop car may register a rich body (`RICH_BODIES`). It is used when the quality is High or above
  (`Models.rich_road`, set by main.gd; models.gd never reads tiers.gd, so the city bake does not depend on
  it), on the road and in the garage stage, and always in car sheets; Low and Medium keep the stock body
  unchanged, and their garage stage runs without MSAA.
- Both levels are exactly 3 meshes (body, head lamps, tail lamps): the same 3 draw calls, vertex colours only.
- Budget: at most 10,000 triangles for all three rich meshes together, the GT wing included.
- A rich body is built once per kind, paint, stripes and wing and kept (at most 8, then cleared).
- A quality change that crosses High marks the car `detail_pending`; the car swaps its body when it next
  stands still (under 0.5 m/s), never mid-drive. Auto's own hysteresis (30 s settle, 120 s calm to step up)
  bounds how often that can happen.

## Consequences
- Every Android phone on «Najlepsza» (Ultra) and every iPhone on High draws the rich car; phone benches
  (A56, Nothing) gate each new rich car.
- A car remodel adds a builder class and one `RICH_BODIES` row; nothing in car.gd or main.gd changes.

## Revisit when
- A phone bench shows the shadow pass or the build time of a rich car hurting a weak phone, or traffic and
  rival cars get rich bodies (many on screen at once: then MultiMesh and distance levels, not this rule).

## History
- 2026-12-18: proposed with the Bolonez and hatch pilot (#1687); deferred swap and cache after the audit.
