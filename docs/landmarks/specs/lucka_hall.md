# Łucka City's garden podium and stone annexe (part of site `lucka`)

## 1. Identity

**Address and place.** The low east part of the Łucka City complex, **ul. Łucka 15**, Wola. OSM part 7476
in `centrum.json` (unnamed, 877 m2, 62 x 15 m), centre about game (-2451, 240), x -2463.2 to -2431.8,
z 205.0 to 268.8. It lies between the tower (west), the Cosinus school (north), the glass podium of Prosta 32
(south) and a back lane (east). It has **no street front**: its long side faces east-north-east to the lane.
The number comes from the OSM outline "Łucka City", which holds this part, and from the title of the Commons
photo taken on its roof garden ("Łucka 15, taras na II piętrze", 2017). No number plate is seen, and no
Street View frame in the pack shows the building (section 3).

**It is not a 4.3 m hall.** The 4.3 m is only a one-storey tag. The 3D view shows a two-storey podium with a
garden on its roof, and a stone block 19 m tall on its south part.

Judged first, in this order:
1. The **roof garden**: lawn, a pale winding path and dark shrubs, 8 m up behind a pale parapet.
2. The **stone annexe** at the south end: pale beige rock-faced stone, white piers and small deep-brown
   windows towards the garden; a flat brown roof with a pale edge, about 14 x 13 m.
3. Its **curved south front**, dull red with one dark ribbon window in the 3D views (no photo shows it).
4. The **long east wall** on the lane: pale strips with dark panels between them.

**Decision: add it to the site's model (fix b). Do not narrow the zone, do not pass it as `keep`.**
- It is truly missing. `replaces()` is true for its OSM centre (-2451.0, 240.0), and `_build_lucka` draws
  only parts of 20 m or more.
- **Letting it go would draw nothing.** Part 7476 is not in `lod2.json`'s `keep_osm`, so the game never draws
  its plain block. The LoD2 run that hides it (vertices 271962 to 273174, box centre (-2465.6, 233.7)) has
  no roof over it: LoD2 stops at the tower's east wall.
- A zone narrow enough to free that run's centre would bring the whole LoD2 tower back inside our tower.
- A plain 4.3 m box would also be the wrong shape.

## 2. Massing

3D check: refs/lucka/3dtiles/lucka_top.png 2026-12-22, with the eight orbit views `lucka_h000.png` to `lucka_h315.png` (rendered 2026-12-20). LoD2 has nothing here, so the heights are measured on the views: the same corner found in two to five of them agrees to about 0.3 m. The plan corners land within about 1 m of the OSM outline.

**Heights** are metres over `gh = _ground_under(hall ring)`, about 11.43 absolute (the outline's ground runs
from 11.43 to 12.13). Allow 0.5 m: the view's zero is the lowest ground sample near the site.

**Frame.** `kit_front(LUH_O, LUH_N)` with `LUH_O` (-2431.8, 264.8) and `LUH_N` (-2449.2, 205.0): u runs
north along the lane wall (0 to 62.3), +v points out to the lane, so the building lies at v 0 to -14.6.

**Footprint** (`build/lucka/footprint.txt`; read it at run time with `_outline_at`):
(-2460.0, 208.1) (-2449.2, 205.0) (-2431.8, 264.8) (-2445.8, 268.8) (-2446.3, 266.9) (-2445.0, 266.6)
(-2446.5, 261.4) (-2450.8, 246.6) (-2452.1, 247.0) (-2459.0, 223.4) (-2462.1, 212.8) (-2463.2, 209.0).

**Volumes**, as (u, v) rings that follow that outline. Wind each with `kit_ccw`; walls start at gh - 1.

| Block | Ring (u, v) | Top |
| --- | --- | --- |
| garden podium | (23.9, 0) (62.3, 0) (62.3, -11.2) (62.4, -14.6) (47.4, -14.6) (23.9, -14.5) | 7.9 |
| stone annexe | (9.0, 0) (23.9, 0) (23.9, -14.5) (22.8, -14.5) (22.8, -13.2) (8.9, -13.2) (8.1, -11.0) (7.6, -8.8) (7.4, -6.6) (7.6, -4.4) (8.1, -2.2) | 19.0 |
| south terrace | (0, 0) (9.0, 0) (8.9, -13.2) (2.0, -13.2) (2.0, -14.5) (0.1, -14.6) | 7.9 |

