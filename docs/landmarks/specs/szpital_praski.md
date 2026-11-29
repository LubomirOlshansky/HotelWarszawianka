# Szpital Praski – Budynek A

## 1. Identity

The pale interwar building on Aleja Solidarności wraps the open forecourt in a
crescent. Its two angled wings, five tall pointed niches, dark tiled base,
punched window rows and low silver hip distinguish the historic front.

## 2. Massing

3D check: refs/szpital_praski/3dtiles/szpital_praski_top.png 2026-11-29

Map surveys: `python3 -I tools/massing_parts.py 278,-2015,418,-1865 --heights`
and `python3 -I tools/massing_parts.py 205,-2035,445,-1825 --heights` for the adjoining grounds.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Budynek A, (339, -1941) | 79 corners, 85 × 98 m, 1,928 m², 17.5 m tag, LoD2 bands 23–24 m | Five visible levels including the dark base, concave street front and convex rear facing open gardens | fixed: retain the curved bar with 20.5 m eaves and 23 m ridge |
| West and east end wings | Angled ends in the same named outline | Integral to the crescent with the same level stack and pale hips, including the Olszowa return | match |
| Central niche group | Continuous curved boundary | Five pointed vertical niches divided by slender plaster piers | fixed: preserve the five-bay centre with taller openings |
| Szpitalny Oddział Ratunkowy, (243, -1900) | 29 corners, 87 × 41 m, 2,054 m², LoD2 bands 16–23 m | Distinct flat tan-roofed emergency range with a narrow connection at the west wing | not ours: separate emergency department |
| Part (362, -1921) | 34 × 23 m, roof 11 m | Lower L-shaped eye-clinic building behind the crescent, touching it at a link | not ours: separate courtyard block |
| Part (379, -1905) | 53 × 19 m, LoD2 bands 16–19 m | Flat dark-roofed clinic wing with red end accents behind the crescent | not ours: separate courtyard block |
| Parts (411, -1925) and (416, -1917) | 11 × 10 m and 11 × 7 m, LoD2 roofs 5–7 m | Small pitched service buildings beside the east end | not ours: separate outbuildings |
| Przychodnia przyszpitalna and Stacja Dializ | (387, -1853) and (431, -1885), roofs 8–14 m | Separate structures across the hospital grounds | not ours: clinic and dialysis station |

The LoD2 box centre (347.58, -1947.60) is just outside the curved footprint.
Use a small run marker in the replacement zone, outside the collision footprint.

## 3. Facade

Follow the curve with shallow segments. From west to east the main elevation has
6 wing openings, groups of 3, 3, 3, 3 and 1 on the west sweep, 5 niches, groups of
2, 3, 3 and 2 on the east sweep, and 6 on the east wing. Use `kit_rhythm` with
room for a pier at ends and wider gaps beside the niches. Both short end faces
carry four openings per row. In the street photographs the lower plaster row has
round heads, with square white sashes above and small openings through the dark
base. Keep the courtyard elevation simpler. Use the formal plaster archetype with
lean casements and a continuous eaves line. Grounds-facing entrances have light
canopies. The front has no balcony or loggia stacks.

## 4. Roof

`szpital_praski_top.png` shows low hipped light grey sheet metal following the
curve and folding at the two wings. The central ridge and hips sit about 2.5 m
above the wall. Retain the largest chimney clusters as small grey boxes and the
raised west roof housing. Leave the forecourt and rear garden open.

## 5. Colour and material

Warm pale plaster (#ded5c5), dark charcoal-brown street base (#696466) and white
sash frames (#f3f3ed) have distinct values. Use warm grey reveal shadows at the
pointed niches and light silver-grey roof metal (#bdc2c8). The close Mapillary
views show the base tiles, white frames and plaster. All geometry uses the
shared stone, pane and pavilion material modes.

## 6. Ground

Put glass canopies over the courtyard access and give the centre a legible lit
entrance. Upper ward windows light in groups across each floor. Keep collision
on the crescent and its end wings, leaving the two open spaces traversable.

## 7. Night and hours

Night check: no night photo (none found for the hospital front), family default

Family: floodlit stone

A soft wash on the pale crescent; a hospital keeps its wards lit.

Profile: hotel_grid (ward windows lit in groups on every floor through the night, as the spec's ground section says)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the central entrance under the tall arched windows | warm white | all night | kit_lobby |
| stairwells | the tall arched windows of the centre bay | warm | all night | M_LAMP strip behind the arched glass |
| flood | low wash on the crescent from the street lamps of Aleja Solidarności | cream | dusk to 01:00 | kit_flood(CREAM) |

By day and in rain: the curved north front stays in shade most of the day and the end wings go gold in the low evening sun; at night the wet Aleja Solidarności reflects the lit centre bay and the rows of ward windows.

## 8. Detail level and budget

L2, triangle budget 3000. Plan from
`python3 -I tools/facade_budget.py casement_dressed:105 casement:114 panes:104 chimney:10 shopfront:4 canopy:2 shade:16 --base=365 --budget=3000`
is 2737 triangles. The base allowance covers the shell, the hipped roof, the
pointed profiles, and the additional trim and roof housing.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | faceted curved plaster shell with angled wings | roughly 125 m east–west, 20.5 m eaves | Budynek A outline | M_STONE, pale plaster and dark tile | open crescent |
| street | kit_rhythm and kit_casements with lean heads | four rows over a low base | across the crest and both wing ends | M_STONE, M_PANE, white sashes | punched windows and rounded lower row |
| niches | five pointed recess faces with casements | tall narrow openings below eaves | centre of street crescent | M_STONE, M_PANE, warm grey | five Gothic axes |
| court | flat panes, kit_shopfront and kit_canopy | simple window rows and covered doors | courtyard-facing wall | M_STONE, M_PANE, M_PAVILION | lit access |
| roof | joined shallow hips and chimney clusters | 23 m ridge | across crescent and wings | M_STONE, silver-grey sheet metal | pale continuous roof |

## 10. Omitted details

Small roof vents, tile joints, interior rooms, freestanding signs, paving and
grounds furniture. The lower openings and courtyard eaves are simplified at L2.
