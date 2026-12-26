# Kozia 3/5 yard

## 1. Identity

Kozia 3/5, around (-735, -1120), on the west side of Kozia. Parallel west-south-west runs flank the lane behind the street link. Site key `kozia_yard` in `game/scripts/landmarks/moliera.gd`.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, orbit of 8 headings and top (`moliera_top.png`, `moliera_h000.png` to `moliera_h315.png`).

Map roof heights are LoD2 bands above the lowest sampled ground per footprint. The 3D view column records the lane session's description.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| north and south ranges | 80 × 85 m folded outline; bands 10.7, 13.2 and 16.3 m | Two parallel runs and the gap between; upper north roof and low south shed | fixed: distinct roof pitches and open passage |
| Kozia link and street leg | same footprint continues along Kozia | Orange toward Kozia, three rows of small panes | fixed: lane-side link, no bridge added |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Kozia face next to the bridge | Kozia | 90 | refs/senatorska_kozia/street/map_1522635312729691.jpg, refs/senatorska_kozia/street/map_2066633860558728.jpg | yes | Tall round-headed gateway, rusticated edge, warm worn plaster and small openings near the arch. Only the adjacent house is modelled here. |
| north outer face | garden and western back lots | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Three rows of small paired openings, brown slope above and a line of twelve round dormers. |
| north inner face | passage | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Cream paired windows; south orange pitch has a line of small skylights. |
| south inner face | passage | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Cream ochre wall with rows of small paired openings and a lean dark roof. |
| south outer face | north court edge | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Three rows of small paired openings under the high edge of the lean roof. |
| north range west end | inner block | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain windowless end, with the roof hipped down to the party wall. |
| south range west end | inner block | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Windowless end with a sloping dark roofline. |
| east returns | Kozia link | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Ochre and pink plaster, paired opening rhythm and orange metalwork-free tile edge. |

## 4. Roof

Hipped north ridge, split into orange tile and dark brown tile. Twelve round dormers, skylights, small pale chimneys. Low brown lean roof facing the passage and orange hips at the lane end.

## 5. Colour and material

Cream #e8d9b8, ochre #e3c98f, pale pink #dfb7a0, orange tile #b5533a, dark tile #5d4038, pale frames. All faces use the shared building mesh and material codes.

## 6. Ground

The replacement hull is used for centre-based removal only. Colliders wrap the masonry while the passage stays open. The existing Kozia crossing is outside the build.

## 7. Night and hours

Night check: no night photo (the lane supplied daylight coverage and the orbit), family default

Family: residential grid
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | residential elevations | warm windows | evening and late | No accent lights in the source; flats use kit_flat and the flats_warm profile. |

By day and in rain: low sun shifts the cream walls toward ochre. Rain darkens the brown roof and reflects individual lit flats.

## 8. Detail level and budget

L2, triangle budget 2000. Street and roof features carry the detail.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| north | hips and barrel dormers | twelve dormers | north range | M_STONE | brown slope above the yard |
| shed | lean roof with skylights | one pitch | south range | M_STONE | low edge on passage |
| paired openings | plain panes and dressed street casements | three rows | all long walls | M_PANE | residential rhythm |
