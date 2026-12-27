# Smolna 32

## 1. Identity

Four storeys and eight axes. The first axis shares the raised centre with No. 34 and three eastern axes sit under a pediment. Two black iron stacks flank the deep double timber gate with its pale keyed lintel.

## 2. Massing

3D check: refs/aleje_west/3dtiles/aleje_west_top.png 2026-12-14, reviewed against the area top and street-facing orbits.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street range and wings | (-89, 109), 14.2 m, 43 × 25 m | Four-storey street face; grey pitches around a court | fixed: open court; set eaves at 16.5 m and tie the street parapet to No. 34 |
| School rear hall | (-100, 86), 10.9 m mapped | Tall flat-roofed hall north of the tenement | not ours: model with Smolna 30 |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna | 0 | refs/smolna_n/streetview/nu_FR3uGpoQFFCOXyjH_-A_h352.jpg; refs/smolna_n/streetview/nu_FR3uGpoQFFCOXyjH_-A_h302.jpg; refs/aleje_mid/3dtiles/aleje_mid_h000.png | yes | Eight axes, eastern pediment over the last three, raised centre at the party wall, black iron balcony stacks and recessed keyed gate. |
| Rear | Enclosed court | 180 | none (private court; north orbit only) | no | Grey pitched rear ranges and exposed party wall sections. |

Eight axes [1, 1, 1, 1, 1, 1, 1, 1]. Axis 2 has three projecting iron balconies. Axis 7 has two iron-railed slabs and a shallow curved balcony above. The timber leaves at axis 5 stand behind the front plane beneath a keyed lintel and glazed transom. Small divided basement slots follow the other axes.

## 4. Roof

Grey street pitch under the east gable and east half of the shared parapet, short hips in the court, roof step and partly blind rear party wall against the teaching return. See the area top in Massing. Roof levels were cross-checked against local GUGiK LoD2.

## 5. Colour and material

Pale upper plaster #dfd7c3, straw lower plaster #b9ad89, off-white frames #eae8db and charcoal roof #55585b. Walls, frames and roofs use shared stone modes. Window panes use the shared night profile.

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

L2. Triangle budget 1880. The estimate includes pitched or layered roofs, measured frontage rhythms, and lean detailing on court walls. Compare the top and street views and render the four hours at driving zoom.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | Separate prism volumes and pitched or flat caps | Heights in Massing | Within the surveyed parcel | Plaster and grey roofing | Distinct roof edges and open courts |
| frontage | `kit_rhythm`, `kit_casements` and facade trim | Rhythm and rows above | Public elevation | Pale frames and tinted panes | Individual street elevations |
| yard | `kit_panes` and plain walls | Fewer panes per range | Court and return faces | Plaster and shared glazing | Roof step and plain party walls |
