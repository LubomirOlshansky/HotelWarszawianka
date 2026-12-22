# Warszawa Powiśle (site `powisle`)

**Upper pavilion and platforms revised against photos for F's Młotek reel, 2026-12-22** (3D Tiles
top and 8 orbits `refs/powisle_upper/3dtiles/`, Street View `refs/powisle_up_*/streetview/`, Commons
`refs/powisle/`):
- **Roof** weathered membrane, darker than the walls, from above (`#7d736b`, was white), pale underside, thin red-brown
  band on all four edges. Both **west (entrance) corners stand high** (6.9 m) with the edge sagging
  1.0 m between them, and the roof falls to a low **east edge** (3.8 m); north and south edges are
  straight, so along the Aleje the front still rises from the gate tower westward (F, 2026-11-13).
  This replaces the twisted roof with one high and one low corner on each side.
- **East block**: a flat-roofed grey block 5.5 m deep and 3.1 m high with two vents along the whole
  east side; the curved roof and the glass hall stop at it (3D top view).
- **Glass**: one grid of panes (columns about 1.8 m, a door row and a clerestory), slender dark
  mullions, two white-framed doors on the west face; the north and south glass stands on a 1.3 m
  stone wall and tapers out to the east.
- **Signs**: blue WARSZAWA POWIŚLE over the west doors with a blue hexagon board (no operator's
  letters: brands only as parodies), and on the side the game's camera sees, as before.
- **Night**: each pane draws the room behind it (lit ceiling and its strips, warm wall, dim floor,
  yellow timetable stands, the green counter, people waiting), white soffit downlights.
- **Platforms**: lamps under the canopies' edges and posts beyond their ends, each with a pool.
- **For films**: `powisle_lights(site)` returns every pane, downlight and platform lamp in a fixed
  order.
- Budget 10800 (9000 built).

