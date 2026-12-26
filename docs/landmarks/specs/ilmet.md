# Ilmet (Al. Jana Pawła II 15, by Rondo ONZ): spec

Site key `ilmet` in `game/scripts/landmarks.gd` (TOWERS entry rebuilt as `_build_ilmet` in `game/scripts/landmarks/skyline.gd`). Updated 2026-12-21 from Google 3D Tiles (`refs/ilmet/3dtiles/`), Street View (`refs/ilmet/streetview/`) and Mapillary (`refs/ilmet/street/`), reference only, never shipped.

Identity pin: OSM name "Ilmet", footprint centre about x=-1783, z=192 (game metres, +x east, +z south), on the west side of Al. Jana Pawła II just south of Rondo ONZ; Al. Jana Pawła II 15, completed 1997, 22 floors, 83 m main roof / ~97.5 m mechanical crown top (103 m originally included the removed rotating Mercedes star; we match the real 84 m main roof parapet, 61 m cylinder shoulder, and 95–97.5 m mechanical crown seen in the 3D Tiles elevations). The tower seen in Street View 2026-05 (pano skuoBUpfXjma6zdb2kK8PA, headings 207 to 287) and in the 3D Tiles is the same terracotta tower. No street photo of the street number or a sign was found (the Mercedes star came off in 2021); identity rests on the name, the position and the shape.

## 1. Identity

1. A tall muted pinkish-terracotta tower rising from the east side of the footprint with flat punched-window walls (south face split by a wide pale cream-beige central vertical bay) and a **round, cylindrical north-east end** wrapped in 15 alternating grey-brown terracotta spandrel bands and continuous horizontal blue-grey glass window ribbons in a roughly 50/50 ratio (Street View 2026-05 h247, h287, Mapillary 1413430733862787, 2076091583196125).
2. The shaft **steps back at a curved shoulder** (61 m, floor 16): above the shoulder the rectangular terracotta slab and a narrower set-back curved terracotta-and-glass upper drum continue for 6 storeys (84 m) with a slim projecting vertical blue-grey glazed bay on the north-east nose (to 89.5 m), topped by a pale cream-beige rectangular mechanical crown box (84 to 95 m) with a central-south rooftop mechanical/star-plinth step (to 97.5 m), a small north rooftop plant box, and a north grey-beige mechanical fin extension (to 92.2 m) (3D views face161, face341, face071, ilmet_top; Street View h247).
3. A **6-storey podium (~22.8 m)** wrapping the base on two contrasting fronts: along Al. Jana Pawła II (east) a warm sand-beige stone podium stepping down from 6 storeys south (22.8 m) to 5 storeys north (19.2 m, with a 5th-floor terracotta step to 22.2 m), tall 1st-floor windows (grouped 2+3), paired square upper windows (10 / 8 / 6 bays across floors 2–4), a 3-window top south strip, a diagonal terracotta ribbon step-in on floors 3–5, a recessed glazed entrance lobby, and a tall two-storey dark-grey stone corner pier; along Rondo ONZ / Prosta (north and west) a continuous silver-blue glass curtain wall fronted by two projecting 4-storey beige-stone portico blocks on tall square piers, crowned by a stepped terracotta rooftop screen close to the north edge and a large elongated octagonal glazed atrium skylight on the podium roof (3D top view, h135, h180, h045; Mapillary 1455288591656310, 2076091583196125).
4. A **flush double-height glazed curved lobby** at the north-east round end (blue-grey/mid-toned glass with pale metallic mullions and mid transom, no projecting canopy slab — photos conflict with the earlier canopy note, which belonged to the blue-glass neighbour to the south) (Street View h247, Mapillary 1413430733862787, 1408529587770294).
5. Stepped flat roofs with parapets, the elongated octagonal glazed atrium skylight and two rectangular cooling louver banks on the podium roof, and stepped plant boxes on the tower crown (3D top view).

## 2. Massing

3D check: refs/ilmet/3dtiles/ilmet_top.png 2026-12-21

