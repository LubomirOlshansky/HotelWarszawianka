# Smolna 14

## 1. Identity

A projecting corner bay with two deep stone balconies turning onto Kopernika. A separate three-level dark iron stack stands farther along Kopernika. Glazed corner shop and separate flagged entrance below a tall pale front.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Tenement at former Chopin skin | (10, 83), 17.5 m tag; measured roof roughly 23–24 m | Six levels and shallow street pitch, roof step above courtyard | fixed: 21.6 m eaves plus a 2.3 m pitch, stepped rear wall |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna | 0 | refs/aleje2/street/map_1596091181458724.jpg; refs/sv_smolna/streetview/AsIRu-yT7OQM2r_Qs4WIHQ_h270.jpg | yes | Corner shop below the bay, separate flagged entrance and iron balcony projections. |
| West | Kopernika | 270 | refs/aleje2/street/map_964680849791280.jpg; refs/sv_smolna/streetview/KGrHmiEAxwcWMgGIBm1uTw_h090.jpg | yes | Two broad stone corner slabs and a separate iron stack farther along the street. |
| Rear | Enclosed court | 180 | none (private court; north orbit only) | no | Tall party wall and lower roof steps toward the service wing. |

Smolna uses seven axes [1.3, 1.15, 1, 1, 1, 1, 1.1]. Kopernika uses five [1, 1, 1, 1.05, 1.2]. Two continuous stone slabs turn the projecting corner at the first two upper rows. The iron stack sits farther up Kopernika on rows two to four. The south face has a smaller pair of projecting iron rails. The glazed shop and flagged doorway have separate deep jambs and sills.

## 4. Roof

Shallow dark-grey pitch in front, grey stepped rear wings and a higher section against the office courtyard. The public photos are oblique, reinforcing the surveyed height and pitch. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Warm pale plaster #e0d6c4, stone foot #b2a795, darker iron rails #343638 and ivory frames #e8e6db. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

## 6. Ground

Sample ground at each volume and follow the existing street edge. Collide against the volume walls. Preserve street paving and keep open court footprints free of a roof slab.

## 7. Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score docs/design/aleje-smolna-reel-plan.md

Family: residential grid

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Ordinary panes through the specified profile |

By day and in rain: The Smolna face picks up the low sun and the glass stays blue-grey. The small groups of panes give a faint wet-street reflection behind the brighter houses on the foreground.

## 8. Detail level and budget

L2. Triangle budget 2420. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