**Round pavilion and garden remodel from photos, 2026-12-11** (3D Tiles top & 8 orbits
`refs/pow_club/3dtiles/` and `refs/powisle_club/3dtiles/`, Street View `refs/pow_club_sv0..5/streetview/`,
Mapillary `refs/powisle_club/street/`, F's dusk and night aerial photos `refs/powisle_club/f_photos/`):
- **True OSM footprint & centre**: saucer circle fit from both OSM polygons is centre `(401.3, -8.8)`,
  radius `8.6 m` (was `10.6 m` at `(400.8, -6.3)`, which overhung the front plaza by 4.5 m). Opens the
  real 5–7 m paved plaza between the saucer and the bike docks / advertising column.
- **Saucer roof & soffit**: smooth 36-sided concave dark-grey weathered roofing dish (`#6a6966`, no
  radial spokes, matching `pow_club_top.png`), pale silver-white metal coping lip (`#eeede8`), central
  recessed rainwater drain and compact weathered rooftop ventilation cluster, razor-thin `0.18 m`
  white knife edge, 4-band curved bright off-white soffit (`#efeee9`) with 28 tucked outer rim
  pin-lights and 14 inner downlights (replacing the bulky 30-loop rim garland).
- **NW embankment canopy wing & stairs**: slender cantilevered concrete slab tucked beneath the NW
  saucer rim extending into the railway embankment, recessed dark concrete stair/service core, low
  rear skylight curb, and 9-step concrete embankment staircase with dark steel handrail on its SW flank
  (`pow_club_top.png`, `night_aerial.png`, `sv5`).
- **Glazed drum & entrance**: `r 5.2 m`, `3.15 m` tall on a dark granite kickplate, slender mullions,
  mid-height transom, upper fascia, individual warm pendant bar lights inside the upper glazing,
  brushed-aluminium framed double entrance door with push-bar (`map_330204685190571.jpg`), subtle
  framed concert posters, two A-frame chalkboard menu stands, and the angled NE glazed service annex
  (`night_aerial.png`).
- **3D vector channel letters**: `WARSZAWA POWIŚLE` as 15 crisp vector sans-serif channel letters
  (`1.18 m` tall, centred SE `+55°` per `pow_club_top.png`, low steel rail `0.14 m` over the rim),
  two-tone construction with dark petrol-slate metallic returns (`#263d46`, `M_STONE`) and glowing
  warm-gold front faces (`#f7d24f`, `M_LAMP`), matching `dusk_saucer.png`.
- **Terrace, stage & club garden**: 3 slim festoon poles (`POW_POSTS = [-25, 0, 35]`, `r 14.8 m`,
  clear of cycle lane and reel aisles) with compact warm-bulb catenary strings; 5 fluted grey concrete
  Warsaw planters (`donice betonowe`) with boxwood/grass mounds along the cycle lane west edge; 2 warm
  pine wooden bench-planters; 3 concrete bollards; 4 dark-steel U-shaped bike hoops; low embankment
  park fence; rounded SW lawn shrub clusters; 3 warm canvas club umbrellas over NE terrace tables;
  refined jazz stage at `(410.0, -7.6)` (`shared.gd`: `POW_STAGE_DEG 8.0`, `POW_STAGE_R 8.8`) keeping
  the dance floor and reel chair rows clear.

**Round pavilion refit for F's Powiśle reel, 2026-12-10** (superseded by the 2026-12-11 remodel above).

**Round pavilion rebuilt from F's four photos, 2026-11-06** (superseded by the 2026-12-11 remodel above).

## 9. The jazz evenings (F, 2026-11-06)

`landmarks.gd powisle_jazz_plan()` is the one plan the model and `crowds.gd` share. The stage sits
under the canopy's east edge (`POW_STAGE_R 8.8 m` from `(401.3, -8.8)` at `+8°`, `2.9 x 6.8 m`,
`0.55 m` high), facing the open paving towards Kruczkowskiego: the side the game's camera sees past
the saucer (south of it the Poniatowski viaduct hides the ground). Dark riser with warm timber deck
and cream valance reading JAZZ (a pink JAZZ neon at night), a slim aluminium truss with warm and
blue lamps, two speakers, an upright piano, a double bass, a drum kit and a vibraphone. Crowds
(`powisle_jazz`): the band of four (bass and vibraphone standing, piano and drums sitting) from 18:30
to 23:30 every evening, sitters in the deck chairs and up to 48 standing in a fan in front; half full
on weeknights, full on Friday and Saturday, thinner out of season and in rain. The café's tables
(`powisle_cafe`) fill from noon. Sound: `jazz_trio` (tools/make_sfx.py, original synthesis: a swung
tune in F at 132 BPM, walking bass, ride and brushes, piano comping, vibraphone) from the stage while
the band is on it, through `city_sounds.gd` (`jazz`, reach 95 m).

Written 2026-11-01 for F's railway ask (docs/design/railway.md, S2).

## 1. Identity

Two little 1960s pavilions at either end of a station on an embankment: the upper one a glass
hall under a dark curved roof (both west corners up with the entrance edge sagging between them,
falling to a low east edge by the bridge's gate tower), at the Aleje level by the Poniatowski Bridge, right over the cross-city
tunnel's mouth; the lower one a round glass drum under a white saucer with its rim turned up
(the "UFO"), the café-club "Warszawa Powiśle" with the station's name in two-tone gold-faced channel
letters on top of the rim, backed by a concrete embankment canopy wing and staircase and fronted by
fluted concrete planters, deck chairs, café tables and summer jazz concerts.
Romanowicz and Szymaniak, designed 1954-55, opened 1963.

## 2. Massing

- Upper pavilion: the OSM outline's frame (about 24 x 20 m), floor at the Aleje level (the
  highest ground under it), a 6 m plinth down the escarpment's falling side. Curved roof and glass
  hall over all but the east 5.5 m, which is a flat-roofed block 3.1 m high.
- Its glass hall set back 1.6 m under the roof's edges.
- Lower pavilion: a round saucer of `r 8.6 m` (diameter `17.2 m`, rim `4.40 m` over the floor)
  centred at `(401.3, -8.8)` over a glazed drum of `r 5.2 m`, `3.15 m` tall (overhang `3.4 m`),
  plus a slender cantilevered concrete canopy wing (`~6.2 m` wide) and 9-step embankment staircase
  extending NW into the railway bank.
- Platforms: the map's two side platforms on the embankment; a canopy 72 m long over the
  middle of each.

