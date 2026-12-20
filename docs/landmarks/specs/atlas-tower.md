# Atlas Tower (Al. Jerozolimskie 123A): spec

**Identity pin (F, 2026-12-18 rule).** Atlas Tower (also Reform Plaza / Millennium Plaza), Al. Jerozolimskie 123A, Wola/Ochota edge at Plac Zawiszy, 1996-99, about 116 m. Game footprint x `-2257..-2199`, z `990..1052` (landmark outline "Atlas Tower" in `game/map/centrum.json`; tower shaft x `-2252..-2210`, z `993..1046`, club drum centre about `(-2231, 1016)`). It stands on the **south side** of Al. Jerozolimskie (game z grows southwards, so the avenue is the north edge, z about 960 to 985) and the shaft's rounded end faces north-north-west towards the avenue. House number and name: `refs/atlas_tower/streetview/rOnV46xQ7tE7wH9aH7GaPw_h154.jpg` (podium entrance with the ATLAS TOWER lettering on the avenue front). Site key `atlas_tower` in `game/scripts/landmarks.gd` (TOWERS), built by `_build_atlas_tower` in `game/scripts/landmarks/skyline.gd`. The rooftop club `level26_club` (`docs/landmarks/specs/level26.md`) stays a separate site on its crown drum and must keep working. Gathered 2026-12-20: Street View of the north and south faces, Mapillary of the west, east and north approaches, Commons photos, GUGiK orthophoto. F's words (2026-12-20): "the windows look strange and the facades need to be redone."

## 1. Identity

What a passer-by names it by (photos: `refs/atlas_tower/photos/commons_2019.jpg`, `commons_2026.jpg`, `commons_2008.jpg`):

1. **A white tile-clad frame**: the whole shaft is carried by white ceramic-tiled piers and blank white wall panels (fine square tile grid), full height; the glass sits in recesses between them. It is the "white frame" read from a long way off.
2. **The round end**: the north-north-west end of the shaft is a tall cylinder of dark, mirror-blue glass in one continuous curtain wall with no white piers across it, only the thin vertical mullions.
3. **Three white banded rings under the roof edge**: the top four storeys of the cylinder are three white ring spandrels with dark glass strips between them, stepping out a little as an overhang, with the terrace railing on top (`commons_2019.jpg`, `commons_2026.jpg`).
4. **The big blue slab face**: on the east side one wide panel of dark blue glass, a fine grid of mullions every storey and about every 1.5 m, between two wide white piers (`commons_2019.jpg`); on the west/south side the glass is cut to three slim tall dark slots between white piers (`commons_2026.jpg`).
5. **The white podium** (16.5 m, 17.5 m in OSM) on the avenue: white square-tiled blank walls, a curved, blue-glass entrance bay and a glazed ground floor (`rOnV46xQ7tE7wH9aH7GaPw_h154.jpg`, `map_1965862790965847.jpg`).
6. **The crown**: a white round club drum with a flat white roof and the terrace with a glass railing round it, plant boxes and chillers on the east half, one thin mast (`ortho.jpg`, `commons_2019.jpg`).

## 2. Massing

World plan (x east, z south). Parts are mapped in OSM as: podium outline (landmark polygon, 66 vertices, 17.5 m), tower shaft polygon (61 vertices, mh 16.5, h 112, colour `#273a5f`), the east block (32 vertices, mh 16.5, h 116), the crown drum (30 vertices, mh 112, h 116, about 24 m across, centre `(-2231, 1016)`), and a dozen small white 112/116 m piers (3 to 12 vertices).

