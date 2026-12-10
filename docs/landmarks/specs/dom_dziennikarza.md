# Dom Dziennikarza

## 1. Identity

The press house at Foksal 3/5 has a salmon-pink postwar shell, a shallow grey roof that turns around an L, a pale setback room above the narrow wing and a low garden veranda. The current shape dates to the postwar rebuild of the Wołowski palace. [Muzeum Warszawy](https://kolekcje.muzeumwarszawy.pl/pl/obiekty/17302/) · [Garden venue at Foksal 3/5](https://www.villafoksal.pl/villa-foksal/)

## 2. Massing

3D check: refs/dom_dziennikarza/3dtiles/dom_dziennikarza_top.png 2026-12-01

The supplied capture log dates the images to 2026-12-05. Survey `python3 -I tools/massing_parts.py -63,-27,-19,30 --heights`. The local origin is the northwest corner at (−53, −8.2), with the front axis along (0.940, −0.342). Keep the southeast notch and the service gap behind the house.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dom Dziennikarza main L at −38, 4 | h 17.5 m, 10 corners, about 24 × 34 m, 692 m². LoD2 run at −38.09, 3.90 with roof bands near 17 and 20 m | Broad Foksal wing and a narrower garden return. Three clear tall rows and a partly hidden lower level, equivalent to four office storeys at 3.7 m plus raised base. Low cool-grey deck with a slim edge | match: use the mapped L and put the main deck at 16.6 m |
| Pale upper room | Part of the same LoD2 run, upper band over 279 m² | A roughly 13 × 21 m flat-topped room on the south leg. It leaves a wide L of exposed membrane to the north and west | fixed: separate the upper room at 20.3 m |
| Roof plant | No separate mapped parts | Three larger curb-like units and smaller vents on the upper room. A small light pair sits on the lower deck | fixed: group them into low boxes with darker grey lids |
| West veranda at −52, 0 | Unnamed 12 × 4 m, 48 m², h 7.6 m. Separate LoD2 run at −51.59, 0.80 | Single tall garden room on the western wall. Its dark muted lid is about a storey below the wall's first high windows | fixed: replace the mapped and LoD2 veranda with a 5.0 m garden room |
| White garden pavilion west of the veranda | No separate outline or LoD2 run in the survey | Low one-storey event enclosure with a pale, shallow pitched cover. It reaches farther west than the veranda | fixed: add the enclosure as a roughly 13 × 15 m body with low ivory roof to 4.7 m |
| Garage at −26, 26 | Unnamed 9 corners, 59 m², h 4.3 m. LoD2 roof about 6 m | Low grey service roof across the rear gap | not ours: separate rear garage |
| Southern range at −42, 33 | Adjacent just beyond the survey box, h 7.6 m, LoD2 6–10 m | Long low roof south of the narrow wing, across a service gap | not ours: separate southern range |
| East small buildings and northern palace grounds | Separate mapped outlines toward Pałac Zamoyskich | Separate courtyard roofs, trees and grounds on the other side of the access | not ours: retain the neighbouring roofs and palace precinct |

## 3. Facade

The Foksal elevation reads as a pale central entrance axis and paired punched openings in the pink wall. The five visible axes use `[1, 1, 1.35, 1, 1]`. The garden face has three tall-opening axes above the veranda and four compact axes along the southern leg, `[1, 1, 1, -0.7, 1, 1, 1, 1]`. The two east planes have `[1, 1, 1, 1, -0.55]` and `[1, 1, 1, 1]`. The south end also has `[1, 1, 1, 1]`. The lowest row and one north corner are partly tree-screened. Four rows, small attic sashes, pale upper surrounds on Foksal and the garden face, and narrower mullions on the returns fit the budget. The veranda uses four glazed fields along the garden and two at each exposed end. Narrow seams break up the pavilion canvas below a shallow eaves shadow. The west and south axes come from the 3D faces and orbits. Street photos show the recessed approach through trees.

## 4. Roof

In `refs/dom_dziennikarza/3dtiles/dom_dziennikarza_top.png` the main roof is a cool grey membrane with a low perimeter rim. The pale setback room is biased to the south and east, with three larger dark hoods along the eastern half and smaller light vents clustered toward the centre and west. The west veranda roof is darker and flat. The adjoining white canopy has a very shallow ridge.

## 5. Colour and material

Wall dusty salmon `#b88d80`, accent pale stone `#e3d5be`, frames warm white `#f1eee7`. Use cool grey membrane `#777c86`, pale upper walls `#d5d4cb` and darker veranda cover `#666268`. Use M_STONE for the masses and M_PANE or M_PAVILION for glazing.

## 6. Ground

Keep the north entrance on its short approach from Foksal and the pale garden enclosure linked to the west veranda. Preserve the narrow service gap at the south end. The bilingual venue card uses the place name.

## 7. Night and hours

Night check: no night photo (the identified entrance image was inaccessible and the available street-night frame does not resolve the house), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Foksal entrance | warm ivory | all night | kit_lobby |
| lobby | west garden room | subdued amber | dusk to 23:00 target | kit_lobby with closing profile |

Closing glazing follows the shared home-pane schedule and is dark in the 01:00–05:00 phase. An exact 23:00 cutoff needs a separate clock control.

By day and in rain: Low west sun warms the pink garden return. A wet entrance path picks up a small warm reflection under the doorway.

## 8. Detail level and budget

L2 triangle budget 1400, planned at 1244. Review the top, three-quarter views and the roof of the west addition before a facade pass.

```sh
python3 -I tools/facade_budget.py casement_dressed:67 panes:36 ribbon:3:4 canopy:1 shade:9 --base=300 --budget=1400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | L prism and flat deck | 24 × 34 m, 16.6 m high | mapped outline | M_STONE salmon and grey | press house silhouette and southeast notch |
| attic | setback prism and low boxes | 13 × 21 m, 3.7 m high, plant to about 21 m | southern leg | M_STONE pale plaster and membrane | broad exposed roof around pale upper room |
| veranda | low prism and closing kit_lobby fields | 12 × 4 m, 5.0 m high | west wall | M_STONE, M_PANE | original garden return |
| pavilion | shallow gabled enclosure, kit_lesenes and kit_shade | 13 × 15 m, 4.7 m ridge | west of veranda | M_STONE ivory | low white shape among trees |
| facade | kit_rhythm, kit_casements, kit_panes and kit_shade | four ranks with short upper openings | street and returns | M_STONE and M_PANE | pale surrounds against pink |
| entry | kit_canopy and kit_lobby | one recessed entrance | Foksal side | M_PAVILION and M_STONE | small warm ground-level focus |
