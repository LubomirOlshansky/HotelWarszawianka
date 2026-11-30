# Ministerstwo Cyfryzacji, Królewska 27

## 1. Identity

A post-war government office range overlooking the Saxon Garden. Three broad pale blocks
alternate with two darker recessed entrance links. The repeated punched windows, dark granite
foot, and flat grey roofs with rows of vent stacks give the range its profile. The model shows
the finished pale walls documented in the 2026 street views, without the scaffold and netting
visible in the 3D capture. The ministry lists Królewska 27 as its address.
[Ministry address and building access](https://www.gov.pl/web/5g/deklaracja-dostepnosci)

## 2. Massing

The named 15-corner government outline in `centrum.json` centres at (−1035, −502).
Use its northwest corner (−1113.7, −468.2) as the origin, u east along Królewska
(0.90513, −0.42514), and v toward the courtyard. Keep the street notches at u 47.1–61.8
and 112.2–126.7 m, inset 1.3 and 1.15 m. The simplified local plan rounds sub-decimetre
edge jogs. The west, middle and east high wings run to 16.1 m with 0.55 m parapets.
The two narrower entrance links have 15.25 m decks with 0.4 m parapets.

3D check: refs/cyfryzacja/3dtiles/cyfryzacja_top.png 2026-11-30

Map measurements use `python3 -I tools/massing_parts.py -1145,-560,-930,-410 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ministerstwo Cyfryzacji, west block | Inside the named 177 × 16 m, 2,781 m² outline. Tag 14 m, LoD2 roof bands at 17–18 m | Four street rows, a long flat roof with a vent row and a narrow gap to the tower | match the outline and the four-storey 16.65 m parapet, with plant to about 18 m |
| West entrance link | 14.7 m span with a 1.3 m road-side notch | Lower flat deck between the taller roofs, recessed grey entrance and grouped stair glass | match the notch and lower roof |
| Middle block | 50.4 m of the same named outline | Four office rows, grey roof with a long vent row and larger equipment near the east end | match with a separate roof deck and equipment |
| East entrance link | 14.5 m span with a 1.15 m road-side notch | Lower roof deck and darker recessed entrance A under a projecting canopy | match the notch, roof step, and entrance |
| East block | 50.3 m of the same named outline | Four office rows, blind east gable, a broad grey roof with dense vents | match the blind gable and preserve the gap to the older street wall |
| Roof terraces and overruns | Mostly ~17 m roof (2,383 m²), higher band ~18 m (334 m²) over the outline | Parapets and shallow roof plant, with the three full window rows above the granite ground level | fixed with set-back roof plant and parapets. The finished street view shows the top office row in the main wall plane |
| South elevation and open yard | Long rear edge inside the named outline. Mapped volumes beyond it have their own footprints | Full-height south walls on the three ranges, with lower links separating the roofs and a clear yard between the range and rear buildings | match the south wall and lower links, retaining the open yard |
| Centrum Królewska at −1131, −452 and slim parts at −1120, −438, −1115, −460, −1136, −438 and −1125, −462 | Separate 21-corner, 641 m² tower footprint with 52 and 55 m LoD2 levels, plus thin 30–54 m parts | Rounded, roughly 14-storey corner office with its own roof, roughly 5 m west of the ministry's main outline | not ours. The corner tower stays with its existing street-block model, `blk_238772839` |
| Low pavilion at −1029, −451 | Separate 31 × 12 m, 367 m² footprint tagged kindergarten, roof at 9 m in LoD2 | Detached low building beside a play yard, about 30 m south of the ministry wall | not ours. The map and play yard identify the pavilion as the kindergarten |
| Point block at −1063, −420 | Separate footprint, 40.6 m tag and 37 m LoD2 roof | Residential slab with its own green roof south of the yard | not ours. Separate housing block |
| East Królewska street wall at −942, −555 | 28 corners, 415 m², roof around 29–34 m in LoD2 | Taller pale masonry neighbour beyond the east gable | not ours. Separate street address and outline |
| East courtyards at −977, −441 and −950, −468 | Separate LoD2 footprints with roofs around 21–23 m | Older blocks enclosing their own yards toward Zachęta | not ours. Separate courtyard blocks |
| East yard parts at −968, −474 and −983, −489 | OSM-only parts, 202 and 476 m² with 17.5 m tags | Separate yard-side ranges toward Zachęta | not ours. Part of the eastern city fabric |
| Small parts at −948, −500 and −964, −503 | 81 and 38 m², 4 and 2.7 m tags | Low features outside the eastern rear edge | not ours. Outside the ministry range |
| Park-side part at −1135, −519 | 41 m² and 2.8 m tag | Small structure beyond Królewska | not ours. The Saxon Garden and its street edge stay with the city |

## 3. Facade

On Królewska use the following `kit_rhythm` weights in west-to-east order. Count
the upper rows in the three June 2026 views. Trees partly screen the last bays
of the east range and the ground floor. The granite base carries the ground
row, above which three rows of taller casements sit in pale stone.

| span | rhythm | sill heights and glazing |
| --- | --- | --- |
| West block | `[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]` | 1.15, 4.85, 8.6, 12.25 m. Dark two-leaf windows |
| Link B | `[1,1.55,1]` | 4.6, 8.4, 12.0 m. The middle upper row has a wider four-light stair window |
| Middle block | `[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]` | Same four rows as the west block |
| Link A | `[1,1.55,1]` | Same as B, with glazed entrance A below the wider stair window |
| East block | `[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]` | Same four rows as the west block |

Run u east in the plan and reverse the order when facing north. Use `Bars.MULLION`
on the main north casements, and grouped glass in the stair bays. Horizontal
stone seams and a shallow shade at the head tie together each section. Use a
simplified pane grid on the rear, with the same four-storey rhythm and the links
visible between the higher ranges. The east gable has shallow blind vertical
bands and the same granite plinth. The west return is mostly blind behind the
tower. The office faces are built without balconies or loggias.

## 4. Roof

`refs/cyfryzacja/3dtiles/cyfryzacja_top.png` shows three long grey roofs and both
lower link decks. Give each high roof a low pale edge, a row of roughly 11, 12
and 13 vent stacks from west to east, and a few larger plant boxes off the row.
Use small roof-only overruns behind the parapets. Keep the depth of the range
thin and the courtyard south of the built envelope open.

## 5. Colour and material

Pale grey cream limestone `#d7d6cf`, granite base `#90918c`, and graphite window
frames `#343c40` stay distinct. Use blue-grey glazing `#6b8290`, darker grey for
the recessed links, and slate grey `#8a9199` for the flat roofs. Shared
`M_STONE`, pane, lamp and pavilion codes carry the whole mesh.

## 6. Ground

The two stepped links take flat canopies and glazed doors. The main doorway A
has the wider canopy, glazed vestibule and paired flag mounts, as seen in the
daylight entrance photos. Keep the car collision boxes to the five solid ranges
and the courtyard and tower gap open.

## 7. Night and hours

Night check: refs/cyfryzacja/night/cyfryzacja_night_1.jpg 2026-11-30

Family: office tower

Profile: industrial

The reference shows the upper office rows dark, with occasional lit ground
windows and cool points along the stone base. The panes use the kit's sparse
`industrial` lighting ranks (`public_dark` would light the whole ground floor) to reproduce those isolated lit
windows at Evening. The bright lines and red letters in the distance belong
to Centrum Królewska.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Under entrance A and B canopies, with the wider hall toward the east | Warm neutral glass | All night | `kit_lobby`, `M_PAVILION` |
| edges | Discrete wall fixtures around the top of the granite base on Królewska | Cool white | All night | Short `kit_edge_line` strips, `M_LAMP` |

By day and in rain: Low west light catches the west return and the south wall
where the yard is open. The north glass reflects the cooler sky. On wet pavement
the warm streetlamp pools dominate, below the small cool fixtures and warm lobby.

## 8. Detail level and budget

L2 triangle budget 3000. The pre-build estimate is 2694 triangles, rounded
up to the L2 limit. One mesh in the shared building material. The base estimate
includes the mullions, massing, parapets, equipment boxes, and entrance details.

```sh
python3 -I tools/facade_budget.py casement:206 panes:196 canopy:2 shade:9 lesenes:1:14 chimney:36 --base=560 --budget=3000
```

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Three office blocks | Stepped slab | 47.1, 50.4 and 50.3 × 16 m; 16.65 m to coping | Along Królewska | Pale limestone and granite | Long four-storey silhouette |
| Two entrance links | Inset rectangles | About 14.6 × 14.8 m; 15.65 m to coping | Between the blocks | Grey stone | Lower breaks and two doors |
| Office windows | Lean casements and rear panes | About 1.7 × 1.9 m on Królewska | Four rows on the long walls | Graphite frame, blue-grey panes | Punched grid |
| Main entrance | Canopy and glazed vestibule | About 6 × 2.4 m canopy | East recessed link | Granite and pavilion glass | Recognisable street entry |
| Roof plant | Vent stacks and low boxes | Stacks about 0.9 m across | Three bands on the high roofs | Grey stone and sheet metal | Readable roof from above |
