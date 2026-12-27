# Atlas Tower (Al. Jerozolimskie 123A): spec

**Identity pin (F, 2026-12-18 rule).** Atlas Tower (also Reform Plaza / Millennium Plaza), Al. Jerozolimskie 123A, Wola/Ochota edge at Plac Zawiszy, 1996-99, about 116 m. Game footprint x `-2257..-2199`, z `990..1052` (landmark outline "Atlas Tower" in `game/map/centrum.json`; tower shaft x `-2252..-2210`, z `993..1046`, east block x `-2227..-2205`, z `1005..1034`, club drum centre about `(-2230, 1016)`). It stands on the **south side** of Al. Jerozolimskie (game z grows southwards, so the avenue is the north edge, z about 960 to 985) and the shaft's rounded end faces north-north-west towards the avenue. House number and name: `refs/atlas_tower/streetview/rOnV46xQ7tE7wH9aH7GaPw_h154.jpg` (podium entrance with the ATLAS TOWER lettering on the avenue front). Site key `atlas_tower` in `game/scripts/landmarks.gd` (TOWERS), built by `_build_atlas_tower` in `game/scripts/landmarks/skyline.gd`. The rooftop club `level26_club` (`docs/landmarks/specs/level26.md`) stays a separate site on its crown drum and must keep working. Gathered 2026-12-20: Street View of the north, south, west and south-east faces, Mapillary of the north approach, Commons and fotopolska photos of all four elevations, GUGiK orthophoto. F's words (2026-12-20): "the windows look strange and the facades need to be redone."

## 1. Identity

What a passer-by names it by (photos: `refs/atlas_tower/photos/commons_2019.jpg`, `commons_2026.jpg`, `commons_2008.jpg`, `fotopolska_307737.jpg`, `fotopolska_331896.jpg`):

1. **A white tile-clad frame**: the whole shaft is carried by white ceramic-tiled piers and blank white wall panels (fine square tile grid), full height; the dark blue glass sits in 3D recesses between them. It is the "white frame" read from a long way off.
2. **The round end**: the north-north-west end of the shaft is a tall cylinder of dark, mirror-blue glass in one continuous curtain wall with no white piers across it, only thin vertical mullions (`commons_2019.jpg`, `commons_2026.jpg`).
3. **Three overhanging white rings under the roof edge**: the top ~10 m of the cylinder (102 to 112 m) are three white ring spandrels overhanging the glass cylinder below by ~0.45 m, with two dark mirror-glass strips between them and a dark shadow soffit under the lowest ring (`commons_2008.jpg`, `commons_2019.jpg`, `commons_2026.jpg`).
4. **Asymmetric east and west faces**: on the **west** face (seen from Plac Zawiszy, `commons_2019.jpg`, `commons_2008.jpg`, `fotopolska_307737.jpg`) a wide blank white pier (with dark steel `ATLAS TOWER` letters), a deep narrow vertical slot, then one wide dark-blue curtain wall (~19 m wide, fine ~1.5 m by ~3.6 m grid) between two white piers; on the **east** face (stepped 116 m wing, `commons_2026.jpg`, `fotopolska_331896.jpg`) a northern block with three slim full-height dark slots between thin white piers and a southern block with one wider vertical glass bay topped by `ATLAS TOWER` letters and a flared lower pier base; on the **south** face (`6D1GckoA0rGq1hoDsGs-lw_h339.jpg`) a symmetric central blue curtain wall flanked by two slim dark slots and angled white piers.
5. **The white podium** (16.5 m, 17.5 m at the entrance tower) on Al. Jerozolimskie: white square-tiled blank upper walls cantilevered over a recessed 2-storey glazed ground/first floor curving around the NE corner behind a white square corner column, split in the centre by a flat, slightly proud vertical mirror-blue glass entrance bay with a dark triangular peaked canopy and white `ATLAS TOWER` fascia over the doors (`rOnV46xQ7tE7wH9aH7GaPw_h154.jpg`, `_h114.jpg`, `map_1965862790965847.jpg`).
6. **The crown**: a white round club drum (112 to 116 m) with a flat white roof and the Level 26 terrace with glass railing round its NNW arc; rows of chillers and plant boxes on the 116 m east block and the south half of the 112 m roof (`ortho.jpg`, `commons_2026.jpg`).

## 2. Massing

