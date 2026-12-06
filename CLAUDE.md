# Around Warsaw: project instructions

Around Warsaw (formerly Nocna Warszawa; the Android package keeps `com.olshanskysoft.nocnawarszawa` (Play has it), the iOS bundle ID is `com.olshanskysoft.aroundwarsaw`,
build files keep `NocnaWarszawa`; the 87,3 radio station is KEBAB FM, id and folder `nocna_fm`).
A free fan game, source-available, non-commercial (PolyForm Noncommercial for code, CC BY-NC for art and sound, F 2026-11-06): an isometric small-car arcade drive (and a helicopter) through
the real centre of Warsaw, Godot 4.7.2 (Mobile renderer, iOS first, Metal), from OpenStreetMap and
GUGiK open data. Next milestone: a high-quality central-Warsaw demo on the iPhone (docs/DEMO.md).
The repo is meant to be private; the design wiki stays public until F decides.

## Where things are

| Path | What |
| --- | --- |
| `game/` | Godot project: `scripts/`, `shaders/`, `tools/` (check scripts, `bake_city.gd`), `data/`, `map/` (baked), `audio/` |
| `tools/` | Python bakes and helpers, `verify.sh`, `shots.sh`, `device_run.sh`, `check_map_data.py`, `export_ios.sh`, `hooks/guard_godot.py` (blocks game runs without `--nosave` or a quit flag), `safe_rm.py` + `hooks/guard_delete.py` (the only way to clear a folder; blocks deletes outside the project) |
| `docs/architecture/` | **the architecture map**: README (one screen), systems, city-ai, map-markers, graphics, pipelines, extending (where each change plugs in), tech-debt (planned work, in order), decisions (what was chosen against). Read README and `extending.md` before adding a system |
| `docs/DEVELOPMENT.md` | short INDEX. The full reference is `docs/archive/DEVELOPMENT-full.md` (~490 KB): never read it whole, grep a section and read that range |
| `docs/WORKFLOW.md` | the loop, owners, light/full definition of done, milestone gates |
| `docs/CITY_INVENTORY.md` (every characteristic place, ranked, street by street) · `docs/BACKLOG.md` (issues, decisions) · `docs/QUESTIONS.md` (parked questions, lanes in progress) · `docs/ROADMAP.md` (order of work) · `docs/DEMO.md` · `docs/LANDMARKS.md` · `docs/ADDONS.md` · `docs/PLAYTEST.md` (test plan, PT-n bug log) | read only the section you need |
| `.claude/agents`, `.claude/skills` | agents and skills (their descriptions say when to use them) |
| `data/raw/`, `build/`, `shots/`, `game_*/`, `refs/` | gitignored, never committed |
| `game/map/index.*`, `sectors/`, `proxies.scn`, `shared/`, `lod2.*`, `terrain.json` | derived, gitignored; a fresh clone runs `tools/setup_map.sh` once (`--full` for GUGiK data) |

## Model routing

The project default is **Sonnet**; the coordinator picks the model per thread. **Opus** only for
map geometry, gameplay design and feel, performance, device-gated work, root causes, and accepting
art. **Sonnet** for content, text, landing/site, docs, object polish and applying a spec.
**Haiku** for lookups, counts and log crunching. Agent files follow this (`gameplay-dev`,
`object-modeler`, `qa-tester` Sonnet; `map-engineer`, `perf-engineer`, `game-designer`,
`art-director`, `road-auditor`, `street-unslopper` Opus; `scout`, `street-scout`, `Explore` Haiku). A cheaper run that fails its gates or returns
open questions is re-run one tier up, not patched. Only the main session spawns agents. Delegate
file dumps, logs and shot sets; keep the summary. Say which model each delegation used.

## Backlog mode (standing rule)

The work never stops for a question: park it (a file `docs/questions/YYYY-MM-DD-name.md`, never an
edit of `docs/QUESTIONS.md`) with the default that was built, and take the next item by priority (backlog-loop skill). One item per thread, one session
per area (driving, map, visuals, content, performance, landing, store); check open PRs, recent
main commits and "In progress" first. A cloud session merges its own PR once every check is green. When an item is done, check
ROADMAP "v1.0 checklist" for the next open line; if nothing is left, go street by street through
the centre (F, 2026-11-01): analyse every landmark and improve the houses, roads, parks and
everything else, with our best approaches, until the city feels alive and real.
Irreversible things, paid tools, device runs and store submissions wait for the user's yes.

