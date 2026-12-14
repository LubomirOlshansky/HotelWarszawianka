# SOWA CLUB

## Identity

Low blue-grey mirrored pavilion at the east end of the triangular Smolna lawn. A raised
stone base and planting bed carry fourteen full glass bays and a narrow edge bay. Green roof steps lead to the
lower east link. Red-orange SOWA and blue CLUB letters sit above the west quarter at night.

## Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, checked with the oblique area views and the model top.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Main commercial part | `centrum.json` 157, centre around (−55,146), 49 × 23 m, h 27.4 m | One perimeter around three separate heights | fixed: divide the surveyed envelope at the west wall of No. 6 |
| Mirrored hall | LoD2 10 m band, 448 m² near (−65,152) | Two glazing tiers above a stone base, flat green membrane, small raised roof edge | fixed: hall about 23 × 17 m, 9–10 m above the avenue apron |
| East link | LoD2 7 m band, 373 m² near (−47,143) | Low roof near Smolna, green front strip, stone and glass at the avenue | fixed: separate stepped link, about 14 × 23 m |
| West annex | 4.3 m outbuilding, 13 × 7 m near (−78,161) | Low frontage with a narrow cream entrance upstand and shallow sign frame | fixed: keep its footprint, separate the low enclosure and upstand |
| End block | LoD2 26–28 m bands around (−37,140) | White end bay beside the low link | not ours: jerozolimskie6 |
| Eastern parts | 24.1 m parts near (−18,136), (−24,127), (−2,120) | Continuing apartment slab | not ours: generic city pending the Aleje 2 run |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| south | Aleje | 0 | refs/sowa/streetview/PPcHTFZQ2P2sOR-ji5Zonw_h349.jpg refs/sv_aleje_n/streetview/PPcHTFZQ2P2sOR-ji5Zonw_h339.jpg | yes | Fourteen full glass bays plus a narrow east bay, black mullions, dark mid-height transom, dark lower band, varied shrubs and prominent letters over the western quarter |
| west | triangular lawn | 270 | refs/sv_aleje_n/streetview/P1glWbg3NQWZX38JlloLFQ_h020.jpg refs/sowa/street/map_4052753431484116.jpg | yes | Narrow cream annex with entrance canopy and small second sign. The mirrored return has about seven divisions in the unoccluded older photo |
| north | Smolna | 180 | refs/sowa/streetview/nu_FR3uGpoQFFCOXyjH_-A_h142.jpg refs/sowa/streetview/c7hALBvFBNLaLBFXLHmfUQ_h210.jpg | no | Blank white hall back and stone course, narrow service notch, then two groups of three barred link openings and a service door |
| east | No. 6 joint | 90 | refs/sv_aleje_n/streetview/PPcHTFZQ2P2sOR-ji5Zonw_h020.jpg | no | Short end of the blue glazing above the low link. The link ends against the tall block |

The south curtain grid has fourteen equal bays and a narrow east bay. The west return has seven equal bays.
Keep the west annex as a distinct cream interruption. The six north openings read as `[1,1,1,-0.6,1,1,1]`.
The solid rear carries the same dark stone base around the corner.

## Roof

The Aleje mid top and h045 show a large muted green cap, a lower rear step, raised pale edges, a pale
dogleg duct with a short return, and clustered vents. The link has a separate pale-edged green strip by the avenue
and flatter charcoal and blue-grey surfaces toward Smolna. Preserve the annex's small pale cap and
thin CITY 25 sign frame. At night the annex tower carries the lit restaurant, menu and PEPSZI signs.
The roof is a hero view.

## Colour and material

Cream back wall and annex, blue-grey mirrored glass as the accent, and near-black aluminium as
the frame. Grey-brown retaining stone and muted green membrane ground the glass. Keep all faces
on the shared building surface.

## Ground

The avenue plinth has a broken line of dark glass above rough masonry. Plant the raised south
edge in groups of varied height across the low glazing band. Set the short west rail beside the door approach, clear of the opening. Keep the west enclosure
and its canopy. The 2026 references establish no branded furniture.

## Night and hours

Night check: refs/sowa/photos/sogo-night-street.jpg refs/sowa/photos/sogo-night-above.jpg refs/sowa/photos/sogo-night-entrance.jpg 2026-12-14 (reference review).
Family: neon and letters, screens and shop glass
Profile: glass_lantern

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| letters | south roof and west glass return | red-orange SOWA and blue CLUB | dusk to dawn | kit_letters |
| edges | hall corners, eaves and sill, scallops under the south eave, east link and its low wall | violet-pink | dusk to dawn | kit_edge_line and kit_scalloped_line |
| lobby | all exposed hall and east link glass panes | violet-magenta glass | dusk to dawn | kit_curtain_grid with M_CLUB_GLASS |
| screen | west restaurant tower with CITY 25, menu words and PEPSZI box | blue, red-orange, green and amber | dusk to dawn | kit_letters |
| letters | east link door and diagonal SOWA NIGHT CLUB sign | blue-white canopy tubes, red-orange SOWA and blue NIGHT CLUB | dusk to dawn | kit_raked_lattice_canopy and kit_letters |
| flood | pavement at the east link door | soft violet-pink | dusk to dawn | kit_paving_spill |

CITY 25 reads as a small daytime panel. All glazed bays come on at dusk, below the brightness of
the letters and neon.
By day and in rain: the blue south glass reflects the sky above the warm stone apron. At night
pink washes the east door approach and echoes at the curb.

## Detail level and budget

L3. Triangle budget 2300. The prebuild estimate reserves 1180 triangles for solids, planting,
roof hardware and edge strips, with 914 for glazing, frames, canopy and lettering. Check all
turntable views, closeups including rain, and the reel at (−60,172).

## Parts table

| Id | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| hall | prism with kit_curtain_grid | 23 × 17 m | east of lawn | stone, mirror and curtain glass | blue glazing rhythm |
| link | stepped prisms and kit_casements | 14 × 23 m | between hall and No. 6 | cream stone over dark retaining masonry and dark glass | low joint |
| annex | prism with kit_canopy | 7 × 13 m | west of hall | cream stone | lawn entrance |
| roofs | shallow caps, upstands, runs | three roof levels | hall, annex and link | green and grey stone | stepped top |
| signs | kit_letters on supports | three words and number | west end | M_LAMP and stone | SOWA CLUB and CITY 25 |
| planted base | prisms and low foliage | 23 m run | avenue edge | grey stone and greens | raised apron |
