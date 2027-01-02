# Eventful drives: the plan (F, 2026-12-22)

F: "we drive from A to B a lot; make something keep happening: random road works, an ambulance
flying past, police chasing someone, mopeds we knock over, people jumping aside, police stopping
people in the street. You should feel Warsaw."

Research and measurements: [docs/research/2026-12-22-eventful-drives.md](../research/2026-12-22-eventful-drives.md).
This plan picks and orders work from [chases-and-living-street.md](chases-and-living-street.md)
(phases 2, 4, 6) and [street-encounters.md](street-encounters.md), and adds the police pursuit, the
motorcade and the tram trouble. A Codex Sol review checked it against the code on 22 Dec (section 8).
**Status: F approved pack 1 in this order on 22 Dec. Steps 1 to 7 are built** (measured in section 5). Packs 2 and 3 wait for F.

**31 Dec:** Digs have twice the usual small-family weight, run into the evening and cycle through five finds. Compact manhole works follow the same rules but are switched off (`MANHOLE_SHARE`), because they misread from behind the car.
Drivers in minor and major crashes act out an argument as the player approaches, sometimes ending in a hug. Small scenes stay off the minimap.

## 1. F's list against the game today

| F asked for | Today | This plan |
| --- | --- | --- |
| Ambulance, fire engine | In the game, about once in five minutes on an avenue. Nothing is at the end of the run | Pack 2 gives it somewhere to arrive |
| Mopeds you knock over | E-scooters: in the game. Moped and motorbike riders: built, PR #1734, waiting for its phone test | Nothing to add first |
| People jumping aside | In the game for single walkers; a better leap is in #1734. Queues, cafés and stops ignore the car | Pack 2: groups scatter |
| Police stopping people | A taxi check on bigger roads, a breath test at night | Pack 1: on side streets too |
| Police chasing someone else | **Missing** | Pack 1 |
| Random road works | **Missing on the road.** One dug-up pavement a day in the whole city, and closures at the map's edge | Pack 1 beside the road, pack 2 in the lane |

## 2. Rules

1. On the player's way, 6-12 driving seconds ahead, created out of view (`route_ahead.gd`).
2. Understood in three seconds from above, with the sound off: the first cue is big and moves. No card, toast, icon or marker.
3. Nobody has to stop, and nothing pays for hitting or scaring people.
4. Avenues: something small every 40-60 moving seconds, something big every 90-120 s, one big thing at a time. Side streets: something small about every minute.
5. The same kind not twice in 5 minutes once it was seen. A missed one may come back.
6. The road stays passable. Nothing starts in a race, a chase of the player, a story scene or the first lesson, and a running event leaves when one of those begins.
7. Never on a delivery ring, a story entrance, a race start or a checkpoint.
8. Owners keep their own timers and ask each other (ADR-0021). No director.

## 3. Pack 1: the first set (about 15 agent-days, in this order)

| # | PR | Owner | Days |
| --- | --- | --- | --- |
| 1 | **Beat and memory.** Small moments get their own spacing; the shared slot stays for big ones only (today any active one blocks all). A "seen" memory per kind. `packs.gd` and `city_life.gd`'s staged moments join. A story-scene gate. The sample tool prints rate, quiet gap, repeats by kind and missed placements | `road_rules.gd`, `pacing.json`, `street_sample.sh` | 2 |
| 2 | **Side-street pilot: the parcel avalanche.** A courier turns with a tall bright stack, it topples, boxes roll to the gutter and you scatter them. At surveyed setbacks and forecourts on Hoża and Powiśle, because mapped footways are mostly under 3 m wide. Whole footprint checked against the road, parked cars and walkers; a walking gap stays open. Judged on phone-size pictures at 40 m before PR 3 starts | `crash_scenes.gd` schedules, new `pavement_scenes.gd` stages, `soft_things.gd` owns the boxes | 3 |
| 3 | **Two more on the same stage.** Two officers write up a scooter rider; the city guard clamps a car while its owner pleads | as PR 2 | 2 |
| 4 | **Cheap ones with actors we have.** An Elka stalls at green, a dog runs after a courier's bag, a shop queue splits when a second till opens | `road_life.gd`, `city_life.gd`, `crowds.gd` | 1.5 |
| 5 | **Pościg.** A dark Pasatini tears past with a patrol car behind it, lights and siren on, then both are gone. On the next bigger road ahead you may find the same car pulled over, the officer at its window: the taxi check's scene with another car. No reward and no card | `road_life.gd` (the ambulance's slot, so never both); a patrol from the police pool through `police.gd`, in a role that sees nothing and never turns on the player | 3 |
| 6 | **Roboty drogowe, beside the road.** A dig with cones, a small digger, one worker digging and three watching, in a new place each session. Off the driving lane | `crash_scenes.gd` places, `edge_roadworks.gd` parts, `soft_things.gd` cones | 2 |
| 7 | Measure again, play real deliveries, tune, phone benches | | 1.5 |

Why this order: side streets are where nothing happens at all, and PRs 1-2 are what every later event
stands on. If F wants the pursuit first, PR 5 can follow PR 1 directly.

