# Plac Zbawiciela colonnades

## Detail level and budget

L3. Budget 6000 triangles for `zbawiciela_plac`, including the Plan C frontage.
The previous mesh measured 2106 triangles. The build measures 5716 triangles including the
backing walls, with a single shared building material and the existing storefront neon.
Verify at driving zoom, with the two reel headings, a view into the southwest sweep,
daylight, and rain at 02:00.

## Identity

Cream Tuscan shafts support a deep stone entablature with an open stone balustrade above.
Three sections curve around the square. The short frontage opposite the southwest sweep
and the street returns use round-headed bays. Recessed café glazing and pendants follow the
curves. The Plan C frontage sits by the northern end of the northeast arcade, at
Plac Zbawiciela 4 / Aleja Wyzwolenia 18.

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
| Northwest backing corner | Gap between the western MDM wing and Kamienica Domańskich | Four upper window rows and a compact flat roof behind the terrace | fixed, add the missing corner mass at the arcade |
| Southwest backing curve | Roof-only strip meets the mapped west wing | Four upper rows across the sweep and a dark red flat roof | fixed, fill the gap behind the arcade up to the existing MDM west wing |
| Northeast backing curve and Wyzwolenia end | Roof-only strip beyond the taller adjoining house | Three upper window rows and a stepped gray deck between that house and the Wyzwolenia wing | fixed, add the shallow missing block with the Plan C frontage |
| MDM west wing | Existing `mdm` block at −517.8,1568.4 | Street wing feeds into the southwest curve | not ours, existing `mdm` mass and facade |
| Plac Zbawiciela 2, MDM east | 24.1 m LoD2, 53 OSM corners | Gray roof over the curved apartments, with a terrace below the first full residential course | not ours, existing `mdm` upper volume and collision behind the new arcade |
| Church and twin towers | Church site and two mapped tower parts | Copper roofs and pair of towers interrupt the southern rim | not ours, `zbawiciela` church |
| Kamienica Domańskich and Wyzwolenia wings | Existing LoD2 and OSM volumes | Separate taller corners and courtyard wings beyond the arcade runs | not ours, existing landmark and city buildings |
| Mokotowska frontage and garden outbuildings | 14.2 m street wing and three 4.3 m parts | Smaller rear volumes outside the sweep | not ours, city buildings |
| Balcon and the northern triangular block | Existing city buildings | Glass crowns to the north of the square | not ours, city buildings |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Northwest corner | Nowowiejska and the western mouth of the square | 45 | refs/zbp_w/street/map_544987987583612.jpg | yes | Four close round-headed street bays, square end pier, pale balustrade |
| Southwest curve | Roundabout and church crossing | 135 | refs/zbp_sw/street/map_128563493438137.jpg | yes | About ten Tuscan bays along the sweep, a tall arch at the end, recessed shops |
| Southwest return | Nowowiejska | 135 | refs/zbp_w/street/map_205195872033614.jpg | yes | Five close arched openings rhythmically spaced along the tram street |
| Northeast curve | Roundabout | 315 | refs/zbp_ne/street/map_2739889562807925.jpg | yes | Short run of flat Tuscan bays, flowerpots, pilastered upstairs wall and pale rails |
| Northeast return | Aleja Wyzwolenia | 315 | refs/zbp_e/street/map_1212942329273166.jpg | yes | Round-headed openings continue around the corner |
| Plan C | Northeastern pavement of Plac Zbawiciela | 225 | refs/zbp_plan_c/streetview/Q3WkYJlNoBRbiz48dKc-Ig_h099.jpg | yes | Tall first-floor openings by the north end of the curved frontage and the approach beneath the arcade |
| Southeast sweep | Roundabout, Wyzwolenia and the church crossing | 225 | refs/zbp_e/street/map_1653926638399971.jpg | yes | Roughly nine open bays, heavier round arches at the ends, dark storefront frames behind |

Use approximately 3–3.5 m on ordinary runs, with the spacing measured across the sweep
so the segment joins do not bunch the columns. The street-return arches are wider around
the corner piers. The shaft diameter is about 1.0 m. The square plinth and abacus read
through silhouette. Upper runs use the arcade rhythm and rectangular windows, one per
bay per row. Their end pilasters separate the curved wall from the street wing.

## Roof

The top view in `refs/zbp/3dtiles/zbp_top.png` shows thin walkable stone decks below the
apartment roofs. Model the stepped architrave, frieze and projecting cornice continuously
around each deck. The terrace rail is a pale stone coping and pierced balusters over a
low sill. Keep the upper roofs flat and use the red-gray contrast seen on the two long sweeps.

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

By day and in rain: low sun picks out the separate column faces and the cornice lip.
Warm shop glass and bright individual pendants read through the rain above the wet street,
with the cyan sign marking the doorway.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| terrace | Stepped slab and `kit_cornice_ring` | 7.6 m to deck, about 4 m deep | Four surveyed street runs | `M_STONE` | Continuous moulded entablature |
| supports | `kit_column(Order.TUSCAN)` and round-headed return spandrels | About 6 m tall, radius 0.50 m | Along square and street sides | `PAL_WHITE_STONE` | Free columns and arched ends |
| balusters | Coping, sill and pierced stone profile | 0.86 m tall | Street edge of terraces | `PAL_PALE_CONCRETE`, `M_STONE` | Open stone balustrade |
| backing | Swept masonry and `kit_casements` | Three or four upper rows | Behind the roof-only map parts | `PAL_CREAM_STONE` | Connected apartment frontages |
| ceiling | Lit soffit with suspended pendants | 0.35–0.55 m pendants | Above pedestrian bays | `M_STONE_LIT`, `M_LAMP` | Warm interior ceiling |
| glazing | Recessed frames, shop glass and transoms | Ground floor and first-floor bar bays | Arcade back wall | `M_STONE`, `M_PAVILION` | Shops and Plan C |
| neon | Existing storefront tube lettering | One cyan sign | Northeast square-facing frontage | Storefront neon | Plan C entrance |
