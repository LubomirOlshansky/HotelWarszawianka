# Smolna 10

## 1. Identity

A long slab of eight rows facing the parking strip, with wide grouped casements and three repeated narrow balcony stacks. A broad projecting balcony stack marks the street end over a dark glazed corner shop. One raised roof room divides the long flat roof.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Tower-like narrow return | (42, 72), 30.7 m, 45 × 10 m | Eight rows under a long flat deck with a raised roof room | fixed: join the runs on a common 27.8 m deck, with the room rising to about 29.0 m |
| Low shop wing | (54, 74), 4.3 m, 16 × 11 m | One-storey flat roof against the taller wall | match: retain low wing and separate parapet |
| Młotek | Smolna 8, east of the return | Separate high-rise beyond the parking strip | not ours: protected existing site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna | 0 | refs/sv_smolna/streetview/AsIRu-yT7OQM2r_Qs4WIHQ_h000.jpg; refs/sv_smolna/streetview/ogA3VgqAWkmZX5TgCG0Hig_h270.jpg | yes | Mostly blind end, small lights at the join and dark glazed corner shop. |
| East | Parking strip | 90 | refs/sv_smolna/streetview/ogA3VgqAWkmZX5TgCG0Hig_h270.jpg; refs/aleje_mid/3dtiles/aleje_mid_h270.png | yes | Broad groups of casements over the dark shop, one wider end balcony stack and three narrower repeated stacks. |

The east façade is distributed west-to-north along the three mapped segments as [1.16, 1, 1.12], [1, 1.19, 1, 1.19], [1, 1]. The grouped windows have three-light frames. Narrow projecting balconies alternate with the broad groups, and the street-end stack uses wider slabs. One line of small lights follows the office seam on the mostly blind end. Dark glass and a continuous-height fascia wrap the corner and the low shop wing.

## 4. Roof

A long flat roof with pale parapets and a single raised roof room. The retail wing stays one storey. The far return is read from the aerial view and uses a lean rhythm. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Warm grey plaster #b2aca1, masonry base #77716b, cool pale frames #d9d9d1 and grey-red flat roof #6b605b. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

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

L2. Triangle budget 1850. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
