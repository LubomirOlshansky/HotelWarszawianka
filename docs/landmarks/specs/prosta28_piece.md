# Studio's gate block on Prosta (part of site `prosta28`)

## 1. Identity

**Address and place.** The low glass block on the street, joined to the west side of the Prosta 28 tower ("Studio"),
**ul. Prosta 28**, Wola, on the north side of the street, facing south-south-east. OSM part 12127 in `centrum.json`
(unnamed, 199 m2, tagged 6.6 to 24.1 m), centre about game (-2383, 258), x -2393.3 to -2373.7, z 251.1 to 266.5.
It lies inside the mapped outline "Studio A". The number comes from the Commons title of
`commons_Warsaw_Prosta_28_Studio_under_construction_phase_2_1_.jpg` (2025-01, the block in scaffolding beside the tower).
No plate reading 28 is legible in any photo. The finished block is in three Street View frames of 2026-05.

Judged first, in this order:
1. The **glass front**: five tall office floors, twelve panes wide, dark thin mullions, one flat plane.
2. The **open gate** under its west half: a car passage 6.8 m high with one square pier.
3. The **grey fin wall** on the west edge, standing forward of the glass and a little above it.
4. The **glazed lobby** under the east half, set in a grey frame.

**Decision: fix (b), add it to the site's model. The brief's premise holds here: this block is missing.**
- `P28_BOX` holds its centre, so `replaces()` drops the map's block. `_build_prosta28` takes only 20 to 30 m parts
  **over 300 m2** as wings. This one is 199 m2, so nothing draws it. The fin (part 12128, 8 m2) and the lobby
  (part 12108, 7.6 m tall, 85 m2) are lost the same way.
- The baked city agrees. The decoded meshes of sectors -5_0 and -5_1 hold the tower's corners at 24.2 and 93.0 and the
  wings' at 35.1, but no wall or roof at this block's front corners (-2389.8, 266.5) and (-2373.7, 261.9).
- Fix (a) would work, but gives the wrong look. All three parts are in `lod2.json`'s `keep_osm`, so freeing them would
  draw plain mapped boxes with an ordinary house front, not a glass wall over a gate.
- LoD2 cannot help: its run here (vertices 301608 to 302184, box centre (-2383.4, 205.5)) is the office demolished
  before Studio was built. It must stay hidden.

## 2. Massing

3D check: refs/prosta28/photos/ortho.jpg 2026-12-22, no 3D view: Google's 3D Tiles here predate the building and show a building yard with parked cars, in all nine renders. In the orthophoto the leaning tower covers this block. So the plan is OSM's and the heights are measured on two Street View frames.

**How the heights were measured.** The OSM corners were projected into `fqZxCG38nmKlTT55vfxVhg_h005.jpg` and
`wfG-wyEdUzX9hcYjRs__vg_h342.jpg` with the recorded camera spots. The corners land within a few pixels sideways, and the
two frames give the roof edge at 25.9 to 26.9 m and the gate's ceiling at 6.6 to 7.0 m over the pavement. OSM's 24.1 m is
about 2 m short, as it is for the tower (`prosta28.md`). Allow 0.5 m.

**Heights** are metres over `gh = _ground_under(piece ring)`, about 12.2 absolute. This is not the site's `g`, which is about
11.0 (the lane behind is lower): using `g` would sink the block by more than a metre.

**Frame.** `kit_front(P28_GATE_W, P28_GATE_E)` with (-2389.8, 266.5) and (-2373.7, 261.9): u runs east along the
glass, 0 to 16.74; +v points out to Prosta.

**Footprint** (`build/prosta28/footprint.txt`):
(-2385.7, 252.3) (-2381.3, 251.1) (-2380.7, 253.3) (-2376.5, 252.1) (-2375.2, 256.7) (-2373.7, 261.9) (-2374.0, 261.9)
(-2382.0, 264.2) (-2382.2, 264.3) (-2387.0, 265.7) (-2389.8, 266.5) (-2393.3, 254.5) (-2390.5, 253.7) (-2388.9, 253.2).

**Volumes**, as (u, v) rings that follow that outline to 0.1 m. Wind each with `kit_ccw`.

