# Pawilon 512 (Centrum Nauki Kopernik, Bulwary Wiślane) — site key `pawilon_512`

> **Photo vs brief (2026-12-18).** The brief called it a "long low green-roof arcade". The photos show **no arcade and no
> colonnade**: it is an 83.4 m windowless-looking wall of banded rammed earth (ochre and red-brown courses) with ten tall
> glass door slots and one central roller shutter bay, a grassed roof at park level edged on the inland walkway by a
> concrete skylight parapet (no river-edge glass balustrade), and a flush smooth grey concrete NW end wall beside a wide
> timber flight climbing SW to the park. The brief's red food truck and
> small yellow-roofed kiosk are in **no** photo or 3D Tiles view of the plaza (4 Mapillary dates 2021-2026, Panoramax
> 2024, 3D Tiles): the red truck that the game already draws (`bulwar_food.gd`, "ZAPIEKANKI Z BULWARU") stays, and no
> kiosk is invented. The "quay steps" are `schodki_wisla`'s (already built, spec `schodki_wisla.md`); this site does not
> redo them. Sources: refs/pawilon_512/ (3dtiles = 8 orbits and top, `--area=70` at 490,-830; plaza_3dtiles = the same
> at 488,-795, `--area=28`; streetview = three park-walkway Google panoramas; photos = 33 Mapillary and Panoramax frames, CC BY-SA, reference only).

## 1. Identity

The long low rammed-earth wall that the Vistula boulevard runs beside, between Kopernik's red-brown science centre and
the Most Świętokrzyski ramps. A passer-by names it by:

1. **The banded earth wall**: dark red-brown courses on top, middle and at the foot, two ochre rammed-earth courses between, all
   horizontal, 4.45 m high above the promenade, 83.4 m long, almost no openings.
2. **Tall dark glass door slots** (10 glazed slots plus 1 central grey roller shutter bay) set into the wall in paired and
   single intervals, each with stainless patch clips and a horizontal pull bar.
3. **A flush smooth grey concrete NW end wall** carrying dark `512 ←`, with the steel sign "PAWILON 512", a backlit notice
   case and entrance door around the NE corner, and a **wide timber-tread flight (14 treads, mid-landing, yellow nosings,
   three steel handrails, grey concrete cheek wall)** climbing SW beside it to the park level.
4. **A grassed roof** flush with the park, edged with a concrete coping kerb on the river side, a **concrete walkway parapet
   with sloped stainless flashing, narrow glass strip and step lights** on the inland side, and two concrete-and-timber vent benches.
5. **Smooth grey concrete trench walls** lining the inland walkway and the descending SE ramp trench to the bridge underpass.

## 2. Massing

3D check: refs/pawilon_512/3dtiles/pawilon_512_top.png 2026-12-18

