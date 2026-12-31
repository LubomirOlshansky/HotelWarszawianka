- Ten new street skits can turn up as you drive, from a wobbling giant pieróg to a film crew that puts you in the shot.

## Roadmap
- added: "Random street skits beside the kerb"

## Evidence

The crash-scene scheduler owns the skits and credits their payoffs. A skit uses its own cleared strip, mirrored along the street, and parked traffic cars. The three food cars share a cooldown. Each cast is prepared during loading and reused for placements.

Use `--camview=7 --crash-log --crash=KIND`, or `--crash=KIND,X,Z` to request a site. The kinds are `pizza_car`, `kebab_car`, `pierog_car`, `three_couriers`, `minute_van`, `locker`, `melons`, `sofa`, `inspector`, `tow_owner`, `film_set` and `scooter_spot`. Use `--nosave` and a quit or shot limit for every run.

The isolated headless guard checked both kerbs, both mirrors and 50 rebinds per kind. Binding and waking took 0.15 ms at p95. The slowest activation of a prepared site in that run took 0.21 ms. The Behind captures and phone frame measurements remain for a renderer-backed run.