World plan (x east, z south, rotated ~19 degrees counter-clockwise from North along Al. Jerozolimskie). Parts mapped in OSM (`game/map/centrum.json`): podium outline (landmark polygon, 66 vertices; building part 3451, 61 vertices, h 17.5 m), main tower shaft polygon (part 3469, 61 vertices, mh 16.5, h 112 m, colour `#273a5f`), the stepped 116 m east block (part 3459, 32 vertices, mh 16.5, h 116 m), the crown drum (part 3460, 30 vertices, mh 112, h 116 m, about 24 m across, centre `(-2230.2, 1016.5)`), and twelve thin white 112/116 m wall slivers marking the real white piers.

3D check: refs/atlas_tower/ortho.jpg 2026-12-20, no 3D view: Google answered 404 for every fine tile round the tower on 2026-12-20 (1005 failed tile requests in one run, the render shows a blurred ground and a floating wedge), so the shape was read from the GUGiK orthophoto, the aerials `commons_2026.jpg`, `fotopolska_331896.jpg`, `commons_2019.jpg`, `fotopolska_307737.jpg` and the street photos. Retried once on 2026-12-20 (audit condition): the same blurred ground and floating wedge, so the volumes table below stands on the orthophoto and photos. Retry `tools/tiles3d/render.mjs --building="Atlas Tower" --slug=atlas_tower` later and re-check.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Podium (landmark outline), x -2257..-2199, z 990..1052 | 61-vertex outline, h 17.5 m | ortho and Street View: ~16.5 m white square-tiled block along Al. Jerozolimskie with a recessed 2-storey glazed ground/first floor curving at the NE corner, a proud flat blue-glass entrance bay rising to 17.5 m, and stepped east/south wings | match |
| Tower shaft, x -2252..-2210, z 993..1046 | 61-vertex polygon, 16.5 to 112 m | ortho, `commons_2019.jpg`, `commons_2026.jpg`: round NNW cylinder (r ~14.5 m, centre ~(-2235.5, 1007.5)) running into a long slab to z 1046; west face has wide NW pier, narrow recessed notch and 26 m curtain-wall slab; south face is symmetrically stepped | match |
| East block, x -2227..-2205, z 1005..1034 | 32 vertices, 16.5 to 116 m | ortho, `commons_2026.jpg`, `fotopolska_331896.jpg`: stepped two-bay east wing rising 4 m higher than the 112 m shaft (level with the 116 m drum), holding the three-slot north face and wide-slot south face | match |
| Crown drum, x -2242..-2219, z 1005..1028 | 30 vertices, 112 to 116 m | ortho and `commons_2026.jpg`: round club drum ~24 m across with white flat roof; kept as plain mapped prism so `level26_club` overlays it cleanly | match |
| Small white piers | 12 thin white parts, 112/116 m | OSM markers of the real white ceramic-tiled piers and parapet edges; folded into the shaft and east block pier framing | fixed: built as 3D architectural piers on the shaft and east block rather than thin slivers |
| Neighbours: grey 6-storey office slab west of the podium (Jerozolimskie 125), 4-storey yellow-cream house south of the yard, 6-storey red-brown block east of the podium | separate OSM buildings | not part of the tower | not ours: neighbours dressed by map_builder, stay as they are |

## 3. Facade, base to top

Heights over the ground at the entrance. Read directly from the photos in the sides table below.

- **Podium, north avenue front** (0 to 16.5 m, entrance bay to 17.5 m; `rOnV46xQ7tE7wH9aH7GaPw_h154.jpg`, `_h114.jpg`, `_h194.jpg`, `map_1965862790965847.jpg`):
  - **Centre entrance bay** (~6.5 m wide, ~0.7 m proud of the podium face): flat vertical mirror-blue glass prism (`#265aa0`) from 5.3 to 17.5 m (rising ~1 m over the white tiled wings), with a dark steel triangular peaked gable canopy (5.3 to 7.6 m) over a white horizontal fascia (4.0 to 5.3 m) bearing `ATLAS TOWER` in dark steel capitals above recessed glazed entrance doors (0 to 4.0 m).
  - **East wing + curved NE corner** (~11 m front + curved corner): blank white square-tiled upper box (`#e7e9e5`, square tile joint lines via `kit_joints`, 7.0 to 16.5 m) cantilevered over a recessed 2-storey glazed shopfront (0 to 7.0 m, cool reflective storefront glass) that curves inward around the NE corner behind a freestanding white square corner column.
  - **West wing** (~10.5 m front to neighbour Jerozolimskie 125): blank white square-tiled upper box (7.0 to 16.5 m) over a flat 2-storey glazed storefront (0 to 7.0 m). No tenant billboards (Biedronka, Millennium, McFit, Well Fitness omitted).
