# Ministerstwo Cyfryzacji, Królewska 27

## 1. Identity

A long, pale four-storey government office facing Ogród Saski. Three flat-roofed wings alternate with two recessed entrance links. Rows of punched windows sit over a darker granite base. Dark vent banks run along the three roof decks. The ministry identifies the eastern doorway as entrance A and the western doorway as B. [Ministry accessibility statement](https://www.gov.pl/web/cyfryzacja/deklaracja-o-dostepnosci)

## 2. Massing

The 15-corner named outline in `centrum.json` centres at (−1035, −502). Use its northwest corner (−1113.7, −468.2) as the origin, and run the long axis east-northeast along (0.90513, −0.42514). The parallel rear edge is 15.9 m deep. From west to east, split the front at 47.1, 61.8, 112.2 and 126.7 m, ending at 177.0 m. The intact rear wall links the five volumes. Four office levels × 3.7 m give 14.8 m to the upper storey band, with the flat main decks at 16.1 m and coping at 16.65 m. The two street recesses run all the way to the roof.

3D check: refs/min_cyfryzacji/3dtiles/min_cyfryzacji_top.png 2026-12-01

The supplied reference metadata records the capture on 2026-12-03. Map survey uses `python3 -I tools/massing_parts.py -1145,-560,-930,-410 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ministerstwo Cyfryzacji outline, −1035, −502 | 15 corners, 177 × 16 m, 2,781 m², tag 14 m. LoD2 ~17 m over 2,383 m² and ~18 m over 334 m² | Five connected flat-roof volumes, three four-storey wings separated by two lower links. The rear edge is continuous beside an open yard | fixed: split the 14 m shell by roof level inside the named footprint |
| West office wing | First 47.1 m of the outline | Four levels, shallow pale roof rim and grey deck with a vent bank. Narrow open seam to the corner tower | match: 16.1 m deck and 16.65 m coping, with the west seam open |
| West link B | 14.7 m span with a 1.30 m street recess | Short lower flat grey deck separated from the adjoining roof banks. Four levels including the base, recessed on Królewska | match: 15.25 m deck and 15.65 m coping, with 1.30 m inset |
| Middle office wing | 50.4 m between the two mapped notches | Four levels and the same grey roof datum as the west wing. The largest mechanical housing stands near the east end of this deck | match: 16.1 m deck and 16.65 m coping |
| East link A | 14.5 m span with a 1.15 m street recess | Second lower flat grey deck, with deeper shadow at the northern edge. Four levels including the ground entrance | match: 15.25 m deck and 15.65 m coping, with 1.15 m inset |
| East office wing | Last 50.3 m of the same outline | Four levels, grey deck with the densest vent bank, mostly blind gable beyond the last row. A narrow open seam separates the adjacent building | match: 16.1 m deck and 16.65 m coping, keeping the east seam |
| Roof plant on the three wings | Included in the ~18 m LoD2 band, with no separate OSM parts | Dark vent rows sit north of the roof centreline with a few staggered units to the south. A larger setback housing interrupts the middle bank. Small clusters sit at the east cap | fixed: set-back vent boxes and one broad central housing, to about 17.9 m |
| Centrum Królewska, −1131, −452 | 21 corners, 641 m², 54 m tag and 52–55 m LoD2 bands | Separate rounded office tower of roughly 14 storeys, immediately west | not ours: the tower uses `blk_238772839` |
| Slim part at −1120, −438 | 28 m strip, 3 m², 54 m tag | Tower-side sliver of the western complex | not ours: Centrum Królewska side |
| Slim part at −1115, −460 | 9 m strip, 2 m², 50 m tag | Tower-facing edge at the narrow west seam | not ours: retain the tower's edge |
| Slim part at −1136, −438 | 9 m strip, 1 m², 50 m tag | Sliver along the south return of the western complex | not ours: Centrum Królewska return |
| Slim part at −1125, −462 | 9 m strip, 1 m², 30 m tag | Sliver along the tower's Królewska front | not ours: Centrum Królewska frontage |
| Housing point block at −1063, −420 | 33 × 25 m, 620 m², 40.6 m tag and ~37 m LoD2 | Tall slab with a green roof, separated by trees and open yard | not ours: separate housing |
| East street wall at −942, −555 | 28 corners, 415 m², 20.8 m tag and 29–34 m LoD2 | Taller pale masonry block with a flat dark roof and projecting corner beyond the east gable | not ours: separate Królewska address |
| Courtyard range at −977, −441 | 52 × 32 m, 828 m², 20.8 m tag and ~22 m LoD2 | Separate angular grey-roofed block south of the east wing | not ours: independent courtyard range |
| Courtyard range at −950, −468 | 43 corners, 1,152 m², 17.5 m tag and 21–22 m LoD2 | Irregular pale and pink courtyard block with grey and green roof sections | not ours: independent courtyard range |
| Yard part at −968, −474 | 30 × 7 m, 202 m², 17.5 m tag | Narrow yard-side range among the eastern courtyard roofs | not ours: south of the ministry rear edge |
| Yard part at −983, −489 | 49 × 15 m, 476 m², 17.5 m tag | Yard-side footprint beyond the rear parking. Individual edges are partly obscured | not ours: separate yard-side outline |
| Kindergarten at −1029, −451 | 31 × 12 m, 367 m², 7.6 m tag and ~9 m LoD2 | Detached low rectangular pavilion, grey roof and play yard | not ours: separate kindergarten |
| Low east part at −948, −500 | 12 × 7 m, 81 m², 4 m tag | Small part among the roofs and paving near the east end | not ours: beyond the site edge |
| Park-side part at −1135, −519 | 7 × 6 m, 41 m², 2.8 m tag | Low feature among the park-side trees, across Królewska | not ours: Ogród Saski street edge |
| Small east part at −964, −503 | 6 × 6 m, 38 m², 2.7 m tag | Small yard-side part near the east gable, outside the rear wall | not ours: separate yard structure |

## 3. Facade

The Królewska frontage has a granite ground row and three pale upper rows. Read the full stretches in the supplied orbits and use the street photographs for the paired sashes, entrance recesses and level breaks. The tree cover and mesh netting leave the last east bays provisional. The west-to-east `kit_rhythm` lists follow the three uninterrupted office grids and the wider glazed stair axes between them.

| street span | rhythm west to east | sills above grade |
| --- | --- | --- |
| West wing | `[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]` | 1.15, 4.85, 8.60, 12.25 m |
| Link B | `[1,1.55,1]` | 4.86, 8.45, 11.96 m, with the stair glass above entrance B |
| Middle wing | `[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]` | Same four rows as the west wing |
| Link A | `[1,1.55,1]` | Same upper rows as B, with the wider ground vestibule at A |
| East wing | `[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]` | Same four rows as the west wing |

Use `kit_front_out` for the walls and `kit_casements` on Królewska. Retain the dark two-leaf read with `Bars.MULLION` on the principal street rows and give the first upper row individual stone sills. Use `kit_ribbon` on the wide stair landings and `kit_shade` under the crown and entrance overhangs. The gables are largely blind with shallow stone bands. The courtyard side uses four rows of simpler `kit_panes`. The photographs show an office facade throughout.

## 4. Roof

`refs/min_cyfryzacji/3dtiles/min_cyfryzacji_top.png` shows five flat grey decks, with both links one shallow step down and pale edging around the high roofs. The three main vent banks have about 10, 11 and 12 positions from west to east. Some positions are interrupted by larger equipment. Smaller units are staggered behind them, with the largest housing near the east end of the middle wing. The link decks are predominantly clear. Keep roof plant low and inside the coping.

## 5. Colour and material

Use pale limestone `#d7d6cf` for walls, grey granite `#90918c` at the ground and graphite `#343c40` for the frames. The recessed links are a darker stone grey `#a7aaa6`, and the roofs use muted blue-grey `#777f89`. Glazing is blue-grey `#6b8290`. The Mapillary day frames show the finished walls. The scaffold and netting visible in the orbit renders are temporary. Use shared `M_STONE`, `M_PANE`, `M_LAMP` and `M_PAVILION` codes.

## 6. Ground

Keep the sidewalk and both end gaps open. Follow the notched footprint for the building collision. Entrance A has a broad shallow canopy, glazed vestibule and paired flag mounts. Entrance B has a shorter canopy. Both are recessed from the office wing faces along the existing forecourt. The ministry records a ramp left of entrance A. [Ministry accessibility statement](https://www.gov.pl/web/cyfryzacja/deklaracja-o-dostepnosci)

## 7. Night and hours

Night check: refs/min_cyfryzacji/night/min_cyfryzacji_night_1.jpg 2020-06-21

Family: office tower

Profile: industrial

The two night views show isolated cool fixtures just above the base and virtually dark upper rows. Use `kit_night("industrial", top)` at ground level, the dark upper-floor ranks from `public_dark` and warm-neutral entrance glass. The red crown letters and outline lighting belong to the separate corner tower.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed entrances A and B under the street canopies | warm neutral glass | dusk to dawn | `kit_lobby`, `M_PAVILION` |
| edges | discrete fixtures above the granite base along Królewska | cool white | dusk to dawn | short `kit_edge_line` strips, `M_LAMP` |

By day and in rain: Low west light warms the west return and the open south wall. The north windows reflect the cooler sky. When wet, the forecourt catches streetlamp pools and smaller cool white glints and amber entrance reflections.

## 8. Detail level and budget

L2 triangle budget 3000, set at the massing gate. The Phase 2 plan estimates 2954 triangles, including 184 street-wing casements, 20 link casements, two four-light stair ribbons and 208 courtyard panes. The base allowance includes the shell, larger plant boxes, glazing bars, lobby panes and fixtures. Inspect the turntable and the top pair at the massing gate. Inspect the facade from each side at driving zoom by day, dusk, evening and late night after facade work.

```sh
python3 -I tools/facade_budget.py casement:204 panes:208 ribbon:2:4 canopy:2 shade:17 lesenes:1:15 chimney:44 --base=670 --budget=3000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | three flat stepped prisms | 47.1, 50.4 and 50.3 m long, 15.9 m deep, 16.65 m to coping | Królewska frontage and yard edge | M_STONE limestone and granite | Four-storey massing |
| links | two setback flat blocks | 14.7 and 14.5 m long, 15.65 m to coping | Between the office wings | M_STONE grey stone | Lower roof breaks and street setbacks |
| plant | short rectangular vents and mechanical housings | ~1 m stacks and a ~4 m housing | Three lines and staggered groups on the high roofs | M_STONE zinc and slate | Roof read from above |
| windows | `kit_casements` and `kit_panes` | ~1.7 × 1.9 m | Four rows on the long walls | M_PANE with graphite frame | Punched office grid |
| entry | `kit_canopy` and `kit_lobby` | ~6 × 2.4 m main canopy, narrower at B | Recesses on Królewska | M_STONE and M_PAVILION | Two doors and warm vestibules |
| lights | short `kit_edge_line` strips | discrete points | Top of the granite base on Królewska | M_LAMP cool white | Broken line of lights along the pavement |
