- Snow you can hear: in winter the tyres roll softly instead of roaring on asphalt, a slide scrubs over the snow more than it squeals, and the engine revs up when the wheels spin at a pull-away.

## Backlog
- fixed: a snowy road sounded exactly like a dry one (winter plan v2, part B)
- found: police fairness on snow and the optional arcade drift stay parked (winter plan v2, parts C and D)

## Roadmap
- added: "Winter: snow sounds and the size of the slide judged on the phone (DEV Zima: poślizg)"

## Evidence
Owners: `sfx.gd` (the player's loops, no new asset, player or voice), `car.gd` (`spin`, `tune.snow`), `feel_tune.gd` (the DEV row's steps), `settings_panel.gd` (the row). No hint and no vibration were added (the plan's defaults).

DEV → Driving „Zima: poślizg (Realnie)", session only, refused during a run and back to the game when one starts. It changes the slide's angle alone. Full lock from 50 km/h, slip at 3 s:

| Step | Hatch | Porsza, liveliest slider (peak) |
|---|---:|---:|
| Mniej (0.75) | 12.9 deg | 18.7 deg |
| Gra (1.0) | 17.2 deg | 24.9 deg |
| Mocno (1.35) | 23.2 deg | 27.5 deg (the 0.48 rad ceiling) |

Launch, stop and a dry road are the same on every step (`check_car_balance`). The row runs from less to more, so the game is its middle step (`SNOW_GAME`), unlike the rows above it.

One number differs from the plan: the rolling texture is 0.2 of the wet loop, not 0.06. Recorded from the engine's own mix (Movie Maker), 0.06 moved a straight at 70 km/h by 0.1 dB overall and 1 dB at 2.4-5 kHz, so nobody would hear it. At 0.2, with the asphalt's roar halved, the overall level is the same (within 0.1 dB) and 2.4-5 kHz rises 6.5 dB. Full slide: the squeal band (1.2-2.4 kHz) falls 5 dB.

Per frame: `sfx.gd` `_engine` costs 1.2 us more on a dry road and 1.6 us more on snow (medians, 13.1 to 14.3 and 13.5 to 15.1 us in the cloud, headless, 60 x 500 calls each, the old and new script taking turns). No new node, player, draw call or allocation in the car's step.

Played (tools/playtest.py, from the title): Winter in the settings, More on the row, still More after closing and reopening; the first delivery put it back to Game; during the Secret customer mission a tap on More stayed on Game. From the same start (`--at=1380,-480`), 1.6 s of full lock after 3 s of gas turned the car about 10 deg further on More than on Less. The harness can't judge sound: a recording and the phone row do that.