The annexe's bow (7.4 at mid-front) stands over the terrace. The real tower wall is at about v -11.4; our
tower follows OSM and stands at v -13.2 to -14.6. Run everything on to our tower, so no slot is left.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -2451, 240 (this building) | h 4.3 m (OSM tag only), 12 corners, 62 x 15 m, 877 m2; hidden by the zone | three volumes at two levels, not one low box | fixed: built as the next three rows |
| garden podium | inside the same outline | about 38 x 12 m, deck at about 7.9 m, parapet top 8.7 to 9.2 m, planted | fixed: prism to 7.9 m with a parapet to 8.7 m |
| stone annexe | inside the same outline | about 14 x 13 m, roof edge 19.1 m, bowed south front | fixed: prism to 19.0 m with a bowed end |
| south terrace | inside the same outline | dark strip south of the bow, white parapet to 8.7 m; its deck is in deep shade | fixed: prism to 7.9 m; the deck level is inferred from the parapet |
| light well by the school | the outline runs to u 62.3 | garden's north wall at u 60.5, a dark gap of about 2 m behind it | differs: the podium fills the outline, the gap is too narrow to read |
| tower at -2474, 239 | h 103.3 m tag, LoD2 97.6 m, 26 corners, 771 m2 | white tower | not ours: `lucka.md`, unchanged |
| wings at -2464, 261 and -2461, 269 | h 86.8 and 70.3 m tags, 362 and 142 m2 | white wings west of the annexe | not ours: `lucka.md`, unchanged |
| wings at -2474, 211, -2477, 206 and -2475, 200 | h 73.6, 53.8 and 37.3 m tags | white steps down to Łucka | not ours: `lucka.md`, unchanged |
| Cosinus at -2455, 199 | h 14.2 m tag, LoD2 about 17 m, 9 corners, 387 m2 | white school with red panels, north of the garden | not ours: outside the zone, own LoD2 run |
| slab at -2422, 211 | h 20.8 m tag, LoD2 about 25 m, 81 x 26 m, 1183 m2 | long grey office slab across the lane | not ours: outside the zone, own LoD2 run |
| parts at -2451, 278, -2427, 275 and -2426, 271 | h 70.0, 14.2 and 4.3 m tags | Prosta 32 and its glass podium | not ours: site `prosta32` |

## 3. Facade, base to top

**No street photo of this building exists in the pack, and none is likely:** towers, the school, the office
slab and Prosta 32 enclose it. **The S7 gate is met by a garden-level photo instead**, taken by a person
standing on the roof garden, 8 m above the street:
`refs/lucka/photos/commons_lucka15_taras_2017.jpg` (2017-04-29, looking south). It proves the annexe's garden
(north) wall and the garden's planting, and nothing else. The garden side is the hero because the helicopter
and the orbit camera see it; no driver does. The east, south and west sides are still read from 3D Tiles only.

How the photo was placed: the wall ahead has two stone fields, a white pier between them and two rows of
four windows, as the annexe's north wall has in h180 and h225. **The long stone wall on its right is the
tower's base, not this building**; the white block on its left is the office slab across the lane.

Opened and of no use for this building:
- `commons_lucka15_widok_od_Luckiej_2017.jpg`: the tower from Łucka. It shows only that the tower's base has
  stone cladding too, grey-brown in dull light.
