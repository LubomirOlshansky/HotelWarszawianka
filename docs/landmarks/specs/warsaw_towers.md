# Warsaw Towers

## 1. Identity

Sienna 39 is a 16-level office building with a bowed silver shaft, a recessed
transfer level on columns, a red-brown podium and two lower arms behind the
shaft. Three pale raised roof forms pick out the shaft and the rear arms.
[CA Immo building profile](https://www.caimmo.com/en/portfolio/project/warsaw-towers-1/)

## 2. Massing

Use the named OSM ring at x −1499, z 257 to replace this plot. Work from
(−1535.3, 241.0) along local u = (0.940, −0.342), with v perpendicular toward
the south. The orthogonal podium is about 50 × 51 m including the west
terrace. The shaft is about 27 × 59 m including its projecting end cores.
Heights are metres over the local base. The date on the check line is the
date requested for this lane. The source manifest records the supplied set on December 5.

3D check: refs/warsaw_towers/3dtiles/warsaw_towers_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -1557,206,-1444,311 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Podium at −1506, 259 | h 19 m, 51 × 50 m, 2505 m², LoD2 sees the whole height stack | Five levels × 3.7 m on the street, warm brown walls, flat grey top. Lower terrace west of shaft | match: main podium top at 18.5 m and the rear terrace remains open above it |
| U-shaped upper podium at −1504, 258 | h 26 m from 19 m, 51 × 44 m, LoD2 at about 28, 31 and 34 m | Three levels above podium round the west terrace, pale end walls, dark flat roofs | fixed: U-shaped rise to 28.2 m, with separate wing roofs |
| Outer transfer strip at −1482, 250 | h 26 m from 19 m, curved 45 × 5 m strip | Tall recessed dark bay and column line beneath the silver shaft | fixed: keep its face open between the columns and set the inner transfer block back from the curved edge |
| Transfer column at −1489, 233 | 26 m top, 0 m² round OSM part | Slender pier at one end of the eastern slot | match: structural support rises between podium and shaft |
| Transfer column at −1485, 239 | 26 m top, 0 m² round OSM part | Second slender pier under the curved frontage | match: structural support |
| Transfer column at −1481, 247 | 26 m top, 0 m² round OSM part | Third slender pier under the curved frontage | match: structural support |
| Transfer column at −1479, 254 | 26 m top, 0 m² round OSM part | Fourth slender pier under the curved frontage | match: structural support |
| Transfer column at −1477, 262 | 26 m top, 0 m² round OSM part | Fifth slender pier under the curved frontage | match: structural support |
| Transfer column at −1475, 269 | 26 m top, 0 m² round OSM part | Sixth slender pier under the curved frontage | match: structural support |
| Curved shaft at −1492, 252 | h 63 m from 26 m, LoD2 bands at about 55, 58, 61, 65 and 66 m | About eight broad office ribbons × 3.7 m plus edge and crown margins, silver walls, shallow bow on both long faces and two projecting stair cores | fixed: end the main wall at 57.5 m and split off the setback and raised roof |
| Crown setback | Shares shaft map part, with LoD2 about 58–61 m | Dark inset tier above the office ribbons, floor-height edge and narrow tan east terrace | fixed: inset tier to 61 m and a separate east terrace band |
| Central roof | Shares shaft map part, highest LoD2 band 65–66 m | Long faceted silver-blue ridge about 40 m long, ending short of both ends | fixed: low hipped roof to 65.2 m, with open strips of flat dark deck toward the ends |
| North wing roof | In U-shaped part, LoD2 high western band | One pale bevelled roof above the north-west arm, with darker plant next to it | fixed: three-storey arm, grey roof at 28.2 m, raised roof to 33.4 m |
| South wing roof | In U-shaped part, LoD2 high western band | Second pale bevelled roof above the south-west arm | fixed: cap the south wing with an independent raised roof to 33.4 m |
| Terrace skylight | Within podium, no separate tag | Long blue-grey rectangle below and between the two wings | fixed: low raised skylight on the 18.5 m deck |
| West annex at −1523, 281 | h 4.3 m, 17 × 7 m, outside main podium part, inside named outline | Small dark low roof against the party edge beyond the south wing | fixed: separate one-level volume at the lower yard grade |
| West housing at −1541, 288 | h 17.5 m, LoD2 20–25 m | Pale tenement with green pitched roofs and internal courts | not ours: adjoining Sienna homes |
| Northwest clinic at −1546, 208 | h 10.9 m, LoD2 7–14 m | Separate low flat-roofed block across the north-west approach | not ours: neighbouring plot |
| East roof part at −1446, 225 | OSM h 27 m, 9 × 8 m, raised part | Part of the opposite block across the east lane | not ours: east block |
| East shed at −1446, 248 | OSM h 3.5 m, 4 m² | Small detached object at foot of the opposite block | not ours: detached object on the opposite plot |
| East shed at −1454, 226 | OSM h 3.5 m, 4 m² | Small detached object at the north end of the lane | not ours: detached object on the opposite plot |
| Southwest pin at −1512, 309 | OSM h 8 m, 0 m² | No independently readable mass beyond the south passage | not ours: outside the plot |
| Złota 44 part at −1464, 306 | h 99 m from 36 m, 30 × 3 m | Thin mapped fragment along the tall south neighbour | not ours: belongs to the existing Złota 44 site |
| Złota 44 part at −1472, 291 | h 99 m from 36 m, 15 × 3 m | Thin fragment of the taller glazed south neighbour | not ours: belongs to the existing Złota 44 site |
| South podium at −1462, 308 | h 32 m, 38 × 17 m | Broad striped base below the tall glazing | not ours: belongs to the existing Złota 44 site |
| South podium at −1463, 293 | h 28 m, 57 × 39 m | Angular roof and slab across the south lane | not ours: belongs to the existing Złota 44 site |
| North tower visible beyond the plot | InterContinental is a separate named site north of the survey box | Tall glazed face cuts across the south-to-north orbit | not ours: existing `plater49` |

## 3. Facade

Group the double and triple mullion modules into bays at driving
zoom. On the east curved face use 11 groups, `[1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1]`,
on eight shaft ribbons. Keep the pale horizontal separators. The west bow has
eight bands of 11 groups in the same rhythm, with broader panes and darker
glass behind the wings. The podium's two long faces take four ribbon heights over the lobby,
with 11 groups east and west. Carry the west rhythm over the blind terrace
ends as `[-1, 2, 2, 2, 2, 2, 2, 2, 2, 2, -1]`.

On each short street end let the core read as a narrow two-part strip between
blind wall and silver office return, `[-1, 1, 1, 2, 2, 1, -1]`. Each wing has
three lower rows, in seven visible groups along its terrace return
(`[-1, 1, 2, 2, 2, 1, -1]`). Group the podium end glazing in seven runs, using
`[1, 1, 2, 2, -1, 2, 1]` north and `[1, 2, 2, -1, 2, 1, 1]` south.
Use shorter runs on the ends and wing returns. The eastern ground floor
uses five shopfront groups in the rhythm `[1, 2, 2, -1, 2, 2]`. Recheck
the narrow ends from street level before facade sign-off, as neighbours cut
across the captured views. Use `kit_rhythm`, `kit_ribbon`, `kit_curtain`,
`kit_shade` under the shaft and `kit_shopfront` at the foot.

## 4. Roof

Read the top capture first. Use dark membrane on the terrace, arms and
shaft ends. The central long hipped roof has a silver-blue cap and low
splayed sides. Two smaller versions sit on the west ends of the wings,
beside dark plant wells. Model the tan roof terrace as a separate strip on
the east and the rectangular skylight in the low centre deck. Keep grouped
plant volumes at the exposed ends. The individual mechanical grilles are
below the detail level of this budget.

## 5. Colour and material

Silver-grey wall `#c5ced3`, brick-brown accent `#997b70` on the podium and
dark blue-grey window frames `#4d626d`. Use `#4a515b` on the membrane,
`#9eafb9` on the raised roofs and tan `#a99d8c` on the narrow roof
terrace. Use M_STONE for massing and M_PANE and M_PAVILION for glazing.

## 6. Ground

Keep the street corner and service lane clear of the upper overhang's collider.
Run collision round the street-level podium and its annex. Reserve the deeper
Sienna entrance bay for a recessed lobby and a slim canopy. The office label
in the card identifies the building. Any drawn lettering uses a parody.

## 7. Night and hours

Night check: no night photo (name and address searches yielded daylight, distant or occluded photos), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed entrance at the Sienna end | warm neutral white | dusk to dawn | kit_lobby |
| aviation | exposed ends of the crown above 55 m | muted signal red | dusk to dawn | kit_aviation |

By day and in rain: Low west sun warms the back wings. East glass picks up the sky. In rain the entrance puts a warm reflection on the pavement, and later office rows thin out. Lamps read above windows, which read above ambient walls and pavement.

## 8. Detail level and budget

L2 triangle budget 1825. Pre-build estimate 1662, including 470 triangles for the massing, plant and lighting allowance.

```sh
python3 -I tools/facade_budget.py ribbon:24:11 ribbon:14:7 curtain:4:18 shopfront:10 lesenes:1:18 canopy:2 --base=470 --budget=1825
```

Review the top and orbit pairs in Phase 1. Take the street-scale day, dusk,
night and late-night closeups after the facade and lights go in.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | stepped base prism and low annex | 50 × 51 m, top 18.5 m, annex 4.3 m | named ring | M_STONE brick-brown | Wide street base |
| wings | U-shaped prism with two raised roofs | 28.2 m deck, 33.4 m roofs | west of shaft | M_STONE silver-grey | Open lower terrace |
| transfer | inset curved core with six structural piers | 18.5–25.9 m | east street above podium | M_STONE shaded grey | Shadow slot beneath shaft |
| shaft | curved prism with projecting stairs | 27 × 59 m, 57.5 m top | east half | M_STONE silver-grey | Bowed skyline |
| crown | inset prism and silver hipped roof | 61–65.2 m | shaft roof | M_STONE blue-grey | Long raised cap |
| openings | kit_rhythm, kit_ribbon, kit_curtain, kit_shade | eight shaft ribbons plus ground and wings | street and court faces | M_PANE and dark blue-grey frame | Horizontal office bands |
| entrance | kit_shopfront, kit_lobby and kit_canopy | street level | Sienna corner | M_PAVILION and M_STONE | Recessed office arrival |
| red points | kit_aviation | two crown points | ends above 55 m | M_LAMP | Small red roof beacons |
