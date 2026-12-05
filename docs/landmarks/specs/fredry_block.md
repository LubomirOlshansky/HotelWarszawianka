# Fredry 6 and 8

## 1. Identity

Two adjoining 1896–97 former banks stand between the garden and the theatre annex.
Fredry 6 is the Wawelberg bank, with seven ornate bays, a rusticated arcade base,
stacked stone balconies at the ends and a grey metal roof. Fredry 8 is the
Dyskontowy bank, with six bays, simpler mouldings, paler upper walls and a tan
roof over a former banking hall. The 3D view shows a green-roofed open court
behind No. 6 and a lower glazed hall behind No. 8.

The modern white grid, curved glazed corner and large dark roof plant belong to
the Wierzbowa 3 theatre annex. The map labels that footprint Teatr Narodowy
near (−982, −950), which the brief excludes. Rezydencja Opera, the curved
park-end building, already has its own `niecala7` model.
[Both street facades](https://fotopolska.eu/1285215,foto.html),
[reconstructed Fredry 6](https://fotopolska.eu/338895,foto.html),
[Wierzbowa 3 from Plac Piłsudskiego](https://fotopolska.eu/2054278,foto.html),
[theatre building history](https://www.narodowy.pl/o_teatrze,siedziba.html)

## 2. Massing

Use the three unnamed baked OSM parts 6910, 6911 and 9824. Model their combined
footprint in a frame from (−964.7, −914.7) along Fredry toward the garden
(−0.316, 0.949). The street front runs 48 m and the longest rear range reaches
56 m from it. At the west boundary retain the open space between the theatre
annex and Rezydencja Opera. The claim covers the three LoD2 run centres and
stops at their property lines.

3D check: refs/fredry_block/3dtiles/fredry_block_top.png 2026-12-01

The requested check line uses the brief's date. The supplied capture manifest records 2026-12-05.
Surveyed with `python3 -I tools/massing_parts.py -1060,-960,-960,-860 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Fredry 6 street house | Part 6910, centre (−994, −911), 1015 m² total, h 14.2 m, LoD2 main band 22 m | Arched base, two tall window tiers and a shallow windowed attic under a grey metal roof with five lights | fixed with a 19.8 m cornice and a grey ridge at 22.9 m |
| Fredry 6 green court ranges | Part 6910 wraps a notch, LoD2 bands near 20–22 m | Stepped green roofs round three sides of a roughly 12 × 10 m open light court, with pale inner roof strips and a small glass hood | fixed with an open court, green decks and lighter inside eaves |
| Northwest rear range | West end of 6910, LoD2 high band 25 m | Grey, slightly higher transverse roof and visible end wall toward Niecała | match at about 24.5 m with a lower green range meeting it |
| Fredry 8 street house and return | Part 6911, centre (−995, −885), 628 m², h 14.2 m, LoD2 bands 20, 23 and 25 m | Four storeys with a tan-grey roof, a largely blind garden return and a dark crosswing at the park end | fixed with a 20.3 m cornice, roof to 24.5 m and 22.8 m rear cap |
| Fredry 8 banking hall | Part 9824, centre (−997, −891), 193 m², h 10.9 m, LoD2 bands 11 and 14 m | Recessed dark roof between the two banks with a broad rectangular lantern | match with a low hall and raised shallow glazed ridge |
| Wierzbowa 3, Scena przy Wierzbowej | Named Teatr Narodowy, part 6912 at (−982, −950), 2774 m², h 14.2 m, LoD2 runs around 21–25 m | White stone grid, rounded glass corner, green edge roof and large dark plant behind it | not ours per the brief's explicit exclusion of this named footprint |
| Rezydencja Opera | Part 5544 at (−1043, −892), 867 m², h 27.4 m, LoD2 31–33 m | Curved cream apartments with deep balcony stacks, terrace and grey crown | not ours, already modelled as `niecala7` |
| Niecała 5 parcel | Part 12205 at (−1022, −920), h 27.4 m, no substantial LoD2 coverage | Mostly open garden and access between the grey rear range and Rezydencja Opera in this capture | not ours, preserve the existing map parcel and photo-front site |

## 3. Facade

Fredry 6 has seven street axes `[1.12, 1, 1, 1, 1, 1, 1.12]` from the theatre
seam toward the garden. Put the arch base under two tall rows with alternating
hoods and pediments, then short paired attic windows below a heavy cornice.
Stack the stone balconies on the end axes at the two piano-nobile levels.
Use vertical piers to mark the end bays and a darker rusticated base.

Fredry 8 has six street axes `[1.06, 1, 1, 1, 1, 1.08]` with shorter top
casements, window hoods over the first upper row and flatter lintels over the
second. Use the central arched door and the narrow entry on the party-line
bay. A single dark-railed stone balcony marks that party-line axis.
The park return is largely blank, with small irregular groups of rear windows.
Courtyard walls use bare panes in narrow vertical groups.

## 4. Roof

Use the five-light silvery street mansard at No. 6 from the top capture.
Use green metal around the open U-shaped court with lighter coping, a small
glazed hood and three chimney stacks. The rear grey transverse deck has two
low mechanical housings. No. 8 has a warm-grey shallow hipped roof with small
vents and chimneys, a darker rear roof and a broad blue-grey glass hipped
lantern recessed over the former hall.

## 5. Colour and material

No. 6 uses pale limestone `#d4c8b3`, deeper ochre-grey masonry dressings
`#9b8972` and dark weathered frames `#51483e`. No. 8 uses cream plaster
`#e4dcc9`, warm-grey sandstone `#a99a81` and light painted frames
`#f2ede0`. The grey, tan and muted green roof colours are retained with the
shared M_STONE and M_PANE materials. Entrances use the existing M_PAVILION
material.

## 6. Ground

Keep the park wall, the street plinth and the two entrances on the mapped
front. The arched openings and shadows sit within the existing building line.
Use wall collision around the ranges and keep the open court clear.

## 7. Night and hours

Night check: no night photo (address and venue searches produced usable daylight views only), family default

Family: office tower, residential grid

Profile: office_rows for Fredry 6 and its rear ranges, flats_warm for Fredry 8

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Fredry 6 arch near the party line | warm neutral | dusk to dawn | kit_lobby |
| stairwells | Fredry 8 party-line entrance axis | warm cream | evening, fewer panes late | kit_stair_strip |

By day and in rain: Low sun picks out the limestone piers and the west ranges.
Wet Fredry catches a small warm patch at the No. 6 door, with upper office
windows thinning late and a few scattered lights at No. 8.

## 8. Detail level and budget

L2 triangle budget 2990 for the three mapped shells and two street facades.
Pre-build estimate 2766 triangles including roofs, cornices and entrance
lighting in the massing allowance.

```sh
python3 -I tools/facade_budget.py tenement_window:47 casement_dressed:55 panes:114 balcony_run:8 gateway:3 lesenes:1:20 shade:21 --base=660 --budget=2990
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| fredry6 | stone shell, stepped grey roof | 25 × 15 m street range | north half of Fredry facade | M_STONE grey zinc | Seven bays and five skylights |
| court | U-plan shell, flat decks | about 12 × 10 m clear opening | behind No. 6 | M_STONE patina green | Open light court |
| rear | shallow grey deck and plant | 9 × 23 m, top 24.5 m | towards Niecała | M_STONE grey | Taller cross range |
| fredry8 | cream shell, shallow hip | 23 × 15 m street range | garden half of Fredry facade | M_STONE tan roof | Six bays and largely blind side wall |
| hall | lowered prism and glazed lantern | 193 m² mapped hall range | behind No. 8 | M_STONE and M_PANE | Recessed banking hall skylight |
| fronts | kit_tenement_window, kit_casements, kit_lesenes and kit_balcony_run | thirteen axes in total | on Fredry | M_STONE and M_PANE | Stone orders, contrasting frames and balconies |
| entrances | kit_gateway, kit_lobby and kit_stair_strip | two ground-floor axes | near the shared party line | M_STONE, M_PANE and M_PAVILION | Arched entrances and warm interior lighting |
