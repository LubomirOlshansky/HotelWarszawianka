# Teatr Narodowy, Wierzbowa 3

## 1. Identity

The National Theatre's Wierzbowa stage and technical block, across from the main theatre. Pale stone
and plaster wrap the crossing with open square piers and a balustraded loggia. The dark square grid
on Niecała marks the higher block beside the corner. Site `teatr_narodowy` is built in
`game/scripts/landmarks/wierzbowa.gd`.

## 2. Massing

3D check: refs/narodowy/3dtiles/narodowy_top.png 2026-12-20 and again by the lane session 2026-12-26

The earlier top view is outside this checkout. The lane session describes five storeys around a flat
roof and stepped plant. The local LoD2 mesh locates the sunken court and rooftop volumes. The new
shared mesh owns the whole building. The map outline identifies the LoD2 run to remove.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main block | Building [6912], 52 corners, 2774 m², 14.2 m tag | five storeys, about 21 m to the main roof | fixed: original outline with a 20.8 m deck and stepped cornice |
| crossing portico | return on Niecała and the adjoining Wierzbowa line | shallow cut corner under the cornice | fixed: deep ground and upper openings modelled from the crossing photos |
| Niecała grid block | short projecting run next to the crossing | higher wall beside the main eave | fixed: independent shoulder and a square 4 × 4 opening high on its street face |
| recessed court | inside the southern half of the theatre outline | low irregular court and terraces near the Fredry buildings | match: one simplified six-sided court open to the sky |
| rooftop plant | within the theatre outline | clustered boxes at several heights and a low rooftop block | match: plain boxes follow the LoD2 clusters, with simplified extents and steps |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Wierzbowa and the Niecała crossing | north-east front and short cut return | 135 | refs/fredry6_far/street/map_1097005331797139.jpg refs/fredry6_far/street/map_1207207237214825.jpg refs/niecala_ug/street/map_869832765080699.jpg | yes | two broad bays at the crossing, the opening on the return, deep square loggias over the square piers, stone balustrades, four-pane windows, a narrow vertical glazed bay and a stepped cornice |
| Niecała | north-west service frontage | 225 | refs/fredry6_far/street/map_1256403024761878.jpg refs/niecala_wieza/street/map_1196077554174147.jpg refs/niecala_ug/street/map_3726515424231900.jpg | yes | grid window high on the near block, ground-floor slot windows between narrow piers and recessed garage doors, string course, grouped tall windows in two rows and small top pairs |
| Southwest car park | blank end at the southern end of Niecała | 315 | refs/fredry6_far/street/map_1256403024761878.jpg | yes | a single pale grey plane with the thin brown seam at the far edge |
| Fredry | east and south-east run from the rounded Wierzbowa end | 45 | none (available street frames crop the rounded end and omit the main run) | no | the main run follows the service facade order described by the lane session |
| Court and party walls | recessed court and south range adjoining Fredry buildings | 0 | none (recess and adjoining buildings screen these walls from the street) | no | broad pale walls with sparse dark glazing facing the court |

Wierzbowa groups from the crossing are `kit_rhythm` runs `[1]`, `[1]`, a tall glazed split, `[1]`
and `[1, 1, 1, 1]`, with one return bay. Niecała groups from the crossing to the car park run
past the 4 × 4 block, then `[1, 1]`, `[1, 1, 1, -0.55, 1, 1, 1]`, `[1, 1, 1]` and
`[1, 1, -2, 1]`. Negative weights hold blank spaces. Fredry's shorter groups and the hidden
court windows are estimates. The named `map_*761878.jpg` is absent from this checkout. The
substitute `map_1256403024761878.jpg` shows the same front and end wall from the car park.

## 4. Roof

Flat charcoal deck around the recessed court, with a shallow stepped crown at the crossing.
Eight plant volumes and a second tier on the central rooftop block follow the LoD2 roof clusters.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Pale plaster | #eceae5 | M_STONE |
| Piers and trim | #ddd8cc | M_STONE |
| Blank end | #d1d0cb with #775f52 at the seam | M_STONE |
| Roof | #555859 | M_STONE |
| Joinery and glazing | #343536 frames, #3e464b glass | M_STONE, M_PANE, M_PAVILION |

## 6. Ground

The foundation follows the lowest sampled ground along the outline. Ground collision follows the
outside walls and goes around the piers to the foyer glazing along the open portico.

## 7. Night and hours

Night check: refs/teatr/street/map_1182890895486321.jpg 2020-06-21 (Wierzbowa at the Fredry end)

Family: residential grid, screens and shop glass

Profile: public_dark

The night frame shows dark upper windows and isolated ground-floor light. The warm foyer at the
crossing is an authored lighting choice.

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| lobby | behind the Wierzbowa portico and its Niecała return | warm amber | evening lobby schedule, dims late | `kit_curtain_grid` with `PANE_LOBBY` |

By day and in rain: low sun picks out the square piers and the stepped roofline. The recessed
openings shade the glazing and the wet pavement picks up warm foyer glass at the crossing.

## 8. Detail level and budget

L3, budget 6000 triangles for a named theatre with three street fronts and its own massing, court
and roof plant. Measured 2026-12-26 at 3690 triangles for the whole site. The former facade pass
used 3744 of 4000 triangles over the LoD2 mass.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| envelope | shared wall and roof volumes | 20.8 m deck | mapped 52-point outline | plaster, stone and charcoal roof | whole building |
| piers | shared box volumes | double-height, about 1.2 m square | Wierzbowa and crossing return | pale stone | open portico |
| recesses | `kit_curtain_grid`, `kit_deep_loggia` | 2.15 m deep | ground-floor foyer and band above it | glazed openings with shaded stone cheeks | depth and night foyer glass |
| balustrades | shared stone baluster panel | about 1 m high | across upper openings | pale stone | square loggia rail |
| grid | `kit_curtain_grid` | about 5.4 × 6 m | high on the projecting Niecała block | pale bars, dark glass | square 16-pane grid |
| service base | `kit_slotted_wall` | 0.48 m depth | Niecała and Fredry | stone piers and dark glazing | tall slot windows and garage recesses |
| upper windows | `kit_casements` | tall 2.75 m, small 0.87 m | street rows above the string course | dark metal and glass | groups of tall windows and paired top lights |
| crown | `kit_ledge_ring`, `kit_silhouette` | two shallow ledges, 0.8 m crown at the corner | main eave and crossing | pale stone | stepped outline |
| plant | shared box volumes | 1 to 3.35 m above deck | roof | grey walls and dark caps | stepped plant and low rooftop block |
