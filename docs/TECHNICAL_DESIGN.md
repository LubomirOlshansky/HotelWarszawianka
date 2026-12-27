# Around Warsaw: technical design document

Version 1.0, 2026-12-03, main `522f03cd`. A living document: a pull request that changes how a
system works updates its section here or in the area page it points to.

## 1. Purpose, scope and related documents

This document says **how** the game is built: the platforms, the engine and tools, the
architecture, each system's design, the budgets, how it is tested, built and delivered, the rules
for code, the risks and the milestones. It is written for whoever implements a change, a person or
an agent. Its structure follows the usual studio outline for a technical design document
(features to serve, technical goals, risks, code standards, libraries, code organisation,
branching, performance budgets, build delivery, versions, platforms, then engine, scene
management, physics and AI as the game needs them).

| Document | Answers | Where |
| --- | --- | --- |
| Game design document | **what** the game is for the player: the fantasy, the loop, the activities, the story, the economy | [`docs/GDD.md`](GDD.md); this page links to it and does not repeat it |
| This document | **how** it is built | `docs/TECHNICAL_DESIGN.md` |
| Technical backlog | what technical work is open, in order | [TECH_BACKLOG.md](TECH_BACKLOG.md) |
| Decision records | **why** each system is built the way it is: one file per decision with its context, consequences, guards and when to revisit (ADR-0001, since 2026-12-06); read the area's records before an optimisation or a regression fix | [`docs/architecture/decisions.md`](architecture/decisions.md) (index) and `docs/architecture/decisions/` |
| Area references | the detail per area, every script and every rule | `docs/architecture/` (`systems.md`, `city-ai.md`, `pipelines.md`, `graphics.md`, `night.md`, `map-markers.md`, `extending.md`, `decisions.md`, `tech-debt.md`) |

## 2. The game features the technology must serve

What each part of the game design asks of the code. The design itself is the
game design document's.

| Feature | What it asks of the technology |
| --- | --- |
| The real centre of Warsaw, recognisable street by street | a map baked from open data, streamed in sectors, hundreds of landmark models at no extra draw call |
| An isometric pixel-art look, day and night, rain | a small 3D image scaled up sharp, few shaders, one clock for the night |
| Arcade driving, a helicopter and a boat | a height answer for any point (roads, bridges, tunnels), collisions by class, fences that break |
| A living city: traffic, trams, trains, buses, walkers, crowds | agents as data on a lane graph and instances in shared meshes, not nodes |
| Races, police, side jobs, tours, a six-chapter story | one activity kit, one director, one pacer for calls, one race driver |
| Phones first, 60 fps on a current iPhone, 40 on a mid Android | budgets by quality tier, a governor, prebuilt city, checks on every pull request |
| Progress that is never lost | one save owner with safe writes and a kept copy |
| Polish and English on screen | every text written as a pair |

## 3. Technical goals and constraints

1. **Frame rate first.** iPhone 16 Pro Max 60 fps, Samsung A56 40 fps. Draw calls and per-frame
   script time are the gate, not triangles.
2. **One city on two paths.** What the Mac builds at load and what a phone loads prebuilt must be
   the same city, proved by checks.
3. **Everything checkable without a person.** Rules live in pure scripts with a check each; a
   refactor is proved old against new, not looked at.
4. **One owner per decision.** A new thing plugs into the owner named in
   `docs/architecture/extending.md`; a second private copy is the bug this rule exists to stop.
5. **Agents build it.** Most code is written by AI threads in parallel, so boundaries are held by
   scripts (`tools/check_architecture.py`), not by convention.
6. **Constraints:** a free, non-commercial fan game; open data only (OpenStreetMap, GUGiK);
   original art and sound; no paid services without F's yes; no server (the game is offline
   except anonymous statistics).

## 4. Target platforms and requirements

| Platform | Minimum | Graphics API | Reference devices | Target |
| --- | --- | --- | --- | --- |
| iOS (first) | iOS 16.0 | Metal | iPhone 16 Pro Max, iPhone 11 | 60 fps on the 16 Pro Max |
| Android | API 24 | Vulkan | Samsung A56, Nothing Phone 1 (Adreno 642L) | 40 fps on the A56 |
| macOS | development and capture only | Metal | Mac M4 Pro | checks, shots, video |

Ids: iOS bundle `com.olshanskysoft.aroundwarsaw`, Android package
`com.olshanskysoft.nocnawarszawa`. Input: touch, gamepad (Xbox, PlayStation, MFi), keyboard on the
Mac. Landscape only.

## 5. Engine, tools and external libraries

