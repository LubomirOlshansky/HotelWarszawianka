# Plac Piłsudskiego: area truth map (ground first)

Area pass, second area after Warszawa Centralna north (the Centralna pilot's workflow, draft v1).
Claim: the paved field of Plac Piłsudskiego, the lawns and walks round it, the Tomb's forecourt, and
the edges to Królewska, the square's east road and Ogród Saski's first ring. Thread: Pałac Saski
reel and Plac Piłsudskiego rebuild (F, 2026-12-03). F on 2026-12-03 13:31, on the grey-box frame:
"I don't like how this plac looks, and its edges between textures." Evidence (local only, never
committed): 3D Tiles top and orbits `refs/saski_reel/3dtiles_ground/` (R 110 m round (-800, -790))
and `refs/saski_reel/3dtiles_area/`; the grey-box frame from the reel camera (`--cams=reel:-850,,-790,270,-35,260`).

## What the game draws today, and why it reads wrong

- The paving is `ground.gdshader`'s `plac_at`: one axis-aligned box `PLAC_BOX` (x -840..-718,
  z -868..-735) painting a 6 m chequer over bare ground and footpaths. The real field is not a box:
  it is a stepped cross, turned a few degrees off the game's axes, so the chequer's lines run
  across the real edges and the box cuts straight through the lawns' notches.
- No edge exists where paving meets lawn: grass stops on a hard texture line, sometimes a metre
  off the paving, with bare ground showing in the gap.
- The walks north and south of the field (pale concrete strips) and the Tomb's forecourt are drawn
  as 2.2 m footpaths or bare ground, not as the wide paved strips they are.
- Nothing marks the field's outline to the east road: kerb and paving meet as two flat colours.

## Truth by layer (from the 3D top view, north up; game +x east, +z south)

**(a) Levels.** One level. The field is flush with the walks; the lawns sit a kerb's height (~8 cm)
below a granite edge; the roads are a full kerb (~14 cm) lower.

**(b) Edges.**

| edge | today in the game | truth | verdict |
| --- | --- | --- | --- |
| field / lawns (all the cross's notches) | texture line, gaps | a 0.5 m dark granite border strip on the paving side, a low granite lawn edge | ADD border in the shader, ADD the lawn edge as a thin site strip |
| field / east road | flat colour change | the border strip, then the walk, then the kerb (map `kerbs` 1713, 5038, 6710) | KEEP kerbs, ADD border |
| field / north and south walks | box edge | flush, the border strip between them | ADD |
| field / Tomb forecourt (west arm) | bare ground | the cross's west arm runs to the Tomb at the same paving | TYPE: paving |
| lawns / garden paths | as today | as today | KEEP |

**(c) Surfaces.**

| surface | truth | colours |
| --- | --- | --- |
| the field | a stepped cross. Its main body is the square's east part; a narrower west arm runs to the Tomb; short north and south arms run to the walks. Panels about 6 m square, each a mosaic of 1.5 m granite slabs mixed light and mid grey at random (the top view's "pixel" look), outlined by thin darker bands about 0.3 m | slabs #b8b8b3 / #a6a6a1, bands #8a8b88 |
| the border strip | 0.5 m, along every outline edge of the field | #7d7e7b |
| the north and south walks | pale concrete slabs in a 3 m grid, the strips 8-10 m wide, running from the field to Królewska (south) and to the Metropolitan corner (north) | #c4c2bb, joints #a9a8a2 |
| lawns | as mapped, but meeting the field's outline exactly | map grass |

**(d-g)** Structures, furniture, life and night are the later steps of the pass (the Tomb and
arches, the masts' light pools, the guard). Out of this ground step.

## Build (one PR, ground; Codex builds, Opus accepts)

1. Digitise the field's outline as a polygon in game metres from the top view, registered on mapped
   points (the east road's kerbs, the Tomb's site centre, the Metropolitan's outline). Note its axis
   angle.
2. Replace `PLAC_BOX` with the field: a few rotated rectangles in the field's own frame (the cross's
   arms), tested cheaply (a bounding box first, as now). The pattern runs in that frame: the 6 m
   panels, the random light/mid slab mosaic per 1.5 m cell, the 0.3 m bands, the 0.5 m border along
   the outline. The walks get their own pale 3 m grid. The far-view fade of the panel step stays.
3. Where the map's grass overlaps the field, the field wins; where a gap of bare ground is left
   between field and lawn, the grass reaches the outline. If this needs the map, write the ids and
   the fix for a map-engineer override instead of editing `centrum.json`.
4. The lawn edge: a thin low granite strip along the outline's lawn sides, part of an existing
   plac site's merged mesh (no collider, no new material or draw call).
5. Checks: verify set, the grey-box frame and a close frame at the driving camera, day and night,
   runtime and `--prebuilt`, before and after; bench before/after (shader cost in the square only).
