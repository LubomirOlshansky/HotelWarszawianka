- Bartek's charger is now a real charging station: a painted bay, two chargers under a green roof and a tall sign with a lightning bolt.
- The car under your helicopter lies down along its charging bay and no longer flips to another direction when it lands.

## Backlog
- fixed: `ev_tow.gd` `_set_down` put the car on the bay's place and direction in one frame; it now turns along the bay while it hangs and eases onto it (`check_ev_tow.gd`: no fast turn, no jump)
- fixed: the helicopter reel (`--reel=play,heli`) was too close to see the city

## Evidence
F asked on 2026-12-23 for a far view, a pick-up on a wide road, the turn at Plac Zamkowy and a charger one knows at once.
Reels only: `--reel=play,pick` hooks the car on the Wisłostrada with three lanes of cars stuck behind it,
`--reel=play,heli` flies Krakowskie Przedmieście past the Bristol to Plac Zamkowy, `--reel=play,land` is the last 150 m
to the charger. With `--nohud` the pay label is hidden too, with `--game-clock` the light stands still. The end card
takes a line under the plates: `render.mjs --foot="Link in bio"`. One new line for Bartek (F's words, the lease).
The station is one mesh, shown only during a tow, in place of the old post (one draw call, as before).
