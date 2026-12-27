# Osiedle Za Żelazną Bramą (Pańska / Prosta / Sienna / Śliska, 1965-72 + infill): spec

Site key `zelazna` in `game/scripts/landmarks/wola.gd` (`_find_zelazna`, `_build_zelazna`), skin
`S_ESTATE` in `game/shaders/building.gdshader`. Re-specced 2026-12-14 from twenty Google Street
View photos (`refs/zelazna/streetview/`) and eight Google 3D Tiles pitch -35 orbit views
(`refs/zelazna/3dtiles/zelazna_h000.png`..`zelazna_h315.png`).

## 1. Identity

Eleven residential blocks south of ul. Prosta between ul. Żelazna, Sienna, Twarda and Śliska:
five 15-storey large-panel slabs of the Za Żelazną Bramą type (four raw weathered grey-ochre
concrete along Prosta, one renovated pale light-grey behind Feniks), the stepped white 60 m
Sienna 72A tower with its open rooftop pergola crown, four 12-storey saw-toothed eastern slabs in
distinct painted schemes (sage-green loggias, cream-taupe, dusty rose, warm ochre-apricot), and
the modern 13-storey Sienna 65 apartment block. What makes the group read from 100-300 m and at
the driving zoom:

1. **Five 15-storey Prosta/Żelazna panel slabs** with alternating wide 3-pane white-framed windows
   and deeply recessed portfenetr French-balcony bays, warm beige south end walls carrying a
   central 13-storey recessed balcony stack, and weathered raw-concrete north end walls with a
   single pale vertical stair-window band.
2. **Ground-floor dark retail/arcade bands and mezzanine ribbons**, notably the dark recessed
   arcade under a continuous 1st-floor white ribbon window along ul. Żelazna (`B00`) and the
   pale-fascia shop pavilion band under `B03`'s south balcony end.
3. **Stepped white tower Sienna 72A (`B05`)** rising out of lower stepped horizontal-balcony
   podium wings, crowned by an open white concrete rectangular rooftop pergola frame.
4. **Four painted 12-storey eastern slabs (`B06..B09`)** with straight west faces of stacked
   recessed loggias (sage green on `B06`, warm taupe on `B07`, cream on `B08`, terracotta-ochre on
   `B09`), saw-toothed east risalits, and narrow end-wall stair window columns.
5. **Sienna 65 (`B10`)** in warm cream plaster with charcoal window-surround strips, projecting
   glass balconies with warm cedar-wood side screens, and a continuous 1st-floor terrace railing.

## 2. Massing

Eleven OSM outlines (`ZELAZNA_AT` in `wola.gd`, simplified at 0.6 m), each with its car collider
covering the full ground outline.

