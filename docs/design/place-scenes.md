# Place scenes: the reels' small scenes, happening in the city (plan, 2026-12-23)

F, 23 Dec: bring the small scenes we make for the reels into the city; the player drives up and they
happen. Start with the reel places, then the whole city. Winter and summer may differ a little. Use them in
quests later. It costs a lot of usage, so do it bit by bit.

Research and measurements: [docs/research/2026-12-23-place-scenes.md](../research/2026-12-23-place-scenes.md).
**Status: plan, reviewed once (section 15), F picked "Start with Karowa" (steps 0 and 1) on 23 Dec 2026; steps 2 to 6 wait for F.** For builds after 23.

## 1. The idea in five lines

1. A small scene is a short clip written as data: who stands where, who walks which way, at which second. The reel files already use this language.
2. The game plays a clip when the player comes near. A new reel plays the same clips on its own clock, so a place made for a reel brings its scenes to the city.
3. In the game a clip has three parts: a **loop** that is always there, one **surprise** that waits until the player can see it, and a **rest** after it.
4. People get out of the car's way, light things fly, nobody is hurt.
5. A quest can borrow a scene: put it on, hold it, let the surprise go.

## 2. What the game must do differently from the reel

| In the reel | In the game | Why |
| --- | --- | --- |
| 108 figures at once | 6 to 14 figures a scene, at most 2 scenes | the whole reel cast costs about 0.6 ms on a desktop CPU, several times that on a phone |
| Cars, buses and vans follow the file | never: traffic owns the road. A parked van may stand off the road | they would drive through the player and the traffic |
| One loop of 24 s for the whole frame | each scene has its own short clip | Karowa's figures are timed for one long loop: ten best men are on their way at once, and the balloons' last part is the reel resetting itself |
| The clock decides | the driver's eyes decide | at 50 km/h a scene is on screen 5 to 7 s |
| Seen from 150 to 300 m up | the driving view is 80 m tall | a person is larger, but a roof can hide the whole scene |
| People may stand anywhere | off the footways | the city's walkers would walk through the bride |
| Bridge light, windows, neon, river | not part of this plan | those are shaders and lamps with their own owners |

## 3. The file

`game/data/place_scenes/NAME.json`. It keeps the words of the reel file (`roads`, `movers`, `cast`, `keys`, `paint`,
`shape`) inside each scene, in the scene's own seconds:

```json
{"wedding": {
  "at": [-318, -905], "r": 6, "look": [-318, 1.5, -905], "level": "same", "kind": "wedding_photo",
  "loop": 6, "surprise": 7, "rest": {"freeze": true},
  "hours": [9, 20], "light": "day", "dry": true,
  "cast": [{"id": "bride", "mesh": "bride", "react": "hop", "escape": [1.5, 0.5], "keys": []}],
  "movers": [], "roads": {},
  "sound": "crowd_ooh", "lines": "wedding_photo"
}}
```

- `loop` closes on itself. `surprise` starts where the loop starts and is played once. `rest` freezes or loops. **What there is to see comes within 2 s of the surprise's start.**
- `look` is the point the player must be able to see, with its height above the ground. `level` is `same` (a driver under the bridge does not set off the scene on it) or `any` (washing, a roof).
- `kind` is what the player remembers. Two weddings in different places are one kind.
- `light: day` follows the sun, so a December wedding ends at dusk. `months` is optional. No separate winter version is required.
- One copy of each mover. `escape` is one free spot per person, in metres from where they stand.
- `spots` (step 6): more places for the same scene, `[x, z, heading, paint]`, checked by hand.
- In a reel file: `"use": [{"scene": "rynek/parcel", "start": 4}]` plays the clip on the reel's clock. Karowa's finished reel is left as it is; its scenes get their own short clips. From Rynek on, small scenes are written once.
- Refused by the check: a moving car, van or bus; anybody within 1.1 m of a footway's edge, on a carriageway, a tram's way, a delivery ring, a story entrance or a race route; a way through a fence or wall (the Karowa thread is writing that check now); more than 14 figures.

## 4. The code

| File | What | In the store build |
| --- | --- | --- |
| `scene_cast.gd` (new, moved out of `still_reel.gd`) | reads roads, movers and keys; where everybody is at second `t`; faults | yes |
| `scene_props.gd` (new, moved out) | bride, photographer, balloons, piano, sheets, in mesh families of four shapes, as `stage_props.gd` does | yes |
| `place_scenes.gd` (new, the owner) | near and far, the clip's clock, the surprise, reactions, memory, the quest's calls | yes |
| `still_reel.gd` | the reel's clock, copies, high-detail cars; now uses `scene_cast.gd` | no |