- `commons_SAN_i_Lucka_City_2019.jpg`: the Łucka street front; the podium is hidden.
- Street View `x3ejzO5Mv_tkPRea_NR6Aw_h336.jpg` (2026-05, from Prosta): Prosta 32 and its glass podium cover this building completely.
- `CAoSF0NJSE0wb2dLRUlDQWdJQ2p0ZVRLM3dF_h200.jpg` (2024-04, a visitor's panorama): a glass entrance, a
  hoarding and a building site. The tower should be in this view and is not, so its position is not reliable.
- `CAoSF0NJSE0wb2dLRUlDQWdJRHE5c3ZRc2dF_h159.jpg` and `CAoSFkNJSE0wb2dLRUlDQWdJRDQ1NnFMQXc._h067.jpg`: office interiors.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | the back lane and the office slab | 270 | none (no street-level photo reaches the lane; read from 3D Tiles h315 and h270) | no | long podium wall with pale strips and dark panels; annexe with pale strips, two rough stone fields and two small windows |
| south | the back of Prosta 32's podium | 0 | none (hidden from Prosta by Prosta 32, see frame x3ejzO5Mv_tkPRea_NR6Aw_h336; read from 3D Tiles h315) | no | bowed front, dull red in h270 and h315, with one dark ribbon window, dark below, a white pier at the east end |
| north | the roof garden, then the Cosinus school | 180 | refs/lucka/photos/commons_lucka15_taras_2017.jpg (garden level, not a street) | yes | annexe wall in two fields of pale beige rock-faced stone, white pier between them, two rows of four brown-framed windows, one grille, a small glazed porch in the west corner |
| west | the tower | 90 | none (party wall, covered by the tower to its full height) | no | nothing to see: the wall stands against the tower |

**Podium, lane wall** (v 0, u 23.9 to 62.3), plain `LUH_RENDER`:
- Pale strips 0.4 wide, gh to gh + 7.9, at u 31.5, 36.4, 43.1, 50.5, 57.6 and 62.0: one
  `kit_lesenes(c - 0.2, c + 0.2, ..., 1, LUH_TRIM, 0.4)` each.
- Dark panels gh + 1.2 to 7.2 in the bays 24.3 to 31.1, 36.8 to 42.7, 43.5 to 50.1 and 50.9 to 57.2: one
  `kit_panes` each, `lights` false, `LUH_PANEL`. **Inferred:** the view cannot tell glass from cladding, so
  they stay dark. The bays 31.7 to 36.2 and 57.8 to 61.8 are plain.

**Annexe, east** (`kit_front` from (9.0, 0) to (23.9, 0); u' = u - 9.0):
- Pale strips gh to gh + 18.6 at u' 0.4 (0.8 wide), 3.0 (0.5), 9.1 (0.5) and 14.5 (0.8).
- Rough stone fields u' 3.3 to 8.8 and 9.4 to 14.1, gh + 7.9 to 18.6: `kit_joints`, `du` 1.1, `dy` 0.9.
- One small window in each field: `kit_panes` 0.8 x 0.9 m, u' 6.0 and 12.0, sill gh + 11.4.
- A dark slot over the first: `kit_ledge(3.3, 8.8, gh + 14.0, 0.25, LUH_STONE darkened 0.35, 0.04)`.

**Annexe, north: the hero side** (`kit_front` from (23.9, 0) to (23.9, -14.5); u' runs west). Materials and
window shapes are from the photo. Positions are from the 3D views; sizes are scaled from the photo by those
positions, good to about 10 %.
- White piers gh + 7.9 to 18.6 at u' 0.4 (0.8 wide) and 6.8 (1.0).
- Stone fields u' 0.9 to 6.2 and 7.4 to 14.4, `kit_joints` as on the east. The real squares are about
  0.55 x 0.38 m, too fine for the driving zoom: each drawn square stands for about two by two.
- Windows at u' 2.4, 4.5, 8.8 and 10.9, sills gh + 8.3 and gh + 11.0, all 1.2 m wide and 1.1 m tall:
  `kit_casement(u', sill, 1.1, 0.6, LUH_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)`. The lower row starts
  just above the lawn. A pine hides part of the two east windows of the lower row; h180 shows them.
- Grille: `kit_panes` 1.2 x 0.4 m at u' 10.9, sill gh + 13.2, `LUH_PANEL`, `lights` false.
- **Glazed porch** in the corner with the tower: in the main frame `_ubox(23.9, 26.1, -14.5, -12.3, gh + 7.9,
  gh + 10.3, PAL_GLASS_DARK)`, then on this front `kit_canopy(13.3, gh + 10.3, 1.2, 2.4, LUH_TRIM, LUH_STONE)`.
  The photo shows brown posts and a thin pale roof; its size is good to about 0.5 m. h180 shows a box there too.
- Left out as too small: the grey plinth (0.4 m) and the thin joint near the west end.
- **Not settled:** in the photo the wall's top edge falls to the west, to about gh + 17 to 18 at the porch.
  The 3D views show it level at 19. Build it level.

**Annexe, bowed south front.** Six facets between the seven bow corners in section 2, one `kit_front_out` each,
`out` = south (-u). On each facet, over its full width:
- dark glass gh + 8.0 to 12.7: one `kit_panes`, `PAL_GLASS_DARK`, `lights` true;
- red band gh + 12.8 to 18.5: `kit_ledge`, 5.7 tall, 0.1 proud, `LUH_RED`. **The red is re-judged and kept,
  but inferred:** it shows in h270 and h315 beside a pier that stays white and stone that stays grey, so it is
  not the views' colour cast. The garden photo looks at the opposite wall and cannot confirm it. Whether it is
  paint, brick or panels is not known; it is not the beige stone. Draw it plain, without joints;
- ribbon window gh + 14.6 to 16.4: `kit_face(0.1)`, then `kit_ribbon`, step 1.1, frame `PAL_DARK_STEEL`.
  Its levels are good to about 1 m (the bow distorts the reading). Put the face back to 0 after it.
- White pier at the east end: `_ubox(8.7, 9.5, -0.8, 0.12, gh + 7.9, gh + 18.6, LUH_TRIM)` in the main frame.

## 4. Roof

- **Annexe:** flat, gh + 19.0, `LUH_ROOF`. Pale edge: `kit_ledge_ring`, gh + 18.6, 0.45 tall, 0.1 proud,
  `LUH_TRIM`. Two pale vents near the north-east corner, `_ubox` 0.9 x 0.9 m, 1.3 m tall, at (22.2, -1.0) and (19.9, -1.0).
- **Parapets**, gh + 7.9 to 8.7, `_ubox` 0.3 m thick, `LUH_TRIM`: lane side u 23.9 to 62.3 and u 0 to 9.0
  (v -0.3 to 0); north end u 62.0 to 62.3; south end u 0 to 0.3 (both v -14.5 to 0).
- **Garden deck** (podium top): `LUH_LAWN`. All pieces below stand on it, in the main frame.
  - Path 1.4 m wide, a `_prism` strip 0.06 tall, through (55.0, -14.5) (54.6, -11.6) (53.8, -9.6) (51.9, -8.1)
    (48.8, -5.8) (46.1, -3.8) (42.4, -2.0), `LUH_PATH`.
  - Gravel patch, `_prism` 0.05 tall: (54.8, -7.8) (55.9, -5.8) (57.3, -3.3) (55.9, -0.9) (53.3, -1.7) (53.8, -4.4), `LUH_PATH`.
    Where it meets the path, the different heights keep the two apart.
  - Four shrub beds, `_frustum` 0.8 tall, drawn in 0.4 m at the top, `LUH_SHRUB`:
    (59.7, -10.8) (59.2, -4.9) (55.9, -6.9) (56.2, -11.0); (60.2, -2.5) (59.7, -0.5) (57.9, -0.5) (57.8, -2.9);
    (52.9, -5.9) (52.3, -3.2) (45.5, -0.7) (47.6, -2.9); (52.2, -11.1) (50.6, -9.0) (46.6, -6.4) (45.9, -9.5).
  - No bench: its triangles went to the porch and the window frames on the hero side.
- **Canopy** over the tower's north garden door (seen in h225 and h270; not the porch of section 3): `kit_front` along our tower's wall from (54.7, -14.6) to (59.9, -14.6)
  (it faces +v), then `kit_canopy(2.6, gh + 10.2, 2.6, 2.6, LUH_TRIM, LUCKA_WHITE)`.
- **South terrace:** flat, `PAL_ROOF_DARK`.
- The garden's south third is in shadow in every view. The photo shows lawn, a sett path, conifers and
  rhododendrons in bark beds near the annexe, but their plan positions cannot be read from one photo: plain
  lawn there. The steel bollard lamps (two seen, about 1 m tall) and the bin are left out as too small.

## 5. Colour and material

**From the garden photo** (overcast, so close to true): stone, trim, window frames, path. **Inferred from the
3D views**, judged on sunlit parts because their shade is blue: everything else. The views make the stone look
grey-brown; the photo shows pale beige and grey with dark clefts and a few ochre squares (field average about
#b6aa9d, clean squares about #c0b3a5). The same stone on the annexe's east wall is inferred from its relief.

| Part | Colour | Material |
| --- | --- | --- |
| Annexe walls | new `LUH_STONE` #bdb1a3, pale beige-grey rock-faced stone (photo) | M_STONE |
| Podium walls | new `LUH_RENDER` #a4a69e, pale grey | M_STONE |
| Strips, copings, piers, parapets | new `LUH_TRIM` #dedbd3 (photo: the garden pier) | M_STONE |
| Bowed front | new `LUH_RED` #94625c, dull brick red (inferred, 3D views only) | M_STONE |
| Dark lane panels | new `LUH_PANEL` #4b5058 | M_PANE, unlit, set by the kit |
| Windows | `PAL_GLASS_DARK` | M_PANE, set by the kit |
| Garden window frames | new `LUH_FRAME` #45291f, deep brown (photo) | set by the kit |
| Annexe roof | new `LUH_ROOF` #7d7274, brown-grey felt | M_STONE |
| Lawn | new `LUH_LAWN` #5f7a45 | M_STONE |
| Path and gravel | new `LUH_PATH` #b2a798 (photo) | M_STONE |
| Shrubs | new `LUH_SHRUB` #44583c | M_STONE |

All in the site's one surface: no new material, light, shader instruction or draw call.

## 6. Ground

Walls start 1 m under gh, so nothing floats on the 0.7 m fall. Car collision: `_collide(hall ring)`, and the
ring goes to `pocket_rings`, as the site's other parts do. `centrum.json` has no tree or parked car inside the
outline. The lane, its hedge, the parked cars and the skip are not in this job.

## 7. Night and hours

Night check: no night photo (none in refs/lucka; the pack is daytime only), family default
Family: residential grid
Profile: flats_warm (part of a block of flats; what the annexe is used for is not known)

Call `kit_night("flats_warm")` after every `kit_front` or `kit_front_out`, because each new front resets it.
Do not call `kit_flood`: it lasts for the whole site and would change the tower.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | whole building | no light element | not lit | no night photo and no sign seen; the garden's low bollard lamps (day photo) are too small to draw; only the windows light up, by the profile |

By day and in rain: the tower shades the garden from the west, so the morning sun lights the lane wall and the lawn; on a wet night only a few warm windows of the annexe reflect on the dark deck.

## 8. Detail level and budget

L2, triangle budget 1350 for the whole site `lucka`: 683 for the towers (`lucka.md`), about 645 for this part,
and a margin of about 20. The repeated kit parts, planned with:

```sh
python3 -I tools/facade_budget.py panes:11 casement:8 ribbon:6:2 lesenes:1:12 joints:4:14 canopy:2 --base=366 --budget=650
```

The base holds the massing (338, without the old bench), the porch box (12) and the mullions of the eight casements (16).

If it runs over, drop the vents first, then the joints on the east wall; keep the north (hero) wall whole. Never raise the number.

**Files and functions to change:**
1. `game/scripts/landmarks/skyline.gd`
   - By the `LUCKA_*` constants: add `LUH_AT := Vector2(-2446.0, 232.0)` (checked: only this outline holds
     it), `LUH_O`, `LUH_N` and the `LUH_*` colours.
   - `_find_lucka()`: after `sites[-1]["ring"] = outline`, add `sites[-1]["hall"] = _outline_at(LUH_AT)`.
     Leave the zone, `keep` and the 20 m filter of `parts` as they are.
   - `_build_lucka()`: after the `parts` loop, call the new `_build_lucka_hall(site["hall"])` when that ring has
     at least 3 points. Change nothing else of the towers.
   - New `_build_lucka_hall(ring)`: set `_g` to `_ground_under(ring)` and put it back at the end. Start with
     `kit_front(LUH_O, LUH_N)` and make all plan rings with `_lpoly` while that frame is set; take the other
     fronts' world end points with `_w` before the first of them changes the frame. Then the three prisms,
     fronts, roofs, garden, `_collide(ring)` and `pocket_rings.append(ring)`. Kit parts and core only
     (`check_facade_kit.py`).
2. `game/tools/check_mesh_quality.gd`: `BUDGET["lucka"]` 850 to 1350, with the reason.
3. `game/tools/check_sites.gd`: extend it with one guard. (-2451.0, 240.0) and (-2465.6, 233.7) are replaced
   by `lucka` and that site has a `hall` ring; (-2455.2, 199.1) and (-2422.4, 210.6) are not replaced by it.
4. `tools/bake_sectors.py`: **no edit**. "Łucka City" is in `SITE_NAMES`, and the index's `site_parts` already
   hold this part. Run it, then `bake_city.gd` and `check_map_data.py`, so the prebuilt city gets the new model.
5. `docs/changes/`: one change note. Leave `lucka.md` alone: this file adds to it. The photo also shows
   beige stone on the tower's base above the garden, which our white tower lacks: a separate job.

Shots: `tools/turntable.sh lucka`, `tools/closeups.sh lucka --at=-2441,240`, and a city before/after from above
the lane, also with `--prebuilt`. Look for: no slot between the annexe and the tower, no flicker where the
bow meets the terrace, the garden wall beside the garden photo, the garden readable from the driving camera, the school and Prosta 32 unchanged.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | prism | 38.4 x 14.6 m, top 7.9 | u 23.9..62.3 | LUH_RENDER, top LUH_LAWN | 1 roof garden |
| lane_wall | 6 strips, 4 dark panels | strips 0.4 m, panels 6.0 m tall | v 0, u 23.9..62.3 | LUH_TRIM, LUH_PANEL | 4 east wall |
| annexe | prism with a bowed south end | 14.9 x 13.2 to 14.5 m, top 19.0 | u 7.4..23.9 | LUH_STONE, LUH_ROOF | 2 stone annexe |
| annexe_trim | 6 strips, 4 joint fields, edge ring, white pier | strips 0.5 to 0.8 m, edge 0.45 m tall | east and north walls, roof edge | LUH_TRIM, LUH_STONE | 2 stone annexe |
| annexe_windows | 8 `kit_casement`, 2 `kit_panes` | 8 of 1.2 x 1.1 m, 2 of 0.8 x 0.9 m | north sills 8.3 and 11.0, east sill 11.4 | LUH_FRAME, PAL_GLASS_DARK | 2 stone annexe |
| grille | `kit_panes` | 1.2 x 0.4 m | north wall, u' 10.9, sill 13.2 | LUH_PANEL | 2 stone annexe |
| bow | 6 facets: dark glass, red band, ribbon window | 13.2 m wide, 8.0 to 18.5 | south end, u 7.4..9.0 | LUH_RED, PAL_GLASS_DARK, PAL_DARK_STEEL | 3 curved front |
| terrace | prism | 9.0 x 14.6 m, top 7.9 | u 0..9.0 | LUH_RENDER, PAL_ROOF_DARK | 3 curved front |
| parapets | 4 boxes | 0.3 m thick, 0.8 m tall | podium and terrace edges | LUH_TRIM | 1 roof garden |
| garden | path strip, gravel patch, 4 shrub beds | listed in section 4 | on the deck, u 42..61 | LUH_PATH, LUH_SHRUB | 1 roof garden |
| porch | glass box and `kit_canopy` | 2.2 x 2.2 m, roof underside 10.3 | garden's south-west corner, u 23.9..26.1 | PAL_GLASS_DARK, LUH_TRIM | 2 stone annexe |
| canopy | `kit_canopy` | 5.2 x 2.6 m, underside 10.2 | tower wall, u 54.7..59.9 | LUH_TRIM | 1 roof garden |
| vents | 2 boxes | 0.9 x 0.9 x 1.3 m | (22.2, -1.0) and (19.9, -1.0) | LUH_TRIM | 2 stone annexe |
