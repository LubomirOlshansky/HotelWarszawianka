# Holy Trinity's parish house, ul. Solec 61 (part of site `church_trojca_praga`)

## 1. Identity

**Address and place.** The parish house (the former monastery range) wrapped round the back and the
north-west side of Holy Trinity church, **ul. Solec 61**, Powiśle, on the left bank. It is not in
Praga: the site key's "praga" is an old mistake. OSM building 10151 in `centrum.json` (`religious`,
unnamed), 639 m2, centre about game (1055, 269), x 1041.9 to 1074.8, z 245.6 to 296.6. The street
side faces north-east, to ul. Solec and its car park. Proof: the blue plate "61" on the gate beside
the bell tower in `refs/solec/streetview/HNWwc1s7O5b2ShPjcNhYzg_h222.jpg` (2009). The 2026 frame
`mA8pLw7gB3r6nY0S6P6fTg_h167.jpg` shows the same tower and red roof still standing.

Judged first, in this order:
1. The **square bell tower** beside the nave: cream, an arched door at its foot, one dark arched
   belfry opening a side, a low red pyramid roof with a small cross.
2. **Red tiled hipped roofs** at two storeys, well below the church's eaves.
3. The **stepped plan**: a hipped wing to the north-west, a lean-to round the chancel, and a long
   range behind it that runs on into the next building (site `solec_dom`) under one ridge.
4. Plain cream plaster with small white-framed windows in two rows.

**Decision: add the building to the site's model (fix b), do not narrow the zone.**
- The look is distinct: a tower, an arched door and four joined roofs. The plain block has none of it.
- Narrowing cannot work on its own. `replaces()` tests the centre of the LoD2 run's box, here
  (1058.7, 271.3). That point is outside this building's outline and **inside the church's chancel**,
  because the building wraps round it. Any zone that covers the church drops this building.
- For the same reason, passing its outline in `keep` would not bring the LoD2 mass back.
- The church model already draws three rough stand-ins on this footprint (two "back wings" and a
  "side annex", `trojca_solec.md` section 2). They must go when the real house arrives.

## 2. Massing

3D check: refs/solec/3dtiles/solec_top.png 2026-12-22, with the eight orbit views `solec_h000.png` to `solec_h315.png` (rendered 2026-12-20). Heights are from GUGiK's LoD2 (`game/map/lod2.bin`), which agrees with the views.

**Frame.** The church's own: origin `SL_O` (1077.3, 252.8), `u` along `SL_A` (-0.6905, 0.7234) from
the front to the back, `v` along (-0.7234, -0.6905). So -u faces north-east, +u south-west, +v
north-west, -v south-east. World point = `SL_O + SL_A * u + b * v`.

**Heights** are metres over `gh = _ground_under(house ring)`, about -15.33 absolute (LoD2 absolute
height + 15.33). The church keeps its own `g`, about 0.2 m lower. Two storeys, walls to 6.9.

**Footprint** (`build/solec/footprint.txt`, 36 corners; read it at run time with `_outline_at`):
(1056.6, 288.9) (1048.3, 281.1) (1049.5, 279.8) (1047.7, 278.1) (1046.2, 278.7) (1043.4, 276.2)
(1044.0, 274.6) (1042.9, 273.6) (1043.9, 272.5) (1041.9, 270.6) (1046.2, 266.3) (1048.2, 268.1)
(1052.0, 264.0) (1049.8, 261.9) (1052.2, 259.3) (1045.5, 252.9) (1045.9, 252.4) (1053.1, 245.6)
(1061.4, 253.3) (1062.9, 252.1) (1065.5, 254.5) (1064.2, 255.9) (1066.6, 258.1) (1062.8, 262.0)
(1059.8, 259.2) (1054.4, 264.7) (1057.3, 267.4) (1052.7, 272.3) (1058.9, 278.2) (1063.7, 273.4)
(1066.5, 276.2) (1066.3, 276.4) (1066.1, 276.3) (1065.2, 277.2) (1074.8, 286.2) (1064.9, 296.6).

**Wall blocks** (`_prism`, from gh - 1, no flat top unless said). Inner sides run a little under the
church so that no slot is left between the two models.

