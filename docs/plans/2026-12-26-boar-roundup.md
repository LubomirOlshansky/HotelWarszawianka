# Boars: a timed round-up by the Palace, then the zoo: build plan

26 December 2026. F's words, translated: "We could collect boars around the city and even take them to the zoo. With different animations." Then: "Another mission where you
collect as many boars as you can by car, against the clock. They do such funny things, somewhere round the Palace, that whole space. You get time, and how many boars you
collect. Show them on the map somehow. Think up some gameplay, fun too." On this plan: "Add that they are at a coffee rave, do yoga, do these Warsaw kinds of things."

**Reading taken:** two missions on one kit (truck, boars, tricks). A is the timed round-up by the Palace, B the ride to the zoo. A first: one place, replayable, and it proves what both stand on.
**Goal:** a truck full of nodding boars within a minute, and a clear idea of how to beat it. **Measure:** the share of first runs followed at once by AGAIN (`activity_start`, `activity_end`); no number exists yet.
**Gate:** part 1 is one day and ends in F's hands. If scooping up three at once isn't fun there, nothing else is built.

## A, "DZIKI NA CZAS" / "BOAR RUSH": what the player meets

1. **Start.** Grażyna from the zoo (invented) by an old faded-blue open truck on the service road north of the Palace: "Wyszły na spacer. Wszystkie." / "They went for a walk. All of them." START.
   The clock, 60 s, starts with the first touch of the gas or the wheel.
2. **The first one, within 3 s.** A boar stands 13 m ahead on a clear straight. Come near and it leaps into the back by itself. The truck squats, a grunt, 1. No speed limit, no button: it cannot be missed.
3. **The horn, for several at once.** Next to the thumb, where the nitro sits in other cars, is a horn. It pulses when somebody can hear it. One honk: every boar within 18 m turns its head, drops what it was
   doing and gallops after the truck for 3 s; sleepers too. It rests 4 s. One boar is easy; three with one honk takes a good place and moment. The truck has its own two-tone horn, because the city's wild boars run *from* a horn.
4. **They have somewhere to go.** Families walk known ways. By the third run the player cuts them off at the crossing.
5. **Full.** The back holds 8, all seen from above, `5/8` on screen. Grażyna stands where the run began, in sight of the fork: bring 5 to 7 for +5 s, 8 for +10 s, once a run. Now, or past those three first?
6. **The map.** One dot for each group, not each boar, a family's dot bigger and gold, the road arrow to one of them.
7. **The end.** A gong. Those in the back count. "23 DZIKI", the record, AGAIN. Behind the card they all nod to KEBAB FM. Nothing fails.

### What the boars are up to

**They live like Varsovians.** That is the joke of the whole mission: coffee, yoga, a queue. Each reads in a second from above and moves the whole body. The coffee rave and the yoga
are for part 1 (they stay in one place, so they are also the cheapest), the rest for part 2. All five new ones move in a clip, `/mnt/project-files/boar-roundup/boar-warsaw-things.mp4`, made by `preview-anim-warsaw.gd` beside it.

| Trick | Where (map x, z) | How it is caught |
| --- | --- | --- |
| **The coffee rave.** A boar in headphones behind the decks, four more bouncing in time, a paper cup each. Your honk is the drop | the paving between the park and the service road (-1262, 84) | horn: all of them at once, the biggest catch there is |
| **Yoga.** Three on mats, headbands on. Down dog, then up on the hind legs. The smallest wobbles and falls over | the lawn (-1268, 30) | horn; the small one gets up last and sprints |
| **The doughnut queue.** They stand in line, politely. A piglet strolls past everybody to the front. The first one turns round | a food stall on the square, a second place by the park in the other season | come near: they board in the order of the queue |
| **The running club.** Headbands, two by two on the park walk, the last one ever further behind | the park walks, as `packs.gd` runs its people | drive ahead in step: they run straight in |
| **Two on one scooter.** A sow at the bars, a piglet hanging on behind, on the cycle path, in curves | round the east square | catch them up: they ride up into the back |
| **The ninth frog.** Eight stone frogs sit on the rim of the round fountain. Between them sits a boar, very still. Then it blinks | the park fountain (-1298.8, 24), its south-east lip | come near: it drops the act and jumps |
| **The splash.** One rises out of the water like a queen and shakes it all over the dry one waiting on the rim, who recoils | a dolphin fountain (-1210, 68) | at the rim, both |
| **The crossing.** A sow and four cross in perfect order. The last piglet goes back to look at a stripe again; mum turns the whole queue round | the zebra on the service road (-1267, 107) | let them finish, or honk |
| **Sound healing.** People lie on mats round a gong under the board DŹWIĘKOTERAPIA, WEJŚCIE 80 ZŁ. One of them is very round, on its back, legs twitching | the class in Park Świętokrzyski (`wellness.gd`) (-1161, -11); on the lawn alone when there is no class | horn from the walk: only the boar gets up |
| **The photo.** Two pose in the gold frame with the Palace behind; one backs into the picture just as the other has it right | the frame north of the fountain (`light_garden.gd`) | horn, both turn |
| **The puddle.** Three wallow in the shallow water by the museum | the flat pond (-1070, 157); the truck drives through it | come near, splash |
| **The pigeon.** Pecks along with the flock. They fly off. It tries | the square's pigeons (`eggs.gd`) | where it comes down |

