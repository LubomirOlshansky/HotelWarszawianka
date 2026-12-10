# Mercure Warszawa Centrum

## 1. Identity

The former Holiday Inn at Złota 48–54 is the pale, low hotel between
al. Jana Pawła II and Złota 44. Its long Złota elevation has twin
end wings, a folded dark centre over the entrance and a deep glazed
base. A low dark-roofed podium closes part of the rear court.
[Hotel address and exterior](https://all.accor.com/hotel/3385/index.en.shtml)

## 2. Massing

Use the named 104-point OSM outline for replacement. The south frame
starts at `(-1593.0, 371.7)` and runs east-northeast along Złota
`(0.943, -0.332)`. Negative v points into the block. The upper U is
about 102 m wide. Its end wings reach 36 m into the block. The
centre's main bar is 15 m deep, with a central 2.4 m projection into
the rear court. Keep the clear west and east yard shoulders where
the rear podium stops short of the end wings.

3D check: refs/mercure_centrum/3dtiles/mercure_centrum_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -1615,313,-1498,372 --heights`.
The supplied renders' source log dates the captures December 4. The
table identifies individual mapped parts by their row in the whole
city's buildings array, including the sub-metre supports at the base.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Top screen (8416) | 29–34 m at -1552.5, 346.2 | Pale enclosure above the central roof, with a dark open middle | fixed: open plant screen to 32.6 m |
| Central roof step (8417) | 25–29 m at -1552.9, 344.9 | Wider shallow pale volume with a flat gravel-and-membrane roof | fixed: rise to 29.1 m with two lower shoulders |
| Chevrons and top edge (8439) | 22–26.5 m at -1548.6, 355.7 | Six zigzags visible on the south roof edge | fixed: six folded bays, 26.6 m at the upper edge |
| Guest U (8415) | 8–25 m at -1554.4, 344.3 | Five guest levels above a tall base, with brown flat decks and a north tab at each end | fixed: one 25.7 m U with both tabs and the central south recess |
| Central street inset (8418) | 10.5–22 m at -1549.2, 355.4 | Dark angular field between the two pale halves of the street face | fixed: join all six folds into the central opaque mass |
| Inner chevron (8436) | 10.5–22 m at -1548.7, 355.4 | Angled dark projection in the street glazing | fixed: merge into folded centre |
| East inner chevron (8437) | 10.5–22 m at -1546.7, 355.8 | Angled dark projection in the street glazing | fixed: merge into folded centre |
| West inner chevron (8438) | 10.5–22 m at -1550.1, 357.0 | Angled dark projection in the street glazing | fixed: merge into folded centre |
| Folded bay sill volume (8435) | 8–10.5 m at -1549.5, 355.5 | Low transition where the centre rises above the arcade | fixed: fold prism starts above the base |
| East chevron lower panel (8421) | 10 m at -1542.9, 355.5 | One of six continuous floor-to-roof folds | fixed: merge into folded centre |
| Centre-west chevron lower panel (8422) | 10 m at -1549.9, 357.9 | One of six continuous floor-to-roof folds | fixed: merge into folded centre |
| West chevron lower panel (8423) | 10 m at -1553.3, 359.2 | One of six continuous floor-to-roof folds | fixed: merge into folded centre |
| Centre-east chevron lower panel (8424) | 10 m at -1546.4, 356.7 | One of six continuous floor-to-roof folds | fixed: merge into folded centre |
| West fold foot (8419) | 8 m at -1556.3, 359.9 | Edge of the recessed street base at the folded centre | fixed: absorb in the podium and folded centre |
| East fold foot (8420) | 8 m at -1540.1, 354.1 | Edge of the recessed street base at the folded centre | fixed: absorb in the podium and folded centre |
| Soffit edge (8427) | 4–8 m at -1550.4, 350.2 | Continuous shadow line over the tall street-level glazing | fixed: upper slab with a soffit over lower inset base |
| East rear post (8429) | 8 m at -1527.0, 326.9 | Thin vertical support at the edge of the rear podium | differs: absorb in the podium edge pending Phase 2 |
| West rear post (8430) | 8 m at -1583.5, 346.9 | Thin vertical support at the edge of the rear podium | differs: absorb in the podium edge pending Phase 2 |
| Rear pavilion cap (8431) | 3.3–8 m at -1559.2, 325.7 | Square pale cap behind the long dark deck | fixed: small raised pavilion on the back edge |
| Rear podium (8433) | 3.3–8 m at -1556.2, 334.7 | Dark flat roof, low central projection and recessed shoulders | fixed: roof at 9.8 m, roughly two tall levels |
| Złota arcade pier (8451) | 8 m at -1525.0, 347.6 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8452) | 8 m at -1511.0, 342.7 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8453) | 8 m at -1518.0, 345.1 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8454) | 8 m at -1504.0, 340.2 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8455) | 8 m at -1532.0, 350.1 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8456) | 8 m at -1538.8, 352.5 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8457) | 8 m at -1585.8, 369.1 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8458) | 8 m at -1572.1, 364.2 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8459) | 8 m at -1578.9, 366.6 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8460) | 8 m at -1565.2, 361.8 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8461) | 8 m at -1592.7, 371.6 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Złota arcade pier (8462) | 8 m at -1558.2, 359.4 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| east end arcade pier (8463) | 8 m at -1509.2, 315.7 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| east end arcade pier (8464) | 8 m at -1504.4, 329.1 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| east end arcade pier (8465) | 8 m at -1506.8, 322.4 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| east end arcade pier (8467) | 8 m at -1502.0, 335.9 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Jana Pawła II end arcade pier (8468) | 8 m at -1604.7, 348.9 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Jana Pawła II end arcade pier (8469) | 8 m at -1599.8, 362.5 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Jana Pawła II end arcade pier (8470) | 8 m at -1602.3, 355.7 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Jana Pawła II end arcade pier (8471) | 8 m at -1607.0, 342.2 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Jana Pawła II end arcade pier (8472) | 8 m at -1597.4, 369.3 | Slender support below the cantilevered guest block | differs: its recess reads in Phase 1, individual pier in Phase 2 |
| Main base upper layer (8473) | 4–8 m at -1555.5, 336.8 | Recessed ground-level street wall below the projecting stone slab | fixed: use a continuous lower mass to 7.8 m |
| Street plinth strip (8428) | 4 m at -1550.3, 349.6 | Recessed face behind the ground openings | fixed: combine into the main ground prism |
| Main base lower layer (8474) | 4 m at -1555.3, 337.5 | Ground-level wall behind openings | fixed: consolidate with the upper layer |
| Main entrance canopy (8425) | 3 m at -1559.0, 365.9 | Low projecting glass roof at the west side of the folded centre | differs: canopy belongs to Phase 2 ground frontage |
| East entrance canopy (8426) | 3 m at -1534.3, 354.0 | Smaller projection along Złota | differs: canopy belongs to Phase 2 ground frontage |
| Rear pavilion foot (8432) | 3 m at -1558.9, 326.7 | Same pavilion, charcoal base under pale cap | fixed: continuous pavilion volume from grade |
| Rear podium plinth (8434) | 3 m at -1555.8, 335.7 | Lower section of the rear hall | fixed: combine with the podium, retaining the tall low silhouette |
| West end roof | Part of guest U and 26 m LoD2 band | Brown flat 16 × 36 m end with squared tab and a low plant bank toward Złota | match: tab and plant land on the 25.7 m deck |
| East end roof | Part of the same U and LoD2 band | Brown flat mirror end with a squared tab, inner plant and blind outer wall close to Złota 44 | match: mirror the main end-wing shape with its measured offsets |
| Rear folded centre | Rear tab in parts 8415 and 8417 | Two dark folded vertical bays under the central pale roof step | fixed: keep the shallow two-fold plan on the court wall |
| Roof plant and roof lights | No individually mapped parts | Major plant banks on the two wing roofs and small square roof lights on the dark rear deck | fixed: grouped plant solids and the visible roof-light rhythm in massing |
| North tenements | Four street-block outlines near −1605, −1575 and −1541, z 283–300 | Green and grey pitched court roofs across the lane, beneath the north orbit camera | not ours: neighbouring tenements retain their city shells |
| East tower and podium | Złota 44 tower parts and podium, around −1477, 318 | Tall blue-silver tower occludes the hotel's eastern street-facing corner | not ours: existing `zlota44` model |
| South mall and offices | Złote Tarasy, Lumen and Skylight, around −1524, 412 and farther east | Curved silver offices and a teal and rose mall base south of Złota | not ours: existing `tarasy`/office city geometry |

## 3. Facade

On Złota the guest-field rhythm from the west corner is
`[-0.5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.45]`, then the six
closely spaced folded bays `[1, 1, 1, 1, 1, 1]`, then the east field
`[-0.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.5]` as far as the
east corner. The east count is provisional because the tower and
mall occlude that part of the street face. Tall angled vision stacks
combine three guest rows, with one square punched row above and
one below. Use `kit_pier_windows` and `kit_lesenes` to make the
vertical stacks, with `kit_casements` for the separate square rows
and `kit_curtain` on the folded entrance field. Set `kit_flat` for
one room pitch and `kit_night("hotel_grid")`.

On Jana Pawła II, eight axes read square-on, with blind shoulders
`[-0.6, 1, 1, 1, 1, 1, 1, 1, 1, -0.6]` and four tall recesses at
the base. The east end repeats that composition in the visible upper
part, with its end rhythm to confirm before dressing the occluded base.
In the north court the guest bays flank the centre's two tall dark
folds. Keep simple panes for those court faces and a horizontal
glazed band on the raised rear podium. At street level set
`kit_arcade` and deep shop glass between the cream piers.

## 4. Roof

From `mercure_centrum_top.png`: both end wings have flat gravel-brown
decks with a squared tab at each north end. Follow the long
street-side patchwork of gravel and darker membrane. The central
roof step has a smaller raised plant screen, a darker flat inset
and long shallow shoulders. The six narrow chevrons below it make
the south roof edge visibly jagged. In the rear, retain the dark
low deck and its square roof lights and a compact raised back
pavilion. Keep grouped roof units at the inner ends of both wings.

## 5. Colour and material

Wall pale limestone `#d6cfc2`, accent deep blue-grey `#4b606c` on
the folded masses, and graphite window frame `#30373d`. The recessed
glass base reads deeper blue-grey than the walls. Upper gravel roof
`#81786e`, rear roof `#45494a`, cream plant screen `#c1c0b7`.
Use M_STONE for massing, M_PANE for guest windows, M_PAVILION for
lobby glass and M_LAMP for the lamps and letters. Daylight approach
and end-wall references are in `refs/mercure_centrum/photos/`.

## 6. Ground

Keep the forecourt and the west corner of Złota clear. Recess the
tall ground glazing under the main slab. Put the main entry under
the central folded field, with a smaller canopy on the east side.
Thin stone piers define the arcade. The two central door bays
glow beneath the broad canopy, with deeper, dimmer glass on either
side and a smaller canopy farther east.
Use **Meridian Central** on the card and the signs.

## 7. Night and hours

Night check: refs/mercure_centrum/night/mercure_centrum_night_1.jpg 2020-10-23

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | vertical blade on the southwest Złota corner and short sign on the central cap | raspberry | dusk to dawn, cutoff unverified | kit_letters in M_LAMP |
| edges | short vertical wall lamps beside the Złota ground-floor glazing | warm white | dusk to dawn, cutoff unverified | kit_edge_line |
| lobby | central street entrance and glazed base below the folded bays | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Late west sun catches the limestone return; the dark angled glazing reflects the sky. At night the wet Złota pavement catches small gold reflections under the base lamps and raspberry near the corner. The signs and lamps read above the scattered warm guest panes.

## 8. Detail level and budget

L2 triangle budget 2450. The pre-build facade plan costs 2074
triangles including shells, plant, room windows, folded glazing,
arcade openings and light rows. Review top and orbits in Phase 1,
then the day, dusk, night and dead-of-night driving-zoom sheet.

```sh
python3 -I tools/facade_budget.py casement:62 panes:122 lesenes:4:15 curtain:2:40 shopfront:12 arcade:3:10 shade:8 canopy:2 letters:3:38 --base=590 --budget=2450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street base | recessed U-plan plinth and soffit | 7.8 m tall | below guest block | M_STONE deep blue-grey | Tall street-level arcade zone |
| guest block | stepped U prism | about 102 × 36 m, 25.7 m high | Złota and two north returns | M_STONE limestone | Two squared gravel-roofed end wings |
| rear podium | stepped flat prism | 69 × 17 m envelope, 9.8 m high | inside rear court | M_STONE, dark membrane | Low hall with shoulders and roof lights |
| roof step | raised central bar and plant room | 37 m wide, up to 32.6 m | mid-block roof | M_STONE limestone | Stepped pale roofline |
| folded centre | six forward chevrons and two rear folds | 22 m street width, up to 26.6 m | over main entry and rear centre | M_STONE blue-grey, M_PANE in Phase 2 | Dark jagged centre |
| wings' plant | low boxed equipment | up to 1.7 m above roof | inner ends of both wings | M_STONE grey | Separate roof banks |
| glazing | tall folded stacks and square casements | five rows in the upper block | Złota, end wings and court | M_PANE with dark frames | Vertical order of the elevations |
| street entry | piers, glass and canopy | two entrances | Złota | M_STONE, M_PAVILION | Lit entrances under the overhang |
| signs and lamps | lettering and strips | short signs and small lamps | west corner, centre cap and base | M_LAMP | Raspberry name with warm pavement light |