| Block | u | v | Wall top |
| --- | --- | --- | --- |
| N wing | 11.4 to 21.9 | 7.4 to 22.7 | 6.9 |
| link (nave to tower) | 11.3 to 19.6 | 4.4 to 8.3 | 6.9 |
| filler by the transept | 16.7 to 19.6 | 4.4 to 8.3 | 10.7, flat tile-coloured top |
| middle block | 21.9 to 38.7 | 3.9 to 10.5 | 6.9 |
| middle block, back part | 30.9 to 38.7 | -5.1 to 3.9 | 6.9 |
| main range | 26.0 to 40.2 | -21.5 to -8.3 | 6.9 |
| main range, north-west end | 30.9 to 40.2 | -8.3 to 1.4 | 6.9 |
| lean-to by the south transept | 24.4 to 30.9 | -8.3 to -3.9 | 5.9 |
| joint to the office wing | 40.2 to 41.8 | -21.4 to -10.2 | 6.4, flat tile-coloured top |
| bell tower | 9.4 to 13.1 | 7.2 to 11.0 | 12.4 |
| stair turret | 21.9 to 25.6 | 10.1 to 13.6 | 7.6 |
| green-roofed annex | 31.2 to 37.3 | 10.2 to 13.3 | 5.9 |
| porch | 38.7 to 40.3 | 3.9 to 8.4 | 4.3 |

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 1055, 269 (this house) | h 10.9 m (LoD2), 36 corners, 31 x 44 m, 639 m2; hidden by the church's zone | two-storey ranges under red hipped roofs, ridges 10.7 to 11.9 m, eaves about 6.9 m | fixed: built as the blocks above |
| bell tower | inside the same outline; LoD2 eaves 12.4, apex 14.5 | square tower beside the nave with a red pyramid roof | fixed: own shaft and pyramid |
| stair turret | inside the same outline; LoD2 7.6 to 9.0 | small square turret with a red pyramid roof on the yard side | fixed: own prism and pyramid |
| green-roofed annex | inside the same outline; LoD2 flat at 6.0 | low box with a pale green sheet roof, north-west side | fixed: own prism, low pitch |
| porch | inside the same outline; LoD2 runs the main eave over it | a low separate porch with a curved pale green cap, south-west side | differs: built at 4.3 m as the view shows, not under LoD2's eave |
| church's "back wings" and "side annex" | not mapped as parts; three boxes in `_build_trojca_solec` | nothing of that shape: this house stands there | fixed: the three boxes are removed |
| Kościół Świętej Trójcy at 1071, 263 | h 14.0 m (LoD2), 56 corners, 17 x 31 m, 329 m2 | the church, green copper roofs | not ours: the church keeps its present model (see the note under Roof) |
| part at 1080, 298 | h 10.9 m (LoD2), 7 corners, 23 x 17 m, 351 m2 | the same range running on south-east under one ridge | not ours: site `solec_dom`, a skin on LoD2 |
| part at 1051, 298 | h 10.9 m (LoD2), 9 corners, 19 x 23 m, 350 m2 | red-roofed wing to the south-west, joined at u 40 | not ours: a separate mapped building, left to the city |
| part at 1053, 312 | h 10.9 m (OSM tag only), 6 corners, 28 x 5 m, 107 m2 | low red lean-to range on the lane | not ours: a separate mapped building, left to the city |
| part at 1032, 274 | h 4.3 m (LoD2), 4 corners, 10 x 6 m, 62 m2 | grey garage in the yard | not ours: a separate outbuilding, left to the city |
| part at 1028, 284 | h 4.3 m (LoD2), 4 corners, 13 x 2 m, 30 m2 | row of sheds on the yard wall | not ours: a separate shed, left to the city |

## 3. Facade, base to top

Two of the five Street View frames show this house. `sA8ZCJzdWa0qp9vUbGldHw_h225.jpg` shows only the
church and trees. The two `CAoSFkNJSE0wb2dLRUlDQWdJRGMxckdVSGc.` frames look away, at the car park and avenue.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-east | ul. Solec and its car park | 135 | refs/solec/streetview/HNWwc1s7O5b2ShPjcNhYzg_h222.jpg, refs/solec/streetview/mA8pLw7gB3r6nY0S6P6fTg_h167.jpg | yes | the tower: arched door, a band over it, one window, a second band, an arched belfry opening, a cornice; left of it the link with one window a floor under a red tiled eave; the N wing's wall mostly behind conifers |
| north-west | the lane by the new flats | 225 | refs/solec/streetview/mA8pLw7gB3r6nY0S6P6fTg_h167.jpg | no | the N wing's red hip and plain cream wall above the hedge, and the tower's side with its belfry opening; the yard part behind is not visible |
| south-west | the closed parish yard | 315 | none (closed yard, no street-level photo in the pack; bays read from 3D Tiles h045) | no | two rows of small windows on each range, a low porch with a curved cap, a stair turret |
| south-east | the church garden behind its fence | 45 | none (trees hide it in the 2009 frame sA8ZCJzdWa0qp9vUbGldHw_h225; bays read from 3D Tiles h225 and h270) | no | two even rows of small windows on a plain wall, a dark door next to the church |