- **Round NNW cylinder** (16.5 to 102.0 m; `commons_2019.jpg`, `commons_2008.jpg`, `commons_2026.jpg`): continuous dark mirror-blue curtain wall (`#1e3e6e`, `M_SKIN + S_MIRROR`) in vertical strips with no white piers across it, faint floor lines every ~3.8 m.
- **Top three white overhanging rings** (102.0 to 112.0 m; `commons_2008.jpg`, `commons_2019.jpg`, `commons_2026.jpg`): built with `kit_ring_spandrels` — three white ceramic-tiled ring spandrels (~1.8 m tall each, overhanging the cylinder below by 0.45 m with a dark shadow soffit under the lowest ring) separated by two dark mirror-blue glass strips (~2.3 m tall each), flush with the 112 m roof edge where Level 26's railing sits.
- **Shaft, west face** (16.5 to 112.0 m; `commons_2019.jpg`, `commons_2008.jpg`, `fotopolska_307737.jpg`, `vFrNdP7gzQ-nF9I_U4uAlA_h118.jpg`): from NNW to SSE, a wide blank white pier (11.5 m wide, carrying `ATLAS TOWER` in dark steel letters on 2 lines at ~82 to 91 m), a deep recessed vertical dark-glass slot (3.4 m wide, ~2.2 m deep), then a 26.2 m face (`kit_slotted_wall`) composed of two ~3.5 m white piers and a ~3.5 m white top header framing a wide ~19.2 m dark-blue curtain wall (`#1e3d70`, `M_GLASS` fine ~1.5 m by ~4.0 m grid).
- **Shaft, east face** (16.5 to 116.0 m; `commons_2026.jpg`, `fotopolska_331896.jpg`, `hfS2tyzTLXfIHKMAyuXebw_h305.jpg`): from NNW to SSE, a stepped-back 7.3 m blank white pier at 112 m beside the cylinder, then the 116 m east wing stepping out in two bays: the north bay (8.5 m wide, `kit_slotted_wall`) with three slim full-height dark-blue glass slots (~1.2 m wide each) between thin white piers under a ~6 m white header; a recessed white notch; the south bay (10.25 m wide, `kit_slotted_wall`) with one wider vertical dark-blue glass bay (~4.6 m wide) between two ~2.8 m white piers (the south pier flaring slightly wider at its lower base) under a ~7 m white header carrying `ATLAS TOWER` in dark steel capitals. No tenant logos (Groupon, Dell, Level 27 omitted).
- **Shaft, south face** (16.5 to 112.0 m; `6D1GckoA0rGq1hoDsGs-lw_h339.jpg`, `_h019.jpg`, `_h299.jpg`, `hfS2tyzTLXfIHKMAyuXebw_h305.jpg`, `fotopolska_307737.jpg`): symmetric composition from west to east — SW white pier (2.5 m), slim dark vertical glass slot (3.6 m), angled white pier (4.7 m), central medium-wide dark-blue curtain wall panel (9.3 m, `M_GLASS`), angled white pier (4.5 m), slim dark vertical glass slot (2.6 m), SE white pier (2.5 m), under a 3.5 m white top header.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Al. Jerozolimskie avenue and tram line | 180 | refs/atlas_tower/streetview/rOnV46xQ7tE7wH9aH7GaPw_h154.jpg, refs/atlas_tower/streetview/rOnV46xQ7tE7wH9aH7GaPw_h114.jpg, refs/atlas_tower/street/map_1965862790965847.jpg | yes | white square-tiled podium overhanging 2-storey glazed shopfronts curving at NE corner, proud flat blue-glass entrance bay with dark peaked canopy and ATLAS TOWER fascia, dark mirror cylinder rising behind with 3 overhanging white rings |
| north-west | Plac Zawiszy approach | 225 | refs/atlas_tower/photos/commons_2019.jpg, refs/atlas_tower/photos/commons_2008.jpg, refs/atlas_tower/streetview/vFrNdP7gzQ-nF9I_U4uAlA_h118.jpg | yes | round dark-blue cylinder with 3 white top rings on the left, wide NW white pier with ATLAS TOWER letters, deep narrow glass notch, wide west blue curtain-wall panel between white piers on the right |
| west | Al. Jerozolimskie 125 and Koszykowa side | 270 | refs/atlas_tower/photos/fotopolska_307737.jpg, refs/atlas_tower/photos/commons_2019.jpg | yes | wide dark-blue curtain wall (~19 m, fine mullion/spandrel grid) framed by white piers and white top header, deep vertical notch, wide NW white pier |
| east | Centrum approach and east yard | 90 | refs/atlas_tower/photos/commons_2026.jpg, refs/atlas_tower/photos/fotopolska_331896.jpg, refs/atlas_tower/streetview/hfS2tyzTLXfIHKMAyuXebw_h305.jpg | yes | stepped 116 m east wing: southern bay with wide glass slot and ATLAS TOWER header (flared lower pier), northern bay with three slim full-height dark slots, blank white pier beside the round cylinder and 3 top rings on the right |
| south | rear yard and car park off ul. Chmielna / Koszykowa | 0 | refs/atlas_tower/streetview/6D1GckoA0rGq1hoDsGs-lw_h339.jpg, refs/atlas_tower/streetview/6D1GckoA0rGq1hoDsGs-lw_h019.jpg, refs/atlas_tower/streetview/q1kg57jgtx6Mi5q3eoqT9w_h002.jpg | no | symmetric white-framed south face over the 4-storey yellow house: central blue curtain-wall panel flanked by angled white piers and two slim dark vertical slots |

