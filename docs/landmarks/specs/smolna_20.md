# Smolna 20

## 1. Identity

Five upper storeys over the pale recessed entrance and basement. Four visible axes grouped [1, 1, 1, 1.1]; plain stringlines and white cross sashes, with infilled openings on the upper floors.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-13, with the north and south area orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kopernika range | (-12,34), 20.8 m map tag, 26 × 15 m | Six levels with dark grey roof | fixed: keep narrow front with two pitched rear steps |
| Garages | (-16,25), 4.3 m map tag | Low detached yard volume | not ours: retain the mapped garage |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Kopernika | 270 | refs/sv_smolna/streetview/NdHQeLNtgbQz82Ni3YkMTQ_h000.jpg; refs/sv_smolna/streetview/NdHQeLNtgbQz82Ni3YkMTQ_h090.jpg | yes | Sand-grey facade with pale sash windows, blind openings and a recessed foot. |
| East | Shared rear court | 90 | none (private court; 3D view only) | no | Stepped grey roof and exposed rear walls. |

Five upper storeys over the pale recessed entrance and basement. Four visible axes grouped [1, 1, 1, 1.1]; plain stringlines and white cross sashes, with infilled openings on the upper floors. The kit follows the street axes. The court elevations use lean panes.

## 4. Roof

Shallow stepped roof with a long ridge and a wing around the back of the block. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Sand-grey plaster #bfb39c, pale frames #e5e3d8, dark recessed door #5b4c3e and grey roof #656366. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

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

L2. Triangle budget 1300. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
