# Gmach Lotniczy

## Identity

The 1951 aviation wing at Aleja Niepodległości 222 fronts the avenue with warm grey masonry, a shallow grey roof and five tall glazed fields over its blue entrance fascia. Behind this teaching bar, a much lower wing crosses the court toward Gmach Aerodynamiki. The door is the main entrance for the three aviation buildings. [PW campus profile](https://www.pw.edu.pl/kampus/gmach-lotniczy)

## Massing

3D check: refs/pw_lotniczy/3dtiles/pw_lotniczy_top.png 2026-12-01

Survey box `-1300,1398,-1206,1475`. The tile seam obscures the avenue bar and part of the cross-wing in the top and most shallow orbits. Use the OSM roof plan and measured LoD2 levels there, and the street photos for the visible storeys and the cornice. The street bar reads as four teaching levels plus an exposed lower strip. Four × 3.7 m gives 14.8 m before the strip, cornice and roof.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Gmach Lotniczy at −1251, 1440 | 18-corner named outline, 58 × 61 m envelope, 1466 m², tag 14.2 m, LoD2 levels about 19 and 11 m | Long avenue frontage and lower courtyard return read separately in the campus plan and street photos. The west part lies under the tile seam | fixed: split the named shell into the avenue bar, lower return and connector |
| Avenue teaching bar | Approx. 16 × 58 m north–south, LoD2 roof about 19 m | Four teaching levels and a narrow lower band on the 2026 street frames. The cornice is a straight line. The shallow hip follows LoD2 | fixed: 16.6 m eave and 18.1 m low dark ridge |
| Courtyard return | Approx. 29 × 16 m, LoD2 band about 11 m | Low grey transverse roof, partly masked. It leaves a deep court on the north | fixed: 9.4 m eave, low 10.1 m grey ridge |
| Link to Aerodynamiki | Narrow east extension about 16 × 7 m within outline | The low return terminates at the taller lab wing. Top of this joint falls near the seam | fixed: keep the crooked link at 9.1 m under a flat charcoal cap |
| Gmach Aerodynamiki at −1225, 1474 | Named 14-corner shell, tag 14.2 m, shared LoD2 run | Dark lower hall and narrow pale-edged higher roof, readable east of the seam | not ours: separate `pw_aerodynamiki` model |
| Gmach Nowy Lotniczy just north | Named L, tag 14.2 m, same LoD2 run | Similar avenue cornice across the recessed gateway and lower hangar toward the court | not ours: gateway and north buildings belong to `pw_nowy_lotniczy` |
| Elektrotechniki lean-to at −1230, 1425 | 6 corners, 26 × 2 m, 39 m², tag 4.3 m | Narrow margin alongside the flat-roof court wing north of Lotniczy | not ours: Row 79 includes this LoD2 run |
| Part at −1234, 1427 | 4 corners, 5 × 3 m, 12 m², tag 4.3 m | Small service piece indistinct beside the lean-to | not ours: service court |
| Shed at −1252, 1469 | 4 corners, 9 × 5 m, 41 m², tag 4.3 m and independent LoD2 run | Small freestanding shed south of the lower return, under the tile seam | not ours: retain the small LoD2 run |

The LoD2 run centred at (−1249.52, 1428.50) ties the three aviation roofs to the museum. Use the campus cut to lower their old geometry below grade and preserve the museum segment.

## Facade

On the avenue, `map_1350301390297814.jpg`, `map_1372139018121396.jpg` and Fotopolska photo 996865 show the five taller and wider fields and the upper band of shallow white sashes. Set the west rhythm from north to south as `[1,1,1,1,1,1,1,1.2,1.2,1.2,1.2,1.2,1,1,1,-1.4]`. The central five occupy the height of the two middle window rows. Use five `kit_curtain` units with three columns of panes and slim pale transoms, framed by light masonry. Use cross-bar `kit_casements` on the detached upper and outer openings. The south return reads as `[-1,1,1,1,-0.6]` with a blind wall facing the corner. The thin blue fascia marks the canopy below the tall fields. Court elevations can use plain panes and a regular rhythm, with broad laboratory openings to the east and a pale lintel over the link.

## Roof

The top tile shows the east end of the lower group. Read the missing western hip from the LoD2 height profile and the straight eave in the street photos. Dark bitumen across the bar and return, with the street hip only about 1.5 m high and the return ridge barely raised. Keep a simple flat link cap. Small vent positions under the seam remain approximate.

## Colour and material

Use `M_STONE` with warm grey-tan cement brick `#9b9081`. The blue entrance fascia `#3e647f` is the accent, and pale sash `#e5e5dc` carries cool glass `#778a91` in `M_PANE`. The lower return is a little more ochre `#aaa091`. Dark grey bitumen `#50565d` caps all volumes.

## Ground

The avenue frontage sits above a low basement window strip. Retain the shallow recess of the principal doorway and the canopy over it. Use original Polish lettering “Pracownie Lotu” if a nameboard is modelled, with the real campus name reserved for the map. Keep the setback and sidewalk clear.

## Night and hours

Night check: no night photo (name, campus address and illumination searches found daylight views and Noc Muzeów listings), family default

Family: office tower

Profile: public_dark

The common entrance operates 06:00–22:00 on weekdays and 07:00–20:00 on teaching weekends. A few upper teaching bays remain lit through the evening. Reduce their ranks after closing.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed main doors beneath the blue street fascia | warm cream | dusk until closing | kit_lobby with closing rank |

By day and in rain: West sun catches the tall sash mullions and turns the grey brick warmer. Wet pavement at the main doors reflects the warm lobby against the muted blue fascia.

## Detail level and budget

L2 triangle budget 1625. The signed massing used 46 triangles. The Phase 1 estimate was 1458 triangles and the Phase 2 mesh uses 1572 after subdividing the five tall glazed fields.

```sh
python3 -I tools/facade_budget.py casement_dressed:65 casement:53 curtain:5:8 panes:26 shade:12 canopy:1 --base=180 --budget=1625
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| avenue | prism and low hip | 16 × 58 m, 18.1 m ridge | Aleja Niepodległości | M_STONE cement brick and bitumen | long upper cornice |
| return | prism and low hip | 29 × 16 m, 10.1 m ridge | projects east behind avenue bar | M_STONE grey-brown brick and bitumen | lower laboratory return |
| link | shallow flat prism | 16 × 7 m, 9.1 m high | end of east return | M_STONE and grey cap | joint with Aerodynamiki |
| bays | kit_casements and kit_curtain | five double-height central fields and four teaching levels | west facade | M_PANE and cream sash | tall centre framed by ordinary punched bays |
| court | kit_panes and kit_shade | plain glazing and shallow stone ledges | inside the court and low return | M_PANE and M_STONE | lighter secondary ranges |
| entry | canopy and kit_lobby | about 13 m fascia, main door inset below | west entrance | blue M_STONE and closing-rank M_PANE | coloured entrance cue |