## 4. Later packs

**Pack 2, the city's own stories (about 11 days).** Fire with an end: smoke from a window, the engine
arrives, a burnt kebab is carried out (1.5) · Kolumna rządowa: black cars with blue lamps push through,
inside a man with a kebab (1) · Awaria tramwaju: a tram stands, everyone gets out and walks along the
track (1.5) · queues, cafés and stops scatter (2) · a bus asks to be let out (0.8) · a sofa that won't fit
the gate (0.7) · **road works that take a lane** (3-4).

Lane works wait because only 3 of 8 cars got round a blocked avenue lane in the 21 Dec census. They
need the traffic owner's bypass fix and one shared "this lane is closed" contract for traffic, racers, the
arrow and job targets.

**Pack 3, the city changes (about 8 days).** A street really closed, with a detour (4) · a mass evening
bike ride (1.5) · umbrellas opening in rain (0.5) · a snowplough (1) · a Christmas tree longer than the car (0.6).

## 5. Done means

The same 14 drives before and after, one definition of a moment:

| Measure | Now | Pack 1 target |
| --- | --- | --- |
| Moments per moving minute, avenues by day | 0.8 | 1.5 |
| Moments per moving minute, Hoża and Powiśle | 0 and 0.5 | about 1 |
| Longest quiet stretch | 87-150 s | 60 s avenues, 90 s side streets |
| Same kind twice in 5 minutes | not measured | never |

**After step 1** (`tools/street_beat.py`, one definition for both sides; the same 14 drives). The "Now"
column above came from a count that left clubs and scooters out and let the walkers you scare in, so
the real start was lower on the avenues and higher on Hoża:

| Measure | Before | After step 1 |
| --- | --- | --- |
| Moments per moving minute, avenues at 11:00 and 22:00 | 0.65, 0.65 | 0.80, 1.00 |
| Hoża, Powiśle | 0.50, 0.50 | 0.50, 1.00 |
| Longest quiet stretch, avenues | 98-193 s | 105-168 s |
| Longest quiet stretch, side streets | 65-70 s | 50-69 s |
| Different kinds seen on the 14 drives | 9 | 13 |
| Staged and never seen | 12 of 44 | 9 of 54 |
| Same kind twice in 5 minutes | never | never |

What holds the rate down now is room, not spacing: most tries for a roadside scene find no stretch
with two lanes and no junction, 6-12 s ahead. Steps 2-6 bring kinds that need less road.

**After step 2** (the parcel avalanche; 11 drives on Hoża at 09:00, 11:00, 14:00, 16:00 and 19:00, on the
prebuilt city): Hoża 0.50 -> 0.64 moments a minute, no drive without one (2 of 11 before), longest quiet
120 -> 90 s; Powiśle stays at 1.00. It is not tied to surveyed setbacks: between the kerb and the mapped
footway there is mostly room for the 1.9 m strip, and trees are what limits it (a quarter to a half of
Hoża, Wilcza and Poznańska is free). A kind rests five minutes, so one kind adds at most one moment to a
short drive: the way to 1 a minute on Hoża is a second and third kind beside the kerb (steps 3 and 4).
Two things later scenes should copy: they wait until the driver has them in sight past the roofs
(`follow_camera.gd` `shows`), and a kind that finds no second lane hands its turn to one that needs none.

**After step 3** (the police stop a scooter rider, the city guard clamps a car; the same 11 Hoża drives):
Hoża 0.64 -> 1.00 moments a minute at every hour of the day, longest quiet 90 -> 59 s, no kind twice in a
drive; Marszałkowska 1.00 -> 1.20 on one drive of five minutes; Powiśle stays at 1.00. Only one kind is
searched for in a tick, so the worst search did not grow (1.31 ms). Hoża has no mapped parked cars, so
the clamp brings its own from the traffic pool, parked wholly on the pavement and in no lane.

**After step 4** (a dog takes a courier's bag, a second stall opens and the queue splits, an Elka stalls at a
green; the same 11 Hoża drives): Hoża 1.00 -> 1.09 moments a minute, longest quiet 60 s, no kind twice in a
drive; Powiśle stays at 1.00. On the avenues the pace did not rise: over 12 drives of four minutes each side,
Marszałkowska and Aleje Jerozolimskie had 56 moments before and 55 after. They already sit at the spacing's
limit, so new kinds replace old ones there, and what a driver gains is variety: the Elka was seen on every one
of the 12. Hoża and Powiśle never found a light for it, so it belongs to the avenues and the bigger junctions.
Two things later scenes should copy: something staged and never met holds the beat for up to 20 s, so let it
go once the player is past; and speech needs 30 s of driving first (a new player hears nobody).

**After step 5** (the police chase somebody else past the player): it shares the ambulance's timer and slot
(2 runs in 5), so it adds variety on the avenues, not pace. The police car is one of the pool's 8, sent only while 3 stay
free for the player's own chase. In the cloud the traffic script costs
+0.16 ms while a chase is on (0.97 -> 1.13); the A56 number is owed. How it works: [road-life.md](road-life.md), "Pościg".

