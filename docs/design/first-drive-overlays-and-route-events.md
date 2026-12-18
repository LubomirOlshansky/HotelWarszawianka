# Plan: first-drive control overlays + route-side live events (F, 17 Dec)

Research: docs/research/2026-12-17-control-overlays.md and 2026-12-17-route-events.md.
Mock-ups (not in the repo): /mnt/project-files/first-drive-overlays/ (sheet.jpg, png, html/gen.py).
The bug "no next mission after the first kebab delivery" is owned by the release thread, not here.

## Part 1: control overlays (about 4 agent days)
- Three steps: GAS, BRAKE, reverse (hold BRAKE standing still; label flips to COFA, fill ring, dotted arrow behind the car). Keys/pad swap by `input_id`.
- Look: Night ticket card (kicker STEROWANIE n/3, step bar, Pixelify title <= 2 words, one Plex line <= 5 words), dashed neon ring and finger glyph over the REAL control, 50 % dim with a hole. Draw Plex through Labels (white-blocks gotcha, PR #1601).
- Behaviour: stays until the player does the step or taps DALEJ; pedal touches pass through; POMIŃ WSKAZÓWKI kept; one overlay at a time; asks the message director (`decide("hint", INFO)`); registers its rect in `hud._taken`.
- Plugs into: `hud.coach` family and `first10.gd` cue ticks (owner per extending.md), words in tips.json `hints`, kit `UiKit.draw_ticket_v3`. Guard: `check_hud` (rects, pass-through), `check_first10` (step order, dismissal), `check_ui_kit`.
- Phone-only risks: pedal touch pass-through, thumb occlusion, readability on A56 (phone row).

## Part 2: route-side live events (about 6 agent days, after Part 1)
- Owner: new `route_life.gd` (row in city-ai.md), reads the route from `target_route.gd`; timings in pacing.json via `Pacer`; events in `game/data/route_events.json`.
- Rules: see the research brief (one per leg, 150-400 m ahead out of sight, wake at 100 m, drop at 100 m past, no goal block, pool 6-10, no repeat).
- First catalogue (all reuse existing scenes): hazards van parked on route, walker group crossing at a zebra, Pędzik courier cutting in, tram incident, kebab-seller waving, radio host line. Phase 2: street challenges.
- Budget: counts as pooled actors under the Performance budgets; per-frame cost only a distance check once a second. Needs bench before/after and audit GO.

## Order and gates
1. F picks the look (mock-ups) and whether Part 2 follows. 2. Part 1 build by Codex Sol in a worktree, Opus verifies, shots, phone row. 3. Part 2 plan critique by Sol, then build.