Karowa's reel must come out the same after the move: `figures(t)` equal at 50 seconds of the loop, before and after.

**One scene's life**

| State | When |
| --- | --- |
| Asleep | more than 220 m away: one distance a second for each place |
| Loop | nearer than 220 m, hours, light and weather fit, nothing hushes it. It appears only out of the player's view, and until then it waits |
| Surprise | `look` has been on screen and clear of roofs for 0.6 s, will stay on screen at least 3 s more at this speed, and the street's beat gave it the turn |
| Rest | until out of view |
| Gone | out of view and more than 260 m away. A race, chase or story scene stops new starts; what is in view stays and only loops |

Rain that starts during a dry scene: it plays on, and does not come back until it is dry. From the helicopter: the loop only.

**Playing it.** The pilot computes the poses live, 15 times a second, as the city's guests are moved today, with ground
heights looked up once. 12 figures cost about 0.05 ms a time on the cloud CPU. Computing a clip once and only
copying it afterwards is far cheaper still, but makes pausing and stepping aside harder; it is built only if the A56 asks for it.

**Drawing.** Ordinary people use the walkers' mesh family, which has the leap, with their poses written through
`pedestrians.gd` `pose_alpha` (the reel's plain numbers mean other poses there). Each special figure and each
family of four things is one more draw call: +2 to +4 near a scene, 0 otherwise. No shadows. Boars stay `dziki.gd`'s.

## 5. The surprise and the street's beat

- The loop is ordinary life, like the guests at Norblin. It asks nobody and is not counted.
- The surprise is a small street moment. `place_scenes.gd` joins `Rules.introduce` and keeps a `Recency`. On the way in it books its turn with `prepare_site`, and takes it with `may_activate`, as `crash_scenes.gd` does. It lets the booking go when the player turns away. So it never plays on top of a parcel avalanche or a police stop, and the same kind rests 5 minutes everywhere.
- **One surprise a visit.** The beat rests a place of 350 m for 3 minutes, and that is right here too: the other scenes of the place loop.
- The beat's own test of what was seen refuses anything over 3 m above the car. Raised scenes are judged by `look`: on screen and clear of roofs, with `level` deciding about height.
- No turn: the loop goes on. **Measured:** the pilot must give a surprise on at least every second drive past; if not, the fixed place goes first and the roaming events wait, a rule to agree with the street-events owner.
- **Fresh:** a place with 3 or more scenes shows 2 at a time. A shuffled deck deals them, unseen ones first, and deals again only after the player has been away for 3 minutes. A surprise that was seen does not repeat at that place in the same game day (48 minutes). Colours change with the deal.
- The memory lasts for the session. Nothing is saved.
- Hushed (no start, no surprise): a chase, a race, the first lesson, a story scene. An ordinary delivery hushes nothing.
- One short sound at the surprise's start, because it turns the eye. No card, toast, icon, marker or reward. Lines are few and go through the bubbles' shared budget.

## 6. When the car comes in

| What | Answer | Made of |
| --- | --- | --- |
| A person, car or horn close | the clip's clock stops, they leap to their `escape` spot, wait until the car is 8 m away, walk back, and the clip goes on | the leap pose; the spots are checked like the scene itself, so nobody lands behind a parapet |
| The bride, the photographer, a dog | a hop to the same kind of spot | moved whole: their meshes have no leap |
| Something light: a parcel, a chair, a hat | flies off | `loose_boxes.gd` when its pile is free, otherwise it hops aside |
| Balloons, a kite | let go and rise | a clip of their own |
| Something heavy: the piano, a ladder lift, a stall | stops the car | a plain collision box, or a place no car can reach |
| 3 or more people had to leap, or something flew | the scene is spoiled: people stand and complain once, no surprise | whole again the next time the player comes |

Nobody is hit, nothing is paid, no respect is lost or won. The car test runs 10 times a second, only for the
scene within 25 m of the car.

## 7. Quests

`hold(id, phase)` puts a scene on and keeps it in a phase, `cue(id)` lets the surprise go, `release(id)` gives
it back to the city, `figure(id, name)` says where somebody stands (for a camera or a bubble), and `phase(id)`
says where it is. A held scene ignores hours, deck and beat, and its place gets no other scene. A quest may leave
out figures, for example a couple that is still in the car. The quest owns its clock, story and rewards.

The wedding photographer quest is another thread. Its first version uses its own couple and does not wait for this.
What it would use later (its own thread builds it with its own figures first), so the format leaves room for it from step 1:

- **Named phases.** Besides `loop`, `surprise` and `rest`, a quest's scene may list its own phases with their seconds, in an order the quest reads and drives.
- **A photo stop**: the couple walk from the player's car to a spot, loop three phases (ready about 3 s, the moment 1.5 s, something goes wrong 1.5 s), react to a click, walk back. The way from the car is given at run time, not in the file. Street scenes are hushed within about 40 m.
- **A wedding gate on Podwale**: neighbours hold a rope across the street, phases `blocked` and `open`. This one stands on the carriageway, so it is allowed only while a quest holds it, and traffic needs its own answer there.

## 8. Who owns what

| Area | Owner |
| --- | --- |
| Events on the player's way, at a spot found while driving | `crash_scenes.gd`, `pavement_scenes.gd`, `road_life.gd` (eventful drives, steps 4 to 7) |
| Scenes at a fixed place written in a file | `place_scenes.gd` (this plan) |
| Guests, queues, strollers and skaters of a place | `crowds.gd`, `city_life.gd` and the place's own `*_life.gd`, as today |
| Reel frames, the camera, the reel's cars | the reel threads |
| The beat | `road_rules.gd` and `pacing.json`, unchanged |

## 9. The list of scenes

**Go** = people and things, fits this plan. **Later** = good, but needs lamps, windows, water or steam, so another
owner. **Reel** = stays in the video: traffic in formation, or it only works from high above. **Exists** = the city has it.

| Place | Go | Later | Reel or exists |
| --- | --- | --- | --- |
| Karowa | wedding photo and balloons that get away; tour group with a yellow umbrella; piano on the ladder lift; washing on the balconies, the last sheet red; kite on the roof; dog circling its owner; best man running late | sprinkler with a rainbow | red car, red and white vans (reel); boars (exists); joggers (clubs exist); palace guard (check whether it stands in the game already) |
| Plac Trzech Krzyży | couple leaves the church, parasols open in a wave; two workers push a rail of coral dresses; three banners unroll | gardener's hose | six cyclists by colour, three open cars (reel) |
| Rynek | golden parcel stands up and walks off; parent pulls three sledges (winter); two stalls open their hatches | chimneys, steam | skaters and horse cab (exist, PR #1947) |
| Hotel Warszawa | red carpet and a porter with a blue pile of luggage; dog walker with ten dogs; window cleaners go down one floor; pigeons on the roof | blinds | bus with luggage (reel) |
| MDM | sellers and café guests as in PR #1945 | neon volleyball, lamps, café lights | orange car (reel) |
| Norblin | cart of red crates goes in full and comes back empty; office chairs roll into the shade; pigeon keeper with a flag | none | tram, spoon lorry, five couriers (reel) |
| Wileński | twenty scouts form pairs; orchestra with cases; school class becomes a line; balloon seller loses a bunch and three workers run after it | none | bicycle school (reel first, later a club) |
| St Florian | washing on the balconies; pigeons leave the towers when the bells ring | blinds, bird shadow on the wall | cyclists, tram (reel). No jokes here |
| Most Świętokrzyski | campfires with people on the beach | bridge light, windows, wake | bus (reel) |
| Rondo Radosława | none | windows, tower lamps | pairs of buses, trams and bicycles (reel) |
| Plac Krasińskich | none. Nothing funny, nothing that performs | 1 August, 17:00: everyone stands still. Its own small plan, only if F wants it | flags (reel) |

About 27 scenes to go, before step 0 drops the ones no driver can see. They need six kinds of motion: groups on a
path, cloth in the wind, somebody carrying something, a rising bunch, a lift, a flock. The format has all but the flock
and the opening parasols.

## 10. Steps

One pull request and one fresh thread each. Every step leaves something finished; F can stop after any of them.

| # | Step | Model | Agent-days | Done when |
| --- | --- | --- | --- | --- |
| 0 | **Can the driver see it?** For the 27 scenes: from how many metres of street the spot is on screen and clear of roofs, and whether there is room off the footways. A scene without both moves or is dropped | Opus | 0.5 | the list in section 9 has a yes or no in every row |
| 1 | **Karowa pilot, two scenes**: the wedding (the hard one: bride, balloons, photographer, bridge) and one on the ground that step 0 likes. The shared reader, the owner, reactions, beat | Opus | 4 | plays in the real game; surprise on every second drive past; A56 number; a 20 s driving clip for F |
| | **F looks at the clip. Go on, change or stop** | | | |
| 2 | **Rynek and Norblin**, 3 scenes each, written once for reel and game; how to write a scene goes into the still-reel skill | Opus | 2 | as 1, and no kind twice in 5 minutes |
| 3 | **Trzech Krzyży and Wileński**, 3 to 4 each | Sonnet, Opus checks the look | 2 | as 1 |
| 4 | **The rest of Karowa, Hotel Warszawa, St Florian, Świętokrzyski**, and the flock | Sonnet, Opus for the flock | 2 | as 1 |
| 5 | **The quest's calls**, when the wedding quest needs them | Opus | 0.5 | the quest holds and frees a wedding |
| 6 | **City-wide, first 30 spots**: the 8 scenes that travel best (tour group, dog and owner, dress rail, balloon seller, movers with a piano, washing, luggage, class in a line) at hand-checked spots away from the reel places | Opus picks, Sonnet fills in | 3 | half of the 5-minute test drives meet at least one |

14 agent-days in all, 4.5 before F's decision. After step 2 a new reel place brings its own scenes: half a day more.

**Before step 0:** PR #1904 (Karowa's bridge, which moves the ground the wedding stands on) and the open pull requests of
the other reel places. **Before step 1:** also #1881 (the triangles) and #1960 (the reel rig).

## 11. The phone

Limit: +0.25 ms on the A56, scenes on against off in one build (`--place-scenes=1` and `=0`), day, standing at Karowa and driving past.

| Part | Expected | Basis |
| --- | --- | --- |
| Two scenes' poses at 15 Hz | about 0.02 ms a frame on the cloud CPU; perhaps 0.1 ms on the A56 | the pose cost was measured without ground heights; the phone's share is a guess |
| Choosing, visibility, beat, car test | about 0.05 ms | a guess from the street events (+0.11 ms with everything) |
| Drawing | +2 to +4 draw calls near a scene | counted |

This leaves little room, and the street events use part of the same allowance. Over the limit: first the clips are computed
once and played back (0.00015 ms a copy, measured without drawing), then scenes run on High and above only. `tiers.gd` gets the row.

## 12. Checks

- `check_place_scenes` (new, in `verify.sh`): every file reads; the loop closes and the surprise starts from it; nobody and no escape spot on a footway, road, track, ring, route or through a wall; no moving vehicles; at most 14 figures; every kind and line exists.
- **Seen from the road** (step 0's tool): the metres of drivable street from which `look` is on screen in the default 80 m view and clear of roofs. Under 40 m the scene moves or is dropped.
- `tools/street_beat.py` on the same 14 drives: events per minute do not fall, no kind twice in 5 minutes.
- `play-tester`: drive up, watch; drive through the people; honk; leave and come back; arrive in a chase; arrive on a delivery; fly over.

## 13. What can go wrong

| Risk | What we do |
| --- | --- |
| Roofs hide the scene from the driving camera | step 0 comes before any building; the surprise waits until it is seen |
| The player drives past too fast | the loop alone must be worth a look; the surprise shows its point within 2 s |
| The street's beat leaves no turn | measured in the pilot, with a rule ready (section 5) |
| It looks like a puppet show the second time | two scenes of three or more, no repeat in a game day, colours change |
| Usage | the stop after step 1; Sonnet for filling in; one clip serves reel and game |
| A place is rebuilt and the coordinates go stale | heights are read from the map; the wall, road and footway checks fail on the map change, not in a build |

## 14. F's calls (defaults)

| Call | Default |
| --- | --- |
| Where to start | the sight test, then Karowa with two scenes |
| Reward for watching or photographing a scene | none; the photo quest is where photos pay |
| Krasińskich | no scenes |

## 15. What the review changed

A second Claude (Opus) read the plan against the code on 23 Dec; its main findings were checked again before they went in.

- The first version cut the reel's one long loop into parts. Karowa's timing cannot be cut that way, so a scene is now its own short clip, and new reels use the clips.
- The wedding and the tour group stood on a mapped footway of the viaduct (0.6 and 0.2 m from its middle). Scenes now keep off footways.
- The surprise asked for a turn in the beat only at the last moment, and all pilot scenes lie within the 350 m that rests after a moment. It now books ahead, one surprise a visit, and the pilot measures how often it plays.
- The "was it seen" test refused roofs and balconies. Scenes have a point to look at, with a height.
- The people's leap and the mesh families work differently from what the plan said; draw calls went from +2 to +2 to +4.
- Playing back prepared clips left the pilot: more code than the first step needs.
- The sight test became a step of its own, the pilot shrank to two scenes, and the days grew from 11 to 14.
