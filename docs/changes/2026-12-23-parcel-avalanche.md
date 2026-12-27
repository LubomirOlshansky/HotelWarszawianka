- On narrow streets you now meet couriers with a stack of parcels taller than they are. It goes over just as you drive up, and the boxes in the gutter are yours to scatter.

## Backlog
- fixed: a street with one lane had room for no small street scene of its own (vans and bumps need two)
- found: Hoża still gets only 0.64 moments a minute; an avalanche rests five minutes, so a second kind that needs no lane is what it lacks (step 3 of docs/design/eventful-drives.md)
- found: a roadside scene counts as seen when it is inside the picture, even behind roofs; only the parcels ask whether the driver really sees them (follow_camera.gd `shows`)

## Evidence
Headless drives on the prebuilt city, High quality, Low traffic, 2 minutes each, before (main 1fe4e253) and after: `tools/street_sample.sh --headless --routes=hoza --seeds=5,91 --hours=09:00,14:00,16:00,19:00`, and seeds 17,43,71 at 11:00 for Hoża and Powiśle. Marszałkowska: one drive of 5 minutes.

| Route | Drives | Moments per minute | Longest quiet | Drives with nothing | Avalanches seen |
| --- | --- | --- | --- | --- | --- |
| Hoża | 11 | 0.50 -> 0.64 | 120 -> 90 s | 2 -> 0 | 11 |
| Powiśle | 3 | 1.00 -> 1.00 | 50 -> 50 s | 0 -> 0 | 0 |
| Marszałkowska | 1 | 0.80 -> 1.00 | 96 -> 86 s | 0 -> 0 | 1 |

At 11:00 Hoża stays at 0.50: the avalanche comes first and the scooter's fall that used to follow then waits for the beat.

Script time of the road's owners on a Hoża drive with an avalanche (desktop CPU): mean 10 -> 16 µs, 95th percentile 44 -> 61 µs a frame. The search for a place runs in single scheduler ticks half a second apart; the worst one on three Hoża drives (seeds 17, 43, 71 at 11:00) took 1.97 ms, the next 1.73 and 1.69. The boxes themselves (`loose_boxes.gd`): 0.4 µs a frame without a pile, 7 µs lying still, 39 µs falling, 50 µs while the car goes through (one frame reached 0.7 ms). One draw call while boxes lie in the street, none otherwise. The A56 number is owed with step 1's before build 23 is uploaded.
