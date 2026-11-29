# DOSiR „Prawy Brzeg”

## 1. Identity

The sports and swimming centre at Jagiellońska 7 has two pale barrel roofs running
at right angles, green hall glazing over grey panels, six red pool dormers and a
lower service range facing the playing court.

## 2. Massing

3D check: refs/dosir/3dtiles/dosir_top.png 2026-11-29

Map survey: `python3 -I tools/massing_parts.py 747,-1830,865,-1716 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| DOSIR "Prawy Brzeg", (804, -1778) | 33 corners, 87 × 40 m, 3,111 m², tag 14 m, LoD2 bands 8–19 m | Joined hall, pool and low stepped court range | fixed: split the named outline by roof and use the playing court as open ground |
| Northwest sports hall | 17–19 m over about 899 m² near (783, -1799) | One tall court volume, panel base, glazed end and broad barrel with its axis across the site | fixed: 14.8 m eaves and 19.0 m at the crown |
| Southeast pool hall | 11–14 m bands of 832 and 1,157 m² shared with service range | Long single hall with six red dormers on the southwest slope and a transverse skylight | fixed: 6.2–13.2 m barrel, axis along the building |
| Lower court range | 8 m band of 186 m² plus portions of the 11 m band | Two levels of pale wall with square openings, a curved setback and blue glazed roof at the link | fixed: 8.4–10.3 m flat roofs and one raised skylight |
| Part (782, -1735) | 30.7 m tag only, 23 × 38 m | Tall tenement across the service lane beyond the pool end | not ours: separate tenement |
| Part (763, -1755) | 10.9 m tag only, 22 × 20 m | Separate parcel beside the southwest parking apron, open works visible in the tiles | not ours: street parcel |
| Part (848, -1747) | 10.9 m tag, LoD2 bands 8–14 m, 66 × 54 m | Pale, dark-flat-roofed wings with a round corner and their own court, beside the DOSiR link | not ours: adjacent school-range complex |

## 3. Facade

Use the office ribbon and curtain archetypes for the hall, with uninterrupted grey
panel fields below two green glazed bands. The southwest ends carry two broad glazed
fields split at the centre and small entry bays grouped `[-1, 1, 1, -1]` near the
red portal. The northwest access has a largely blank panel wall and grouped low
glazing. The pool side is six red dormers above six low ribbon groups, with the roof
glazing crossing the fourth bay. On the court side use the lower range's
paired openings and blind ends, and a blue glazed link. There are no balcony stacks.

## 4. Roof

From `dosir_top.png`: two off-white curved metal roofs, the taller one running
southwest–northeast and the longer one northwest–southeast. Add the six red
triangular-roofed dormers along the southwest pool slope, one narrow transverse roof
light, and a blue-green rectangular roof light above the court link. The remainder
of the service roof is flat mid-grey, with small low vents.

## 5. Colour and material

Grey hall panels (#87888b), muted red door and dormer accents (#9b483e), and pale
aluminium glazing bars (#c7ccca) are distinct. Use green hall glass, cream pool roof
metal, and grey service roofs. Keep kit glazing and stone in the shared material.
Mapillary provides northwest access context. Read the hall palette, roof
and elevation groups from the supplied obliques.

## 6. Ground

Keep solid car collision on the building perimeter. The playing court and entrance
apron remain open. Give the canopy and lit doors to the two access points and keep
the hall glazing in coherent groups.

## 7. Night and hours

Night check: no night photo (none found for the sports centre), family default

Family: screens and shop glass

The lit hall glazing and the two entrances carry the night; the barrel roofs stay dark.

Profile: public_dark (the pool and sports halls light their glazing in the evening, offices dark)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the two glazed access points with their canopies | warm white | dusk to 22:00 | kit_lobby |
| screen | the green hall glazing bands under the barrel ends | cool white | dusk to 22:00 | an M_LAMP strip (hall lights behind the glass) |

By day and in rain: the pale barrel roofs catch the low sun on the Jagiellońska side and the red dormers go warm at golden hour; at night the wet car park reflects the lit hall bands and the two entrances.

## 8. Detail level and budget

L2, triangle budget 1200. Plan from
`python3 -I tools/facade_budget.py curtain:2:25 ribbon:7:8 shopfront:4 canopy:2 casement_dressed:14 joints:1:20 --base=540 --budget=1200`
is 1060 triangles. Massing includes curved roofs, dormers, skylights and vents.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | layered panel walls and barrel roof | 24 × 40 m, 19 m crown | northwest end | M_STONE, pale roof metal | tall cross barrel |
| glazing | kit_curtain, kit_ribbon, kit_joints | two levels of hall glazing and panel joints | hall ends and access side | M_STONE, M_PANE, aluminium and green glass | green transoms over panels |
| pool | barrel roof and roof dormers | 62 × 23 m, six dormer bays | southeast range, southwest slope | M_STONE, cream and red | low barrel with red bays |
| service | stepped facade, flat roof, kit_casements | 8.4–10.3 m height | northeast edge by playing court | M_STONE, M_PANE | curved edge and recessed link |
| openings | kit_ribbon, kit_shopfront and kit_canopy | two ground-floor entries and low pool bands | access and court sides | M_STONE, M_PAVILION and M_PANE | glazed, lit access |
| skylights | roof strips and flat plant enclosures | a narrow pool stripe and a court roof light | pool middle and court link | M_STONE, pale teal and grey | roof punctuation |

## 10. Omitted details

Interior, play equipment, forecourt furnishings, signage and small roof fittings.
The photographs in `refs/dosir/photos` show the northwest approach. The 3D
obliques supply the visible facade detail and dormer spacing.