**Window type, everywhere:** `kit_casements`, `h` 1.5, `hw` 0.5, white frame, `Bars.CROSS`, sill on,
no surround. Sills at gh + 0.9 (ground) and gh + 4.0 (first floor), measured on the hero photo.
Under every eave a `kit_ledge` 0.3 tall, 0.2 proud, its top at 6.9. Foot: `kit_ledge` 0.6 tall, 0.05
proud, wall colour darkened 0.12. No string course and no pilasters on the ranges.

**Bays** (centres in the church frame; both floors unless said):

| Face | Bays | Source |
| --- | --- | --- |
| link, u 11.3 | v 5.7 | hero photo |
| tower, u 9.4 | v 9.1, first floor only | hero photo |
| N wing NE, u 11.4 | v 13.6, 16.9, 20.6 | **inferred**: conifers hide it; h225 shows the end bay in both rows |
| N wing NW, v 22.7 | no windows; two shut slits 1.1 x 0.35 m at u 14.2 and 19.2, y 5.0, `kit_panes` with `lights` false | h135, h180 |
| N wing SW, u 21.9 | v 20.8, 18.7, 15.7; the ground bay at 15.7 is a dark door 1.0 x 2.2 m | h045 |
| turret SW, u 25.6 | v 12.6, first floor only (turret's other sides blind) | h045 |
| middle block NW, v 10.5 | u 27.2 both floors, u 29.9 first floor only | h135 |
| annex | one first-floor window on NE (v 11.8) and one on SW (v 11.8); NW blind | h180, h045 |
| middle block SW, u 38.7 | v 7.6 and 5.2, first floor only, over the porch | h045 |
| main range SW, u 40.2 | v -0.7, -4.0, -7.7; leave out the ground bay at -7.7 | h045 |
| main range SE, u 26.0 | v -11.3, -15.5, -19.3; a dark door 1.0 x 2.2 m at v -9.2 | h225, h270 |

**The tower** (hero, heights over gh):
- Door on the NE face at v 9.1: `kit_door(..., arched := true)`, 2.3 m to the crown, `hw` 0.65,
  leaf `SL_DOOR`, surround `SL_TRIM`.
- `kit_ledge_ring` at 3.1 (0.2 tall, 0.12 proud) and at 9.0 (0.25 tall, 0.12 proud).
- `kit_lesenes`, two strips 0.45 wide at the corners of the NE, NW and SE faces, 3.3 to 11.9.
- Belfry opening on NE, NW and SE: `_arch_panel`, half width 0.42, from 9.4 to spring 10.5,
  `CHURCH_DARK`, 0.03 proud. It is a dark grille, never lit. The SW side stays blind (not visible).
- Cornice: `kit_ledge_ring` at 11.9, 0.5 tall, 0.25 proud.

**The porch:** cream box with the arched door of the same type on its SW face at v 6.1 (the door is
inferred: the view is too blurred to read it).

## 4. Roof

From `solec_top.png` and LoD2's planes. Corners as (u, v, height over gh). Emit with `_quad` and
`_tri` in `M_STONE`, normals up; the slopes are meant to cut through each other at the valleys.
Tile colour unless said. The eaves already hold a 0.3 m overhang.

| Face | Corners |
| --- | --- |
| R1 N wing NE, runs on over the link | (11.1, 4.4, 6.8) (11.1, 22.8, 6.8) (16.7, 17.5, 10.7) (16.7, 4.4, 10.7) |
| R2 N wing NW hip | (11.1, 22.8, 6.8) (22.2, 22.8, 6.8) (16.7, 17.5, 10.7) |
| R3 N wing SW | (22.2, 22.8, 6.8) (22.2, 7.4, 6.8) (16.7, 7.4, 10.7) (16.7, 17.5, 10.7) |
| R4 middle NW lean-to | (20.0, 10.8, 6.6) (39.0, 10.8, 6.6) (32.2, 3.9, 11.4) (20.0, 3.9, 11.4) |
| R5 middle SW | (39.0, 10.8, 6.6) (39.0, -5.1, 6.6) (32.2, -5.1, 11.4) (32.2, 3.9, 11.4) |
| R5b flat strip at the chancel wall | (30.9, -5.1, 11.4) (32.2, -5.1, 11.4) (32.2, 3.9, 11.4) (30.9, 3.9, 11.4) |
| R6 main range SW | (40.5, 1.6, 6.6) (40.5, -21.5, 6.6) (33.0, -21.5, 11.9) (33.0, -5.1, 11.9) |
| R6b main range NW hip | (40.5, 1.6, 6.6) (33.0, -5.1, 11.9) (31.0, 1.6, 6.6) |
| R7 main range NE | (25.7, -21.5, 6.6) (25.7, -8.4, 6.6) (33.0, -5.1, 11.9) (33.0, -21.5, 11.9) |
| R7b its end at the chancel | (25.7, -8.4, 6.6) (33.0, -5.1, 11.9) (31.0, -3.9, 10.5) |
| R8 lean-to by the transept, sheet, two triangles | (24.4, -8.6, 6.1) (25.7, -8.4, 6.4) (31.0, -3.9, 10.1) (24.4, -3.9, 10.1) |
| R9 cross gable to the office wing, two slopes | ridge (36.3, -14.4, 9.5) to (41.8, -14.4, 9.5); eaves at u 40.5 to 41.8, v -11.3 and -17.5, 6.6 |

- Tower: `_pyramid`, eaves 12.4 (0.25 overhang), apex 14.5, then `_kap_cross` 1.1 m tall.
- Turret: `_pyramid`, eaves 7.6 (0.15 overhang), apex 9.0.
- Annex: one low sheet pitch, 6.3 at v 10.2 to 5.9 at v 13.5. Porch: low sheet `_hip`, 0.7 m rise.
- Chimneys, `kit_chimney`, cream, 1.2 m over the ridge or slope: (33.1, 2.1) 1.6 wide; (32.7, -7.4);
  (33.0, -14.9); (35.3, -14.8); (18.5, 14.0). Set each foot 0.5 m under the roof.
- Skylights, `kit_pitch_rooflight` 0.8 x 1.1 m: (16.6, 20.7), (13.7, 16.0), (20.4, 16.0), (29.2, 7.8),
  (32.8, 7.7), (36.6, 3.4), (37.6, -2.5), (37.6, -5.5), (37.6, -8.2). Positions are read off the
  top view to about 1 m.

**Note, not in this job:** the views show the church's own roofs as pale green copper, while the
model has grey `SL_ROOF`. They also show `solec_dom`'s roof as red tile, while its skin is grey
`SLD_ROOF`; its ridge meets ours at v -21.5, so the colour changes there in the middle of one roof.

## 5. Colour and material

| Part | Colour | Material |
| --- | --- | --- |
| Walls | `SL_WALL` #e2d6bc, the church's plaster (same cream in the hero photo) | M_STONE |
| Bands, cornices, door surrounds | `SL_TRIM` #f2ecdf | M_STONE |
| Tiled roofs | `PAL_ROOF_TILE` #a8503c | M_STONE |
| Sheet roofs (annex, porch, lean-to) | new `SL_SHEET` #93a596, weathered pale green | M_STONE |
| Window frames | new `SL_FRAME` #eceae3, white paint | M_STONE |
| Glass | `PAL_GLASS_DARK` | M_PANE, set by the kit's `_lit` |
| Doors | `SL_DOOR` #4a3a30 | M_STONE |
| Belfry openings | `CHURCH_DARK` | M_STONE |

All in the site's one surface: no new material, light, shader instruction or draw call.

## 6. Ground

Walls start 1 m under gh, so nothing floats (the ground under the outline varies by 0.3 m). Car
collision: `_collide(house ring)`, which the house has not had while it was hidden. No fence, statue,
hedge or conifers in this job: they are street furniture, not the building.

## 7. Night and hours

Night check: no night photo (none of this house in refs/solec; the pack is daytime only), family default
Family: residential grid
Profile: flats_warm (a lived-in parish house: a few warm rooms in the evening, dark late)

Call `kit_night("flats_warm")` after every `kit_front` or `kit_front_out`, because each new front
resets it. Do not call `kit_flood`: it lasts for the whole site and would change the church.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | whole house | no light element | not lit | none seen in any photo; only the rooms' windows light up, by the profile |

By day and in rain: the low morning sun lights the tower and the north-east wall, the evening sun the red south-west slopes; on a wet night only a few warm windows reflect in the car park.

## 8. Detail level and budget

L2, triangle budget 1600 for the whole site `church_trojca_praga`: the church now measures 469, about
35 of them in the three boxes to remove, plus about 1,050 for this house, plus a margin of a tenth.
Planned with:

```sh
python3 -I tools/facade_budget.py casement_dressed:34 chimney:5 lesenes:1:6 --base=590 --budget=1150
```

If it runs over, drop the bars on the yard sides (south-west, north-west) first. Never raise the number.

**Files and functions to change:**
1. `game/scripts/landmarks/churches.gd`
   - By the `SL_*` constants: add `SL_HOUSE_AT := Vector2(1054.0, 280.0)` (checked: inside the
     outline), `SL_SHEET`, `SL_FRAME`.
   - `_find_churches()`: for `church_trojca_praga` only, append `_outline_at(SL_HOUSE_AT)` to `zone`
     **before** `_add_site`, and store it after as `sites[-1]["house"]`. Leave `zone[0]` as it is.
     This makes the zone say what the site draws, for picking and for the site's box.
   - `_build_trojca_solec()`: remove the `for wv` loop (back wings) and the side annex's `_prism`
     line. Before `_collide(outline)`, call the new `_build_solec_house(site["house"])` when that
     ring has at least 3 points. Change nothing else of the church.
   - New `_build_solec_house(ring)`: `kit_front(SL_O, SL_O + SL_A)` for the masses and roofs, `_g` set
     to `_ground_under(ring)` and put back at the end, one `kit_front_out` per face for its windows,
     then `_collide(ring)`. Work out world points from `SL_O`, `SL_A` and `b`, not from `_w`, once
     a face's front is set. Kit parts only (`check_facade_kit.py`).
2. `game/tools/check_mesh_quality.gd`: `BUDGET["church_trojca_praga"]` 520 to 1600, with the reason.
3. `game/tools/check_sites.gd`: extend it with one guard: (1055.3, 269.0) and (1058.7, 271.3) are replaced
   by `church_trojca_praga`, the site has a `house` ring, and (1079.7, 297.8) is not replaced.
4. `tools/bake_sectors.py`: **no edit**. The row (1023, 229, 1102, 308) already holds the house. Run
   it, then `bake_city.gd` and `check_map_data.py`, so the prebuilt city gets the new model.
5. `docs/changes/`: one change note. This file replaces the "back wings" and "side annex" rows of
   `trojca_solec.md`.

Shots: `tools/turntable.sh church_trojca_praga`, `tools/closeups.sh church_trojca_praga`, and a city
before/after from the car park side, also with `--prebuilt`. Look for: no gap at the transept, no flicker where
house and church walls meet, the ridge meeting `solec_dom` level at v -21.5.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| n_wing | prism, hipped roof R1 to R3 | 10.5 x 15.3 m, eaves 6.9, ridge 10.7 | u 11.4..21.9, v 7.4..22.7 | SL_WALL, PAL_ROOF_TILE | 2 hipped roofs |
| link | prism under R1, plus filler | 8.3 x 3.9 m | u 11.3..19.6, v 4.4..8.3 | SL_WALL, PAL_ROOF_TILE | 3 stepped plan |
| tower | shaft, 3 band rings, lesenes, 3 belfry arches, arched door, pyramid, cross | 3.7 x 3.8 m, eaves 12.4, apex 14.5 | u 9.4..13.1, v 7.2..11.0 | SL_WALL, SL_TRIM, PAL_ROOF_TILE | 1 bell tower |
| middle | 2 prisms, R4, R5, R5b | 16.8 x 6.6 m and 7.8 x 9.0 m, top 11.4 | round the chancel, u 21.9..38.7 | SL_WALL, PAL_ROOF_TILE | 3 stepped plan |
| main_range | 2 prisms, R6 to R7b, cross gable R9, joint box | 14.2 x 22.9 m, ridge 11.9 | u 26.0..40.2, v -21.5..1.4 | SL_WALL, PAL_ROOF_TILE | 2 hipped roofs |
| lean_to | prism, sheet pitch R8 | 6.5 x 4.4 m | u 24.4..30.9, v -8.3..-3.9 | SL_WALL, SL_SHEET | 3 stepped plan |
| turret | prism, pyramid | 3.7 x 3.5 m, apex 9.0 | u 21.9..25.6, v 10.1..13.6 | SL_WALL, PAL_ROOF_TILE | 3 stepped plan |
| annex | prism, low sheet pitch | 6.1 x 3.1 m, top 6.3 | u 31.2..37.3, v 10.2..13.3 | SL_WALL, SL_SHEET | 3 stepped plan |
| porch | prism, low hip, arched door | 1.6 x 4.5 m, wall 4.3 | u 38.7..40.3, v 3.9..8.4 | SL_WALL, SL_SHEET, SL_DOOR | 3 stepped plan |
| windows | `kit_casements` | 1.0 x 1.5 m, about 33 | sills 0.9 and 4.0, bays in section 3 | SL_FRAME, PAL_GLASS_DARK | 4 white windows |
| roof_bits | `kit_chimney`, `kit_pitch_rooflight` | 5 stacks, 9 skylights | listed in section 4 | SL_WALL, PAL_GLASS_DARK | 2 hipped roofs |