3D check: refs/atlas_tower/ortho.jpg 2026-12-20, no 3D view: Google answered 404 for every fine tile round the tower on 2026-12-20 (1005 failed tile requests in one run, the render shows a blurred ground and a floating wedge), so the shape was read from the GUGiK orthophoto, the 2026 aerial `commons_2026.jpg` and the street photos. Retry `tools/tiles3d/render.mjs --building="Atlas Tower" --slug=atlas_tower` later and re-check.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Podium (landmark outline), x -2257..-2199, z 990..1052 | 66-vertex outline, h 17.5 | ortho: a 5-6 storey block along the avenue with a curved NE corner and a stepped south end; white tile walls, glazed ground floor | match |
| Tower shaft, x -2252..-2210, z 993..1046 | 61-vertex polygon, 16.5 to 112 m | ortho and `commons_2026.jpg`: a round NNW end (radius about 14 m, centre about (-2236, 1008)) running into a long slab to z 1046, east side stepped in saw-tooth fingers of glass between white piers | match |
| East block, x -2227..-2205, z 1005..1034 | 32 vertices, 16.5 to 116 m | ortho: the glass fingers of the east face, 116 m tops | match |
| Crown drum, x -2242..-2219, z 1005..1028 | 30 vertices, 112 to 116 m | ortho: white round roof disc of the club, about 24 m across, terrace arc to its north | match |
| Small white piers | a dozen 3 to 12-vertex parts, 112/116 m | white wall piers and plant boxes on the roof edge | match |
| Neighbours: grey office slab west of the podium (Jerozolimskie 125), 5-storey house south of the yard | separate OSM buildings | not part of the tower | not ours: neighbours dressed by map_builder, stay as they are |

## 3. Facade, base to top

Heights over the ground at the entrance. Read from the photos listed in the sides table, not from memory.

- **Podium** (0 to 16.5 m): white square-tile walls (`#e6e8e4`) with a recessed glazed ground floor (storefront glass `#2a4a66`) and a first-floor band of dark strip glass; the avenue entrance is a curved bay of bright blue reflective glass (`#2f5fa0`) from the ground to the podium's roof with a flat white canopy over the doors (`rOnV46xQ7tE7wH9aH7GaPw_h154.jpg`, `map_1965862790965847.jpg`).
- **Shaft, east face** (16.5 to 112 m): white piers 2 to 3 m wide, tile grid fine enough to read as a flat white; between them a wide dark blue curtain wall (`#1f3d6e` to `#27498a`, reflective), every storey a horizontal spandrel line about 3.6 m and vertical mullions about every 1.5 m (`commons_2019.jpg`). Some panes stand open or lit, so the glass reads as a patchwork, not a plain colour.
- **Shaft, west and south faces**: white blank tile walls with three slim dark glass slots, each about 1.6 m wide and running the full height from the podium roof to the crown (`commons_2026.jpg`), so the face is mostly white.
- **Round end** (16.5 to 100 m): one cylinder of dark, mirror-blue glass in vertical strips about 1.2 m wide, no spandrels, a faint horizontal floor line every 3.6 m (`commons_2019.jpg`, `commons_2026.jpg`).
- **Top four storeys** (100 to 112 m): three white ring spandrels each about 1.4 m tall with dark glass strips about 2.2 m tall between them, each ring 0.3 m proud of the one below; the glass railing and plant on the roof (`commons_2019.jpg`).
- **Name**: ATLAS TOWER in dark steel capitals on the north-west white pier at about 78 to 90 m (`commons_2019.jpg`, `commons_2026.jpg`); no tenant logos.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Al. Jerozolimskie, the avenue and tram line | 0 | refs/atlas_tower/streetview/rOnV46xQ7tE7wH9aH7GaPw_h154.jpg, refs/atlas_tower/streetview/rOnV46xQ7tE7wH9aH7GaPw_h114.jpg, refs/atlas_tower/street/map_1965862790965847.jpg | yes | white-tile podium front, curved bright blue glass entrance bay with canopy, glazed ground floor, a blank white tile wing on the left, the dark cylinder rising behind it with white ring bands |
| north-east | Plac Zawiszy junction, the long approach | 315 | refs/atlas_tower/streetview/vFrNdP7gzQ-nF9I_U4uAlA_h118.jpg, refs/atlas_tower/streetview/hfS2tyzTLXfIHKMAyuXebw_h305.jpg, refs/atlas_tower/photos/commons_2019.jpg | yes | the cylinder in dark blue strips on the left, the white pier with the name, the wide blue grid panel to the right, white piers |
| east | the yard and Al. Jerozolimskie junction | 270 | refs/atlas_tower/street/map_1070573091612028.jpg, refs/atlas_tower/photos/commons_2026.jpg | no | stepped east fingers of glass between white piers, white tile ends (view across the yard) |
| south | the rear yard and car park of ul. Chmielna side | 180 | refs/atlas_tower/streetview/6D1GckoA0rGq1hoDsGs-lw_h339.jpg, refs/atlas_tower/streetview/6D1GckoA0rGq1hoDsGs-lw_h019.jpg | yes | the tower behind a five-storey house, white faces with slim dark glass slots, white pier, blue strips on the upper part |
| west | the car park and the houses behind the podium | 90 | refs/atlas_tower/streetview/hfS2tyzTLXfIHKMAyuXebw_h305.jpg, refs/atlas_tower/streetview/q1kg57jgtx6Mi5q3eoqT9w_h002.jpg | no | the west face seen over a low house: white slab and three slim dark slots, blue glass cylinder on the right |

