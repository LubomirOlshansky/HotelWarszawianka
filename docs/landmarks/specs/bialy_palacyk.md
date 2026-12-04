# Biały Pałacyk

## 1. Identity

The Earth Museum's White Palace at Aleja Na Skarpie 20/26 is the
cream-white classical house on the escarpment. Its low columned entrance,
long stepped plan, and broad grey hip with two rows of dormers distinguish
it from the rough-stone Willa Pniewskiego across the approach. Tadeusz
Zieliński supervised the 1948–1950 reconstruction.
[PAN Muzeum Ziemi](https://mz.pan.pl/historia-budynkow/)

## 2. Massing

3D check: refs/bialy_palacyk/3dtiles/bialy_palacyk_top.png 2026-12-01

Use only the named 25-corner outline, in a local frame from (301.4, 537.9)
toward (321.6, 531.8), with depth running south. Retain offsets between
roof volumes. The floor line is shared across the range, with the plinth
exposed on the descending park side. The standard review date is above.
The supplied image manifest records the capture on 2026-12-03.

`python3 -I tools/massing_parts.py 255,485,380,608 --heights`

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North pavilion | Biały Pałacyk, one 21 × 40 m outline, 709 m², tag 7.6 m. LoD2 high band about 10 m over 216 m² | Two full rows at roughly 3.2 m each, then an attic inside a tall grey hip across the 21 × 13 m end | fixed: 6.7 m eave and 10.5 m ridge |
| Neck and ridge running south | Same outline, reduced to about 15 m wide. LoD2 intermediate band about 8 m | Lower connecting walls and shoulders under shallow grey roofs. A higher narrow hip runs from the north pavilion toward the crosswing | fixed: 5.7 m shoulders and a central roof rising to 7.8 m |
| Middle crosswing | Same outline, about 16 × 9 m before the next step. LoD2 intermediate band about 8 m | One tall level and a shallow upper band on the park side. Broad low grey cross roof, ridge east–west | fixed: 5.5 m eaves and 7.5 m at the transverse ridge |
| South pavilion and entry projection | Same outline, widened to 20 m at depth 33–38 m with a further 1.8 m entrance projection. LoD2 lower band near 6 m | Lower pavilion under mottled dark zinc-grey pitches. Tree cover breaks the view. A square raised roof feature stands on this end | fixed: 4.8 m eaves, 6.8 m hip and a small raised square cap |
| North roof dormers and stacks | Within the main LoD2 roof, untagged on their own | Four small pale dormer caps per long slope and two short pale stacks at the ridge | fixed: eight small roof projections and two stacks |
| Willa Pniewskiego at 262, 553 | 21 corners, 28 × 14 m, 296 m², tag 10.9 m. LoD2 bands at 8, 11 and 18 m from the lower slope | Pale flat roof over rough-textured stone across the approach, clearly separate in h240 and h300 | not ours: the museum's separate west building at No. 27 |
| Part at 266, 537 | 8 corners, 12 × 5 m, 40 m², tag 4.3 m, LoD2 about 6 m | Low structure in trees at the north end of the villa grounds | not ours: Willa Pniewskiego grounds |
| Part at 257, 568 | 6 corners, 3 × 2 m, 5 m², tag 4.3 m, OSM only | Obscured among trees beside the west approach | not ours: west of the villa drive |
| Part at 263, 572 | 6 corners, 6 × 4 m, 24 m², tag 4.3 m, OSM only | Low object by the curving approach and boulder display | not ours: villa-side grounds |
| Part at 266, 567 | 6 corners, 8 × 2 m, 18 m², tag 4.3 m, OSM only | Small ground-level object in the same outer approach | not ours: across the drive |

## 3. Facade

The west-side Street View and Mapillary runs show the cobbled approach and
screening foliage. Use the 073 face for the exposed west end of the tall
pavilion. Count four punched bays per row. Set `kit_rhythm` to
`[1, 1, 1, 1]`, with the upper sills about 3.6 m over the lower ones.
On its north wall, use the same four-bay count from the available oblique
view, checked again once a clear winter photograph is available. The east
park return has taller stone-surrounded ground openings beneath the eave.
Use four axes on that end and reserve `kit_tenement_window` with a low
lintel for the visible surrounds. Plain upper windows use `kit_casement`
and `Bars.CROSS`. The lower link's partly screened street face reads as
two groups separated by solid wall, with provisional
`[1, 1, -1.1, 1, 1]` rhythm. The wooded rear uses plain `kit_panes`.

At the south entry, make the porch the centre bay in the
`[1, 2.6, 1]` grouping. The signed triangular roof projection sits above
four Tuscan columns from `kit_colonnade`. Use a square `kit_gateway`,
two shallow limestone steps and paired sash on each side of the porch.
[Daylight front and wing photographs](https://zamki.rotmanka.com/portfolio/warszawa-bialy-palacyk-branickich-na-frascati/)

## 4. Roof

From `bialy_palacyk_top.png`, use cool grey metal on the north hip and
darker greys on the shallow roofs to the south. The north hip's ridge
runs east–west. Model four unglazed dormer shells per long slope at
roughly 3 m centres and two ridge stacks. Put the lower hip on the
crosswing, with the raised neck roof overlapping from the north. The
square south cap is about 3 m wide. Its rim and dark centre read in the
top view. Keep the south entrance projection shallow.

## 5. Colour and material

Use cream-white plaster `#e7e3d9`, limestone-grey accent at the plinth
and portal `#a49d8f`, and ivory sash frames `#faf8ef`. Use M_STONE for
plaster, roofs and stone. Use `#858884` on the north roof, `#777d7e` on
the lower hip, and grey-blue `#666e75` at the south end. Use M_PANE
glazing in grey `#60666a`.

## 6. Ground

Keep the curved approach, scattered boulders and park grade in the city
data. Put collision at the walls and the entry's footprint. The entrance
faces the south end of the drive. Keep a dark door behind the small
portico, with the treads inside the projection clear of the path.

## 7. Night and hours

Night check: no night photo (address and museum searches returned daylight exteriors and event listings), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | white entrance pavilion and porch stone | soft cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | recessed main entrance under the portico | warm amber | dusk to late evening | kit_lobby with M_PAVILION, closes |

By day and in rain: Low sun warms the plaster facing Na Skarpie. The recessed amber doorway is the brightest part of the portico and catches the cobbles when wet. Keep most sash dark and concentrate the cream wash behind the columns.

## 8. Detail level and budget

L2 triangle budget 1375. The pre-build plan is 1230 triangles, with
510 for the roofs, shell, cap and entrance structure. Review the massing
turntable and top comparison first, then the four-side facade sheet and
its dusk, night and dead-of-night rows after the facade pass.

```sh
python3 -I tools/facade_budget.py tenement_window:16 casement_dressed:24 panes:24 shade:14 gateway:1 chimney:2 --base=510 --budget=1375
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| north pavilion | prism and hip | 21 × 13.4 m, ridge 10.5 m | north end | M_STONE cream and zinc | Tallest block |
| neck | recessed prism and shallow hip | 15 m wide with 6 m raised central roof | between north and middle | M_STONE zinc | Height and width drop |
| crosswing | low transverse hip | 16.5 × 9.3 m, ridge 7.5 m | at the south end of the neck | M_STONE grey zinc | Roof turns across the plan |
| south pavilion | low stepped hipped block | 20 m wide with 3 m square cap | south end | M_STONE dark zinc | Shaded second end |
| roof projections | eight dormer caps and two stacks | about 1.6 m wide each | north hip slopes and ridge | M_STONE light grey | Paired dormer rows |
| entrance | kit_colonnade, kit_ledge and kit_gateway | about 8 m wide and 1.8 m deep | south projection | M_STONE limestone and M_PAVILION | Four columns and triangular head |
| openings | kit_rhythm, kit_tenement_window and kit_casements | four axes on the north pavilion west return | walls above the plinth | M_STONE and M_PANE | Classical punched window groups |