## 4. Roof

From the orthophoto (`ortho.jpg`) and aerials (`commons_2026.jpg`, `fotopolska_331896.jpg`): the main shaft's roof at 112.0 m is flat dark gravel (`#5a5d5f`) with a low white parapet on its south half (the NNW round-end half is left completely clear and exact at `g + 112.0` for `level26_club`'s timber deck and glass railing); the crown drum (`b[3460]`, 112 to 116 m) is built as a plain prism from its mapped polygon with a flat pale-white roof (`#d8dad7`) so `level26_club` overlays its glass, red band, white fascia and red-and-white mast without interference; the 116.0 m east block roof holds a pale membrane deck, white parapet, service box and two rows of grey chiller units; two small round plant domes / service boxes sit on the south half of the 112 m roof behind the drum.

## 5. Colour and material

All geometry merges into the shared building mesh (no new material, light or draw call). Three clearly distinct daylight colours: crisp architectural ceramic white wall/piers (`#e7e9e5`), deep reflective blue curtain-wall glass (`#1e3d70` / `#265aa0`), and dark steel/shadow frame accent (`#28313d`).

| Part | Colour | Material code |
| --- | --- | --- |
| White tile piers, podium upper walls, rings | `#e7e9e5`, grout lines `#b9bbb8`, soffit `#a6aaa4` | `M_STONE` (`kit_joints` on podium) |
| West and south curtain walls, east wide bay | `#244b86` base, shader 1.5 m x 3.8 m mullions | `M_SKIN + S_DARK / 16.0` (office night) |
| Round cylinder and slim vertical slots | `#1d3c6e` mirror blue | `M_SKIN + S_MIRROR / 16.0` |
| Podium entrance tower and 2-storey ground glazing | `#2b62b0` entrance bay, `#2a4d70` ground glass | `M_PAVILION + 0.96875 / 0.9375` (entrance bay), `M_PAVILION + 0.5` (ground lobby) |
| Entrance gable canopy, ATLAS TOWER letters, dark trim | `#252c35` | `M_STONE` |
| Roof gravel, east plant membrane, drum roof, parapets | `#5a5d5f`, `#9ea2a4`, `#d8dad7`, `#d8dad7` | `M_STONE` |
| Aviation lamps (116 m east block outer corners) | `#b3202a` | `M_LAMP + 0.75` (`kit_aviation`) |

## 6. Ground

The podium and shaft stand on the map's ground (`_g = _ground_under(zone)`), with car colliders on the podium and shaft footprints as the map had them. The avenue-side pavement and bollards stay the map's; no new ground work.