| Part | Choice | Why |
| --- | --- | --- |
| Engine | Godot 4.7.2, Mobile renderer, GDScript with static types | free, small builds, one code base for both stores |
| Testers' builds | the release engine | speed for testers (F, 2026-11-12); it hides script mistakes, so the checks, the nightly smoke and the crash context cover them |
| Map tools | Python 3, standard library only (`tools/*.py`) | repeatable bakes, no dependencies |
| Models | built in code on `facade_kit.gd`; one Blender trial (the Palace) | no draw call per model, no art pipeline to keep |
| 2D art | Codex image generation (portraits, icons, signs; PixelLab retired 2026-12-10) | one pixel style |
| Reference | 3D Tiles through Cesium ion, Street View, Mapillary | shape and facade checks; never shipped or committed |

Add-ons in `game/addons/` (rules in `docs/ADDONS.md`): `phantom_camera` (camera, the only
autoload), `beehave` (police behaviour trees), `dialogue_manager` (branching scenes), `posthog`
(statistics), `nw_android_export` (Android export), `autopilot` and `debug_draw` (development
only).

## 6. Architecture overview

One scene and one composition root. `main.gd` creates every system, passes it the references it
needs, and owns the frame. There are no globals of the game's own and no script finds another by
path.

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

Architecture rules:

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

## 7. System designs

### 7.1 Map pipeline (offline)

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

### 7.2 The city at run time: two paths, one city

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

### 7.3 Rendering and the night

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

### 7.4 City AI

- Cars are cursors on the lane graph (`lane_graph.gd`), people are instances in one MultiMesh.
  No node per car or person.
- `traffic.gd` drives ordinary cars; rivals, the night club's pack, police chasers and crazy
  drivers share one race driver (race AI steps 1 to 6b: skill profiles, routes by arrival time,
  racing line, overtakes, race links through yards). No rubber band: a rival's speed never
  depends on the player's.
- Known limits: the graph guesses some lanes and turns (TD-23, RT-2 built), every link is treated
  as a short junction curve (TD-27), 586 links still jump a lane (TD-28). All parked until after
  the beta. The race bench that judges changes here needs the Mac.
- Wawa-life (`docs/design/wawa-life.md`): the town's happenings keep their own hours on the game
  clock; `city_now.gd` asks them what is on for KEBAB FM's host. No director, no off-screen agents.
- Detail: `docs/architecture/city-ai.md`, `docs/design/race-ai.md`.

### 7.5 Player, collisions and city objects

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

### 7.6 Activities, story and quests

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

### 7.7 HUD and feedback

- `hud.gd` draws; `messages.gd` decides which text shows; a card has one owner
  (`hud.own_card`); `map_markers.gd` is the one registry for both maps; `sfx.gd` is the one mixer.
- Every on-screen text is a Polish and English pair. Spoken lines live in `data/dialogue.json`;
  1,105 short labels are still in code (TD-19, ratcheted).
- `hud.gd` is 5,505 lines and can now split along card owners (TD-45).

### 7.8 Save and statistics

- One versioned ConfigFile owned by `wallet.gd`. Every write goes through `safe_file.gd` (temp
  file, read back, rename, seal); a damaged save is moved aside and the last copy loaded; the
  save is flushed when the app leaves.
- Weak point: 110 writes into the save from outside `wallet.gd` (TD-17), held by a ratchet since
  #1244 but not yet reduced.
- `play_stats.gd` is the only script that knows PostHog: a white list of anonymous events. Since
  #1243 a session that was killed or crashed reports where it was (activity, district, sector,
  vehicle) and whether the streamer hung.

## 8. Performance budgets

| Budget | Value | Held by |
| --- | --- | --- |
| Frame rate | 60 fps iPhone 16 Pro Max, 40 fps Samsung A56 | phone bench (BENCH card) |
| Draw calls | 124 to 190 in default views, 245 in the helicopter, ceiling 500 | `--probe`, reported in the PR |
| Scripts | about 1 ms a frame on the Mac at the spawn | `--bench` |
| Streaming | a frame that loads a sector at most 33 ms; main thread at most 3 ms a frame | stream soak; sector weight ratchet in CI |
| Landmark model | a triangle budget per site | `check_mesh_quality` |
| Building shader on Adreno 6xx | 505 control-flow units (371 used) | `check_shader_budget`, then a phone run |
| Launch | title up within 0.3 s of the engine starting | `check_boot`, `boot-run` |

Quality tiers (`tiers.gd`: Low, Medium, High, Ultra, Auto by device) set image size, shadows,
reflections, traffic share and people count. `governor.gd` steps the extras down when frames run
late. The numbers and their history: archive section "Performance budgets".

## 9. Testing and quality

