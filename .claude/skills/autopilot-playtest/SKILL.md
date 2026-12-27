---
name: autopilot-playtest
description: Playtests Around Warsaw with Autopilot (an AI player in the Godot editor, Mac only) by the plan in docs/PLAYTEST.md and turns findings into PT-n bug log rows and fix threads. Use when asked to playtest, explore for bugs, find stuck spots, re-run a plan row after a fix, or "use Autopilot".
---

# Playtesting Around Warsaw with Autopilot

Autopilot (github.com/ramenvr/autopilot, Apache-2.0, plugin in `game/addons/autopilot/`) plays
the game in the Godot editor. Its own `autopilot` skill (installed by `autopilot connect claude`
into `~/.claude/skills/autopilot/`) is how to drive its MCP tools: `start_run`, read the
INSTRUCTIONS.md it names, `wait`, `report`, and frames only through the `frame-describer`
subagent. Follow that skill for the tools; this one says what to test, the project's rules, and
what happens with the results.

**Two things are called "autopilot".** This skill is the Aura plugin on the Mac (F says
"Autopilot Aura"). The game's own `--autopilot` flag is a scripted driver for missions, races and
jobs in headless checks (verify-game skill); it runs in the cloud and needs no Mac.

## The rules (F, 2026-11-24; lessons of the first weeks: reference.md)

1. **One row = one short verify or goal**, started at its own start flags (below), with a
   verdict read from the game's state. No 15-minute chains. Kinds: verify, goal, test, explore.
2. **Driving routes go headless, in the cloud**: streets, bridges, tunnels, "is there a car
   route" are `check_lane_drive`, `check_drive --debug=X,Z`, `check_playtest_route` and
   `check_stuck_spots` lines (minutes, no Mac, no cost). Autopilot drives only the few hundred
   metres a row needs. It is good at a place and a symptom, bad at saying why and at long drives.
3. A finding is a place (`--at=`, street, place on the road, side offset) plus frames. A cloud
   fix thread proves the cause headless.

| Question | Tool |
| --- | --- |
| Does a card, button, call, quest beat, menu, hint work; is a label cut off at 1266x585 | **Autopilot** verify/test |
| Can a race, boat race, drag or delivery be won or finished | **Autopilot** goal, from its start flag |
| The helicopter: take-off, landings, roofs | **Autopilot** goal (headless can't fly the HUD) |
| A street, bridge, tunnel, ramp: stops, kerbs, heights | **headless** lines; Autopilot only to film a spot a line found |
| Is there a road route from A to B | **headless** `playtest_route` / lane graph |
| A spot Autopilot flagged | **headless** repro in a fix thread, never a second Mac pass |

Setup (once per Mac, the user does the account steps; Aura as decision model, run sharing off):
reference.md section 0. Aura billing, the account checklist (Training Data on, Disable Premium
Models) and what HTTP 402 NO_CREDITS means: reference.md section 0b.

## 1. Before every run

- **One Autopilot session on the Mac at a time.** `tools/autopilot.sh on <thread name>` writes
  the lock `build/autopilot.lock` and refuses while another owner holds it with a Godot
  running; `status` names the owner. If another `godot` runs (bench, shots, export), report
  "Mac busy" and stop. When done: `tools/autopilot.sh off`, close the editor, restore the run
  args, tell the coordinator "the Mac is free". Never overlap with exports or benches.
- **Run on the latest main.** The plugin and its autoload are off in git: leave
  `[autopilot] project_id` and the plugin out of commits.
- `[editor] run/main_run_args` always has `--nosave`, then `--prebuilt`, then the row's start
  flags; restore the line before committing.
- **Start at the row**: `--ride=N`, `--kebab=N`, `--race=N` (1 Seba .. 6 Bartek), `--boat-race`,
  `--meet=`, `--police=N`, `--heli`, `--garage`, call flags, `--at=X,Z --heading=H`,
  `--no-traffic`, `--time=night` (see `game/scripts/dev_flags.gd`). `--ride`, `--kebab`,
  `--race` skip the title and the guide; a row about the guide runs with no start flag.
  Name every start flag and teleport in the report.
- Pick the next row of docs/TEST_BACKLOG.md, then docs/PLAYTEST.md "The test plan".
- **Cost:** only the decision model counts on the user's Aura Indie plan (free Auto Mode with
  Training Data on; $15 premium credit; reference.md 0b). One row at a time; ask before more
  than three rows or a run over 15 minutes. After the first runs of a day read the Aura usage
  page. On HTTP 402 NO_CREDITS stop and report it; never buy credit.
