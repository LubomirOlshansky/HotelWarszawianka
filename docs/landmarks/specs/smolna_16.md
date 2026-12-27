# Smolna 16

## 1. Identity

Four upper rows on Kopernika with two paired projecting window bays above the foot. A dark recessed gate is centred on the ground floor.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kopernika front and rear bar | (0, 70), 17.5 m, 26 × 21 m | The parcel turns behind No. 14 on the east side of Kopernika | fixed: preserve its open east notch and raise the main eaves to approximately 22 m |
| Rear link | Integral to outline | Roof steps toward the rear | fixed: separate short return and junction |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Kopernika | 270 | refs/sv_smolna/streetview/KGrHmiEAxwcWMgGIBm1uTw_h000.jpg; refs/sv_smolna/streetview/NdHQeLNtgbQz82Ni3YkMTQ_h180.jpg | yes | Four rows above ground, two projecting paired-window bays and a recessed gate. |
| Rear | Enclosed eastern court | 180 | none (private court; north orbit only) | no | Blank stepped wall, recessed roof and small court openings. |

Seven axes [1, 1.23, 1, 1.14, 1, 1.23, 1]. Each of the two projecting bays carries pairs of windows on all four upper rows. Flat cross-sashes occupy the other axes. The gate on axis 4 stands behind the front wall and has a pale head.

## 4. Roof

Grey corner pitch and lower cutback around the shared eastern court. Keep the higher exposed wall above the rear join plain. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Warm sand plaster #c6bba5, grey stone foot #77726a and chalk window frames #e5e3d7; grey roof #606267. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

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

L2. Triangle budget 2250. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