## 4. Roof

From the orthophoto (`ortho.jpg`) and the aerials: the shaft's roof at 112 m is flat dark gravel with a white parapet; the white club disc (the crown drum, 116 m) is a flat white roof with seams; east of it a plant platform with rows of round chiller fans and a service box; the cylinder end is a stepped terrace with a glass railing, dark deck and planters (`level26.md` keeps the terrace). One thin white mast (about 8 m) on the plant. The drum, terrace, railing and mast belong to the `level26_club` site; this model's roof stops at 112 m and the drum is built as the club expects it (the mapped drum part, glazing built by the club).

## 5. Colour and material

All geometry merges into the shared building mesh (no new material, light or draw call). Facade kit styles by name, new styles added to `facade_kit.gd`.

| Part | Colour | Material code |
| --- | --- | --- |
| White tile piers and walls | `#e7e9e5`, grout shade `#cfd3ce` | `M_SKIN` (new tile style) |
| East curtain wall | `#243f6e` base, mullions `#aeb7c4` | `M_SKIN` (new grid style) |
| Cylinder glass | `#1d3558` mirror | `M_SKIN + S_MIRROR` |
| Slim slots | `#16253c` | `M_SKIN` |
| Podium glass | `#2a4a66`, entrance bay `#2f5fa0` | `M_PAVILION + 0.5` |
| Roof gravel, parapet | `#5a5d5f`, `#d8dad7` | `M_STONE` |

## 6. Ground

The podium and shaft stand on the map's ground. The avenue-side pavement and bollards are the map's; the podium's footing line follows the mapped outline; no new ground work.

## 7. Night and hours

Night check: no night photo (none found: Commons, Mapillary and the tower's own pages hold daylight only; searched 2026-12-20), family default.

Family: office tower
Profile: skin (dark glass shaft with the shader's office lights)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | podium's glazed ground floor and the curved entrance bay | cool white (`#cfe4ff`) | dusk to dawn | `M_PAVILION + 0.5` |
| edges | the skin shader's lit office window cells on the shaft | warm white (`#ffe9b8`) | dusk to midnight | `M_SKIN` windows |

By day and in rain: the dark glass mirrors the sky in strips (bright blue to near black) and the white tile piers catch the sun; wet pavement on the avenue reflects the lit podium front.

## 8. Detail level and budget

L2, triangle budget 3000 (kit skin parts; the shader carries the windows; `BUDGET` entry in `game/tools/check_mesh_quality.gd`, set from the measured count, never raised to pass), +0 draw calls, no new material.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | extruded outline with glazed ground floor | outline 58 x 62 m, 16.5 m | mapped outline | `M_SKIN` tile, `M_PAVILION + 0.5` | white-tile podium (Identity 5) |
| entrance | curved glass bay with flat canopy | 12 x 4 m, 16.5 m | avenue front, NE corner | `M_PAVILION + 0.5`, `M_STONE` | blue curved entrance (Identity 5) |
| shaft | lofted shaft body 16.5 to 112 m | 42 x 53 m | mapped shaft polygon | `M_SKIN` tile / grid | white frame + glass (Identity 1, 4) |
| cylinder | round NNW end, one glass skin | r about 14 m, 16.5 to 100 m | about (-2236, 1008) | `M_SKIN + S_MIRROR` | the round end (Identity 2) |
| rings | three white ring spandrels with glass strips | 100 to 112 m | on the cylinder | `M_SKIN`, `M_STONE` | banded rings (Identity 3) |
| piers | white tile piers, 2 to 3 m wide, full height | per face | between glass bays | `M_SKIN` tile | white frame (Identity 1) |
| name | dark steel letters ATLAS TOWER | 2 lines, 2.4 m cap height | NW pier at 78 to 90 m | landmark neon (unlit) | the name (Identity 1) |
| roof | gravel roof with parapet, plant boxes | 112 m | shaft polygon | `M_STONE` | roof (Identity 6) |
