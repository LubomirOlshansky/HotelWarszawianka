# Research: how the street shows a place to reach (2026-12-22)

## Question
- Player problem (F, 22 Dec): the rings on the road and the light going up, where orders and quests start and end, look generic and AI-made.
- Today: `beacon.gd` (ring, 170 m column, a box figure) for nearly every target; `jobs.gd` `_marker` (dashed ring) at the kebab stands and stations. Owner of the target: the activity kit (`set_target`, `set_mark`).
- Limits: small car seen from above on a phone, day and night, no more draw calls than today, colour-safe, the main mission stays the bold gold spot on both maps (F, 21 Dec).
- Must decide: one visual language for pick-up, finish, race, garage and main mission, and what replaces the column.

## Round 2 (22 Dec): the circle stays (rejected)

F rejected A, B and C below ("looks somehow strange"), then said: the circles are at least clear, so do not lose that; make them good-looking and fun. Round 1 threw the circle away; that was the mistake.

What GTA V and Crazy Taxi screenshots have in common: a low see-through wall round the stop area, one flat colour, and real 3D objects (Crazy Taxi's arrow) instead of flat signs.

Three circles, tried in the real game by day and by night. None has the tall column.

| Direction | Circle | What is there | Parts to draw (today 9) |
| --- | --- | --- | --- |
| 1. Neon circle | a glowing neon tube, soft light on the road; the main mission has two tubes | one small solid thing turning above it: kebab, house, race flag, wheel, gold star | 6 |
| 2. Music bars | bars that jump to the radio | the same thing above | 5 |
| 3. Circle of things | twelve or more small kebabs, houses, flags, wheels or stars | the circle itself | 3 |

The counts are read from the parts, not measured. Not tested: movement, reading at speed, the phone. Colour-safe should be helped by the thing's shape, not only the ring's; the tint and ring patterns must still be carried over. The things need one shape per remaining kind (ride, patient, parcel).
Open for the build: how a target far away is found without the column (route line, minimap and the screen-edge arrow already point to it; check it in play).

F rejected all three as well (22 Dec, "None of these", no reason given).

## Round 3 (22 Dec): calmer circles

No floating things, almost no glow. Tried in the real game by day and by night:
1. Painted circle: a thin flat ring with a light tint inside; two rings for the main mission, a chequered ring for a race.
2. Low light (recommended): the circle with a low see-through wall about 2 m high that fades upwards, as in GTA V; higher for the main mission. One shape for every kind, so only colour and height tell kinds apart, and colour-safe needs a second cue.
3. The person: a very thin ring with a bigger person in it. Weak: the person is lost against dark asphalt and lamp light.

The race circle in these pictures (and in round 2) is drawn at 9 m, today's is 14 m; the build keeps the size of the real stop area.
Not tested: movement, reading at speed, the phone.

**F picked 2, Low light (22 Dec).** Built in `beacon.gd` (`Circle`) and `shaders/place_circle.gdshader`:
- one mesh, one shared material, one draw call a circle (before: ring and column, two);
- colours stay each job's own, because the arrow, the maps and the hints name them; the main mission's start turns gold with a higher wall;
- colour-safe: gaps for something to pick up, white blocks for a race, a blue circle for a success;
- by night the wall adds its light, by day it covers a little of the street.

The rest of this page is round 1.

## What the game draws today

| Where | Looks like | Colour |
| --- | --- | --- |
| Kebab stand, station with jars | dashed ring, no column | orange, teal |
| Delivery door (kebab, jars, trend jobs) | ring, column, waving figure | orange, teal, or one of six trend colours |
| ŁUBER ride: pick-up and drop-off | ring, column | teal |
| Rescue: patient, hospital | ring, column, waving figure | amber, green |
| Questline start (within 320 m) | ring, column, waving figure | each questline's own |
| Someone or a car to collect inside a quest | ring, column, figure | amber |
| Race call, race finish | wider ring, column, figure | pink |
| Final's start, bridges and finish | wider ring, column, figure | gold |
| Mirek's garage (within 260 m) | ring and column in one mesh | blue |
| A second place beside the target (`set_mark`) | ring, column | the activity's |

One shape carries all of them, and more than fifteen colours carry the difference. Colour-safe mode adds dashed and chequered rings; without it the shape says nothing.

## What others do
- **A glowing cylinder or "corona"**: GTA, from III to Online. This is the look ours comes closest to (my reading). [community wiki, medium]
- **A zone on the ground plus a person**: Crazy Taxi. A circle round the customer is the stopping zone, a coloured "$" over the head tells how far the trip is, the destination is a walled stopping zone, the arrow only gives the direction. Three jobs, three separate signs. [game manual, primary]
- **The world does it**: Burnout Paradise starts events at ordinary traffic lights. [Wikipedia, medium] Mafia: Definitive Edition puts turn directions on road signs standing in the street. [article, medium]
- **Light and contrast**: Arkane marks the way with a spotlight or a lit object in a dark room. [developer quotes in an article, medium]
- **A believable object**: The Witcher 4's design lead: a cue fails when nobody in that world would have put it there; flags that belong to the place are fine. Overuse is the problem more than the paint. [interview, high]
- **How cues are built** (CHI 2018, 49 games): subtle, emphasised, integrated or overlaid. Subtle ones belong to the world and are missed most easily; integrated ones stay visible when the target is hidden. [paper, high]
- **Flat bright zones** (Package Party devlog): an unshaded, saturated zone on the ground reads at once; pastel colours could not be told apart. [developer, medium]

Not found: a developer talk on this exact problem for a top-down phone driver, or a reliable source on the in-world markers of GTA VI and Forza Horizon 6.

## What fits us
Two questions need two answers: *where do I stop* (on the ground) and *what is it* (above the ground). Today one ring and one column try to answer both. The far distance is already served by the route, the car's cue and the maps, so the 170 m column has no job left of its own.

- **A. Koperta and neon.** A painted parking bay at the kerb, the crossed one every Pole knows (P-20 "koperta") for a pick-up, and a small Warsaw neon on a post with the picture of what is there.
- **B. The place's own light.** The door opens, its light falls across the pavement, the person waits in it; race lines are flares.
- **C. The map pin in the street.** The pin from the minimap stands over four corner marks.

Trial pictures: each direction was built as real geometry and shot in the prebuilt city at five places, day and night, from the driving camera (High quality, cloud renderer). They live in the project files, not in the repo.

| | Stop spot | What it is | Day | Night | Draw calls for one target (counted from the parts) |
| --- | --- | --- | --- | --- | --- |
| Today | weak: the ring is wider than the lane | colour only | readable | readable | 9 (ring, column, 7-box figure) |
| A | exact, a parking bay | picture, shape and colour | readable | readable | about 4 (paint, post with the person, the neon twice so it shows faintly through a house) |
| B | soft | light and the person only | nearly invisible | the most beautiful, the least clear | about 5 |
| C | clear, four corners | picture and colour | clearest | clearest | about 4 |

## Recommendation of round 1 (rejected)
**A.** It answers both questions, belongs to Warsaw, and works by day. Five meanings instead of fifteen colours: pick-up (orange, crossed bay), finish (green, house), race (pink, chequered line across the road with two neons), garage (blue, spanner), main mission (gold, star, a third bigger, the same star as on the maps). What B does best can be added to A at night: the waiting person's door lit.

Rough build: 2 to 3 agent-days. `beacon.gd` keeps its interface (`place`, `recolour`, `set_target`), so every activity gets the new look from one owner; each activity then names its kind instead of a colour. Risks: a bay needs the kerb's direction (from the lane graph), places off the road (yards, the river, the helicopter's pads) need a form without a kerb, the size of the neon on a small phone. Not proven by still pictures: reading it at speed, and frame time on a phone.

