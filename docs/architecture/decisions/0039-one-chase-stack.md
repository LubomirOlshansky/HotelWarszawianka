# ADR-0039: Every chasing or racing AI car drives one chase stack, with bounded help read from data

- Status: proposed (lands with #1551)
- Date: 2026-12-12
- PRs: #1551 (the plan; PR C2 builds the stack)
- Area: city
- Owner: docs/design/chases-and-living-street.md; game/scripts/race_session.gd, chase_target.gd and chase_policy.gd (new, PR C2), game/data/chase_profiles.json, game/data/chase_courses.json
- Guards: check_race_planner, check_police, check_rivals, check_race_bench (verify steps of the same names); PR C3/C4 add the chase bench marks (unjustified U-turns 0, visible ghosting 0, stuck < 2 %)

## Context
F (2026-12-12) asked for chases with the police, rivals and quest cars that are fun and fair:
tied to the player's car, not stuck in jams, cutting corners, no silly U-turns, and many more
races across Warsaw. Two gpt-6.3-astra reads of main 42a1674 found the racer stack
(RaceSession, RacePlanner, RaceLine, traffic.gd's racer driver, ladder.gd profiles; city-ai.md
section 3) already drives police chasers, rivals, the club pack, Kebabulo and crazy drivers, but:
`RaceSession.retarget` drops every racer's plan and turn-back memory when the player's street end
moves (race_session.gd:466-488, traffic.gd:1872-1890), the main cause of U-turns; police route
from the live player position while unseen; races carry a strong gap boost (to x1.6 at 2.5 s,
42 m/s) while police have none; and every new quest race wires its own session code
(tajny_klient.gd). city-ai.md still said "no rubber band", which the code no longer matched.

## Decision
- Every road-graph car that competes with or pursues the player (police chasers, rivals, street
  races, quest chases, crazy drivers) drives through `RaceSession` and one shared policy
  (`chase_policy.gd`, pure, profiles injected) with a target tracker (`chase_target.gd`: the
  target's road trail, last seen point, predicted exits) owned by one pursuit, never global.
  Town traffic, buses and trams are not part of it. No private pursuit or race driver in an
  activity, no second planner.
- Planning runs through one graph-scoped service with one per-frame budget shared by police,
  races and quests. Starting a chase and updating its objective are separate operations; an
  update keeps the committed route prefix, and an objective identity decides when distance
  tables can be reused.
- A chaser routes from what it has seen, never from the live player position while it has no
  sight. A retarget keeps each racer's committed route prefix and blocked-road memory.
- All assistance (race catch-up, police pace, recovery timings) is read from
  `game/data/chase_profiles.json`, bounded, never extra grip or braking, never stacked with
  nitro or slipstream, faded before a race's last 15 %. The current hardcore race band stays as
  the profile `race_legacy` until F chooses.
- No on-screen teleport of a competing car and no competitive progress from a reposition; a new
  police car may enter from a side street ahead after a radio line.
- AI shortcuts only through proved links (race_cuts, tools/race_links.py), never where people walk.
- A new race is a `game/data/chase_courses.json` record (start, via gates, finish, drivers,
  shortcuts, police, loss outcome) plus its activity's words and pay; no driving code.

### Update (C6a)

A racing or chasing car locks its chosen junction movement on approach and keeps it until its
whole body clears. A proved hard failure can release the movement early, and an occupied connector
keeps its geometry until the car clears or physically retreats. LaneMoves releases any lane
claim at connector entry while the connector takes over the car's pose.

## Consequences
- The chase PRs of the plan (phases 3, 5 and 6) build to this; `tajny_klient.gd`, `rivals.gd`, `street_meet.gd`,
  `police.gd` and `crazy_route.gd` move onto the shared policy over time.
- Tuning moves out of constants into one data file; `Ladder` stays the public lookup for rival
  ids, names, classes and progression.
- A slower player car (handling PR 3) lands only with the rivals' launch curves through one
  shared acceleration function, measured on the real-car bench.

## Revisit when
The bot bench (PR C4) shows bounded help cannot keep races tense, or the phone budget for chase
planning (under 2 ms p95 script in a busy chase) cannot be met with shared planning.

## History
- 2026-12-12: written with the plan (Opus, from two gpt-6.3-astra analyses); narrowed after the
  Astra plan critique (scope, shared planning budget, start vs update, per-pursuit knowledge).
