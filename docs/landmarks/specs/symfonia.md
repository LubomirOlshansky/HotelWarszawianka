# Symfonia

## 1. Identity

The Kłopotowskiego 22 wing houses offices and ground-floor services.
Red tile fields flank long bands of pale frames, and a raised grey
roof spine sits behind the street parapet. The office wing shares its
courtyard and joins the residential wing at the east end.
[Building history and use](https://www.twoja-praga.pl/praga/ulice/6033.html)

## 2. Massing

Use the named outline from (575.9, −1832.8), with u northeast along
(0.813, −0.582) and positive v toward the court. Keep the court-side
step and the attached corner against the flats. Measurements use
`python3 -I tools/massing_parts.py 534,-1875,626,-1796 --heights`.

3D check: refs/symfonia/3dtiles/symfonia_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Symfonia main office bar, 596, −1837 | Named outline tagged apartments, h 20.8 m, 12 corners, 42 × 16 m and 637 m². Principal LoD2 deck about 24 m | Ground level and five upper office rows, 6 × 3.7 m plus taller ground and parapet. Long flat grey deck steps toward the court | fixed: 23.5 m main deck and office lighting profile |
| West shoulder | About 42 m² around 20 m in the same LoD2 outline | Lower roof over the end bay and its adjacent blank red panel | fixed: west end at 19.9 m, recessed stair head behind it |
| Setback spine | About 249 m² in the 27 m LoD2 band | Long flat setback with pale walls above the deck, about one floor tall, alongside the court | fixed: 26.7 m spine behind a roughly 4 m street-side setback |
| Court stair head | Local projection in the same run | Small raised light box and vertical stair enclosure at the west court corner | fixed: 25.5 m stair head off the spine |
| Rezydencja Symfonia 619, −1817 | 891 m², h 24.1 m, LoD2 18–25 m | Angular residential wing with stacked balconies and separate roof boxes | not ours: separate row 44 housing model |
| 557, −1871 | Government slab, 1612 m², tag 24.1 m, LoD2 bands around 11 and 29 m | Much longer pale institutional slab and low annex across Kłopotowskiego | not ours: north of the road |
| 552, −1801 | 476 m², tag 10.9 m, LoD2 15–18 m | Pale institutional range with a light sloped roof west of the shared court | not ours: adjoining institutional block |
| 577, −1815 | 536 m², tag 10.9 m, LoD2 12–13 m | Lower grey decks wrapped around the next court | not ours: older adjoining ranges |

## 3. Facade

The Kłopotowskiego face has a blank west panel, a narrow stack by the
service entry, long rows of glazing framed by rust-red tile and a
broader glazed end bay. From west to east the orbit views read as
`[-1.5, 1, 1, 1.1, 1.1, 1, 1, -0.55, 1, 1, 1, 1.1, 1.3]`.
Use `kit_ribbon` in groups between the blind strips with pale
aluminium frames and shade below the parapet. The exposed east end
beside the flat balconies uses `[-0.65, 1.25, 1.25, -0.5, 0.8]` with
tall central panes and brick piers. The Mapillary forecourt and
Fotopolska east-end photos in `refs/symfonia/photos/` confirm the ground
services and the seam. The north-front count uses visible rows in the
orbits because trees obscure the street photos. Court windows can
follow a regular grid except at the vertical stair strip.

## 4. Roof

Two low dark membrane decks show west of the long light-sided
setback spine in the top reference. The spine has a grey membrane
with a few grouped vents. Keep the stepped court edge and the raised
west stair head distinct.

## 5. Colour and material

Wall is muted terracotta tile `#a16961`, accent is pale concrete
`#d8d7ce` at the stair and setback, and frame is grey aluminium
`#929b9e`. Use blue-grey glazing, slate membrane `#595f67` on the main
deck and lighter grey `#737b85` on the upper decks.
Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

The services and medical centre occupy the lower glass bands near
the east forecourt. Keep the west entry recess and the access to the
court clear of new paving or props. Use collision on the solid ring.

## 7. Night and hours

Night check: no night photo (Kłopotowskiego address and name searches yielded daylight views), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | ground-floor Kłopotowskiego entrance | warm neutral | dusk and evening | kit_lobby with closes |
| stairwells | west court stair head | neutral white | evenings, sparse late | kit_stair_strip with office_rows |

By day and in rain: A low western sun warms the west tile panel and the blue-grey ribbon glass picks up the sky. Wet paving catches the entrance light while the office rows thin out.

## 8. Detail level and budget

L2 triangle budget 1300. Pre-build estimate 1119 for the whole site.

```sh
python3 -I tools/facade_budget.py ribbon:18:12 casement:26 panes:36 shopfront:5 stair_strip:1:6 shade:12 canopy:1 --base=285 --budget=1300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| bar | stepped prism | 42 × 16 m, 23.5 m deck | Kłopotowskiego outline | M_STONE terracotta | Long office flank |
| shoulder | lower prism | west 7.2 m, 19.9 m high | west end | M_STONE terracotta | Lower end of roof |
| spine | roof prism | 24 × 8.5 m, to 26.7 m | deck toward courtyard | M_STONE pale concrete | Long raised setback |
| stair | roof prism and kit_stair_strip | to 25.5 m | west courtyard side | M_STONE and M_PANE | Narrow service head |
| ribbons | kit_ribbon and kit_casements | five main upper rows | north front and east return | M_PANE blue-grey | Pale horizontal lines in red fields |
| entry | kit_shopfront and kit_lobby | ground level | Kłopotowskiego and east court | M_PAVILION and M_STONE | Ground-floor services |
