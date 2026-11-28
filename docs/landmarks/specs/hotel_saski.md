# Hotel Saski (Plac Bankowy)

Site `hotel_saski` covers the mapped building `b12827` at Plac Bankowy 1.
The outer plan comes from the named ring in `centrum.json`. GUGiK footprint 3287
and its corresponding run in `lod2.bin` give the roof profile and courtyard.
The local 3D Tiles face views give the street bays and the top view gives the dormer layout.

## 1. Identity

The former Kossecka house gained its classicist front on Plac Bankowy in the 1820s.
Rebuilt as Hotel Saski after the war, it was later restored for office use. Its rounded
corner, arched street-level openings and zinc-grey roof distinguish it from the neighbouring blocks.
[Bankowy 1, Fotopolska](https://fotopolska.eu/Warszawa/b83004,Bankowy_1.html)
[Warsaw Architecture Award, renovation and street photos by Piotr Krajewski](https://www.nagroda-architektoniczna.pl/nominations/hotel-saski/)
[Plac Bankowy 1 renovation and courtyard, with comments from the designers](https://builder4future.pl/2018/05/09/metamorfoza-placu-bankowego-1/)

## 2. Massing

Plan coordinates are game metres east and south. The plan starts at the southwest
corner `(-1457.3, -846.4)`. On each face, start looking along the wall with the street
on the kit's positive-v side, so local u advances along the facade and v points out.
Take grade once at the middle of the 22.2 m Plac Bankowy face and sink the walls to
0.6 m below the lowest terrain on the ring. Heights below are above that grade.

| Block | Plan in metres | Height |
| --- | --- | --- |
| Plac Bankowy range | 22.2 m straight facade and a rounded 18 m return to the north | 16.1 m eave, 20.2 m roof shoulder |
| North range | 46.1 m angled run beyond the curve | same eave and shoulder |
| East range | about 42 m from the short northeast return to the south party wall | same eave and shoulder |
| South range | 59 m skewed wall, largely shared with the adjacent building | same eave and shoulder |
| Court | skewed void about 38 × 16 m at widest, with a shallow step on the north | open to grade, court walls to 20.2 m |

The mapped outline spans x −1457.3 to −1396.2 and z −889.1 to −844.1. Keep its full
ring for collision and simplify sub-metre wall offsets in the visible shell. The photo
front's eaves are 15.7–16.4 m. GUGiK gives y 24.9–25.6 m at the eaves and about y
29.45 m on the high roof around the court, above a base near y 9.3 m.


3D check: refs/hotel_saski/3dtiles/hotel_saski_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| perimeter block round the court | outline 61.1 x 45.0 m; model 61.9 x 45.8 x 20.8 m | 3D mesh height p50 16.8, p90 18.9, max 20.8 m | match |
| curved north-west corner on Plac Bankowy | rounded return | rounded corner | match |
| inner court | open court with 3 to 9 axes per face | open court | match |
| roof | grey hipped roof, was dark with 9 dormers | lighter grey roof, dormers along every street slope | fixed: lighter grey roof, 31 dormers |
| neighbours | photo front b12827 is replaced by the site | the blocks on Plac Bankowy and Elektoralna are separate | not ours: separate buildings |

## 3. Facade, base to top

- A dark grey stone plinth and shallow rustication sit below the 4.8 m string course. Alternate
  the square's large arched openings and smaller rectangular lights. On the north and east, use
  rectangular glazing and centre entrances under shallow first-floor balconies.
- The two masonry storeys above street level start at 5.96 and 11.55 m. The first has the taller
  casements and alternating stone heads on the square. Put cross bars on the upper casements and
  a T on the rectangular ground lights. Carry shade below the top cornice and above the street glass.
- Use flat panes in the brick and stone courtyard and at the two ends of the south party wall.
  The short northeast return is blind.

Read the lists in each face's kit direction. Negative widths take up space at a pier, blind wall
or doorway. The ground-floor list uses the same axes as the upper storeys, with the indicated
entry made negative so its door replaces the pane.

| Face | Ground floor | First and second masonry storeys, each |
| --- | --- | --- |
| West, Plac Bankowy, north to south | Same list with `1.15` made negative for the entrance. Wide slots are arched and the five narrower lights are rectangular. | `[1.12, 0.89, 1.14, 0.88, 1.15, 0.88, 1.14, 0.89, 1.12, 0.99]` |
| Rounded northwest return | `[1]` per facet, arched | `[1]` on each of four facets |
| North, east to west | Same grouped list, with `1.05` made negative for the centre doorway. | `[1.1, -0.28, 1, 1, 1, 1, -0.24, 0.92, 0.92, 1.05, 0.92, 0.92, -0.24, 1, 1, 1, 1, 1, -0.28, 1.12]` |
| East, south to north | Same grouped list, with `1.12` made negative for the centre doorway. | `[1, 1, 1, -0.28, 0.94, 0.94, 0.94, 1.12, 0.94, 0.94, 0.94, -0.28, 1, 1, 1]` |
| South party wall | `[1, 1, 1, -10.2, 1, 1, 1]` | Same |
| Court, starting with the west wall in plan order | `[-1, 1, 1]` on the west wall, with the passage in the first slot. Other ground axes repeat the upper rows. | `[1, 1, 1]`, `[1.05, 1, 1, 1.05]`, `[]`, `[1, 1, 1]`, `[1, 1]`, `[1, 1, 1, 1]`, `[1, 1, 1, 1, 1, 1, 1, 1, 1]` |

## 4. Roof

Hip the zinc-grey street slopes into a broad upper deck around the open court. The GUGiK
shoulder stays at 20.2 m and the eave at 16.1 m. The top and oblique views show about 31 raised
dormers. Use five on the straight west slope, one each on three northwest facets, ten on the
north slope in groups of one, four, four and one, and thirteen on the east slope. Keep the
central north gap and the south roof free of small dormers. Read these as roof groups, with
the smaller flush skylights omitted. Exact dormer sizes and locations are estimated.

## 5. Colour and material

Use cool white plaster `#f0f0ec`, grey stone accent `#b6b2a9`, painted sash `#a0a7a2` and
a deeper grey plinth `#8e8b83`. Use lighter zinc grey `#a9b3bf` for the hips, with a lighter
deck. The courtyard retains warm stone and muted brick. Wall, stonework and roof use `M_STONE`.
The colours are visual matches to the daylight references with allowances for game lighting.

## 6. Ground and night

Collide the mapped outside ring and the court ring. Leave the court open through the roof
and show the passage as a dark arch. This is an office conversion. Group the upper street
casements by storey within each range and light the street entrances through their transoms.

## 7. Detail level and budget

L3, triangle budget 5000. Give the principal facade larger openings and more
pronounced surrounds. Keep court glazing flat and share the site's building surface.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | masonry wall ring | 61 × 45 m, eaves 16.1 m | named footprint | M_STONE, cool white plaster | rounded street corner and continuous plinth |
| elevations | kit openings and bands | two masonry storeys above the ground floor | each street elevation and the two south returns | M_STONE, M_PANE | rusticated arches and rectangular windows |
| entrance | arched entry and shallow balconies | central street bays | Plac Bankowy, north and east faces | M_STONE, grey stone | classical entrances |
| court | inner walls with kit glazing | about 38 × 16 m, top 20.2 m | inside the roof opening | M_STONE, M_PANE | open-air court with brick inner range |
| roof | hipped slopes and upper deck | 4.1 m rise | from street cornices to court walls | M_STONE, blue-grey | low roof follows the bent footprint |
| dormers | small hipped roof openings | about 1.4 m wide | west, northwest, north and east roof slopes | M_STONE, M_PANE | dark attic glazing |

## 9. Omitted details

Shop signs, sculpted brackets, roof seams, rooftop service units, the secondary
roof wells, courtyard stairs and furniture, interiors and the traversable passage.
Trim, the dormer section and the less visible bay spacing are estimates.
