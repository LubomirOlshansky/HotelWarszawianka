# Pałac Jabłonowskich (Senatorska 14, Plac Teatralny)

Site key `jablonowskich` in `game/scripts/landmarks/old_town.gd` (`_find_jablonowskich`,
`_build_jablonowskich`). Modelling queue v2 row 14 (F, 2026-11-27: buildings with no model
first), Gemini lane. Today it is the map's plain 14 m prism facing Teatr Wielki across
Plac Teatralny.

Sources: Google Street View, 2026-11-28 (`refs/jablonowskich/streetview/`: the three `nr1...`
frames from Senatorska show the palace front with its tower; the `dm6...` frames look the other way
at Teatr Wielki; the `vnf...` frames show the modern building behind it; the `nov...` frames the
plain rear wing on Wierzbowa); reference only, gitignored, never copied. No 3D Tiles orbit (the
day's cap was spent). OpenStreetMap: landmark "Pałac Jabłonowskich" (building 12751, 14.0 m,
39 nodes, about 80 x 83 m); find it by name.

## Identity

The rebuilt palace (once the city hall, now a bank) on Plac Teatralny, by Teatr Wielki. What makes
it read as itself from the iso camera:
1. A long white neo-baroque front #ecebe6 on Senatorska, three storeys over a rusticated ground
   floor #dcdad3, tall windows with ornate surrounds and small iron balconies on the first floor.
2. Two corner pavilions that stand forward and up, each under a steep tall mansard #6f7f7a
   (grey-green copper) with a round-top dormer / oeil-de-boeuf in the middle.
3. A central risalit with columns or pilasters, a balcony over the main arched door, a curved or
   triangular pediment with a small dormer, and a lower grey-green mansard over the wings between
   pavilions with rows of dormers.
4. The clock tower: a slender square white tower about 40 m tall rising behind the front at its end
   toward Teatr Wielki, with clock faces, a balustraded top, and a grey-green cupola with a lantern
   and spire.
5. The plain rear wings round a courtyard behind (pale yellow #e6d9b0 render, two to three
   storeys), seen only from Wierzbowa and the air.

## Massing

The landmark outline; ground = `_ground_under`. Find the front (the concave run along Senatorska on the
outline's south-east side, facing Plac Teatralny and Teatr Wielki; its middle straight edge runs
about (-994, -1167) to (-970, -1182)) and the rear wings from the outline itself; simplify only
short wiggles. (As built, 2026-11-28: the first draft of this spec said north-east; the outline
shows south-east, and the model follows the outline.)
- Front block: ground floor 0-5.0 m (rusticated), two upper storeys to 14.0 m, cornice.
- Corner pavilions (about 14 m wide each at both ends of the front): to 15.5 m, then a steep mansard
  9.5 m tall (curb at 22.7 m, top 25.0 m; LoD2 2026-11-29).
- Middle wings between pavilions: mansard 11.5 m with dormers (curb 21 m at 2.6 m in, top 25.5 m;
  LoD2 ridge 25.5-26 m). The diagonal rear shoulders: 3.4 m skirts.
- Central risalit: 1.0 m forward, pediment 3.0 m over the cornice.
- Clock tower: square about 7 x 7 m, from the roof to 34 m (body), balustrade, then cupola and lantern
  to about 42 m with a 3 m spire. It stands on the street line in the gap between the
  west pavilion and the office house, its middle at about (-1012, -1146) (top view 2026-12-26; until then it stood
  11 m too far east, on the pavilion).
