- With the camera behind the car you now meet street scenes on straight streets too, and they start while you can still see them.
- More people walk their dogs around Warsaw, even in the afternoon and late at night. Look for tiny dogs, big dogs and a dachshund in a red jumper.
- Couriers, cyclists and scooters no longer pop up out of nothing in front of you.
- Funny scenes now turn up at random along the streets: cars with a giant pizza, kebab or pieróg on the roof, couriers with square bags at one address, a parcel locker that opens the wrong doors, a runaway melon, a sofa that won't fit and more.
- Road works turn up more often, and the crews dig odd finds out of the pavement.
- Drivers in roadside crashes argue with their whole bodies. Some of them make up.
- A sow stops in your lane with three striped piglets in a line behind her. Warsaw drivers wait for the family.

## Backlog
- fixed: with the camera behind the car street scenes almost never appeared, because their places were judged as if seen from above
- fixed: check_city_life counted 6,000 empty frames as its wait for the path index, so a quick machine failed it
- fixed: riders, couriers, runners and scooters could be created or removed in the middle of the picture (city_life.gd `_keep`)
- found: the scene with two drivers and a scooter's own parking bay (street_skits.json "scooter_spot") is built but switched off (share 0): both drivers stand on the bonnet, which reads as a fault from behind the car
- fixed: fluffy dogs stood chest-high to their owners, the pulling one as big as a cow (city_life.gd `_dress_dog`)
- found: the crew in the manholes (pavement_scenes.gd "manhole") is built but switched off (crash_scenes.gd MANHOLE_SHARE): from behind the car the lids read as slabs on their heads and the concrete ring as a plinth; a next try is the worker waist-deep in the hole with the lid lying beside it
- fixed: the night column of scooters closed up into one lump from behind the car; four or five ride 8 m apart now
- fixed: the boar family vanished at the far kerb and its piglets ran through each other; they run off along the pavement now (guards in check_road_life)
- fixed: the boar family walked through a tree by the kerb; no crossing starts or ends under a tree, and the run along the pavement swings round trunks (guard in check_road_life)
- fixed: piglets waiting behind the sow stood backwards (a rounded position looked like a step back), and the last one stayed a third of its size (guard in check_road_life)
- fixed: five piglets in pairs ran into one brown lump behind the car: three trot one behind another now, never nearer than their own length (guard in check_road_life), and they step over the kerbstone
- fixed: the courier stood behind the parcel locker and only bits of him showed; he stands beside it now, and the parcel no longer hides it
- fixed: the parcel locker's sign was mirrored and too small to read from behind the car; it says BOX in big letters now, and the locker stands clear of the kerb
- fixed: the piglets ran up on each other where they turned onto the pavement; the family leaves on a bend now, never into each other (guard in check_road_life)
- fixed: a driver swung out round the car that waited for the boars and met the player head on; nobody passes a queue at a street crossing now (traffic_manners.gd `_try_bypass`)
- found: the presidential column (motorcade.gd) is built but switched off (road_life.gd COLUMN_COMES): it queues behind a bus, so one car of its five is seen

## Roadmap
- added: "Random street skits, more kerbside road works and animated crash arguments"
- added: "Street moments: wild boars crossing"

## Evidence

Bot drives in Behind (`tools/street_sample.sh`, seed 17), moments a minute before and after: Hoża 0.5 and 1.0,
Marszałkowska 1.0 and 1.25, Powiśle 1.0 and 1.0, Aleje 1.5 and 1.5. From above nothing changed (Marszałkowska 1.5 and
1.5, the same scenes). One drive each, so the direction is sure and the size is not. A scene now counts as seen only
within 70 m through this lens.

The crash-scene scheduler owns the skits and credits their payoffs. A skit uses its own cleared strip, mirrored along the street, and parked traffic cars. The three food cars share a cooldown. Each cast is prepared during loading and reused for placements.

Use `--camview=7 --crash-log --crash=KIND`, or `--crash=KIND,X,Z` to request a site. The kinds are `pizza_car`, `kebab_car`, `pierog_car`, `three_couriers`, `minute_van`, `locker`, `melons`, `sofa`, `inspector`, `tow_owner`, `film_set` and `scooter_spot`. Use `--nosave` and a quit or shot limit for every run.

The isolated headless guard checked both kerbs, both mirrors and 50 rebinds per kind. Binding and waking took 0.15 ms at p95. The slowest activation of a prepared site in that run took 0.21 ms. The Behind captures and phone frame measurements remain for a renderer-backed run.

The enabled layouts fit inside the same 6.4 × 1.9 m strip as the old kerb scenes. In the guard’s static survey of 1,684 central street sites, every enabled layout fit 367 sites (21.8%), with the original dig at 24.3%. The delivery uses a trolley and the locker omits the car. The tow sketch is disabled because its stock flatbed exceeds the strip. The spoken line is offered once, 12–45 m ahead, with a driving cut of at most 28 characters per language.

The end-on staging uses the driving direction for signs, doors and people. Mirrors stay inside the same kerb strip. The roof toppings can overhang at and above 1.6 m. The new sightline guard checks the three toppings, locker doors and courier bags from 20 m out at 6.5 m high on both kerbs and mirrors.


- `check_crash_scenes.gd` exercises the two kerbs, work hours, weighted selection, separate rests and the find bag. It also plays both argument outcomes through the existing pedestrian pool and checks the minimap.
- `crash_scenes.gd` owns scheduling, arguments and minimap calls. `pavement_scenes.gd` uses the loose-box pool for cones, plastic barriers and the leaning board's foot. The fourth `stage_props.gd` family shares one draw across the helmets, manhole props and finds.

- Road life owns both moments on the shared beat. The crossing closes both directed approaches for up to 12 seconds and rests for eight minutes. The motorcade comes only with its flag.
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
