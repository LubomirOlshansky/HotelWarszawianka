# Warsaw Trade Tower (Chłodna 51): spec

Site key `wtt` (a TOWERS entry with the slab, crown, mast and foot in
`game/scripts/landmarks/skyline.gd`). Written 2026-11-15 in a cloud thread, after F
asked whether the tower was detailed with the right textures, from seven photos (reference only,
never shipped): three Wikimedia Commons photos and the GUGiK ortho in `refs/wtt/` (1 from the
west, 2 the overview from the south-east, 3 from the north beside the Spire) and F's three in
`refs/_f/warsaw-needed-photos/top-50/T05/`. Massing from the 22 OpenStreetMap parts inside the
"Warsaw Trade Tower" outline in `centrum.json`, unchanged.

## 1. Identity

1. A 208 m tower (1999): a drum of dark grey glass, straight on its west side and rounded to the
   east, in strong floor bands of dark glass and light spandrels (photos 1, 2, T05).
2. A pink-beige stone slab stands against its east side, stepped at about 94, 115 and 150 m.
   Projecting piers frame tall dark windows in two-storey groups (1, 2 and the Wola aerials).
3. The crown: a plain silver drum from 162 to 184 m with dark horizontal slits round its curved
   side, a flat screen on the west with the insurer's name, and a tall fin at its north edge (1,
   2). Seen from above, its open rim surrounds a recessed service deck with ribs and plant.
4. The mast: grey, standing just in front of the west screen from about 137 m to 208 m on
   horizontal arms, red and white at the top (1, 2, 3).
5. At its foot a beige stone block, the round grey glass lobby and the glass atrium (2, ortho).

## 2. Massing (the mapped parts)

22 parts, unchanged: the glass drum (0 to 162 m, 58 corners) and its ring to 171 m; the stone
slab strips (to 94, 115 and 150 m) and the 34 m stone block; the crown (162 to 184 m, 61 corners)
and the fin (148 to 184 m); six thin arms (1 m each, 145 to 182 m) along the west face; the mast
(1.4 m, 137 to 208 m); the 17 m lobby and the 30 m atrium.

3D check: refs/wola_wtt/3dtiles/wola_wtt_top.png 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Glass drum and ring | -2820, -159: 51 x 27 m to 162 m; ring to 171 m | a D-shaped drum, straight to the west | match |
| Crown and fin | 41 x 22 m to 184 m; 3 x 1 m to 184 m | an open ring on ribs round roof plant | fixed: rim around a deck 3.6 m below it, with ribs, plant and vents |
| Stone slab | strips to 94, 115 and 150 m | pinkish stone on the south-east side in steps | fixed: stepped volumes with piers and grouped two-storey panes |
| Arms and mast | six arms, 1 x 1 m to 208 m | the mast at the west edge | match |
| Stone block | 27 x 20 m to 34 m, side strips to 26 m | plain stone under a glass roof in a steel grid | fixed: plain walls, one row of windows, the glass roof |
| Atrium | 20 x 21 m, 17 to 30 m | a quarter of a glass cone in the corner of the tower and the block | fixed: leans in, dark glass |
| Lobby | 40 x 41 m to 17 m | a quarter ring of grey stone with a tan deck and a dark fin | fixed: stone bands, window rows, deck, fin |
| Canopy | 8 x 2 m to 7.6 m | hidden under the tower | match |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Towarowa | 270 | refs/wtt/1.jpg | yes | Seven two-storey window bays between eight stone piers alongside the flat banded glass, with the mast before the crown screen. |
| South | Grzybowska | 0 | refs/wtt/2.jpg | yes | Five bays between six piers on the main face, three bays across the 115 m step and a narrow upper return. The lobby has three rows of windows and the dark glass cone. |
| North | Chłodna | 180 | refs/wtt/3.jpg | no | The outline and crown read in the street photo. The 3D view shows one narrow stone window bay between two piers beside the glass drum. |
| East | car park | 90 | none (no street photo of this side in the packs) | no | The 3D view shows six tall bays between seven piers, three more bays at the 115 m step and a single bay in the narrow 94 m return. |

- **Glass drum** (mapped #2e404e): the kit's ribbon skin (S_RIBBON, light bands at every 3.2 m
  floor) in dark grey glass #36434e.
