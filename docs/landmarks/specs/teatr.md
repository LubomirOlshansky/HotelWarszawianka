# Teatr Wielki · National Opera

Plac Teatralny 1, Warsaw. Game frame starts at x −903.1, z −952.5 on the Focha side. The entrance faces north-west across Plac Teatralny. The portico and doors are visible in `refs/teatr_wielki/4.jpg`. Antonio Corazzi's theatre opened in 1833. Bohdan Pniewski's reconstruction reopened in 1965. Site `teatr`, built in `game/scripts/landmarks/teatr_wielki.gd`.

Photos 1–5 put the portico, pediment and Apollo quadriga on Plac Teatralny. The previous model placed them on Focha. The GUGiK orthophoto shows grey flat roofs and a dark dome alongside the copper.

## 1. Identity

1. Ten giant columns with dark carved capitals above a four-column entrance porch and three arched doors.
2. A figure pediment behind the bronze Apollo quadriga, with stepped shoulders and two long arcaded wings.
3. The eleven-bay Focha front, alternating single arches and giant groups of four with short colonnades.
4. The concave back block, blind-arched stage tower, dark dome and open Moliera court.

## 2. Massing

The Focha frame has origin (−903.1, −952.5), u axis (0.7956, −0.6058) and v axis (0.6058, 0.7956). +v faces Focha. Heights are metres above sampled ground. Plans and LoD2 profiles are in `refs/teatr/teatr_parts_uv.txt`, `refs/teatr/teatr_massing.txt` and `refs/teatr/lod2_heights.png`.

3D check: checked against the 3D view by the lane session 2026-12-26, orbit of 8 headings and top (refs/teatr_wielki/ortho.jpg available locally; no 3D view files supplied with this checkout).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main body and Focha | 9761, u −2..99 at Focha, with the plan widening to both wings | 24 m deck behind a stepped attic | fixed, front and concave quarter-round returns |
| Back block | 9895, u 7..90, v −6..−62 with a shallow concave SE edge | 31–35 m, white walls and grey deck | fixed, stepped deck and measured curve |
| Stage tower | 9894, u 28..68, v −32..−64 | about 49 m, flat deck with small huts | fixed, blind arch, strips and cream cornice |
| Dome and drum block | 9946–9947, ellipse centre (48.5, −81.5), 34 m across | low dark dome to 36–37 m | fixed, stepped drum and shallow dome |
| Lantern | 9945 and 9942–9944, u 34..63, v −99..−115 | copper truncated pyramid and flat-top lantern, about 36 m | fixed, separate lantern and pitched roof |
| Front hall | 4564, u 34..63, v −115..−147 | copper gable along v, ridge about 34 m | fixed, pediment toward Plac Teatralny |
| Portico and shoulder blocks | 4541–4542, u about 28..70 | v −150 giant order, v −156 porch, quadriga above attic | fixed, three porch arches on recessed wall |
| Street wings | 9955, 9760 to NE and 9975, 9976 to W | 20–24 m eaves, low copper roofs | fixed, open square arcades and pitched roofs |
| Inner links and open court | 9971, 9973, 9974, 9977, with void near u 93..114, v −79..−112 | grey lower links, white court walls and asphalt at terrain level | fixed, open through to ground |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| NW front | Plac Teatralny | 225 | refs/teatr_wielki/2.jpg, refs/teatr_wielki/1.jpg, refs/teatr_wielki/4.jpg, refs/teatr_wielki/5.jpg | yes | Four round columns between square piers, three arched entrances, ten giant columns, relief bands, attic and quadriga in front of the pediment. Four pilasters on each stepped shoulder. Each side return has an arch below three glazed bays and a relief band. Twenty-two round arcade columns per wing from the mapped plan, tall hooded windows and square top windows. |
| SE front | Focha and Plac Piłsudskiego | 45 | refs/teatr/street/map_320105239500171.jpg, refs/teatr/street/map_254380629774368.jpg, refs/metropolitan/3.jpg | yes | Eleven bays alternating six single arches with giant orders of four and five recessed short colonnades of four. Brown-red tall and square windows, iron railings, high attic and concave corners. White roof stages above grey decks. |
| SW side | Wierzbowa | 315 | refs/teatr/street/map_510716663622922.jpg, refs/teatr/street/map_196023355552030.jpg, refs/teatr/street/map_521300005907864.jpg | yes | Alternating narrow and wide displays, square brown mezzanine windows, hooded tall panes and small upper windows. Stone courses wrap the blind Focha corner. A low roof over the wing toward the square. |
| NE side | Moliera | 135 | refs/moliera/street/map_765972674086622.jpg, refs/moliera/street/map_496247364910432.jpg, refs/teatr_wielki/3.jpg | no | Ground gates and arches, square openings above, grouped upper panes and strong eaves. Five axes face Focha on the lower link and three turn the corner at the square. Stepped volumes expose the return, the street-wing roof and the set-back stage mass. |
| NE courtyard | Service court | 135 | refs/teatr_wielki/ortho.jpg | no | The aerial shows asphalt, parked cars and four enclosed sides. Six rows of small openings on white walls follow the lane observations. No street-level view of the court is supplied. |

Focha has an eleven-bay `kit_rhythm` with measured boundaries. Three openings follow the gaps between columns in each bay. On Plac Teatralny the wing windows align to the intervals between arcade columns. The middle seven bays have projecting stone strips. The hall has seven windows behind the quadriga and rows on its flanks.

