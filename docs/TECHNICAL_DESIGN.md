# Around Warsaw: technical design

One page that says how the game is built today, what architecture work has been done, and where
the details live. Written 2026-12-03 on main `522f03cd`, after reading every architecture plan and
audit in the repo and checking the claims against the code. The work still to do is one list:
[TECH_BACKLOG.md](TECH_BACKLOG.md).

This page is the entry point. The files in `docs/architecture/` stay the reference per area
(`systems.md` lists every script; `extending.md` says where a change plugs in).

## 1. Summary

- **The architecture is sound and guarded.** One scene, one composition root (`main.gd`), no
  globals, rules kept apart from nodes, 172 check scripts, 254 verify steps, and a checker
  (`tools/check_architecture.py`) that fails a pull request which breaks a boundary.
- **Six rounds of architecture work are done** (section 4): the safety net, the activity kit, the
  wiring out of `main.gd`, the city objects system, the night system, and the audit of
  2026-11-30 (waves 1 and 2).
- **The weak points are not in the design, they are at the edges**: what only a phone can show is
  far behind (367 lines in `docs/PHONE-CHECK.md`, the last build named there is build 11 of
  2026-11-15), heights of bridges and tunnels are a grid plus patches, and the save can be written
  by any script (110 places).
- **Several finished features wait for a look on the phone before they become the default**: the
  new walls and fences look, the house types' benches, the night plan's benches.

## 2. The game in one screen

```
 tools/*.py bakes ─► game/map/centrum.json ─► bake_sectors.py ─► bake_city.gd ─► prebuilt sectors
                                                   │                                  │
                                       runtime city (Mac, checks)          prebuilt city (phones)
                                                   └──────────────┬───────────────────┘
 boot.gd (title, loads the game behind it) ─► main.gd (creates and wires everything, owns the frame)
   World      map_builder · sector_streamer · sector_proxies · landmarks/ · places · city_barriers
   City AI    lane_graph ─ traffic ─ rivals · police · trams · trains · buses · pedestrians ─ crowds
   Player     car · heli · boat · drive_controls · follow_camera · collide_rules · soft_things
   Activities activity (base) + activities (director) ─ 14 activities · story_arc · quest_book
   Feedback   hud + messages · bubbles + chatter · dialogue · radio · sfx (mixer) · map_markers
   Progress   wallet (the save) · upgrades · garage · notebook · play_stats (anonymous)
   Look       time_of_day + night_look · weather · tiers + governor · shaders/ · post
```

Size on 2026-12-03: 256 scripts in `game/scripts/`, 270,774 lines of GDScript; `main.gd` 7,448,
`map_builder.gd` 13,969, `hud.gd` 5,505, `traffic.gd` 5,293.

## 3. The systems

### 3.1 Map pipeline (offline)

OpenStreetMap and GUGiK data are baked by Python scripts into `game/map/centrum.json` (committed)
plus `ao.bin`, `lights.bin`, `water.bin`. `bake_sectors.py` splits it into 512 m sectors;
`bake_city.gd` builds each sector once and saves it as a scene (the prebuilt city).

- **Rule: the map changes only by passes.** Main's map cannot be rebuilt from raw data (TD-25), so
  a change is an idempotent, stamp-guarded pass on the committed file, listed in
  `tools/check_post_passes.py`. A full re-stamp from fresh data is planned once, after the demo.
- Roads have a design system for chosen stretches (`tools/road_design.py`, `docs/roads/*.json`,
  five areas); the rest is one ribbon per OSM way with repair passes.
- Landmarks find their buildings by OSM name and hand-typed boxes in `bake_sectors.py` (TD-35).
- Detail: `docs/architecture/pipelines.md` section 1, skills `bake-map` and `road-design`.

### 3.2 The city at run time: two paths, one city

- **Runtime path** (Mac, checks): `map_builder.gd` builds a sector from the data on a worker
  thread. **Prebuilt path** (phones): `sector_streamer.gd` loads the saved sector scenes, one
  piece a frame through a gate so a load never costs more than one piece of GPU upload.
