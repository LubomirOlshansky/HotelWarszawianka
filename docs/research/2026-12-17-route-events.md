# Research: live city events along the mission route (2026-12-17)

## Question
- Player problem: A-to-B mission legs are empty; the city should feel alive without a big cost.
- Today: route geometry from `target_route.gd` / `route_line.gd`; `chatter.gd`, `crash_scenes.gd` (hazards van), `ev_tow.gd`, Pędzik couriers, walker dive/bump (#1478), pacing in `game/data/pacing.json` via `Pacer`.
- Limits: 60 fps phone, draw-call budget, small car from above, never block the mission.
- Must decide: where, when, how often, which events, who owns it.

## What others do (evidence strength in brackets)
- Left 4 Dead director (Valve GDC 2009, primary): Build Up, Sustain Peak, Peak Fade, Relax (30-45 s); mobs every 90-180 s, ~75 % from behind by path distance; spawns out of sight; no back-to-back repeats. [high]
- GTA Online random events (community reverse-engineering): cooldown 20 min, trigger distance 400 m, at most 3 active, gated by time of day and vehicle. [medium]
- GTA V / RDR2: events shown as optional dots, repeat limits, some once-only. Spawn rules unpublished. [medium]
- Cyberpunk: 67 hand-placed minor activities that start on approach; idle cars deleted when unseen, which players read as a bug. [medium]
- The Division 2 (Game Developer 2019): NPCs spawned by an activity and despawned when it ends; hard part is out-of-sight spots; far faction fights wiped out before the player arrived. [medium-high]
- CCP open-city racing (Game Developer): fixed pool of ambient vehicles inside a simulation bubble, recycled by road. [medium-high]
- Spider-Man PS4 (one critic): side crimes become a chore after the first one or two. [low]
Not found: Crazy Taxi, Mafia, Driver, The Crew, Just Cause, Watch Dogs 2, mobile examples.

## What fits us (rules)
1. One live event per leg, then a pause (45-90 s, or a minimum route distance).
2. Place it on the route 150-400 m ahead by path distance, off screen; wake it within about 100 m; drop it once passed by 100 m.
3. Never block the goal: no timer, no modal, no forced stop; optional detour or a pure show.
4. Fixed pool (6-10 actors), counted against the draw-call budget; skip when over budget or in a chase, race or story scene.
5. Weighted by district and hour; never the same type twice in a row.
Reuse what is built: crash-scene van and hazards, walkers diving, Pędzik courier, EV tow, tram incident, street-seller, radio host line.

## Recommendation
A small `route_life` director reading the route polyline, a data table of events, `Pacer` timings. See the plan.
