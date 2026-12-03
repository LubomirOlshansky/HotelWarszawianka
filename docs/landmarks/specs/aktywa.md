# Ministerstwo Aktywów Państwowych

This address is retained for links to the ministry spec. The model is registered
as `min_aktywow`, and [its current spec](min_aktywow.md) is reproduced below.

## 1. Identity

The postwar ministry at Krucza 36 / Wspólna 6 fills one block with four
connected stone ranges. Its long, tree-lined Krucza wall has close-set
window piers. Two end pavilions frame the deep Wspólna entrance recess.
A rectangle of salmon coping surrounds the charcoal roof and a second
rectangle marks the long open courtyard. A small square plant room
breaks the attic silhouette at the northeast corner.
[Ministry contact page](https://www.gov.pl/web/aktywa-panstwowe/dane-kontaktowe)

## 2. Massing

3D check: refs/min_aktywow/3dtiles/min_aktywow_top.png 2026-12-01

The reference set for the December 1 brief was regenerated on December 3,
as recorded in its `SOURCES.md`. Map survey:
`python3 -I tools/massing_parts.py -455,550,-301,728 --heights`.
The named outline comes from `centrum.json`. Local u runs east along
Żurawia from (−418.8, 582.2) and local v runs south along Krucza.
Use the principal wall lines. The street ranges share a 26.5 m coping
above the Krucza grade and meet at the corners without gaps.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named shell at (−380, 614) | 24.1 m tag, 87 corners, 56 × 80 m, 4,230 m². LoD2 has 27 m over 1,074 m² and 29 m over 1,786 m² | Continuous four-wing ring. Seven levels including the taller ground floor, about 7 × 3.7 = 25.9 m, plus roof edge | fixed: use the 26.5 m outer coping, split the roof levels and simplify sub-metre pier offsets |
| West range, Krucza | Long side of the same outline | Seven levels over the street. Flat charcoal terrace with a salmon edge | match: keep the long, straight street wall and a continuous 26.5 m roof edge |
| North range, Żurawia | North end of the outline; centre inset 1.6 m behind the ends | Seven levels, broad north roof bar and a shallow centre recess | match: keep the north returns and common coping height |
| South range, Wspólna | South centre recessed about 4.6 m | Seven levels. Recessed entrance front and two projecting end pavilions with flat charcoal roofs at the common coping | match: preserve both end pavilions and the open approach |
| East range, service side | Long side of the same outline | Seven levels. Straight stone elevation above the red service strip and its own flat charcoal terrace | match: end the tall stone range against its service strip |
| Open courtyard | Filled in OSM; LoD2 shows a central gap | Rectangular opening runs from the attic roof to a paved court with full-height inner walls | fixed: open a 27.6 × 47 m court through both roof levels |
| Setback attic | Higher LoD2 band near 29 m | A short eighth level runs around the court. Dark flat roof, salmon flashing along the court rim, broad lower terrace around it | fixed: widen the lower terrace to about 5 m along the long sides; keep the attic top at 29.1 m and add the shallow U-shaped roof seam |
| Northeast plant room | Raised LoD2 patch near (−375, 580) above the attic | Pale flat-topped box tucked above the northeast bend, with a smaller stack beside it | fixed: place an 8.4 × 5.3 m room 3.2 m above the attic, with a 1.8 m stack |
| North roof vents | Small roof elements with no separate OSM outlines | Short rows of low light-grey vents west of the plant box | fixed: group the low vents in two rows on the north bar |
| East service strip | Outside the named shell; no separate volume in OSM | Low terracotta platform along the east wall, with a notch by the ramp and a clear lane beside it | fixed: keep the raised strip against the ministry and end it before the north corner apron |
| Part at (−370, 719) | 37.3 m tag, 25 corners, 52 × 18 m, 842 m²; LoD2 roof about 46 m | Tall hotel bar behind the lower Wspólna wing | not ours: Mercure tower across Wspólna |
| Part at (−441, 724) | 27.4 m tag, 4 corners, 65 × 10 m, 665 m²; LoD2 low surface about 1 m | Low street-edge surface on the far southwest side | not ours: separate plot beyond Wspólna |
| Part at (−338, 714) | 24.1 m tag, 5 corners, 41 × 15 m, 609 m²; LoD2 roof about 29 m | Far wing south of the ministry | not ours: separate Mercure wing |
| Part at (−373, 679) | 24.1 m tag, 19 corners, 56 × 15 m, 660 m²; LoD2 roof about 28 m | Pale hotel bar immediately across the Wspólna carriageway | not ours: Mercure north wing |
| Part at (−307, 709) | 4.3 m tag, 7 corners, 8 × 7 m, 51 m²; LoD2 roof about 4 m | Small low structure in the southeast background | not ours: separate plot beyond Wspólna |
| Part at (−349, 698) | 4.3 m tag, 4 corners, 35 × 25 m, 874 m²; LoD2 roof about 5 m | Low inner volume behind the hotel front | not ours: Mercure inner range |
| Part at (−447, 726) | 4.3 m tag, 4 corners, 65 × 2 m, 149 m²; LoD2 roof about 4 m | Narrow low element on the far southwest side | not ours: separate plot beyond Wspólna |
| Part at (−315, 654) | 3.0 m tag, 5 corners, 4 × 3 m, 13 m²; OSM only | Detached feature by the southeast apron; tree cover obscures its exact shape | not ours: outside the office ring and its service strip |
| White-roof block across the east lane | Independently mapped Wspólna 2/4, centred east of the survey box | Pale roof around three courts and a separate street entrance | not ours: existing `min_funduszy` site |
| Buildings across Żurawia and Krucza | Separate plots beyond the survey box | Tall, pale ministry and city blocks across the two carriageways | not ours: surrounding streets' own buildings |

## 3. Facade

Six office rows sit above the taller granite base. The top office row
finishes at the muted salmon coping. Group the west openings around
the two heavier break piers. The street ground floor takes taller
openings and the taller public doorway. Keep the flat stone returns at
the Wspólna and Żurawia recesses blind. The attic takes smaller inset
windows. Bay grouping reads from the street photos and the square face
views. [Krucza](https://www.mapillary.com/app/?pKey=4063008803923364),
[Żurawia](https://www.mapillary.com/app/?pKey=1788069264860244),
[Wspólna pavilion](https://www.mapillary.com/app/?pKey=499766948863982),
[Wspólna entrance](https://www.mapillary.com/app/?pKey=810123020211932).

| Face | `kit_rhythm` in the direction along the front |
| --- | --- |
| Krucza | `[1,1,1,1,1,1,1,-0.45,1,1,1,1,1,1,1,-0.45,1,1,1,1,1,1,1]` for the three seven-bay groups, including the blind pier widths |
| Wspólna | `[1,1,1,1]` on each end pavilion and `[1,1,1,1,1,1,1,1]` across the recessed centre. The short return walls are blind |
| Żurawia | `[1,1,1,1]` on each end and `[1,1,1,1,1,1,1,1]` in the middle; keep the shallow returns blind |
| East service wall | Three seven-bay groups separated by blind piers. Use every other measured axis for plain panes across all six office levels |
| Courtyard | The reference shows 11 bays along each long wall and seven per end. Render four and two respectively on the two upper rows visible from the orbit |

Use `kit_casements` with ivory frames and slate glass. Dress twelve
driving-height openings near Krucza and Wspólna with mullions or darker
heads. Use `Bars.NONE` and no sills on the other street casements.
Place `kit_lesenes` at the larger breaks and `kit_shade` beneath the
cornice, the ground-floor glass head and the deepest window heads.

## 4. Roof

The top view and the west and east orbits show two nearly flat charcoal
levels. The lower terrace wraps the setback attic. Set the attic about 5 m
in from the two long external walls, 4.6 m from the northern end and about
3 m from the recessed Wspólna front. The salmon metal flashing traces the
outer edge and the rim of the court. Keep the upper roof unbroken around
the court. A thin salmon seam runs along the west, south and east roof and
stops before the north plant bar. Put the pale northeast plant room, its
small stack and two low rows of grey vent groups on the north roof.

## 5. Colour and material

Wall is warm-grey limestone `#c5bfb1`. Accent and plinth are grey-taupe
granite `#82796f`. Window frames are light ivory `#e5e4da` with slate
glass `#5d6d77`. Across the roof use graphite `#535760` and salmon
flashing `#d18f86`. The low east platform is terracotta `#9c6663`. Use
shared M_STONE for shell and roofs, M_PANE for office glass and M_PAVILION
for the main vestibule.

## 6. Ground

Use the pavement grade on Krucza. Keep the Wspólna approach clear under the
entry canopy and its flag. Put the employee portal in the Żurawia centre.
Use collision along the four ranges, both sets of returns and the raised
east platform. Leave the centre of the paved court and the lane beside the
eastern block clear. [Ministry description of the building and entrances](https://www.gov.pl/attachment/11f1fc06-57b6-4541-9fa0-24c2c5be117a)

## 7. Night and hours

Night check: no night photo (searches for the ministry, the former treasury building and the address returned daylight or unrelated images), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Stone at the public Wspólna frontage | Warm cream, fading towards the coping | all night | `kit_flood(FLOOD_CREAM)` |
| lobby | Recessed public entrance facing Wspólna | Warm amber behind grey glazing | all night | `kit_lobby` |

By day and in rain: Low sun warms the west stone and the west-facing
slate glass mirrors the sky. Wet Wspólna paving catches the amber door
and street lamps. Keep the ordinary office panes mostly dark late and
the stone wash below the brightness of the lit windows.

## 8. Detail level and budget

L2, triangle budget 3000. The pre-build plan is 2,992 triangles including
an initial 320 allowance for the shell and roof. The massing pass measures
326 triangles. Six triangles come from the original headroom, and two
remain for the lobby pane. The street
count allows for 318 office openings, 49 ground openings and 20 attic
openings. The 90 bare pane allowance is for the courtyard and east
service wall. Phase 1 renders the turntable and reference comparison.
After sign-off, the facade check uses day, dusk, night and dead-of-night
closeups at driving zoom.

```sh
python3 -I tools/facade_budget.py casement:375 casement_dressed:12 panes:90 lesenes:1:24 shade:12 canopy:1 gateway:1 --base=320 --budget=3000
```

Phase 2 keeps the 3,000 cap and counts the measured shell. The 406-triangle
allowance here includes the 326-triangle shell, the bars and sills on
twelve casements, two square portals, vestibule glass, flag and plaques.
The entry light wash reuses the wall's triangles.

```sh
python3 -I tools/facade_budget.py casement:387 panes:90 lesenes:1:16 shade:14 canopy:1 --base=406 --budget=3000
```

The measured first build used 2,980 triangles. The visual pass spends the
20 remaining triangles on five shadow bands each on Krucza and the recessed
Wspólna front, where the photos show horizontal stone courses between rows.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | Four ranges and open inner walls | 56 × 80 m envelope to 26.5 m | Named outline | M_STONE limestone and granite | Long Krucza wall and stepped end pavilions |
| roof | Flat perimeter deck and setback attic ring | 26.5 and 29.1 m | Around the 27.6 × 47 m court | M_STONE graphite and salmon | Double roof line and open court |
| plant | Box and low vent banks | 8.4 × 5.3 m main box | Northeast corner and north attic bar | M_STONE pale grey and graphite | Raised box interrupts roof silhouette |
| service | Low notched flat platform | About 5.7 m wide and 0.8 m tall | Against the east range | M_STONE granite and terracotta | Raised strip separated from the other block |
| street | `kit_rhythm`, `kit_casements`, `kit_lesenes`, `kit_shade` | Six office rows above the ground floor, with a short attic | Krucza, Wspólna and Żurawia | M_STONE and M_PANE | Dressed stone grid above the granite plinth |
| court | `kit_panes` | Plain rows within budget | Four inner walls and the service face | M_STONE and M_PANE | Punched openings in the side and court walls |
| entry | `kit_gateway`, `kit_canopy`, `kit_lobby` and `kit_flood` | Ground storey | Wspólna main entrance and Żurawia employee portal | M_STONE and M_PAVILION | Recessed public entrance and warm stone |
