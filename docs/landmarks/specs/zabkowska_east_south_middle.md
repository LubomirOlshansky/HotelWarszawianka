# Ząbkowska 22/24/26 · Kolonia south

## 1. Identity

A long beige street slab with projecting stacked bays and a green roof turns into
a tall courtyard range. A broad oblique rear link ends in two short wings towards
Brzeska. Warm ochre ground plaster anchors the much paler housing above.

[Six upper floors and the housing estate layout](https://www.twoja-praga.pl/praga/ulice/2622.html)

## 2. Massing

3D check: refs/zabkowska_east/3dtiles/zabkowska_east_h045.png 2026-12-04, with refs/zabkowska_east/3dtiles/additional/zabkowska_east_top.png

Map survey: `python3 -I tools/massing_parts.py 1223,-2190,1285,-2128 --heights`.
h000, h090, h135, h180, h225 and h270 confirm the two rear returns, the long front and the roof breaks.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 22/24/26 whole outline (1267, -2161) | h 24.1 m, LoD2, 52 corners, 2474 m² | The street slab folds into a deep rear group with two ends, set around open courts. Roof levels 23–29 m in GUGiK | fixed: divide the outline into street, spine, back link and two projecting wings |
| Street slab | North and west part of the outline | Seven levels including ground, pale plaster, a dormered green roof and a raised hip on the west end | fixed: eaves 21.2–22.2 m, with the west tower cap at 25.65 m and the main roof head at 26.6 m |
| Court spine | Slim link along east side of the main court | A near-white return with a slimmer green roof. It steps below the rear group | fixed: 21.0 m eave, ridge about 24.1 m |
| Oblique cross range | Central crossbar in the same outline | Taller pale wall and green hips. It links the two rear fingers without covering the court | fixed: 22.0 m eave and a stepped green roof to 25.5 m |
| Two ends | Southern fingers of the same outline | Off-axis ends step around the second open court. The east end carries the high crown | fixed: 21.8 m west eave and 23.0 m east eave, with a 28.4 m high roof head |
| Yard outbuilding (1234, -2134) | h 4.3 m, OSM only, 12 m² | Tiny fixture in the open space west of the complex | differs: leave the existing small yard prop in place |

## 3. Facade

Read public fronts west to east, with returns away from the junction.
Street reference: refs/zabkowska_east/streetview/ and refs/zabkowska_east/photos/
The rhythms use one entry per opening or blind stair position. Read the upper storeys separately
from shop and passage openings. Trees and changes in setback hide some end bays.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| Ząbkowska west end | 6 | [1.3, 1, 1.45, 1, 0.95, 1.4, 1, 1.2] | Two tall projecting stacks, with shops and ochre piers below. |
| Ząbkowska centre and east | 6 | [1, 1.48, 1, 1.05, 1.48, 1, 1.12, 1.48, 1, 1, 0.9, 1.45, 1.1] | Four wider axes seen across h151 and the orbit, with a high near-street head. |
| West drive return | 6 | [1.4, 1, -0.8, 1.15, 1.4] | Balcony stack and a blind stair position beside the access road. |

## 4. Roof

The full east top shows both courts, the narrow roof link, the bent rear bar and the two higher end ranges. Break the green slopes at their mansard shoulders and add the near-street dormers seen in the strongest orbit and street views.

## 5. Colour and material

Wall #d0c7b8. Accent #988459 at shop piers and bay panels. Frames #e8e5d9.
Roof #688b76, with #526d62 at darker caps and #777377 on flat heads.
Use shared M_STONE for the mass and M_PANE for ordinary glazing. The warm shop display uses the closing M_PANE mode from kit_lobby.

## 6. Ground

Keep the drive between 18 and 22/24/26 and both courts open. Yard finder on projected
map geometry did not close the two large southern yards. Street photos identify the
permeable west access and recessed entries in the main slab. Use kit_gateway only at the
covered entry that leads into the site, with kit_shopfront for the retail bays.
Use generic Polish shop labels with English glosses in the data if signs are needed in phase 2.

## 7. Night and hours

Night check: no night photo (the searched night views show the works or the older block west of Brzeska), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Main street entry and back stair at the link | warm cream | all night | kit_stair_strip with glass_lantern |
| lobby | One shop near the Ząbkowska stop | subdued amber | dusk to closing | closing kit_lobby in one kit_shopfront |

By day and in rain: Late light warms the pale western return while the main street wall stays shaded. Wet pavement picks up the warm entrance and shop glass.

## 8. Detail level and budget

L2 triangle budget 2500. Phase 2 pre-build estimate 2453 triangles within the fixed phase 1 cap.
Use dress on street-level and identity bays, plain casements on repeated upper axes, and panes
on the rear. The massing allowance includes the dormers where visible, the fixed roof geometry and small light strips.

`python3 -I tools/facade_budget.py casement:114 casement_dressed:36 panes:97 loggia:12 balcony_run:10 oriel:4:4 shopfront:9 gateway:1 shade:16 stair_strip:2:6 --base=485 --budget=2500`

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street block | long slab with pitched stepped roof and a raised end | eave 21.2–22.2 m | Ząbkowska front | M_STONE plaster and green metal | long street edge |
| rear ranges | spine, oblique rear link and two fingers | eaves 21–23 m | rear courts | M_STONE plaster and green metal | stepped outline around both courts |
| street bays | kit_rhythm, kit_casements, kit_balcony_run and kit_loggia | per street rhythm | north front and west return | M_PANE and M_STONE | projecting residential bays |
| ground and night | kit_gateway, kit_shopfront, kit_stair_strip, kit_lobby | ground level and six upper rows | entrances, shop row and court | M_PANE (including the closing shop display) | passage and occupied retail base |
