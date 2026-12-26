# Puchar Wisły: a new boat race seen from behind the boat

2026-12-26. F: "Let's try to make it in third person, and if needed work through all the boulevards alongside. … I think it will be more fun."
"Model everything anew … Codex gets the implementation, Opus thinks it up, checks." "How to limit the course, where it can go, and add
something on it. Leave the old one. I'll make a completely new version, using some ideas of the old one." Read as: a new race beside *Wiślana
Szprotka*, which stays exactly as it is. Research: `docs/research/2026-12-26-boat-race-behind.md`.

**Goal**: a race where you see Warsaw rush past from just over the water and always have the next thing to decide. **Measure** (today / wanted), from
the check's drivers and a played run: seconds with nothing to decide (today up to 30 % of the run, the critique's count) / never more than 6 s in
a row; full gas all the way (today: a perfect run) / 2 to 3 s a lap slower than a driver who lifts for the turns; a rival within 40 m of the player (not measured today) / 65 % of a
beginner's run; phone at Low, behind the boat
(today: none) / 33.4 ms middle frame, 50 ms the slowest in a hundred. **It is a try**: DEV page and a flag only, until F has seen it.

## In short

- Two laps of a 1.7 km loop on the real river, about 100 s: down along the boulevards close to the quay, round a giant blow-up sprat by Kopernik,
  back on open water with waves, sharp round one stone pier of the railway bridge, again. Laid out on the water map; it fits the spans of both bridges.
- The course is limited by the quay, moored boats and a floating boom of race buoys. Touch it and the boat slides along and loses a little speed.
- On the course: tight gaps that fill the boost, a jetty to jump from, three white waves, a fork at Most Świętokrzyski, rivals' white water.
- A warm reason: a homemade revival of the motorboat races Warsaw had on Vistula Day a hundred years ago.
- Old race, its v2 and its records: not touched. No start circle in the city yet; nothing is saved.

## What the player meets

1. DEV page, row "Puchar Wisły (test)" (or `--river-race=go`). Fade; the boat stands in the third place of four behind the railway bridge, the camera low behind it.
   A starter in a white shirt, a tie and a life jacket on a pontoon raises a flag. 3-2-1-START. The gas holds itself; the thumb steers, one button boosts, the
   brake is there for the hairpins. One line on the first start: "Trzymaj się między nabrzeżem a bojami / Stay between the quay and the buoys".
2. **Bulwary (0 to 780 m).** The lane's left edge is the real one: quay, barge, barge, quay. It bends out round Kaskadka and Barkas and the boats at the Syrenka steps and back in to
   the wall, so something is always about to brush the boat. Outside the floating beach (Kalmar) a white water tram lies moored: through the 11 m passage between them (tight, +boost) or
   round it. The bridge splits the lane at its second pier: the left span narrowed by a pontoon to 12 m (+boost), the right one easy. At the steps (Schodki) a wooden jetty throws the
   boat up in front of the crowd. Then a hard swing out and in again.
3. **The sprat (780 to 860 m).** A 14 m silver blow-up fish on a raft, a wrinkled seam and a mooring rope. Radius 24 m: lift and brake and hug it, or slide wide into the churned water.
4. **The river (860 to 1,600 m).** Four long bends, not a straight. (a) A sand dredger outside the boom sends three white crests: straight on, the boat hops (+boost); at an angle it drops off its
   line. (b) After the bridge the boom between the legs is low: whoever is ahead or behind comes the other way 10 m off, throws spray and waves. (c) A sandbank with three wild boars in the
   sun, who do not get up: over its shallow tail (tight, +boost, needs the boat on the plane) or round it. (d) Pan Zdzisiek's tub leaves a white ramp: follow it for boost, or jump it and land before him.
5. **The railway bridge (1,600 to 1,690 m).** Round one stone pier, out through the second span and back through the first: radius about 20 m. Dark, echo, a train overhead, out into the boulevards again.
6. **Lap 2**: the crowd on the steps is on its feet with towels held up, and Szymek has a boost left for the last leg.
7. Finish at the pontoon. The slow roll-out past the crowd, then the card: place, time, best lap, one line from the best-placed
   rival, AGAIN / BACK.

Going wrong: stuck under 2 m/s for 1.2 s, or facing the wrong way for 3 s → the boat is set back in the lane where it last was clean (1.5 s, no more). No missing of gates, no
elimination. ✕ in the HUD goes back to the car at any time. The game's pause pauses it. A new player always finishes.

## Where the boat can go (F's question)

