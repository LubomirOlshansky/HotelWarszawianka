# Rynek Starego Miasta and the Syrenka: spec

Sites `rynek` and `syrenka` in `game/scripts/landmarks/old_town.gd` (`_build_rynek`, `_rynek_bands`,
`_build_syrenka`). First written 2026-11-01 without photos; rewritten 2026-12-23 from street photos and
the 3D view. The houses round the square are rynek_houses.md, the Christmas market rynek_swieta.md.

## 1. Identity

1. A closed square of setts, about 90 x 73 m, with pale stone bands and half circles in the floor.
2. The Syrenka in the middle: a small dark bronze mermaid with a sword and a shield on a pale square plinth.
3. Her low round basin with an ochre stone floor.

## 2. Massing

3D check: refs/rynek_reel/3dtiles/rynek_reel_top.png 2026-12-23, with the frame's own view.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Square | open ground between the houses | 90 x 73 m, corners (-854, -1756), (-811, -1797), (-758, -1736), (-800, -1695) | match |
| Basin | pond, r 3.5 m at (-806.5, -1745.5) | low round basin | match: rim r 3.9 to 4.5 m, 0.5 m high |
| Plinth and figure | not mapped | a small dark figure on a pale block | fixed: square plinth, dark bronze |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Syrenka from the south | the square | 0 | refs/rynek_sp/street/map_1026872215390643.jpg; refs/rynek_sp/street/map_1237982959937795.jpg | yes | bronze mermaid with raised sword and round shield, pale plinth, basin at pavement level |
| Floor | the sky | 180 | refs/rynek_sp/street/map_963641348106656.jpg | yes | grey setts, pale bands running along and across, a darker strip by the houses |

## 4. Roof

None. Everything is built with `_no_roof` set, so the roof grid does not see the paving or the statue.

## 5. Colour and material

Bronze #5b4c3c (shade #46392d, deep #33291f, light #86735a); basin floor #c2a06a; rim #ddd5c1, stone
#cfc8b5. Setts and bands: the `RYNEK_*` colours in old_town.gd. All M_STONE, no draw call of its own.

## 6. Ground

One level slab, 3 cm over the highest ground in the square, its sides sunk into the slope; on the low
west side a car sinks into it (a known place in drive_through_known.tsv). Each layer of the pattern needs
its own height: `_cap` gives overlapping tops less than 3 cm apart to the first one. The basin's rim
stops cars.

## 7. Night and hours

Night check: refs/rynek-2026/city_Dgit9xBjW26_00.jpg 2026-12-23

Family: residential grid

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | the mapped street lamps and, at Christmas, the market light the square |

By day and in rain: the low sun reaches the setts through the two southern lanes; wet setts mirror the windows and the market.

## 8. Detail level and budget

L2. Measured 2026-12-23: `rynek` 477 triangles (budget 600), `syrenka` 382 (budget 480).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| paving | slab with layered caps | 90 x 73 m | the square | setts | 1 |
| bands | strips and half circles | 0.7 to 5 m | round the fountain | pale stone | 1 |
| basin | annulus wall and floor | r 3.9 to 4.5 m | fountain | stone | 3 |
| plinth | square blocks | to 2.6 m | fountain's centre | stone | 2 |
| Syrenka | tail, torso, arms, sword, shield | to 6.4 m | on the plinth | bronze | 2 |
