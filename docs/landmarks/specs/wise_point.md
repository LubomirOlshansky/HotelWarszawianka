# Wise Point

## 1. Identity

Wise Point, formerly Atrium 1, stands at Aleja Jana Pawła II 17. Its
rectangular office body has a curved blue-glass nose above a three-post
opening, with a lower wing around the rear drive and a pale rectangular
roof crown. LIFE Building is a separate office at number 25.
[Wise Point](https://wise-point.pl/), [Kazimierski i Ryba](https://kir-architekci.com/)

## 2. Massing

3D check: refs/wise_point/3dtiles/wise_point_top.png 2026-12-05

The plan axes start at (−1851, −24), along (0.966, −0.259) and
(0.259, 0.966) into the block. Draw the lower west wing and the open
south end. The tall southern side wall of the nose above its opening
reads as a dark blue curved volume. The two adjoining drives stay
open. Survey: `python3 -I tools/massing_parts.py -1890,-65,-1750,85 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wise Point ownership outline | Named 29 corners, 49 × 68 m envelope | Long office plot, half-round at the south end, with low rear wing | match: replace within the named ring |
| Pale upper crown at −1829, −2 | 4 corners, 879 m², h 60.0 m, begins at 55.0 m | Setback grey plant enclosure with a bright, flat top and darker banks on it | match: 55 to 60 m band and thin rooftop equipment |
| Main shaft at −1829, −1 | 10 corners, 1,291 m², h 55.0 m | Ground and approximately fourteen glass office levels, 15 × 3.7 m ≈ 55.5 m | match: 55 m main shaft |
| Curved south nose at −1814, 25 | 13 corners, 139 m², h 55.0 m, begins at 13.2 m | Blue curved glass blade reaches over the south plaza. The shaded underside and three posts show below it | fixed: separate 13.2 m open undercroft and 55 m curved head |
| First round part at −1812, 24 | 16 corners, 1 m², h 14.2 m | Slender pale post below the outer curve | fixed: make the visible support reach the soffit at 13.2 m |
| Second round part at −1816, 33 | 16 corners, 1 m², h 14.2 m | Slender pale post under the pointed end | fixed: make the visible support reach the soffit |
| Third round part at −1819, 26 | 16 corners, 1 m², h 14.2 m | Slender pale post on plaza side | fixed: make the visible support reach the soffit |
| Thin east part at −1822, −18 | 7 corners, 12 m², h 30.0 m | Narrow light strip at the avenue-front planes | fixed: fold into the shaft silhouette |
| Lower west part at −1849, 4 | 6 corners, 246 m², h 20.8 m | Six rows including ground, dark flat deck with a small L-shaped recess | match: 20.8 m wing beside the drive |
| North tower part at −1856, −49 | 6 corners, 258 m², h 33.0 m | Adjacent grey office across the shared service drive | not ours: Deloitte House |
| North strip at −1844, −41 | 4 corners, 1 m², h 30.0 m | Edge aligned to the neighbouring grey office | not ours: Deloitte House sliver |
| North podium at −1848, −57 | 11 corners, 1,733 m², h 30.0 m | Low bank of the adjacent tower | not ours: Deloitte House podium |
| North small part at −1829, −40 | 4 corners, 6 m², h 3.5 m | Low service object north of the Wise Point footprint | not ours: beside the Deloitte House plot |
| South-west frontage at −1844, 45 | 5 corners, h 14.2 m, LoD2 roof 17–22 m | Dark roof between the rear drive and south frontage | not ours: separate adjoining plot |
| Osnos tenement at −1838, 73 | 35 corners, h 17.5 m, LoD2 roof 17–24 m | Pale and terracotta street building beyond the nose plaza | not ours: existing Osnos model |
| Small part at −1757, 47 | 5 corners, h 3.5 m, 6 m² | Low object beyond the avenue | not ours: public transport grounds |
| East strip at −1754, 38 | 4 corners, 7 m², h 4 m | Low linear roadside object | not ours: opposite transit strip |
| East strip at −1755, 40 | 5 corners, 18 m², h 4 m | Low linear roadside object | not ours: opposite transit strip |
| East strip at −1757, 40 | 5 corners, 18 m², h 4 m | Low linear roadside object | not ours: opposite transit strip |
| East strip at −1758, 40 | 4 corners, 7 m², h 4 m | Low linear roadside object | not ours: opposite transit strip |
| Median strip 1 at −1797, 48 | 4 corners, 8 m², h 4 m | Narrow transit structure within road corridor | not ours: avenue median |
| Median strip 2 at −1798, 48 | 4 corners, 8 m², h 4 m | Narrow transit structure within road corridor | not ours: avenue median |
| Median strip 3 at −1798, 48 | 4 corners, 8 m², h 4 m | Narrow transit structure within road corridor | not ours: avenue median |
| Median strip 4 at −1799, 48 | 4 corners, 8 m², h 4 m | Narrow transit structure within road corridor | not ours: avenue median |
| Roof equipment banks | No separate mapped parts | Long dark bands and a dark shaft at the north-east corner of the pale roof | fixed: small raised banks and a darker low shaft cap |

## 3. Facade

On the avenue face the lower horizontal runs sit between stone piers,
with continuous blue-grey glazing toward the open nose. Use
`[1.1,1,1,1,1,-0.45,1,1,1,1,0.8]` to reserve the wider blind break.
Around the convex southern nose, the two wider facets take two vertical
bays each and the other glazed facets take one each. Continue the corner
glazing in strips above the open lower section. Use
`[1,1.2,1.2,1,1,-0.7,1.2,1.2,1]` across the north return facing the
drive. On the west court, keep longer plain ribbons across the shaft
and lower wing, with roughly nine panes per full ribbon. The low
avenue frame is pale stone around blue-grey glazing, with a shaded
entrance band just above the shops.

## 4. Roof

The top view shows a pale, rectangular metal crown, with a large dark
panel bank set near its centre, a thinner bank along the west side, a
short bank at the north rim and a dark square shaft at the north-east
corner. Set the curved southern roof and west wing below the crown,
with dark grey membrane.

## 5. Colour and material

Use warm grey wall `#a8aaa8`, blue-grey accent `#426175` on the nose
and dark frame `#30383a`. The white-grey crown lid is `#c4c7c8`, with
grey-green mechanical screens and charcoal bank tops. Use M_STONE for
the massing, then M_PANE and M_PAVILION for the lit glazing.

## 6. Ground

Keep the south forecourt open below its three columns. The shops and
entry are on the avenue behind the colonnade. Use collision along the
grounded parts of the footprint and at each column.

## 7. Night and hours

Night check: no night photo (published dusk and night photos could be read in search, but their hosts block download), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glass behind the covered south entry and along the avenue foot | warm white | dusk to dawn | kit_lobby |
| aviation | outer corners of raised roof enclosure | steady red | dusk to dawn | kit_aviation |

By day and in rain: The curved blue front reflects the avenue sky. Wet pavement reflects the entry, with groups of lit offices thinning out late. [Published night view](https://www.urbanity.pl/mazowieckie/warszawa/atrium-1%2Cb932)

## 8. Detail level and budget

L2 triangle budget 2200. Pre-build estimate 1882, including two roof
lights in the 514-triangle base allowance. Check the open end from the
south and from above before adding ribbons.

```sh
python3 -I tools/facade_budget.py ribbon:42:9 panes:124 shade:18 shopfront:10 letters:1:30 --base=514 --budget=2200
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | stepped plan under flat deck | about 49 × 29 m, 55 m high | north and avenue sides | M_STONE warm grey | main office body |
| nose | curved cantilever with soffit | 19 m long, 13.2–55 m high | over the south forecourt | M_STONE blue-grey | open plaza below the convex shell |
| supports | three round posts | about 1.15 m diameter | under the shell | M_STONE pale concrete | visible structural supports |
| west-wing | L-shaped prism | 17 × 16 m, h 20.8 m | rear service drive | M_STONE muted grey | secondary office wing |
| roof | rectangular crown and dark banks | about 22 × 42 m, h 60 m before equipment | main shaft roof | M_STONE grey and charcoal | broad pale cap |
| office-runs | framed glazing bands | shaped by each run | avenue, ends and rear | M_PANE | phase 2 bands and curved glass |