The mapped outline (38 corners, 97 x 33 m along the ENE-WSW axis, 2558 m2, one 103 m extrusion) merges the tower and its east and west podium wings. `python3 -I tools/massing_parts.py -1840,170,-1730,240` prints the parts; the neighbours at -1746,234, -1765,227, -1785,233 (17.5 to 20.8 m) are the tenements and courtyard blocks behind, and the metro pavilion fragments at -1754,170..171 (4 m) are street roofs, not ours.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ilmet outline at -1783, 192 | h 103.0 m (LoD2), 38 corners, 97 x 33 m, 2558 m2 | three connected volumes inside the outline: western glazed/stone podium (22.8 m + 26.8–28.8 m stepped terracotta screen), east beige stone podium wing along Al. Jana Pawła II (22.8 m south stepping to 19.2 m north), and the 22-storey terracotta tower rising on the east-north-east third (22.4 x 16.4 m rear shaft + r 11.4 m NE cylinder) | fixed: split the mapped outline into west podium, stepped east beige podium wing, and the stepped terracotta tower |
| tower lower cylinder | none | semi-circular NE bow (radius 11.4 m, wider than the 16.4 m rear shaft depth) rising 16 storeys to a curved shoulder at 61 m | fixed: new volume |
| tower upper slab and bow | none | rectangular terracotta shaft (22.4 x 16.4 m) + narrower set-back curved upper drum (r 8.2 m) and slim NE vertical glazed bay (to 89.5 m) from 61 m to 84 m | fixed: new volume |
| tower mechanical crown | none | pale cream-beige rectangular crown box (8.0 x 16.55 m, 84 to 95 m) + stepped central-south mechanical/star plinth (to 97.5 m), north plant box (96.8 m) and north grey-beige fin extension (92.2 m) | fixed: new volume |
| north podium portico blocks | none | two 4-storey beige-stone portico boxes on tall square piers projecting 2.4 m in front of the north glass curtain wall | fixed: new volumes |
| podium roof skylight and screen | none | elongated octagonal glazed atrium light (12.4 x 8.8 m) on the west podium roof, two rectangular louver banks east of it, and a 4-step terracotta penthouse screen (to 28.8 m) close to the north edge | fixed: add |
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

Base: flush double-height curved glazed lobby (`M_PAVILION` warm white at night, pale metallic mullions and mid transom) at the NE round end; recessed glazed entrance lobby (`kit_lobby`), 2 south shop bays, and tall 2-storey dark-grey stone corner pier on the east beige stone podium; tall square colonnade piers under the two projecting beige-stone portico boxes on the north glazed podium. Middle: east podium in warm sand-beige stone `#e5d6c0` with dressed `kit_casements` in the photo's grouped rhythm (2+3 tall 1st-floor bays, 10 / 8 / 6 paired square windows across floors 2–4, 3-window top south strip, diagonal terracotta ribbon step-in on floors 3–5, stepping down from 6 storeys south to 5 storeys north); north and NW podium in reflective silver-blue `kit_curtain` glass `#98b4c8` fronted by the two beige stone portico boxes (2 rows x 4 square windows each); tower flat walls in muted pinkish-terracotta `#c6907d` `skin_use(S_PUNCHED, Use.OFFICE)` (with wide pale cream `#e8e2d6` central vertical bay on the south face); tower round NE cylinder in 15 muted grey-brown terracotta spandrel bands `#c29282` alternating 50/50 with continuous blue-grey `kit_ribbon` glass `#8fa7b8` and pale mullions `#b6bcc2`. Top: curved shoulder parapet at 61 m, set-back curved upper drum (6 terracotta/glass `kit_ribbon` storeys + slim vertical NE `S_BANDS` glass bay to 89.5 m) to 84 m, main terracotta roof parapet and east deck step, pale cream-beige mechanical crown box (84 to 95 m), central-south mechanical/star plinth (97.5 m), north plant box (96.8 m), and north grey-beige fin extension to 92.2 m.

## 4. Roof

Read from refs/ilmet/3dtiles/ilmet_top.png: the tower main roof at 84 m has a 0.85 m parapet, a slight east-half roof deck step (85.2 m), and carries a pale cream-beige mechanical penthouse crown (84 to 95 m) topped by a central-south stepped mechanical/star-plinth enclosure (97.5 m), a smaller north rooftop plant box (96.8 m), and a north grey-beige fin extension (92.2 m); the podium roof at 22.8 m has a 0.65 m parapet, a 4-step terracotta roof screen/penthouse close along its north edge (26.8 to 28.8 m), a large elongated octagonal glazed atrium skylight (12.4 x 8.8 m, 2.6 m high) on the western half, and two rectangular cooling louver banks east of it beside the tower.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Tower flat terracotta wall | #c6907d (muted pinkish terracotta-brown) | M_SKIN skin_use(S_PUNCHED, Use.OFFICE) |
| Tower cylinder spandrel bands & attic screen | #c29282 (muted pinkish-tan / grey-brown terracotta) | M_STONE |
| Tower cylinder glass ribbons & east windows | #8fa7b8 (light blue-grey office glass) | M_PANE (kit_ribbon / kit_casements) |
| Tower south central stripe, crown & SW podium | #e8e2d6 (pale cream-beige stone) | M_SKIN skin_use(S_PUNCHED, Use.OFFICE) / M_STONE |
| East podium & north portico stone | #e5d6c0 (warm sand-beige sandstone) | M_STONE |
| East podium corner pier & seam | #6b6863 (dark warm-grey stone) | M_STONE |
| North podium curtain glass & NE vertical bay | #98b4c8 (reflective silver-blue glass) | M_PANE (kit_curtain) / M_SKIN skin_use(S_BANDS, Use.OFFICE) |
| Window frames, sills, ledges & mullions | #dad8d0 / #b6bcc2 | M_STONE |
| Curved & east recessed lobby glass | #6b655c (mid glass by day, warm white at night) | M_PAVILION (kit_lobby) |
| Roofs | #969088 | M_STONE |

