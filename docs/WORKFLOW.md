# How the work is run

Around Warsaw is made by one person and a set of AI agents (Claude Code). This page says how
the work moves from an idea or a complaint from the phone to a change that is verified and
written down. The rules every session follows are in `CLAUDE.md`; the agents and skills are
in `.claude/`.

## The loop

Work comes in **loops**: one theme, three to seven items in priority order, done by one agent,
then checked before it is accepted.

```
 the user plays on the iPhone ─► notes, wishes, shots
            ▲                              │
            │                              ▼
   report: what changed,          pick the next loop (DEMO.md milestones,
   numbers, "try this on          ROADMAP order, BACKLOG, the notes)
   the phone", Open Questions                 │
            ▲                              ▼
   verify it yourself:            brief: goal, read-first, items, budget,
   verify.sh, shots, bench,       hard constraints, acceptance, report format
   scope, docs                    (.claude/skills/loop-brief)
            ▲                              │
            └──── one agent does it ◄──────┘
                  (measure → change → measure; stop cleanly after a finished item)
```

- **Roads and performance before content.** A feature that breaks the phone's budget or sits
  on a broken road is not done, however good it looks.
- **Prove the cause first.** A brief's suspected cause is checked with a measurement
  (a replay test, a debug render, a bench split) before anything is changed.
- **One writer at a time on the Mac.** The folder there is shared and benches disturb each
  other; read-only reviews (art direction, design proposals) can run beside a writer. Cloud
  threads each have their own clone and branch, one per lane (Backlog mode below).
- **The user's phone is the playtest.** Each report ends with what to try on the iPhone and
  what to tell back; those notes become the next loop or BACKLOG lines. From the demo on, add
  outside players: watch them play, don't explain, write down where they hesitate.

## Backlog mode

The user's standing rule (2026-10-30): **the work never stops for a question.** Loops run
one after another, by priority, until the backlog is empty; the procedure is the
backlog-loop skill (`.claude/skills/backlog-loop/SKILL.md`).

- **Next item.** When a loop or a subagent's item finishes, the orchestrator picks the next
  one for that agent at once: the user's latest asks and answered questions, regressions,
  ROADMAP "The road to the 1.0 demo" in order, BACKLOG-TRIAGE, then BACKLOG.
- **When the checklist is done** (F, 2026-11-01): check ROADMAP "v1.0 checklist" for anything
  left to improve. If nothing is, go street by street through the centre: analyse every
  landmark and improve the houses, roads, parks and everything else, with our best approaches
  (photos, the landmark lane, the street details), so the city feels alive and real.
- **Park, don't wait.** A question for the user goes into `docs/QUESTIONS.md` "Waiting" with
  its options and the safe, reversible default that was built; an item with no such default
  is marked blocked and the next item starts. The user gets the parked list in one batch.
- **Lanes.** Several sessions can run (the Mac orchestrator, cloud threads); each holds one
  lane (driving, map, visuals, content, performance, landing, store release), claims it in
  `docs/QUESTIONS.md` "In progress", and checks open PRs and recent main commits first.