- **Fresh worktree.** The Mac checkout is often far behind main: run from a clean worktree of
  origin/main, `--nosave --prebuilt`, one 360 s episode at a time (chain with `restart=False`).

## 2. The harness

Start from `tools/autopilot/road_harness.py` (its README): road driving on the lane graph, the
stuck rule, back to the road, card buttons by label, the trace events. A row adds only its plan,
reads and `row_status`. Never steer straight at the arrow (PT-60).

Rules that cost a run each to learn (full list and the trace events: reference.md section 2):
- **A verdict reads the game's state**, never a stage name (a ride's `Result` is also the
  cancelled card). **Buttons by label, never by index.** Rings are small (7 m, `arrive_m = 4`).
- **Traffic bumps are not bugs**: `--no-traffic` settles it.
- **Phone shape**: root window content scale 1266x585. **Keep the Mac awake.**
- **Episodes** cap at 360 s of play; a longer row is more episodes (`restart=False`). Keep a row
  under 90 s of play after the title. **Frames**: run frame-describer on every off-lane stop
  before `report`. Don't change project files during a run.

## 3. After the run

1. **Take the PT id from the register first**: the highest in
   `/mnt/project-files/autopilot/bug-log.md`, main's docs/PLAYTEST.md *and* every open PR that
   touches PLAYTEST.md. Write it into bug-log.md at once, then the row.
2. Add each finding to docs/PLAYTEST.md "The bug log" as `PT-<n>`, status `suspect`, with the
   place, `--at=x,z`, heading, side offset, what happens, run id and start flags. Frames go to
   `shots/autopilot/<run>/` (gitignored). Mirror the short line into bug-log.md.
3. **Sort by who can tell, not by guessing the cause.** *Harness-only* (closed in the report, no
   PT id): car 10+ m off the road, a traffic bump, a key sent without `physical_keycode`, a wait
   frozen under the pause, a verdict from the wrong state. *Everything a player could do*: send
   it to the coordinator at once with the PT id, `--at=`, heading, offset, speed; a cloud fix
   thread reproduces it headless, no second Mac pass. Never call a stop "the harness line"
   unless a kerb-lane line clears it too (PT-40).
4. Update the plan row's "Last run" and "Result", and tick the TEST_BACKLOG line.
5. Never fix in the playtest thread. Harness fixes go to `tools/autopilot/` in their own PR; game
   fixes to fix threads (prove the cause, fix, add the spot to `check_stuck_spots.gd` or
   `check_hud`, set `fixed (PR)`; the next run sets `verified` or reopens it).

**Report each row as**: pass / fail; start flags; timings; events with x, z, street, place,
side_m; one frame line per stop worth a fix thread; harness faults; the run folder.

## 4. Scheduling hunts

- **Autopilot never gates a merge** (F, 2026-11-08): a PR merges on green CI; Autopilot plays it
  from main in the next hunt.
- Hunts run in a Remote Control session on the Mac, started only by F's own message ("start" or
  after a merge train), not on a timer. Re-run an area's rows when its geometry changes.
- The coordinator keeps the Mac queue and hands the Mac on when the last thread says it is free.

Row recipes (settings, loader, guide, calls, ride, kebab, race) and gotchas: reference.md.
