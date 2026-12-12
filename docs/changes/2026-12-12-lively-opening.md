- Warsaw's late morning has dog walkers, runners near parks and boulevards, busier tram platforms on Marszałkowska, and office workers out for coffee before lunch.
- Dog walkers and runners keep moving smoothly when the man carrying an armchair walks nearby.

## Backlog

- fixed: the new game's 11:00 opening was the quietest hour (no dogs, no runners, no office crowd before 11:30).
- fixed: the armchair guest shifted the walker/runner instance slots so incremental updates drew walkers in the wrong place; a scooter buffer was uploaded twice per write.
- found: city_life `_shown_bits()` reads `_arm_on` before the tick updates it, so the armchair man's visibility lags one 0.5 s tick across 20:00 (S4).
- found: the S2a route sample at 11:00 lost two provoked walker dives on Marszałkowska after this change (people in view rose on every route); the city-life and pedestrian seeds are fixed per run, so one extra spawn reshuffles the sample. Vary owner seeds before reading small encounter deltas.

## Roadmap

- ticked: "S3: a lively 11:00 opening"

## Decisions

- none: hour tables only