- Both must give the same city; checks compare meshes, colliders and heights (#818, #824).
- **Worker rule:** code that runs inside a sector build must not call `load()`,
  `surface_get_arrays`, `get_image` or `get_faces`: they wait for the main thread, and the main
  thread may be waiting for the worker (the Palace hang, #1165). Held by a lint in
  `check_architecture.py` (#1244) and by `check_worker_build.gd` (one site so far, TD-41). A held
  join now reports itself (#1243).
- A prebuilt sector's weight (nodes, pieces, MB) is a ratchet in CI (#1247).
- Heights are a 10 m grid plus separate lists for decks, cuttings, sunken floors and aprons
  (TD-31). This is the game's most frequent source of bugs.
- Landmarks: `landmarks.gd` (core) and 16 area files in `landmarks/`, all on `facade_kit.gd`.
  Every model pours into the city's one building surface (no draw call of its own) and has a
  triangle budget (`check_mesh_quality`). Ordinary houses take their look from
  `data/house_types.json` (zones, palettes, rhythms). Places (`places.gd`) are still built at
  every launch (TD-32).

### 3.3 Rendering and the night

- Mobile renderer. The 3D city is drawn small into a SubViewport and scaled up with sharp pixels;
  `post.gdshader` adds outlines and colour; the HUD is drawn on top at full resolution.
- Few materials on purpose: ground, building, actor, foliage, fixture/glow/neon, panel. Time of
  day, weather and night numbers reach every shader through global uniforms with one writer
  (`time_of_day.gd`, `weather.gd`, `night_look.gd`).
- **Adreno 6xx:** the driver fails to link a fragment shader past a control-flow limit and the
  mesh then does not draw. `gpu_quirks.gd` makes a lite copy of the building shader from the same
  source; `check_shader_budget` holds the count (371 of 505 on 2026-11-30). No check can prove a
  link: only a run on the Nothing Phone can (TD-44).
- Night: one table of night numbers and one clock (night system PRs #1239, #1245, #1251, #1255);
  `check_night_sync` keeps the layers from drifting. Detail: `docs/architecture/night.md`.
- Quality: `tiers.gd` (Low to Ultra, Auto by device) sets the budgets; `governor.gd` steps the
  extras down when frames run late and back up when calm.

### 3.4 City AI

- Cars are cursors on the lane graph (`lane_graph.gd`), people are instances in one MultiMesh.
  No node per car or person.
- `traffic.gd` drives ordinary cars; rivals, the night club's pack, police chasers and crazy
  drivers share one race driver (race AI steps 1 to 6b: skill profiles, routes by arrival time,
  racing line, overtakes, race links through yards). No rubber band: a rival's speed never
  depends on the player's.
- Known limits: the graph guesses some lanes and turns (TD-23, RT-2 built), every link is treated
  as a short junction curve (TD-27), 586 links still jump a lane (TD-28). All parked until after
  the beta. The race bench that judges changes here needs the Mac.
- Detail: `docs/architecture/city-ai.md`, `docs/design/race-ai.md`.

### 3.5 Player, collisions and city objects

- `car.gd` knows solid classes, not objects. Its answer to a hit comes from `collide_rules.gd`
  by class, angle and speed; the preset is a setting (Medium by default since build 12).
- Every barrier's type and class are decided in the bake (`tools/object_types.py`) and described
  by one palette (`data/object_palette.json`), drawn by `city_barriers.gd`.
- Things that yield (fences, hedges, parked cars) are data in `soft_things.gd`, not physics
  bodies; hard colliders are carried by the sector (TD-26, done).
- The new walls look (typed rows, panels, heavy kit, gates, graffiti: W2 to W9) is built behind
  the `barrier_look` switch. **The default is still `classic`** until F has seen another look on
  the phone.
- Detail: `docs/design/city-objects-plan.md`, `walls-true-to-life.md`.

### 3.6 Activities, story and quests

- **The activity kit:** `activity.gd` is the base class (phases, the call, its cards, the target,
  the ✕, one clean end) and `activities.gd` the director (one activity at a time, who is busy,
  whose target shows). All 14 activities are on it and wire themselves through `game_ctx.gd`.
- `pacer.gd` with `data/pacing.json` holds every call's timing; one offer at a time, variety, and
  a quiet time after a finish.
- Story: `story_arc.gd` (six chapters, pure), `story_quests.gd` (the questline registry),
  `quest_book.gd` and `quests_screen.gd` (the QUESTS screen), `first10.gd` and `first_steps.gd`
  (the first minutes), `main_line.gd`.
- Left over: four private "is the player busy" tests in `main.gd` (TD-1's end), four scenes off
  the map tested by hand (TD-39), dead code of the old quest list (TD-29).

### 3.7 HUD and feedback

- `hud.gd` draws; `messages.gd` decides which text shows; a card has one owner
  (`hud.own_card`); `map_markers.gd` is the one registry for both maps; `sfx.gd` is the one mixer.
- Every on-screen text is a Polish and English pair. Spoken lines live in `data/dialogue.json`;
  1,105 short labels are still in code (TD-19, ratcheted).
- `hud.gd` is 5,505 lines and can now split along card owners (TD-45).

### 3.8 Save and statistics

- One versioned ConfigFile owned by `wallet.gd`. Every write goes through `safe_file.gd` (temp
  file, read back, rename, seal); a damaged save is moved aside and the last copy loaded; the
  save is flushed when the app leaves.
- Weak point: 110 writes into the save from outside `wallet.gd` (TD-17), held by a ratchet since
  #1244 but not yet reduced.
- `play_stats.gd` is the only script that knows PostHog: a white list of anonymous events. Since
  #1243 a session that was killed or crashed reports where it was (activity, district, sector,
  vehicle) and whether the streamer hung.

### 3.9 Testing, CI and builds

| Layer | What | Where |
| --- | --- | --- |
| Rules | 172 `check_*.gd` scripts, seconds each | `tools/verify.sh`, list in `tools/ci_steps.txt` |
| Pull request | `gate`: quick steps plus map shards on one cached city bake, about 43 min | `.github/workflows/verify.yml` |
| Nightly | 23 long steps (races, soaks, first minutes, Tajny klient) | `nightly.yml` |
| Nightly | the game on the release engine, fails on a crash | `release-smoke.yml` |
| Mac only | streaming walk, race bench with a renderer, Autopilot playtests | skills `verify-game`, `autopilot-playtest` |
| Phone only | frame rate, heat, touch, Adreno shader link | `docs/PHONE-CHECK.md` |

- Testers' builds run the release engine, where a script mistake can end the app without a
  message (TD-21, F's decision). The nightly smoke and the crash crumbs are the two nets.
- Merge rule: green `gate` plus a GO from the audit thread. `gate` is not yet a required check in
  GitHub (TD-43).
- Budgets: iPhone 16 Pro Max 60 fps, Samsung A56 40 fps; draw calls 124 to 190 in default views,
  ceiling 500; a frame that loads a sector at most 33 ms.

## 4. Architecture work so far

| When | Work | Delivered | Left open |
| --- | --- | --- | --- |
| 2026-11-11/12 | First and second architecture review | `docs/architecture/`, the TD list, the decisions table | none |
| 2026-11-12 | Safety net (TD-8, TD-14, TD-15) | safe saves, error trap for debug runs, boot scene | one frozen first launch never reproduced |
| 2026-11-12 to 14 | Activity kit (TD-1, TD-2, TD-16, TD-3) | base class, director, card owner, pacer; 14 activities moved, each proved frame by frame | priority table and one busy test |
| 2026-11-12 to 16 | Mixer TD-5, check registry TD-18, pause owner TD-20, shared fakes TD-11, landmarks split TD-10, map markers TD-13 | all done | 26 private fakes |
| 2026-11-13 to 20 | `main.gd` (TD-4): flags, test harness, wiring of the kit out | 9,581 to 7,288 lines; ratchets | phase 2 (city systems); the band is full at 7,448 |
| 2026-11-13 to 16 | City objects plan (driving and walls): stages A, B and the walls look W2 to W9 | classes, palette, collide presets, smashable fences, pushed cars, panels, gates, marks | default look still classic; steps 13 to 16; W10 sweeps |
| 2026-11-09 to 20 | Race AI rebuild, steps 1 to 6b | one race driver for every race mode | step 5b, race meets, difficulty option |
| 2026-11-14/15 | Two plans reviews | bake repeatable, map-by-passes rule (TD-25), PHONE-CHECK page | re-stamp after the demo |
| 2026-11-15 on | Roads true to life (TD-23) | checker, RT-2 lane links, RT-4 measured | RT-3, RT-5, RT-6, TD-27, TD-28 |
| 2026-11-19 | Graphics and performance plan, 15 items | research and ranked plan | most items not started |
| 2026-11-26 | City generation audit, roads review | zebra fix; TD-31 to TD-36 written | all six parked |
| 2026-11-26/27 | House types | zones, palettes, one flat facade (shader 503 to 380), roof furniture, night windows | bake levels (Mac), phone benches |
| 2026-11-28 on | Facade recipe, shape rule, night plan A to C | spec rules S5 and S6, sheets, night kit | phone night benches |
| 2026-11-30 | Night system audit, 4 PRs | one night table, one clock, `check_night_sync` | none |
| 2026-11-30 | Architecture audit, waves 1 and 2 | guards and lint, crash crumbs, docs fold and inboxes, sector weight ratchet, TD-26, nightly long checks, release smoke | waves 3 and 4 (in the backlog) |

## 5. Rules that hold everything together

1. One composition root, references passed in, no autoloads of the game's own.
2. Rules apart from nodes, each with a check script.
3. Both city paths give the same city; derived map files are never committed.
4. The map changes by passes; types and classes are decided in the bake.
5. Nothing that waits for the main thread inside a sector build.
6. Draw calls and per-frame script time are the gate, not triangles.
7. A new thing plugs into its owner (`docs/architecture/extending.md`); a workaround is marked
   `# WORKAROUND(arch)` with a TD row.
8. One change note per pull request; green `gate` and an audit GO before a merge.
9. A refactor is proved (old against new, frame by frame or vertex by vertex), not looked at.

What was decided against, and why: `docs/architecture/decisions.md`.