The main Moliera and Wierzbowa walls each have 17 axes in both upper rows. Four triplets alternate with five single windows. The `kit_rhythm` weights are 1.6 for a single and 1 per opening in a triplet. Each group has one opening below. Lesenes divide the groups above a rusticated base. A projecting cornice and coping frame the attic. The curved Focha corners carry courses only. The five-bay links, longer street wings (15 axes on Moliera, 17 on Wierzbowa) and three-bay ends each have their own run. Photo 3 shows the east portico return. The west return mirrors it. Counts on partly hidden walls and display colours are approximate.

## 4. Roof

Grey flat roofs at Focha, the inner links, back block and stage tower. Grey-green copper on the hall gable, the four pitches of the lantern pyramid and the street wings. The Moliera wing is lighter. The dome is flat and ringed, grey-green, on a white drum that stands free in its own open well. Round it the decks step at several heights with white parapets, open courts, skylights, a field of fans, a strip of teal glass and cable trays (read from the 3D view's top, 2026-12-26). Small dormers, chimneys and roof huts break the long planes.

## 5. Colour

Warm limestone `#ebe7dc` on the streets, whiter stone `#efece4` on the upper blocks. Brown-red joinery `#6b3a2c` on all four streets, with limestone surrounds `#c8bdab` and pale hoods. Flat roof `#6a6e72`, copper `#6f8a78`, Moliera copper `#8db79c`, dome `#69746a`. Bronze `#3b4640` and carved capitals `#5d5a50`. All use the shared building material.

## 6. Ground

Walkable open colonnades on the square. Stone plinths and column bases follow sampled ground. Collision runs along the backing walls, columns, and the low stone step at the open arcades. The Moliera court stays open to the sky, with walls around the parking surface.

## 7. Night and hours

Night check: refs/teatr/street/map_521300005907864.jpg and refs/teatr/street/map_1182890895486321.jpg, read 2026-12-26. Wierzbowa is mostly dark, with a few displays and street lamps. Performance lighting follows the lane notes. The rehearsal room locations are approximate.

Family: floodlit stone

Profile: palace_warm (Plac Teatralny, with public_dark on Focha, Moliera and Wierzbowa and lobby hours for selected rooms)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | NW giant order, porch, shoulders and arcade stone | warm cream | dusk to dawn | `FLOODLIT_SITES` and `kit_flood(FLOOD_WARM)` |
| edges | Small fixtures inside the NW porch and at intervals in both arcades | pale amber | dusk to dawn | `kit_edge_line` with `M_LAMP` |
| lobby | Arch heads in the NW porch | muted warm | dusk to dawn | `kit_round_window` with `M_PAVILION` |
| lobby | Lower glass and tall foyer windows behind the giant order | soft amber | dusk through performance hours | closing `kit_lobby`, `kit_hooded_pane` with lobby use |
| lobby | Lower shoulder windows, arched side entrances, three glazed bays on each return, three groups of three above each arcade and two rehearsal groups of three each on Focha and Moliera | pale amber | evening, thinning after closing | `kit_use(Use.LOBBY)`, `kit_round_window` and `kit_hooded_pane` |
| lobby | Isolated lower displays on Wierzbowa and Moliera | amber | dusk to dawn | `kit_shop_pane` |
| flood | Pools on paving just in front of the NW entrance | dim warm gold | dusk to dawn | `kit_paving_spill` |

By day and in rain: low sun catches the limestone and carved order on the square. In rain the street catches warm light near the porch. Focha's brown-red joinery and the upper grey roofs stay subdued. The stage and back blocks and Wierzbowa's upper floors remain dark.

## 8. Detail level and budget

L3, triangle budget 10000, measured 9968. This exception to the usual 8000 allows for the 187 × 184 m complex and its four street fronts, each seen at driving distance. Use one merged mesh and the existing building shader. Turntable top and night, four-side closeups and city shots are the visual acceptance gates.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| Focha order | `kit_arch_wall`, `kit_column`, `kit_hooded_pane`, iron rail | 11 bays about 8.8 m | v ≈ 0, u 0..96.4 | M_STONE, M_PANE | alternating orders |
| Square porch | column and pier kit, `kit_round_window`, `kit_railing` for the grilles and balusters | three doors, four columns | v ≈ −156 | M_STONE, M_GLASS | open porch |
| Square upper order | `kit_column`, `kit_hooded_pane` and figure relief | ten fronts plus two returns | v ≈ −150 | M_STONE, M_PANE | Corazzi portico |
| Portico returns | `kit_round_window`, `kit_proud_lesenes`, `kit_metope_frieze` | one arch and three double-height bays per side | u 27.58 and 69.77 | M_STONE, M_PANE | side entrances and foyer |
| Hall crown | `kit_pediment`, figure relief, copper pitches and bronze sculpture | rise to about 34 m | u 34..63, v −115..−147 | M_STONE | pediment and quadriga |
| Street wings | low hips, `kit_column`, hooded casements and iron rail | twenty-two columns per run | v ≈ −129..−135 | M_STONE, M_PANE | open arcades |
| Side streets | `kit_joints`, `kit_hooded_pane`, `kit_proud_lesenes`, `kit_proud_block` | 17 upper axes over nine lower bays on each main wall | Moliera and Wierzbowa | M_STONE, M_PANE | rustication, grouped windows, cornice and coping |
| Stage volumes | ring walls, grey decks, `kit_blind_arch` and pilaster strips | 31–49 m | behind Focha | M_STONE | concave wall and stage tower |
| Court | bright ring walls, `kit_panes`, asphalt and parked cars | six rows of small panes | u 93..114, v −79..−112 | M_STONE | open service court |
