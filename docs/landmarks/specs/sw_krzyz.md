# Kościół Świętego Krzyża, Krakowskie Przedmieście 3, west side, facing ENE

The south tower starts at (-456.0, -510.1). Commons `refs/photos/sw_krzyz/1.jpg` shows
the SVRSVM CORDA pedestal at this entrance. The number 3 plate in Street View, 2021-08,
is on the adjacent frontage. Site `sw_krzyz` uses `_build_krzyz` in `landmarks/kp_krzyz.gd`
and keeps the whole-model SKINS registration. This refit supersedes `krzyz.md`.

## 1. Identity

Two square towers have green lanterns, pierced bulbs, gold balls and crosses. Between them
a curved crest rises over an oculus and a tall gridded window. Two side staircases climb
past the black lower entrance and the bronze Christ. Three hips meet the broad copper nave.

## 2. Massing

3D check: refs/kp_south/3dtiles/kp_south_top.png 2026-12-26, with kp_south h180 and h270,
kp_mid top and h225, close kp_krzyz h000, h060 and h120 and GUGiK ortho.jpg.
The latter two close views loaded only in part. The scaffolding obscures the east front.
Local u follows (-0.28, -0.96) from the south tower, v points towards the street.
Heights in metres above the paving at the centre. The church is building 141.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main shell | 83 corners, 40 by 64 m, nominal 14 m | high cross with two low western additions | fixed using the LoD2 levels and the roof intersections |
| South and north towers | centres u 4.5 and 35.3, about 9 m square | three masonry stages, green crowns | match with cornices at 33.4 and crosses to 57.8 |
| Street centre | setback about 1.3 m | roof between towers behind scaffold | fixed using the curved crown in Commons 2, crest 29.25 |
| Nave and aisles | u 5.9 to 33.8, v -27.5 to -9 | shallow outer pitches, steep central run | match at 20.4, 23.2 and 29 m |
| Transept | u 2 to 37.5, v -42 to -27.5 | two projecting arms with hipped ends | match at 23.2 m with crossing at 29 m |
| Choir | v -42 to -63.85 | hipped, blind west end | match with ridge ending at v -56.55 |
| North sacristy | roof band around 14 m | low court, raised gable, falling west roof | fixed with 14.2 m base and cross roof to 21.65 |
| Southwest chapel and link | chamfer and return to u 2.15 | dark polygonal roof and green slope | fixed with a small vent over the cap and a low return at the arm |
| Terrace | two mapped lateral flights | hidden by works | fixed using Commons 2, 2.4 m landing |
| Missionaries' house 5803 | shared edge (-506.6,-534.4) to (-518.1,-531.0) | long dormered roof | not ours, keep the neighbour's own mesh |
| UW Philosophy 7141 and Classical Philology 142 | north and south of towers | grey roofs facing the street | not ours, separate mapped buildings |
| Low outbuildings | centres (-467,-508), (-527,-499), (-532,-519) | outside the church outline | not ours, city geometry |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Krakowskie Przedmieście | 270 | refs/photos/sw_krzyz/2.jpg and refs/photos/sw_krzyz/1.jpg | yes | five axes, three doors, two niches, two Corinthian portal columns, broken entablature, figures, triglyphs, oculus and louvres |
| North | Missionaries' court | 180 | refs/photos/sw_krzyz/2.jpg for tower return, 3D view h120 and h180 for court | yes | segmental hood and louvre on tower, two nave divisions, single arm light, small gable pair |
| West | Service lane | 90 | refs/photos/sw_krzyz/ortho.jpg for roof plan, 3D view h060 and h120 for walls | yes | blind framed end, three by three small west lights and two set back over shed, polygonal chapel |
| South | Garden | 0 | none (trees hide the ground, 3D view h000 and h060) | no | two high nave lights, broad transept arch, two choir lights with red sills |

The east rhythm is `[9, 7.3, 7.2, 7.3, 9]` with the centre recessed as a group.
Use `kit_rhythm` with `[1, 1]` on the flanks. The north and west are aerial hero
sides. There is no clear ground photograph of the rear in the pack. The obscured
north openings follow the south, shifted clear of the sacristy. The tower returns
repeat the photographed stage. The trees hide the lower garden wall.

## 4. Roof

Pale green standing seams run down the two nave pitches. The four ridges share a
point at (19.9, -34.75) in plan. Short vents punctuate the nave and choir.
Each square lantern carries two diminishing bulbs, four dark eyes and a needle.

## 5. Colour and material

White plaster PAL_WHITE_STONE, cream mouldings PAL_CREAM_STONE, warm pilasters
PAL_SANDSTONE, PAL_IRON frames, PAL_OAK doors, PAL_PATINA_COPPER roofs with a
lighter main field, PAL_GOLD crosses and PAL_BRONZE sculpture. One city surface.

## 6. Ground

The outline and both flights are solid. The central pedestal projects past the
retaining wall. The landing connects all three doors. Each foot samples terrain.

## 7. Night and hours

Night check: refs/swkrzyz13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRDh6WkNudmdF_h311.jpg 2026-12-14
as recorded in krzyz.md. That dusk frame was absent from the refit pack. The warm
wash follows the earlier observation and still needs a renderer comparison.
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | street orders, both towers, terrace, side walls and choir | warm cream | dusk through the shared architectural lighting hours | kit_flood(FLOOD_CREAM) |

By day and in rain: morning sun catches the cream orders and the east copper.
Wet paving reflects the light below the two towers. The upper glass stays dark.

## 8. Detail level and budget

L3, triangle budget 9000. Exception for the two pierced helmets, sculpted front,
two flights and three visible aerial elevations. No extra draw calls or lights.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| cross | kit_seamed_pitch | 29 m ridge | nave and three hips | patinated copper | standing seams |
| towers | stacked prisms and frustums | 9 m bases | front ends | plaster and copper | arched lanterns and gold crosses |
| orders | kit_pilaster and kit_fluted_lesenes | two tiers | east | sandstone | triglyphs |
| entrance | kit_column and kit_pediment | 6.7 m wide | east centre | cream stone | Corinthian pair |
| flanks | kit_tenement_window | two plus one plus two | garden and court | iron and glass | arched heads |
| rear | kit_casements | three axes | west wing | dark frames | stepped sacristy |
| stair | kit_stair_flight | 3.3 m wide | either side of terrace | warm granite | lower portal and statue |