3D check: refs/zelazna/3dtiles/zelazna_h000.png..zelazna_h315.png 2026-12-14 (eight pitch -35 orbits; no separate zelazna_top.png in this pack, every roof and setback checked from the eight -35 orbits).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| B00 (-2086, 304) | 35.4 x 18.6 m, h 43.9 m, 13 corners | 15-storey slab along Żelazna, flat dark roof, south-offset lift house | match |
| B01 (-2035, 287) | 34.6 x 19.2 m, h 43.9 m, 15 corners | 15-storey slab, identical twin to B00, south-offset lift house | match |
| B02 (-1979, 271) | 34.6 x 19.3 m, h 43.9 m, 16 corners | 15-storey slab, identical twin to B01, south-offset lift house | match |
| B03 (-1927, 255) | 35.9 x 20.6 m, h 43.9 m, 13 corners | 15-storey slab facing Twarda, south-offset lift house | match |
| B04 (-2046, 349) | 35.5 x 20.9 m, h 43.9 m, 12 corners | 15-storey renovated pale slab behind Feniks, low roof plant/vents | match |
| B05 (-1996, 322) | 69.6 x 38.3 m inverted-T, h 60.4 m | Sienna 72A: 56 m central-south tower + 3.6 m open pergola crown, 25.5 m north podium, 19.5/13.5 m stepped east wing, 16.5 m west wing | fixed: split OSM inverted-T into four stepped volumes + open rooftop pergola crown while keeping full ground collider |
| B06 (-1857, 316) | 30.6 x 12.5 m saw-toothed, h 37.3 m | 12-storey slab east of Pentecostal church, straight west face, two east risalits | match |
| B07 (-1858, 260) | 30.8 x 12.5 m saw-toothed, h 37.3 m | 12-storey slab north of B06, straight west face, two east risalits | match |
| B08 (-1844, 218) | 30.9 x 12.5 m saw-toothed, h 37.3 m | 12-storey northern slab toward Rondo ONZ, straight west face, two east risalits | match |
| B09 (-1873, 382) | 46.0 x 12.5 m saw-toothed, h 37.3 m | 12-storey long slab south of Sienna, straight west face, three east risalits | match |
| B10 (-1843, 377) | 41.6 x 15.0 m stepped, h 40.6 m | Sienna 65, 13-storey modern apartment block with projecting balconies and roof plant | match |
| Prosta pavilions (-2071, 283; -1999, 261; -1937, 239) | h 7.6 m mapped separately | 2-storey white modernist shop pavilion running north of B00..B03 | not ours: separate mapped buildings dressed by the city builder |
| Neighbours (Feniks, Sienna Center, Kościół Zielonoświątkowy, Ilmet) | separate mapped sites | surrounding offices and brick church outside the 11 zones | not ours: separate landmarks and city buildings |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west (B00) | ul. Żelazna | 270 | refs/zelazna/streetview/G2J0cOHPGAqJuo3yj91sZw_h065.jpg, refs/zelazna/streetview/G2J0cOHPGAqJuo3yj91sZw_h120.jpg | yes | 15-storey weathered ochre-grey slab, recessed dark ground shop arcade, continuous 1st-floor white ribbon window, 13 floors of alternating 3-pane white windows and dark portfenetr recesses with protruding parapet boxes |
| north (B00..B03) | ul. Prosta | 180 | refs/zelazna/streetview/rlA_tj7aIQWnPA4o74-exg_h150.jpg, refs/zelazna/streetview/rlA_tj7aIQWnPA4o74-exg_h210.jpg | yes | raw grey-brown concrete north ends with central pale vertical band and 14-storey stair window column, white Sienna 72A tower and open pergola crown rising behind |
| south (B03, B00..B04) | ul. Pańska / Sienna | 0 | refs/zelazna/streetview/C-8fVkcCgEqgZo1ryTovJw_h000.jpg | yes | warm beige textured end wall with central 7 m stack of 13 recessed/projecting balconies with pale corrugated balustrades and white-fascia ground shop band |
| west courtyard (B04, B05) | courtyard between B04 and Sienna 72A | 270 | refs/zelazna/streetview/CAoSFkNJSE0wb2dLRUlDQWdJQzR3OC0yQ1E._h180.jpg, refs/zelazna/streetview/CAoSFkNJSE0wb2dLRUlDQWdJQzR3OC0yQ1E._h270.jpg, refs/zelazna/streetview/CAoSFkNJSE0wb2dLRUlDQWdJQzR3OC0yQ1E._h000.jpg, refs/zelazna/streetview/CAoSFkNJSE0wb2dLRUlDQWdJQzR3OC0yQ1E._h090.jpg | yes | B04 renovated light-grey long face with alternating white 3-pane windows and recessed portfenetry; B05 white stepped podium with grey granite base and frosted-glass balcony runs |
| west (B06, B07) | ul. Twarda / Śliska | 90 | refs/zelazna/streetview/SvDeJOLAXTU1g5azbIm6qQ_h020.jpg, refs/zelazna/streetview/C-8fVkcCgEqgZo1ryTovJw_h090.jpg | yes | B06 pale grey with 3 sage-green recessed loggia stacks and white-framed window pairs; B07 warm cream-beige with 3 taupe loggia stacks; narrow end-wall stair windows |
| east (B06, B07, B08) | ul. Śliska / Mariańska | 90 | refs/zelazna/streetview/4gD84lmyXfsbVaXsoLnQig_h250.jpg, refs/zelazna/streetview/4gD84lmyXfsbVaXsoLnQig_h310.jpg | no | saw-toothed east faces with two projecting risalit bays, white-framed window pairs and subtle grey vertical strips |
| north & west (B09) | ul. Sienna south | 180 | refs/zelazna/streetview/SvDeJOLAXTU1g5azbIm6qQ_h210.jpg | yes | 12-storey warm ochre-apricot slab with darker terracotta-ochre vertical stripe around the north end stair windows and dark brown ground entrance vestibule |
| east & west (B10) | Sienna 65 | 90 | refs/zelazna/streetview/QiXDfe8Pi0Es_m0LF_U3TQ_h270.jpg, refs/zelazna/streetview/SvDeJOLAXTU1g5azbIm6qQ_h130.jpg | yes | 13-storey cream plaster block with charcoal window-surround strips, projecting glass balconies with warm cedar-wood side screens, sandstone ground plinth and continuous 1st-floor terrace rail |