Wall (#c6907d terracotta / #e5d6c0 sand-beige stone), accent (#98b4c8 silver-blue glass / #6b6863 dark pier) and light ledges/mullions (#dad8d0 / #b6bcc2) read cleanly apart at the driving zoom. One shared surface, no new material or draw call.

## 6. Ground

Plaza paving in front of the round end (the city's), the flush curved glazed entrance, recessed east podium entrance along the avenue pavement, and the stair-and-glass metro entrance pavilion on the north side belonging to the city (not ours). Car collision follows the full 38-corner mapped outline.

## 7. Night and hours

Night check: no night photo (none found; the tower has stood largely empty since 2016), family default

Family: office tower

Profile: `office_late` (sparse: a largely vacated tower, so only scattered late-working runs of 2–3 bays light up at Evening and all office windows go dark in dead of night; flat tower walls use `skin_use(S_PUNCHED, Use.OFFICE)` and the vertical glass bay uses `skin_use(S_BANDS, Use.OFFICE)`), written beside the site's `kit_flat` call as a comment.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| aviation | tower crown roof corners (4 beacons at 97.8, 95.3, 84.3 m) | red | all night | kit_aviation |
| lobby | flush curved glazed ground floor at the round end and east recessed entrance | warm white | all night | kit_lobby |

By day and in rain: the muted terracotta wall and spandrel bands go warm copper at golden hour on the south and west faces; the curved cylinder ribbons and north podium curtain wall mirror the sky; the wet plaza reflects the warm-white mullioned curved lobby.

## 8. Detail level and budget

L2, triangle budget 3000 (built at 2866 triangles).

Shots: `tools/turntable.sh ilmet`, `tools/closeups.sh ilmet`, then side-by-side comparison sheets in `build/ilmet/sheet_*.png` (Mapillary street photos) and `refs/ilmet/` (Street View & 3D Tiles).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| west_podium | western slice of mapped outline | ~66 x 33 m, 0 to 22.8 m | west half of outline | M_STONE cream, kit_curtain silver-blue glass on north/NW | 3 |
| north_porticos | two 4-storey stone boxes on 3 piers each | 11.0 x 2.4 m, 0 to 15.2 m | projecting on north glazed podium face | M_STONE #e5d6c0 + kit_casements | 3 |
| podium_screen | 4-step terracotta penthouse screen | ~35 x 7 m, 22.8 to 28.8 m | close behind north west-podium parapet | M_STONE #c29282 north / #e8e2d6 back | 3 |
| roof_light | elongated octagonal glazed atrium skylight + 2 louver banks | 12.4 x 8.8 m octagon + two 6.4 x 6.8 m banks | podium roof at 22.8 m | M_GLASS_ROOF + M_STONE curb | 3, 5 |
| east_podium | stepped east wing along Al. Jana Pawła II | ~24.6 m front, 0 to 22.8 m south / 19.2 m north (+ 22.2 m terracotta step) | east side along avenue | M_STONE #e5d6c0 + kit_casements + dark pier + kit_lobby | 3 |
| tower_core | rectangular tower shaft | 22.4 x 16.4 m, 0 to 84 m | east-north-east third of outline | M_SKIN S_PUNCHED (Use.OFFICE) terracotta + wide south cream stripe | 1, 2 |
| tower_cylinder | 8-facet semi-circular NE bow with 15 terracotta bands | radius 11.4 m, 0 to 61 m | NE round end of outline | M_STONE #c29282 + 14 kit_ribbon bands #8fa7b8 + kit_lobby | 1, 4 |
| tower_upper_bow | 6-facet set-back curved upper drum + slim NE glazed bay | radius 8.2 m, 61 to 84 m (bay 3.2 m wide to 89.5 m) | above 61 m cylinder shoulder | M_STONE #c29282 + 6 kit_ribbon bands + S_BANDS (Use.OFFICE) bay | 2 |
| tower_crown | pale cream crown box + central-south step + north plant box & fin | 8.0 x 16.55 m, 84 to 97.5 m | tower roof | M_STONE #e8e2d6 / #6b6863 / #969088 | 2, 5 |
| aviation | four steady red beacons | 0.58 m cubes | crown & main roof corners (97.8, 95.3, 84.3 m) | M_LAMP red (kit_aviation) | 1 |
