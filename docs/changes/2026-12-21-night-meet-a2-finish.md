- Everyone in the night club race now shares one finish on Wybrzeże Szczecińskie by the Ryszarda Siwca merge. Live places use the same route distances, and club cars leave with room to merge.

## Backlog

- fixed: NM01, NM08, NM19, the night meet's split finish, stacked releases and inconsistent race ranking

## Evidence

The gate-spur finish sent the shortest route over Most Poniatowskiego and Wał Miedzeszyński. The shortcut links were still loaded, but their route via Tamka and Most Świętokrzyski reached the opposite carriageway from the Siwca entrance. The fastest pack plans took zero cuts to the spur. The shared circle just past the merge reaches both carriageways, and rivals take three cuts again.

In the original A2 Busy run with the simulated player, club0, club2 and club5 spent 104.9–118.7 s stopped, including an extended queue at Rondo Dmowskiego. All three were still moving on or toward Wał Miedzeszyński at 419 s. They paid 114.9–116.5 s of away-pace delay, down from 167.3–169.7 s on the base. The timeout remains 420 s.

`race_bench --full --only=club/heavy` on the same 16 rows, with times in seconds.

| Busy traffic | Base finishes | Base median | Base worst | Fixed finishes | Fixed median | Fixed worst |
|---|---:|---:|---:|---:|---:|---:|
| Without simulated player | 8/8 | 315.3 | 393.1 | 8/8 | 288.5 | 362.6 |
| With simulated player | 8/8 | 342.0 | 357.5 | 8/8 | 333.8 | 345.7 |
| All rows | 16/16 | 336.2 | 393.1 | 16/16 | 325.7 | 362.6 |

The base is `8b43a19224f4`. From the first grid slot, the shortcut-aware route measured 3,376.5 m on the base, 3,832.1 m at the gate spur and 3,296.7 m at the fixed finish. Four individual times increased in the run without the simulated player, with the largest increase at 54.8 s for club2.

The default `check_race_bench` passed after running 44 races. `check_street_meet` passed 447 assertions, including the shorter cut route, both carriageways and the rejection of Sokola and the railway. `check_story_pins` passed with zero failures.
