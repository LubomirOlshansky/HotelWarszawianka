# Ilmet (Al. Jana Pawła II 15, by Rondo ONZ): spec

Site key `ilmet` in `game/scripts/landmarks.gd` (TOWERS entry rebuilt as `_build_ilmet` in `game/scripts/landmarks/skyline.gd`). Updated 2026-12-21 from Google 3D Tiles (`refs/ilmet/3dtiles/`), Street View (`refs/ilmet/streetview/`) and Mapillary (`refs/ilmet/street/`), reference only, never shipped.

Identity pin: OSM name "Ilmet", footprint centre about x=-1783, z=192 (game metres, +x east, +z south), on the west side of Al. Jana Pawła II just south of Rondo ONZ; Al. Jana Pawła II 15, completed 1997, 22 floors, 83 m main roof / ~103 m with the tall mechanical crown and former rotating star (we keep ~89 m terracotta main parapet and 103 m mechanical crown top to match the mapped height and 3D Tiles skyline proportions). The tower seen in Street View 2026-05 (pano skuoBUpfXjma6zdb2kK8PA, headings 207 to 287) and in the 3D Tiles is the same terracotta tower. No street photo of the street number or a sign was found (the Mercedes star came off in 2021); identity rests on the name, the position and the shape.

## 1. Identity

1. A tall terracotta-red tower rising from the east side of the footprint with flat punched-window walls (south face split by a prominent pale cream-beige central vertical bay) and a **round, cylindrical north-east end** wrapped in 15 alternating terracotta spandrel bands and continuous horizontal dark glass window ribbons (Street View 2026-05 h247, h287, Mapillary 1413430733862787, 2076091583196125).
2. The shaft **steps back at a curved shoulder** (~64 m, floor 16): above the shoulder the rectangular terracotta slab and a narrower set-back curved glass-and-terracotta upper drum continue for 6 storeys (~89 m) with a narrow vertical glazed fin bay on the north-east nose, topped by a tall pale cream-beige rectangular mechanical crown box with a north grey-beige glass-fin extension reaching 103 m (3D views face161, face341, face071, h225; Street View h247).
3. A **6-storey podium (~22–24 m)** wrapping the base on two contrasting fronts: along Al. Jana Pawła II (east) a warm beige stone podium stepping down from 6 to 5 storeys with tall 1st-floor windows, paired square upper windows, a recessed glazed entrance bay and a tall two-storey dark-grey stone corner pier; along Rondo ONZ / Prosta (north and west) a continuous blue-grey glass curtain wall fronted by two projecting 3-storey beige-stone portico blocks on tall square piers, crowned by a stepped terracotta rooftop screen and a large octagonal glazed atrium skylight on the podium roof (3D top view, h135, h180, h045; Mapillary 1455288591656310, 2076091583196125).
4. A **flush double-height glazed curved lobby** at the north-east round end (dark glass with pale mullions and mid transom, no projecting canopy slab — photos conflict with the earlier canopy note, which belonged to the blue-glass neighbour to the south) (Street View h247, Mapillary 1413430733862787, 1408529587770294).
5. Stepped flat roofs with parapets, the octagonal glazed atrium skylight and two rectangular skylight banks on the podium roof, and plant boxes on the tower crown (3D top view).

## 2. Massing

3D check: refs/ilmet/3dtiles/ilmet_top.png 2026-12-21

The mapped outline (38 corners, 97 x 33 m along the ENE-WSW axis, 2558 m2, one 103 m extrusion) merges the tower and its east and west podium wings. `python3 -I tools/massing_parts.py -1840,170,-1730,240` prints the parts; the neighbours at -1746,234, -1765,227, -1785,233 (17.5 to 20.8 m) are the tenements and courtyard blocks behind, and the metro pavilion fragments at -1754,170..171 (4 m) are street roofs, not ours.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ilmet outline at -1783, 192 | h 103.0 m (LoD2), 38 corners, 97 x 33 m, 2558 m2 | three connected volumes inside the outline: western glazed/stone podium (66 x 33 m, 22.5 m + 28 m stepped terracotta screen), east beige stone podium wing along Al. Jana Pawła II (22 m stepping to 18.5 m), and the 22-storey terracotta tower rising on the east-north-east third (u = 65.5..83.4 m, n = 0..32.6 m) | fixed: split the mapped outline into west podium, east beige podium wing, and the stepped terracotta tower |
| tower lower cylinder | none | semi-circular NE bow (radius ~9–10.5 m) rising 16 storeys to a curved shoulder at ~64 m | fixed: new volume |
| tower upper slab and bow | none | rectangular terracotta shaft (18 x 22.5 m) + narrower set-back curved upper drum and vertical NE glazed bay from 64 m to 89 m | fixed: new volume |
| tower mechanical crown | none | tall pale cream-beige rectangular crown box (10 x 21.5 m, 89 to 100.5 m) plus north grey-beige glass-fin extension to 103 m | fixed: new volume |
| north podium portico blocks | none | two 3-storey beige-stone portico boxes on tall square piers projecting ~2.2 m in front of the north glass curtain wall | fixed: new volumes |
| podium roof skylight and screen | none | octagonal glazed atrium light (~10 m across) on the west podium roof, two rectangular skylight banks east of it, and a stepped terracotta penthouse screen (to 28 m) | fixed: add |
| part at -1746, 234 | h 20.8 m, 13 x 12 m | a neighbour block east of the tenement | not ours: left to the city |
| part at -1765, 227 and -1785, 233 | h 17.5 m | the tenements behind the podium | not ours: left to the city |
| part at -1754, 170 and 171 | h 4.0 m | metro entrance roof fragments on the plaza | not ours: left to the city |