| Edge | Where | What it does |
| --- | --- | --- |
| Quay wall and moored boats | left on the boulevard leg | slides the hull along; the speed into the wall is gone, 8 % once, then a slow scrub |
| Race boom: fat cream and orange floats on a rope, a pennant every 24 m | everywhere else, also between the two legs | the same, softer: the floats bob and lean away where it was touched. While the hull scrapes there is no boost. Met hard (over 10 m/s into it) the boat keeps 45 % of its speed |
| Bridge piers, pontoon, sandbank | inside the course | hard: 45 % of the speed is kept |
| Arrow boards 3.6 m tall | 105 m before each hairpin and the fork | none, they only tell |

Never an invisible wall. The lane is 26 to 38 m wide; 11 to 12 m only in the marked gaps. The outside of both hairpins is
churned slow water (top speed −25 %), so going wide costs time.

## Rules in numbers (first values; the check and play settle them)

- Boat: 40 m/s, boost +12 for 2.3 s, with a lens, spray and engine change nobody can miss; pull 14, brake 14 m/s²; side grip at most 24 m/s², so the hairpins (radius 20 to 24 m at the middle) take about 22 m/s.
  Too fast, the boat slides wide; that has to cost 2 to 3 s a lap, and the check proves it before anything is modelled.
- Boost: holds 200, a tap spends 100, start with 100. Marked gap +50 (each once a lap), 0.65 s in white water +25 , a clean crest or jump +50.
- The jump comes by itself, at most 0.6 s in the air for a crest and 1.0 s for the jetty. The nose turns little in the air.
- Rivals run on the same boat and the same rules: Szymek (98 % pace, clean lines, saves a boost for the end), Kamil on the jet ski (101 %, takes the gaps, now and then bungles a
  crest), Pan Zdzisiek's tub (97 %, wide white water: the one to follow). Over 40 m ahead of the player and unseen they ease up to 8 %; over 40 m behind they gain up to 6 %; none in the last 300 m.

## Facts it stands on

- The loop was laid out on `game/map/water.bin` and the old race's list of bridge piers (`game/data/boat_race.json`): 1,692 m, hairpins of 20 to 24 m, about 48 s a lap for a point boat at
  the values above; the lane's edge is 11 m or more from the middle at every pier except the one that splits it on purpose. Measured in a scratch script, not driven.
- Moored on the left quay and solid: Kaskadka (`river.gd` BARGE_STYLE), Barkas, Kalmar, Zanurzenie, Wirek (`shared.gd` BBC_BARGES: 1.5 m off the bank, their width out), the boats at the
  Syrenka steps (`river.gd` `_bs_boats`, about 16 m out). The course goes round all of them; the check asks the game's own physics for any hull inside the lane. The map's "Marina Warszawa" barge is gone (`river.gd` BARGE_GONE).
- `boat.gd` + `boat_race.gd` own the old race; `eye_view.gd` owns the lens; `main.gd` `_update_camera` turns the lens off while the old race is boating.
- `venues.gd` lets a scene place the camera itself (`view`) and keeps calls, offers and the helicopter away while `inside()` is true: the new race joins there, so `main.gd` gets
  one line. It was made for places off the map: the race itself must keep `ctx.focus_at` and the hidden car on the boat every frame, or streaming, crowds and sound stay at the start. Main goes on writing steering, gas and brake into the car, whose own process is off: the race reads them from there, so every control scheme works.
- The ground's water is flat; the old wake foam floats at a fixed height. From 3.5 m up that shows.
- `loadmemory` is at 800 of 800 MB: only the small activity script loads at launch, the rest on the first start.
- The National Stadium is 580 m away and more, past every tier's sight: no promise of it, unless a flat far skyline (one mesh) turns out cheap.
- Low sees 140 m through the lens, High 300 m (`tiers.gd` lens_sight); Low is capped at 30 fps.

## How it is built

| File | What |
| --- | --- |
| `tools/river_course.py` → `game/data/river_race.json` | control points → middle line every 4 m with left and right width, kinds of edge, marks, gaps, crests, ramp, grid; refuses a line that touches land, a pier or a moored boat |
| `game/scripts/river_race.gd` | the activity (kit, no call): DEV row, flag, start and end, HUD, card; joins `venues` as "river" |
| `game/scripts/river/river_sim.gd` | pure rules, no scene, 60 steps a second: boats, edges, bumps, boost, laps, places, rivals |
| `game/scripts/river/river_waves.gd` + `river_water.gdshader` | one height function for the hull and the picture; one opaque low-poly sheet round the camera that covers the flat river to the end of the view |
| `game/scripts/river/river_view.gd` | the camera |
| `game/scripts/river/river_models.gd`, `river_scene.gd` | boats, boom, boards, sprat, jetty, dredger, pontoon, sandbank, the low-view quay and crowd |
| `game/tools/check_river_race.gd` | the guard, step `riverrace` |

