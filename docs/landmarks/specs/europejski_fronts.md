# Plac Europejski and Wronia, street fronts (site `europejski_fronts`)

Wronia 31 at (-2627, 193), north of Łucka in the game map, and the white Wronia flats and shops immediately north at (-2610, 147), (-2619, 111) and (-2633, 111). The 2026 street observations supplied with the brief identify the tenancies. The existing FROGS placement identifies the Wronia 31 east frontage.

## 1. Identity

1. Dark graphite piers and tall, recessed glazing at Wronia 31, with a bistro and clinic.
2. The rounded south-east lobby has a warm wood soffit and a revolving door.
3. White render, colourful awnings and shallow glass balconies on the street fronts of the flats and shops.

## 2. Massing

3D check: refs/europejski/3dtiles/europejski_top.png 2027-01-01; true-scale frames refs/m_eur_top, m_eur_n, m_eur_s and m_eur_w; the plans agree, two of the heights do not (rows marked "differs"). Measured by laying the map outlines and a metre scale over straight-down and 20° views, to about 0.5 m in plan and 1 m in height; heights are over the street in front.

| Volume | Map | 3D view / street survey | Verdict |
| --- | --- | --- | --- |
| Wronia 31 | 50.5 m at (-2627, 193) | Blade to 50.5 m over a 25 m block, graphite grid and 4.5 m glass base | match: volumes as measured in wronia31.md; this spec adds only street-level cladding |
| White flats | 17.5 m at (-2610, 147) | Plan within 0.5 m. Eaves about 15 m, a low pitched roof with dormers to about 18 m | differs: ours is a flat-topped 17.5 m wall, about 2.5 m high at the eaves and without the pitch; street front with two lower balcony levels fixed |
| White shops | 7.6 m at (-2619, 111) | Plan within 0.5 m. Roof edge 7.3 to 8.3 m, air-conditioning plant to about 12 m | match: footprint and wall; the roof plant is left out |
| Hall behind the shops | 14 m at (-2633, 111) | Plan within 0.5 m. A flat roof at about 5 m, and along the square a glazed lean-to falling from 4.4 to 3.7 m | differs: the map height is about 9 m too much, so ours stands over the shops where the real one is hidden behind them |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Wronia 31 south | Łucka | 0 | refs/wronia31/street/map_133780196054957.jpg and the 2026 street observations | yes | Graphite grid, dark glass, bistro, rounded warm lobby |
| Wronia 31 east | Wronia | 90 | none (position from the mapped chain frontage and the street survey) | no | Clinic and the existing chain front |
| Wronia flats east | Wronia | 90 | none (described in the 2026 street survey) | no | White render, bakery and barber, glass balconies |
| White shops west | Plac Europejski | 270 | none (described in the 2026 street survey) | no | White render and wine-bar awning |

## 4. Roof

Existing roof and upper massing.

## 5. Colour and material

Graphite stone, graphite-blue glass and warm timber at Wronia 31. Off-white render with ochre, teal and burgundy awnings at the white buildings. All use the existing landmark materials.

## 6. Ground

Each shop and lobby samples its own threshold. The street-front cladding ends at the buildings, away from the carriageway. The east storefront row is interrupted at the existing FROGS frontage.

## 7. Night and hours

Night check: no night photo (the supplied December survey was photographed by day), family default

Family: office tower, screens and shop glass

Profile: office_rows

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| lobby | Wronia 31 rounded corner | Warm wood and cream | Dusk to dawn | `kit_ground_row`, biuro |
| letters | Five street tenancies | Warm white | Dusk to dawn | `kit_shop_sign`, lamp letters |

By day and in rain: the white render catches the low sun. The wet street reflects the warm storefronts.

## 8. Detail level and budget

L2 street fronts. Mesh budget 3450 triangles, an exception for four buildings with three runs of glass balconies.

## 9. Parts table

| Part | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| office_row | Recessed shop and lobby modules | 4.5 m high | Wronia 31 street faces | Existing stone and pavilion glass | Graphite grid and warm lobby |
| flats_row | Shop modules, projecting blades and awnings | 4.2 m high | Wronia frontage and plaza return | Existing stone and pavilion glass | White render and coloured awnings |
| balconies | Glass balustrade and slab | 0.85 m deep | First two street-side levels | Existing facade kit | Glass balconies |
