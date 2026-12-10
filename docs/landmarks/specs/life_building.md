# LIFE Building

## 1. Identity

LIFE Building, the former Atrium Tower at Aleja Jana Pawła II 25, is
a thirteen-storey office on a low podium. A dark rounded shell faces
Krochmalna. The tower has rose-beige stone, an avenue-side projecting
glass shaft and a pale rooftop equipment room.
[Kazimierski i Ryba](https://kir-architekci.com/), [LIFE Building](https://www.lifebuilding.pl/)

## 2. Massing

3D check: refs/life_building/3dtiles/life_building_top.png 2026-12-05

Use the named outline centred near (−1907, −338). The local frame
starts at (−1942.8, −358.2) with (0.970, −0.243) across the block.
There is a low podium at the foot of each volume, a shorter pale
Krochmalna shoulder and a dark curved shell tucked around it.
Survey: `python3 -I tools/massing_parts.py -1970,-380,-1870,-292 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| LIFE Building ownership outline | Named 22 corners, 46 × 54 m envelope | The whole tower and podium fit between Ciepła and the avenue | match: use named ring for replacement |
| Podium at −1921, −335 | 9 corners, 1,229 m², h 7.0 m, LoD2 low deck near 9 m | A two-storey masonry base has a dark roof around the tower | fixed: set the main base at 8.7 m |
| South podium at −1914, −320 | 10 corners, 170 m², h 12.0 m | A higher dark service deck flanks the tower, facing the adjacent redevelopment | match: keep the taller miniature podium at the south |
| Stone shaft at −1912, −329 | 16 corners, 536 m², h 41.0 m, LoD2 roof bands to 53 m | About 13 storeys up from the street, 13 × 3.7 m ≈ 48 m. Dark glass on the south wall and pale stone flanking it | fixed: main body to 48.1 m |
| Raised equipment crown at −1911, −334 | 7 corners, 394 m², h 44.5 m with late start | Tall pale mechanical enclosure steps back above the main body, with fans and a small silver top room | fixed: enclosure to 53.1 m and plant top to 55.5 m |
| Rounded north shell at −1915, −344 | 21 corners, 218 m², h 41.0 m, LoD2 near 49 m | Flat dark semicircular cap terminates the glass shell just below the crown | fixed: bring the shell to 46.8 m |
| Shell shoulder at −1912, −348 | 13 corners, 176 m², h 38.0 m, LoD2 35–39 m | A lower north transition shows along the outside of the curve | fixed: join to the dark shell and its lower shoulder |
| Ciepła wing at −1926, −343 | 5 corners, 227 m², h 32.0 m, LoD2 partly 28–39 m | Squarer stone wing of roughly nine storeys, below the tall glass shell | fixed: use a flat 34 m deck |
| West glass strip at −1932, −330 | 4 corners, 24 m², h 38.0 m | Vertical dark flat strip rises through the podium on Ciepła | fixed: separate the projecting strip from the stone mass |
| Avenue cap at −1900, −335 | 10 corners, 49 m², h 44.0 m, LoD2 roof near 52 m | Projecting square lift cap with pale roof | fixed: tower cap to 51.8 m |
| Avenue lift face at −1899, −336 | 7 corners, 7 m², h 41.0 m | Thin dark element under the lift cap | fixed: join to the projecting lift volume |
| Avenue lift shoulder at −1900, −335 | 4 corners, 8 m², h 41.0 m | Pale vertical edge adjacent to the dark lift face | fixed: include the structural flank in the projection |
| South glass strip at −1910, −321 | 5 corners, 32 m², h 44.5 m | Tall glazing between two stone wings on the south face | fixed: use the same shaft height and keep the shallow projection |
| Atrium Centrum to the north | Named outline north of the survey centre box | Roof and two glazed vaults beyond Krochmalna | not ours: existing Atrium Centrum site |
| Redevelopment to the south | Separate plot of former Atrium International | Older, low street wall south of LIFE in the aerial, construction in newer street photos | not ours: separate site across the gap |

## 3. Facade

The avenue has a dark convex glass front with narrow bronze uprights.
Follow the facets with one bay each on the narrow faces and two each
on the three widest faces. The lower part of the west curve sits behind
the stone wing. Keep the projecting lift axis separate with its own
three-bay curtain grid and one narrow bay on each return. Use
`[1,1,-4.9,1,1]` to break the paired casement axes around the broad
south glass and a five-bay run on each exposed side of the stone wing.
The Ciepła shopfront rhythm has nine framed bays, with a narrow blind
break before the last four. Use a small regular group on the back.

## 4. Roof

The top view shows the dark curved nose roof, a flat grey slab over the
Ciepła wing and a pale raised square central enclosure. Two six-fan
banks sit near the south edge of the upper deck. The lift tower cap
projects towards the avenue. Add the central service shed and a few
rectangular metal units where they show above the parapet.

## 5. Colour and material

Use warm rose-beige wall `#b7a596`, dark slate-blue shell accent
`#465868` and near-black brown-grey frames `#383431`. Use a red-brown
stone podium and steel-grey roofs. Build with M_STONE and add M_PANE
and M_PAVILION glazing in phase 2.

## 6. Ground

The dark street level follows the podium with an entrance along the
avenue. Use collision on the podium perimeter. Keep the sidewalk
outside the lift projection, and the crossing at Krochmalna clear.

## 7. Night and hours

Night check: refs/life_building/night/life_building_night_1.jpg 2020-01-18

The night view predates the refit and shows two pale vertical lines
around the rounded shell and a thin blue band at the podium. Keep
those colours subdued against the brighter lobby and letters.

Family: office tower, edge and crown

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | avenue glass under the rounded front | warm white | dusk to dawn | kit_lobby |
| edges | two uprights by the convex shell | pale cream | dusk to dawn | kit_edge_line |
| crown | short podium fascia at the avenue corner | low-saturation blue | dusk to dawn | kit_crown_band with M_LAMP |
| aviation | corners of the tallest mechanical room | steady red | dusk to dawn | kit_aviation |

By day and in rain: Low sun picks out the stone flanks as the convex glass mirrors the sky. Wet paving reflects the entrance and the short blue band, with fewer office rows late.

## 8. Detail level and budget

L2 triangle budget 2300. Pre-build estimate 1805, including two
aviation lights in the 549-triangle base allowance. Use the turntable
to check the curve and high cap before adding the curtain wall.

```sh
python3 -I tools/facade_budget.py curtain:3:96 panes:109 casement:45 shade:18 shopfront:9 letters:1:30 --base=549 --budget=2300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | stepped rectangular plan | around 35 × 48 m, up to 12 m | ground | M_STONE muted brick | wraps the tower's street edge |
| shaft | rectangular stone mass | roughly 30 × 19 m, 48.1 m high | south and along avenue | M_STONE rose-beige | upright tower with projecting lift |
| shell | half-round prism | 46.8 m high | Krochmalna end | M_STONE slate-blue | rounded volume below the pale cap |
| side-wing | rectangular prism | 34 m high | Ciepła side | M_STONE stone | lower shoulder beside curved glass |
| crown | stepped plant enclosure | 53.1 m plus equipment to 55.5 m | upper deck | M_STONE pale grey | broad mechanical cap and fan banks |
| glazing | curved and planar curtain wall | narrow vertical bays | north, east and south | M_PANE | phase 2 glazing and lights |
