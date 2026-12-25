# Plac Zbawiciela street ensemble

## Detail level and budget

L3. Budget 10000 triangles for `zbawiciela_plac`, including the Plan C frontage.
This ensemble is an exception to the single-building L3 limit. Before the frontage refit,
the arcades and Plan C measured 5716 triangles. The plan allows 2300 for the retained
shells' street faces, 1000 for window and stringcourse work above the terraces, and 900
for the two distinctive northern corners and transitions. Use shared building materials
and the existing storefront neon. Verify the three reel views in 02:00 rain, daylight,
and separate closeups of the street returns.

The frontage refit measures 9786 triangles.

Refit of 2026-12-24 for the square's reel: the southwest and northeast houses get their real depth,
height and roofs; Mokotowska 15 left for its own site. Measured 10123, budget unchanged.

Corner house refit (2026-12-11, F's pin on the fronts study: "modelled below, nothing above"):
planned 12000 before the build, 2000 for the northwest corner house's dressed upper floors and
for windows on the blank yard and end walls of the two western backings; measured 11598.

## Identity

Cream Tuscan shafts support a deep stone entablature with an open stone balustrade above.
Three sections curve around the square. The short frontage opposite the southwest sweep
and the street returns use round-headed bays. Recessed café glazing and pendants follow the
curves. The Plan C frontage sits by the northern end of the northeast arcade, at
Plac Zbawiciela 4 / Aleja Wyzwolenia 18.

Cream masonry, projecting courses and warm shop bases link the four arcade runs to
the first blocks along the adjoining streets. Domańskich keeps its splayed corner,
Balcon keeps its glazed crown, and the older tenement north of Plan C keeps its higher
roofline, green attic and layered balconies.

## Massing

3D check: refs/zbp/3dtiles/zbp_top.png 2026-12-07

The square is centred at (−411.2, 1566.0) in game coordinates. The top and the 090, 135, and
225 orbits show a gap at each street mouth. The terraces are attached to the blocks behind
them, with freestanding supports on the pavement side.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Northwest return, −467,1549 | 7.6 m roof, 19 × 10 m | Short corner with a flat terrace and a street return | match, keep the corner and return open |
| Southwest sweep, −458,1589 | 7.6 m roof, 42 × 37 m | Broad bend and arched returns at Nowowiejska and the church end | match, keep the low terrace |
| Northeast sweep, −367,1546 | 7.6 m roof, 23 × 7 m | Short bend and an arched return along Wyzwolenia | fixed, finish the return east of the mapped strip |
| Southeast sweep | No low roof part | Long recessed arcade and projecting stone terrace along the west front of no. 2 | fixed, add the projecting terrace and columns against the existing block |
| Northwest backing corner | Gap between the western MDM wing and Kamienica Domańskich; the 7.6 m roof part only (no LoD2) | `refs/zbp_nw/3dtiles/zbp_nw_top.png` 2026-12-11: a near-square block about 19 x 17 m with a green-grey flat roof, four floors and an attic over the terrace, its yard line just short of Domańskich's south corner | fixed 2026-12-11: full block to `ZBP_HOUSE_YARD`, 23.2 m (five rows over the 7.6 m terrace; the old 9.3 m deep strip left a blank tower) |
| Southwest backing curve | Roof-only strip meets the mapped west wing | Four upper rows across the sweep and a dark red flat roof | fixed 2026-12-24: 15.6 m deep, 22.5 m, along Mokotowska to number 15 (`ZBP_CURVE_YARD`), white back with a stair bay, patched red roof with flues |
| Northeast backing curve and Wyzwolenia end | Roof-only strip beyond the taller adjoining house | Four upper window rows, 24.4 m, a stepped gray deck between that house and the Wyzwolenia wing | fixed 2026-12-24: 24.4 m, yard line `ZBP_EAST_YARD` |
| MDM west wing | Existing `mdm` block at −517.8,1568.4 | Street wing feeds into the southwest curve | match, southern facade schedule in `mdm` |
| Plac Zbawiciela 2, MDM east | 24.1 m LoD2, 53 OSM corners | Gray roof over the curved apartments, with a terrace below the first full residential course | match, upper volume and returns in `mdm` |
| Church and twin towers | Church site and two mapped tower parts | Copper roofs and pair of towers interrupt the southern rim | not ours, `zbawiciela` church |
| Kamienica Domańskich | LoD2 with eaves at about 18 m above grade, previously `pf_b6873` | Dark sloped roof behind the splayed street wall and a compact capped end | match, retain the city shell and refit the street elevations |
| Balcon, Mokotowska 12 | LoD2 pointed plan with a 22–25 m stepped top | Cream base and dark green glass crown recessed from the cornice | match, dress the upper glazing and keep the setbacks |
| Taller Mokotowska corner beside Plan C | LoD2, 35 m to the eaves on the tall street faces, behind the 20.5 m Plan C block | Older cream building, balcony courses, green crown, lower shop gallery | match, keep the height difference and dress the chamfer and approach |
| Nowowiejska north connecting wing | LoD2, 22 m to the eaves, between the arcade and the western `mdm` wing | Repeated narrow windows and flat roof before the western step | match, retain the roof step and refit the street wall |
| North and south Wyzwolenia wings | LoD2, about 18–19 m to the eaves | Shallow gray decks and a drop from the taller buildings around the roundabout | match, keep the height step into the near returns |
| Marszałkowska by the church | LoD2, about 23 m to the eaves | Long cream wing continues south of the curved MDM east block | match, retain the mapped return and give it five upper rows |
| Mokotowska 15 and garden outbuildings | 14.2 m OSM street wing, about 19–22 m LoD2 eaves, three 4.3 m OSM parts | Separate gray roof, rectangular shopfronts below four upper rows, low rear parts | not ours, `mokotowska_15` since 2026-12-24 |
| Rear courtyards, farther Wyzwolenia blocks and the MDM square | Separate LoD2/MDM blocks | Closed rear wings, red roofs farther down Wyzwolenia, and the MDM blocks north of the crossing | not ours, existing city or `mdm` |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Northwest corner | Nowowiejska and the western mouth of the square | 45 | refs/zbp_w/street/map_544987987583612.jpg | yes | Four close round-headed street bays, square end pier, pale balustrade |
| Northwest corner house, upper floors | The square and the Marszałkowska return | 0 | refs/domanskich/streetview/PH3YyA-wKAl8Y9nY6XxT9Q_h000.jpg | yes | Over the terrace: one window per arcade bay, cornice hoods on the two lower rows, plain surrounds above, a main cornice and an attic row, corner pilaster strips |
| Northwest corner house, yard and ends | Domańskich's courtyard and the gateway gap to Nowowiejska | 270 | refs/domanskich/streetview/R4f1kG2T771bSUE0FgbFHA_h280.jpg | no | Plain rendered walls with sparse punched windows over the gap to Domańskich |
| Southwest curve | Roundabout and church crossing | 135 | refs/zbp_sw/street/map_128563493438137.jpg | yes | About ten Tuscan bays along the sweep, a tall arch at the end, recessed shops |
| Southwest return | Nowowiejska | 135 | refs/zbp_w/street/map_205195872033614.jpg | yes | Five close arched openings rhythmically spaced along the tram street |
| Northeast curve | Roundabout | 315 | refs/zbp_ne/street/map_2739889562807925.jpg | yes | Short run of flat Tuscan bays, flowerpots, pilastered upstairs wall and pale rails |
| Northeast return | Aleja Wyzwolenia | 315 | refs/zbp_e/street/map_1212942329273166.jpg | yes | Round-headed openings continue around the corner |
| Plan C | Northeastern pavement of Plac Zbawiciela | 225 | refs/zbp_plan_c/streetview/Q3WkYJlNoBRbiz48dKc-Ig_h099.jpg | yes | Tall first-floor openings by the north end of the curved frontage and the approach beneath the arcade |
| Southeast sweep | Roundabout, Wyzwolenia and the church crossing | 225 | refs/zbp_e/street/map_1653926638399971.jpg | yes | Roughly nine open bays, heavier round arches at the ends, dark storefront frames behind |
| Nowowiejska north wing | Toward the southwest arcade | 0 | refs/zbp_r2_nowowiejska/streetview/0mkP_9LdjaWa-DUQL15FPg_h008.jpg | yes | Vertical casements and metal guards over shops, deep arched entrance at the change of block |
| Domańskich | Roundabout and Marszałkowska north | 90 | refs/zbp_r2_domanskich/streetview/QJ9UnWtbq2i9Njnn-YVvHg_h306.jpg | yes | Splayed cream front under a grey roof and close upper casements behind the trees |
| Balcon pointed front | Roundabout and Marszałkowska north | 0 | refs/zbp_r2_north/streetview/ao0CbtQaj8MwTM2NZgbe8g_h015.jpg | yes | Round-headed shopfronts in the dark base, pale piered upper rows, iron rail and dark glazing above the cornice |
| Mokotowska tall corner | Roundabout and Mokotowska north | 225 | refs/zbp_r2_north/streetview/ao0CbtQaj8MwTM2NZgbe8g_h070.jpg | yes | Layered balconies and shallow pilasters, upper green attic, street shop gallery alongside Plan C |
| Wyzwolenia wings | Both sides of Wyzwolenia | 270 | refs/zbp_e/street/map_198000965889510.jpg | yes | Arches on the corner returns give way to shorter glazed bays and repeated smaller upper windows |
| Marszałkowska by the church | Toward the west pavement and the church | 270 | refs/zbp_r2_marszalkowska/streetview/D6Rug4okzEGTGRLwWvNJ7g_h105.jpg | yes | Tall round-headed bays end at the terrace, continuing into a rectilinear wing with a low stone base |
| Mokotowska 15 (own site since 2026-12-24) | Street leaving the square southwest by the church | 90 | refs/zbp_r2_mokotowska/streetview/CAoSHENJQUJJaEFqV2VXTS1wRUhwSmdpNjBWckxwR0E._h290.jpg | yes | Lower street wing with ordered punched windows and broad rectangular glass set in horizontally coursed stone |

Use approximately 3–3.5 m on ordinary runs, with the spacing measured across the sweep
so the segment joins do not bunch the columns. The street-return arches are wider around
the corner piers. The shaft diameter is about 1.0 m. The square plinth and abacus read
through silhouette. Upper runs use the arcade rhythm and rectangular windows, one per
bay per row. The arcades carry taller divided sashes on the lower courses and shorter upper
casements above a belt course. Projecting arch rings mark the street returns. Nowowiejska
has guarded casements and a round-headed seam entrance, while the lower Mokotowska wing has
a horizontally coursed base and divided shop glass.

## Roof

The top view in `refs/zbp/3dtiles/zbp_top.png` shows thin walkable stone decks below the
apartment roofs. Model the stepped architrave, frieze and projecting cornice continuously
around each deck. The terrace rail is a pale stone coping and pierced balusters over a
low sill. Keep the upper arcade roofs flat and use the red-gray contrast on the two long
sweeps. On retained city shells keep their existing sloped roofs, eaves and setbacks.

## Colour and material

The walls use `PAL_CREAM_STONE`, the shafts and caps `PAL_WHITE_STONE`, and the courses and
plinths `PAL_SANDSTONE` and `PAL_WARM_GRANITE`. Use pale weathered stone for the balustrades
and dark bronze for the shop frames. The roof deck is gray-brown. These are existing
building material modes.

## Ground

Leave each colonnade open along the pavement, with collision on the individual supports
and on the walls behind. Put the recessed shop glazing against the rear wall at ground
level, including against the adjoining MDM east block. Plan C has its own lit door and
upstairs panes. The baked address is at approximately (−355.9, 1550.0), within the northeast
block. The storefront hint (−376.3, 1533.7) approaches its square-facing end. The old notebook
hint (−477.2, 1625.4) is at Mokotowska behind the southwest arc. The frontage belongs to
`zbawiciela_plac`.

## Night and hours

Night check: refs/zbp/night/map_157675879583913.jpg 2018-08-04
Family: screens and shop glass, neon and letters
Profile: flats_warm

| Element | Where | Colour | Hours | Kit |
| --- | --- | --- | --- | --- |
| lobby | Recessed shopfronts and Plan C entrance and first-floor windows | Warm amber with darker panes mixed in | All night | `M_PAVILION` and warm lit panes |
| flood | Ceiling and stone facing into the arcade | Warm cream | All night | `M_STONE_LIT` soffit and low-strength `M_LAMP` at the plinths |
| edges | Pendants set between columns, closer to the front than the glazing | Warm ivory | All night | `M_LAMP` |
| letters | Plan C on the square-facing fascia by the entrance | Cyan | All night | Storefront neon |

Upper `kit_panes` and `kit_casements` follow `kit_night("flats_warm")`. The crown
offices at Balcon follow `office_rows`.

By day and in rain: low sun picks out the separate column faces and the cornice lip.
Warm shop glass and bright individual pendants read through the rain above the wet street,
with the cyan sign marking the doorway. Each approach extends the warm ground-floor
course beyond the arcades, with fewer lit windows in the rooms above.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| terrace | Stepped slab and `kit_cornice_ring` | 7.6 m to deck, about 4 m deep | Four surveyed street runs | `M_STONE` | Continuous moulded entablature |
| supports | `kit_column(Order.TUSCAN)` and round-headed return spandrels | About 6 m tall, radius 0.50 m | Along square and street sides | `PAL_WHITE_STONE` | Free columns and arched ends |
| balusters | Coping, sill and pierced stone profile | 0.86 m tall | Street edge of terraces | `PAL_PALE_CONCRETE`, `M_STONE` | Open stone balustrade |
| backing | Swept masonry and `kit_casements` | Three or four upper rows | Behind the roof-only map parts | `PAL_CREAM_STONE` | Connected apartment frontages |
| corner house | Block to `ZBP_HOUSE_YARD`, `kit_tenement_window` (HOOD, NONE), `kit_cornice_ring`, attic `kit_casements`, `kit_lesenes` | 19 x 17 m, 23.2 m | Northwest arcade (`_zbp_corner_house`) | `PAL_CREAM_STONE`, `MDM_TRIM` | One window per arcade bay over the terrace |
| yard walls | Plain `kit_casements` (mullion) from the ground up, every ~3.6 m | Every floor | Yard and end walls of the corner house (`_zbp_yard_faces`) and the curved house's back (`_zbp_curve_back`) | `MDM_FRAME`, `MDM_GLASS` | No blank wall seen from the roundabout or the next streets |
| ceiling | Lit soffit with suspended pendants | 0.35–0.55 m pendants | Above pedestrian bays | `M_STONE_LIT`, `M_LAMP` | Warm interior ceiling |
| glazing | Recessed frames, shop glass and transoms | Ground floor and first-floor bar bays | Arcade back wall | `M_STONE`, `M_PAVILION` | Shops and Plan C |
| neon | Existing storefront tube lettering | One cyan sign | Northeast square-facing frontage | Storefront neon | Plan C entrance |
| street elevations | Wall skins, casements, arches, eaves and balcony bands | First 40 m of the adjoining streets | Five approaches and the street corners | `M_STONE`, `M_PANE`, `M_PAVILION` | Warm shop bases and existing roofs above the stone courses |