Map: one OSM building "Pawilon 512", 7 corners, 501 m2, tagged h 14 m (a tag, not a measurement). Corners (game metres,
+x east, +z south): (473,-783) (414,-842) (418,-846) (420,-844) (431,-833) (477,-787) (475,-785). Long axis runs
north-west to south-east at 45 degrees. All four river-side vertices (418,-846), (420,-844), (431,-833) and (477,-787)
lie on the straight line x - z = 1264 (83.4 m total); the inland edge (414,-842)-(473,-783) lies on x - z = 1256 (83.4 m,
5.66 m behind it). GPS-located rooftop Street View panoramas and 3D Tiles confirm the grassed roof and banded wall span the
full 83.4 m outline, and the 7 m wide timber flight climbs SW immediately NW of the (414,-842)-(418,-846) end wall.
Heights, from the terrain grid (promenade -16.5 m, park -11.9 to -12.4 m) and the photos (door slots read as 3.25 m):
**wall 4.45 m above the promenade, roof deck and NW concrete end flush at the park's level (about -12.0 m)**.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Pawilon 512 at 444, -817 | h 14.0 m (OSM tag only), 7 corners, 83.4 x 5.7 m, 501 m2 | one low long volume, 83.4 m along the promenade, flat grassed roof level with the park, roof ~4.45 m over the promenade, darker banded north-east face | fixed: height 4.45 m, banded earth wall across the full 83.4 m, grassed deck with concrete kerb, inland skylight parapet and two vent benches; the 14 m tag is not used |
| NW end wall and timber flight at (416, -844) | flush NW end of the 83.4 m outline, flight immediately NW of it | smooth grey concrete end wall flush with roof height (`512 ←`), wide dark-timber flight with mid-landing climbing SW beside it | fixed: flush grey concrete end wall (~4.45 m) with banded river corner, `512 ←`, NE backlit notice case and `PAWILON 512` sign, 7 m wide timber flight with cheek wall and three steel rails |
| part at 410, -835 | h 3.6 m (OSM tag only), 3 x 2 m, 6 m2 | the NW glass-roofed tunnel stair head and lift hatch at the park's edge, outside the wall | not ours: left to the bake (the park's tunnel stair head) |
| part at 461, -780 | h 3.6 m (OSM tag only), 3 x 2 m, 6 m2 | the SE glass-roofed stair head at the ramp trench by the bridge foot | not ours: left to the bake |
| ramp trench and concrete retaining walls south-west of the roof | not mapped as buildings | a ~3.8 m wide walkway along the park side and a twin-walled concrete ramp trench descending SE to the bridge underpass, 1 to 2 m high | differs: the bake shows a tan strip and a rust-edged wall; the walls are drawn as thin smooth grey concrete in this site (`pav_trench_walls`), the walkway keeps the bake's paving |
| Kopernik building, glass canopy | LoD2 | red-brown copper-clad block and a glass canopy north-west of the flight | not ours: a neighbour (`kopernik` site) |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-east (river front) | the promenade, the river | 135 | refs/pawilon_512/photos/pan_f7e6c29e-b561-40f4-b62d-f0c682f6f6bc.jpg, refs/pawilon_512/photos/pan_9a1b8419-b4b8-430a-acba-fc9da62800bc.jpg, refs/pawilon_512/photos/map_894477759778595.jpg, refs/pawilon_512/photos/map_1135069448460440.jpg | yes | 83.4 m earth wall: dark red-brown foot band 0.40 m, lower ochre course 1.05 m, thin dark band 0.35 m, upper ochre course 1.05 m, broad dark red-brown top band 1.40 m (two subtle horizontal courses), concrete cap 0.20 m; 10 dark glass door slots (3.25 m tall, paired at SE and NW ends, single slots between, NW entrance door) with stainless clips and pull bars, plus 1 central grey slatted roller shutter bay; backlit notice case and steel `PAWILON 512` sign at the NW end |
| north-west end | the plaza by Kopernik | 225 | refs/pawilon_512/photos/pan_8409e139-5032-436f-b2f2-d419fea6b98e.jpg | yes | flush ~4.45 m end face: 0.9 m banded rammed-earth wrap at the river corner, then smooth grey concrete wall carrying dark `512 ←`; immediately NW of it, a 7 m wide dark-timber flight (14 treads split by a mid-landing, yellow nosings, 3 steel handrails, sloped grey concrete NW cheek wall) climbing SW to the park, plus a slim black info monolith |
| south-east end | the ramp trench, the bridge foot | 45 | refs/pawilon_512/photos/map_780977485904507.jpg, refs/pawilon_512/photos/map_388394032589994.jpg, refs/pawilon_512/photos/map_887449400385615.jpg | no | the banded earth courses and concrete cap wrap across the 5.7 m SE end face, with a dark grey slatted metal service door on the inland half and two small dark plaques near the river corner, meeting the grey concrete retaining walls of the SE stair and ramp trench |
| south-west (roof side) | the park's walkway and trench | 315 | refs/pawilon_512/streetview/aJAb8FJrLY9Ixf9Bj449dQ_h138.jpg, refs/pawilon_512/streetview/aJAb8FJrLY9Ixf9Bj449dQ_h318.jpg, refs/pawilon_512/streetview/FVz3Zc9mti5bx8HfZHd82Q_h048.jpg | no | grass roof flush with the top of a ~1 m smooth grey concrete walkway parapet topped with sloped brushed-steel flashing and a narrow tilted glass strip, recessed step lights along its SW face, two concrete-and-timber roof vent benches, and a matching low concrete retaining wall across the walkway running into the SE trench walls (note: `M4D3LOijNm8fHA9AtkoNtA_h138.jpg` is inside the Wisłostrada car tunnel) |

