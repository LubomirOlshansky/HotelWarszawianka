# Instytut Matematyczny PAN

## 1. Identity

Śniadeckich 8 has a long pale street wall, a two-row blue-grey mansard and a broad, light roof deck. Small rooftop housings run along either side of a central service path. The ends touch the adjoining tenements. [IMPAN visitor guide](https://www.impan.pl/instytut/dojazd/conf-guide-2-1-.pdf)

## 2. Massing

3D check: refs/impan/3dtiles/impan_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -682,1338,-582,1414 --heights`. The capture's source log is dated 2026-12-04. Use the named outline. From (−637.5, 1395.6), the frontage runs 47 m northeast along (0.769, −0.639), with about 20 m depth and a small northeast rear step. Keep the two party lines.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Śniadeckich body at −627, 1377 | 948 m², 14 corners, tag 20.8 m, LoD2 roof bands 22–28 m | Four light masonry rows above the street, including the ground row. Tall floor spacing and a strong break at the mansard foot | fixed: clean the mapped ring and place the masonry eave at 19.0 m accounting for the tall floors and parapet |
| Blue mansard | Upper bands within the named outline | Two rows at about 3.7 m per storey, under a broad nearly flat pale deck. Street roof edge projects slightly, with the plane pulled in above | fixed: set back the deck 2–3 m at the long edges and bring its top to 26.4 m |
| Rooftop service groups | Small LoD2 irregularities on the high band | Low dark housings in two files on the pale deck, plus three taller pipes toward its southwest half | fixed: simplify as grouped boxes with the tallest vent at 28.3 m |
| Northeast corner at −593, 1368 | 740 m² apartments, tag 24.1 m, LoD2 about 26–28 m | Grey deck and rounded corner roof at the end of the street | not ours: northeast residential corner and its dome |
| Southwest tenement at −656, 1390 | 494 m² apartments, tag 20.8 m, LoD2 about 26–27 m | Decorated pale tenement with a distinct grey roof adjoining the south end | not ours: southwest tenement |
| Southwest rear wing at −679, 1376 | 188 m² apartments, tag 20.8 m, LoD2 about 27 m | Narrow return behind the southwest tenement | not ours: adjoining tenement wing |
| Yard part at −658, 1365 | 73 m², tag 4.3 m | Low yard structure partly masked by trees | not ours: outside the institute's party lines |
| Opposite residential range | LoD2 across Śniadeckich, centre −610.6, 1404.4 | Tall courtyard walls and passage across the street, seen prominently in orbits and street photos | not ours: existing MDM housing on the other side of the street |

## 3. Facade

The Śniadeckich face has 13 masonry axes, grouped five, three and five. Use `kit_rhythm` with `[0.92,1,1,1,1.05, -0.18, 1,1.22,1, -0.18, 1.05,1,1,1,0.92]` across four rows. Give the entry on the west half an arched opening and a dark foot. Use `kit_tenement_window` with flat stone lintels, small hood accents and pale wood frames. The two roof rows have seven paired groups across the front. Use `[1.1,1,1,1.25,1,1,1.1]` across each row, with two lights in each group and projecting cheeks on the lower row. Roof windows have pale frames on dark blue zinc. The courtyard has plainer cross-bar panes in a regular rhythm and smaller service openings at the end.

## 4. Roof

`refs/impan/3dtiles/impan_top.png` shows a light grey deck, deep blue-grey mansard faces, a long service strip and paired lines of equipment. Group about ten prominent dark housings around that strip. Three dark pipes rise on the southwest half. Keep the deck wide and the two long slopes legible from the driving camera.

## 5. Colour and material

Wall warm limestone plaster `#c4bdab`, accent blue zinc `#487a91`, and frame ivory `#eee9da`. Use pale grey `#b2aaa0` on the deck and muted charcoal `#5d6264` for rooftop equipment. Use M_STONE for walls and zinc, M_PANE for glazing and M_PAVILION for the vestibule.

## 6. Ground

Use collision along the mapped building line. Keep the Śniadeckich sidewalk open in front of the arched entry. The adjoining house and the passage opposite have their own street fronts. Use a small unlit “Instytut Liczb” plaque without institutional marks.

## 7. Night and hours

Night check: no night photo (address, institution and night searches yielded daylight exterior and indoor photos), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed Śniadeckich entrance | soft warm cream | all night, as the visitor guide lists 24-hour access | kit_lobby |

By day and in rain: The southeast street wall picks up morning sun, and the mansard lights mirror the cooler sky. The warm door puts a small reflection beneath the arch while the upper rooms thin out after work.

## 8. Detail level and budget

L2 triangle budget 2000. Phase 2 plan 1818 triangles, including 280 for the shell, mansard, equipment and entrance light. Shots: top and full turntable, then street and court at day, dusk, night and dead of night after massing approval.

```sh
python3 -I tools/facade_budget.py tenement_window:52 casement_dressed:28 panes:60 gateway:1 lesenes:1:10 shade:5 --base=280 --budget=2000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | stepped prism | 47 × 20 m, 19.0 m to eave | named Śniadeckich ring | M_STONE warm limestone | Long pale street wall with two party ends |
| mansard | sloping prism with flat cap | 7.4 m tall, about 2–3 m transverse inset | over body | M_STONE blue zinc and light grey cap | Two blue roof rows and broad deck |
| plant | low boxes and three pipes | 0.35–1.9 m tall | both sides of deck path | M_STONE charcoal | Flat roof broken up by service housings |
| street | grouped stone windows and panels | 13 axes through four masonry rows and seven paired groups in each roof row | southeast front | M_STONE and M_PANE | Restored window rhythm and attic lights |
| yard | punched glazing | up to 60 panes | northwest wall and visible rear return | M_PANE | Plain court elevation |
| entry | arched recess and glazed door | one bay, about 3 m high | southwest half of street face | M_STONE and M_PAVILION | Institute entrance |
