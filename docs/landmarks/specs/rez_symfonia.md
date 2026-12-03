# Rezydencja Symfonia

## 1. Identity

The 1999–2001 residential wing at Okrzei 23 wraps the east side of a
shared courtyard. Three runs of stacked balconies and pale concrete
rise behind the retained terracotta brick wall of the Rubinstein steam
mill. The red-and-white office wing to the north has its own map outline
and site. [Okrzei 23 building history](https://www.twoja-praga.pl/praga/ulice/3089.html)

## 2. Massing

Start at (596.7, −1801.9), with u following Okrzei northeast along
(0.813, −0.582) and positive v toward the street. Preserve the L-shaped
plan, its open corner toward the courtyard, and the seam against Symfonia.
Measurements use `python3 -I tools/massing_parts.py 540,-1850,661,-1763 --heights`.

3D check: refs/rez_symfonia/3dtiles/rez_symfonia_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Rezydencja Symfonia main Okrzei and east ranges, 619, −1817 | Named apartments, 16 corners, 42 × 37 m, 891 m², tag 24.1 m. Main LoD2 deck about 24 m | Ground base with six upper residential levels, about 22.4 m at 3.2 m per storey plus a taller base. Grey flat deck turns the east corner and leaves the court open | match: 23.5 m to the deck and the L plan |
| West shoulder at Okrzei | Same outline, LoD2 18 m over about 90 m² | Lower stack beside the old tenement with its own flat grey deck, about five to six levels | fixed: westmost 7.3 m steps down to 17.7 m |
| Roof rooms | Small rises in the same LoD2 run up to about 27 m | Broad light-sided box over the east elbow, smaller raised block at the shoulder and small housing near the north end | fixed: grouped flat caps at 26.4, 24.8 and 24.9 m |
| Mill wall and shallow corner base | Shallow break in the east end of the same outline | Low brick industrial wall with tall arched openings, roughly 5 m high at the east end of Okrzei 23 | fixed: retain the brick plinth and its corner projection |
| Symfonia 596, −1837 | Named separate 637 m² outline, h 20.8 m, LoD2 20–27 m | Flat-roof office wing on Kłopotowskiego closes the north side of the court | not ours: separate row 44 office model |
| 586, −1789 | 362 m², tag 17.5 m, LoD2 about 16 m | Lower warm stucco frontage with a red-brown roof immediately west on Okrzei | not ours: adjoining older frontage |
| 552, −1801 | 476 m², tag 10.9 m, LoD2 15–18 m | Pale institutional range with a light grey sloped roof farther west | not ours: separate institutional range |
| 565, −1772 | 322 m², tag 10.9 m, LoD2 surface 15–16 m at the footprint | Short light grey roof continues the institutional frontage toward Jagiellońska | not ours: west of the housing |
| 577, −1815 | 536 m², tag 10.9 m, LoD2 12–13 m | Low grey-roofed ranges around the next court to the west | not ours: adjoining low ranges |
| 548, −1789 | 133 m² garage, tag 4.3 m, LoD2 about 5 m | Low yard building beyond the pale slope | not ours: garage within the next court |
| 615, −1769 | 90 m² construction outline, tag 4 m, no elevated LoD2 deck | Work plot on the far side of Okrzei | not ours: across the street |
| Manufaktura Praska, 648, −1783 | 1073 m², tag 27.4 m, OSM footprint | Dark pitched perimeter and planted terraces across Okrzei | not ours: Manufaktura Praska |
| 645, −1771 | 3 m² service outline, tag 4.3 m | Minor plant at the opposite development | not ours: Manufaktura Praska service part |
| 652, −1776 | 3 m² service outline, tag 4.3 m | Minor plant at the opposite development | not ours: Manufaktura Praska service part |

## 3. Facade

Facing the Okrzei elevation, read the glazed lower shoulder, a narrow
pale strip, and the main six-floor balcony face. Use the bay widths
`[1.75, 1.25, -0.5, 1, 2, 0.8, 2, 0.8, 2]` with `kit_rhythm`.
The shoulder stops two upper rows sooner. The broad east return uses
`[0.9, 0.85, 2, 0.7, 0.7, 2, 0.7, 0.7, 1.25]` from the mill end
toward the offices, with three balcony stacks and paired punched
windows in the intervening piers. Use open concrete balcony slabs with
dark rails, painted brick spandrels and simple lean casements. Use
regular panes on the inner court faces and a vertical stair strip by
the party wall. The Okrzei 23 Fotopolska view in `refs/rez_symfonia/photos/`
shows the base and balcony depths. The face and orbit views resolve
the upper breaks.

## 4. Roof

In the top view, a dark zinc-grey membrane wraps the courtyard with
thin light parapet lines. The lower western deck has its own edge. The
large box over the elbow and the smaller lift and service housings
have muted grey lids. Keep small vents grouped beside the boxes and
leave the courtyard open to the sky.

## 5. Colour and material

Wall is off-white rendered concrete `#d7d8d3`, accent is the old brick
`#a7624c`, and window frames are dark brown-grey `#4b4039`. Use
`#5c6168` for the flat roofs, `#747b84` for the plant lids, a charcoal steel rail and muted blue-grey
glass. Walls and decks use M_STONE, windows use M_PANE.

## 6. Ground

Keep the low brick mill plinth and shop recess on Okrzei. The low
commercial glass begins beside the surviving masonry. Preserve the
eastern forecourt and the interior court, with collision around the
ground mass only. Set the lobby glass back in the ground face.

## 7. Night and hours

Night check: no night photo (name and address searches found daylight views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed Okrzei-side entrance beside the brick base | warm cream | dusk to dawn | kit_lobby |
| stairwells | narrow court stair slot near the west end | soft warm white | dusk to dawn | kit_stair_strip with flats_warm, kit_crown_band on the lower landing |

By day and in rain: Low sun warms the Okrzei plaster and clay brick. On wet paving the lobby reflection stays below the warm windows.

## 8. Detail level and budget

L2 triangle budget 2900. Pre-build estimate 2624. The base allowance
also covers the floor bands, roof plant and a two-triangle mullion
on 96 street openings.

```sh
python3 -I tools/facade_budget.py casement:96 panes:66 balcony_run:63 shopfront:5 stair_strip:1:7 shade:17 canopy:1 --base=542 --budget=2900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | L-shaped prism | 42 × 37 m overall, 23.5 m high | east and Okrzei ranges | M_STONE off-white | Open courtyard corner |
| shoulder | stepped prism | 7.3 × 13.7 m, 17.7 m high | west end on Okrzei | M_STONE off-white | Lower balcony block |
| plant | three flat prisms | heights to 26.4 m | east elbow, shoulder and north end | M_STONE grey | Raised roof boxes |
| mill | brick plinth and arched openings | 22 m long, 5.1 m high | east Okrzei frontage | M_STONE clay brick | Surviving mill wall |
| balconies | kit_balcony_run and kit_casements | six upper rows at 3.2 m | two outer residential faces | M_STONE and M_PANE | Deep balconies and thin piers |
| base | kit_shopfront, kit_canopy and kit_lobby | ground level | street and east forecourt | M_STONE and M_PAVILION | Shop glass and entrance |
