- Darek's night meet moved to the centre: the first gathering is in front of Teatr Wielki, the race runs through Plac Bankowy and down Marszałkowska, the second gathering is by Śródmieście station, and the drag against Tadek is on the Chałubińskiego flyover past Centralna.
- The rivals drive into the second gathering in front of you instead of appearing there, and the drag has a clear road with no traffic lights and no cross traffic.

## Backlog

- fixed: F's build 21 pass of the night meet: the quest led to Praga, racers popped into the second ring, the drag street had crossings
- fixed: a race in legs planned only the current one with `round_robin` on, so a pack reached a gate with no plan for the road after it and took the shortest way (`race_session.gd` `_plan_ahead`; check_street_meet "gate race": eight plans ready in about 210 frames)
- fixed: quitting the game during the second raid printed 41 engine errors
- found: route timing with the real car, stock hatch, average driver, Low / Busy: 142 / 208 s (the stadium course 180 / 251 s, a Miodowa loop 188 / 263 s)
- found: the shortest way from Plac Teatralny to Aleje crosses Plac Piłsudskiego past the Tomb; the gate on Plac Bankowy keeps every car off it

## Roadmap

- added: "Night meet: left-bank route (Teatralny, Bankowy, Marszałkowska, the Chałubińskiego flyover)"
