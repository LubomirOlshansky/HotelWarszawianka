# Smolna 34

## 1. Identity

Four storeys and eight axes. The west three sit under a pediment and the last axis sits under the shared raised parapet. Two broad stone rails and a curved iron dish align under the west pediment. A second vertical stack sits just west of the centre. The fifth ground axis opens into a deep passage.

## 2. Massing

3D check: refs/aleje_west/3dtiles/aleje_west_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Front and court wings | (-112, 120), 14.2 m, 43 × 26 m | Four-storey face and charcoal pitched roofs around a narrow court | fixed: set 16.4 m eaves, with a 2.7 m pitch, shared raised parapet and distinct rear ridge |
| Rear pitch | Integral to same outline | Rear range steps outward into the yard | fixed: retain footprint step and keep it below the front silhouette |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna | 0 | refs/smolna_n/street/map_1155107751604151.jpg; refs/smolna_n/street/map_934470839626532.jpg; refs/smolna_n/3dtiles/smolna_n_h000.png | yes | Eight axes to the midpoint of the raised parapet, west pediment over three axes, two three-level balcony stacks and an open passage. |
| Rear | Enclosed court | 180 | none (private court; north orbit only) | no | Separate dark grey pitches around an open court. |

Eight axes [1, 1, 1, 1, 1, 1, 1, 1]. Axis 2 carries two wide stone balconies and a curved iron balcony above. Axis 7 carries a stone balcony on the first upper row and iron rails on the two higher rows. Straw plaster carries from the rusticated ground through the first upper row. The open fifth axis has deep jambs and a pale keyed lintel.

## 4. Roof

Shallow charcoal front pitch behind the west gable and west half of the joined central parapet. Pitched wings wrap an open court; the projected rear range has a separate ridge. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Pale upper plaster #d8d1b9, straw on the ground and first upper row #b7ad87, oyster frames #eae8db and charcoal roof #56595c. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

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

L2. Triangle budget 1740. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
