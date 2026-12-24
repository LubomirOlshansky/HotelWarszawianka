- Smoła has a real bouncer now: a pixel scene at the door of Smolna 38, his face asking the questions, and one lap round the Palm if you say the wrong thing. Then the club's game starts by itself.

## Backlog
- fixed: Smoła's door was three plain cards, and the club's game waited behind a fourth one (F, 2026-12-24)
- found: "Mati łapie nocny autobus" does not show after the ✕ in the real game, though the kit asks for the toast (`activity.gd` `drop`)

## Evidence
`check_rave.gd` part 8 plays the pixel door: all right, wrong and once round the Palm, turned round at the door, a map without the Palm, out of the club.
Eight films, 0.6 MB together; the city is not drawn under them.
Playing the first version in the real game found two faults no check saw, both now guarded: the scene was drawn into the city's hidden viewport because this quest lives there (`check_pixel_scenes.gd` puts its activity in one), and a sound that doesn't exist (the checks' HUD now refuses a name `sfx.gd` hasn't got).
F turned the first version down as too cartoonish; people, story and errand are new.
The new version was played in Polish: the ✕ and back, a wrong answer, the lap (about 70 s), in, the club by itself, out, one result card. No engine errors.
