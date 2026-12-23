- A knocked-down moped or motorbike now lies in its lane and cars stop behind it until it is gone; its rider gets up and runs a few steps back to it when no car is coming. A bumped Kukuryźnik pair stays on its scooter, wobbling and hopping, with lines of its own, and a Pędzik courier steps off his tipping bike and crouches to check his bag before riding on. Bumped riders roll on a little with the bump instead of stopping dead.

## Backlog
- fixed: traffic drove through a bike lying on the road (Opus review of the reactions plan): bike_riders.gd `bike_down`/`bike_cleared` signals, traffic.gd parks a slotless BIKE driver there with `park(..., block_lane)` for the crash's life (the crash scenes' pattern, no new owner)
- fixed: a bumped Kukuryźnik duo turned into the one-person wipeout shape (Astra F05): it stays SC_DUO, two shrinking balance corrections and a hop
- fixed: a bumped Pędzik rolled over with his whole bike: pedzik_rider shapes 2 (dismount) and 3 (bag check), same 186 triangles
- fixed: Pędzik's lying-down bump lines didn't fit any more: two bag-check lines; three `bump_duo` lines for the pair
- found: the speaking rider's bubble stays where he stood up while he runs to his bike (at most 4 m)
- found: a Pędzik always steps off to his right, also when the car passes on that side (the family has no free slot for a mirrored pose)

## Roadmap
- ticks: "Mopeds and motorbikes in traffic you can knock over (rider fly-off, light car answer)": phase B reactions

## Decisions
- none: the wreck uses traffic's parked-car lane block (crash_scenes' pattern), the rider's run asks traffic through one Callable (`bike_way_clear`), the reactions stay in city_life's and props' own families; no owner, pattern, tier or gate changes.