- **Stone** (mapped #f4d9c6) has pink-beige #cdb3a0 piers 0.46 m proud, dark glazing up to 5.5 m
  tall on a 7 m pitch and a stone band between groups. The three lowest groups have thin transoms.
- **Crown** (mapped #839099, from 162 m): plain silver tiles (S_TILE, neutral #c5c6c5), 6 cm proud
  (crown_from). Four dark slits (#3a4248), 0.6 m tall at 170.5, 173.5, 176.5 and 179.5 m, 14 cm
  proud of the cladding, round every edge except the flat west screen.
- **Name**: the parody UNIKWA on the crown's highest part, lit white.
- **Lobby** (mapped #a6abaa, 17 m; `_wtt_foot`): grey stone #99a09f; glazed bays between piers to
  4.6 m, a dark strip at 7.0 to 9.4 m, a row of square windows at 12.2 to 14.6 m, a dark fin on the
  middle of the curve; the roof a tan deck #a59a8b.
- **Atrium** (mapped #2e404e, 17 to 30 m): a dark glass cone #2b3844 leaning in to 62 % at its top.
- **Stone block** (34 m): plain stone with one row of tall windows at 28.2 to 32.4 m over grey
  panels, a glass roof in a pale steel grid.
- **Arms** (mapped #a6abaa): steel.

## 4. Roof

The crown has an open D-shaped rim with a silver coping and shaded inner walls. A dark service deck
sits 3.6 m below the rim, with five cross ribs, a central plant block and three vent housings along
the straight edge. The mast (1.2 m square, grey #8e959b steel from its mapped foot at 137 m, the top
14 m in red #c8322b and white #e8e8e4 bands every 3.5 m) carries the red lamp at 208 m.

## 5. Colour and material

Glass #36434e (S_RIBBON skin); stone #cdb3a0 (M_STONE) and #292f35 (M_PANE); crown #c5c6c5 (S_TILE skin);
lobby and arms #9aa3a8 (S_BANDS skin); slits #3a4248 and the mast's steel, red and white (building
material); lamp DUSK_RED (M_LAMP); the name white. No new material.

## 6. Ground

Chłodna, the tram tracks and the forecourt are the map's. Car collision on the parts that stand
on the ground.

## 7. Night and hours

Night check: no night photo (the Commons set shows the tower by day), family default

Family: office tower, edge and crown

Profile: office_rows

The drum's floors are lit by the skin. The slab, lobby and stone block use individually lit panes.
The atrium's sloped glass glows warm across its full height, behind its glazing bars.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| crown | the silver drum over 162 m | cool white | dusk to dawn | S_TILE |
| letters | the name on the crown | white | dusk to dawn | crown_sign |
| lobby | the whole glazed atrium cone | warm white | dusk to dawn | M_PAVILION |
| aviation | the mast's top and the roof | red | dusk to dawn | _red_lamp |

By day and in rain: The low sun warms the stone slab and draws the drum's floor bands; the wet
forecourt reflects the lobby's windows.

## 8. Detail level and budget

L2 (seen from Rondo ONZ, Wola and the Palace's terrace), with a budget exception for the stone
piers and open crown. 3383 triangles, budget 4060 (check_mesh_quality BUDGET "wtt"), 0 z-fights.
The site uses the shared building surface and shader.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| drum | prisms | mapped, 0 to 171 m | the mapped glass parts | S_RIBBON #36434e | 1 banded glass drum |
| slab | piers and grouped panes | mapped, to 94, 115 and 150 m | the east strips | M_STONE #cdb3a0, M_PANE | 2 stone slab |
| crown | open screen with recessed service deck | mapped + 6 cm, 162 to 184 m | the crown part | S_TILE #c5c6c5, M_STONE | 3 silver crown |
| slits | walls | 0.6 m tall, 14 cm proud | 170.5 to 180.1 m, the curved side | #3a4248 | 3 slits |
| fin | prism | mapped (3.2 by 0.9 m) | 148 to 184 m, north edge | steel #839099 | 3 fin |
| name | dusk sign | the crown's height | the crown | white | 3 name |
| arms | prisms | mapped, 1 m | 145 to 182 m, west face | S_BANDS #9aa3a8 | 4 arms |
| mast | prisms | 1.2 m square | 137 to 194 m | #8e959b | 4 mast |
| mast top | prisms | 0.9 m square, 3.5 m bands | 194 to 208 m | #c8322b / #e8e8e4 | 4 red and white |
| lamp | box | 0.4 m | 208 m | DUSK_RED (M_LAMP) | 4 mast |
| foot | prisms, a frustum | mapped, 17 to 34 m | the lobby, atrium and stone block | M_STONE, M_PAVILION, M_PANE | 5 foot |

## 10. Not built, and what only the phone can show

- The fin's lattice and individual rooftop fittings.
- Phone: the drum's floor bands and the crown's slits at the game's zoom; the name at night.
