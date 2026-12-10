- Rainy nights look moodier: the wet road is darker and shines mainly in its puddles, every car's headlights spread softly on the wet asphalt, and your car's brake lights leave short red reflections behind it.

## Backlog
- fixed: traffic and the player threw the same flat, ringed headlight fan; the wet road was brighter than the lamps; road lamp streaks drifted when the car stood still
- found (audit): `_fit_night_beams` reads surface arrays on the main thread at car build and every model swap; phone check 20zzwetcars1 now covers a night garage swap for a hitch. It must never run from a sector build worker (worker deadlock rule).

## Decisions
- ADR-0033