## Sources
- GTA corona: https://gta.wiki/w/Corona
- Crazy Taxi manual: https://segaretro.org/images/6/67/CrazyTaxi_DC_US_DigitalManual.pdf
- Burnout Paradise: https://en.wikipedia.org/wiki/Burnout_Paradise
- Mafia: Definitive Edition signs: https://medium.com/super-jump/mafia-definitive-editions-clever-navigation-system-772d9785f2ab
- Arkane without yellow paint: https://gamesradar.com/deathloop-and-dishonored-developers-reveal-the-effort-they-go-to-guide-players-without-using-that-immersion-breaking-yellow-paint
- The Witcher 4 lead on paint: https://www.gamesradar.com/games/the-witcher-4-design-lead-says-the-problem-with-yellow-paint-in-games-is-subtlety-someone-went-into-this-specific-spot-and-painted-a-yellow-line-at-that-point-its-not-necessarily-believable
- Visual interaction cues (CHI 2018): https://ilab.ucalgary.ca/static/publications/chi-2018-dillman.pdf
- Package Party drop zones: https://pandaqi.itch.io/package-party/devlog/105414/13-zones-to-drop-or-not-to-drop
- P-20 koperta: https://www.learndrivingtheory.com/en/poland/road-sign/envelope-reserved-space
- Warsaw's neons: https://en.wikipedia.org/wiki/Neon_Museum,_Warsaw