- **B00..B04 long faces**: upgraded `S_ESTATE` skin (3.2 m bays, 2.85 m floors, subtle panel joints
  and aggregate variation, white 3-pane windows with dark reveals and pale sills alternating with
  deep recessed portfenetr bays and ribbed half-width parapet boxes) plus real 3D geometry: `B00`
  west has a 7-bay dark recessed ground `kit_arcade`, a full-width 1st-floor white `kit_ribbon`,
  and real 3D protruding portfenetr parapet ledges on the hero street faces (`B00` west, `B03`
  east, `B04` east); `B01..B04` long faces get dark ground plinths, glazed entrances and flat
  `kit_canopy` slabs.
- **B00..B04 south end walls**: warm beige (or pale grey on `B04`) plaster with flanking
  `kit_joints`, a central 7.2 m stack of 13 real 3D `kit_balcony_run` (`Rail.SOLID`, depth 0.85 m)
  over recessed `kit_ribbon` balcony glazing, and a ground-floor `kit_shop_band` under a proud
  white/grey shop fascia `kit_ledge`.
- **B00..B04 north end walls**: raw concrete (or pale grey on `B04`) with flanking `kit_joints`, a
  2.2 m lighter vertical `kit_lesenes` band carrying a 14-storey `kit_stair_strip`, and a dark
  ground plinth band.
- **B05 (Sienna 72A)**: main tower east and west faces carry 15 floors of projecting
  `kit_balcony_run` (`Rail.GLASS`) over `kit_ribbon` glazing between white vertical corner piers;
  north and south faces carry `kit_casements` in `kit_rhythm` `[1.2, 1.2, -0.7, 1.2, 1.2, -0.7, 1.2, 1.2]`
  plus a central recessed double-height balcony feature on the south face; north, east and west
  stepped podium wings carry horizontal `kit_balcony_run` (`Rail.GLASS`), dressed windows and a
  grey granite ground base with `kit_shop_band`.
