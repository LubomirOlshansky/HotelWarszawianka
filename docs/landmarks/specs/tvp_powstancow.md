# Telewizja Polska, Plac Powstańców Warszawy 7

## 1. Identity

The former bank at the Moniuszki corner became a television building after its post-war
reconstruction. Look for the rounded cream corner, the square-facing rank of tall pilasters,
the upper floor behind a deep cornice and the small pyramidal skylight behind the street
parapet. The Moniuszki return continues west beside a low studio roof.
[TVP chronology](https://www.tvp.pl/62270212/kalendarium-TVP),
[site and historical photographs](https://fotopolska.eu/Warszawa/b31931,Telewizja_Polska_SA.html)

## 2. Massing

Use the named plot plus the attached Moniuszki 2/2A range at (−792, −137).
LoD2 puts both in one run centred at (−781.85, −149.89). Carry the range and
its lower hall as distinct volumes. The hotel to the north, the next ranges
toward Jasna and the square across the road have separate owners.
Local origin (−773.5, −135.2), with u east along Moniuszki (0.944, −0.330)
and v inland to the north (−0.330, −0.944).

3D check: refs/tvp_powstancow/3dtiles/tvp_powstancow_top.png 2026-12-01

Map survey used `python3 -I tools/massing_parts.py -850,-235,-725,-95 --heights`.
The supplied captures' SOURCES.md dates them 2026-12-03.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Telewizja Polska (−762, −157) | Named 37-corner 707 m² outline, 20.8 m tag, LoD2 roof about 28 m | Tall ground floor, arched first floor, three upper rows and an attic, roughly six office levels. The square frontage bows around the southeast corner | fixed: 23.4 m main body and a 27.2 m setback attic, keeping the rounded corner |
| Moniuszki return (−792, −137) | 730 m², h 24.1 m, separate mapped outline in the same LoD2 run. About 291 m² at 28 m | Continuation of the five full levels and attic along Moniuszki, with a change in the window grouping | fixed: keep a roughly 29 × 13 m high range at the main cornice and attic levels |
| Low studio behind the Moniuszki return | Same outline, 264 m² at 8 m and 79 m² at 10 m | Two-storey yard roof below the street wings, with a small raised roof monitor and open yard farther west and north | fixed: 8.2 m grey deck with a 1.8 m raised monitor |
| Pyramidal skylight | On the 28 m roof band | Single square hipped skylight near the south half of the square range, pale zinc and glazing | fixed: 8.6 m square and 2.8 m rise |
| Plant and vents | On the same roof band | One grey rectangular plant box behind the skylight and a smaller cluster near the hotel end | fixed: separate roof blocks rising 1.0–2.6 m from the deck |
| −792, −97 | 70 m blue tower, LoD2 up to 77 m | Tall flat glass slab across Moniuszki | not ours: existing `powstancow_blue` |
| −778, −188 | 66 m tower crown | Pale stepped Prudential crown | not ours: existing `hotel_warszawa` |
| −777, −187 | 56 m tower shaft | Tall pale shaft with vertical ribs | not ours: existing `hotel_warszawa` |
| −806, −125 | 227 m², 24.1 m, roof 23–28 m | Six-level continuation farther west with a change in the roof and party line | not ours: next Moniuszki range, in the Jasna-side LoD2 run |
| −808, −172 | 445 m², h 24.1 m, LoD2 bands 8 and 27 m | Low roof and upper wall across the yard toward the hotel | not ours: north side of the rear court |
| −767, −177 | 31 m², h 20.8 m | Hotel's short south shoulder beside the broadcaster | not ours: Prudential shoulder |
| −778, −202 | 38 m², h 20.8 m | Offset shoulder on the far side of the tall shaft | not ours: Prudential's north end |
| −801, −190 | 379 m², h 20.8 m, LoD2 26–28 m | Six-storey grey rear range north of the hotel court | not ours: hotel yard |
| −832, −159 | 1253 m², h 20.8 m, LoD2 23–28 m | Long pale Jasna-side range around the western yard | not ours: separate Jasna range and its photo front |
| −799, −196 | 103 m², h 17.5 m | Narrow strip along the hotel's north frontage | not ours: hotel edge |
| −803, −197 | 106 m², h 14.2 m | Narrow upper edge above the hotel's north frontage | not ours: hotel edge |
| −810, −172 | 426 m², h 7.6 m, LoD2 4–8 m | Lower roof under the hotel wings | not ours: hotel courtyard hall |
| −823, −158 | 274 m², h 7.6 m, LoD2 8–9 m | Dark inward row at the back of the Jasna block | not ours: west court |
| −770, −189 | 1 m², h 5.9 m | Small projection at the tower frontage | not ours: Prudential detail |
| −770, −190 | 17 m², h 5.9 m | Narrow portal projection below the tower | not ours: Prudential entrance |
| −771, −192 | 1 m², h 5.9 m | Another small projection at the hotel portal | not ours: Prudential detail |
| −775, −189 | 317 m², h 5.9 m, tall roof bands over it | Low base carrying the hotel tower | not ours: Prudential base |
| −725, −152 | 55 m², h 4.3 m | Low square-side structure | not ours: public space |
| −762, −120 | 5 m², h 4.3 m | Thin street-edge feature south of Moniuszki | not ours: across the street |
| −817, −155 | 7 m², h 4.3 m | Small projection above the yard roof | not ours: Jasna-side yard |
| −737, −181 | 56 m², h 4 m | Long low pavilion on the square | not ours: public space |
| Temporary cabins at the TV front | No matching permanent outlines | Red and grey cabins in the captured work site | differs: omit temporary construction cabins |

## 3. Facade

On the square, read the rounded corner as two narrow bays followed by
eight broad axes and a narrow terminal bay beside the hotel.
Use `kit_rhythm` with `[0.75, 0.75, 1, 1, 1, 1, 1, 1, 1, 1, 0.65]`.
The tall plinth holds recessed glazed bays and stone piers. Above it,
the first office row has stone arched heads, with three taller rows of
paired casements above. Set the smaller attic row behind the cornice.
Use `kit_tenement_window` with `Head.ARCH` for the dressed stone arches,
`kit_casements` with mullions for the upper rows, and `kit_lesenes` and
`kit_shade` at the pilasters and cornice. No balcony runs.

Moniuszki reads in groups from the square toward Jasna. Use
`[0.75, 1, 1, 1, 1, -0.4, 0.65, 1, 1, 1, 1, 1, 1]`, including the
narrow stair bay beside the seam. The bank end uses the taller
stone windows, and the return uses simpler paired sashes. Put a
`kit_gateway` at the larger street opening and short `kit_shopfront` runs
between the ground piers. Use simple aligned panes facing the rear court.
The 252° face and street photo 309709630566754 show the corner and ground
treatment. The hotel obscures the short north party wall.

## 4. Roof

The top view shows a broad charcoal deck over the street ranges.
The southeast half carries a pale 8.6 m square pyramidal skylight. One
rectangular plant house and a small cluster of vents sit behind it.
The rear hall reads as a much lower grey deck with a raised grey monitor.
Keep the stepped edge and the court open behind the hall.

## 5. Colour and material

Use warm ivory wall stone `#d0c3ae`, muted taupe base stone `#8c7b69`
and dark bronze-grey window frames `#494440`. The roof is charcoal
`#4f5053` with silver-grey skylight `#8b959a`. Use M_STONE for masonry and
roof, M_PANE for windows and M_PAVILION for lit entrance glass.

## 6. Ground

Keep the Moniuszki footpath open under the corner. The square entrance
has shallow steps and recessed glass between stone jambs. The roof
carries blue-white NOWA letters facing both streets. The invented
station name uses the shared serif capitals.

## 7. Night and hours

Night check: no night photo (the square-site images found in press searches could not be downloaded from their image hosts), family default

Family: office tower, neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | either side of the southeast parapet over Moniuszki and the square | cool blue-white | dusk to dawn | shared serif lettering in M_LAMP |
| lobby | recessed door along the square | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Low sun grazes the Moniuszki stone. At night in rain the cool letters and warm entrance stay visible above the dark pavement and the square's street-light pools.

## 8. Detail level and budget

L2 triangle budget 2400. The pre-build count is 2156, including the massing,
plain roof plant, and allowance for the cornice and generic sign.

```sh
python3 -I tools/facade_budget.py casement_dressed:98 tenement_window:10 panes:55 lesenes:1:27 shopfront:12 shade:20 gateway:3 --base=420 --budget=2400
```

Take the turntable and reference comparison for Phase 1, then day through
late-night driving closeups with the Phase 2 facade.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | rounded-corner prism and setback attic | 35 × 21 m, top 27.2 m | square and Moniuszki corner | M_STONE ivory | rounded corner and attic step |
| return | west street range and setback attic | 29 × 13 m, top 27.2 m | Moniuszki | M_STONE ivory | long connected frontage |
| hall | flat prism and monitor | 8.2 m deck, monitor to 10 m | behind the west return | M_STONE taupe and grey | lower yard roof |
| roof | pyramid and rectangular plant | 8.6 m square skylight | square-range roof, plants to the north | M_STONE charcoal and zinc | skylight above the bank |
| fronts | kit_casements, kit_tenement_window ARCH, kit_lesenes and kit_shade | six levels including base and attic | square and Moniuszki | M_STONE and M_PANE | arches, piers and paired windows |
| entrance | kit_gateway, kit_shopfront and kit_lobby | ground level | both street fronts, lobby on square | M_STONE and M_PAVILION | recessed entrance and tall bays |
