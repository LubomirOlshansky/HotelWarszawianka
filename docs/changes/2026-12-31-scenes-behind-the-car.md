- With the camera behind the car you now meet street scenes on straight streets too, and they start while you can still see them.
- More people walk their dogs around Warsaw, even in the afternoon and late at night. Look for tiny dogs, big dogs and a dachshund in a red jumper.
- Couriers, cyclists and scooters no longer pop up out of nothing in front of you.
- Funny scenes now turn up at random along the streets: cars with a giant pizza, kebab or pieróg on the roof, couriers with square bags at one address, a parcel locker that opens the wrong doors, a runaway melon, a sofa that won't fit and more.
- Road works turn up more often, with crews popping out of manholes and pulling odd finds from the pavement.
- Drivers in roadside crashes argue with their whole bodies. Some of them make up.

## Backlog
- fixed: with the camera behind the car street scenes almost never appeared, because their places were judged as if seen from above
- fixed: check_city_life counted 6,000 empty frames as its wait for the path index, so a quick machine failed it
- fixed: riders, couriers, runners and scooters could be created or removed in the middle of the picture (city_life.gd `_keep`)

## Roadmap
- added: "Random street skits, more kerbside road works and animated crash arguments"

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
