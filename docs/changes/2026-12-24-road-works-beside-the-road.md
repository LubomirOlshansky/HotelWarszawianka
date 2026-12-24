- Road works on the pavement: a hole, a small digger, and four people on a break. When you drive up they take you for the boss, so one starts digging and three tell him how. The cones fly if you hit them; the digger doesn't.

## Roadmap
- added: "Street events, pack 1 step 6: road works beside the road"

## Evidence
Standing next to it on Hoża, prebuilt city, headless desktop, 2400 frames at a fixed 60 a second, `--at=-507,802.5
--heading=71 --crash=dig,-483,798` against `--crash=on` (one run each):

| | off | on | on, before drawing it 30 times a second |
| --- | --- | --- | --- |
| crash scenes script, ms | 0.00 | 0.09 | 0.13 |
| soft things (the cones), ms | 0.01 | 0.03 | 0.03 |
| draw calls (rendered run) | 136 | 138 | |

Off switch: `DIG_SHARE` to 0 in `crash_scenes.gd`. Played in the real game: driving up, the lines, a crash into
the digger at 50 km/h and away again, coming back two minutes later (gone), night.
