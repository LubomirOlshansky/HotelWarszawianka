# Dom Partii (Centrum Bankowo-Finansowe), Nowy Świat 6/12: spec

Site key `dom_partii` in `game/scripts/landmarks.gd` (`_find_dom_partii`, `_build_dom_partii`).
Written 2026-11-12 from F's photos (2026-11-11: the front from the plaza with its roof boards, the
corner with the de Gaulle statue, Nowy Świat's Street View, a corner from the back, the courtyard
fountain by night). The photos are reference only and are not in the repository. Card: "Dom
Partii" (`CARDS`). Brands on the roof are parodies only.

## 1. Identity

The Party House (1948-1952), today Centrum Bankowo-Finansowe: a ring of white stone round one
courtyard. Before this pass the game drew the mapped LoD2 block (a flat 30 m box) in a white
window skin, plus a separate site with a small octagonal fountain; F expected the real fronts.

## 2. Massing

Frame: u east along the front (Al. Jerozolimskie's side) from the outline's north-west corner
(-161.1, 294.6), axis (0.959, -0.283); v south into the block (Nowy Świat's front is u = 0).
Heights over the plaza before the front's middle.

| Volume | Plan (u, v) | Height |
| --- | --- | --- |
| West wing (Nowy Świat) | 0..14.2 by 0..90.6 | 30 m (LoD2), cornice at 28.8 |
| East wing (the back) | 61.3..75.5 by 0..90.6 | 30 m |
| Front body | 14.2..61.3 by 2..16.4 (2 m behind the wings' ends) | 26 m, on a 6.6 m colonnade |
| Back body | 14.2..61.3 by 74.2..88.4 | 26 m, on a 6.6 m colonnade |
| Courtyard | 14.2..61.3 by 16.4..74.2 | open, paved |

The wings' ends read from the avenue as the two corner towers a storey over the front body.

3D check: refs/aleje_west/3dtiles/aleje_west_top.png and refs/aleje_rondo/3dtiles/aleje_rondo_top.png, 2026-12-13. The area top views clip the building beyond its forecourt. The roof volumes below were read from `aleje_west_h135.png`, `aleje_west_h225.png` and `aleje_rondo_h090.png`, with the LoD2 height grid for the mapped wing levels. The dedicated Dom Partii render stopped before writing its tiles.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| West wing roof | Part at (−136, 334), OSM 24.1 m, LoD2 band at 29 m | Flat slate-grey run between the two end shoulders, with a long duct on its court half | fixed: 29.38 m deck, 29.87 m end shoulders, 30 m coping and the Nowy Świat service run |
| East wing roof | Part at (−88, 320), OSM 24.1 m, LoD2 band at 29 m | Long dark deck with equipment bunching near the ends and a quiet middle | fixed: 29.38 m deck, 29.87 m end shoulders, 30 m coping and separate end groups |
| Avenue body roof | Part at (−123, 293), OSM 24.1 m, no useful LoD2 roof level | Recessed between both signed tower ends, with the densest row of plant behind the street edge | fixed: 25.53 m deck behind 26 m coping, five principal housings and three low vents |
| Rear body roof | Part at (−103, 362), OSM 24.1 m, no useful LoD2 roof level | Grey bar above the far side of the court with low plant concentrated at its joins | fixed: 25.53 m deck behind 26 m coping, two small groups at the wing junctions |
| Lift housings, ducts and vents | Included in their parent roofs | Pale tops over dark side faces, in compact clusters and a long west-side run | fixed: lift houses and plant in the visible groups, with small adjacent items combined into boxes |
| Court void | Opening in the roof ring, about 47 × 58 m in the model | Courtyard is visible between all four decks | match |
| Rear neighbour | Part at (−99, 386), OSM 17.5 m | Separate building beyond the south edge of the ring | not ours: outside the landmark roof |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Al. Jerozolimskie and the forecourt | 180 | refs/dom_partii/streetview/gupXkf8hLA3pZKiPE9jtnQ_h202.jpg | yes | The tall white corner tower a storey over the front body, ledges at every storey, five rows of paired windows, the attic row of small squares and the roof flag and lettering; the pale stone forecourt in front |
| west | Nowy Świat | 270 | refs/dom_partii/streetview/MQf99FwGkZ-VqmgxPp4rkQ_h072.jpg | yes | The long white wing: twenty bays of paired windows in five rows between the tower ends, a ledge per storey, dark shop and door bays on the ground floor, a low attic band under the cornice |
| south | The back body over the rear court | 0 | none (no public street sees it; the 3D Tiles orbit aleje_west_h135 shows the plain back body) | no | Plain punched rows of paired windows on the back body between the two wing ends |
| east | Service side toward Smolna's backs | 90 | none (hidden behind the neighbours from every street; the 3D Tiles orbit aleje_rondo_h090 shows it) | no | The east wing's long plain face, the same storey ledges and window pairs as the west wing |

- **Wings**: a ledge at every storey (6.6, then every 3.8 m), five window rows, an attic of small
  square windows under the cornice; on the towers' fronts three windows a storey and a door; on the
  long street faces three windows at each tower end and twenty bays of paired windows between, shop
  windows on the ground floor; on the courtyard faces eighteen bays of pairs, portals in dark iron
  with stone frames and a lamp each side in every third bay.
- **Bodies**: a colonnade of five bays (square piers at u 24.3, 33.3, 42.3, 51.2), glass lobbies in
  the second and fourth bay (OSM's 7.6 m parts), the middle bay open through to the courtyard; over
  it a row of tall French windows, three rows of paired windows and a frieze of small squares under
  the cornice; a pilaster in every one of the fifteen bays; a balcony slab with a railing over the
  front colonnade.

## 4. Ground and night: the courtyard

Pale granite slabs with a dark key border; the fountain round the mapped pool, a long rounded shape
whose sides swing in one wave, a granite rim 0.6 m high, a warm strip under the rim and its glow
on the slabs at night, five jets lit at night; four planters with clipped shrubs.

## 5. Roof and signs

The area orbit `aleje_west_h135.png` shows matte grey decks, pale cap edges and pale equipment
lids. A solid 0.55 m coping frames each recessed deck. Both wings have raised shoulders at their
ends. The coping, shoulders and housings all have upward faces for the reel’s winter cover.
The boards retain their 30 m datum: red ŻUBR on both faces of the Nowy Świat corner and navy ROBUR
facing the plaza on the east tower. A shallow curb supports ROBUR above the roof shoulder. Blue
WISTULA stands on a low steel rail at 26 m in front of the avenue body’s plant groups.

## 6. Colour and material

White stone #ebe8df, ledges and cornices #f4f1ea, plinth and shadows #cfcbc1. The decks use darker
versions of roof grey #8e9091 under pale concrete coping. Upper office glass #36414b lights by
row. The lobbies' glass #4a5a63 lights warm at night beside doors #2c2b2a and the railing #55595e.
Courtyard slabs #cfcbc2 frame a #8c8983 key border and #bfbab0 field. The fountain uses granite
#c9c6bf, water #3f6670, a warm strip #f6dc9a and its glow #d8cdb0.

## 7. Detail level and budget

L3, building and arcade budget 8000 triangles. The roof added 414 triangles to the 7225 baseline,
bringing it to 7639 by the original count. The later café guests and courtyard event dressing give
the complete site an existing exception to L3's 8000-triangle cap. The full site rose from 13,593
to 14,007, under the existing 14,300 cap in `check_mesh_quality.gd`. All parts share the city
building surface.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wing_w | box with ledges, cornice, parapet | 14.2 × 90.6 × 30 m | u 0..14.2 | white stone | Nowy Świat front, NW tower |
| wing_e | box with ledges, cornice, parapet | 14.2 × 90.6 × 30 m | u 61.3..75.5 | white stone | back front, NE tower |
| body_n | box on a colonnade | 47.1 × 14.4 × 19.4 m from 6.6 m | v 2..16.4 | white stone | front body, balcony, WISTULA |
| body_s | box on a colonnade | 47.1 × 14.2 × 19.4 m from 6.6 m | v 74.2..88.4 | white stone | back body |
| piers | square piers | 1.3 × 1.3 × 6.6 m | u 24.3, 33.3, 42.3, 51.2, both faces of each body | white stone | colonnade |
| lobbies | glass boxes | 7.5 × 11.2 × 6.6 m | u 25..32.5 and 43..50.5 | lit glass | glass lobbies |
| panes | quads | 0.7..2.4 m wide | every face | glass, lit by chance | windows, frieze, shops, doors |
| fountain | wavy pool, rim, strip, jets | 7.2 × 20 m, rim 0.6 m | courtyard middle (37.7, 45.2) | granite, water, lamp | the lit fountain |
| boards | box and tube letters | up to 12 × 0.5 × 3.4 m | NW tower roof, NE tower roof and front body roof | white board, neon | ŻUBR, ROBUR, WISTULA |
| roof_coping | `kit_roof_parapet` | 0.55 m wide, 0.47–0.62 m over deck | four roof edges | `PAL_PALE_CONCRETE` over white stone | visible inside face and winter ledge |
| roof_shoulders | four raised flat platforms | 12.5 × 12.5 m, 0.49 m above wing decks | both ends of each wing | `PAL_ROOF_DARK`, `PAL_ROOF_PALE` | a step under the tower plant and boards |
| roof_plant | housings, duct and vent boxes | up to 6.6 × 4.4 m and roughly 2 m tall, plus the low 46 m duct | wing ends, west run, behind WISTULA and the rear joins | pale concrete and grey steel | grouped relief visible from above |

## 9. Driving

The wings, piers, lobbies and the fountain's rim collide. The rear colonnade gives cars access to
the courtyard. The terrace steps serve the avenue arcade.

## 10. Night and hours

Night check: refs/dom_partii/night/dom_partii_night_1.jpg 2019-02-20. Warm arcade glass with a string of small lights, rows of lit offices, and white roof light boxes at the ends.

Family: office tower, neon and letters

Profile: office_rows, above the arcade and plinth

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| letters | both tower ends and the avenue bar | existing red, navy and blue | dusk to dawn | existing neon signs |
| lobby | arcade glass, soffits and pier lanterns | warm glass and amber | dusk to dawn | existing `M_PAVILION` glass and `M_LAMP` strips |

By day and in rain: Low sun reads across the pale coping and into the roof recesses. The arcade and letters sit above the wet forecourt, with no stone wash projected across the road.

## Open

- Phone look check by day and night (sizes of the boards and letters, the fountain's glow).
- Mac orthophoto check of the pier positions and the courtyard faces' window count.

## 2026-11-19: the front's ground floor (F's photos for the Instagram teaser)

F's seven photos (the front from the plaza, the terrace at dusk, the corner from the statue,
the aerial, two Nowy Świat corners) showed what the front lacked. `_dp_arcade` adds:

- **Terrace**: a stone slab 0.75 m over the plaza from v -6.5 to the colonnade, the arcade's
  floor at the same height; five 15 cm steps (u 21..53) between two round drums 1.5 m across,
  a low wall on the edge either side. It collides: cars stay on the plaza, the courtyard is
  reached through the back colonnade; the middle bay steps down into the courtyard.
- **Cafés** in the two glass bays (the mapped 7.6 m parts): mullions and a transom, planters,
  signs SZARLOTKA (the bakery-bistro) and ZAMIESZAJ with the bar's tall neon Z (parodies).
- **Loggias** in the two end bays: a back wall at v 9 with a door, two windows and lanterns;
  CUDA NA PATYKU (the craft-beer bar, a parody) in the west one; four tables in each.
- **Arcade**: a shaded soffit with a lamp in each bay (warm at night), a lantern on each pier,
  ten café tables along the terrace.
- **Towers' ground floor**: stone panels four across and two high (no door on the plaza), four
  clipped ball trees in granite planters before each.
- **Roof**: ROBUR now navy letters on a white board, like the real tenant's board.

7,225 triangles (was 5,202), still one surface with the city.