## Hard rules

- **Runs.** Every game run passes `--nosave` and quits (`--quit-after N` or `--shots=`); autopilot
  runs never quit by themselves; `check_steering.gd` needs `--fixed-fps 60`. Engine flags before
  `--`, game flags after. macOS has no `timeout` (`perl -e 'alarm shift; exec @ARGV' 600 cmd...`).
- **Both city paths** (runtime build and prebuilt sectors) must work. After a map change:
  `python3 -I tools/bake_sectors.py`, then `godot --path game --resolution 320x180 --script
  res://tools/bake_city.gd` with a renderer, never `--headless`. Check looks with `--prebuilt` too.
- **Derived map files are never committed.** After any centrum.json re-bake run the whole chain
  and `python3 -I tools/check_map_data.py`; new counts only on purpose, recorded in that script
  and the archive's "Map data" together.
- **Performance is a gate.** The phone's frame grows with draw calls, not triangles. Report bench
  before/after for anything per-frame or adding geometry, materials or lights (archive section
  "Performance budgets").
- **Downloads are pre-approved** (free dev tools, data, Godot add-ons from official sources): name
  each in the PR with source, size and licence. Add-on rules and the installed list: docs/ADDONS.md.
  A paid tool or service needs the user's yes. Never write the PixelLab key (or any key) into a
  file; no project `.mcp.json`; up to 50 PixelLab generations per loop.
- **Content.** Original art, music and writing. Real place names are fine; brands only as
  parodies; affectionate humour, never about real private people; on-screen text in Polish with
  English (warsaw-tone skill).
- **Device runs** only when the user said so for the current loop (device-run skill); never write
  a device identifier into a tracked file.
- **Repo.** No secrets, keys, device identifiers, emails or absolute home paths in tracked files.
- **Deletes** (2026-12-04, after a scratch script's `rmtree` got `../` and wiped the Mac's whole
  Developer folder). Scratch scripts never delete outside their own temp dir. Every folder clear
  goes through `tools/safe_rm.py` (`safe_rmtree(path, allowed_root)` or `python3 -I tools/safe_rm.py
  --root DIR PATH`), never a bare `shutil.rmtree` or `rm -rf $var`; nothing is ever written or
  deleted in a parent of the worktree. In zsh `set -- $pair` does not split (use `${=pair}`).
  `tools/hooks/guard_delete.py` blocks the rest, verify step `safedelete` keeps tools/ clean.

## Commands

```zsh
tools/verify.sh [--quick|--ios|--only=a,b]   # the verification set, one PASS/FAIL table
tools/shots.sh [--set=core|quick|names] [--size=2532x1170]   # phone-size screenshots
tools/turntable.sh KEY [--looks=lit,flat,sil]   # one site alone from every side, one sheet (~50 s)
tools/closeups.sh KEY [--span=46] [--at=X,Z]     # the facade sheet: four sides at the driving zoom, day and night (~1 min)
cd game && godot --path . --disable-vsync -- --bench --nosave  # bench
tools/export_ios.sh   # splits the map, prebuilds sectors, exports build/ios
tools/export_android.sh [--skip-city|--apk]   # the signed Play AAB
```

## Conventions

- GDScript: static types, tabs, `##` doc comments saying what and why. Python: `python3 -I`,
  standard library, a usage docstring. Checks are `game/tools/check_*.gd` printing `<name>: OK`
  and exiting 0/1; a new check joins `tools/verify.sh` in the same change. New test flags are
  parsed in `main.gd` and noted in the archive's flags table.
- **Docs bookkeeping: one change note per pull request** (`docs/changes/YYYY-MM-DD-name.md`,
  format in `docs/changes/README.md`): the plain line a player or visitor can see (it feeds the
  live /progress/ page), what the change fixed and found for the BACKLOG, and the ROADMAP "v1.0
  checklist" line it ticks or adds. A pull request does not edit `docs/CHANGELOG.md`,
  `docs/BACKLOG.md`, `docs/ROADMAP.md`, `docs/PHONE-CHECK.md` or `docs/QUESTIONS.md`; the weekly fold
  moves the notes there. A phone check is one file `docs/phone-check/<id>.md` and a parked question or
  lane one file `docs/questions/YYYY-MM-DD-name.md` (formats in their READMEs; `tools/pr_lists.py`).
