# Smolna 12

## 1. Identity

A horizontal office façade over a tall west vehicle opening and a separate east entrance set back behind a railed stair.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main street office | (35, 79), 20.8 m, 21 × 17 m | Horizontal ribbons and flat roof at approximately 23 m | fixed: keep separate street bay and cap at 22.6 m |
| Rear links | (21, 57), 7.6 m; (16, 27), 14.2 m tag | Grey service roofs at several lower levels | fixed: retain mapped rear perimeter and two low heights |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna | 0 | refs/sv_smolna/streetview/AsIRu-yT7OQM2r_Qs4WIHQ_h000.jpg; refs/sv_smolna/streetview/AsIRu-yT7OQM2r_Qs4WIHQ_h270.jpg | yes | Railed east stair to a recessed glazed entry, tall west vehicle opening, and pronounced office bands overhead. |
| Rear | Enclosed court | 180 | none (private court; north orbit only) | no | Low service steps and high blank party wall. |

Five groups [1.65, 1.65, 1.65, 1, 1]. Four upper window bands project above the lower two rows. The west vehicle opening rises through both lower rows. At the east end the glazed entry sits 1.55 m back, above four pale steps, with dark railings and an office strip overhead.

## 4. Roof

Shallow flat deck under a dark parapet with low rear plant. Lower service wings step around the open rear court. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Grey limestone #aba79c, charcoal spandrels #6a675f and faded brass-grey frames #b9b4a4; grey gravel roof #54595b. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

## 6. Ground

Sample ground at each volume and follow the existing street edge. Collide against the volume walls. Preserve street paving and keep open court footprints free of a roof slab.

## 7. Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score docs/design/aleje-smolna-reel-plan.md

Family: office tower

Profile: office_rows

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
