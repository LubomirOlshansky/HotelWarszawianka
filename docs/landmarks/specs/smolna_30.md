# Smolna 30

## 1. Identity

An open school quadrangle, with short top lights above the tall Smolna windows. The Kopernika entrance is a tall three-bay frame on four pale piers above three recessed openings under one projecting lintel.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| School quadrangle | (-48, 90), 14.2 m, 45 × 56 m | Four tall classroom rows around an open quadrangle | fixed: open quadrangle, 20.4 m roof and low parapet |
| Rear hall | (-100, 86), 10.9 m, 25 × 13 m | Tall projecting flat range adjoining the north wing | fixed: use approximately 19 m and its own footprint and ground |
| Low connecting range | (-119, 84), 7.6 m, 25 × 22 m | Two low volumes stepping west of the hall | fixed: retain the two lower roof levels |
| Detached shed | (-131, 71), 4.3 m, 6 × 8 m | Small separate service volume | not ours: keep the map shed |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna | 0 | refs/smolna_n/streetview/c7hALBvFBNLaLBFXLHmfUQ_h293.jpg; refs/aleje_mid/3dtiles/aleje_mid_h000.png; refs/aleje_mid/3dtiles/aleje_mid_top.png | yes | Short top lights over tall classroom windows and basement slots. A mostly blind corner and repeated roof vent groups. |
| East | Kopernika | 90 | refs/smolna_n/streetview/NdHQeLNtgbQz82Ni3YkMTQ_h203.jpg; refs/aleje_mid/3dtiles/aleje_mid_h270.png | yes | Four piers frame three tall bays. Three dark, recessed entrances sit together below a projecting lintel. |
| Rear | School quadrangle and annex | 180 | none (school court; north orbit only) | no | Flat rear hall, long rows and low joining range. |

Smolna has twelve positions [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1.23] with the second at ground occupied by a door. Kopernika has sixteen [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]. Four giant piers frame positions 8–10 and dark entrance bays replace their ground-floor sashes. Tall cross-sashes sit above basement slots. The upper cross-sashes are shorter. There are no balcony slabs.

## 4. Roof

The four flat ranges frame a large, open quadrangle. Low parapets, stacks and service upstands sit on the charcoal roof. Five pairs of low vents sit behind the Smolna parapet. The connecting range drops toward the playing fields. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Preserved grey-taupe plaster #9f9a92, dark dressed foot #79746e, white frames #e2e0d7 and grey membrane #565a60. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

## 6. Ground

Sample ground at each volume and follow the existing street edge. Collide against the volume walls. Preserve street paving and keep open court footprints free of a roof slab.

## 7. Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score docs/design/aleje-smolna-reel-plan.md

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Kopernika east elevation beyond the entrance frame, four separated transoms | Cool #D7E8FF | All night | `kit_crown_band` in the cool M_PAVILION mode |

By day and in rain: The Smolna face picks up the low sun and the glass stays blue-grey. The small groups of panes give a faint wet-street reflection behind the brighter houses on the foreground.

## 8. Detail level and budget

L2. Triangle budget 3000. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