| Layer | What | Where |
| --- | --- | --- |
| Rules | 172 `check_*.gd` scripts, seconds each | `tools/verify.sh`, list in `tools/ci_steps.txt` |
| Pull request | `gate`: quick steps plus map shards on one cached city bake, about 43 min | `.github/workflows/verify.yml` |
| Nightly | 23 long steps (races, soaks, first minutes, Tajny klient) | `nightly.yml` |
| Nightly | the game on the release engine, fails on a crash | `release-smoke.yml` |
| Mac only | streaming walk, race bench with a renderer, Autopilot playtests | skills `verify-game`, `autopilot-playtest` |
| Phone only | frame rate, heat, touch, Adreno shader link | `docs/PHONE-CHECK.md` |
| In the field | anonymous statistics; a crashed session reports where it was | `play_stats.gd`, PostHog |

Definition of done is light (content, text, docs, polish) or full (verify, shots, bench, iOS
export) by the kind of change: `docs/WORKFLOW.md`.

## 10. Build and delivery

- **iOS:** `tools/export_ios.sh` splits the map, prebuilds the sectors and exports the Xcode
  project; Xcode archives; TestFlight delivers to testers.
- **Android:** `tools/export_android.sh` makes the signed Play AAB.
- **The build train:** a build is cut when `docs/PHONE-CHECK.md` has 15 open lines or three days
  have passed. Its gate is every long step at that commit, then F's sitting on the phone.
  This is behind: the page holds 367 lines and names build 11 (2026-11-15).
- Before a store build: the re-bake chain, a look at the prebuilt city, phone benches on the
  iPhone, the A56 and the Nothing Phone.
- Builds are made on F's Mac. Device runs and store submissions wait for F's yes.

## 11. Code standards and repository policy

- **GDScript:** static types, tabs, `##` doc comments that say what and why. A check is
  `game/tools/check_<name>.gd`, prints `<name>: OK`, exits 0 or 1, and joins `tools/ci_steps.txt`
  in the same change. Test flags are parsed in `dev_flags.gd`.
- **Python:** `python3 -I`, standard library, a usage docstring.
- **Data over code:** timings in `data/pacing.json`, looks in `data/object_palette.json` and
  `data/house_types.json`, spoken lines in `data/dialogue.json`.
- **Branching:** one branch and one pull request per item, from `main`; no long-lived branches;
  never a force-push or a rewrite of published history.
- **Merge rule:** a green `gate` and a GO from the audit thread; the thread merges its own pull
  request. One change note per pull request (`docs/changes/`); nobody edits BACKLOG, ROADMAP or
  CHANGELOG directly.
- **Never committed:** derived map files, `data/raw/`, builds, shots, reference photos, keys,
  device identifiers, personal data.
- **Game runs** always pass `--nosave` and quit by themselves.

## 12. Technical risks

| Risk | Likelihood | Cost | What holds it today | Still open |
| --- | --- | --- | --- | --- |
| A script mistake ends a tester's release build with no message | medium | high | nightly release smoke, crash context in statistics | read the first week of data |
| A regression that only a phone shows, found weeks late | high | high | sector weight ratchet, shader budget check | cut a build; 367 phone lines wait |
| A shader fails to link on Adreno 6xx and buildings do not draw | medium | high | lite shader from one source, budget check | a Nothing Phone run per shader change (TD-44) |
| The streamer's worker and the main thread wait for each other | low now | high | lint, `check_worker_build`, a held join reports itself | the check knows one site (TD-41) |
| The car falls through or snags on a bridge, tunnel or ramp | high | medium | per-place fixes and profiles | one owner of heights (TD-31) |
| The save is damaged or a value is overwritten | low | high | safe writes, kept copy, flush on leaving | 110 writers outside the owner (TD-17) |
| The map cannot take new data | certain until the re-stamp | medium | changes by passes only | re-stamp after the demo (TD-25) |
| Merges without green CI | medium | medium | discipline of the threads | `gate` not required in GitHub (TD-43) |
| `main.gd` and the big files slow every change | medium | low | ratchets | every `main.gd` band is full; splits planned |

## 13. Versions and milestones

| Version | What | State |
| --- | --- | --- |
| TestFlight build 10 | closed beta | uploaded 2026-11-14 |
| Build 11 | archived 2026-11-15 (`docs/builds/build-11.md`) | not uploaded |
| TestFlight build 12 | collisions Medium by default | 2026-11-16 |
| Next build | everything since: night plan, house types, many new buildings, story chapters, walls look (off) | to cut; see the backlog, items 1 to 3 |
| Central-Warsaw demo on the iPhone | the next milestone (`docs/DEMO.md`) | in work |
| v1.0 | the checklist in `docs/ROADMAP.md` | open |

## 14. History of the architecture work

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
| 2026-12-06 | Decision records (ADR-0001) | `docs/architecture/decisions/`, 19 records backfilled (2026-11-16 to 2026-12-06), `check_decisions` | decisions before 2026-11-16 stay as short rows |

