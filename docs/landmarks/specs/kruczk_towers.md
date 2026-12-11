# Most Poniatowskiego's gate over Kruczkowskiego (site `kruczk_towers`)

Written 2026-12-10 for F's Powiśle reel (and build-20 map row M3), rebuilt 2026-12-11 from 3D Tiles
orbits (`refs/krt_all/3dtiles`), F's photos (`refs/krt/f`) and Street View (`refs/krt/sv`): four
symmetrical tripartite neo-Renaissance viaduct houses, one at each corner of the Kruczkowskiego
arch, rising from Al. 3 Maja / Kruczkowskiego to one storey above the viaduct deck. Built in
`game/scripts/landmarks/river.gd` (`_build_kruczk_towers`, `_krt_house`, `_krt_lower_faces`,
`_krt_upper_faces`, `_krt_loggia`, `_krt_portal`, `_krt_crown`, `_krt_gable`, `_krt_ball`,
`_krt_lamp`, `_krt_terrace`, `_krt_bollards`) using `kit_tenement_window` (`Head.ARCH_HOOD`,
`Bars.DIAMOND`), `kit_column` (`Order.CORINTHIAN`), `kit_pilaster`, `kit_gateway`, `kit_ledge`,
`kit_panes`, `kit_shade` and `kit_night("public_dark")`. The concrete arch over the street is
`map_builder.gd`'s viaduct arcade (`_build_powisle`).

## 1. Identity

