# Multimedialny Park Fontann: spec

Built in `game/scripts/park_fontann.gd` (a Places row, own 2), jets in `fountain_jets.gd`, the show in
`fountain_show.gd`. Plan: the Park Fontann plan (project files, park-fontann/plan.md).

## 1. Identity

The Multimedia Fountain Park at Podzamcze, below the Old Town escarpment by Wybrzeże Gdańskie. A
treble-clef pool with a crown of jets in its round head, a spiral of nozzles down its neck and a curl
at the tail, two long jet channels running north-east, a paved amphitheatre of shallow stone bands
round the head, a lattice light and sound tower, curved red brick benches and the bronze Lindley on a
bench. Every summer evening a water, light and laser show plays on a mist screen over the head. Our
show is our own: our motifs and a KEBAB FM track, no real show content.

## 2. Massing

Everything is low and flat but the jets and the tower. Map coordinates (+x east, +z south): the head's
centre (−866.9, −2228.5), the tail (−836.4, −2177.6). The pool rings come from OSM's water areas
(104 points), copied into the script because the prebuilt index has no areas.

3D check: refs/park_fontann/3dtiles/park_fontann_top.png 2026-12-04

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Treble-clef pool at −866.9, −2228.5 | OSM water area, 104 points, the map's shore stone and 3 m collider | Dark water in a clef: a round head about 32 m across, a narrow neck, a curled tail; a pale mosaic rim | match: the pool ring is OSM's; our rim sits 0.55 m inside, over the map's shore stone |
| Crown in the head | none | A dark round plate in the head's middle with rings of nozzles | fixed: plate, 1 middle jet, rings of 12 at 2.4 m and 20 at 4.6 m |
| Spiral of nozzles | none | A line of small nozzles turning round the head and down the neck into the tail | fixed: one turn round the head (r 8.4 to 10.6 m), a curve down the neck, the tail curl, a nozzle every 1.35 m |
| Two jet channels at −835, −2235 and −810, −2200 | OSM water areas, two long quads | Two straight narrow channels north-east of the head with a line of jets each | match: jets every 2.2 m along both |
| Amphitheatre round the head's south-west | grass in the map | Pale paving with concentric stone bands between the west path and the lower channel | fixed: paving sector from 19 m out, 5 bands from 22 m every 4.2 m between 205° and 272°, bollard lights at alternate band ends |
| Light tower at −836.5, −2254.4 | none | A dark open lattice tower about 12 m tall south of the channels | fixed: lattice tower 12.5 m with a deck and speaker boxes |
| Curved benches | none | Red-brown curved walls with timber seats along the tail's south-west side and along the east path | fixed: swept brick wall and seat 3.2 m out from the rim (ring points 94 to 104) and along the east path |
| Lindley's bench at −889, −2219 | none | A small bronze figure on a bench west of the head | fixed: bench and seated figure |
| Trees and paths round the park | map's trees and footways | Lawns, paths and trees round the pools | not ours: the map's park dressing stays |

## 3. Facade

