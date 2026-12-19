# Aleje Ujazdowskie 47: Apteka Ujazdowska (site `ujazdowskie47`)

Site key `ujazdowskie47`, builder `_build_ujazdowskie47` in `game/scripts/landmarks/fronts.gd`. Refit
2026-12-17 for the night-drive reel (the pharmacy of Taco Hemingway's album) from one Street View
panorama of June 2026 (`refs/ujazdowskie47/streetview/`, three aimed shots plus one at pitch 24 for
the whole front) and eight Google 3D Tiles orbits plus the top view (`refs/ujazdowskie47/3dtiles/`);
reference only, gitignored, never copied. Earlier version came from F's photos of 2026-11-06. The
old spec called the front dark grey and F's photo shows grey-green plaster; the 2026 panorama reads paler,
the colours follow F's photo (decision of the reel plan, 19 Dec).

## Identity

1. A seven-storey Warsaw tenement front, 19.1 m and six bays, grey-green plaster over two storeys of
   grey stone between flat piers, a heavy cornice over the second storey, a balustraded attic.
2. Street level is six round arches: a red-brown double door at the south end, three glazed arches,
   and the pharmacy in the last three.
3. The pharmacy reads by its green: one dark green fascia with a lit "APTEKA" across the three pharmacy
   arches and a green cross hung out at right angles from the pier on their left (F's older photo shows
   three separate signs and a roundel; the 2026 street view and the clean look keep one).
4. First-floor windows carry small stone balconettes on the four middle bays; the upper storeys have
   iron balconies (second upper storey on the end bays, third on the four middle bays).

## Massing

3D check: refs/ujazdowskie47/3dtiles/ujazdowskie47_top.png 2026-12-17

The mapped part is LoD2's mass kept in its skin (`sites[-1]["skin"]`, mode M_MONUMENT). Street front
19.1 m from (-60, 788.5) to (-63.4, 769.7), facing east onto the avenue. Cornice at 9.4 m, attic to
24.8 m. Map survey: `python3 -I tools/massing_parts.py -100,760,-50,800 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street range (the front) | the outline's east face, 19.1 m, LoD2 mass kept in the skin | A seven-level front with a flat pitched-looking dark roof set back behind the attic; the cream front is the tallest on this stretch of the block | match: the front keeps LoD2's mass; the builder only dresses the east face |
| Rear wing and court | part at -84, 786: h 20.8 m, 23 x 36 m, and the part at -95, 789: h 20.8 m | Two courtyards inside the block behind the front, grey roofs, a lower wing at the south end | match: skin only, not visible from the street, nothing added |
| South wing | part at -91, 763: h 10.9 m, 22 x 21 m | A lower yellow tenement behind the front, a different house with its own cornice | not ours: Mokotowska 62's mapped part, left in its LoD2 plaster |
| Neighbour to the north | not in the outline | A pale classical palace with a pilastered upper storey and a pediment (No. 49) | not ours: a neighbour's building, dressed by its own site |

## Facade

East face only; the north and south faces are party walls, the back is a court.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east (the avenue) | east | 270 | refs/ujazdowskie47/streetview/YQ6Nc_h275_pitch24.jpg, refs/ujazdowskie47/streetview/YQ6Nc-94t3WZgA40CAidLg_h275.jpg | yes | six arches (red-brown door, three glazed, three pharmacy bays), balconettes on the four middle first-floor bays, the cornice, three storeys of hooded windows with iron balconies, the attic's balustrade, the hung green cross, the lit APTEKA fascia |
| north | north | 0 | none (a party wall against No. 49, hidden from every street) | no | blank party wall in LoD2's skin colour |
| south | south | 180 | none (a party wall against No. 45, hidden from every street) | no | blank party wall in LoD2's skin colour |
| west | west | 90 | none (the court, no street or square sees it) | no | the court wall, plain, in LoD2's skin colour |

`kit_rhythm`: six bays of 3.18 m, centres at (k + 0.5) * bay, piers on the bay lines.

## Roof

LoD2's roof behind the attic, a dark grey #6d6f70 pitched roof (3D view): not seen from the street.

## Colour and material

Upper plaster #85887f (the skin's wall), ground stone #686c69 (two storeys), piers and surrounds
#9c9e98, window frames #d2d3cd, glass #2b343c, iron #222426, door #5e2a20, steps #7a7d79, pharmacy
green #12904c, white lamp #f4fff4. All M_STONE; the arches' glass M_STONE with `_lit` (the three
dim ones) or M_PAVILION cool (the pharmacy); signs M_LAMP. No new material, light or node.

## Ground and night

Ground from `_ground_under` the outline. Two granite steps in front of the first door and one
before the last, 1.4 m and 1.0 m half wide, 0.8 m out. No collision of its own (a street house).

## Night and hours

Night check: no night photo (searched; every public photo of the front is daylight and the pharmacy's night look is from the Street View panorama's signs and shop glass), family default

Family: screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the three pharmacy arches, glass to the arch head | cool white | all night (it is a 24 h duty pharmacy) | `_arch_panel` in M_PAVILION + 0.5 |
| letters | the hung green cross on the pier and the lit APTEKA fascia over the three pharmacy arches | green with white | all night | `_lbox` in M_LAMP |
| lobby | the two glazed arches next to the door | dark, a few panes warm | by the hour | `_lit` |
| stairwells | the red-brown door's transom and the upper window columns | warm | evening to late | `_lit` panes |

By day and in rain: the grey-green plaster takes the low sun on the east front and the grey ground storeys
stay a step darker; the wet avenue mirrors the green cross and the white pharmacy glass. The bus
shelter in front is the street's, not this site's.

## Detail level and budget

L2, triangle budget 3000 (BUDGET in check_mesh_quality.gd). The refit adds six arches (surround and
infill), three signs, two step sets and four balconettes to 1,922 triangles. Shots: the front from the
street at day and night.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front | two slabs | 19.1 x 9.4 and 14.0 m | street face | M_STONE | grey-green plaster over grey stone |
| piers | seven boxes | 9.3 m | bay lines | M_STONE | piers |
| arches | six arch panels, surround and infill | 2 m wide, 4.3 m | ground floor | M_STONE / M_PAVILION | round arches |
| door | arch infill, transom and glazing bars | 2 m | bay 1 | M_STONE | red-brown door |
| steps | two boxes per set | 2.8 m and 2 m wide | bays 1 and 6 | M_STONE | granite steps |
| signs | fascia board, lit word, two cross bars | 8.8 m board | arches 4 to 6, pier 4 | M_LAMP | green cross, APTEKA |
| balconettes | four stone balconies | 1.6 m | bays 2 to 5, first floor | M_STONE | stone balustrades |
| windows | boxes with frames | 24 windows | upper storeys | M_STONE | rhythm |
| balconies | iron slab and rail | 2 m | upper storeys | M_STONE | iron balconies |
| attic | slab and four panels | 1.1 m | top | M_STONE | balustraded attic |
