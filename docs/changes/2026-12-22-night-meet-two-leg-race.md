- Nothing changes in play yet: the night meet's race can now run through a gate, which the new route by Plac Bankowy and Marszałkowska needs.

## Backlog

- found: the shortest way from Plac Teatralny to Aleje Jerozolimskie crosses Plac Piłsudskiego past the Tomb, where the race must not go; a gate at Plac Bankowy keeps every car off it (check_street_meet, "gate race")
- found: route timing with the real car, stock hatch, average driver, Low / Busy traffic: Bankowy 147 / 201 s, the Miodowa loop 188 / 263 s, today's course 180 / 251 s

## Roadmap

- adds: "Night meet build 23: left-bank route (Teatralny, Bankowy, Marszałkowska, Aleje drag), the race through a gate"

## Decisions

- One distance field a leg, shared by the player and the pack, with the course after the gate added, so gaps and places compare on both sides of it. PackRace reuses race_session.gd's legs