| Block | Ring (u, v) | From | To |
| --- | --- | --- | --- |
| upper | (0, 0) (16.74, 0) (16.74, -10.19) (12.38, -10.19) (12.38, -12.5) (0, -12.5) | 6.8 | 26.0, flat roof, then a 0.3 parapet |
| fin | (-0.65, 0.75) (0, 0.75) (0, -12.5) (-0.65, -12.5) | -0.5 | 26.8 |
| lobby | (8.35, -0.3) (16.74, -0.3) (16.74, -10.19) (12.38, -10.19) (12.38, -12.5) (8.35, -12.5) | -0.5 | 6.8, no top |
| pier | 0.8 m square, centre (6.2, -1.6) | -0.5 | 6.8, no top |

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -2383, 258 (this block) | h 24.1 m, from 6.6 m (OSM tag only), 14 corners, 199 m2; hidden, not drawn | none (older imagery); photos: five floors over a tall ground floor, top about 26.3 m | fixed: the upper block, 6.8 to 26.3 m |
| part at -2391, 262 (fin) | h 24.1 m, from the ground, 5 corners, 13 x 0.6 m, 8 m2; hidden, not drawn | none; photos: a grey wall 0.75 m forward of the glass and about 0.5 m above it | fixed: the fin, to 26.8 m |
| part at -2379, 258 (lobby) | h 7.6 m, from 3.3 m, 85 m2; hidden, not drawn | none; photos: glazed from the pavement to the ceiling | fixed: the lobby, west side at u 8.35 as in the photos (OSM 7.9) |
| part at -2384, 225 (wing behind) | h 24.1 m, 478 m2; drawn by the site, top 35.1 absolute | none; not visible from Prosta | differs: unchanged by the brief's rule, so our roof ends about 3 m above it (open question) |
| parts at -2371, 238, -2369, 242, -2370, 251 and -2368, 234 (tower) | h 73.6 and 80.2 m | none; photos: the tower and its brown stack, right of the block | not ours: `prosta28.md`, unchanged |
| parts at -2376, 240, -2370, 238 and -2368, 233 (tower's low floors) | h 14.2, 7.6 and 4.3 m | none | not ours: the tower's base stands for them |
| parts from -2378, 182 to -2371, 215 (annex, its steps and wings) | h 24.1 to 47.2 m | none | not ours: `prosta28.md`, unchanged |
| fourteen posts of about 1 m2 | h 10.9 and 14.2 m | none; photos: the tower's black columns | not ours: the base's columns stand for them |
| part at -2408, 266 (Prosta 30) | h 14.2 m (LoD2), 327 m2, outside the zone | brown office with a cream upper front | not ours: drawn by the city |
| part at -2410, 184 | h 24.1 m, from 6.6 m, 102 m2 | none | not ours: a second lost piece, on the north-west (open question) |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | ul. Prosta | 0 | refs/prosta28/streetview/fqZxCG38nmKlTT55vfxVhg_h005.jpg, refs/prosta28/streetview/wfG-wyEdUzX9hcYjRs__vg_h342.jpg | yes | five floors of twelve panes; gate with one pier at the lower left, lobby of six panes and a door at the lower right; grey fin on the left edge |
| west | the roof of Prosta 30 | 90 | refs/prosta28/streetview/Xg7J8T3xkVHjkGRTLkCt1Q_h021.jpg, refs/prosta28/streetview/fqZxCG38nmKlTT55vfxVhg_h325.jpg | no | the plain dark grey fin wall above the neighbour's roof, no windows; glass front at a slant |
| east | the forecourt, beside the tower's stack | 270 | none (edge-on in every frame found; Street View images from the east were refused with HTTP 403) | no | unseen: a return only 5.4 m deep, beyond it the tower |
| north | the lane and yard inside the block | 180 | none (no public street behind it; the nearest Google panorama is on Łucka, about 100 m north, behind the annex) | no | unseen: only a 4.5 m strip is open, the wing covers the rest |

**The east and north sides are truly unseen.** Build both as plain grey panels, with no windows.

**Glass front** (on the upper block's v 0 face, heights over gh):
- Surround: the prism's own grey, 0.35 m at each side and 0.35 m along the foot.
- Dark field: `kit_lesenes(0.35, 16.4, gh + 7.15, gh + 25.95, 1, P28_STEEL, 16.05)`. It shows between the panes as mullions and floor lines.
- Panes: `kit_panes`, twelve columns, pitch 1.3375, first centre at u 1.019, pane width 1.25:

| Row | Sill | Pane height | Lights |
| --- | --- | --- | --- |
| foot strip | 7.2 | 0.65 | false |
| floor 1 | 7.95 | 3.35 | true |
| floor 2 | 11.5 | 3.5 | true |
| floor 3 | 15.2 | 3.45 | true |
| floor 4 | 18.8 | 3.5 | true |
| floor 5 | 22.5 | 3.4 | true |

**Gate** (u 0 to 8.35): open from front to back. The fin closes its west side, the lobby its east. Ceiling: one
downward `_quad` at 6.8. Behind the pier one dark `_wall` at v -12.3, u 4.5 to 8.35, from the ground to 6.8. **u 0 to
4.5 stays open to the lane**: the photos show daylight and a parked lorry there. No barrier, sign or bollard in this job.

**Lobby front** (`kit_face(-0.3)`, u 8.7 to 16.04):
- Two grey cheeks, v -0.3 to 0, full height: u 8.35 to 8.7 and u 16.04 to 16.74.
- Dark field `kit_lesenes(8.7, 16.04, gh + 0.1, gh + 6.7, 1, P28_STEEL, 7.34)`.
- Six columns, pitch 1.223, first centre at u 9.312, pane width 1.13: upper row sill 3.4, height 3.25; lower row sill 0.2,
  height 3.1, leaving out the fifth column.
- Fifth column, u 14.205: the door, `kit_casement`, sill 0.1, height 2.45, half width 0.45, frame `P28_STONE`, `Bars.NONE`, no
  sill line; above it one pane, sill 2.75, height 0.55.

## 4. Roof

**No image shows this roof:** the 3D view is too old, and the tower hides it in `ortho.jpg`. Build it flat at 26.0 with
`_parapet`, 0.3 m, pale metal (the photos show a thin pale line on the front edge). Do not invent plant, a terrace or
planting. The fin's top is flat, 0.5 m above the parapet.

## 5. Colour and material

Sampled in `fqZxCG38nmKlTT55vfxVhg_h005.jpg`, then matched to the site's own constants. No new colour is needed.

| Part | Photo | In the game | Material |
| --- | --- | --- | --- |
| Fin, surround, cheeks, pier, side and back walls | #958f89 to #707675 | `P28_STONE` #8f8a84 | M_STONE |
| Mullions, floor lines | dark, near #353e3f | `P28_STEEL` #2c3034 | M_STONE |
| Office glass | #a0b6cc (mostly reflected sky) | `P28_GLASS` #5b8a82, the same glass as the tower beside it | M_PANE |
| Lobby glass | #394644 | `P28_LOBBY` #33424a | M_PANE |
| Ceiling, passage back wall | #504b3f, #25221f | `P28_STONE` darkened 0.45 and 0.7 | M_STONE |
| Parapet edge | pale metal | `PAL_ALUMINIUM` | M_STONE |
| Roof | unseen | `P28_ROOF` #8c9294 | M_STONE |

All in the site's one surface: no new material, light or draw call.

## 6. Ground

**A mapped service road runs through the gate** (roads 7989 and 7988, 3 m wide, centre at u 2.9), so the passage must
stay drivable. Collide the fin, lobby and pier rings, one `_collide` each. **Never `_collide` the piece's outline**: it would wall off
the road. Clear width from fin to pier is 5.8 m. The street paving, crossing, bollards and planting are not in this job.

## 7. Night and hours

Night check: no night photo (none found: the pack and the Commons photos taken near here are all by day), family default
Family: office tower
Profile: office_rows (offices on five floors; call `kit_night("office_rows")` after `kit_front`)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed ground floor, u 8.7 to 16.04 | neutral office light | with the offices | the lobby's own `kit_panes`, lit by the profile; no `kit_lobby`, it would cover the door and mullions |

No aviation lamps: the block is under 55 m. The passage stays dark: no lamp is seen in it.
By day and in rain: the front mirrors the sky and takes the midday sun, the gate stays in deep shade; on a wet night the lit floors reflect in the crossing and the forecourt.

## 8. Detail level and budget

L2, triangle budget 1480 for the whole site `prosta28`: 1089 measured in `prosta28.md`, plus about 270 for this block, plus a
margin of a tenth. Planned with:

```sh
python3 -I tools/facade_budget.py panes:84 casement:1 lesenes:1:2 --base=1181 --budget=1480
```

Measure the site before the change. If it is already above 1089, thin the foot strip to one pane first. Never raise the number.

**Files and functions to change:**
1. `game/scripts/landmarks/skyline.gd`
   - By the `P28_*` constants: `P28_GATE_AT := Vector2(-2382.9, 258.0)` (the mean of the part's corners, as `_centre` gives),
     `P28_GATE_W := Vector2(-2389.8, 266.5)`, `P28_GATE_E := Vector2(-2373.7, 261.9)`.
   - `_build_prosta28()`: in the first loop, keep the part whose `_centre` is within 1.5 m of `P28_GATE_AT`, with h 20 to 30 and
     area over 150, as `gate`. After the wings loop, call the new `_p28_gate_block(gate)` if it has 3 points or more.
     **Do not lower the 300 m2 rule for wings**: that would draw this block as a solid box across the road.
   - New `_p28_gate_block(ring)`: set `_g` to `_ground_under(ring)` and put it back at the end; `kit_front`, `kit_night`, the
     volumes of section 2, the fronts of section 3, three `_collide` calls. Do not add to `pocket_rings`: its slit
     bridging must not close the gate.
   - `_find_prosta28()` and `P28_BOX`: no change.
2. `game/tools/check_mesh_quality.gd`: `BUDGET["prosta28"]` 1400 to 1480, with the reason.
3. `game/tools/check_sites.gd`: extend it with one guard on the built site: it has a roof over (-2382, 260) at more than 20 m
   above the ground, and no `landmark` solid crosses the road from (-2387.0, 265.7) to (-2390.5, 253.7).
4. `tools/bake_sectors.py`: **no edit**, its Prosta 28 row already holds the block. Run it, then `bake_city.gd` with a renderer
   and `check_map_data.py`, because the baked meshes lack the block today.
5. `docs/changes/`: one change note. Leave `prosta28.md` as it is.

Shots: `tools/turntable.sh prosta28`, `tools/closeups.sh prosta28`, and a city before/after from Prosta at about (-2381, 289)
looking north (beside the `h005` frame), also with `--prebuilt`. Look for: daylight through the gate, no flicker
where the block meets the stack and the wing, no gap beside Prosta 30, and a car driving through to the lane.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| upper | prism with roof and `_parapet` | 16.7 x 12.5 m, 6.8 to 26.3 | u 0..16.74, v -12.5..0 | P28_STONE, P28_ROOF, PAL_ALUMINIUM | 1 glass front |
| front_glass | `kit_lesenes` field, `kit_panes` | 12 x 6 panes, 1.25 m wide | v 0, 7.15 to 25.95 | P28_STEEL, P28_GLASS | 1 glass front |
| gate | ceiling quad and back wall | 8.35 x 12.5 m, 6.8 high | u 0..8.35 | P28_STONE darkened | 2 open gate |
| pier | square prism | 0.8 m, 6.8 high | u 6.2, v -1.6 | P28_STONE | 2 open gate |
| fin | prism with top | 0.65 x 13.25 m, to 26.8 | u -0.65..0, v -12.5..0.75 | P28_STONE | 3 fin wall |
| lobby | prism, two cheeks | 8.4 x 12.2 m, 6.8 high | u 8.35..16.74, v -12.5..0 | P28_STONE | 4 glazed lobby |
| lobby_glass | `kit_lesenes` field, `kit_panes`, `kit_casement` door | 6 columns, 2 rows | v -0.3, u 8.7..16.04 | P28_STEEL, P28_LOBBY | 4 glazed lobby |
