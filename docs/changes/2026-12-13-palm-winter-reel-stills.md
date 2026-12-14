# Winter palm reel (reel-only branch, never merge)

Step 1 stills of the winter version of teaser 4 (`--palm-winter`, game/scripts/promo_palm_winter.gd):
frosted palm with lights, festive Warsaw tram (fairy lights, WARSZAWA sign), snowmen with builders,
a car skidding on the ice. Flags: teaser 4 frame, `--season=winter --snow=0.8,0.7 --clock=11:30`,
`--promo-at=-214,250,4 --promo-delay=7 --promo-parts=police,tram-east --scoot-gang=-180,259,9,1`.
Not yet done: kerb bump and the scoot gang dodging the car, final 7 s clip.

Clip: `tools/clip.sh palm-winter 1080x1920 7 --fps=30 --skip=8 -- --sectors=all --palm-winter` + teaser 4 flags,
`--season=winter --snow=0.8,0.7 --clock=11:30 --date=20261212 --promo-delay=5.4 --scoot-gang=-232,214,7,1
--quality=experimental`. The car slides into the island's kerb (game time 11-14 s); the gang brakes and swerves.

## v2 (2026-12-13, F's notes)

Clear sun with the snow kept (`--snow=0.8,0`, `--overcast=0`, 12:30). The skidding car is the Kadilak. The tram is rebuilt as the real 2026 red Swing Christmas livery (flat decals, `PromoPalmWinter.dress_festive(trams, tram, lit_mat)` is static and callable on any tram) and runs west-bound. Café tables and guests are skipped under `TimeOfDay.winter` (`_dp_table` in srodmiescie.gd; needs a runtime build, not `--prebuilt`), loungers, lawn deckchairs and parked taxis are hidden, the island's flower beds are dried, traffic taxis are repainted, two dads run pulling sleds with kids. Not done: reversing the traffic flow (lane graph is one-way per lane).

## v3

Walkers' shirts become dark coats under `--season=winter` (`DevFlags.winter_clothes`: crowds.gd `BRIGHT` and city_life.gd `SHIRTS` are now static vars), the topiary crowns and planters turn snowy, small breath puffs at the builders and the dads, sun at 11:40 so the tram and palm are less shaded. Not done: reversing traffic (one-way lanes), snow caps on benches and parked cars (none in frame), hats on crowd walkers.

## v4

Tram closer to F's photo (all in `dress_festive`): WARSZAWA twice as tall and wavier, starting on the front car, a thicker blue lower band, windows recoloured glowing blue, a denser five-row blue-white light band, gold and white star decals on every car and trees between the doors of the rear cars.

## v5

The Kadilak drives into the frame from the right at 13 m/s (in view from the start), then loses grip, fishtails and slides into the palm island's kerb, slowing to a stop (`--pw-log` prints its position and speed). The two dads with sleds run down the upper-left pavement. The tram is unchanged from v4 (its model now belongs to the Christmas tram reel thread).

## v6

The tram is the Christmas tram thread's rebuild (cherry-picked 5b1f2000: red five-section body, white swoosh, big WARSZAWA, icicle light curtain, blue windows, lit cab). The v5 car and dads are unchanged.

## v7

The skid is now a short story: the Kadilak drives steadily round the roundabout in view from the first frame, its rear swings out on the ice, it bumps a slower yellow car (no damage), then a police car at the frame's left turns on big red and blue lamps and pulls out towards them. Scripted in `promo_palm_winter.gd` from screen points of the hero camera (other cameras move the story); `--pw-log` prints the car's position.

## v8

The city's own cars and couriers are off (`--traffic=none`, no `--scoot-gang`): every car in the frame is scripted and keeps one speed until it brakes. The police car drives in from beyond the left edge along the ring's lane with smaller lamps. A courier on a motorbike comes to the crossing and stops while the tram rings and passes. The sled parents race on the upper plaza, clear of the roads, with a child running beside.

## v9

The camera is the first palm reel's distance: `--size=135` (was 96), same cam, yaw and pitch; the caption sits where the first reel had it. `at_px` scales the staged screen points from `REF_SIZE` so every actor keeps its ground position; the police route and the background cars start further out so they still drive in from off-frame (police 14 m/s, enters about 3.6 s).