## B, "DZIKI DO ZOO"

1. **Poniatówka.** Two of the zoo's boars asleep on somebody's towel by the winter bathers. The horn from A. A third, a local, simply follows; the player may notice.
2. **On the way** they lean in the bends and slide forward at a stop, with one offended grunt. A joke, not a fine: Warsaw gives reasons enough to brake.
3. **Plac Wileński.** A sow and four wait at the kerb for green, correctly. Stop by them; they file in, the last one late, the others looking back. The crossing of the live junction itself is **not** in this version (below).
4. **The zoo's gate, Ratuszowa.** Grażyna counts: seven were missing, eight get out. "Ten nie jest nasz." / "That one isn't ours." He walks past her to the food.

2 + 1 + 5 = 8, the truck's size. About 3.7 km by road over Wileński, guessed 6 to 7 minutes. Plac Bankowy and the Palace only if these two stops work.

## Facts it stands on

Checked in the code or the map by Claude and Astra, 26 December:

- One mesh draws any number of toy boars in one call (`boar_models.gd`). Lying, shaking, nodding and leaping worked with whole-body moves, no shader change: rendered as a clip.
- **Touch has no horn**: F removed it on 10 November (`hud.gd` above `NITRO_R`); B and L3 remain. A lent vehicle has no nitro (`car.gd` `nitro_fitted`), so its place is free. `boat_race_v2.gd` `input_frame` shows how to take the disc's
  presses. The horn button exists **only in this truck**.
- `wallet.record` keeps the *smallest* number (it is for times). The best count goes through `keep_set` as a maximum.
- `BORROWED` alone gives a new vehicle the car's box and turn; both need the truck's own values (`car.gd` `HALF`, `BUS_TURN`), and `Models.player_meshes` its mesh.
- The service road: `centrum.json` road 1502, 3.5 m wide, straight 31 m pieces from (-1296, 117.8) to (-1238, 96.4), with the zebra at (-1267, 107). The town's traffic doesn't use it.
- From it to the park: the walk by (-1277, 79), then paving to the fountain. In the middle are 7 steps; the ground under them is drivable but looks wrong, so the route goes beside them.
- Benches, lamps and trees don't stop a car, the fountain's rim and the Palace's planters do. So "reachable" must also mean *not through a tree, a crowd or a bench*.
- The Christmas market stands on the east square in Zima and from 1 December to 14 February in Lato, with solid stalls: the core of A keeps north of the Palace; the square's tricks need a second place.
- The minimap shows 180 m in 48 pt: ten heads would be one blob.
- `dziki.gd` also keeps a family in this park, and it flees a horn. A visible one is taken over or sent off at the start. Ratuszowa has one too, for B.
- The fountains are being rebuilt now (thread "Rebuild the fountains by the Palace"). Their centres, rims and water levels will be in `game/scripts/palace_basins.gd`; read them from there.
- `roundup_job.gd` (Leżaks, parked by F) is the nearest relative: pins, slow pick-up, a boot, unloading, a limit. Read it, leave it parked.
- Wileński: both zebras cross several lanes, cars go round one that stops, trams run by themselves. Holding a junction is a traffic feature, so the family boards at the kerb.
- Poniatówka: a stone wall stands 1.8 m from (1333, -365); the way in must be found by driving it.

## Rules for all parts

Owners: the Activity kit, `car.gd` (truck), `boar_models.gd` (drawing), `map_markers.gd` (dots), `sfx.gd` (`boar_grunt`, `boar_squeal`, `horn_player`). Budget, to be measured: +1 draw call for the boars, script under 0.2 ms on the A56.
Both languages, Polish counts right (1 DZIK, 2 DZIKI, 5 DZIKÓW, 23 DZIKI). Nobody and no boar is hurt. Never a word about culls, never "łapanka" or "wywózka" (the occupation). Everything stays in Warsaw as it is: no crates, no props from nowhere.

What a builder must not guess:

| Subject | Decision |
| --- | --- |
| Truck | Żuk-like open truck, about 2.0 x 5.2 m, 45 km/h at most, half the car's pull, turns like the car when slow. Eight named places in the back |
| A place | performance point, pick-up point the truck can reach, heading, who is there, season, second place |
| A boar | performing, answering, leaping (0.55 s, follows the moving truck), aboard, getting out, gone. Its seat is taken before the leap; it counts then, once |
| Catch | within 6 m of the pick-up point, same level, nothing solid between |
| Clock | the activity's own; the kit's limit stays 0, because the kit's limit means failure |
| X, closed app, title | no result, no pay, the own car back at the start; the lent truck is never saved |
| AGAIN | ends the old try fully, keeps the truck, resets every seat |
| Others | through the normal start gates; police chases and rescue calls rest during a run and come back after; no helicopter |
| Pay | nothing in part 1; an amount in part 2 |

