# Dom studencki nr 4 „Zamenhof”

## 1. Identity

The University of Warsaw residence at Zamenhofa 10A is a long, pale
five-level slab behind the flats at Zamenhofa 10. Its identifiers are
the two plain three-bay ends, repeated paired sashes, a shallow
entrance on the southwest court and silver-grey roof punctuated by
closely spaced ventilation stacks. [University address](https://bssoc.uw.edu.pl/dom-studenta-nr-4/)
and [entrance and floor listing](https://budynki.bon.uw.edu.pl/dostepnosc-budynku/150).

## 2. Massing

Use only the mapped dormitory shell. From (−1976.4, −1854.9) its long
axis runs southeast along (0.506, 0.862), with the southwest wall
13.6 m perpendicular to that axis. The main run is 84.3 m long.
Keep the small inset wall sections and the squarer end faces.

3D check: refs/dom_studencki_4/3dtiles/dom_studencki_4_top.png 2026-12-01

The capture metadata dates the available top and orbit views to 2026-12-04.
Map survey used `python3 -I tools/massing_parts.py -2075,-1920,-1860,-1725 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dormitory at −1961, −1815 | 12 corners, 84 × 14 m, 1188 m². OSM 17.5 m, LoD2 about 20 m | Five occupied floors at about 3.2 m, including the ground floor, above an exposed base. Long chalk-white slab under one shallow silver-grey roof | fixed: 18.0 m eave and 18.48 m shallow crown, with the inset wall sections |
| Roof exhaust banks | Four prominent high caps in LoD2, smaller stacks below its height bands | Dark stack groups stagger across the roof, the tallest standing about 2 m above the deck. No setback storey | fixed: 14 primary groups with ten smaller companion stacks and a cool grey deck |
| Northwest block at −1997, −1898 | 295 m², h 24.1 m, LoD2 24–25 m | Tall peach-ended slab beyond the dormitory's northwest tip | not ours: independent flats |
| Northwest block at −2014, −1865 | 291 m², h 24.1 m, a low band from LoD2 inside the map part | Tall flat grey roof on a separate apartment slab of the same series | not ours: independent flats |
| West block at −2027, −1835 | 297 m², h 24.1 m, LoD2 23–25 m | Similar separate cream-ended apartment slab on the Zamenhofa side | not ours: independent flats |
| Northeast block at −1868, −1915 | 646 m², h 17.5 m, LoD2 19 m | Mid-rise flat-roof housing beyond the courtyard | not ours: far side of the block |
| East ranges at −1883, −1815 | 1941 m², h 17.5 m, LoD2 20–21 m in multiple runs | Several joined lengths of ivory housing with grey roofs and staggered frontage | not ours: far side of the tree court |
| Southwest Zamenhofa frontage at −1983, −1765 | 1151 m², h 17.5 m, LoD2 about 18 m | Parallel slab between the street and the dormitory, with balconies and dark roof | not ours: Zamenhofa 10 |
| Northeast low building at −1937, −1879 | 324 m², h 7.6 m, LoD2 9 m | Separate low building by the paved play area | not ours: across the access path |
| Small west part at −2006, −1881 | 38 m², h 4.3 m, OSM only | Ground-level court structure between the tall houses, largely screened by trees | not ours: independent ground structure |
| Small southeast part at −1912, −1774 | 17 m², h 3 m, OSM only | Small roof near the court exit. Trees hide most of it | not ours: outside the dormitory shell |

## 3. Facade

The southwest access face has 22 paired openings in groups of eight,
seven and seven, separated by two slim joints in the oblique view.
Read northwest to southeast as
`[1,1,1,1,1,1,1,1,-0.22,1,1,1,1,1,1,1,-0.22,1,1,1,1,1,1,1]`.
Four upper rows sit above a ground row on a grey plinth. Put the double
entry in the ground row near the northwest joint and the circulation
glazing against the joint. Use a mullion on the upper two room rows
and shaded unbarred casements below to stay within budget.

Both ends use `[1,1,1]` with wide blind margins. The southeast end
takes lean casements and the quieter northwest end takes flat panes.
Use 22 columns of flat panes on the northeast garden face and a
sparse basement row where the base meets the grade. The trees obscure
parts of the southwest base, so the entry's position is approximate.

## 4. Roof

`dom_studencki_4_top.png` shows a near-flat grey field with a modest fall
to the long edges and no attic above the ends. Set 14 primary groups about 1–3 m across and 0.55–1.9 m high,
staggered toward both sides of the centre. Ten short companion
stacks give the groups the clustered outline seen in the top view. Darken the
vents enough to distinguish them from the membrane at driving zoom.

## 5. Colour and material

Use chalk-grey plaster `#d9d7cd` (M_STONE), an exposed grey base
`#939089` (M_STONE) and warm white frames `#f6f4ee` (M_STONE).
Use muted blue-grey glazing (M_PANE). Roof membrane is
`#808c98` with darker grey vent walls `#636a70` in M_STONE.
The facade tones come from the orbit views, with Mapillary used for
the foreground block and the access gap in `refs/dom_studencki_4/photos/`.

## 6. Ground

The double entrance sits on the southwest access side. Keep the small
steps and the adjoining accessible ramp within the forecourt. Use a
small unlit `AKADEMIK 4` plaque without a university crest. Keep
collision on the perimeter of the solid building and the entrance path open.

## 7. Night and hours

Night check: no night photo (university and address searches yielded daylight or interior references), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | double doors on the southwest access face | warm cream | dusk to dawn | kit_lobby |
| stairwells | circulation glazing beside the main entry axis | warm neutral | all night, dimmer after midnight | kit_stair_strip |

By day and in rain: Low sun warms the southwest face. In rain the entrance reflects on the path while scattered warm room lights read above it.

## 8. Detail level and budget

L2 triangle budget 1550. The massing estimate was 1402. The measured
massing and revised bay counts give a facade plan of 1546 triangles
including allowance for the ground detail and letters. The pane line
counts simple rear panes and the 44 individual mullion quads.

```sh
python3 -I tools/facade_budget.py casement:124 panes:180 shade:6 canopy:1 stair_strip:2:2 letters:42:1 --base=320 --budget=1550
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | stepped prism and exposed base | 84.3 × 13.6 × 18.0 m | named Zamenhofa 10A footprint | M_STONE chalk plaster and grey base | Narrow five-level profile |
| roof | shallow hipped cap and 14 exhaust groups with ten short companions | 0.48 m roof rise, exhausts to 1.9 m above roof | distributed along both halves | M_STONE grey membrane and grey vent walls | Silver-grey top with staggered exhausts |
| rooms | kit_casements, kit_panes, kit_rhythm | four upper tiers and ground row | southwest face and both ends, pane grid to the garden | M_STONE white frames and M_PANE | Paired room openings, continuous pale wall |
| entry | kit_canopy, kit_lobby and small plaque | one double entrance, low ramp | southwest access lane | M_STONE and M_PAVILION | Warm light behind the doors |
| stair | kit_stair_strip | upper circulation floors | near entrance axis | M_PANE | Narrow vertical break in the room rhythm |
