# The WKD Warszawa Śródmieście entrance by Varso (`mw_varso`, 2026-12-12)

Build 20 map row M1. Site `mw_varso` in `landmarks/centre.gd` (METRO_WELLS_BOXES), its two wells
in `map_builder.gd` SUNKEN (`mw_varso_e`, `mw_varso_w`). The station's older wells are in
metro-wells.md; this spec covers only the Varso entrance.

## 1. Identity

The street entrance to the buried WKD Warszawa Śródmieście station, on the pavement between the
Varso tower's car park and Aleje Jerozolimskie's flyover. Two stair flights fall from a narrow
waist out to two round ends, under one thin light concrete canopy shaped like a dogbone on slim
columns. F's photo-mode shot (build 20) showed a thick dark hourglass block floating over it,
white pits round it and a long grey shed over the car park.

## 2. Massing

3D check: refs/mw_varso/ortho.jpg 2026-12-12, no 3D view (the cloud 3D Tiles render of this spot
came out blurred, refs/mw_varso/3dtiles/m1tiles.jpg; shape taken from the ortho, OSM and the
street photos)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| canopy (OSM 11381) | 3.5 m, 70 corners, 27 x 19 m | thin light slab, dogbone, over both flights (photos) | fixed: was a solid 3.5 m block, now a 0.4 m slab on six columns |
| west flight (OSM 157) | 2.5 m tag, 6 x 5 m | stairs going down under the west round end | fixed: was flat paving, now well `mw_varso_w` 4.0 m down |
| east flight (OSM 114) | 2.5 m tag, 6 x 5 m | stairs going down under the east round end | fixed: was flat paving, now well `mw_varso_e` 4.0 m down |
| station box (OSM 3380) | 2.5 m tag, 94 x 15 m | nothing above ground (car park surface) | fixed: no longer drawn; it stood up as a shed over the car park |
| small canopy bits (3403, 3406, 3409 and the 0-1 m2 parts) | 3.0-3.1 m tags | column feet and canopy pieces | fixed: in the site zone, drawn as the six columns |
| two kiosks at -1549,605 and -1553,606 | 4.0 m, 1 m2 each | not seen at this end of the zone | not ours: tiny parts at the zone's north end, left to the generic builder |

## 3. Facade, base to top

No walls: an open entrance. From the ground up: granite parapet round each well (the metro-wells
kit parapet), the six slim grey steel columns, the slab's 0.4 m grey edge, its light underside.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| street side | Aleje Jerozolimskie / the flyover, south-east | 135 | refs/mw_varso/m1b_265_733234992100413.jpg | yes | the thin canopy edge on columns over the stairs, seen across the road |
| pavement side | the pavement towards Varso, north-west | 315 | refs/mw_varso/m1b_52_144470297598731.jpg, refs/mw_varso/m1b_315_799376424449414.jpg | yes | the curved slab end, light underside, stairs going down, columns off the flights |
| west round end | the car park, south-west | 225 | refs/mw_varso/m1_1247772820617714.jpg | no | the canopy's round end at the right edge of a drive past, low over the parapet |
| east round end | the crossing, north-east | 45 | none (only seen end-on from the crossing, no photo found; same round end as the west) | no | the other round end, mirrored |

## 4. Roof

Flat slab on the OSM outline, top 3.5 m above the pavement, 0.4 m thick, no parapet, no fittings
on top.

## 5. Colour and material

Slab grey #a3a5a6 (edge darkened 12 %), underside light #dcdad5, columns steel #5d6166, M_STONE
for the slab. Parapets are the wells kit's granite.

## 6. Ground

The grid's pits round the wells and the buried station are held at the pavement (GRID_HOLD,
14.2-14.5 m). The pavement strip by the car park is flat (14.1-15.0 m in the headless probe).

## 7. Night and hours

Night check: no night photo (none found for this entrance; the station is open late), family default
Family: screens and shop glass
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | none: the canopy has no lights of its own; the street lamps and the wells kit light it |

By day and in rain: the low sun lights the slab's grey edge and leaves the underside in shade; in
rain the pavement round the parapets reflects the street lamps like the rest of the street.

## 8. Detail level and budget

L1, triangle budget 1200 (measured 1028, check_mesh_quality BUDGET `mw_varso`). No new materials
or draw-call families: the slab, columns and parapets share the landmarks' stone and wells kit.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| canopy | prism on VARSO_CANOPY outline + soffit | 27 x 19 m, 0.4 m thick, top 3.5 m | over both flights and the waist | M_STONE #a3a5a6, under #dcdad5 | the thin dogbone roof |
| columns | six beams | 0.2 m, ground to slab | VARSO_COLUMNS, round ends and waist, off the flights | #5d6166 | slim steel legs |
| well_e | SUNKEN parapet well | 4.4 m wide, 4.0 m down | under the east round end | wells kit granite | east stair flight |
| well_w | SUNKEN parapet well | 4.4 m wide, 4.0 m down | under the west round end | wells kit granite | west stair flight |

## Left out

The WKD sign and ticket machines at the stairs' feet (under the slab, not seen from the driving
camera); the station hall below (never seen).