## 7. Night and hours

Night check: no night photo (none found: Commons, Mapillary and the tower's own pages hold daylight only; searched 2026-12-20), family default.

Family: office tower
Profile: skin (dark glass shaft with the shader's office lights)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | podium's 2-storey glazed ground floor, curved NE corner and entrance bay | cool white (`#cfe4ff`) | dusk to dawn | `M_PAVILION + 0.5` (`kit_lobby`) |
| edges | the shaft's curtain walls, cylinder and vertical glass slots (office floor runs) | cool/warm white (`#c7e5ff` / `#ffe9b8`) | dusk to midnight (empties dead of night) | `M_GLASS` / `M_SKIN` office windows |
| aviation | two outer corners of the 116 m east block roof parapet | steady red (`#ff2832`) | all night | `kit_aviation` |

By day and in rain: the dark mirror cylinder and west blue curtain wall mirror the sky in bright blue-to-navy bands while the ceramic white piers catch the low golden sun from the west at dusk; wet pavement on Al. Jerozolimskie reflects the cool-lit glazed podium front and entrance bay.

## 8. Detail level and budget

L2, triangle budget 2100 (measured 1727 tris + ~20 % headroom, inside L2 ceiling 3000; `BUDGET` entry in `game/tools/check_mesh_quality.gd`, never raised to pass), +0 draw calls, no new material.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | extruded white-tiled upper podium over recessed 2-storey glazed ground/first floor + NE corner column | 58 x 62 m outline, 0 to 16.5 m | mapped podium outline | `M_STONE` (`kit_joints`), `M_PAVILION + 0.5` | white-tile podium (Identity 5) |
| entrance | proud flat blue mirror-glass bay, dark triangular peaked canopy, white fascia + ATLAS TOWER letters, recessed lobby doors | 6.5 x 0.7 m proud, 0 to 17.5 m | north avenue front centre | `M_PAVILION + 0.5`, `M_STONE`, `kit_letters` | blue entrance bay (Identity 5) |
| cylinder | round NNW mirror-blue glass cylinder | r ~14.5 m, 16.5 to 102.0 m | mapped NNW arc, centre ~(-2235.5, 1007.5) | `M_SKIN + S_MIRROR / 16.0` | round end (Identity 2) |
| rings | three overhanging white ring spandrels with two dark glass bands (`kit_ring_spandrels`) | 102.0 to 112.0 m, 0.45 m proud | top of NNW cylinder | `M_STONE`, `M_SKIN + S_MIRROR / 16.0` | three white rings (Identity 3) |
| shaft_west | NW wide white pier, recessed narrow dark slot, WSW 26.2 m curtain wall in white pier frame (`kit_slotted_wall`) | 16.5 to 112.0 m | west edges of mapped shaft | `M_STONE`, `M_GLASS`, `M_SKIN + S_MIRROR / 16.0` | white frame + big west glass slab (Identity 1, 4) |
| shaft_south | symmetric stepped white piers framing central 9.3 m curtain wall and two slim dark slots | 16.5 to 112.0 m | south edges of mapped shaft | `M_STONE`, `M_GLASS`, `M_SKIN + S_MIRROR / 16.0` | symmetric south face (Identity 1, 4) |
| east_block | stepped 116 m east wing: north bay with 3 slim dark slots and south bay with 1 wide dark slot + flared lower pier (`kit_slotted_wall`) | 22 x 28 m, 16.5 to 116.0 m | mapped east block (`b[3459]`) | `M_STONE`, `M_GLASS`, `M_SKIN + S_MIRROR / 16.0` | stepped east wing (Identity 1, 4) |
| name | dark steel ATLAS TOWER capitals (`kit_letters`) | 2 lines (NW pier, E header) + 1 line (podium fascia) | NW pier 82-91 m, E header 109-115 m, entrance 4.3-5.1 m | `M_STONE` (`#252c35`) | building name (Identity 1, 5) |
| roof_drum | gravel 112 m shaft roof (clear NNW terrace for Level 26), plain mapped 112-116 m crown drum, 116 m east roof + chillers + aviation lamps | 112 m and 116 m roofs | shaft, east block, mapped drum (`b[3460]`) | `M_STONE`, `M_GLASS`, `M_LAMP + 0.75` (`kit_aviation`) | crown and plant (Identity 6) |
