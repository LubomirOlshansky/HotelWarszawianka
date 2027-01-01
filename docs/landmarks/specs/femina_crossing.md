# Femina crossing

## 1. Identity

Al. Solidarności 82 (−2042, −938) is the northeast house, facing south-southeast onto Solidarności and west-northwest onto Jana Pawła II. No. 82A (−2145, −888) stands northwest, facing south-southeast and east-northeast onto the same streets. No. 119/125 (−2108, −812) stands southwest, facing north-northwest and east-northeast. The addresses come from the map. The street passes show the pale arches of 82A and the dark tower with a red banner at 119/125. The northeast corner has a rounded stack of bays over a brown-grey shop base. Its restaurant sign uses the game's SKRZYDLAK name.

## 2. Massing

3D check: refs/femina_crossing/3dtiles/femina_crossing_top.png 2027-01-01; true-scale frames refs/m_fem_top, m_fem_n, m_fem_s and m_fem_w; all three plans agree, two of the heights do not (an earlier version of this line said they did, from looking only). Measured by laying the map outlines and a metre scale over straight-down and 20° views, to about 0.5 m in plan and 1 m in height; heights are over the street in front.

| Volume | Map footprint bounds (x, z) | 3D view | Verdict |
| --- | --- | --- | --- |
| Northeast | −2081…−2003, −967…−909, 24.1 m | Plan within 0.5 m, roof edge about 24.5 m, six storeys, curved southwest end; a round roof drum about 8 m across | Match in plan and height, corner radius fixed at 6 m; the drum is left out (seen only from the air) |
| Northwest | −2176…−2114, −926…−850, 20.8 m | Plan within 0.5 m, roof edge about 24 to 25 m under a heavy cornice; a round roof drum about 8 m across | Differs: the map height is 3 to 4 m too low, about one storey; the drum is left out |
| Southwest | −2139…−2076, −835…−789, 30.7 m | Plan within 0.5 m, cornice top about 34 to 35 m, long block with a stepped courtyard wall | Differs: the map height is about 4 m too low, about one storey |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Northeast south and west | Solidarności and Jana Pawła II | 315 | refs/femina/street/map_702556571397234.jpg | yes | Curved junction end and light upper stone, with the base developed from the 2026 street-photo brief |
| Northwest south and east | Solidarności and Jana Pawła II | 315 | refs/femina/street/map_690269289354331.jpg | yes | Pale stone, deep round arches and a tight grid of square windows |
| Southwest north and east | Solidarności and Jana Pawła II | 270 | refs/femina/street/map_2357800154378838.jpg | yes | Dark tower, tall base and vertical red banner |
| Courtyards and rear returns | Interior of each block | 135 | none (the street passes stay on the avenue) | no | Plain stone and windows following the mapped setbacks |

The northeast base has arches on a roughly 4.5 m pitch and small square panes under the 7.5 m cornice. Four rows of upright 1.3 × 1.8 m windows sit in pale surrounds, with occasional dark loggias. Three glazed facets per level turn the corner between flat pilasters. The northwest upper grid has balconies at every fifth axis on floors 2 and 4, counting the ground floor as 0. A second cornice separates the southwest tower's top two rows. Its narrow end carries a 3 m wide red RABAT banner with upright letters read downwards.

## 4. Roof

Simple roof decks on the mapped footprints, with two short mobile masts on the northeast deck. Its attic parapet rises over the curved bay.

## 5. Colour and material

Northeast base `#a8937c`, upper stone `#ddd2b8`. Northwest pale cream `#d9d1c0`. Southwest brown-grey `#7d6b58` with cream frames. Dark bronze sash, coloured cloth and warm shop glass use the shared landmark material.

## 6. Ground

The shared ground row supplies low display glazing, stone sills and glazed doors at individual pavement heights. The facade kit supplies the 0.45 m outer reveals and the high arched transoms. Doors occur every third bay. Coloured awnings cover about half of the arches, with a hanging blade on every second named tenancy and at SKRZYDLAK. Northwest trades are florist, pharmacy, bakery, used books and bank. Southwest trades are florist, bookshop and bar. The car collision line follows the masonry and the recessed shopfronts.

## 7. Night and hours

Night check: no night photo (the supplied street passes show overcast daylight)

Family: screens and shop glass, neon and letters

Profile: retail_podium, flats_warm

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Lobby | Lower rooms and glazed doors | Warm | Shop profile hours | kit_ground_row |
| Screen | Arched transoms and residential rows | Warm | Dusk to late evening by room | kit_arch_glass, kit_panes |
| Letters | Shops, white SKRZYDLAK lettering and RABAT banner | White and cream | Dusk to dawn | kit_letters |
| Edges | Hanging blades at entries and retail piers | Enamel and warm lamp | Dusk to dawn | kit_shop_blade |

By day and in rain: Stone cheeks and the awnings cast distinct shadows over the shop panes. The wet-street view picks out the warm glazing and white capitals.

## 8. Detail level and budget

L2, triangle budget 18000. Exception for three separate houses in one site, with a maximum of 7000 per house. Detail is concentrated at street level.

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| arcade | Cut round spandrels and inset shop row | 0.45 m reveal | Street floors | Shared stone and warm panes | kit_arch_wall, kit_ground_row |
| signs | Capitals and hanging blades | Capitals at least 0.35 m | Street floors and tower banner | M_LAMP | kit_letters, kit_shop_blade |
| bays | Three glazed facets in a curved stack | 6 m radius | Northeast corner | Pale stone and pane modes | kit_hooded_pane, kit_pier_slots |
| grid | Framed panes and occasional balconies | Four, three and seven upper rows | Houses and yards | Shared stone and pane modes | kit_casements, kit_panes, kit_balcony_run |
| caps | Banded edges and attic parapet | At roofs and storey breaks | Perimeters | Shared stone | kit_ledge_ring, kit_parapet_ring |
