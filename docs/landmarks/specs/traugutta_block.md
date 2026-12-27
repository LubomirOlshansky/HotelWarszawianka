# Traugutta office block

The south-side office block on Romualda Traugutta faces north across the street from the academy grounds, behind the Finance Ministry's north court (x −579..−544, z −561..−539). Its entrance and paired windows appear in Street View, 2022-06, x563_z573 h170. The site is `traugutta_block` in `landmarks/kp_krolewska.gd`.

## 1. Identity

A five-storey beige office house with nine paired bays, a warmer two-storey stone base, one tall upper window row with shallow iron guards and a straight cornice. A long raised plant housing sits on the dark flat roof.

## 2. Massing

3D check: refs/kp_mid/3dtiles/kp_mid_top.png 2026-12-26

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Office block | Building 2435, about 33 × 15 m, tag height 17.5 m | Five rows, raised entrance and shallow offsets on the returns. LoD2 deck around 31.4 m absolute | Fixed: deck 19.8 m above lowest ground, mapped plan |
| Plant | LoD2 raised roof strip | A single long box set in from the edges, small separate vents | Match: long housing and low vents |
| Ministry north range | Separate mapped outline south of site | Large light-roofed range behind the parking court | Not ours: the Ministry site's own model |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| North | Traugutta | 180 | Street View, 2022-06, refs/kp_sv/streetview/x563_z573_h170_2022-06.jpg and refs/kp_sv/streetview/x620_z556_h150_2022-06.jpg | yes | Nine paired axes, fifth lower bay with entrance steps, two tones of stone, taller third row and iron guards |
| South | Ministry parking court | 0 | none (3D view kp_asp h000 and kp_mf h287) | no | Five rows of punched windows. Use the front's cadence behind the foliage |
| East | Short passage by the Ministry | 270 | none (3D view kp_mid h270 and kp_mf h197) | no | Short end with punched openings, shallow offsets and continuous coping |
| West | Side yard | 90 | none (3D view kp_asp h090 and kp_mf h107) | no | The same eave and a short return, partially obscured by trees |

The front uses `kit_rhythm` with nine equal units. Each unit reads as two glass leaves separated by a strong mullion. The recessed entrance replaces the ground pair in the centre. The back repeats the rhythm in flat glazing and the narrow ends use smaller groups.

## 4. Roof

Dark membrane, light edge coping, a long raised plant enclosure and small metal vents. The enclosure sits toward the front half of the deck and reads as a single strip from above.

## 5. Colour and material

Cream stone above and warm beige below the string course. Pale surrounds, dark window frames and blue-grey glazing. Grey granite at the plinth and stair, with charcoal roofing.

## 6. Ground

The outline carries wall collision. A straight granite stair connects the street-side terrain to the raised door, with cheek walls and rails.

## Night and hours

Night check: no night photo (the supplied Traugutta views are daylight), family default  
Family: office tower  
Profile: office_rows

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| lobby | Centre entrance on Traugutta | Warm amber | Dusk to dawn | `kit_display_window`, `M_PAVILION` |

The tall and short office panes follow the office schedule.

By day and in rain: the low sun picks out the upper stone and shallow cornice; the dark lobby glass and wet entrance steps catch light from across the street.

## 7. Detail level and budget

L2, 1788 triangles of a budget of 1800. One shared landmark surface.

## 8. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| shell | Two-tone prism | 33 × 15 m, five storeys | Building 2435 | Cream and beige stone | Office silhouette |
| facade | Paired casements and guards | Nine pairs × five floors | North front | Dark frames, grey-blue glass | Tall middle row and regular rhythm |
| entrance | Stair and door | One central flight and landing | North plinth | Granite, iron and glass | Raised entrance |
| roof | Deck, coping and raised plant | Long inset box on flat roof | Full outline | Charcoal deck and grey plant | Roof silhouette |
