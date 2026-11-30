# Crown Tower (Wola)

Site key `crown_tower`. The local 3D Tiles obliques show the low curved wing
and pale return walls. The street photo shows the red underside of the roof
canopy and the glazed corner. The building was completed in 2004.
[Street photo](https://www.hamilton-commercial.com/office/lease/warszawa/wola/crown-tower%2C101.html)
[Developer project page](https://ghelamco.com/projects/poland/crown-tower/)

## 1. Identity

The middle building at Hrubieszowska 2. A blue-green curtain wall rises
over pale stone shoulders, with a red curved roof wrap on the roof. A lower
rounded wing faces the gap alongside Crown Square.

## 2. Massing

Centrum building 2770 spans x −3006.6 to −2966.2 and z 374.8 to 417.1.
Use origin (−2986.4, 396) with u along (38.3, −8.8) east and v perpendicular
south. The mapped plan is about 40 by 34 m in this frame. Its east edge
leans in towards the chamfered southeast corner. The map tag is 37.3 m.
GUGiK run 1002 places the platform at y 14, the curved wing at y 29.9,
the west shoulder at y 36.8, the upper setback at y 50.75 and the main
roof at y 54.5. From ground y 11.67 those give heights of 2.4, 18.2, 25.1,
39.1 and 42.8 m. The round wing curves inside the site's northwest corner.


3D check: refs/crown_tower/3dtiles/crown_tower_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Crown Tower 2770 | h 37.3 m (LoD2), 47 corners, 40 × 34 m, 1235 m² | Compact tower with chamfer, shorter curved court wing, roof cross-steps | match outer footprint |
| Court platform | LoD2 4 m band, 143 m² | Low platform remains outside the rounded lower wing | match 2.4 m model platform |
| Round wing | LoD2 20 m band, 140 m² | Curved wall below the higher shoulder and alongside a separate building | match 18.2 m model wing |
| Stone shoulder | LoD2 27 m band, 159 m² | Flat stepped deck exposed at the western end | match 25.1 m model shoulder |
| Main curtain-wall shaft | Beneath the LoD2 upper bands, no independent tag | Square shaft with a chamfer at the street edge | match 39.1 m setback level |
| Upper setback | LoD2 upper bands 45–46 m also cover the canopy | Top glass storey steps in under the canopy, sampled p50 42.3 m and p90 43.9 m | match 42.8 m model roof |
| Silver roof and taller vent | Within LoD2 upper bands, no separate shape tag | Silver wrap opens into a west-facing service recess, with an isolated round vent | fixed: replaced closed oval with a recessed curved wrap and raised vent |
| Crown Square, Crown Point and low west buildings | Other map outlines outside 2770 | The adjacent tall and low buildings occlude several oblique views | not ours: the two other Crown buildings and the west neighbour |

## 3. Facade, base to top

The east lobby belongs to three street edges. The two long fields
have `[1, 1, 1, 1]` and the chamfer `[1]`. The door occupies the
second bay on the middle field. Above, each long curtain wall repeats
`[1, 1, 1, 1, 1, 1, 1]`, with `[1, 1]` on the shorter chamfer.
Casements with a central mullion dress the first three office rows and
the upper set-back tier. Toward the south, the stone shoulder has
`[1, -0.27, 1, -0.27, 1, -0.27, 1]` on the broad face. Shorter
segments use `[1, 1]`. Its four ground-floor ribbon bays and a centre
bay use `[1, 1, 1, 1, 1]`. The curved court wall uses `[1, 1]`
per facet over the platform. Street glazing below it uses `[1]`
per facet. The west walls at the lower tiers are mostly solid.
Upper back returns use flat `[1]` or `[1, 1]` pane groups.

Light buff stone `#bcbab3`, aluminium accent `#aab2b7` and dark
`#404d54` frames surround blue-green glass. The street plinth is
`#655f57`, and the red accent under the roof is local to its exposed
rim. Shade under the cornice and canopy marks the top and bottom of
the facade. Curtain walls light by row on each face and the entrance
has separately lit glass.

## 4. Roof

Flat grey decks, parapets and a grouped service core. The silver canopy wraps a west-facing service recess. A dark red soffit
follows the curved edge. The deck reaches +42.8 m, the canopy +45.1 m
and the round vent +46.15 m. The shape is simplified from the north-up top.

## 5. Colour and material

Blue-green kit panes, pale buff stone, aluminium slab edges and grey roof
membrane. Red is confined to the canopy underside and edge. Use existing
stone and pane codes.

## 6. Ground and night

Use a single terrain datum, bury the base 0.7 m and collide the mapped ring.
Replace GUGiK run 1002 and the photo front `b2770`. Use kit pane lighting.

## 7. Detail level and budget

L3, triangle budget 4000. Use flat shaft bands above the detailed lower
rows and keep geometry for the curved wing and roof wrap.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | platform, plinth and doors | 40 by 34 m envelope | mapped ring | M_STONE / M_PANE | lobby and low northwest terrace |
| wings | curved pier and stone shoulder | roofs 18.2 and 25.1 m | northwest and west | M_STONE / M_PANE | pale stone ribbons |
| tower | two chamfered prisms | roofs 39.1 and 42.8 m | centre and east | M_STONE / M_PANE | green-blue glazing and north setback |
| crown | roof core and curved roof wrap | about 34 by 28 m, highest 46.15 m | upper roof | M_STONE | grey top with red soffit |

## 9. Left out

Tenant signs and small plant fittings. The wing's faceting, canopy support
and glazing widths approximate the references.
