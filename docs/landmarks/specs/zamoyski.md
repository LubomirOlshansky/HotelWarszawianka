# Pałac Zamoyskich

Nowy Świat 67/69, west side of the street facing east toward Pałac Staszica. The mapped
outline runs from x −458.9 to −425.4 and z −468.3 to −342.9. Site `zamoyski` in
`game/scripts/landmarks/kp_zamoyski.gd`. The yellow house at Krakowskie Przedmieście 1 has
its own [spec](kp_nowy_swiat_69.md).

## 1. Identity

- A 125 m stone frontage stepping out at its middle and ends as the street bends.
- A three-door centre framed by four round columns on tall square bases. A second entrance in
  the south range has two columns. The ground floor has banded stone and a dark plinth.
- A light-grey sheet roof with end hips, a cross-gable above the central east projection,
  dark rooflights and pale ridge chimneys. A lower dark deck finishes the row at Świętokrzyska.
- Three upper window rows and wide horizontal courses. The garden side has three shallow risalits.

## 2. Massing

3D check: refs/kp_south/3dtiles/kp_south_top.png 2026-12-26, with the close h080, h170, h260 and h350 views.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Pitched body | `buildings[228]`, 165 points, one 125 × 17 m envelope | A hip at either end of the long body, one garden-facing wall and one street-facing wall | Match. The rendered walls keep the mapped turns and split at the deeper steps. Eaves run at 18.1 m above the low ground and the ridge at 22.1 m. The window-sized outline serrations become dressed openings. |
| End risalits and centre | Street-front offsets about 0.4–0.8 m. A deeper middle step is also visible on the garden outline. | Raised end cornices and hips, east centre cross-gable, wider west centre risalit | Match. Each rise splits the wall planes and bends the courses. The east gable valleys meet at the main ridge. |
| Flat south range | The last 30 m of `buildings[228]`, to the diagonal corner at Świętokrzyska | Lower dark deck, low rim and small roof plant | Match. Recessed 16.9 m deck with a 0.62 m parapet and vents. |
| North house | Adjacent `buildings[142]` | Lower eave and a dark brown roof with dormers on both pitches | Not ours. The neighbouring shell is `kp_nowy_swiat_69`. |
| Garden | Separate open space to the west | Garden runs alongside the row | Not ours. The model closes the west wall along the garden edge. |

Heights use the h170/h350 roof sections and the local LoD2 height bands of approximately 17, 20
and 22 m. The building has no internal court. The separate Foksal outline has the same map name.

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| East, pitched body | Nowy Świat | 90 | Street View, 2021-08, refs/kp_sv/streetview/x426_z417_h290_2021-08.jpg and refs/kp_sv/streetview/x426_z417_h250_2021-08.jpg | yes | Round columns, arched timber doors, a taller middle fanlight, banded base and an adjacent arched window. The five facade groups read in 3D view h260. |
| East, flat range | Nowy Świat | 90 | Street View, 2021-08, refs/kp_sv/streetview/x417_z356_h320_2021-08.jpg and refs/kp_sv/streetview/x417_z356_h250_2021-08.jpg | yes | Paired fluted columns at the doorway, worn stone and rectangular windows between ground-floor piers. |
| South return | Świętokrzyska | 0 | none (Street View 2026-06 catches the distant corner only. 3D view h350 shows the return.) | no | Three upper axes between shallow stone uprights, above two rows of low openings and a stone plinth. |
| West | Garden | 270 | none (3D view h080 and h090 are the garden references.) | no | Projecting end groups and wide middle risalit, three window rows, a tall middle arch among smaller arches and the lower flat range. The flat range continues the east rhythm through the tree screen. |
| North junction and pitched south return | Adjoining ranges | 180 | none (3D views h170 and h350 show the exposed party-wall strips.) | no | Both hips close over the party walls. Horizontal courses turn the corners. |

- Pitched east rhythm, north to south, is 3 / 8 / 5 / 7 / 3 axes. The centre uses weights
  `[1, 1, 1.22, 1, 1]` in `kit_rhythm`. Its three central openings have panelled leaves and iron
  fanlights. Two shallow relief panels sit over the side doors. The piano nobile hoods stand proud
  of the stone.
- Garden rhythm is 3 / 7 / 7 / 8 / 3, with exposed end bays and a broader central bay. The few
  obscured arches carry on the visible rhythm of the same wing.
- The flat range uses eight street axes and eight garden axes. The return at the crossing has
  three axes. Pale uprights span the taller upper windows there.

## 4. Roof

Pale standing-seam sheet metal on the hipped main roof and gable, with six capped chimney stacks
and sixteen low flashed rooflights. Rooflights follow the pitch and cluster mostly near the ridge
on the garden side. Hips close the row at the ends with lifted eaves. The flat range has a charcoal
deck, pale coping and eight low ventilators.

## 5. Colour and material

Weathered beige-grey stone `#aaa297`, darker ground-floor stone `#989086`, warmer trim `#c4bbae`
and grey plinths `#817b72` in `M_STONE`. Iron and smoked glass shade the reveals against the stone.
The sheet roof is `#bdc3c7` and the flat deck is `PAL_ROOF_DARK`.

## 6. Ground

The wall datum is the low point of the mapped building from `map.terrain_height`. The stone base
runs into the terrain. Car collision follows the principal wall planes and the corner at the crossing.
The arched doors sit against solid backing stone.

## Night and hours

Night check: no night photo (the supplied palace orbit and street-level photographs were taken in daylight), family default.
Family: floodlit stone
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | Palace stone on the street, return and garden sides | subdued warm cream | dusk to dawn | `FLOODLIT_SITES` and `kit_flood(FLOOD_SOFT)` |
| lobby | The three street portal fanlights | warm white | dusk to dawn | `kit_round_window` with `M_PAVILION` |

By day and in rain: low sun catches the projecting pale courses and caps. Wet paving picks up the
subdued stone wash and the warm portal glass.

## 7. Detail level and budget

L2, triangle budget 5700. This budget exception covers the 125 m footprint with two roof types, two
long facades, a short return and six portal columns. The full row's budget is 7800 across two sites.
Each site's geometry uses one shared surface.

## 8. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| stone_shell | stepped wall planes | about 95 × 16 × 18.1 m | pitched body | M_STONE | deep eaves and risalits |
| main_sheet | segmented hips and valley gable | 4 m rise | above the stone shell | M_STONE pale sheet | long pale roof |
| roof_fittings | capped shafts and framed panes | six stacks and sixteen rooflights | ridge and slopes | M_STONE and dark glass colour | roof rhythm |
| main_portal | three arches under stone entablature | about 9 × 4.9 m | east centre | M_STONE and M_PAVILION | four round columns and arched doors |
| side_portal | paired fluted columns | about 3.1 × 4.5 m | flat range facing east | M_STONE | entrance toward the crossing |
| window_rows | hooded casements and flat panes | three upper rows | east and west pitched facades | M_PANE and M_STONE | traceable bay rhythm |
| south_deck | irregular recessed deck and coping | about 30 × 15 m | Świętokrzyska end | M_STONE | dark flat roof |
| south_plant | low metal boxes | eight groups, up to 0.9 m tall | flat deck | M_STONE | pale vents on charcoal membrane |