No building fronts: it is an open park. What reads at the driving zoom is the pale rim round the
dark water, the white jets, the stone bands and the tower's dark lattice. Views: yaw 0 looks from
the south, as in the turntable.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Wybrzeże Gdańskie side | the boulevard east of the park, the busy road the car drives | 90 | refs/park_fontann/street/pan_211e4411-e33c-4651-959c-1e9377c57749.jpg | yes | from the road heading north-west: the park's long low stepped grass banks with small jets at their foot, a paved walk and lamp line along the kerb, trees behind, the escarpment beyond |
| channels side | the two jet channels and the walk between them, from the east | 45 | refs/park_fontann/street/map_1327316088570323.jpg | yes | from between the carriageways looking south-west: the low pale rim of the water behind a hedge bed, paved walks either side, bare trees, the pool's flat water at eye level, no tall walls |
| head side | the head's crown and the lattice tower, seen across Wybrzeże Gdańskie from the south-east | 135 | refs/park_fontann/street/map_151073100321691.jpg | yes | across the carriageway and a hedge: the round head's pale rim, the ring of small jets and the tall middle jet, the grey lattice tower to the right, the Old Town's towers on the escarpment behind |
| escarpment side | the slope up to the Old Town west of the park | 270 | none (no street sees it; the escarpment's trees and paths face it) | no | the lawns and trees between the head and the slope |

## 4. Roof

None. The light tower has a flat dark deck at its top.

## 5. Colour and material

Water from the map's water shader. Rim pale mosaic grey with an LED lip (LIT_SIGN). Paving pale
grey, bands paler stone. Benches brick red with timber seats. Tower and nozzle plates near-black.
Jets white by day, a dim blue glow at night (the `glow` uniform, dimmer and bluer than the Spire's),
the show's two colours during a show.

## 6. Ground

The paving and bands lie on the map's ground (`map.ground_height`), 0.11 m and 0.15 m up. The car
cannot enter the pools (the map's shore stone and collider); wading is a parked question.

## 7. Night and hours

Night check: refs/park_fontann/night/pik_fontanny_768.jpg 2026-12-05

The photo: a show seen from the amphitheatre, a wide fan of jets in violet and magenta with a
tall middle jet over the head, the crowd a dark band of silhouettes and raised phones in front,
the Old Town's towers lit behind. Ours: the jets in the show's two colours, the crown's tall middle
jet, the crowd on the bands, the mist screen's pictures over the head.

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | the LED lip of the pool and channel rims, the bollards' bands | cool white | dusk to dawn | Models.LIT_SIGN on the rim sweep and bollards |
| screen | the mist screen over the head during a show | the show's two colours, additive | the show, from dusk to 23:00 when the car stands on the amphitheatre | fountain_screen.gdshader, one quad, hidden outside a show |
| flood | the jets themselves, lit from below | dim blue, the show's colours in a show | dusk to dawn | fountain_jets.gdshader `glow`, `col_a`, `col_b` |

By day and in rain: the low sun catches the white jets and the wet paving round the head; the water
mirrors the sky. In rain the jets keep running and the crowd thins to a quarter.

## 8. Detail level and budget

L3 triangle budget 11800, an exception to the L3 range: about 150 jets, each a 6-sided cone and a splash
ring, are most of it (one mesh, one draw), and the park is a whole precinct, not one building. Built:
9810 triangles (`check_place_scripts`), own parts 2 (the jets' mesh and the screen). The jets and screen
add no draw calls beyond those two; the cloud bench showed 614 draw calls at the park before and after.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| rim | profile swept round the pool and channel rings | 0.55 m in from the shore, 0.4 m high | OSM rings | pale mosaic, LIT_SIGN lip | The clef's outline at night |
| crown | dark plate and 33 jets | plate r 5.5 m, jets to 9 m in a show | the head's centre | near-black plate, jet shader | The head's crown |
| spiral | mitred strip with nozzles every 1.35 m | r 8.4-10.6 m round the head, then neck and tail | head to tail | dark strip, jet shader | The spiral of water |
| channels | two rows of jets every 2.2 m | two channels about 50 m long | north-east of the head | jet shader | The chase and walls patterns |
| amphitheatre | paving sector and 5 bands, bollards | 19-41 m from the head, 205°-272° | south-west of the head | pale grey, paler stone, LIT_SIGN | Where the crowd stands |
| tower | lattice tower, deck, speakers | 12.5 m | −836.5, −2254.4 | near-black | The show's tower |
| benches | swept brick wall and timber seat | 0.5 m high, two runs | the tail's south-west, the east path | brick red, timber | Seats for the crowd |
| lindley | bench and seated figure | 1.8 m bench | −889, −2219 | bronze | William Lindley |
| screen | one billboard quad | 24 × 11 m | over the head | fountain_screen.gdshader, additive | The show's pictures |