- **Architecture.** A new activity, text, call, map target, sound, saved value or per-frame system plugs into the owner
  named in `docs/architecture/extending.md`, never a private copy. A needed workaround is marked
  `# WORKAROUND(arch)` and gets a row in `docs/architecture/tech-debt.md`; a new script gets a row in
  `systems.md` or `city-ai.md` (`tools/check_architecture.py`, verify step `architecture`). The PR says which owner it used.
- **Decision records** (F, 2026-12-06). Before an optimisation, a regression fix or a new pattern,
  read the area's records in `docs/architecture/decisions.md`. A PR that makes a technical decision
  (an owner or pattern, a default players get, a platform path, a budget, guard or gate, a tool the
  pipeline depends on, a root cause that must not return) adds or updates a record in
  `docs/architecture/decisions/` (README there; `python3 -I tools/check_decisions.py --next`).
  `tools/check_decisions.py` (verify step `decisions`, CI `--changed`) asks for it when the PR
  touches the paths where decisions are made; a PR there that decides nothing new names the record
  it applies or says why in its change note (`## Decisions` / `- ADR-NNNN` or `- none: why`).
- **Add-ons check.** Whenever you create or change NPC/agent behaviour or a conversation, decide
  on Beehave / Dialogue Manager first (skills `beehave-trees`, `dialogue-scenes`) and write
  "used / not used, because ..." in the PR. Default: not used outside the police and authored
  branching scenes.
- **Definition of done** is light or full by change kind (docs/WORKFLOW.md): light for content,
  text, site, docs, polish; full (verify, shots, bench, `--ios`) for gameplay, geometry and
  anything per-frame. Name what only the phone can show.
- **Landmark and building models.** Before the pull request, run `tools/turntable.sh KEY` for
  every site built or changed, look at the sheet (`shots/turntable_KEY/KEY_turntable.png`: all
  sides, lit, flat and silhouette, the top; a kept skin shows its LoD2 building) and say in the
  PR what it showed. City shots come after it, not instead of it (F, 2026-11-13). The "model
  done" reply to F opens with the sheet itself, attached or on the lane's turntable page, never
  only its path (F, 2026-11-16). Then `tools/closeups.sh KEY`: the facade sheet shows the windows,
  balconies and colours at the driving camera's zoom; a new building follows the recipe in
  docs/design/facade-kit.md section 9 (lean kit parts, the real bay rhythm, three colours) and
  its PR shows that sheet too. **Shape first, from the 3D view, every build and every refit**
  (F, 2026-11-28): the spec's Massing section holds the `3D check` line and the volumes table
  (`tools/massing_parts.py` for the map side, the 3D Tiles top and orbit views for the rest:
  storeys, setbacks, roof, and which parts in the zone are a neighbour's), `tools/check_spec.py`
  fails without it (rule S5), `tools/refs_compare.py KEY` is looked at before any facade work,
  and the PR repeats the table with our own top render (the recipe of 2026-11-28; F asked for windows, fronts, balconies
  and colours that read as the real building, inside the budget). **Night and hours** (night build plan,
  2026-11-29): the spec's Night section (`check_spec.py` rule S6) names the night photo, the family, the
  profile and the light elements, and the PR shows the facade sheet's dusk and night rows. **Every side, a photo**
  (F, 2026-12-06, after Teatr Wielki's columnless rear): the lane session fetches a street-level photo
  of every side a street or square sees before the brief, the spec's Facade section holds the sides
  table with the hero sides (`check_spec.py` rule S7), briefs name sources and never describe a
  facade from memory, and a reviewer who did not build it reads `tools/refs_compare.py KEY --sides`
  (skill model-from-photos 6c-6d).

## Git

Commit or push only when the user asks in the current conversation. Never force-push, rewrite
published history or delete a remote branch. Never commit `data/raw/`, `build/`, `shots/`,
`game_*/` copies, logs, keys, device identifiers or personal data. Subagents don't touch git
unless their brief says so.
