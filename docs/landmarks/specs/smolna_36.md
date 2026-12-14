# Smolna 36

## 1. Identity

Ground and two upper levels, with four axes on each side of a deeply set central gate. Two stone-railed balconies occupy each outer stack. A hooded projecting centre rises above the gate and warm red fascia sits under the low roof.

## 2. Massing

3D check: refs/aleje_west/3dtiles/aleje_west_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Front and wings | (-136, 127), 10.9 m mapped, 43 × 25 m | Three floor front under a low grey pitch, wings around a small court | fixed: model 12.8 m eaves and a 2.65 m pitch; open the court |
| Rear studio | Integral to same outline | Low back range under a separate roof | fixed: separate the one-storey rear from the street range |
| Smolna 38 | (-164, 133), 14.2 m mapped | Distinct neighbouring plot and roof | not ours: smolna38 owns the mapped part up to (-140.7, 149.9) |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna | 0 | refs/smolna_n/street/map_4706650829562610.jpg; refs/smolna_n/street/map_962672859857535.jpg; refs/smolna_n/streetview/U5sN9FR5nAITx0Bk-MTBHg_h285.jpg | yes | Four axes either side of the gate, two upper stone balconies per outer stack, hooded centre and pale rusticated foot. |
| Rear | Enclosed court | 180 | none (private court; north orbit only) | no | Low stepped wings and a visible roof court. |

Nine axes including the central gate [1, 1, 1, 1, 1.12, 1, 1, 1, 1]. Stone balustrades project on axes 2 and 8 at both upper rows. The centre projects above the dark gate with a deep head and winged window hoods. Pale grey rusticated courses run above the basement slots.

## 4. Roof

Low charcoal street pitch, two side pitches stepping down into the one-storey former studio and service wing. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Greyed cream #b6b0a4, pale grey rusticated foot #cbc5bb and warm stone #d9d3c4, pale painted frames #e5e5da and charcoal roof #515257. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

## 6. Ground

Sample ground at each volume and follow the existing street edge. Collide against the volume walls. Preserve street paving and keep open court footprints free of a roof slab.

## 7. Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score docs/design/aleje-smolna-reel-plan.md

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Ordinary panes through the specified profile |

By day and in rain: The Smolna face picks up the low sun and the glass stays blue-grey. The small groups of panes give a faint wet-street reflection behind the brighter houses on the foreground.

## 8. Detail level and budget

L2. Triangle budget 1250. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