Part of the Poniatowski viaduct (1904-1914, Stefan Szyller's neo-Renaissance design), where the
deck crosses Leona Kruczkowskiego / Al. 3 Maja on its concrete arch, 60 m east of Klubokawiarnia's
saucer. Four matching white stone gatehouses at the four corners of the arch: rusticated grey
granite plinth, tripartite rendered lower pier with a wide semicircular arched street portal
(mullioned), two large verdigris bronze commemorative plaques on the flank piers, four tightly
grouped narrow diamond-leaded arched windows plus two flank arched windows, ten paired small square
mezzanine windows under a projecting deck cornice, and a stepped-back one-storey upper pavilion.
Above the deck, each house's outer face carries three large diamond-leaded arched windows between
two Corinthian/Ionic colonnettes and flanking pilasters plus two flank arched windows; each deck
face opens in a 0.70 m recessed three-arch loggia on two free Corinthian columns; the crown carries
a ball-post parapet with four scrolled crenellation merlons per long side, solid curved ogee gables
with central ball finials on both ends, and wrought-iron gooseneck lamp brackets. The south-west
house fronts a café terrace (two white umbrellas, wooden fence, bushes) and black pale-topped
bollards along Kruczkowskiego; the south-east house has a sloped pale canvas awning over its street
arch and no terrace.

## 2. Massing

3D check: refs/krt_all/3dtiles/krt_all_top.png 2026-12-11 (plus 8 orbits at pitch -35, `krt_all_h000`
to `krt_all_h315`, Cesium ion / Google Photorealistic 3D Tiles, reference only) and F's photos
`refs/krt/f/49f96efe-7891-4ae0-97d0-1cfa134b7025.jpg`, `refs/krt/f/a013c289-f502-4d46-97d2-efe61df1bad9.jpg`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 453, 8 (north-west) | h 10.9 m (OSM tag only), 4 corners, 14 x 3 m, 40 m2 | symmetrical rectangular gatehouse 13.7 m long: lower pier (~5.2 m deep under deck, plinth to deck cornice) stepped back ~0.42 m to a 3.9 m deep one-storey deck pavilion (4.9 m over deck) with recessed 3-arch deck loggia, ball-and-merlon parapet and curved ogee end gables | fixed: single rectangular tripartite lower pier (5.2 m deep) + stepped-back upper pavilion (3.9 m deep, 4.9 m over deck) with recessed deck loggia and curved end gables |
| part at 462, 34 (south-west) | h 10.9 m (LoD2), 4 corners, 14 x 3 m, 41 m2 | identical rectangular massing to north-west (no L-shaped tower protrusion): lower pier from street to deck cornice with café terrace at foot, stepped-back 3.9 m deep one-storey pavilion with 3-arch colonnette outer face and 3-arch deck loggia | fixed: removed bogus L-shaped split; rebuilt as matching rectangular tripartite gatehouse with SW café terrace and bollards |
| part at 489, -4 (north-east) | h 10.9 m (OSM tag only), 4 corners, 13 x 3 m, 33 m2 | identical rectangular gatehouse to north-west, arched deck doorway on its west arch-facing end | fixed: matching tripartite lower pier + stepped-back upper pavilion with west deck doorway |
| part at 498, 22 (south-east) | h 10.9 m (LoD2), 5 corners, 13 x 3 m, 38 m2 | identical rectangular gatehouse to south-west, sloped canvas awning over south street arch, no terrace, arched deck doorway on its west end | fixed: removed L-shaped split; rebuilt as matching rectangular tripartite gatehouse with canvas awning, west deck doorway and no terrace |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south (Al. 3 Maja) | south-west and south-east outer faces | 0 | refs/krt/f/49f96efe-7891-4ae0-97d0-1cfa134b7025.jpg refs/krt/sv/krt_sw_sv1_8YUMPgg0xl_t8Pm0bp2G7g_h046.jpg refs/krt/sv/krt_se_sv1_8vy1C50VE_cFAJcue9fw8Q_h342.jpg | yes | rusticated granite plinth; tripartite lower pier (flanks proud 14 cm) with wide semicircular 5-pane mullioned arch (SW warm café + 2-umbrella terrace, SE sloped pale awning), 2 large verdigris bronze plaques on flanks, 4 tight central + 2 flank narrow diamond-leaded arched windows, 2+6+2 paired small square mezzanine windows under projecting deck cornice; stepped-back upper pavilion with 3 large diamond-leaded arched windows between 2 Corinthian colonnettes and 2 pilasters + 2 flank arched windows, cornice, 4 ball posts + 4 scrolled merlons |
| north (club side) | north-west and north-east outer faces | 180 | refs/krt/sv/krt_nw_sv1_27oHaoF4XjYqqki8soyzUw_h148.jpg refs/krt/sv/krt_ne_sv0_3RCaqIKdmNYGl__YHd30VA_h232.jpg | yes | matching tripartite street-to-deck pier and stepped-back upper pavilion: granite plinth, wide semicircular mullioned arch (pizzeria / bar), 2 bronze plaques, 4+2 diamond-leaded arched windows, 2+6+2 paired mezzanine squares, deck cornice, upper 3-arch colonnette arcade + 2 flank arched windows, ball-and-merlon parapet |
| deck walk | all four houses' road-facing deck faces | 45 | refs/krt/f/a013c289-f502-4d46-97d2-efe61df1bad9.jpg refs/krt/sv/krt_sw_sv2_lHKN4mWG8rGaQ4ew55pGSQ_h192.jpg refs/krt/sv/krt_se_sv2_lHKN4mWG8rGaQ4ew55pGSQ_h111.jpg | yes | one-storey pavilion with 0.70 m recessed open 3-arch loggia on 2 free Corinthian columns (showing 2 diamond-leaded arched windows and 1 doorway inside), 1 narrow diamond-leaded arched window on each flank, cornice, 4 ball posts + 4 scrolled merlons, curved ogee gables and iron lamps on both ends |
| street ends (arch & side roads) | east and west short ends of all four houses | 90 | refs/krt/sv/krt_nw_sv0_lHKN4mWG8rGaQ4ew55pGSQ_h279.jpg refs/krt/sv/krt_ne_sv1_lHKN4mWG8rGaQ4ew55pGSQ_h056.jpg refs/krt/sv/krt_se_sv0_ohuCaWKw9qZAG_nBmAAbbQ_h068.jpg | yes | lower body: granite plinth, semicircular arched street doorway, 1 narrow diamond-leaded arched window, 2 pairs (4) of small square mezzanine windows; upper pavilion: 1 narrow arched diamond window (or arched deck doorway on NE/SE west arch-facing ends), cornice, curved ogee scrolled gable with central stone ball finial and wrought-iron gooseneck lamp |

- Plinth: rusticated grey granite `#7c7a76` to 1.66 m over the street (with stepped cap moulding).
- Lower storeys (street to deck): tripartite plan (flank piers 3.10 m wide, proud 14 cm; central bay
  7.50 m wide); central wide semicircular mullioned portal (`hw = 2.0 m`, 4 dark vertical mullions,
  spring transom), two flanking verdigris bronze plaques (`1.38 x ~2.4 m`), 4 tight central + 2
  flank narrow arched diamond-leaded windows (`kit_tenement_window`, `Head.ARCH_HOOD`,
  `Bars.DIAMOND`), horizontal string course, 2 + (2+2+2) + 2 paired small square dark mezzanine
  windows (`kit_panes`), and a two-step projecting deck cornice.
- Upper pavilion (stepped back ~0.42 m on the outer face, flush with the sidewalk on the deck
  face, `4.9 m` to cornice): outer face has 3 large arched diamond-leaded windows between 2 engaged
  `kit_column` (`Order.CORINTHIAN`) colonnettes and 2 `kit_pilaster` frames plus 2 flank arched
  windows; deck face has a real 0.70 m recessed 3-arch loggia on 2 free Corinthian columns with
  interior diamond windows and dark doorway plus 2 flank arched windows; short ends have 1 arched
  window (or arched deck doorway on NE/SE west ends).
- Crown: projecting two-step roof cornice, low parapet with 4 large corner balls + 4 intermediate
  balls framing the central 3 bays + 4 stepped scrolled merlons per long side, solid curved ogee
  gables with central balls on both ends, and 2 dark wrought-iron gooseneck lamp brackets per house.

## 4. Roof

Flat weathered roofs (`#8a867c`, verified on `refs/krt_all/3dtiles/krt_all_top.png`) set inside the
ball-and-merlon parapets and curved ogee end gables; no rooftop plant.

## 5. Colour and material

Three colours kept clearly apart: warm near-white stone render `#ede9df` (with `#d8d1c2` cornices,
surrounds, columns and merlons), dark accents (grey granite plinth `#7c7a76`, verdigris bronze
plaques `#666f63`, dark loggia shadow `#232226`, wrought iron `#2a2c2f`), and contrasting window
treatment (dark glass `#252a2f` behind lighter warm-bronze diamond lattice bars `#b5a78e`). Café
arch glass `#d8b45f` (`M_PAVILION`) and gable lamp globes `#ffe090` (`M_LAMP`). All geometry stays
in the single shared building surface (`M_STONE`, `M_PAVILION`, `M_LAMP`): zero new draw calls.

## 6. Ground

The street under the arch and Al. 3 Maja's kerbs are the map's. Each house carries solid car
collision (`_collide_span`) covering the full lower pier from street to deck (`g - 1.0` to
`d + 0.2`, hitting `check_colliders.gd` probes `KRT_DOOR` and `KRT_STONE`) and the stepped-back
upper pavilion from deck to roof (`up_base - 0.2` to `top + 1.0`), leaving the viaduct carriageway
clear. The SW café terrace (paved pad, 2 white umbrellas with tables/chairs, wooden fence, bushes)
and black pale-topped bollards stand on the SW lawn and kerb.

## 7. Night and hours

Night check: refs/powisle_club/f_photos/night_aerial.png 2026-12-10 (F's night photo: the viaduct
gatehouses stand dark behind the trees while the café arch and street lamps glow warmly)
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| lobby | south-west café semicircular arch (and dimmer south-east arch) | warm #d8b45f | dusk to late | `_krt_portal` café glazing (`M_PAVILION`) |
| crown | 8 wrought-iron gooseneck lamp brackets on the end gables | warm #ffe090 | dusk to dawn | `_krt_lamp` lamp globes (`M_LAMP`) |

By day and in rain: the low south-west sun illuminates the south houses' white tripartite faces,
colonnettes and bronze plaques while casting crisp shadows into the north pavilions' open 3-arch
deck loggias; in rain, the wet Kruczkowskiego asphalt reflects the warm SW café arch and gable lamps.

## 8. Detail level and budget

L2, budget 6600 triangles (exception: four whole street-to-roof neo-Renaissance gatehouses with
recessed 3-arch loggias, diamond-leaded arched windows, ball parapets, ogee gables, iron lamps,
café terrace and bollards in one hero reel site; `check_mesh_quality.gd` budget 6600; built 6155).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| lower_pier | tripartite 8-pt prism + plinth + string course + deck cornice | 13.7 x 5.2 m, street to deck + 0.15 m | all 4 `KRT_PARTS` footprints | M_STONE #ede9df / #7c7a76 | granite plinth, 14 cm flank risalits, deck cornice |
| upper_pavilion | 12-pt recessed-loggia prism + main cornice | 13.5 x 3.9 m, deck + 0.15 to deck + 4.9 m | stepped back 0.42 m on outer face of each pier | M_STONE #ede9df / #d8d1c2 | stepped-back pavilion, recessed deck loggia |
| arched_windows | `kit_tenement_window` `Head.ARCH_HOOD` `Bars.DIAMOND` | hw 0.24-0.55 m | 4+2 lower outer, 3+2 upper outer, 2 deck flanks, 2 loggia interior, ends | M_STONE / M_PANE (`public_dark`) | dark glass with light diamond leaded lattice |
| loggia | `_krt_loggia` 3 cut arch spandrels + 2 `kit_column` `CORINTHIAN` | 6.3 m wide, 0.70 m deep | deck-facing central bay of all 4 pavilions | M_STONE #ede9df / #232226 | open 3-arch loggia on 2 columns |
| outer_order | 2 `kit_column` `CORINTHIAN` + 2 `kit_pilaster` + 3 keystones | r 0.15 m, w 0.34 m | upper outer central 3-window arcade | M_STONE #d8d1c2 | classical colonnettes and pilasters |
| street_portal | `_krt_portal` semicircular arch + 4 mullions + plaques + awning | hw 2.0 m arch, 1.38 m plaques | lower outer central bay & flank piers | M_STONE / M_PAVILION #d8b45f / #666f63 | SW café arch, SE awning, 2 bronze plaques |
| mezzanine_squares | `kit_panes` paired dark openings | 0.42 x 0.48 m | 2+6+2 outer and 2+2 ends under deck cornice | M_PANE (`public_dark`, unlit) | paired mezzanine frieze windows |
| crown | `_krt_crown`, `_krt_gable`, `_krt_ball`, `_krt_lamp` | 8 ball posts, 8 merlons, 2 ogee gables, 2 lamps | roof parapet of all 4 pavilions | M_STONE #ede9df / #2a2c2f, M_LAMP #ffe090 | ball-and-merlon parapet, ogee gables, iron lamps |
| cafe_terrace | `_krt_terrace` pad, 2 umbrellas, wooden fence, bushes | 6.0 x 4.3 m | in front of SW south street arch | M_STONE | SW café garden |
| bollards | `_krt_bollards` 5-sided black posts with pale balls | every 1.7 m | kerb walk beside SW house along Kruczkowskiego | M_STONE #1d1d20 / #e9e2c8 | street bollards |
