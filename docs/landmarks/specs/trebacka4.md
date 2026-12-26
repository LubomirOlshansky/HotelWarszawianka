# Trębacka 4

## 1. Identity

Trębacka 4 around (-754, -1057), north side of the street. Its sandstone base and cream fronts face south-south-east, over a pair of northern court wings. Site key `trebacka4` in `game/scripts/landmarks/moliera.gd`.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, orbit of 8 headings and top (`moliera_top.png`, `moliera_h000.png` to `moliera_h315.png`).

Map roof heights are LoD2 bands above the lowest sampled ground per footprint. The 3D view column records the lane session's description.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| street range | 77 × 43 m open-outline complex, 16.7 and 19.1 m roof bands | Four-storey range with two low links and slightly raised centre | fixed: five sections and hipped volumes |
| yard wings | two 13 m wide prongs in outline | Two wings of about 30 m, 4 rows | fixed: separate hip roofs |
| north court closure | opening in footprint | Low blank ribbed wall | fixed: separate wall leaves the court open above |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west street link | Trębacka | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Low narrow link with one gateway below four small upper bays. |
| west street wing | Trębacka | 0 | refs/trebacka_w/street/map_835212555878845.jpg | yes | Broad stone plinth, deep horizontal rustication and white frames. Six paired bays counted by the lane. |
| projecting middle | Trębacka | 0 | refs/trebacka_w/street/map_835212555878845.jpg | yes | Projection and cream wall over a rusticated base. Lane view counts five paired bays, taller hooded first-floor openings, red shutters and a central door. |
| east street wing | Trębacka | 0 | refs/trebacka_w/street/map_955659627368513.jpg | yes | Warm smooth plinth, rustication and recessed white frames. Six paired bays counted by the lane. |
| east street link | Trębacka | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Short three-storey link with a gateway and small windows. |
| west outside | west neighbour parcel | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Cream wall with six plain bays in four rows and a blank short link end. |
| east outside | east neighbour parcel | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Four rows of six windows under the hip and a blank short link end. |
| west wing inside | open court | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Four plain rows of six windows in cream plaster. |
| east wing inside | open court | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain cream frontage with four rows across six bays. |
| recessed main back | open court | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Four window rows under the rear pitch of the front range. |
| west wing north end | north court edge | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Pale end wall, simple openings and hipped roof. |
| east wing north end | north court edge | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain end openings beneath the hipped roof. |
| court screen | north court edge | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Windowless beige closure with vertical ribs toward the court. |

## 4. Roof

Standing-seam silver-blue hips over the five principal volumes. Middle hip is slightly greener. Fifteen small brick chimneys along the ridges.

## 5. Colour and material

Cream plaster #e8d6a6, sandstone #cfae7f, trim #f0e6cf, zinc #a9b6c2 and dark-red shutters. All faces use the shared building mesh and material codes.

## 6. Ground

The terrain datum comes from the low footprint edge. Solid ring collision around wings and links. The north court screen is also solid.

## 7. Night and hours

Night check: no night photo (the lane supplied daylight coverage and the orbit), family default

Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | centre door transom and entrance glass | warm amber | dusk to late evening | kit_lobby with closing hours |

By day and in rain: low light warms the base and picks out the hoods; wet stone picks up the entrance colour.

## 8. Detail level and budget

L2, triangle budget 3000. Street and roof features carry the detail.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | hipped court ranges | two wings | north of the facade | M_STONE | court massing |
| hoods | straight projecting hoods | five bays | centre, first floor | M_STONE | tall paired casements |
| zinc | folded standing seam slopes | five hips | whole roof | M_STONE | silver silhouette |