3D check: refs/pow_club/3dtiles/pow_club_top.png 2026-12-11 (and
refs/powisle_upper/3dtiles/powisle_upper_top.png for the upper pavilion)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 401, -6 (the saucer's front crescent outline) | h 4.3 m (OSM tag only), 17 x 14 m | round dark-grey concave saucer `r 8.56 m` centred at `(401.3, -8.8)` with pale rim lip, central vent cluster and SE rim letters | fixed: saucer `r 8.6 m` at `(401.3, -8.8)`, rim `4.40 m`, knife edge `0.18 m`, smooth dark-grey dish |
| part at 402, -12 (the rear bar & NW wing under it) | h 4.3 m (OSM tag only), 15 x 12 m | rear half of saucer circle + trapezoidal NW concrete canopy wing and embankment stair | fixed: glass drum `r 5.2 m`, `3.15 m` + NE glazed annex + cantilevered NW concrete canopy wing & 9-step stair |
| part at 173, 88 (upper hall) | h 4.3 m (LoD2), 19 x 16 m | a square dark roof ~20 m, the hall under it | differs: the 3D roof reads dark grey; the spec's white hypar is kept (not part of this refit) |
| part at 165, 92 (upper hall's west part) | h 4.3 m (LoD2), 14 x 16 m | the same roof's west half and the base down the escarpment | match |
| part at 181, 98 | h 10.9 m (LoD2), 6 x 6 m | the viaduct's gate tower | not ours: site `powisle_towers` dresses it |
| part at 168, 64 / 174, 65 | h 2.5 m (OSM tag only), 3 x 2 m each | two small sheds on the platform's end | not ours: the map's generic small buildings |

## 3. Facade, base to top

- Upper: glass (M_PAVILION by day; after dusk the night-only room of `_pow_room`) up to the roof's
  underside in 1.8 m panels with dark mullions; the tops follow the roof.
- Lower: glass drum (`r 5.2 m`) on a dark kickplate with slender dark mullions every ~1.38 m,
  mid-height horizontal transom (`2.24 m`), top dark fascia, brushed-aluminium double entrance door
  toward Kruczkowskiego, subtle concert posters, A-frame chalkboard stands and NE glazed annex;
  free-standing 3D vector channel letters `WARSZAWA POWIŚLE` on a low steel rail over the SE rim.
- Canopies: X-shaped steel supports every 7.2 m (two dark beams crossing in the platform's
  cross-section), a thin white slab on top.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-east (Kruczkowskiego & viaduct corner) | the saucer's main front, channel letters, entrance and terrace | 45 | refs/powisle_club/f_photos/dusk_saucer.png, refs/powisle_club/street/map_181661557135006.jpg, refs/powisle_club/f_photos/night_aerial.png | yes | razor-thin white saucer rim, bright curved white soffit with rim pin-lights, two-tone channel letters WARSZAWA POWIŚLE (dark teal metal cans, gold faces), glazed drum with dark mullions and warm bar lights, open paved plaza |
| east (Kruczkowskiego cycle path & terrace) | the entrance door, fluted concrete planters, deck chairs and jazz stage | 90 | refs/powisle_club/street/map_330204685190571.jpg, refs/powisle_club/street/map_542101730504644.jpg, refs/pow_club_sv1/streetview/Cbf7HiSZxuiIUwrqvtz6xw_h231.jpg | yes | brushed-aluminium framed double door, A-frame menu boards, subtle posters, 5 fluted grey concrete planters and wooden bench-planters lining the grey cycle path, folding café furniture, low dark embankment fence |
| south (Al. 3 Maja & Poniatowski viaduct) | the saucer's profile, SW stairs and paving | 180 | refs/pow_club_sv5/streetview/CAoSFkNJSE0wb2dLRUlDQWdJQ0VpNktOREE._h001.jpg, refs/powisle_club/street/map_1623525347842490.jpg, refs/powisle_club/street/map_1013803719154663.jpg | yes | thin white flying-saucer edge over the dark-framed drum, concrete embankment stair with railing on the left, concrete bollards, bike hoops, and viaduct arches behind |
| north and west (the railway embankment & trees) | the NW concrete canopy wing and back of the drum | 315 | refs/pow_club_sv3/streetview/CAoSF0NJSE0wb2dLRUlDQWdJQ0VpNEw5bFFF_h044.jpg | no | embankment stair flank and wooded railway bank behind the saucer (roof top & cantilevered NW concrete wing confirmed on 3D Tiles h315/h270) |
| the Aleje (upper pavilion) | the upper hall's glass front and its blue letters | 0 | refs/powisle_st/streetview/GtuvYwLXnXcRbznkNYAdTg_h038.jpg | yes | blue letters above the central glazed doors, pale twisted soffit and thin brown edge, with the tower's lattice arch beside it |

## 4. Roof

- Upper: a 10 x 10 grid; 6.9 m over the floor at both west corners, 3.8 m along the east edge,
  the west edge sagging 1.0 m; dark membrane top, pale underside, a thin red-brown band round it.
- Lower (verified on `refs/pow_club/3dtiles/pow_club_top.png` and `pow_club_h270.png`, 2026-12-11):
  an inverted-dome concave saucer of `r 8.6 m` (36 sides), rim `4.40 m` over the floor, middle dipping
  `0.92 m` to a dark central drain (`r 0.65 m`) with a compact grey ventilation cluster beside it,
  smooth weathered dark-grey roofing membrane (`#6a6966`, no radial spokes), bright pale metal coping
  ring (`0.30 m` wide) and `0.18 m` knife edge, bright curved off-white soffit in 4 smooth bands
  rising from the drum to the rim, and a slender cantilevered NW concrete canopy wing tucked beneath
  the rear rim. No tree grows under it (`tree_free`).

## 5. Colour and material

Bright off-white `#efeee9` (saucer soffit), pale metal `#eeede8` (saucer coping & knife edge),
weathered dark grey `#6a6966` (saucer roofing dish), dark petrol-slate `#263d46` (channel-letter metal
returns), warm gold `#f7d24f` (channel-letter lit faces, `M_LAMP`), dark steel `#2f3236` (mullions,
transom, X supports, railings, bike hoops), brushed aluminium `#c3c7ca` (entrance door frame),
deep glass `#4e626c` (`M_PAVILION`, warm amber at night), fluted concrete `#a4a39c` (planters &
bollards), warm pine `#b88c5a` (bench-planters), shrub green `#4c6e37`, terracotta red `#bd362e`
(table frames), warm canvas `#ebe3d2` (umbrellas), plus upper pavilion white `#e6e4dd` and brick-brown
fascia `#6e3a2c`. Everything in the city's one building surface (`M_STONE`, `M_PAVILION`, `M_LAMP`)
plus existing neon signs (`JAZZ` on the stage valance, upper pavilion blue `WARSZAWA POWIŚLE`):
zero new materials or draw calls.

## 6. Ground and night

The embankment, the rails, the platforms and the tunnel's mouth are the map's own (portals are
item L3). The club sits at its true OSM circle `(401.3, -8.8)` inside the paving's curved cutout,
leaving the open front plaza toward Kruczkowskiego and Al. 3 Maja, edged by fluted concrete planters
and wooden bench-planters along the grey cycle path, bollards, bike hoops, embankment railings and
SW lawn shrubs. Car collision round the upper hall (from the plinth's foot to 4 m over the floor),
round the lower drum (`r 5.2 m`), and round the jazz stage.

## 7. Detail level and budget

L3, budget 8732 triangles (in `check_mesh_quality.gd`; built 7326 after the 2026-12-11 saucer and
garden remodel, down from 7276+ headroom; was 7062 in 2026-12-10). Exception: an L3 station with two
pavilions, platforms, NW embankment wing/stairs, jazz stage and club garden.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | glass prism + mullions | the upper outline, 6 m | under the upper hall | glass | the escarpment's edge |
| upper_hall | glass panels | outline - 1.6 m | the upper outline | M_PAVILION | glass up to the roof |
| upper_roof | grid 10 x 10 | 3.4-7.0 m, twisted | over the upper outline | dark grey / pale under | west corners high, east edge low, west edge sagging |
| fascia | swept rib | 0.4 m | the roof's edges | brick brown | the hypar's edge |
| letters | neon | WARSZAWA POWIŚLE | over the doors, camera side | blue neon | the station's name |
| drum | glazed prism + mullions + transom + door + annex | r 5.2 m, 3.15 m | (401.3, -8.8) | M_PAVILION / dark steel / aluminium | round glass bar pavilion with brushed-aluminium entrance & warm pendant lights |
| saucer | 36-sided dish + coping + 4-band soffit + vent core | r 8.6 m, rim 4.40 m, edge 0.18 m, dish 0.92 m | over the drum | weathered grey top / bright white soffit | iconic inverted-dome flying saucer roof |
| nw_wing | cantilevered slab + stair core + 9-step stair | 6.2 x 3.4 m slab + 6 m stair | NW of saucer into bank | concrete / dark steel | authentic embankment station link & staircase |
| channel_letters | 15 vector 3D channel letters on low rail | WARSZAWA POWIŚLE, 1.18 m tall, 0.18 m deep | SE rim arc (+55°), r 8.18 m | dark teal M_STONE cans + gold M_LAMP faces | iconic modernist club sign |
| terrace_garden | 5 fluted planters, 2 wood bench-planters, bollards, bike hoops, fence, umbrellas, tables, stage | along cycle path & NW/SW edges | around (401.3, -8.8) | concrete / pine / green / canvas / M_LAMP | real Warsaw klubokawiarnia garden & jazz stage |
| canopies | slab + X supports | 72 m x 4.8 m, 3.6 m high | each side platform's middle | white / dark steel | the X canopies |

## 10. Night and hours

Night check: refs/powisle/night/powisle_night_1.jpg 2020-06-22. Upper hall: warm amber glass under a pale soffit with small white downlights. night_2 shows the bridge towers floodlit warm white. The blue letters are not readable from the avenue.

The night check above applies to the upper hall, cut and gate towers. The lower pavilion's
2026-12-11 references are `refs/powisle_club/f_photos/night_aerial.png` and
`refs/powisle_club/f_photos/dusk_saucer.png`.

Family: neon and letters

Profile: glass_lantern

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| letters | Over the upper hall entrance | blue `#3380ff` | dusk to dawn | existing station neon |
| lobby | Upper hall under the twisted roof | amber `#ffe2af` target | dusk to dawn | warm hall variant of `M_PAVILION` |
| edges | Stair soffit and north lip of the platform at (179, 77), outside the tunnel | cool white `#ddeeff` | dusk to dawn | `M_LAMP` bars in the landmark and platform meshes |
| flood | The reveals around the two gate towers' lattice portals | subdued warm stone | dusk to dawn | `M_LAMP` on the existing outer arch panels |
| letters | WARSZAWA POWIŚLE 3D channel letters on the SE rim arc | warm gold `#f7d24f` faces in `#263d46` metal cans | dusk to 2:00 | `_pow_letters` / `_pow_tube` (`M_LAMP` faces) |
| lobby | the round glass drum and NE annex | warm amber-white | opening hours | `M_PAVILION` glass |
| edges | 28 outer rim pin-lights & 14 inner soffit downlights; 3 catenary terrace festoons; rear wing skylight; stage lamps | warm white `#ffe0a8` / amber & blue stage cans | dusk to 2:00 | `_pow_downlights`, `_pow_bulbs`, `_pow_wing`, `_pow_stage` (`M_LAMP`) |

The tunnel headwall and opening are dark. The moving passenger panes use the train mesh's shared
`LIT_WINDOW` mode.

By day and in rain: the upper hall takes the sky colour under its pale soffit. Amber glass and cool
fixtures mark the rail exit above the wet ground. Farther east, the low south-west golden sun catches the white knife edge, pale metal coping and
two-tone channel letters, while the smooth white soffit stays cool in shade over the terrace; at night
and in rain the warm glazed drum and gold rim letters reflect on the wet paving.

## 2026-11-13: tunnel mouth

OSM ended the four cross-city tracks on the pavilion's east face and 6 m north of it, so the
rails ran into the glass base and two stopped in the open. `Trains.TUNNEL_POWISLE` cuts all four on
one line 1.5 m in front of the face; the concrete headwall (`map_builder._build_rail_portals`)
stands there with every track going into the dark mouth.
