# Pałac Wesslów and the Kozia wing

## 1. Identity

Pałac Wesslów, Krakowskie Przedmieście 25, at the north corner of Trębacka on the west
side of Krakowskie Przedmieście. Its mapped palace footprint spans x −714.4 to −685.0,
z −1090.4 to −1057.1. The main fronts face east and south. The facing returns behind it
belong to a separate house on Kozia, at x −723.2 to −694.6, z −1106.0 to −1083.2.
Site `wessel` in `landmarks/kp_wessel.gd`. The brief supplies aerial views for this block.

## 2. Massing

3D check: refs/kp_north/3dtiles/kp_north_top.png 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace 766 | 14 m block, long east range, rounded south turn and indented back | Cream walls with a red roof that turns over Trębacka and branches along the street | fixed: mapped turn and recess under a broken pitch with two ridge arms |
| Trębacka projection | Mapped small offsets on the south face | Shallow central risalit with a triangular pediment into the red slope, close h000 | fixed: local projection and returned roof |
| Kozia house 768 | 14 m footprint bent along the lane | Lower eave, several shorter brown-red pitches | fixed: connected roof arms below the palace ridge |
| Passage and rear notches | Open ground between outlines | Narrow dark slot off the main street and cut-ins off Kozia | match: footprint recesses stay open |
| West neighbour 767 | Long multi-wing parcel | Runs west into the larger courts | not ours: the Kozia west-side model owns it |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East and round corner | Krakowskie Przedmieście | 270 | refs/kp_wessel_st/street/map_856767273751947.jpg (Mapillary, 2026-06) | yes | Pale grey-cream front: three-bay projection with four pilasters, a wide pediment and a stone balcony over the oak door; arched main floor, low mezzanine lights, small top windows; three bays to its north, two to its south |
| South | Trębacka | 0 | refs/kp_wessel_st/street/map_1041144172197476.jpg (Mapillary, 2026-05) | yes | Banded ground floor with iron window grilles and a stone balcony; broad pale wall, central pediment and shallow ordered projection over tall ground-floor openings |
| West | Kozia and rear court | 90 | none (close 3D view h090 only) | no | Narrower apertures on the rear runs below smaller roofs |
| North | The Kozia wing and open passage | 180 | none (3D view h180 only) | no | Attached wall behind the palace and punched openings where the Kozia house meets the lane |

The south rhythm is three plus three plus the short turn. The east ranges have short
groups split by the steps in the plan. A pediment marks the centre of both street fronts. Use compact rectangular panes at the rear. For the concealed bits of the
Kozia wing, the rectangular grid follows the exposed run of that wing.

## 4. Roof

The palace has an orange-red tile roof with a darker lower break, a turned hip and
a short light metal strip on the rear slope. The Kozia house has darker tiled ridges
and shorter returns around the passage. Pale chimneys stand near the ridge lines.

## 5. Colour and material

Pale grey-cream with near-white dressings at the palace. Muted warm plaster on the Kozia
wing. Dark timber joinery and glass sit under the cornice and string courses.
Use the common stone and pane materials.

## 6. Ground

Wall colliders follow each model's ring at terrain height. Leave the passage and
wall notches open between buildings. The stone base meets the sloping street.

## Night and hours

Night check: no night photo (the supplied aerial set is daylight only), family default
Family: floodlit stone, residential grid
Profile: public_dark (palace), flats_warm (Kozia)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Palace east front, round turn and Trębacka front | Cream | Dusk to dawn | `kit_flood(FLOOD_CREAM)` |
| lobby | Central Trębacka entrance | Warm amber | Dusk to dawn | `kit_lobby` in the central doorway |

By day and in rain: low sun picks up the stone courses and the corner. The
wet Trębacka pavement takes the warm light at the entrance.

## 7. Detail level and budget

L2, budget 4500 triangles. The exception covers the two connected premises and the
palace's two detailed street fronts, set 2026-12-26. Both buildings use the city surface.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| palace | bent ring | 29 by 33 m | Trębacka corner | cream plaster | bowed street corner |
| palace_roof | branched mansard | 5.3 m rise | above 14.6 m eaves | burnt red tile | two ridge arms |
| risalit | shallow projection and pediment | central three axes | Trębacka | cream stone | central order |
| rear_house | bent ring and pitched returns | 29 by 23 m | Kozia | warm plaster and darker tile | lower wing and dark recess |
