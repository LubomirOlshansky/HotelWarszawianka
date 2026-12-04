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

### Build measurements (2026-12-03)

The 1600 × 1600 top view was registered with a weighted similarity fit. Image coordinates
increase east and south from the top left. Subtract (800, 800), rotate by **−0.216°**, scale by
**0.24788 m/px** (4.034 px/m), and add **(−800.175, −789.315) m**. The weighted RMS residual is
1.12 m. The Metropolitan facade feet carry 0.35 weight each because the facade obscures the
exact footprint corners in the nearly vertical view. The other ties carry unit weight.

| Control | Image (px) | Game (x, z), m |
| --- | --- | --- |
| West kerb 1713, bend into straight | (1074, 492) | (−732.99, −867.38) |
| West kerbs 1713 / 6710, shared point | (1138, 753) | (−716.70, −801.32) |
| West kerb 6710, south bend | (1204, 997) | (−700.70, −740.32) |
| East kerb 5038, north end | (1108, 397) | (−723.06, −889.80) |
| Tomb, centre of the site | (533, 881) | GROB (−865.75, −768.70) |
| Metropolitan, west of entrance | (737, 399) | (−817.20, −887.60) |
| Metropolitan, south facade at entrance | (805, 411) | (−798.60, −884.00) |

The paving lines fit within about 0.5 m of a field frame at **−14.2°** from game +x towards
+z (14.2° north of east), with origin (−800, −790). Its unit vectors are
`u = (0.969445, −0.245307)` and `v = (0.245307, 0.969445)`. The rects overlap at the
arms so the border runs only around the perimeter.

| Field rectangle | u min … max (m) | v min … max (m) |
| --- | --- | --- |
| East body and north/south arms | −10 … 81.5 | −53.6 … 63.3 |
| Shoulders | −26 … 81.5 | −44.3 … 53.2 |
| Tomb arm | −79 … 81.5 | −14.4 … 23.1 |

The registered walk mouths measure about 15.5 m across. The shader follows those mouths and
the mapped plaza and lawn edges. The north walk steps out into the Metropolitan corner and
the south walk ends on the skewed Królewska pavement. The east promenade joins the mapped
kerbs. The lawn edge follows four runs in the mast mesh, with terrain samples at 20 intervals.
Its chamfer is 0.22 m wide and about 8 cm above the mapped grass at the crest. It uses 40
triangles and the site's stone material. The runtime city grew by 120 vertices to 3,696,701
and reported 10,919 instances in both runs. The shader takes effect in existing prebuilt
sectors. A sector rebuild is required to ship the mesh.

The southeast lawn (area 160) starts roughly 9.4 m south of the field in the map. The shader
fills that gap and the smaller seams against park area 1 and lawn 161. A map override should
extend area 160's north boundary to the field at v = 63.3, snap areas 1 and 161 to the outline,
and add the north walk and missing south walk polygons. The override should join paving
surfaces 563–565, 581 and 582 and plaza area 10719 at their existing shared edges. Replace the
inferred widths or realign the internal segments of paths 4528–4531, 4536, 4666 and 19269 when
walkway geometry or pedestrian routing needs to match the new surfaces. Area 1016 lies across
the east road and keeps its mapped edge.
