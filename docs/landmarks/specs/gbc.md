# Gdański Business Center

Inflancka 4, south of Słomińskiego and west of the viaduct. Tower footprint centred at (-2017, -2487). The public fronts open south and west to Inflancka, the plaza and the courtyard. The GBC C entrance plaque is visible in `refs/gbc/street/map_112208870945262.jpg`. Owner `landmarks/inflancka.gd`.

## 1. Identity

- A dark blue-green tower with a flat L crown above an orange terrace on the lower wing.
- Two honey-beige pier-framed masses with a low joint, linked visually by the terrace colour.
- Four dark glass bars with near-white floor bands, an upright only at every third bay, charcoal setbacks and pale roofs.

## 2. Massing

3D check: refs/gbc/3dtiles/gbc_h000.png and refs/gbc/3dtiles/gbc_top.png 2026-12-26, with the orbit views in the same folder.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| tower and west wing | centre -2017,-2487, 74 m | dark L with a flat mechanical deck and a lower terracotta wing | fixed crown as a recessed deck inside a dark rim, ends stay at 74 and 54 m |
| stone house west and east | centre -1997,-2429, 45 m | two separate pier-framed volumes with the last occupied and mechanical stages stepped back | match 36, 42.5 and 46.5 m |
| stone joint | inside the stone outline | lower terrace between the wings | match 30 m |
| plaza piers | four unmapped verticals | four pale freestanding pylons | match |
| north and west bars | centre -2105,-2428, 30.7 m tag | two 31 m glass shafts below charcoal stages | match 38 m overall |
| link | inside the north and west outline | lower two-tone courtyard terrace | match 27 m |
| two south bars | centre -2081,-2384, 45 m tag | linked at a corner, both at the height of the north bars | match 38 m overall |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South and southwest glass bars | Inflancka | 0 | refs/gbc/street/map_112208870945262.jpg refs/gbc/street/map_209296284350181.jpg | yes | Pale slab bands with ribbons of glass, an upright every few bays, above separate door and shop glazing, dark fascia, entry canopy and the C marker. The old continuous base glass hid those divisions. |
| South and southeast stone wings | the plaza and estate street | 45 | refs/gbc/street/map_189154983081792.jpg refs/gbc/street/map_168418171790289.jpg | yes | Warm stone piers break up the recessed double-height foot. The model gives the central entrance a transom and divides the glass between proud piers. |
| East tower | the viaduct | 90 | refs/gbc/street/map_735260006257351.jpg | yes | Blue-black reflective glass with fine dark fins with a flat dark crown. The foot follows the plaza-side glass rhythm as a guess. |
| North | rail cutting and access lane | 180 | none (the local street pack looks across the viaduct or into Inflancka) | no | Guess below the upper facade. Dark openings continue the adjacent bay rhythm. The orbit shows white crown lettering and the equipment behind it. |
| West and courtyard | service lane and internal court | 270 | refs/gbc/street/map_765999103973026.jpg | no | Pale slab edge behind raised planting. Guess deeper in the court, extending the photo's white band and teal glass rhythm. |

## 4. Roof

The tower's exposed gravel deck has paired cooling banks, a lift head and silver ducts below a dark upstand. The low wing and link have terracotta decks, shallow rails and planted beds. The sandstone wings have pale mechanical caps with compact units. The glass bars keep pale roof fields and dark set-back crowns. Their rectangular wells expose dark liners and cooling rows below roof level. The lower strips under those crowns read as terrace ledges.

## 5. Colour and material

The pale frame #e2e4e0 and blue-green glass #33494d follow the unobstructed faces in the C corner photo. The sunlit, unshaded stone in the square-on entrance photo sets the #dbc39d wall against #3a4046 glass. The tower uses #2c4a4d, terrace #9a6a58 and roof #b1b1ac. The site uses the existing building material and UV codes.

## 6. Ground

The mapped outlines own street-level collision. South and plaza fronts get framed shop doors and galleries where photographed. Window returns over the access lane follow the closest photographed front. The paving and carriageways come from the map.

## 7. Night and hours

Night check: refs/dworzec_gdanski/street/map_1473538791578102.jpg (Saturday 2026-11-28, 16:44, from the viaduct): the tower stands dark, with a scatter of single lit rooms and no lit crown

Family: office tower, edge and crown

Profile: office_panes

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| lobby | entrance bays on the plaza and stone foot | pale amber | dusk to dawn | kit_display_window |
| screen | photographed street shop bays | independent amber and window tones | retail hours, declining at closing | kit_shopfront under retail |
| letters | tower and glass bar fascia | cool white | dusk to dawn | kit_letters with M_LAMP |

Physical office panes take their own work rank. The tower's skin lights by floor runs on the same clock. Weekend and late-night office occupancy falls, while the entrance glass stays on.

By day and in rain: the south facade bands and limestone catch low sun. Wet plaza paving can reflect the warmer lobby glass and cool crown signs.

## 8. Detail level and budget

L3. 5170 triangles measured, budget 6204. The site cap is 7500 for the office campus, including its stepped crowns, roof plant and public entrances.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| G1 | prism and parapet | 74 and 54 m | tower and west wing | office skin, stone | L crown and low terrace |
| G2 | kit_cooling_row and low boxed plant | banks of 3–5 | tower and stone roofs | shared metal and stone palette | exposed plant |
| G3 | prism and kit_pier_slots | 36 to 46.5 m, 66 cm piers | stone wings | limestone and dark pane | setbacks and entrance relief |
| G4 | kit_panes and prism | 3.7 m floor pitch | glazed bars | teal glass and pale slab edges | alternating dark bays |
| G5 | kit_roof_service_well | 1.25 m deep | crowns of the four bars | gravel and charcoal | long open cooling wells |
| G6 | kit_terrace_rail and kit_hedge_planter | 1.04 m rail | lower roof terraces | glass, stone and green | inhabited decks |
| G7 | kit_shopfront, kit_display_window and kit_canopy | 4–7 m tall frontage | public feet | office and retail panes | framed entries and shop frontage |
| G8 | kit_letters | 0.27–1.65 m tall | door marker and roof fascias | shared lamp code | GBC C and parodied tenants |