Camera: 8.2 m back, 3.6 m up, 10° down, lens 56°, 64° on boost; it looks 0.9 s ahead along the course (at most 16° off the way the boat goes), rolls 1.5° at most, follows the hull's height slowly so waves move the
boat and not the horizon.

Water: long low facets, two greys-greens and a sky tint at a flat angle, white only where it means something: crests, bow, wakes, along walls. Wakes are two tapering ribbons and a churned
middle on the sheet's own height, not floating strips. No new full-screen pass, no transparency stack.

Budget: at most 12 draw calls over the same view without the race; one mesh for each stretch of 100 to 150 m; crowd as two-frame figures in one mesh a stretch.

## The riverfront, stretch by stretch

The camera is 3.6 m over the water, the promenade 3 m, the plaza over 6 m. What stands back on the plaza is hidden: life comes to the railing and onto the water.

| Metres | The edge | What you know it by | What moves |
| --- | --- | --- | --- |
| 0-60 | railway bridge out, start pontoon | riveted girders, stone pier | starter's flag, train |
| 60-190 | Kaskadka (black), Barkas (white) at arm's length | neon words, bulbs, glass deckhouse | dancers and a DJ at the rail, bulbs swing |
| 190-330 | Syrenka steps, small boats, the bars | the Mermaid over the wall, red cabins, parasols | people sit on the steps, one runs from the spray |
| 330-470 | Dworzec Wodny, Kalmar's beach, the water tram | sand and loungers on a barge, tall station glass | loungers' owners lift their drinks |
| 470-560 | Most Świętokrzyski | cable fan, white pylon, dark underside | cyclists, phones over the railing |
| 560-700 | Zanurzenie, Schodki, Wirek, Pawilon 512 | the great steps full of people, lamps like sails | the steps stand up as the pack comes; a close pass soaks the front row |
| 700-860 | Kopernik, the planetarium | copper-brown blocks, the dome | the sprat turns on its rope |
| 860-1690 | boom, sandbank, wild Praga bank | willows, a fisherman who minds, boars, the dredger | crests, herons take off |

One mesh a stretch, two-frame figures, no lights. Quay wall: granite blocks, a waterline, ladders, rings, tyres; that wall fills a third of the picture and gets the most care.

## Parts

1. **The drive in grey** (Sol, about 1.5 agent-days): course, rules, rivals, waves, camera, HUD, sounds from the game's own set (engine, hull slap, echo under a bridge, crowd, boost); boom, boards
   and boats as plain blocks. Guard `riverrace`: five kinds of driver round both laps; nobody leaves the water or passes an edge, a pier or a boat at 52 m/s and 20 steps a second; full gas 2 to 3 s a lap
   slower than careful; a rival within 40 m for 65 % of the careful beginner's run; every place can be won and lost; every gap can be passed; the height the hull feels is the height drawn; at the sprat the
   city's focus is at the boat. Stop here if it is not fun in grey.
1b. **The look** (Astra models, about 1.5 agent-days, begun beside it on files of its own): four boats, sprat, boom, boards, jetty, dredger, water tram, sandbank, quay and crowd by the table above.
   One pull request with part 1. Then played by `play-tester` and `race-tester`, a clip to F.
2. **After F has seen it** (not built now): the start on the bank by the mission-start rule, story and card, medals, records and saves, the rest of the river (Poniatowski
   and its narrow arch, Podzamcze and the fountains), old race retired or kept: F decides.

## Not here

Stunt gestures, coins, crates, weapons, a boat garage, night and rain versions, a save, any change of the old race, any map data.

## Questions for F (default built meanwhile)

- After the try: does the new one replace the old in the story, or stand beside it? Default: beside it.

## What the critique changed (critic, 26 December)

Both hairpins are now sharp and going wide costs time, because with the first ones full gas still won. The course goes round five moored barges and the Syrenka boats the first one ran into, and closer to the
real edge. The open leg got four things to do in place of one. The riverfront got its table. The drive is proven in grey before the models. Sound came into part 1; medals, small penalties and the
moving dredger went out. The passing pack across the low boom, the tub's ramp and the crowd that reacts are the critic's ideas.
