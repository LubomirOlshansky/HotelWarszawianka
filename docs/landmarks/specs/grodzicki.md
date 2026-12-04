# Kamienica Grodzickiego

## 1. Identity

Henryk Marconi's 1851–52 house at Krakowskie Przedmieście 7 has a long sandstone frontage, repeated stone window heads between narrow pilasters, a central arched gateway below an iron balcony, and a charcoal hip behind a pale roof edge. On the west side two groups of dormers flank a projecting courtyard centre. [Hereditas inventory and photo survey](https://lapidarium.fundacja-hereditas.pl/index.php/2021/08/28/kamienica-ul-krakowskie-przedmiescie-7/), [Warsaw State Archives](https://warszawa.ap.gov.pl/wp-content/uploads/2021/07/KrakowskiePrzedmiescie.pdf#page=11)

## 2. Massing

Use the named outline. Start at the north end of the Krakowskie face (−523.8, −699.6), then run 51.9 m south-southeast along (0.3369, 0.9415). The courtyard depth is about 15.3 m, with a 1.65 m centre projection between 19.85 and 32.7 m along the street. The north end splays 1.45 m toward the courtyard. The straight street facade abuts the pale building at the south end.

3D check: refs/grodzicki/3dtiles/grodzicki_top.png 2026-12-01

Map measurements use `python3 -I tools/massing_parts.py -548,-709,-499,-632 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street range | Named 12-corner shell, 53 × 17 m, 817 m², h 14.2 m. LoD2 roof bands about 17–18 m | Tall base and two upper rows on Krakowskie. Three residential levels × 3.2 m give 9.6 m before allowances for the tall retail base, tall upper rows and parapet. Long dark grey hip set behind the east and north edges, with a clipped north corner | fixed: 14.5 m main eave, 15.0 m street roof edge and 18.0 m ridge |
| Rear centre | 1.65 m projection within the named shell | Three storeys and a short fourth row under a wide shallow grey roof, with a lower ridge running across the main roof axis | fixed: lift the centre to a 16.0 m west eave and tie its roof into the main pitch |
| Rear attic shoulders | Same named outline, with no individual dormer parts | Two groups of small grey projecting dormer roofs on the courtyard slope, about five each. Clear street-facing pitch | fixed: carry ten lean dormer forms in two groups on the west slope |
| South block at −540, −635 | Separate 79 × 20 m OSM outline, h 14.2 m, LoD2 bands at 16 and 19 m | L-shaped pale-roofed wing abuts the south end and continues behind the courtyard | not ours: separate southern building |
| Low part at −503, −634 | Separate 53 m² outline, h 4.3 m, low LoD2 coverage | Low street-edge part south of the party wall | not ours: beyond the south block |
| Northern street block across the gap | Beyond the survey box, centre near −592, −704, its own flat LoD2 roof | Grey flat roof and tall square end beyond the narrow side lane | not ours: across the northern gap |

Replace photo front `b7088`. The site replaces the Grodzicki LoD2 run and its generic Krakowskie roof dress.

## 3. Facade

Count 19 axes across the two upper rows on Krakowskie, including the narrow flanks of the wider end bays. From north to south use `kit_rhythm` with
`[0.72, 1.16, 0.72, 1, 1, 1, 1, 1, 1.08, 1.16, 1.08, 1, 1, 1, 1, 1, 0.72, 1.16, 0.72]`.
Use stone-headed `kit_tenement_window` with ivory `Bars.CROSS` frames on both upper rows. The window heads are deeper on the first floor. A continuous cornice and shade line run over the upper row. The iron balcony spans the central three bays over the arched gate, with shorter runs in the outer triplets. Keep the ground level dark behind its stone posts, with a dozen shop bays or doors and a taller arched centre.

Use five axes on the exposed north return, `[0.78, 1, 1, 1, 0.78]`, and plainer heads. The south end is a party wall. The courtyard sides use simple even casements or panes, with two dormer groups framing the centre's short fourth row.

## 4. Roof

The north-up `refs/grodzicki/3dtiles/grodzicki_top.png` shows a charcoal blue-grey standing-seam roof with a long ridge and hips at both ends. Keep the east slope broad and plain behind a shallow pale edge. The centre projection interrupts the west slope with its own cap. The west dormers sit in two short runs of about five each. Group six prominent chimney boxes or vents around the ridge and slopes in Phase 2.

## 5. Colour and material

Use pale tan wall `#ba9d86`, brown-grey sandstone accent `#786457` and warm ivory frame `#ece8df` from the street photographs. Use M_STONE on the walls, stone heads, iron balcony and charcoal roof `#555966`. The courtyard cap uses grey `#60636d`. Use M_PANE on sash glass and M_PAVILION on the lit shop glazing.

## 6. Ground

A tall arched entrance opens under the middle balcony. Keep the shop thresholds flush with the street and leave the existing shelter, lamps and paving clear. Use perimeter collisions and keep the narrow north lane passable.

## 7. Night and hours

Night check: no night photo (the site-name searches and facing panoramas yielded daylight facade evidence), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed shop glazing left and right of the main gate | warm white | dusk through the evening, dark late | kit_lobby with closes enabled |
| stairwells | short row of courtyard stair panes above the passage | muted amber | all night | kit_stair_strip |

By day and in rain: Low east sun picks out the window heads, iron balconies and upper stone. Warm shop rectangles reflect on the wet pedestrian edge in the evening, with fewer warm upper windows late.

## 8. Detail level and budget

L2 triangle budget 2000. The pre-build estimate is 1809 triangles. The base allowance covers the shell, hipped roofs, dormer volumes, parapet, stone bands and light rows. Phase 1 checks the top views and silhouettes. Phase 2 checks the street and courtyard details by day, at dusk and after dark.

```sh
python3 -I tools/facade_budget.py tenement_window:38 casement_dressed:10 shopfront:12 gateway:1 balcony_run:3 lesenes:1:24 panes:36 shade:10 chimney:6 --base=525 --budget=2000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street shell | splayed prism | 51.9 × 15.3 m, 14.5 m eave | Krakowskie Przedmieście | M_STONE | long three-storey street wall |
| courtyard centre | shallow projecting block with raised roof | 12.85 m wide, 1.65 m projection | west elevation | M_STONE | taller centre between lower attic shoulders |
| roof | low hips, ten dormer shells and pale roof edge | 18.0 m main ridge | dark east pitch and dormered west pitch | M_STONE | charcoal ridge and pale edge |
| street bays | stone-headed casements, lesenes and shade | two rows over 19 axes | Krakowskie | M_STONE and M_PANE | Italianate upper storeys |
| ground bays | arch, shopfronts and three balcony runs | twelve shop bays plus central gate | Krakowskie | M_STONE and M_PAVILION | shadowed shop base and main arch |
| courtyard lights | panes in stair bay | three levels over passage | west centre | M_PANE | quiet late-night rear face |