- Courtyard block behind the front (refit 2026-11-29): five storeys of white-grey render (#e2e0d9)
  to 15.0 m, a grey-green sheet roof (#6d7975) sloping 2.4 m in up to 18.0 m on the outer faces,
  round an open light well whose floor is a low roof at 3.0 m (#4b4f4e) with a narrow
  glass roof through it, the hall's white gable with a half-round window behind, and plant (3D view, 2026-12-26). The
  front wing's mansard closes the well on the Senatorska side. The 2026-11-28 build had flat 21 m
  grey-beige blocks under a pitched glass atrium: that glass vault belongs to the neighbouring
  office block west of the tower (part at -1041, -1160), not to this palace.

3D check: refs/jablonowskich/3dtiles/jablonowskich_top.png 2026-11-29 (also the orbits h000-h315 and the faces; heights from tools/massing_parts.py --heights, the GUGiK LoD2 roofs, read against the street at 10 m: the part's lowest LoD2 point is 6.3 m, so the tool's bands sit about 4 m high here).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| palace front, risalit and middle wings (part at -991, -1183) | h 14.0 m (LoD2), 39 corners, 69 x 69 m; LoD2 roofs over the front 18-19 m at the eaves line, ridge 25.5-26 m above the street | the white neo-baroque front with tall dark grey mansards (h000, h090) | fixed: cornice 14.0 m, mansard raised from 18.5 m to 25.5 m |
| corner pavilions (same part) | LoD2 tops 24-26 m above the street at both ends | steep dark mansards with round-top dormer gables (h000) | fixed: mansard top raised from 21.5 m to 25.0 m |
| clock tower (same part) | LoD2 shaft about 35 m, cupola to 43-44 m | the white tower at the west end (h000, h180) | match: 34 m body, cupola and lantern, spire to 47 m |
| courtyard block round the light well (same part) | LoD2 ring flat at 18 m, eaves 15 m, well floor 3 m (about 14 x 18 m) | a white five-storey block under a low grey-green roof round an open well with plant (h090, h180, top) | fixed: was flat 21 m grey-beige blocks under a glass atrium; now 15 m walls, roof to 18 m, open well at 3 m |
| white office block with the glass vault, west of the tower (part at -1041, -1160) | h 14.0 m (LoD2), 57 corners, 53 x 67 m; LoD2 roofs 23, 26, 28 m | a white block with a tall dark mansard, round dormers and a glass barrel vault on its roof (h000, h090, h180) | not ours: a neighbour with no model yet, queued |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East pavilion and concave front | Senatorska, Plac Teatralny | 0 | refs/jablonowskich/street/map_1417836388887445.jpg, refs/jablonowskich/street/map_1348718519419901.jpg | yes | White front bending in to the portico, banded ground floor, tall middle storey with pediments, small top windows, balustrade under a dark mansard; round-headed gable over the portico. |
| Clock tower | Senatorska, west end | 0 | refs/jablonowskich/street/map_1348718519419901.jpg | yes | Square white shaft on the street line beside the pavilion, arched passage at its foot, a clock on each face near the top, open gallery, slim black onion cupola with lantern and spire. |
| Garden front | the lawn on Nowy Przejazd | 180 | none (no street-level photo faces it; read from the 3D view, 2026-12-26) | no | Nine bays between plain piers, the two upper storeys as one tall window each. |
| Side walls of the courtyard block | lanes to the offices and to Senatorska 12 | 270 | none (closed lanes, read from the 3D view, 2026-12-26) | no | Plain rows of five storeys. |

Kit parts only. kit_window_grid on the front (1.4 x 2.6 m windows, white frames, glass #4a5660, bays
about 3.6 m); first-floor windows with pediments and small balconies (kit_window Win.PEDIMENT /
kit balcony parts); kit_bands rustication on the ground floor; kit_ledge string courses;
kit_cornice_ring at 14.0 m; kit_pilaster or kit_column on the risalit; kit_door arched for the main
door (wood #6b4a32); kit_dormer on the mansards (round-top where the kit allows). Rear wings: kit_panes
with sill ledges.

## Roof

Tall mansards in dark grey #5f6468: the pavilions to 25.0 m, the middle wings to 25.5 m (LoD2,
2026-11-29), with dormers; tower cupola dark grey #5f6468 with a white lantern and a dark spire;
the courtyard block under a grey-green sheet roof #6d7975 from 15 m to 18 m round an open light
well, whose low roof at 3 m is dark felt #4b4f4e. A narrow glass roof 6.2 m wide runs through the well up to 13.4 m
to the hall's gable (19.4 m, half-round window), with plant beside it; the big vault is the neighbouring block's.

## Colour and material

Front #ecebe6, ground floor #dcdad3, trim white #f4f3ef, roofs #5f6468, courtyard block #e2e0d9 under #6d7975, glass
#4a5660, door #6b4a32, clock faces white with dark hands. All M_STONE; the clock faces may use
M_LAMP so they read at night. No new material, light or node: one site mesh. No bank name, logo,
sign or flag.

## Ground and night

Collision follows the outline.

## Night and hours

Night check: refs/jablonowskich/street/map_1417836388887445.jpg 2024-09-05, taken at dusk: a few warm office windows, no floodlights on the front. No later photo was found, so the clock faces' glow is ours.
Family: edge and crown
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| edges | the four clock faces | soft cream | dusk to dawn | `_pj_clock_face` with `M_LAMP` |
| lobby | the main door and its two lamps | warm | dusk to dawn | `_kbox` with `M_LAMP` |

By day and in rain: the white front stands out against the grey mansards.

## Detail level and budget

L3 (it frames Plac Teatralny opposite Teatr Wielki, with a tower seen from far). Budget 7,500
triangles; set `"jablonowskich": 7500` in both game/tools/check_mesh_quality.gd BUDGET and
game/tools/check_sites.gd BUDGET.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pj_front | three storeys, rusticated base, cornice | 0-14.0 m | Senatorska front | M_STONE #ecebe6 | 1 |
| pj_windows | window grid, pedimented first floor, balconies | 3.6 m bays | front faces | M_STONE / glass | 1 |
| pj_pavilions | forward corner blocks, steep mansards, oeil-de-boeuf | to 15.5 m + 6.0 m | both front ends | M_STONE #5f6468 | 2 |
| pj_risalit | pilasters, balcony, arched door, pediment | 0-17.0 m | front middle | M_STONE | 3 |
| pj_mansard | lower mansard with dormers | 4.5 m | middle wings | M_STONE #5f6468 | 3 |
| pj_tower | square tower, clocks, balustrade, cupola, lantern, spire | to about 45 m | front's west end | M_STONE / M_LAMP | 4 |
| pj_rear | white-grey five-storey courtyard block, grey-green roof round an open light well, plant boxes in the well | 0-15.0 m walls, roof to 18.0 m, well roof 3.0 m | rest of the outline | M_STONE #e2e0d9 / #6d7975 / #4b4f4e | 5 |
| collision | outline | full height | outline | (collider) | 5 |

## Window refit, 2026-11-28 (lean kit)

F asked (2026-11-28 16:45 CET) for the day's buildings to get the new windows. The two street-level
storeys of the rear blocks' long outer faces took `kit_casement` in dark steel with four glass tones
(Bars.NONE, no sill: the budget had 315 triangles left); the upper storeys keep panes; the palace
front keeps its dressed surrounds, pediments and risalit. The private `_pj_front_edge` and
`_pj_ccw` went to the kit's. 7,417 triangles of the unchanged 7,500. Owed: the rear mansard block
(see the volumes table), which will need its own budget line from a new spec.
