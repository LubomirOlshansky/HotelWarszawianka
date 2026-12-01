# Ministerstwo Funduszy i Polityki Regionalnej

## 1. Identity

The 1950s ministry building at Wspólna 2/4 has a long pale grey-white stone front with four shallow projections, a colonnade at the foot of the recessed sections, and a pale flat roof around three open courts. The two interior crosswings are different heights. The building fronts Wspólna and Żurawia and belongs to the listed Dzielnica Ministerstw ensemble. [Ministry building description, § V](https://www.gov.pl/attachment/14fd5d6d-f615-4de3-bd85-98162b06d395#page=12)

## 2. Massing

Use the named `centrum.json` outline. Start at its northwest corner near (−341.3, 558.4), with the Żurawia axis running along (0.9511, −0.3090). The main wall runs are about 107 × 61 m. The outline encloses the courts and includes small wall mouldings. Simplify those mouldings and keep the four 9–10 m projections that advance 3.2–3.4 m toward Wspólna. Heights below are relative to the lowest game terrain at the perimeter. The visible base follows the street grade.

3D check: refs/min_funduszy/3dtiles/min_funduszy_top.png 2026-12-01

Map measurements use `python3 -I tools/massing_parts.py -342,526,-222,616 --heights` and a wider survey `-370,499,-194,644 --heights` for the neighbours. The main LoD2 run is centred at (−281.96, 570.99).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wspólna range and four projections | South side of the 133-corner, 6,297 m² named outline. OSM h 20.8 m. LoD2 has roof bands at 26 m and 28 m above its lowest vertex | Colonnade-height base, one tall row above it, three regular rows and a short top row. Four full-height projections on one roof line | fixed at 25.7 m to the pale deck, following the four main footprint steps |
| Żurawia range | North side of the same outline and LoD2 run | Straight six-level street wall with shallow pier breaks and a setback on the flat deck | fixed with a 25.7 m deck and a set-back roof band to 27.0 m |
| East and west end ranges | Short ends of the same run | Five upper rows above the ground level, the ends close the three-court block at the same cornice | match with end decks at 25.7 m and the 27.0 m setback band continuing around the perimeter |
| Three light courts | The OSM outline fills them. LoD2 has three voids | Three deep, rectangular open courts. West is the narrowest. Middle has a shallow extension of the north wall | fixed with clear openings about 17.4 × 30.7 m, 19.8 × 28.7 m and 19.6 × 30.7 m |
| West crosswing | LoD2 roof near 35.6 m absolute, about 12 × 30 m | Broad pale flat deck level with the high roof band and a regular inner wall | match at 27.1 m, about 1.4 m above the surrounding low deck |
| East crosswing | LoD2 roof near 30.7 m absolute and a narrow central rise to about 34.5 m | Lower five-level link with two light flat strips around a narrow raised spine | fixed with a 22.2 m deck and a shallow sloping spine to 26.0 m |
| Roof plant and perimeter band | LoD2 perimeter band near 35.5 m absolute. Small high readings extend toward 38 m | Narrow continuous raised rectangle, short housings by the courts and the largest cluster along the south rim of the middle court | fixed with a 1.3 m setback band, grouped plant to 29.1 m and a short north roof hatch |
| North government part at −327, 506 | h 24.1 m, LoD2 25–32 m bands | Multi-height run across Żurawia | not ours, separate north frontage |
| Northeast apartment part at −198, 533 | h 14.2 m, LoD2 14–16 m bands | Red-roof L-shaped building in the gap toward Plac Trzech Krzyży | not ours, separate pitched roof |
| East link at −220, 574 | h 7.6 m, min height 4.0 m, 31 m², no matching LoD2 roof | Low raised connection in the narrow east gap, partly hidden in the obliques | not ours, kept as a separate mapped part |
| Small east parts at −195, 565, −205, 611 and −204, 615 | Three separate 4.3 m tags with no LoD2 coverage | Small features around the east neighbour's courts | not ours, outside the named outline |
| West and southeast blocks | LoD2 runs at (−379.96, 612.25) and (−175.83, 612.46) | West has a red-edged roof and the east has a grey roof around a red courtyard | not ours, Ministerstwo Aktywów Państwowych and the separate eastern street block |

## 3. Facade

On Wspólna, run `kit_rhythm` separately across each of the seven visible groups. At the clear west end, the street photo shows five narrow slots on the 9–10 m projection and five broad bays with more stone between them in the first 22 m recessed field. Repeat `[1, 1, 1, 1, 1]` across the four projections and three recessed fields, using the measured widths of each. Split the tall first-row openings with a central stone mullion where it reads. Set the doors behind the middle colonnade and use small ground-floor slots in the projections. [Southwest street photograph, 2022-11-08](https://www.mapillary.com/app/?pKey=2308802149298528)

On Żurawia the working rhythm from the upper rows and mapped pier breaks, from west to east, is four compact openings alternating with longer fields of six. Use `[1, 1, 1, 1]` and `[1, 1, 1, 1, 1, 1]` within those groups. The westbound street photo confirms the small ground-level windows with taller paired windows one level up. The narrow end fronts read as a compact four-bay end group on either side of a longer bank of approximately fourteen (`[1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1]`). The north street photos are heavily foreshortened and the west wall was under sheeting in 2022. Use the orbit views for the returns and confirm the longer banks where the street evidence allows. [Żurawia street photograph, 2022-11-08](https://www.mapillary.com/app/?pKey=450261240590098)

Above the darker base use a taller first glazed row and three squarer rows. The light casements and shaded heads and jambs give the openings their depth at game scale. Use `Bars.MULLION` in the first Wspólna row, with darker surrounds over the three recessed arcade fields. Use `Bars.NONE` on the repeated upper openings. Separate short `kit_panes` leave masonry between the attic lights below the projecting grey eave. `kit_lesenes` mark the divisions along Żurawia, and `kit_shade` picks out the horizontal courses. Use plain `kit_panes` on the upper court walls. There are no balcony stacks in the views.

## 4. Roof

The north-up `min_funduszy_top.png` shows cool pale flat decks, with a rectangular raised band inset about 4.5–5.5 m from the main perimeter. It encloses plainer deck shoulders at the court rims. Keep the west crosswing broad and flat and let the lower east roof read as two flat fields beside its low, narrow spine. The largest plant cluster follows the south edge of the middle and east courts. A short hatch and a few low boxes are visible on the north range and west bridge. Group the small roof hardware by footprint.

## 5. Colour and material

Use pale cool stone `#cfd2d2` for the walls, medium grey `#959b9d` at the base and in the recesses, and warm off-white `#e8e7df` for the sashes over blue-grey glazing `#667780`. Use a lighter tint of the stone in the courts. Use `M_STONE` for the shell and cool silver-grey `#bcc2c5` roof. Lighten the raised band and west crosswing and use a darker membrane on the east crosswing. Use `M_PANE` for windows and `M_PAVILION` at the entrance.

## 6. Ground

Keep the brick-paved approach and the trees of the Wspólna forecourt in the city treatment. Set each arcade backing 1.65 m behind the square stone piers. Three glazed door bays and a shallow threshold sit behind the middle run. The north entrance opens onto Żurawia. [Ministry accessibility statement](https://www.gov.pl/web/fundusze-regiony/deklaracja-dostepnosci-ministerstwa-funduszy-i-polityki-regionalnej)

## 7. Night and hours

Night check: no night photo (downloaded Mapillary views are daylight and ministry and address searches found no matching night view), family default

Family: floodlit stone

Profile: office_rows (F, 1 Dec: office windows light by the hour like an office, not only the entrance)

Office windows light floor by floor in the evening and thin out late (office_rows); a low cleaners' floor stays lit. The basement slots and secondary arcade glazing stay dark through the night. The entrance wash and its three glazed doors light the middle Wspólna arcade.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Wspólna entrance range and the nearest ground-floor piers | soft warm cream | all night | kit_flood(FLOOD_CREAM) |
| lobby | main doors behind the middle Wspólna colonnade | warm neutral | all night | kit_lobby |

By day and in rain: Low western sun warms the Wspólna projections and the west end. Upper glass picks up the cooler sky. Wet brick catches a small warm reflection in front of the main doors.

## 8. Detail level and budget

L2 triangle budget 4400, set before modelling from the 4114-triangle plan. The clearer Wspólna photo moved the phase 1 facade estimate to 4302. The build estimate below reserves for the recessed arcades, 452 casements, separate attic lights and the courtyard panes within the same cap. The L2 exception covers four full exterior fronts and twelve courtyard faces around two crosswings. Review the massing in a turntable and top comparison before the day, dusk and night facade sheets.

```sh
python3 -I tools/facade_budget.py casement:452 panes:420 arcade:1:10 lesenes:1:15 shade:60 gateway:1 --base=620 --budget=4400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| outer | stepped shell and flat deck | 107 × 61 m, to 25.7 m | named footprint | M_STONE pale grey stone and silver-grey deck | Four Wspólna projections and the straight Żurawia wall |
| courts | three open rectangular wells | about 17–20 × 29–31 m each | inside the perimeter | M_STONE pale stone | Deep open voids |
| west_bridge | flat crosswing | 12 × 30.7 m, to 27.1 m | west and middle court divide | M_STONE stone and pale membrane | Broad high crosswing |
| east_bridge | flat crosswing and shallow sloped spine | 12.7 × 30.7 m, 22.2 m deck | middle and east court divide | M_STONE stone and grey membrane | Lower crosswing with a raised strip |
| roof | raised band, hatch and housings | band to 27.0 m, plant to 29.1 m | inset edge and around court rims | M_STONE pale and cool greys | Layered roof plan |
| fronts | kit_casements, kit_panes, kit_lesenes, kit_shade and kit_ledge_ring | five upper rows over the base | four exterior faces | M_STONE and M_PANE | Repeated stone fields and compact top lights |
| court_windows | kit_panes | three or four upper rows | court walls and wing flanks | M_PANE | Plainer inner elevations |
| entry | kit_wall, kit_lobby and kit_flood | three recessed five-opening runs and central entrance | Wspólna frontage | M_STONE and M_PAVILION | Square piers and warm doors |
| side_base | kit_arcade and kit_gateway | ten bays on the east and one doorway on the north | east side and Żurawia | M_STONE and M_PANE | Secondary entrances and shadowed east base |
