# Fredry 6–8

## 1. Identity

Two tenement ranges at Aleksandra Fredry 6 and 8, on the west side of the street, at game x −994, z −911 and x −995, z −885. A smaller court range stands between them at x −997, z −891. Site key `fredry6` in `game/scripts/landmarks/wierzbowa.gd`.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, niecala_w_h000.png to niecala_w_h225.png (six headings at 45° intervals), top view niecala_w_top.png, and the street fronts on 2026-12-27, fredry6_h250.png (heading 250, pitch -18).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North range [6910] | 1015 m², LoD2 roof bands 20, 22 and 25 m | Four tall storeys on the street, the mint upper court walls and the grey street pitch | fixed: eaves at 20.3 m, pitched roof, cut-in yard |
| South range [6911] | 628 m², LoD2 roof bands 20, 23 and 25 m | Four storeys, eaves about a metre over the north house's, ribbed pink-beige roof with hips above the yard wing | fixed: eaves at 21.3 m, separate stepped roof |
| Low courtyard range [9824] | 193 m², LoD2 roof bands 11 and 14 m | Dark flat deck with a long blue-grey skylight | fixed: low service volume and lantern |
| Teatr Narodowy [6912] | 2774 m² theatre to the north | The photographed colonnaded corner belongs here | not ours: existing theatre site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Fredry north house | east street face | 90 | refs/fredry6/streetview/1twEOWjS7-_jvqq2NeUagA_h250.jpg (Street View, 2019-09, local only) for the south half; the north half read from the 3D view | yes | Dressed stone, four tall storeys. A gate bay at each end: arched carriage gate, big stone balcony, arched window over it, a smaller balcony above. Five axes between: arched ground-floor windows over basement lights, gabled windows, then arched hoods. Deep brackets under the cornice. |
| Fredry south house | east street face | 90 | refs/fredry6/streetview/1twEOWjS7-_jvqq2NeUagA_h250.jpg (Street View, 2019-09, local only) | yes | Grey-buff brick, four storeys. A rusticated stone ground floor with grilled arched windows and an arched door on the middle axis; an entrance bay with balconies and a drainpipe by the north house. Arched hoods on the first floor, straight heads on the second, small plain windows on the third. |
| North seam | theatre plot | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | The tall range meets the theatre along the plot boundary. |
| North yard head | north wall above the deep yard | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Large four-pane windows in rows below a mint storey with small square windows. |
| East yard wall | back of the north house street range | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Three glazed rows and a mint upper row against the green roof. |
| West yard wall and returns | north house wing and western boundary | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Large four-pane windows and small square openings on the mint upper court faces. |
| South yard and low court range | deep yard and west side | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Large four-pane openings around the high yard, dark skylight deck on the low range. |
| South party wall | bare ground and the garden | 0 | refs/fredry6/streetview/2HorE4iD7mAlpaRqCtrdkg_h325.jpg (Street View, 2019-09, local only) | yes | A bare pale-ochre wall that rises to the ridge, two rows of small windows in its western part, two thin dark lines across it, chimney stacks on the ridge. |

## 4. Roof

North metal pitches turn from pale grey on Fredry to light green around the yard. Five white-framed skylights on the east pitch. The south house has a lower pink-beige ribbed roof. The low range has a long glazed lantern.

## 5. Colour and material

North front stone `#d3c9b2`, south front brick `#aea28b` with stone `#c4b99f`, white window frames `#ece8dd`, doors `#5c3a2c`. bare south wall `#d8cdb0`. Yard plaster `#ddd6c6`, yard joinery `#2f3336`, mint metal and upper storey `#9cbfa6`, dark felt `#55585a`, south pitch `#ab887a`. Shared building material throughout.

## 6. Ground

Foundations sampled along the perimeter of each range. Collision follows the three wall lines around the open courtyard.

## 7. Night and hours

Night check: no night photo (the supplied reference pack has no matched night view of this site).

Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | Fredry and large court windows | warm and neutral white | dusk through office evening, sparse afterwards | `kit_night("office_rows")`, `kit_tenement_window`, `kit_casement`, `kit_panes` |

By day and in rain: The east face takes morning light. The dark courtyard glass and pale street roof have separate reflections in rain.

## 8. Detail level and budget

L2, triangle budget 4000 triangles maximum. The mesh check measured 3996 triangles. Exception for the two hero street elevations and fully modeled roofs. Hero sides carry the reel detail. One shared mesh with zero added materials, lights or draw calls.

Heights of the south front were measured on the street photo from the camera's mapped place (ground-floor arch top 6.1 m, first-floor sill 8.2 m, second 13.6 m, third about 18 m); they agree with the LoD2 roof. The exact ridge and hip locations and the office-hours glazing are modeled interpretations.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street | arched, gabled and hooded windows, gates, balconies, cornices | two gate bays and five axes; one entrance bay and five axes; four storeys | Fredry front | M_STONE / M_PANE | street rhythm |
| court | large casements and mint upper strip | three rows below 2.28 m upper strip | yard and returns | M_STONE / M_PANE | deep open court |
| roof | seamed north and south pitches and low lantern | north rise 3.4 m; south rise 3.6 m | each range | M_STONE / M_GLASS_ROOF | metal crowns |
