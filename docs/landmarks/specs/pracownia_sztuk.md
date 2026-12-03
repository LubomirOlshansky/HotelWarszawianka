# Pracownia Sztuk Plastycznych

## 1. Identity

The map keeps the former Pracownia Sztuk Plastycznych name for Finlandzka 10
in Saska Kępa, Praga-Południe. The modernized office has a pale five-storey
block, two tall dark glazing fields toward Finlandzka, a low wing extending
along the garden, and a setback slate-coloured hip above a flat deck.
[Cooperative history](https://sbmpk.waw.pl/?page_id=11)
[Finlandzka 10 office listing](https://www.officemap.pl/office/finlandzka-10)
[Street elevation photo](https://www.officelist.pl/oferta/finlandzka-10)

## 2. Massing

The named outline runs east from Finlandzka. Use a north-up frame with
the northwest body corner at (1792.1, −346.0). The low wing continues
25.9 m north to south along the east edge. The entrance is on the Finlandzka
end at the west. The address point in the brief is at the southeast
corner of the low wing.

3D check: refs/pracownia_sztuk/3dtiles/pracownia_sztuk_top.png 2026-12-01

Map survey via `python3 -I tools/massing_parts.py 1785,-365,1865,-282 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Finlandzka 10 main office | Named 29-corner outline, 39 × 26 m overall, 688 m², tagged 20.8 m. High LoD2 band at about 19 m | West block with ground and four upper rows on the south face. Straight flat deck and thin dark rim on the west. Five office storeys × 3.7 m gives 18.5 m | fixed: use an 18.5 m deck on the 28.6 × 13.4 m main block |
| North stair projection | Notch in the named outline at about (1809, −348). A separate high LoD2 footprint crosses the north edge | Pale, mostly blind return just below the hip | fixed: retain the north projection about 9 × 4 m in plan |
| Service cap | Shares the north projection's LoD2 run | Small, flat-topped room above the north return | fixed: set back a 7.2 × 4.5 m volume to 20.55 m |
| Hip | No separate OSM outline. LoD2 reports a single high band | Low blue-grey hip over a dark setback upper volume, leaving an open margin around it | fixed: set back a 13.0 × 10.6 m roof volume with a hip to 22.4 m |
| West terrace | No separate outline | Flat warm-grey raised deck immediately west of the hip | fixed: add the low rectangular terrace with its top at 18.9 m |
| East and southeast wing | Same named outline, LoD2 bands at 6–7 m over about 325 m² | Two levels, about 7.4 m by the office storey rule, under a flat slate deck with light rooflights. The wing projects north and south of the high block | fixed: make the wing distinct at 6.8 m with the chamfered northeast corner and south return |
| Part at 1796, −362 | 45 m², h 17.5 m, minimum height 3.3 m, LoD2 about 20 m | Small upper extension in the next building to the north, beyond the gap | not ours: Finlandzka 12 complex |
| Part at 1798, −357 | 169 m², h 17.5 m, LoD2 about 20 m | Pale angular north neighbour with a tan-grey flat terrace | not ours: Finlandzka 12 complex |
| Part at 1821, −297 | 174 m², h 14.2 m, OSM only | About three levels under the dark hip of the tan villa south of the garden | not ours: separate villa |
| Part at 1801, −294 | 222 m², h 10.9 m, LoD2 about 13 m | Southern half of the pitched-roof flats southwest of the office, about three floors × 3.2 m below the roof | not ours: separate flats |
| Part at 1803, −310 | 230 m², h 10.9 m, LoD2 about 13 m | Northern half of the same three-level pair, across a gap from the office | not ours: separate flats |
| Part at 1845, −299 | 240 m², h 10.9 m, LoD2 about 13 m | About three levels below a low grey hip on the pale detached house southeast of the garden | not ours: separate house |
| Part at 1851, −348 | 515 m², h 10.9 m, LoD2 bands at about 13 and 17 m | Rounded cream apartment block immediately east of the wing. Four levels × 3.2 m and an upper setback under blue-grey roofs | not ours: separate flats across the narrow gap |
| Part at 1836, −323 | 46 m², h 4.3 m, OSM only | Small outbuilding plot south of the main garden wing, hidden by trees | not ours: detached mapped outbuilding with a separate footprint |
| Part at 1837, −342 | 89 m², h 4.3 m, mapped garage, no raised LoD2 roof | Narrow strip between the office wing and the rounded flats. The aerial view shows a low wall and access space | not ours: mapped garage is east of the named outline |

## 3. Facade

The Finlandzka elevation faces west. Use the `kit_rhythm` list
`[1.2, -0.4, 1.2]` for the two broad glazed fields on four upper floors
and the solid central pier. Use one `kit_curtain` pane per field and floor
with a fine central mullion so the paired lights share a colour and office
schedule. A pale horizontal break separates
the lower and upper pairs of floors. Set the ground glazing and door
back behind a shallow entrance canopy.

On the south driveway elevation, the four principal axes and narrow
blind strip by the street corner give `[-0.7, 1, 1, 1, 1]`. Use individual
dark-framed `kit_casements` with a slim mullion on five rows, with the
street-corner slit only on the lower two, as in the south orbit. Use one
return bay stacked at the west end of the north side and keep the north
stair projection largely blind. Use sparse panes on the sheltered north
return and the low wing. The wing's south elevation has a blank panel
and a stack of two deep windows near the tall block. The tall east
return is mostly blind with a staggered vertical seam.

## 4. Roof

`refs/pracownia_sztuk/3dtiles/pracownia_sztuk_top.png` and orbits 060 and
120 show a grey main deck, dark rectangular terrace to its west, a slim
north service core and the low dark metal hip set in from the main edges.
The east deck is flat and has five discernible raised white rooflights.
A few further small fittings sit beside the hip on the east edge.

## 5. Colour and material

Use pale grey plaster `#dfdfd8` for the wall, charcoal `#4b5055` for
the accent panels and dark aluminium `#23282e` for the frames. Glass
reads as blue-grey. Use M_STONE on walls, neutral blue-grey membrane
`#666e7b` on the low deck and main roof and muted slate-blue `#596474`
on the hip. Use warm grey `#656366` for the raised terrace. The windows
and lobby use M_PANE and M_PAVILION respectively.

## 6. Ground

Use the office perimeter for collision. Keep the narrow gaps to
Finlandzka 12 and the rounded eastern apartments open. A shallow
entry recess opens west toward Finlandzka, with street paving and a
small parking apron in front. The low wing faces the garden.

## 7. Night and hours

Night check: no night photo (name and address searches yielded daylight leasing photos), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed Finlandzka entrance at ground level | subdued warm white | dusk to dawn | kit_lobby |

By day and in rain: Low west sun warms the Finlandzka piers and reflects in the tall glazing fields. Wet paving picks up the entrance first as the upper office rows thin out.

## 8. Detail level and budget

L2 triangle budget 740. Pre-build estimate 667 triangles, including
an allowance for shells, roof volumes, coping and entrance light.
Review the top and orbit pairs first, then the facade close-ups at
driving zoom from day through late night.

```sh
python3 -I tools/facade_budget.py casement_dressed:24 curtain:5:8 panes:16 shade:8 canopy:1 shopfront:1 lesenes:2:3 --base=205 --budget=740
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| office | stepped prism | 28.6 × 13.4 m, 18.5 m high | west half along Finlandzka | M_STONE pale plaster | Tall main block and level deck |
| core | projected prism and cap | about 9 × 4 m in plan | north side of high block | M_STONE pale plaster | Blind return and small raised roof room |
| hip | setback prism and shallow hip | 13.0 × 10.6 m, ridge 22.4 m | east half of tall deck | M_STONE slate-blue | Setback roof silhouette |
| terrace | flat raised deck | about 6 × 10 m, top 18.9 m | west of hip | M_STONE warm grey | Rectangular patch inside flat deck |
| wing | stepped prism and flat roof | up to 12.3 × 26 m, deck 6.8 m | east side of office | M_STONE plaster and slate | Low garden wing |
| west glazing | kit_curtain, kit_lesenes and kit_shade | two glazed fields over four rows | Finlandzka end | M_PANE glass and M_STONE accent | Tall dark panels split by pale bands |
| punched windows | kit_casements and kit_panes | four axes over five rows plus returns | south driveway and courtyard | M_PANE and dark aluminium | Square punched bays |
| entrance | kit_shopfront, kit_canopy and kit_lobby | single ground-floor entry | west base | M_PAVILION and M_STONE | Warm vestibule under setback entry |
