- Warsaw drivers wait for a family of wild boars to cross, and sometimes make way for a column in a hurry.

## Roadmap
- added: "Street moments: wild boars crossing and a passing column"

## Evidence

- Road life owns both moments on the shared beat. The crossing closes both directed approaches for up to 12 seconds and rests for eight minutes. The motorcade takes a quarter of the emergency draws when eligible and rests for twelve minutes.
- The crossing uses a shadowless MultiMesh. The motorcade uses five ordinary traffic cars, with a silver escort at each end and three black saloons in between. It can borrow a bus for the stalled-bus ending. The kebab ending uses a stand already in the city.
- Force a crossing with `--boars=now` and a motorcade with `--motorcade=now`. `--motorcade=loop` repeats with a five-second DEV rest. Either can be disabled with its `=0` flag.

- In the headless traffic fixture the family queued and released four lanes in 7.50 seconds. Average active script time was 0.033 ms/frame for the crossing and 0.006–0.011 ms/frame for the motorcade.
- Behind-camera starts from the lane-graph check use `--free --notitle --camview=7 --road-log --street-seed=17` and the usual `--nosave` and quit flags.

| Shot | Start flags | Cue |
| --- | --- | --- |
| Rozbrat, boars | `--at=479.5,477.9 --heading=148.4 --time=dusk --boars=now --motorcade=0` | Around three seconds after staging, with the sow looking back and the queue forming. |
| Aleje Ujazdowskie, column and bus | `--at=55.8,1430.2 --heading=-9 --time=day --motorcade=now --boars=0` | Catch the blue lights going past, then follow to the waiting bus. |
| Moliera to Senatorska, kebab | `--at=-853.3,-1113.3 --heading=-26.6 --time=day --motorcade=now --boars=0` | Follow the last black saloon as it pulls in and switches on its hazards. |
