# Smolna 18

## 1. Identity

Kopernika has five full upper rows over doorway and plinth. Rhythm [1, 1, 1, 1.20, 1, 1.20]. Two broad upper balconies narrow to an individual stack beside shallow projecting bays.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-13, with the north and south area orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kopernika range and rear return | (-4,52), 20.8 m map tag, 26 × 21 m | High corner roof with pitched rear bar | fixed: draw a stepped L and leave the west-to-east court notch open |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Kopernika | 270 | refs/sv_smolna/streetview/NdHQeLNtgbQz82Ni3YkMTQ_h090.jpg | yes | Pale wall with reddish panels, low continuous rails with shorter balconies above, shallow oriel and dark portal. |
| East | Shared rear court | 90 | none (private court; 3D view only) | no | Pitched roofs and partly blind return. |

Kopernika has five full upper rows over doorway and plinth. Rhythm [1, 1, 1, 1.20, 1, 1.20]. Two broad upper balconies narrow to an individual stack beside shallow projecting bays. The kit follows the street axes. The court elevations use lean panes.

## 4. Roof

Pitched roof split into two ridges with several chimneys and a plain wall over the rear wing. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Cream plaster #d4c9b4, red-brown panels #905b51, ivory sashes #e6e3d9 and gray roof #656262. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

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

L2. Triangle budget 1700. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
