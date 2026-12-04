# Pałac Saski reel: "Same corner, 100 years" (12 s, 1080x1920, 30 fps)

Plan: the thread's plan doc (v2). F's brief: one camera above Ogród Saski looking east over the
palace to Plac Piłsudskiego follows one car drifting the same corner in three eras. Game feel, not
history: no 1944, no cathedral, no carriage. Original music; the film and photos in
`refs/saski_reel/` are reference only and never appear in the cut.

## The eras

| t (s) | era | car | set | grade |
| --- | --- | --- | --- | --- |
| 0.0-4.0 | 1930 | original 1930s saloon, no marque | `--era=1930`: Pałac Saski whole, Pałac Brühla, Królewska houses, Poniatowski; hidden: Metropolitan, Wiktoria, Smolensk, both statues, masts, Papal Cross, chequer paving | black and white, grain, vignette; thick distance fog |
| 4.0-8.0 | 2026 | today's hatchback with tyre smoke | today's square, the Brühl dig (June 2026 photos), the three arches | colour, light fog |
| 8.0-12.0 | 2030 | the same modern car lifts off and flies up | `--era=2030`: the rebuilt palace, Brühl and Królewska houses with today's monuments | warm gold, clear air |

The era changes are masked wipes that follow the car (its smoke or an arch pillar crossing the
frame); the first one comes early. Year captions (1930 / 2026 / 2030) in the safe zone.

## The camera (one move, identical in every era)

Locked to the reel clock (promo_reel.gd, `CAM`), never to physics, so the three takes match
frame for frame. Its focus follows the car's own line, averaged 0.7 s either side so it glides,
15 m ahead along the view, and pulled towards the palace's middle by the keyed `pull` share (so
the palace stays in front of the car at the start); yaw, tilt and view height are keyed:

| t (s) | yaw | pitch | size (m) | pull | note |
| --- | --- | --- | --- | --- | --- |
| 0.0 | 232 | -55 | 125 | 0.45 | high over Królewska's east end, the palace in front of the car |
| 4.0 | 250 | -46 | 92 | 0.20 | the slide onto the square |
| 7.0 | 275 | -36 | 76 | 0.05 | the square, the statue or the arches and the dig beside the car |
| 10.0 | 296 | -32 | 86 | 0.05 | north past the palace front, Pałac Brühla ahead |
| 12.0 | 305 | -26 | 120 | 0.00 | widens as the car lifts (2030) |

## The drift (one keyed line, identical in every era)

The car is posed, not driven, by `--reel=saski` (promo_reel.gd, `LINE`/`RUN`/`SLIP`/`LIFT`):
Królewska east between the 1930 houses and Kronenberg's palace, round the square's east road (never
across the 2026 lawns), a long left slide (38-44°) from 1.0 s to 8 s, north-west across the
paving past the Poniatowski statue (1930) or the arches and the dig's corner (2026), north in front
of the palace. Tyre smoke while the slip is over 12° (lighter in 1930). In 2030 the car lifts from
8.3 s, nose up, to 28 m by 10.5 s and 55 m by 12 s; the camera rises with it.

## Shooting

`tools/reel/saski_take.sh ERA WxH OUTDIR` renders one take on the runtime city (the eras are not in
the prebuilt sectors, so not `tools/clip.sh`, which adds `--prebuilt`), one render at a time on the
Mac; it prints the frame where the reel's t is 0. `tools/reel/saski_cut.sh OUT TAKE1930 TAKE2026
TAKE2030` cuts 1930 (0-4 s), 2026 (4-8 s), 2030 (8-12 s) with diagonal wipes, the grades and the
year captions. Renders also go to iCloud AroundWarsaw-renders/saski-reel/.