## 3. Facade, base to top

Sides table (S7); `view` is the turntable/closeups yaw that looks at the side (0 = from south, 90 = from east, 180 = from north, 270 = from west):

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-east (round end) | Al. Jana Pawła II / Rondo ONZ | 135 | refs/ilmet/streetview/skuoBUpfXjma6zdb2kK8PA_h287.jpg, refs/ilmet/street/map_1408529587770294.jpg | yes | flush double-height curved glazed lobby with dark glass and pale mullions (no canopy), tall 2-storey dark-grey stone corner pier, 15 terracotta spandrel bands alternating with continuous curved glass ribbons up to the shoulder, set-back glazed/terracotta upper bow with vertical glass bay, pale crown above |
| east | Al. Jana Pawła II tram stop | 90 | refs/ilmet/streetview/skuoBUpfXjma6zdb2kK8PA_h247.jpg, refs/ilmet/street/map_1028155143346613.jpg | yes | 6-storey warm beige stone podium stepping down to 5 storeys north (recessed glazed entrance bay + tall dark-grey corner pier, 5 tall 1st-floor windows, paired square upper windows, 3 top-left windows), with the flat punched-window terracotta tower shaft and curved NE drum rising behind |
| north | Rondo ONZ plaza / Prosta | 180 | refs/ilmet/street/map_1413430733862787.jpg, refs/ilmet/street/map_2076091583196125.jpg, refs/ilmet/street/map_1455288591656310.jpg | yes | round terracotta-banded tower end and curved glazed lobby on the east, meeting the 6-storey blue-grey glass curtain-wall podium fronted by two projecting 3-storey beige-stone portico boxes on tall piers and topped by a stepped terracotta roof screen |
| south | courtyard tenements | 0 | none (closed back side behind tenements, no street sees it; 3D views ilmet_face341 and ilmet_h000 read) | no | terracotta tower shaft split down the centre by a pale cream-beige stone vertical punched-window bay, pale cream-white south-west podium wall and banded courtyard face |
| west | yard and pink block | 270 | none (yard side behind trees and pink block, no street sees it; 3D views ilmet_face071 and ilmet_h090 read) | no | chamfered glazed north-west podium prow, pale south-west podium corner, octagonal roof light, and flat punched-window terracotta west tower wall |

Base: flush double-height curved glazed lobby (`M_PAVILION` warm white at night, pale steel mullions and mid transom) at the NE round end; recessed glazed entrance bay and tall 2-storey dark-grey stone corner pier on the east beige stone podium; tall square colonnade piers under the two projecting beige-stone portico boxes on the north glazed podium. Middle: east podium in warm beige stone `#cbbba5` with dressed `kit_casements` in the photo's grouped rhythm (tall 1st-floor bays, paired square windows above, stepping down from 6 to 5 storeys); north and NW podium in reflective blue-grey `kit_curtain` glass `#567286` fronted by the two beige stone portico boxes (2 rows x 4 square windows each); tower flat walls in terracotta `#a0705f` `S_PUNCHED` (with pale beige `#d9cfbe` central vertical bay on the south face); tower round NE cylinder in 15 terracotta spandrel bands over dark `S_DARK` glass ribbons. Top: curved shoulder ledge at 64 m, set-back curved upper drum (6 terracotta/glass bands + vertical glazed NE nose bay) to 89 m, main terracotta roof parapet, tall pale cream-beige mechanical crown box (89 to 100.5 m) and north grey-beige `S_FRAME` glass-fin strip to 103 m.

## 4. Roof

