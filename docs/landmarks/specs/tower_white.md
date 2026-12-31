# The two sister towers (Eastern Wall, north of Chmielna 35): spec

Site key `tower_white` in `game/scripts/landmarks/centre.gd` (`_find_behind`, `_build_tower_white`,
`_build_wall_tower` with `metal` and no crown). Written 2026-12-01 (PR #1264) from F's aerial
photo from Plac Defilad, the street photos and the 3D Tiles view of that day, over the mapped 75 m
outlines at (-897.7, 59.4) and (-985.0, -128.0) (`TOWER_WHITE_AT`). Unnamed: no card, not on the
picking grid. North podium refit dated 2026-12-31. Chmielna 35 (`tower75`, tower75.md) is the third of the one design; only it has the
masts. Since 2026-12-24 these two carry a lit roof name each.

## 1. Identity

Two 1960s point blocks of the Eastern Wall, north of Domy Towarowe Centrum, in white floor bands
over dark window rows. What makes them read:

1. **White spandrel bands** every storey over **dark window rows**, a white pier every 1.5 m.
2. **Dark podiums** beneath the overhanging shafts. At Świętokrzyska, WACZEK turns the corner behind a raised grey terrace with a glazed screen.
3. **A flat roof with a plant room** and a lit name on a frame, facing west and north (street photos of 28 November 2026): HAJSENSE in teal by the stores, WACZEK in white at the Świętokrzyska corner.

## 2. Massing

| Volume | Plan | Heights above ground |
| --- | --- | --- |
| South shop floor | the mapped outline drawn in 0.6 m | -0.4 to 7 m |
| North restaurant and terrace | inside the 7 m shop part near (-986, -129), the glazed line inset 2.2 m and rounded at the north-west corner | pavement to 7 m |
| Overhang soffit | the shaft's plan | 6.5 to 7 m |
| Shaft | convex hull of the outline and every 75 m part within 14 m, grown 0.8 m, simplified at 0.6 m | 7 to 74 m |
| Parapet and roof | the shaft | 74 to 75 m |
| Plant room | 6.4 m square at the roof's centre | 75 to 78 m |

The zone is that hull grown 7 m.

3D check: refs/tower_white/3dtiles/tower_white_top.png 2026-12-01 (the top and orbit views and F's aerial from Plac Defilad were read on the Mac on 2026-12-01 per the build commits; this table is from tools/massing_parts.py and the code of PR #1264. game/map/lod2.bin was not present when it was written, so LoD2 roof levels and storeys are not measured here).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| south sister shaft | part at -898, 59: h 75.0 m (OSM tag only), 15 corners, 29 x 16 m, 437 m2 | a point block in white bands over dark window rows | match: one prism from 7 to 75 m, 22 floors from the code (not counted on the view) |
| south sister side pieces | three more 75 m tags: 11 x 1 m (-894, 54), 28 x 1 m (-896, 72), 9 x 1 m (-909, 60), 8-31 m2 | the block's outer edges, not separate volumes | fixed: taken into the shaft's hull, not drawn as boxes |
| north sister shaft | part at -979, -131: h 75.0 m (OSM tag only), 23 corners, 24 x 18 m, 401 m2 | the same design, white bands over dark rows | match: one prism from 7 to 75 m |
| north sister side piece | part at -970, -134: h 75.0 m (OSM tag only), 16 corners, 17 x 5 m, 81 m2 | no separate volume; it drew as a blank box beside the model | fixed: inside the hull, which is grown 0.8 m so the LoD2 skin stays inside |
| north sister shop floor | part at -986, -129: h 7.0 m (OSM tag only), 5 corners, 18 x 13 m, 237 m2, and about a dozen 1 x 1 m parts at 7.0 and 8.9 m (the piers) | a two-storey dark glass floor with grey piers | fixed: 7 m envelope, rounded restaurant inset to fit the terrace |
| south sister shop floor | not mapped as a 7 m part in this box | the same glazed floor | fixed: drawn from the outline inset 0.6 m, 7 m high; not measured on the view |
| roof plant | not mapped | a plant room only (no masts, no frame) | fixed: 6.4 m square, 3 m tall; masts left to tower75, roof names since 2026-12-24 |
| Junior's parts beside the south sister | parts at -932, 58 (h 22.0 m, 6 x 6 m), -931, 79 (h 20.5 m, 86 x 23 m), -931, 71 (h 17.5 m, 97 x 30 m), -901, 37 (h 14.0 m, 58 corners, 24 x 21 m) | the department store and a low part by the tower | not ours: Domy Towarowe Centrum's Junior (site `dtc`) and a neighbour's low part; the 14 m part is not confirmed outside the zone on the view |
| parts beside the north sister | parts at -958, -126 (h 27.4 m, 25 x 8 m) and -957, -140 (h 24.1 m, 15 x 3 m) | lower buildings east of the tower | not ours: a neighbour's buildings, no model of this site covers them |

## 3. Facade, base to top

- **South shop floor (-0.4 to 7 m)**: dark glass #3e4e5e in a fine grid (M_SKIN S_DARK), grey stone piers #8e9396.
- **North restaurant (street to 7 m)**: two rows of warm and dark panes in slim charcoal frames.
  The charcoal fascia begins at 4.95 m and bends round the four chamfered facets. White WACZEK
  lettering faces the two streets, with the chain's brown and gold on the metal trim.
- **North terrace**: a grey panel wall about 1.2 m above the pavement, with a 0.93 m glazed screen,
  orange-brown posts and small post lamps. Steps approach the deck from the restaurant door end.
- **Shaft (7 to 74 m)**: plain dark window rows #6c7680, a white band #e4e4df a storey (2.95 m, 1.05 m tall, 0.14 m proud), white piers every 1.5 m, 0.28 m wide, so each window is a single pane between bands and piers.
- **Parapet (74 to 75 m)**: the white, a shade lighter.

- **Floor ledges (2026-12-24)**: a level metal band #b9bdbf, 1.36 m tall, round every storey, so the faces read in floors from the crossing.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | the Świętokrzyska crossing | 270 | refs/s1_cmn/street/map_1274121018091213.jpg, refs/s1_tw/street/map_303507628061957.jpg | yes | Glazed two-storey restaurant and west fascia lettering below pale floor bands |
| south | Marszałkowska, from the south | 0 | refs/first_route/day/024.jpg | yes | Shaft and flat roof edge |
| north | Świętokrzyska | 180 | refs/s1_tw/street/map_507703303596705.jpg, refs/s1_tw/street/map_2593561264283494.jpg | yes | Rounded fascia, raised panel terrace, glass screen and double door at the end |
| east | Zgoda | 90 | none (no street evidence behind the neighbouring roofs) | no | Plain side of the restaurant and unchanged tower rows |

## 4. Roof

Since 2026-12-24: a low parapet and `_roof_plant` units on the deck instead of one box.

Flat, #8b9296, a plant room #b9bdbe in the middle. No masts; a roof name on a 5.4 m frame along the west and north edges (`TOWER_WHITE_WORDS`).

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| South shop glass | #3e4e5e | M_SKIN + S_DARK / 16 |
| North glazing, charcoal frame | #494b49, #26282a | M_PANE, M_PAVILION, M_STONE |
| Waczek trim and letters | #3a2a1a, #ffc71a, #fff8eb | M_STONE, M_LAMP |
| Terrace walls, glass and posts | #646971, #7c9292, #98613f | M_STONE, M_GLASS |
| Piers (shop floor) | #8e9396 | M_STONE |
| Window rows | #6c7680 | M_STONE |
| Bands, piers, parapet | #e4e4df | M_STONE |
| Roofs, plant room | #8b9296, #b9bdbe | M_STONE |

No new material and no new draw calls: the city's building surface.

## 6. Ground

The restaurant sill is the higher of the two terrain samples taken 0.5 m outside each opening.
Skirting continues 0.3 m below the low end. The north door has two 0.9 m leaves, a 2.4 m height,
metal pulls and a canopy. Car walls follow the rounded shop wall, the terrace deck and steps, and the
street-facing screen. The south podium and adjacent `infill` keep their own car walls.

## 7. Night and hours

Night check: no night photo (none was read for this audit; F's aerial is a daylight view), family default

Family: office tower

Profile: office_rows (towers), retail (north podium)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | west and north roof edges | teal HAJSENSE, white WACZEK | all night | `_roof_frame` |
| letters | north restaurant fascia | warm white | dusk to dawn | `kit_letters`, M_LAMP |
| lobby | dining rooms in alternating bays on both floors | warm | retail profile | `kit_night`, `kit_curtain_grid` |
| edges | north terrace post lamps | gold | dusk to dawn | M_LAMP |

By day and in rain: the white bands catch the low sun and stand out against the dark window rows;
the wet street shows the dark shop floor.

## 8. Detail level and budget

L2, triangle budget 5000 for the shared key, an exception for the two towers and the glass infill.
The flat-ground mesh check measures 3,572 triangles against its 3,800-triangle threshold.
The real-terrain probe measures 2,510 for the north tower with infill and 1,058 for the south.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| south shop | prism of the outline in 0.6 m | 7.4 m tall | y -0.4..7 | M_SKIN S_DARK #3e4e5e | south shop floor |
| piers | square posts 0.38 m | every 4.6 m of the south shop outline | y -0.4..7 | M_STONE #8e9396 | south shop floor |
| north shop | rounded plan and `kit_curtain_grid` | 2.2 m inset, two glazed storeys | street to 4.95 m | M_STONE, M_PANE, M_PAVILION | warm dining room and charcoal joinery |
| north fascia | ring slab and `kit_letters` | 0.23 m proud | 4.95–6.96 m | M_STONE, M_LAMP | WACZEK faces west and north |
| north door | `kit_door`, `kit_canopy` | 1.8 m wide, 2.4 m tall, 0.2 m back | north wall at pavement | M_STONE | distinct lighter leaves and metal pulls |
| north terrace | panel wall, `kit_joints`, glass and posts | 2.03 m deep, 0.93 m glazing above panels | north of the restaurant glass | M_STONE, M_GLASS, M_LAMP | raised deck, landing steps and post lamps |
| soffit | prism of the shaft | 0.5 m | y 6.5..7 | M_STONE | 2 shop floor |
| rows | prism of the shaft | 67 m tall | y 7..74 | M_STONE #6c7680 | 1 bands |
| bands | prisms of the shaft grown 0.14 m | 1.05 m, one a storey | y 7 up | M_STONE #e4e4df | 1 bands |
| piers_up | posts 0.28 m | every 1.5 m of each face | y 7..74 | M_STONE #dcdcd7 | 1 bands |
| parapet | prism of the shaft | 1 m | y 74..75 | M_STONE #eaeae5 | 1 bands |
| plant | box | 6.4 x 6.4 x 3 m | roof centre | M_STONE #b9bdbe | 3 roof |
