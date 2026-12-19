# ADR-0040: A model replaces LoD2 only inside its own zone; a skin house keeps its LoD2 body

- Status: proposed (lands with #1619)
- Date: 2026-12-14
- PRs: #1619
- Area: map
- Owner: game/scripts/map_builder.gd `_replaced_lod2_run` (with landmarks.gd `replaces`, `skins_near`, `skin_in`)
- Guards: check_front_bodies (verify step `frontbodies`: BODY, FRONT, MODEL)

## Context
One GUGiK LoD2 run can hold several houses of a block. `_build_lod2` decided per run: a run whose
bbox centre lies in a model's zone (`marks.replaces`) lost all its walls. F's phone shot
(2026-12-14) at Emilii Plater 18 / Hoża: the Hoża street block (blk_118255000) replaced the run it
shares with the photo-front house pf_b1560, whose front then stood alone over a dark gap under a
floating roof. Measured on map pack 3 (cloud): 1,362 replaced runs; 117 wall triangles of skin
houses dropped with them, in about 20 photo-front houses.

## Decision
- In a run a model replaces, a triangle stays when it stands (a wall: 1 m behind it,
  `_lod2_inside`) in a skin site's house and in no model's zone; it takes that house's skin and is
  left out of the block's eave lift. Everything else of the run goes as before.
- A skin site (photo front, stone skin) relies on LoD2's mass as its body, so no other site's
  replacement may take that mass away.

## Consequences
- No new triangles or draw calls: the kept walls were in the run already (city mesh, one building
  material). Sector weight 238.9 -> 239.2 MB, nodes -1 (cloud, map pack 3).
- A model that should also replace a skin house must claim it (`replaces_photo_fronts`), not rely
  on the run's centre.
- Still open (backlog): 22 photo fronts stand inside a model's zone; ~800 replaced runs lose wall
  area outside their model's zone where no skin site stands (unchecked).

## Revisit when
LoD2 runs are split per house in the bake, or replacement moves to per-triangle for all runs.

## History
- 2026-12-14: written with #1619.