Read from refs/ilmet/3dtiles/ilmet_top.png: the tower main roof at 89 m has a 1.2 m parapet and carries a stepped pale cream-beige mechanical penthouse crown (to 100.5 m) with a north glass-fin extension and two rooftop HVAC boxes reaching 103 m; the podium roof at 22.5 m has a 0.6 m parapet, a stepped terracotta roof screen/penthouse along its north-west edge (to 28 m), a large octagonal glazed atrium skylight (~10 m across, 2.8 m high) on the western half, and two rectangular glazed/louvered skylight banks east of it beside the tower.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Tower terracotta wall and bands | #a0705f (terracotta red-brown, calmed) | M_SKIN S_PUNCHED / M_STONE |
| Tower cylinder glass ribbons | #3a4c5a (dark blue-grey office glass) | M_SKIN S_DARK |
| Tower south central stripe & crown box | #d9cfbe (pale cream-beige stone) | M_SKIN S_PUNCHED / M_STONE |
| East podium & north portico stone | #cbbba5 (warm beige sandstone) | M_STONE |
| East podium corner pier | #6f6b65 (dark warm-grey stone) | M_STONE |
| North podium curtain glass | #567286 (reflective blue-grey glass) | M_PANE (kit_curtain) / M_SKIN |
| Upper glass-fin strip | #a6a39c (grey-beige metal/glass fins) | M_SKIN S_FRAME |
| Window frames, sills, ledges | #e4dfd4 / #4a4f54 | M_STONE |
| Roofs | #8c8278 | M_STONE |

Wall (#a0705f terracotta / #cbbba5 beige stone), accent (#567286 blue-grey curtain glass / #6f6b65 dark pier) and light ledges/frames (#e4dfd4) read cleanly apart at the driving zoom. One shared surface, no new material or draw call.

## 6. Ground

Plaza paving in front of the round end (the city's), the flush curved glazed entrance, recessed east podium entrance along the avenue pavement, and the stair-and-glass metro entrance pavilion on the north side belonging to the city (not ours). Car collision follows the full 38-corner mapped outline.

## 7. Night and hours

Night check: no night photo (Mapillary's of 2020 are blurred dashcam frames that do not show it; the tower has stood largely empty since 2016), family default

Family: office tower

Profile: `office_rows` (sparse: a tower mostly vacated, so at most one lit floor in four), written beside the site's `kit_flat` call as a comment.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| aviation | tower crown roof corners | red | all night | kit_aviation |
| lobby | flush curved glazed ground floor at the round end and east recessed entrance | warm white | all night | kit_lobby |

By day and in rain: the terracotta wall and spandrel bands go copper at golden hour on the south and west faces; the curved cylinder ribbons and north podium curtain wall mirror the sky; the wet plaza reflects the warm-white curved lobby.

## 8. Detail level and budget

L2, triangle budget 3000.

Shots: `tools/turntable.sh ilmet`, `tools/closeups.sh ilmet`, then side-by-side comparison sheets in `build/ilmet/sheet_*.png`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| west_podium | western slice of mapped outline | ~66 x 33 m, 0 to 22.5 m | u 0..66.5 m of outline | M_STONE beige/pale, kit_curtain blue-grey glass on north/NW | 3 |
| north_porticos | two 3-storey stone boxes on 3 piers each | 12.5 x 2.4 m, 0 to 14.5 m | projecting on north glazed podium face | M_STONE #cbbba5 + kit_casements | 3 |
| podium_screen | stepped terracotta penthouse screen | ~38 x 11 m, 22.5 to 28 m | north-west podium roof | M_STONE #a0705f / roof #8c8278 | 3 |
| roof_light | octagonal glazed atrium skylight + 2 skylight banks | 10 m octagon + two 8 x 6 m banks | podium roof at 22.5 m | M_GLASS_ROOF + M_STONE curb | 3, 5 |
| east_podium | east slice of outline along Al. Jana Pawła II | ~25 x 14 m, 0 to 22 m stepping to 18.5 m | u 80..96.9 m east side | M_STONE #cbbba5 + kit_casements + dark corner pier | 3 |
| tower_core | rectangular tower shaft | 17.9 x 22.5 m, 0 to 89 m | u 65.5..83.4 m, n 0..22.5 m | M_SKIN S_PUNCHED terracotta + south beige central stripe | 1, 2 |
| tower_cylinder | 8-facet semi-circular NE bow with 15 terracotta bands | radius 9.0 x 10.6 m, 0 to 64 m | NE round end of outline | M_SKIN S_DARK glass + M_STONE terracotta spandrel bands + kit_lobby | 1, 4 |
| tower_upper_bow | 6-facet set-back curved upper drum + NE glazed fin bay | radius 7.4 x 6.2 m, 64 to 89 m (fin to 95 m) | above cylinder shoulder | M_SKIN S_DARK / S_GRID + 6 terracotta bands | 2 |
| tower_crown | stepped pale mechanical crown + north glass-fin strip + HVAC boxes | 10 x 21.5 m, 89 to 103 m | tower roof | M_STONE #d9cfbe + M_SKIN S_FRAME #a6a39c | 2, 5 |
| aviation | two steady red beacons | 0.5 m cubes | crown roof corners at 103.2 m | M_LAMP red (kit_aviation) | 1 |
