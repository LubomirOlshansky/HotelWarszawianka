# Krakowskie Przedmieście 9 / Królewska

Krakowskie Przedmieście 9 stands on the west side of Krakowskie Przedmieście and the south side of Królewska (x −650..−534, z −732..−676). The east-facing café frontage is visible in Street View, 2021-08, x515_z715 h250. The site is `departament` in `landmarks/kp_krolewska.gd`.

## 1. Identity

The postwar corner block has four storeys, a continuous warm-grey stone grid around white casements, a dark-awning café frontage and a long, level roofline. Three wings turn south off the Królewska range, leaving two open yards.

## 2. Massing

3D check: refs/kp_mid/3dtiles/kp_mid_top.png 2026-12-26

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Królewska range | Building 304, 113 m long and about 13 m deep, map height 10.9 m | Four storeys below a level parapet. LoD2 primary deck around 23.4 m absolute | Fixed: deck 13.35 m above lowest ground |
| Krakowskie range | East end of building 304, 30 × 14 m | Four storeys, flat roof continuous with Królewska | Match: full-depth street wing |
| Centre return | Building 304, 17 × 13 m beyond the main bar | Square-ended arm between two yards | Match: open yards at either side |
| West return | Building 304, 17 × 17 m beyond the main bar | Square end at the western lane | Match: outer walls and open yard |
| Roof plant | LoD2 raised geometry at the junctions | Central low lift head, two round heads, paired vent rows | Match: raised forms on the deck |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| East | Krakowskie Przedmieście | 270 | Street View, 2021-08, refs/kp_sv/streetview/x515_z715_h250_2021-08.jpg and refs/kp_sv/streetview/x515_z715_h300_2021-08.jpg | yes | Nine upper bays in the stone grid, white frames, dark café awnings and shop glass |
| North | Królewska | 180 | Street View, 2022-06, refs/kp_sv/streetview/x598_z734_h140_2022-06.jpg and refs/kp_sv/streetview/x598_z734_h170_2022-06.jpg and refs/kp_sv/streetview/x598_z734_h200_2022-06.jpg, 3D view h180 | yes | Three upper rows and 34 axes. The orbit completes the run obscured by scaffold |
| West | Western lane | 90 | none (3D view h090 and h135) | no | Return wall with punched windows and the same roofline. Openings use the street wing's interval |
| South | Two yards and three wing ends | 0 | none (3D view h000, h045 and h315) | no | Light plain walls, smaller panes. The near street wing supplies window spacing where trees hide the openings |

The street rhythms for `kit_rhythm` are nine and 34 equal units, respectively. The three upper rows have white two-leaf windows, projecting stone strips at the bay boundaries, continuous horizontal rails and short iron guards at the bottom row. Królewska has a low run of rectangular windows. The east café glass fills the ground-floor height under the broad band of awnings.

## 4. Roof

Charcoal flat deck behind a continuous pale coping. Two lines of low vents follow the Królewska bar. The taller lift head is at the centre return and the round plant heads sit inboard of the two ends. Compact ducts and vents break up the wing roofs.

## 5. Colour and material

Warm grey stone (`PAL_GREY_STONE`) with slightly lighter grid rails, white painted sash, dark grey-blue glass and iron. The plain courtyard render is lighter. The deck is `PAL_ROOF_DARK`, with grey metal on the larger plant.

## 6. Ground

Walls extend to the terrain. The collider follows the model perimeter around both yards. The east café bays meet the pavement below the stone band.

## Night and hours

Night check: no night photo (the supplied corner views are daylight), family default  
Family: office tower, screens and shop glass  
Profile: office_rows

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| lobby | Café glazing at the Krakowskie entrance bays | Pale warm and cool white | Dusk to dawn, fewer panes late | `kit_shopfront`, `Use.RETAIL` |
| letters | Short generic café sign above the eastern café entrance | Warm amber | All night | `kit_letters`, `M_LAMP` |

The office rows share the workday schedule.

By day and in rain: the low sun warms the narrow stone rails; the wet paving below the east glass catches the café light.

## 7. Detail level and budget

L2, 4324 triangles of a budget of 4500. The L2 budget exception covers 43 hero bays plus the roof fittings along the full 113 m range. Geometry shares the landmark surface.

## 8. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| shell | Mapped comb perimeter | 113 × 30 m | Building 304 | Stone | Street corner and two open yards |
| panels | Stone grid with framed casements | 9 and 34 bays × three rows | East and north fronts | Warm-grey stone, white sash | Postwar frame grid |
| cafe | Glazed shop bays and sloped awnings | Nine bays | Krakowskie ground floor | Dark frame, glass and iron | Café band |
| deck | Recessed dark deck and coping | Full ring | Above the fourth storey | Tar grey and pale stone | Flat comb roof |
| plant | Lift head, round housings and vents | Three raised groups and two vent rows | Deck and wing junctions | Grey metal | Roof profile |
