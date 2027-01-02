- When the street goes quiet, something drives by: a pianist playing on a car roof, a sofa with its owner still on it, a giant pigeon and six more. Slow down and they have something to say.

## Backlog
- fixed: long empty stretches when just driving around with no mission
- fixed: drivers in the next lane (the wild taxis too) had no voice behind the car, because a speaker closer than 4 m to the side was refused
- found: there is no horn button on a phone, so everything that answers a horn answers only a keyboard or a gamepad
- found: at night the pieces flying off a crash glow pure white
- found: on Marszałkowska by Hoża a signal pole stands in the bike-share docks, a tree crown swallows the flower stall, and the two street plates cut into each other
- found: behind the car near traffic shows empty wheel arches

## Evidence
The longest stretch without a readable moment, in drives of 300 moving seconds (`tools/street_sample.sh`, prebuilt or
geometry-only, Behind, Low traffic). No scene came twice within 300 s in any of them.

| Drive | Without | With |
|---|---|---|
| Marszałkowska, 11:00, seed 17 | 113 s | 66 s (the last stretch; the game's own record says 44 s) |
| Marszałkowska, 11:00, seed 43 | 87 s | 49 s |
| Marszałkowska, 22:00, seed 17 | 81 s | 42 s |
| Aleje Jerozolimskie, 11:00, seed 17 | 91 s | 42 s |
| Aleje Jerozolimskie, 22:00, seed 17 | 61 s | 33 s |
| Aleje Jerozolimskie, 22:00, seed 43 | 66 s | 60 s |
