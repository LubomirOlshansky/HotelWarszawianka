# Stacja Dializ

## 1. Identity

Szpital Praski's building F stands at Sierakowskiego and Jasińskiego.
The former mortuary pavilion has ivory masonry, an unusually tall
pediment over its corner entrance, low wings and intersecting clay-red
roof ridges. The dialysis unit occupies the first floor.
[Szpital Praski](https://www.szpitalpraski.pl/przychodnia/ambulatoryjna-stacja-dializ/)

## 2. Massing

Use the named OSM outline. Keep the pavilion kink where the tall
entrance is rotated from the street wings, the indented hospital-side
yard and the projecting south gable. Measurements use
`python3 -I tools/massing_parts.py 378,-1922,456,-1822 --heights`.

3D check: refs/stacja_dializ/3dtiles/stacja_dializ_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Stacja Dializ at 431, −1885 | Named hospital outline, 59 corners, 44 × 38 m, 818 m², h 7.6 m. LoD2 bands about 8, 10 and 14 m | Branching pale pavilion with a raised basement and one main clinical storey in the wings (about 2 × 3.7 m), and a substantially taller, rotated entry hall | fixed: subdivide the shell by roof and retain the courtyard-side cuts |
| Central corner hall | High LoD2 band, 148 m² around 14 m, ridge peaks near 15 m | One tall red gable running roughly east-west, with a high entry pediment and two roof slopes above a lofty hall | fixed: eave 12.1 m and ridge 15.1 m, rotated independently of the wings |
| Sierakowskiego wing | North end of the same outline, LoD2 around 8–11 m | Lower red hipped roof over the raised basement and main floor, with a short return into the tall hall | fixed: 6.8 m eave, 11.3 m ridge and lower connector |
| Jasińskiego wing and pharmacy end | South end of the same outline, LoD2 around 7–11 m | Long low red pitched range with a near-perpendicular gable at Jasińskiego, and a low west return | fixed: 6.8 m eave, 9.5 m connecting hip, 10.1 m long ridge and 11.4 m street gable |
| North access spur | Narrow projection on the north rim of the named outline | Low connection in the trees before the detached red roof, below the main pavilion's eave | fixed: separate 3.8 m flat-roofed access mass |
| 379, −1905 | Separate hospital block, 697 m², tag 10.9 m, LoD2 about 16 m | Pale flat-roofed slab northwest of the clinic | not ours: separate hospital block |
| Przychodnia przyszpitalna at 387, −1853 | Separate 1130 m² outline, tag 4.3 m, LoD2 around 8–10 m | Silver-grey pitched roofs on a U-shaped range across the internal drive | not ours: building D and its open court |
| 416, −1857 | 57 m² outbuilding, h 4.3 m, LoD2 about 4 m | Small flat grey structure west of the south gable | not ours: separate outbuilding |
| 416, −1917 | 72 m² outbuilding, tag 4.3 m, LoD2 about 7 m | Small red roof set apart to the north | not ours: separate hospital outbuilding |
| 449, −1824 | 297 m² school part, tag 4.3 m, LoD2 about 7 m | Low flat roof at the end of the sports grounds | not ours: school across Jasińskiego |

## 3. Facade

At the corner pediment the main axis is a tall opening over the red
door, between two arched blind niches. Use the rhythm
`[-1, 1.5, -1]`. Along Sierakowskiego the wings read as grouped taller
windows and blank piers. Use `[1, 1, -0.7, 1, -0.8]` for the north
wing and `[-0.6, 1, 1, -0.7, 1]` for the southern run. The projecting
Jasińskiego gable has three tall openings below a round oculus. Use
`[1, 1, 1]` centred between its solid end piers. Carry a lower band of
small basement windows to each side. The west yard uses simple sash
glazing. Use the 2025 Fotopolska front and 2019 Jasińskiego photo under
`refs/stacja_dializ/photos/` for the stone heads, light frames and base.

## 4. Roof

The top and orbits show red clay roofs on the station with grey eave
edges. The high centre is a two-slope gable. Its north wing is hipped and
lower. Its south wing has a short crossing gable over the street
projection, with the long lower ridge turning back into the plot.
Group pale chimney stacks near the roof junctions in the detailed build.

## 5. Colour and material

Wall is warm off-white `#dedbd2`, accent is cool grey basement render
`#999b9d`, and window frames are ivory `#f3f0e8`. The central entry
leaf is muted dark red. Use clay tile `#a84f3f` and pale stone
pediments in M_STONE with blue-grey M_PANE glass.

## 6. Ground

The red entrance at the corner stands above a short stair and ramp,
under the taller pediment. The Jasińskiego end has basement access
and a grey base. Follow the pavilion footprint for collisions and
keep the adjoining paved yards clear.

## 7. Night and hours

Night check: no night photo (searches by building name and street found daylight exteriors), family default

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | inner door under the central pediment | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low southern sun warms the pale Jasińskiego gable and sees the red tile above it. The small entrance light reflects on the wet corner stair while most upper windows stay dark.

## 8. Detail level and budget

L2 triangle budget 1450. Pre-build estimate 1184, including the roof
and eaves allowance.

```sh
python3 -I tools/facade_budget.py tenement_window:27 casement:16 gateway:2 shade:12 lesenes:4:6 chimney:6 --base=380 --budget=1450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | branching prism | 44 × 38 m overall, 6.8 m high at wing eaves | named footprint | M_STONE cream | Raised basement and low ranges |
| hall | rotated rectangular prism and gable | 17 × 8.5 m, 15.1 m ridge | street corner | M_STONE cream and clay | Tall pediment over the red door |
| north | hipped roof | 11.3 m ridge | Sierakowskiego wing | M_STONE clay | Short northern ridge |
| access | flat prism | 3.8 m high | north end beside the detached outbuilding | M_STONE cream and grey | Low access spur under the main eave |
| south | main hip and crossing gable | ridges at 10.1 and 11.4 m | Jasińskiego wing | M_STONE clay | Raised pharmacy end |
| openings | kit_tenement_window, kit_casement and kit_lesenes | one tall row and smaller basement openings | streets and yard | M_STONE and M_PANE | Stone frames and grouped windows |
| entry | kit_gateway and kit_lobby | one central bay | corner stair | M_STONE and M_PAVILION | Red door and tall glazed opening |