## Parts

1. **Is it fun? (1 day)** A DEV start straight at the service road. The truck, eight boars that don't come back (one ahead of the truck, three at yoga, four at the coffee rave: the DJ and three dancers), the horn button, leap, squat, grunt, counter, 45 s, AGAIN. Files:
   `boar_truck.gd` (mesh, seats), `boar_herd.gd` (boars and their states, no rules of play, so B can use it), `boar_rush.gd` (the activity), `data/boar_rush.json`, `check_boar_rush.gd`. Guards: a boar counts once; two leaps never
   take one seat; the own car always comes back. **A clip and a DEV build for F, then stop.**
2. **The whole of A (2.5 days).** The 60 s clock, Grażyna and the load bonus, boars that come back out of sight, the other tricks, dots and arrow, result and record, offer and QUESTS row, poster picture; checked with the market up and
   down, on both city paths; a play test with the break-it pass.
3. **B with two stops (3 days).** Its detail is written after part 2, from what was learnt.

## What the critique changed

Astra (gpt-6.3-astra), 26 December: "SHRINK. The first thing to prove is that collecting three in one pass feels wonderful." Twelve findings, all taken. Claude re-read the code for the missing horn, the record, the steps and the season; the rest is Astra's reading.

- The catch lost its speed limit (a first try at full gas would have driven over the boar at 48 km/h), the horn became the skill and got a button.
- Out: the zoo's crate on the square (235 m from the fountain), +12/9/6/3 s, 90 s, medals, heads at the screen's edge, the towel in the park, the runner, the tourist, fines for braking.
- Part 1 went from 2.5 days to 1. B's live crossing went out.
- F, after the critique: boars that do Warsaw things. The coffee rave and the yoga took the places of the fountain and the crossing in part 1.
- Ours, on top: the ninth frog and the puddle, from what the fountain thread found at the real place.

Only the phone can show: whether three at once feels good, whether the full truck reads at the normal zoom, the frame time.

## An idea for later: C, "DZIKI NA LINIE" (by helicopter)

F, 26 December, in dictation, read as "what about the flying ones, boars on a rope?" **Not approved, not costed in detail.**

A family swam to a sandbank in the Vistula and stayed; no truck gets there. Grażyna: "Rzuć im linę. Resztę ogarną." / "Throw them a rope. They'll sort out the rest." The first boar bites the rope, the
second bites the first one's tail, and so on: five of them, a chain. The zoo lies on the same river, so the flight is short, over the bridges. A longer chain swings more, and it must clear the railings. At the zoo Grażyna
counts from the top: "Cztery, pięć... A ten ostatni to jamnik." / "Four, five... And the last one is a dachshund." His owner has been looking for him since the morning.

Stands on `sling.gd` (the cow, the footballer). New: `sling.gd` carries one load, the chain needs several that follow each other; a load reads from the air only at about car size, so the boars are drawn bigger. Guess: 2 to 3
agent-days. Not checked: which sandbank the map has. Moving preview: `/mnt/project-files/boar-roundup/boar-rope.mp4`.

## The trailer and the choice (F, 26 December, evening)

F: a trailer on the player's own car that the boars jump into, not a truck; and after the first kebab a screen with two pictures in place of the map, Kebabulo or the boars. F picked "Trailer first, then the choice".

1. **The trailer** (built): `boar_trailer.gd` on the car's tail, every car alike with it (`car.gd` `tow_top`), boars vault over the roof into it, the pile in layers of 6, 5 and 5 that lean back so that the car stays in sight.
2. **The screen**, once F has driven the trailer. Kebabulo's picture is the bigger one: 17 of the 22 new players who finished the first kebab on build 23 took his job.
3. **The joins**: after the boars Kebabulo comes at once, after Kebabulo the boars are offered.

4. **Jokes on the way and boars overboard** (built; F: "something funny should happen by the Palace while we drive between", "turn hard and a few tumble out", and no picking them up again): `boar_gags.gd` and `boar_herd.gd` `spill`.
   They come back by themselves, so the price of a hard turn is time, not a way back.
5. **The helicopter finish** (F's idea, not built): the full load hangs under the helicopter and goes to a park. From the Palace with a load (27.5 m/s): Ogród Saski 790 m, 29 s; Park Ujazdowski 1,762 m, 64 s; Ogród Krasińskich
   1,811 m, 66 s; the zoo 2,651 m, 96 s; Park Skaryszewski 3,175 m, 115 s. On the straight line to Ogród Saski no roof within 60 m is over 54 m. The helicopter is still locked at the first choice, so the zoo would lend it.

## Not here

The fountains themselves. A held junction at Wileński. Becoming a boar. The other ideas (the work call, the dodge game, the robot).

## Questions for F, with the default

None blocks part 1. The horn button only in this truck: yes. Where A sits in the menu: RACES, next to the chair race.