- **Base (0 to 0.40 m)**: dark red-brown band `PAV_DARK` following the promenade terrain per 4 m chunk; granite sett strip and cobble edge are drawn by the map ground code.
- **Middle (0.40 to 2.85 m)**: lower ochre course `PAV_OCHRE` (1.05 m), thin dark course `PAV_DARK` (0.35 m), upper ochre course `PAV_OCHRE_HI` (1.05 m); 10 tall glass door slots (`kit_panes` M_PANE and `kit_lobby` M_PAVILION, 1.1 to 1.8 m wide, 3.25 m tall, with steel clips and pull bars) at 3.2, 6.9, 13.0, 21.0, 31.2, 45.4, 56.9, 67.6, 71.4 and 81.2 m from the SE end, plus the grey horizontal-slatted roller shutter bay at 33.4 m (`map_894477759778595.jpg`).
- **Top (2.85 to 4.45 m)**: broad dark red-brown band 1.40 m in two subtle horizontal courses under a 0.20 m concrete coping cap 0.07 m proud of the wall.
- The event lighting truss on the parapet and white Converse ribbon lattice in two 2024 Panoramax photos (temporary sponsor installation) are **not** modelled.

## 4. Roof

Read from refs/pawilon_512/3dtiles/pawilon_512_top.png, pawilon_512_h045.png and streetview `aJAb8FJrLY9Ixf9Bj449dQ_h048/h138/h318`:
a flat grass deck 5.7 m wide along the full 83.4 m, `PAV_GRASS` (#5d7d3f, the park lawn colour), edged on the river side by
a flush concrete coping kerb (no glass balustrade on the river edge) and on the inland/SW walkway side by a ~1 m smooth grey
concrete retaining parapet topped with a sloped brushed-steel flashing and narrow tilted glass strip (with recessed step
lights facing the walkway). Two concrete-base, timber-topped ventilation/bench units (~2.5 x 1.0 x 0.9 m) stand on the grass
deck near u = 24 m and u = 55 m. No spire.

## 5. Colour and material

Three colours apart: **wall** ochre rammed earth `PAV_OCHRE` #b8965f / `PAV_OCHRE_HI` #c09f6b (lightness ~62 %), **accent**
red-brown bands `PAV_DARK` #744d3d / `PAV_DARK_HI` #6a4536 (~36 %), **window frames** steel and dark glass `PAV_GLASS`
#2c3a3a / `PAV_GLASS_WARM` #363a35 with `PAL_IRON` frames and `PAL_ALUMINIUM` clips/bars. NW end wall, parapet, coping and
trench walls smooth grey concrete `PAV_CONCRETE` #a9a8a3; timber treads `PAV_TREAD` #5a3d2c with yellow nosing `PAV_NOSING`
#e0b830; central roller shutter `PAV_SHUTTER` #7c7e82.
Material modes: M_STONE for walls, roof, stair and concrete, M_PANE / M_PAVILION for glass door slots, M_LAMP / M_NIGHT_LAMP
for lit sign letters, backlit notice case, step lights and night roof edge cove line.

## 6. Ground

The promenade at the foot (-16.5 m) is the bake's burgundy cycle asphalt with a granite sett strip along the wall: the
`ground` code of the map already draws it; this site only keeps its walls and flight out of the road (`_collide` on the wall
and stair footprints). Stand a lamp pole every 18 m along the promenade side (existing `lamps` bake, not touched). The
existing red food truck stays.

## 7. Night and hours

Night check: refs/pawilon_512/night/pawilon_512_night_1.jpg 2026-08-26
Family: screens and shop glass
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | active glass door slots on the river face (3 active entrance/SE doors via `kit_lobby`, 7 slots under `public_dark` `kit_panes`) | warm white #f2dcb0 | all night | `kit_lobby` glass (M_PAVILION) + `kit_panes` (M_PANE) |
| letters | `PAWILON 512` steel sign and backlit NW notice case on the NE face (plus `512 ←` on the NW concrete wall) | warm white #fff6e4 / cool white #dce8ff | all night | `kit_letters` (M_LAMP) + backlit notice quad (M_LAMP) |
| edges | faint cove line under the river-side concrete cap and recessed step lights on the SW parapet / SE trench wall | cool white #cfe4ff / warm #f2dcb0 | all night | `kit_edge_line` (M_NIGHT_LAMP) + step-light lenses (M_LAMP) |

Ladder: backlit notice case and sign letters brightest, then active warm door slots and step lights, then faint roof edge line,
then the promenade lamps; the earth wall itself stays dark.
By day and in rain: the ochre courses read lighter in the low sun, the sloped stainless coping and dark glass door slots
catch the sky, the wet cobble strip and burgundy asphalt shine; no floodlight on the wall.

## 8. Detail level and budget

L2, triangle budget 2600 (wall bands 83.4 m x 6 courses + SE wrap, 10 glass slots with clips and pull bars + 1 roller shutter
bay, flush NW concrete end with `512 ←`, backlit notice case and `PAWILON 512` sign, 14-tread timber flight with cheek wall
and 3 rails, grassed roof deck with SW skylight parapet and 2 vent benches, walkway and SE concrete trench walls). Shots:
`tools/turntable.sh pawilon_512`, `tools/closeups.sh pawilon_512`, `python3 -I tools/refs_compare.py pawilon_512 --sides`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| `pav_wall` | six stacked courses per 4 m chunk + concrete cap + SE return with service door | 83.4 x 5.7 x 4.45 m | full OSM outline (418,-846) to (477,-787) | `PAV_DARK` / `PAV_OCHRE` / `PAV_CONCRETE`, M_STONE | the banded rammed-earth wall |
| `pav_slots` | 10 glazed slots (`kit_panes` / `kit_lobby`) with frames, sills, pull bars and clips + 1 roller shutter | 1.1–1.8 x 3.25 m | at 3.2, 6.9, 13.0, 21.0, 31.2, 33.4 (shutter), 45.4, 56.9, 67.6, 71.4, 81.2 m from SE end | `PAV_GLASS`, `PAV_GLASS_WARM`, `PAV_SHUTTER`, `PAL_IRON`, `PAL_ALUMINIUM` | the glass door slots and roller shutter |
| `pav_roof` | grass deck, SW skylight concrete parapet with step lights, 2 vent benches, night cove line | 83.4 x 5.7 m, y at park level | inside the outline | `PAV_GRASS`, `PAV_CONCRETE`, `PAL_TIMBER`, `PAV_COVE` | the grassed roof and skylight parapet |
| `pav_end` | flush concrete NW end wall with banded river corner, `512 ←`, NE backlit notice case and `PAWILON 512` sign | 5.7 x 0.25 x 4.45 m | NW end (414,-842)–(418,-846) | `PAV_CONCRETE`, `PAL_IRON`, `PAV_SIGN_LIT`, `PAV_CASE_LIT` | the grey end wall, 512 and signage |
| `pav_flight` | 14 timber treads + mid-landing, yellow nosings, sloped concrete cheek wall, 3 steel rails, info monolith | 7.0 m wide x 7.8 m run, 4.45 m rise | immediately NW of the NW end wall, climbing SW | `PAV_TREAD`, `PAV_NOSING`, `PAV_CONCRETE`, `PAL_ALUMINIUM` | the wide timber flight |
| `pav_trench_walls` | smooth grey concrete retaining walls + trench sconces | 1.0 to 1.85 m high, ~44 m walkway + ~29 m twin SE trench | SW of the roof along the walkway and SE to the bridge foot | `PAV_CONCRETE`, `PAV_STEP_LIT` | the grey walkway and ramp trench walls |
