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

Locked to the frame number, never to the car's physics, so the three renders match frame for frame.
Starting values, from the grey-box frame of 2026-12-03 (`--cams=reel:-850,,-790,270,-35,260` reads
like F's aerial; yaw 270 looks east from the garden in game terms):

| t (s) | focus (x, z) | yaw | pitch | size | note |
| --- | --- | --- | --- | --- | --- |
| 0.0 | -880, -720 | 270 | -35 | 150 | high over the garden, colonnade in the middle, the car entering the corner |
| 6.0 | -870, -735 | 290 | -35 | 140 | slow orbit left following the car round the palace's south pavilion |
| 9.0 | -860, -760 | 310 | -30 | 140 | the colonnade and Pałac Brühla full in view |
| 11.0 | -860, -760 | 310 | -15 | 170 | 2030: tilts up with the flying car to the palace and skyline |
| 12.0 | = t 0 | | | | eases back to the first frame for the loop |

Numbers are fitted in the grey-box animatic (box sets, the posed car) before any final render.

## The drift (one keyed line, identical in every era)

The car is posed, not driven: `drift_car.gd` (the stadium's car) on a line with slip, with the
stadium's smoke puffs and skid marks, under a reel rig started by `--reel=saski` (promo mode owner).
Line: in along Królewska heading east, a ~70° slide round the palace's south end pavilion (about
(-880, -700)), out north along the square's west edge in front of the colonnade. In 2030 a height
key lifts the car from t 10.5 s.

## Shooting

`tools/clip.sh` on the Mac, one era per take (`--era=1930|2026|2030 --reel=saski`), each take the
full 12 s so the cut can pick any second; one render at a time; the cut, the grades and the wipes
in `cut.sh` (ffmpeg). Renders also go to iCloud AroundWarsaw-renders/saski-reel/.
