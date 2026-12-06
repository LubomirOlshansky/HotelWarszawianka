# Kamienica Trachtenberga

## 1. Identity

The 1913 tenement at Jana Pawła II 38 survives as the lower pale range
between two tall neighbours. It has a green mansard, a second matching
range behind it and a connecting wing around an open court.
[Warsaw municipal heritage register, SRO09417](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=175)
[Exterior photographs](https://commons.wikimedia.org/wiki/Category:Trachtenberg_Tenement_House_in_Warsaw)

## 2. Massing

3D check: refs/kam_trachtenberga/3dtiles/kam_trachtenberga_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -2007,-843,-1955,-802 --heights`.
The 96-corner mapped ground outline combines two ranges and a low north
link. Keep the court south of the link open. The surrounding office
slabs have separate footprints.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Whole outline at −1980, −824 | 96 corners, 44 × 24 m, h 4.3 m, LoD2 roofs 13 and 21 m | Two four-level wings with green mansards and a lower connecting range | fixed: split into street range, yard range and low link |
| Street wall at −1993, −816 | 48 corners, h 14.2 m above 3.3 m, 352 m² | Four levels up to the cornice, with slight projections at the ends and paired bays | fixed: regularise tiny jogs and use a 15.0 m eave |
| Street roof at −1993, −816 | 24 corners, h 14.2 m above 9.9 m, LoD2 20–21 m | Steep green mansard edges below a shallower cap | fixed: carry the mansard to 20.4 m |
| Street roof end at −1992, −825 | 9 corners, h 14.2 m | North end of the street mansard with a light end and small roof projection | match: include the pronounced end panel in the street roof profile |
| Street roof centre at −1989, −819 | 9 corners, h 14.2 m | Yard-side small bump along the street roof | match: keep the court-side bay beneath the roof |
| Street roof end at −1983, −811 | 9 corners, h 14.2 m | South end of the front mansard | match: part of the street range and its roof |
| Yard body at −1971, −829 | 40 corners, h 10.9 m above 3.3 m, LoD2 near 21 m | Four levels under a similar mansard with a rough U opening to the east | fixed: eaves at 15.2 m, preserve the eastern notch |
| Yard roof at −1971, −827 | 27 corners, h 14.2 m above 9.9 m | Broad green mansard crown up to about 21 m | fixed: use a 20.8 m capped mansard and a shallow rear recess |
| Inner yard bay at −1976, −826 | 10 corners, h 14.2 m | Rounded court-side towerlike projection of the rear range | match: preserve a chamfered projection into the court |
| Yard roof at −1969, −839 | 11 corners, h 14.2 m | North end of the yard wing makes a raised lateral return | match: carry the north return into the roof |
| Small yard roof part at −1969, −836 | 6 corners, h 14.2 m | Narrow break beside the north return | match: include in the combined north roof mass |
| Yard roof at −1960, −823 | 10 corners, h 14.2 m | South end of the yard range, projecting toward the east | match: keep a distinct short return |
| Small yard roof part at −1962, −825 | 5 corners, h 14.2 m | Narrow break at the south roof return | match: include in the combined south roof mass |
| Link at −1986, −828 | 13 corners, h 7.6 m, LoD2 14 m | Narrow link running behind the north court wall; its roof is below both mansards | fixed: use 10.2 m eaves and a green hip to 13.8 m |
| Link lip at −1984, −827 | 6 corners, 1 m² | Tiny extension on the court side of the link | match: absorb the lip in the court wall |
| North part at −1983, −839 | 24 corners, h 10.9 m | Lower grey roof north of the link | not ours: separate north parcel |
| Street-side part at −1996, −830 | 9 corners, h 4.3 m | Low frontage between the tenement and taller northern neighbour | not ours: separate frontage beside the north wall |
| Tall office slabs | Beyond the tenement outline | Flat roofs on the two sides of the green mansard | not ours: keep the tall buildings that frame the roof |

## 3. Facade

On Jana Pawła II read `[1, 1, 1, 1.5, 1.5, 1, 1, 1]` across the
upper levels, with the two wider groups carrying the shallow raised panels.
The shop base alternates recessed panels and one doorway without copying
the signs. The street end walls read `[-1, 1, -1]` where exposed.
Use plain panes and a simpler rhythm on the inner court. The rear ends
beneath the two mansard shoulders read `[1, 1, -0.7]` from the opening.

## 4. Roof

Two muted green mansards have steep skirts and shallow upper caps.
The street wing has a nearly straight ridge and two raised end fields.
The east range has a central back notch and short projecting roof returns.
A lower green hip links them along the north side of the open court.

## 5. Colour and material

Warm putty wall `#c7b79d`, accent sandstone `#93846d`, and dark frame
`#514942`. The roof varies from dark green zinc skirt `#626e62` to
a lighter grey-green crown `#788471`. Use M_STONE for the shells and
M_PANE for grouped windows.

## 6. Ground

The narrow western sidewalk stays clear. Set the two entrances into
the ground wall, keep the court opening accessible and use fictional
signage for any shop windows.

## 7. Night and hours

Night check: no night photo (the address and façade searches returned daylight exterior views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | courtyard side of the narrow connecting wing | muted warm white | dusk to dawn | kit_stair_strip |
| lobby | main west entrance | soft cream | dusk to dawn | kit_lobby |

By day and in rain: The west plaster warms in the evening sun. The wet footway reflects the entrance, with a few isolated warm flats above.

## 8. Detail level and budget

L2 triangle budget 825. The estimate is 740 triangles. Check both
mansards and the open court in the turntable before the facade pass.

```sh
python3 -I tools/facade_budget.py casement_dressed:30 panes:22 gateway:1 shopfront:5 shade:7 --base=260 --budget=825
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street | stepped prism and mansard | 24 × 16 m, crown 20.4 m | west by avenue | M_STONE plaster and green zinc | Lower historic street front |
| yard | notched prism and mansard | 24 × 19 m, crown 20.8 m | east behind court | M_STONE plaster and green zinc | Rear volume with projecting shoulders |
| link | low prism and hip | 9 × 6.5 m, crown 13.8 m | north of court | M_STONE plaster and green zinc | Keeps the court open to the south |
| openings | kit_casements and kit_gateway | four levels plus attic | western frontage | M_PANE and M_STONE | Period window grouping |