**After step 6** (road works beside the road): variety, not pace. In 21 drives before and after it (44 minutes;
the bot has only a few different drives), the works came up by themselves twice, once on Hoża and once on
Marszałkowska. Moments a minute: Hoża 1.12 -> 1.08, Powiśle 1.0 -> 1.0, Marszałkowska 1.25 -> 1.0 (8 minutes, two
moments fewer; step 7 should look at it over more drives). Script: +0.11 ms on the cloud computer while the player
is next to it, +2 draw calls; the A56 number is owed. The scene is drawn 30 times a second, not 60, which cut a third.

**After step 7** (all of it measured together, then tuned; 30 drives a side on the prebuilt city, 100 minutes: ten
of four minutes on each avenue, five of two minutes on Hoża and on Powiśle, hours 9 to 22):

| Measure | Steps 1 to 6 | After step 7 | Target |
| --- | --- | --- | --- |
| Moments per moving minute, Aleje Jerozolimskie | 1.15 | 1.58 | 1.5 |
| Marszałkowska | 1.18 | 1.48 | 1.5 |
| Hoża, Powiśle | 1.00, 1.00 | 1.40, 1.00 | about 1 |
| Longest quiet stretch of a drive, Aleje and Marszałkowska (middle; worst) | 66 and 83 s; 87 s | 61 and 57 s; 87 s | 60 s |
| Longest quiet stretch, side streets (worst) | 75 s | 75 s | 90 s |
| Same kind twice in 5 minutes | never | never | never |

(A rate is good to about 0.1.) The drop on Marszałkowska after step 6 was noise: 1.23 before it and 1.18
after it over 40 minutes each. What kept the avenues quiet was mostly not the pauses:

- An Elka waiting at a red light held every other small moment for up to 70 s. It holds none now, and asks for room when the light turns.
- An ambulance or a fire engine often turned off before it reached the player. Its way must now run past the player (`road_life.passes`).
- Big scenes asked for 81 m of free road and most use 15-20 m (`crash_scenes.SPANS`).
- A scene placed ahead was cleared whenever the route was measured again. It stays while its place is still on the way or the new way isn't measured yet (`_off_route`).

Then the pauses in `pacing.json` came down by about an eighth for big moments and a quarter for small ones. The
worst quiet stretch is still over 60 s on some avenue drives: no room 6-12 s ahead, not spacing. Played by hand
(15 minutes with touches, a delivery and a friend's ride), jobs, reroutes and passing the scenes work, but two
stretches of about two minutes on the clock had no scene in view: partly slow driving, bumps and
queues, which the pauses don't count, and one scene lost to a missed turn.

The arithmetic: one moment a minute with a five-minute memory needs at least five kinds a side street can
host. Pack 1 gives Hoża seven (parcels, scooter stop, clamp, dog, queue, dig, Elka); if a third fail to
place, about 1 a minute is left.

The bot cannot prove the rest. Real deliveries with collisions, a reroute and a job starting mid-event
show that the road stays passable (`play-tester`). PRs 1, 2, 5 and 6 need the audit's GO (per-frame code).

### The filler: roof cargo (2027-01-01)

Every staged small scene needs a free stretch of kerb on the player's way, so bridges, one-lane streets and the run-up
to a junction could stay empty for minutes. `roof_cargo.gd` needs only a car: after `roof_quiet` moving seconds without
any moment, one of the town's own cars (or one put out past the readable distance) carries something absurd. It keeps
its own record, so a load never pushes back a staged scene; it only asks for `APART` seconds on either side. Measure
with `tools/street_sample.sh --roof=on` against the same call without it. By district: `tools/street_districts.sh`
(2 Jan 2027: while an unseen load held the street and a seen one counted as a scene, real scenes fell to 0.5 a minute).

## 6. Phone cost

- Draw calls, estimated: pursuit +0 (existing car pools), pavement scenes +1 (boxes), digs +1-2, only while in view.
- Script: living traffic already takes most of its allowance (about +0.2 ms on the A56 against +0.25 ms), so the pursuit is two cars with bounded speed in ordinary traffic motion, for a few seconds. A56 and iPhone 11 benches with each event forced on, before merge.

## 7. F's calls (defaults)

| Call | Default |
| --- | --- |
| What is built first | Pack 1 in the order above, after build 22 |
| How busy | One big thing every 90-120 s |
| Bumping the runaway | An ordinary bump, no reward |

## 8. What the review changed

- The pursuit was a race to a shared stop with a reward for ramming. Two race cars choose their own lanes and would not arrive together, the patrol's siren would slow the car it chases, and a bump does not catch a car. It is now a short drive-by with a separate ending.
- Lane-taking works moved from pack 1 to pack 2.
- The side-street scenes start as one pilot on surveyed spots instead of three placed anywhere.
- The first targets contradicted each other and needed more kinds than the pack had. PR 4 was added and the targets lowered.
- Pack 1 grew from 12 to 15 days.
