- On side streets you now meet two police officers writing up a scooter rider, and the city guard putting a yellow clamp on a car while its owner runs up and pleads.

## Backlog
- fixed: Hoża had only 0.64 street moments a minute; with two more scenes beside the kerb it has 1.00 (eventful drives, step 3)
- found: side streets such as Hoża have no parked cars in the map data, so the clamped car is one the scene brings itself

## Evidence
Headless drives on the prebuilt city, High quality, Low traffic: `tools/street_sample.sh --headless --routes=hoza --seeds=5,91 --hours=09:00,14:00,16:00,19:00`, and seeds 17,43,71 at 11:00 for Hoża and Powiśle, 2 minutes each. Marszałkowska: one drive of 5 minutes. "Before" is step 2's result on the commit this starts from (bdc1fa6f).

| Route | Drives | Moments per minute | Longest quiet | Kerb scenes seen |
| --- | --- | --- | --- | --- |
| Hoża | 11 | 0.64 -> 1.00 | 90 -> 59 s | 8 parcels, 6 clamps, 3 scooter stops |
| Powiśle | 3 | 1.00 -> 1.00 | 50 -> 50 s | none |
| Marszałkowska | 1 | 1.00 -> 1.20 | 86 -> 102 s | one of each |

Script time of the road's owners on the same Hoża drive (seed 17, 11:00, side by side with main, desktop CPU): mean 14 -> 22 µs, 95th percentile 58 -> 91 µs a frame, because the drive now holds a second scene. Worst single search tick over three Hoża drives: 1.31 ms (parcels), 1.18 (clamp), 1.04 (scooter stop); the limit is 2 ms and step 2's worst was 1.97. One more draw call while a scene stands, none otherwise. The A56 number is owed together with steps 1 and 2 before build 23 is uploaded; off switches: `SCOOTER_STOP_SHARE` and `CLAMP_SHARE` to 0 in `crash_scenes.gd`.
