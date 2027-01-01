- The trams look like Warsaw's own now: a long yellow five-section tram with a dark glass band, a red roof edge and a raked black nose at both ends, the newest one in its yellow arch, and the old pairs. Their saloons light up after dark.

## Backlog
- fixed: trams had small framed windows, a flat rear wall and a big coupler, which no tram in Warsaw has (F, 2027-01-01)

## Evidence

Rebuilt from street photos (Mapillary, CC BY-SA, for reference only). One surface a car and the same draws; the biggest car has 2,132 vertices
instead of 2,307. `check_tram_fleet.gd` now also guards dark glass over at least 35 % of each end, lit side windows and line numbers
that read from outside. `actor.gdshader`: a negative UV.y dims a lit window (the saloon seen through the rear glass); older windows have 0 there.
