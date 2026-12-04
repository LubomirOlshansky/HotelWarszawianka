# Kamienica Mikołaja Szelechowa · Aleje Jerozolimskie 85

## 1. Identity

This late-classicist tenement dates to 1912–13. Two pedimented bays frame a long
Doric gallery on large corbels. Smaller stone balconies stack at the ends. The
cream-yellow plaster rises from a pink granite base to a recessed attic.
[Warsaw heritage register](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=85).
[Façade history and photos](https://www.whitemad.pl/kamienica-mikolaja-szelechowa-petersburski-szyk-w-sercu-warszawy/).

## 2. Massing

3D check: refs/kemal3/3dtiles/kemal3_top.png 2026-12-03

The December 3 block survey returned no ground sample in three runs. Use the
roof-band survey with Street View and Mapillary. GUGiK has almost no samples
inside the named outline. The eaves and attic height come from the street
silhouette and the roof behind them is an approximation.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Avenue house at (−1592, 768) | Named 21-corner OSM outline, roughly 34 m across the avenue by 37 m deep. Isolated LoD2 edge samples at 21–22 m | Tiles blurry here. LoD2 roof levels constrain the edge and Street View supplies the six levels and crown | fixed at about 21 m at the outer eaves and 23 m at the centre attic |
| Rear addition at (−1589, 786) | Attached 9-corner apartment footprint, OSM 14.2 m, touching the back wall along about 19 m | Tiles blurry here. LoD2 roof levels bracket the higher street shell and Street View with Mapillary gives no direct look at the low addition | match the physically attached outline with a 14.2 m roof as mapped |
| Link at (−1617, 762) and No. 87 | Raised connector, 3.3 m minimum height, roof samples at about 22 m above street grade, adjoining the 27 m office | Tiles blurry here. LoD2 roof levels + Street View and Mapillary distinguish the grey link and its passage | not ours, the connector goes with No. 87 |
| Court buildings at (−1582, 803), (−1573, 828) and (−1582, 824) | Separate OSM outlines and LoD2 runs | Tiles blurry here. LoD2 roof levels + Street View context separate these roofs from the tenement | not ours, retain the separate buildings |
| No. 89 and WKD | Slab and station on their own sites | Tiles blurry here. LoD2 roof levels + Street View identify their separate footprints | not ours, keep those sites |

## 3. Facade

The north front reads east to west. Use `kit_rhythm` weights
`[1, 1.45, 1, 1, -0.23, 1, 1, -0.23, 1, 1, 1.45, 1]` for the two end balconies, the
two broader pedimented bays and six central windows in pairs. The visible
gallery has nine supports and eight openings. Give it a stone balustrade,
a deep ledge and corbels. Set four small balconies at the east end and three above the west carriage canopy. Read the
lower gallery storey separately from the three full window rows and the
small attic sashes. Use tall pale `Bars.TEE` sashes and cornice shade.
The east street return is a windowless advertising gable in May 2026
(`[-1]`), with a slim façade return. Represent the large display with a charcoal panel. The west party wall above and behind the office is quiet.
Rear courtyard panes use a measured footprint with an approximate rhythm.

## 4. Roof

Use subdued charcoal zinc and a shallow raised deck over the central
setback. Keep the two pediments and the attic cornice visible from above.
The LoD2 edge grid and Mapillary frame 2017876012447283 establish the
height change. The three roof stacks are a restrained approximation.

## 5. Colour and material

Use yellow plaster `#e3cc90`, pink-red granite `#a27167` and pale
joinery `#e4e5d9`. Model the upper mouldings in warm pale stone and
use blue-grey window glass.

## 6. Ground

Keep the tall grilled carriage entrance under the west stack, basement
vents in the rusticated granite and rectangular residential windows under
the gallery. The low east shop has a modest warm fascia below its corner
balconies. Keep the pavement open to the neighbouring passage.

## 7. Night and hours

Night check: no night photo (address searches found daylight studies and the wet Mapillary drive-by cannot resolve the interior lights), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | small courtyard landing panes | warm white | with the flats | kit_flat and kit_casement |
| lobby | east shop glass | warm cream | until late evening | kit_lobby |

By day and in rain: Low sun catches the gallery and the roof edges. The
shop light and pale sashes sit above the existing wet pavement treatment.

## 8. Detail level and budget

L2 triangle budget 2650, fixed before build from a 2390-triangle plan.
The base includes shaped roofs, columns, corbels, granite courses and trim.

```sh
python3 -I tools/facade_budget.py casement_dressed:60 panes:100 balcony_run:9 shopfront:1 shade:14 gateway:1 chimney:5 --base=1180 --budget=2650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | stepped prisms | 34 × 37 m and low rear addition | named outline and attached rear outline | M_STONE | recessed attic over low zinc roof |
| gallery | kit_colonnade and kit_balcony_run | nine supports | first upper level | M_STONE | Doric gallery and corbels |
| bays | kit_casements and kit_pediment | ten principal bays | north front | M_STONE, M_PANE | paired centre and pedimented ends |
| base | kit_gateway and kit_shopfront | one gate and one shop | north foot | M_STONE, M_PAVILION | rusticated stone and local retail |
