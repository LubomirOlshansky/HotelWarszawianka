- On the way you now meet a dog that runs off with a courier's bag, a doughnut queue that splits when a second stall opens, and a learner's car that stalls at a green light and hops off on its hazards.

## Backlog
- fixed: Hoża had 1.00 street moments a minute; with the dog and the second stall it has 1.09 (eventful drives, step 4)
- found: on the avenues new street scenes replace old ones instead of adding to them, because the spacing between moments is already the limit there

## Evidence
Headless drives on the prebuilt city, High quality, Low traffic (`tools/street_sample.sh --headless`). Hoża and Powiśle: 2 minutes, before = step 3's result on the same drives. Avenues: `--seconds=240`, seeds 17 and 43 at 11:00 and seed 17 at 10:00, 12:30, 14:00 and 15:30, before = the commit this starts from (c75cd064), run on the same machine.

| Route | Drives | Moments per minute | Longest quiet | New scenes seen |
| --- | --- | --- | --- | --- |
| Hoża | 11 | 1.00 -> 1.09 | 59 -> 60 s | 4 dogs, 2 second stalls |
| Powiśle | 3 | 1.00 -> 1.00 | 50 -> 50 s | none |
| Marszałkowska | 6 | 1.13 -> 1.00 | 88 -> 130 s | 6 Elkas |
| Aleje Jerozolimskie | 6 | 1.21 -> 1.29 | 87 -> 70 s | 6 Elkas, 3 dogs, 2 second stalls |

The two avenues together: 56 moments before, 55 after. The Hoża drives ran before the last fix of the Elka (it lets go once the player is past); it never found a light on Hoża.

Script time of the road's owners on the avenue drives (desktop CPU, means of the 12 drives): 22.7 -> 23.0 µs a frame; the 95th percentile over a drive averages 96 -> 115 µs. The Elka's worst single search was 0.92 ms (the limit is 2 ms). One more draw call while a pavement scene stands, none otherwise; the Elka is a car of the traffic pool. The A56 number is owed together with steps 1 to 3 before the store upload; off switches: `DOG_SHARE` and `TILLS_SHARE` to 0 in `crash_scenes.gd`, `STALL_ON` to false in `road_life.gd`.

Played with touches in the real game: drove up to each scene, drove through the dog's and the stalls' place and away, read their speech, waited behind the Elka at Krucza until it pulled away; no engine errors. Started beside the scenes with `--notitle --at=` and `--crash=dog`, `--crash=tills` or `--elka=stall`.
