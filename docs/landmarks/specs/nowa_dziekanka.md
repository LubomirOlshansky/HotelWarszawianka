# Nowa Dziekanka

## 1. Identity

The student residence at Krakowskie Przedmieście 58/60 and Bednarska 29/31 has a long, pale and salmon street range under a muted green hip roof. Its flat-roofed wing turns behind the old inn, leaving the paved court open to the east. The north end meets the smaller houses on the downhill Bednarska frontage. [Warsaw municipal heritage register](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=181)

## 2. Massing

3D check: refs/nowa_dziekanka/3dtiles/nowa_dziekanka_top.png 2026-12-01

The reference manifest dates the capture to 2026-12-03. Use the named 26-corner polygon for ownership. For the model, straighten the small gaps in its long street edge. The local frame starts at the north street corner (−628.1, −1175.9) and points south along (0.3811, 0.9245). Heights use the upper street grade. The residence shows three rows at 3.2 m nominal, with a high principal floor, a visible cellar base, and a tall parapet and eave zone. The LoD2 boundary vertices support the taller measured envelope.

Map survey: `python3 -I tools/massing_parts.py -635,-1190,-551,-1118 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nowa Dziekanka street range | Named 26-corner outline, 46 × 58 m, 1255 m², tagged 10.9 m. LoD2 bands near 17 and 19 m | Approximately 59 × 15 m, three visible residential rows above the cellar. Low green-grey hip with a long straight ridge and shallow hip ends. The west front is continuous | fixed: set eave to 16.0 m and ridge to 19.9 m above the street |
| South court wing | Broad east arm of the same polygon | Three principal rows on the courtyard elevation with more base exposed downslope. Flat blue-grey membrane, with a rectangular notch on its north side and a light parapet | fixed: retain the footprint step and cap the wing just below the hip eave, with a parapet to 16.0 m |
| North party-wall spur | 8.7 × 4.3 m projection from the courtyard side of the mapped range | Small low connection tight to the Bednarska house, largely hidden behind its terracotta roof | differs: keep the mapped connection under a low plain cap; the joint is obscured |
| Bednarska house at −598, −1181 | Seven corners, h 14.2 m, 349 m². LoD2 14–19 m | Pink house with pitched terracotta and dormers, enclosing the north edge of the court | not ours: street block `137087743` |
| Bednarska house at −573, −1185 | Fifteen corners, h 14.2 m, 294 m². LoD2 14–16 m | Pale house with a grey pitched roof beside the pink house | not ours: street block `137087748` |
| Dziekanka and the seminary | Named inn to the south, seminary complex southeast | Taller salmon gable, lower clay court wings and separate grey seminary roofs beyond | not ours: the inn has its own site and the city supplies the seminary |
| Pavilion and garden | Pavilion around −637, −1149, h 4.3 m. Detached block farther east | Low red pavilion across the street and a curved pale building below the court | not ours: city buildings, with the court and its garden left open |

The full model supersedes photo front `b1458` and the LoD2 and OSM shell of the named plot. The LoD2 run's bounds centre lies in the open court near (−596.36, −1151.55). A 2 × 2 m ownership zone around that point claims the old run without adding geometry.

## 3. Facade

Read the 2026-05-20 Mapillary street photos in `refs/nowa_dziekanka/photos/` with the west oblique `nowa_dziekanka_h060.png`. From Bednarska to the inn, use the west-front `kit_rhythm` list `[1.7, 1, 1, 1, 1, 1, 1, 1.25, 1, 1, 1, 1, 1, 1, 1.7]`. The two wider end groups have broad lower principal-floor windows within blind end panels above. Put the dark rectangular passage at the wider middle bay. Use a tall principal row of `kit_casements` with `Bars.CROSS`, a shorter attic row, and narrower base windows between salmon fields. Run `kit_shade` under the cornice and taller stone bands and use lean `kit_lesenes` to pick out the light divisions. Keep the visible iron grilles over the lower windows as simple dark bars.

Bednarska end: `[1.2, 1, 1, 1.2]`. Use three tiers, with low panes where the falling grade reveals the cellar. The courtyard wing's east return has three exposed axes `[1, 1.15, 1]`. The south end is largely blind toward the old inn. Court windows use simple aligned panes across the main range and flat wing, with the lit stair tucked into the wing's first return. The narrow base windows and bronze grilles follow the May 2026 photographs.

## 4. Roof

`refs/nowa_dziekanka/3dtiles/nowa_dziekanka_top.png` shows the long, four-sided green-grey hip, five small dark vents on the street slope, and pale stacks on the courtyard slope. The south wing has a stepped dark deck with scattered pale vents, including a pair near its free end. The model keeps the small vents low on both roof types and the court open.

## 5. Colour and material

Use limestone plaster `#d8cdb6` for the main range and a paler version on the flat wing. Use salmon `#ba7775` for the recessed base and attic fields and warm ivory `#f6efe0` for window frames. The low wing's shaded base takes the same salmon accent. Roofs are green-grey metal `#717970` and blue-grey membrane `#535964`. Walls and roof share M_STONE. Use M_PANE for windows and M_PAVILION for lit entry glass where visible.

## 6. Ground

Use the mapped street line for collision, including the setback on the courtyard wing. The rectangular main passage sits under a shallow projection in the west front. Keep the kerb, forecourt and courtyard at map grade. Use dark bronze for basement grilles and the entrance leaf.

## 7. Night and hours

Night check: no night photo (the name and Bednarska address searches produced daylight or unrelated street views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | courtyard-facing core at the elbow of the flat wing | muted warm white | all night | kit_stair_strip |
| lobby | overlight at the main street passage | warm amber | dusk to dawn | kit_crown_band with M_PAVILION |

By day and in rain: Low western sun warms the stone and salmon recesses. Wet cobbles pick up a small amber entry reflection below the darker upper windows.

## 8. Detail level and budget

L2 triangle budget 1300. The pre-build plan estimated 1106 triangles with an allowance for the massing and roof. Review the top and orbits first, then use the day, dusk, night and late facade sheet.

```sh
python3 -I tools/facade_budget.py casement_dressed:48 shopfront:2 gateway:1 lesenes:3:15 panes:51 shade:7 chimney:6 --base=220 --budget=1300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | long prism and low hip | about 59 × 15 m, ridge 19.9 m | along Krakowskie | M_STONE limestone and green-grey metal | Long eave and shallow hip |
| wing | stepped flat prism and parapet | about 30 × 13–21 m, parapet 16.0 m | south of open court | M_STONE pale plaster and dark membrane | Setback and flat roof |
| spur | small flat connecting prism | 8.7 × 4.3 m | north court party wall | M_STONE plaster and dark cap | Junction with Bednarska houses |
| street | grouped casements, light divisions and shade | 15 west axes and four end bays | long west front and Bednarska | M_STONE plaster and M_PANE | Tall middle row and salmon fields |
| base | gateway, glazed overlight and bronze grille rows | one passage and narrow cellar openings | ground floor toward the street | M_STONE, M_PANE and M_PAVILION | Dark entrance above the stone plinth |