- **Merging.** A cloud session merges its own PR once the `gate` check is green on the PR's
  head commit (the user's yes, 2026-10-30; `gate` since 2026-11-12); never on red, on a run for
  an older commit, with open review comments, or with a force-push. Green on an older base is
  fine: merge main into a branch only on a real conflict.
- **Still the user's yes**: anything that can't be undone (store submissions, releases, the
  live site, purchases), paid tools or services, device runs not allowed for this loop. Free
  dev tools, data downloads and Godot add-ons are pre-approved (the user, 2026-10-30): install
  them and name each in the PR with its source, size and licence.
- **The end**: every item done, blocked on a parked question, or in another session's lane;
  then one report with what landed, what to try on the phone and the whole parked list.

## Playtesting and the bug log

Free play is tested with **Autopilot** (an AI player in the Godot editor on the Mac; skill
`autopilot-playtest`), by the plan in `docs/PLAYTEST.md`: one area row per run, 10 minutes,
its findings into that file's bug log as `PT-<n>` (suspect → confirmed → fixing → fixed →
verified). The playtest thread only finds, confirms and logs; each confirmed bug (or one
street's small batch) goes to the coordinator, who starts **one fix thread per bug**. A fix
proves the cause first, adds the spot to a check where one fits, and names its PT id in the PR;
the next run of that row verifies it. Runs cost Aura credit: ask the user before more than
three rows at once.

Lessons of the first week (2026-11-02..08, skill section 3): one Autopilot session on the Mac at
a time (`tools/autopilot.sh on <thread>` / `off`, the coordinator keeps the queue); runs under 6
minutes on the latest main; a stop a player could make (lane, kerb, pavement, tram strip) goes
straight to a cloud fix thread, which reproduces it headless in minutes, instead of a second Mac
pass; only a car 10+ m off the road, a traffic bump or a key the harness sent wrong is "harness
only". PT ids come from `/mnt/project-files/autopilot/bug-log.md` first, so two threads never
take the same number. Hunts start on F's word or after a merge train, not on a timer. **Autopilot never gates a merge**
(F, 2026-11-08): PRs merge on green CI, and the after-merge hunt (the routine "Autopilot hunt
after merges") plays them from main.

## Who owns what

| Area | Agent | Files |
| --- | --- | --- |
| Gameplay, controls, HUD, missions, jobs, police, traffic behaviour, landmarks in code, sound code | `gameplay-dev` | `game/scripts`, `game/shaders`, `game/tools`, `project.godot` |
| Map data, bakes, roads, bridge decks, the lane graph, the demo area's map, city.scn | `map-engineer` | `tools/*.py`, `game/map`, `map_builder.gd`, `chunked_surface.gd` |
| Frame cost, quality levels, budgets, device benches | `perf-engineer` | any code, for cost only; DEVELOPMENT.md "Performance budgets" |
| Design, tuning, jokes, text, 2D art (PixelLab) | `game-designer` | design docs, `game/data`, `game/art` |
| Applying an approved spec to landmarks, facades, signs, props | `object-modeler` (Sonnet) | the named object code |
| Look and readability review | `art-director` | none (read-only) |
| Running checks, shots, device runs, Autopilot playtests (Mac) | `qa-tester` | none in the project; the bug log in `docs/PLAYTEST.md` |
| Lookups, counts, log crunching | `scout` | none |
| Planning, briefs, verification, docs that tie it together, talking to the user | the main session | `CLAUDE.md`, `docs/WORKFLOW.md`, ROADMAP/BACKLOG updates |

## Models: one loop, several tiers

The main session runs on Sonnet by default (Opus only for map geometry, gameplay design, performance and device runs, chosen per thread) and picks a model for every delegation by the kind of
work (the table in CLAUDE.md, "Model routing"): **Opus** decides, **Sonnet** applies what is
already decided, **Haiku** looks things up and counts. A loop is often split that way:

| Loop | Opus | Sonnet | Haiku |
| --- | --- | --- | --- |
| Performance | `perf-engineer` measures, ranks and cuts the costs | | `scout` turns bench and device logs into a before/after table |
| Roads | `map-engineer` finds the defect classes, fixes the bake and writes the exact fix list | `gameplay-dev` applies that list across many files (each change spelled out) | `scout` re-counts the findings over the whole map |
| Police | `game-designer` designs the police; then `gameplay-dev` builds their AI and the feel | `game-designer` or `gameplay-dev` adds the strings and translations from the approved text | `scout` checks `dialogue.json` parses and counts the new lines |
| Landmarks and objects | the lane writes the spec with every value from the reference photos in `refs/` (home: the shared store, `tools/refs_store.py pull`; the model-from-photos skill: detail level L2/L3, identity features, triangle budget; missing photos are downloaded from any web source, any licence, reference only and never shipped, F 2026-11-08); `art-director` scores the matched shots against the photos and accepts | `object-modeler` builds it and renders before/after; escalates what the spec leaves open | `scout` / `Explore` find the functions and OSM ids |
| Any loop's end | the main session verifies; `art-director` judges the shots | `qa-tester` runs `tools/verify.sh` and the shot set | |

A cheaper run that returns Open Questions, fails a gate, overshoots its files or can't be
verified is re-run one tier up with the whole task, not patched. Performance and anything on
the phone never go below Opus. Only the main session spawns agents; an agent that wants a
helper asks for one in its report.

## Review sheet, status page and resumable bakes (from the Isometric Istanbul docs, 2026-11-04)

- **Review sheet.** A look change (roofs, façades, night, signs, a landmark) takes the same fixed
  cameras before and after (a place of your own: `--cam=X,Z --yaw= --size=`, the free camera that
  needs no car, see the screenshot-review skill): `tools/shots.sh --set=... --tag=before` (on main), then `--tag=after`,
  then `python3 -I tools/shot_sheet.py BEFORE_DIR AFTER_DIR`. The PR shows one sheet, and F picks
  from it instead of asking for single shots. Compare different looks the same way: identical
  input, one sheet.
- **Status page.** `python3 -I tools/status_page.py` writes `build/status/index.html`: a map of the
  city with one dot per ranked place (CITY_INVENTORY Part 1) coloured by stage, click for the
  details, the percentages by stage, tier and district, and the ROADMAP v1.0 checklist. It reads the
  repo every time, so a landed place changes its colour once its row in Part 1 does. A row that lands
  without a dot: add its map name to `ALIASES` in that script.
- **Resumable map bake.** `tools/bake_all.sh --resume` skips the steps that already finished after
  a failed or interrupted run (stamps in `build/bake/done/`); a run without it starts clean.

## The documents

| Document | Holds | Updated |
| --- | --- | --- |
| `docs/DEVELOPMENT.md` | a short index; the full reference (controls, flags, map data, bench, **Performance budgets**) is `docs/archive/DEVELOPMENT-full.md`: read a section, never the whole file | a note in the matching section when a flag or behaviour changes |
| `README.md`, `CONTRIBUTING.md` | the public front page (pitch, run, credits) and the contributor rules | when what a visitor needs changes |
| `docs/changes/` | one change note per PR: the player's line, what it fixed and found, the checklist line it ticks (`docs/changes/README.md`) | every PR adds its own file and edits none of the three below |
| `docs/ROADMAP.md` | the **v1.0 checklist** (done and left), the order of work and the history up to 2026-10-31 | the weekly bookkeeping PR, from the change notes' Roadmap sections; no progress-log rows |
| `docs/BACKLOG.md` | issues found along the way and decisions taken by default | the weekly bookkeeping PR, from the change notes' Backlog sections |
| `docs/CHANGELOG.md` | the player's lines by day (feeds /progress/ together with the change notes) | the weekly bookkeeping PR (`tools/changelog.py --fold`) |
| `docs/QUESTIONS.md` | parked questions for the user (with the default built) and the lanes in progress | when a question is parked or answered, a lane claimed or freed |
| `docs/PHONE-CHECK.md` | everything only the iPhone can show, as one list for the next build's sitting | a PR that names a phone check adds a line; answered lines leave at the bookkeeping PR |
| `docs/DEMO.md` | the demo plan: area, quality bar, road defects, police, milestones | when the plan changes |
| `docs/WORKFLOW.md` | this page | when the way of working changes |
| `CREDITS.md` | data and asset licences, add-ons | with every new source, asset kind or add-on |
| `.claude/skills/screenshot-review/art-bible.md` | the art bible | only with the user's agreement |

## Definition of done (a loop item)

Two sizes, picked by the kind of change.

**Light** (content, text, landing/site, docs, object polish, tooling, small fixes that touch no
driving, map geometry or per-frame code):

1. CI's **gate** is green (and `tools/verify.sh --only=` for the checks the change touches).
2. A visible change was seen in one phone-size shot (2532x1170).
3. A change note in `docs/changes/` (the player's line if visible, what was fixed and found); CREDITS for anything new from outside.

**Full** (gameplay, driving feel, police/AI, map geometry, roads, streaming, anything that runs
per frame or adds geometry, materials or lights, anything for the phone):

1. **It works**: `tools/verify.sh` RESULT: PASS; the item's own checks pass, with numbers. CI's
   **gate** is green on the PR's head (`.github/workflows/verify.yml`): a red **gate** on main
   stops the line and is fixed or reverted before anything else merges.
2. **It was seen**: phone-size screenshots (2868x1320 for HUD work), before and after, on both
   city paths when the map builder changed; art bible for anything visible.
3. **It fits the phone**: bench before/after within the "Performance budgets"; vertices reported.
4. **It ships**: `tools/verify.sh --ios` BUILD SUCCEEDED at the loop's end.
5. **It is written down**: a change note in `docs/changes/`; a note in the archive section for a new flag; CREDITS for anything new from outside.
6. **It is honest**: what only the phone can tell (feel, heat, sound, touch) is named, with what
   the user should try; Open Questions list every default taken.

**Landmark code** (`landmarks.gd`, `facade_kit.gd`) adds two things to either size: a facade
element comes from the kit or is added to it (`docs/architecture/extending.md`, "Extending the
facade kit"; verify step `facadekit`), and a change that means to leave other sites alone says
so with `tools/site_parity.py` on two `site_dump.gd` folders, in the PR.

## CI by change kind

CI follows the two sizes above (F, 2026-11-12). `tools/ci_tier.py` reads the paths a pull request
changes and picks the highest tier any of them asks for; a path no rule knows is `full`.

| Tier | Paths | CI runs | About |
| --- | --- | --- | --- |
| docs | `docs/` text, `site/`, `wiki/`, `console/`, `.claude/`, root `*.md` | the Python checks in the `tier` job (architecture map, landmark specs, change notes) | 1 min |
| content | dialogue, audio, art and the `game/data` files the city build doesn't read | `quick` (three jobs) | about 13 min |
| code | gameplay and check scripts | `quick` + the prebuilt city (`smoke` and `smoke long`, two parts each) | about 20 min on a city cache hit |
| landmarks | landmark, model, sign and prop code and their data | code + `landmarks` (two parts) | about 20 min on a city cache hit |
| full | `game/map/`, `tools/`, the map builder, streaming, shaders, `.github/`, anything unknown | every group, in fourteen map jobs | about 20 min on a city cache hit (44-51 min before 2026-12-01) |

The full set took 42 min on its first run (2026-11-12; 46-61 min before), `quick` 6 min and the
`tier` job 11 s. The other rows are estimates from the step times until a pull request of each
kind has run. Runners differ by up to 45 % from run to run.

Since 2026-12-01 a long group runs in parts (`tools/ci_tier.py`: `QUICK_PARTS`, the part count in
`FULL_SHARDS`, split by the measured seconds in `STEP_SECONDS`); `python3 -I tools/ci_tier.py --full`
prints every job with its estimate. When a job grows past about 20 min, re-measure from a main run
and add a part. The city's cache misses on any `game/scripts` change and then adds the 10-15 min
map setup in front of the map jobs.

- **Main runs the full set** after merges, one run at a time: the newest merge waits for the
  running one and covers the merges before it. That run is the net under the tiers.
- **Green is one check, `gate`**: it passes when every job the tier asked for passed.
- **Red main stops the line.** One fix thread; revert first when the fix is not obvious.
- **A new check** gets one sorted line in `tools/ci_steps.txt` (its group decides the tier; `slow`
  keeps it out of `--quick`) and its case in `tools/verify.sh`. That file is the one list:
  `verify.sh` reads its steps from it, `verify.yml` is not edited, and the `tier` job fails when a
  step has a case and no line. Group `local` is for what no pull request runs (the long autopilot runs,
  the soaks): the nightly (`.github/workflows/nightly.yml`, 01:30 UTC, or Run workflow by hand)
  runs it on Linux in four shards (all but `streaming`, whose frame-time budgets
  mean nothing on a runner's software Vulkan) and leaves one page, the artifact `nightly-summary`, which
  ends with what only the Mac and the phones can check. A red nightly is fixed like a red main. Before 2026-11-12 42 steps were in no CI list, 24 of them a few seconds long; 26 run
  there now.
- **One change note per PR** (`docs/changes/README.md`) replaces the edits to CHANGELOG, BACKLOG
  and ROADMAP, which were the three most edited files in the repo and conflicted in most PRs.
- Before 2026-11-12 every pull request ran everything (46-61 min, about 4,000 runner minutes a day).

## Milestone gates

Each gate is a **build that plays on the iPhone**, not a list of tasks. If a gate slips, cut
scope; never skip the testing. The loops in docs/DEMO.md "Milestones" fall into these gates in
order: the roads, performance, HUD and streaming loops make Foundations; the demo data,
structures, landmarks, cars, police, jokes, the demo loop and the juice pass make the Demo; the
device pass makes TestFlight. Open-source publication can happen any time after the demo data.

| Gate | Passes when |
| --- | --- |
| **Foundations** | roads and overpasses in the current map have no known defect class left (checks count zero); the river is off-limits; the default view holds 60 fps on the user's iPhone within the budgets; the HUD is sized for the phone |
| **Demo** (vertical slice) | the demo area from docs/DEMO.md at final quality: every activity (drive, rescues, side jobs, races, police) playable start to finish; the first minute polished; day and night; all text Polish + English; the art bible holds; the user's playtest says it is good, and outside players finish the first ten minutes without help |
| **TestFlight** | no crash or soft-lock in repeated sessions; settings and save survive updates; onboarding; credits and licences checked (OpenStreetMap ODbL, GUGiK); privacy (no tracking); the open-source repo published; a channel for testers' notes |
| **Launch** | the v1.0 device pass from the roadmap (iPhone 13 to current: 60 fps target, memory under 1.5 GB, load under 4 s), App Store assets and metadata, review notes |

### The build train (2026-11-15, docs/design/tech-plans-review-2.md section 8)

Every plan ends a stage with "F looks on the phone", so the build has a beat of its own:

1. **When.** A build is cut when `docs/PHONE-CHECK.md` has 15 open lines or three days have
   passed since the last build, whichever comes first. The coordinator names the commit.
2. **The build gate at that commit**, on the Mac (a `qa-tester` run): every `local` step of
   `tools/ci_steps.txt` (no pull request runs them: the autopilot runs, the soaks, the streaming
   walk, the race marks, the sector order; the nightly runs them on Linux too, and its last
   summary goes into the build's note next to the Mac's run), `tools/verify.sh --ios`, the bench on both city paths
   against the last build's numbers, and one 60-second run of the build exported with the release
   template (what TestFlight ships), launched with no flags: the title, the city, no error (TD-21:
   only that template shows how a release build answers a script error; added with TD-4 a2, #798).
   When `lane_graph.gd`, `traffic.gd`, `race_*.gd` or the map's lane links (`tools/lane_links.py`)
   changed since the last build, also the full racer bench, `tools/race_bench.sh` (about 4 min),
   against the Mac marks in `game/data/race_bench.json` (#762; added after RT-2, #841). When `foliage.gdshader` or the trees in `map_builder.gd` changed since the last build, also the bench
   framed on Pole Mokotowskie (`--at=950,-850 --heading=60 --size=150`, by day, shadows on, High and Low) against
   the last build (owed by the trees PR #857: park triangles 0.70 M to 1.09 M, the Mac frame time not measured yet). Every build also gets one rival race smoke run with the game's own flag (`godot --path game --quit-after 7200 -- --race=6 --nosave`, about two minutes, Bulwar Bartek put just ahead: the race starts, the finish card shows) and one REWANŻ run (lose that race, press REWANŻ on the card: both cars back on the start line and a fresh countdown); added with The Six, #862. When the build's marketing version (`application/short_version` in `game/export_presets.cfg`) moves, `config/version` in `game/project.godot` moves with it in the same commit: the pause card shows that one under its title ("v0.1", the DEV page's seven taps) and nothing syncs the two (#875). Each step's result goes into the build's note. A red step
   is fixed, or its feature is switched off for this build; the build does not wait for a
   redesign.
3. **F's yes** for each upload, as before. Then one sitting with `docs/PHONE-CHECK.md`, top to
   bottom; answered lines leave the page.
4. **No default a player feels changes between builds** without a line on that page.
5. **At each build the Waiting list of `docs/QUESTIONS.md` is triaged**: an entry older than
   two builds whose default is built and blocks nothing moves to Answered as "default stands".

Further reading: code.claude.com/docs (subagents, skills, memory, best practices);
docs.godotengine.org (performance, GDScript style guide, static typing).

## Developer console (F, 2026-11-04)

`python3 -I tools/console.py [--watch] [--renders DIR]` writes `build/console/index.html`: the status page's map grown into a
console (overview, city map with layers, area picker and counts, content tables, approvals queue, renders). Details:
`console/README.md`. It reads the same sources as the status page and the wiki, so a PR that changes CITY_INVENTORY,
QUESTIONS, ROADMAP or `game/data` needs nothing extra for the console to follow.