- **B06..B09 (eastern slabs)**: straight west faces use `kit_rhythm` `[1.6, 1, 1.2, 1.6, 1.2, 1, 1.6]`
  (31 m slabs: three recessed `kit_loggia` stacks with `Rail.SOLID` in the block's accent colour
  and four dressed `kit_casement` window columns; 46 m `B09`: four loggia stacks and six window
  columns), plus ground-floor plinths, glazed doors and `kit_canopy`; stepped east faces carry
  white-framed `kit_casements` and subtle vertical accent strips; north and south end walls carry
  a vertical `kit_stair_strip` (with `B09`'s vertical terracotta stripe and dark brown vestibule).
- **B10 (Sienna 65)**: east and west faces combine charcoal `kit_lesenes` frame bands, dark-framed
  `kit_casements`, stacked projecting `kit_balcony_run` (`Rail.GLASS`) with cedar-brown side
  screens, a sandstone ground plinth, dark `kit_shop_band` retail bays and a continuous 1st-floor
  glass terrace railing.

## 4. Roof

Counted from `refs/zelazna/3dtiles/zelazna_h000.png`..`zelazna_h315.png`:
- **B00..B03**: dark tar flat roof (`#525558`) framed by a pale concrete parapet coping ring
  (`kit_ledge_ring`), one wide south-offset rectangular lift/stair house (7.2 x 4.2 x 3.0 m) plus
  three small vent stacks (`kit_chimney`) along the centreline.
- **B04**: dark tar roof, pale parapet ring, one central-north smaller lift box (5.2 x 3.6 x 2.6 m)
  and three roof vents.
- **B05 (Sienna 72A)**: main tower dark roof crowned by an open white concrete rectangular pergola
  frame (four corner piers, perimeter top ring beam and two cross-beams, 3.6 m high) with two red
  aviation lamps; dark flat terrace roofs with white parapet copings on the three stepped wings.
- **B06..B09**: dark tar roof with pale coping ring, one central lift house (5.2 x 3.4 x 2.8 m) on
  31 m slabs (`B06..B08`) and two lift houses on 46 m `B09`, plus small vent chimneys.
- **B10 (Sienna 65)**: dark flat roof with cream parapet coping and a central charcoal mechanical
  penthouse box (11 x 6 x 2.8 m).

## 5. Colour and material

Three roles separated on every block (wall, accent, window frame); no new material or draw call.

| Part | Wall | Accent | Frame | Material code |
| --- | --- | --- | --- | --- |
| B00 long / south / north | #a69a7e / #d2c6a8 / #a59f93 | #dcd5c2 balconies, #383c40 arcade | #e5e5e1 | M_SKIN (S_ESTATE), M_STONE, M_PANE |
| B01..B03 long / south / north | #9e978a..#a0988a / #cbbba0..#cdbfa2 / #9f9a90..#a39d92 | #dad3c2..#ddd6c4 balconies, #e2e1dc B03 fascia | #e5e5e1 | M_SKIN (S_ESTATE), M_STONE, M_PANE |
| B04 renovated slab | #d4d3cd / #d8d7d1 / #d8d7d1 | #c4c0b4 portfenetr boxes, #e3e2dc balconies | #e8e8e4 | M_SKIN (S_ESTATE), M_STONE, M_PANE |
| B05 Sienna 72A | #e0e0dc white plaster | #9bb0aa frosted glass rails, #757678 granite base | #44494e | M_STONE, M_PANE, M_PAVILION, M_LAMP |
| B06 Sienna 68 | #d2d5d0 cool pale grey | #93a588 sage-green loggias | #e6e6e2 | M_STONE, M_PANE |
| B07 Śliska/Pańska | #d3cbb9 warm cream-beige | #a39282 muted taupe loggias | #e6e6e2 | M_STONE, M_PANE |
| B08 northern east slab | #c5b2ac muted dusty rose-beige | #dad2c8 pale cream loggias | #e6e6e2 | M_STONE, M_PANE |
| B09 Sienna south slab | #cfab76 warm ochre-sand | #bd8d59 terracotta stripe & loggias, #5a4232 vestibule | #e6e6e2 | M_STONE, M_PANE |
| B10 Sienna 65 | #dcd7cc warm cream | #54565a charcoal bands, #9b5634 cedar screens, #c7b89c plinth | #323539 | M_STONE, M_PANE, M_PAVILION |
| Roofs / parapets | #525558 tar roof | #b8b6af pale concrete coping | - | M_STONE |

## 6. Ground

Car collision stays solid street to roof on all eleven mapped outlines (`_collide(poly)`). Ground
floors differentiate by street context: `B00`'s dark recessed shop arcade on ul. Żelazna, `B03`'s
white-fascia shop pavilion band facing Sienna, `B05`'s grey granite ground base with shop glazing,
`B09`'s dark brown entrance vestibule, `B10`'s sandstone-brick plinth and corner retail glass, and
dark concrete plinths with glazed entrance doors and projecting flat concrete canopies on the
courtyard slabs.

## 7. Night and hours

Night check: no night photo (local pack holds daylight Street View and 3D Tiles orbits only), family default
Family: residential grid, screens and shop glass
Profile: panel_estate (eleven housing blocks with ground-floor shops; flats light up in 2-bay groups and the top two floors stay lit later)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | north end walls of B00..B04 and end walls of B06..B09 | pale warm and cool stair panes | all night | kit_stair_strip |
| lobby | ground-floor retail bands of B00, B03, B05, B10 | warm amber and pale shop glass | dusk to 01:00 | kit_shop_band(..., late_share) |
| aviation | two opposite roof corners of B05 (Sienna 72A, 60 m) | steady red | all night | kit_aviation |

By day and in rain: at golden hour the west faces along ul. Żelazna (B00), the west balcony runs
of Sienna 72A (B05) and the west loggia faces of B06..B09 catch warm low sun while the deep
portfenetr and loggia recesses hold cool shadow; at night wet tarmac on Żelazna, Prosta and Sienna
mirrors the warm apartment clusters, bright shopfront strips and vertical stairwell columns.

## 8. Detail level and budget

L2, triangle budget 18000 (exception: eleven 12-to-18-storey residential blocks in one site,
averaging ~1,400-1,600 triangles per block, all merged into the single shared building mesh with
+0 draw calls, in line with `dekalog_estate` at 18,000 for six slabs). Shots: turntable
(`lit,flat,sil,night`) and closeups (`day,dusk,night,dead`) plus per-block side-by-side sheets
against Street View and 3D Tiles.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab_bodies | 5 prisms (B00..B04) | 35 x 19 x 43.9 m | OSM outlines B00..B04 | M_SKIN (S_ESTATE), M_STONE | 1 five Prosta/Żelazna slabs |
| slab_south_balconies | kit_balcony_run SOLID + kit_ribbon | 7.2 x 0.85 m, 13 floors | centre of south end walls B00..B04 | M_STONE, M_PANE | 1 south central balcony stacks |
| slab_north_stairs | kit_lesenes + kit_stair_strip + kit_joints | 2.2 m band, 1.3 m strip, 14 floors | centre of north end walls B00..B04 | M_STONE, M_PANE | 1 weathered north ends with stair strip |
| slab_ground_retail | kit_arcade + kit_ribbon + kit_shop_band + kit_canopy + kit_ledge | 35 m arcade & ribbon on B00, shop fascia on B03, canopies on B01..B04 | ground and 1st floor of B00..B04 | M_STONE, M_PANE, M_PAVILION | 2 ground-floor arcade, mezzanine ribbon, canopies |
| slab_portfenetry | kit_ledge protruding parapet boxes | 1.15 x 0.9 x 0.35 m | hero long faces B00 west, B03 east, B04 east | M_STONE | 1 real 3D portfenetr relief |
| sienna72a_volumes | 4 stepped prisms + open pergola crown | 24.7x22x56 m tower, 25.5/19.5/13.5/16.5 m wings, 3.6 m crown | OSM outline B05 | M_STONE | 3 stepped Sienna 72A massing and pergola crown |
| sienna72a_facades | kit_balcony_run GLASS + kit_ribbon + kit_casements + kit_shop_band + kit_aviation | 15 floors tower, 4-8 floors wings | all faces of B05 + roof corners | M_STONE, M_PANE, M_PAVILION, M_LAMP | 3 horizontal balcony runs and paired windows |
| east_slabs | 4 saw-toothed prisms (B06..B09) | 31-46 x 12.5 x 37.3 m | OSM outlines B06..B09 | M_STONE | 4 four painted eastern slabs |
| east_loggias_windows | kit_loggia SOLID + kit_casements + kit_stair_strip + kit_canopy + kit_lesenes | 3-4 loggia stacks + 4-6 window cols, 11 floors | west, east and end walls of B06..B09 | M_STONE, M_PANE | 4 sage/taupe/cream/terracotta loggias and stair strips |
| sienna65_block | 1 prism + kit_lesenes + kit_casements + kit_balcony_run GLASS + kit_shop_band | 41.6 x 15 x 40.6 m, 12 upper floors | OSM outline B10 | M_STONE, M_PANE, M_PAVILION | 5 cream/charcoal block with wood-accent glass balconies |
| roof_furniture | kit_ledge_ring + lift boxes + kit_chimney | parapets 0.55 m, lift houses 2.6-3.0 m, vents | roofs of all 11 blocks | M_STONE | 1-5 roof parapets, lift bulkheads and vents |
