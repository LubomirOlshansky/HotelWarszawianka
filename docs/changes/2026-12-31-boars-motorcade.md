- A sow stops in your lane and her piglets bunch up behind her. Warsaw drivers wait for the family, and sometimes make way for a column in a hurry.

## Roadmap
- added: "Street moments: wild boars crossing and a passing column"

## Evidence

- Road life owns both moments on the shared beat. The crossing closes both directed approaches for up to 12 seconds and rests for eight minutes. The motorcade takes a quarter of the emergency draws when eligible and rests for twelve minutes.
- The crossing uses a shadowless MultiMesh. The motorcade uses five ordinary traffic cars, with a silver escort at each end and three black saloons in between. It can borrow a bus for the stalled-bus ending. The kebab ending uses a stand already in the city.
- Force a crossing with `--boars=now` and a motorcade with `--motorcade=now`. `--motorcade=loop` repeats with a five-second DEV rest. Either can be disabled with its `=0` flag.

- The sow waits in the player's lane, with a seated piglet at the back. She continues at 24 m, after the player stops for one second within 40 m, or after waiting for six seconds. An unattended crossing still ends within 7.5 seconds. The final piglet doubles back before chasing the others. The crossing releases within four seconds of arrival, with the existing 12-second absolute limit.
- A closing car triggers a bolt by 12 m. A first horn holds the sow for a beat and a second sends the family onward. A horn within the 12 m danger zone still causes an immediate bolt. The nearest waiting driver offers one short bilingual line when the player stops.
- The crossing shares the existing boar mesh and uses a brighter coat edge for asphalt. The headless fixture covers four queued lanes, braking approaches at 30, 50 and 70 km/h, and flight from the standing pose up to 90 km/h. The earlier motorcade fixture averaged 0.006–0.011 ms/frame of active script time.
- Behind-camera starts from the lane-graph check use `--free --notitle --camview=7 --road-log --street-seed=17` and the usual `--nosave` and quit flags.

| Shot | Start flags | Cue |
| --- | --- | --- |
| Rozbrat, boars | `--at=479.5,477.9 --heading=148.4 --time=dusk --boars=now --motorcade=0` | Brake into the 25–30 m range to catch the sow looking back and the last piglet sitting down. |
| Aleje Ujazdowskie, column and bus | `--at=55.8,1430.2 --heading=-9 --time=day --motorcade=now --boars=0` | Catch the blue lights going past, then follow to the waiting bus. |
| Moliera to Senatorska, kebab | `--at=-853.3,-1113.3 --heading=-26.6 --time=day --motorcade=now --boars=0` | Follow the last black saloon as it pulls in and switches on its hazards. |
