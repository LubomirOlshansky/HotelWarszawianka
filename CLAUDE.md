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
| `docs/CITY_INVENTORY.md` (every characteristic place, ranked, street by street) · `docs/BACKLOG.md` (issues, decisions) · `docs/QUESTIONS.md` (parked questions) · `docs/ROADMAP.md` (order of work) · `docs/DEMO.md` · `docs/LANDMARKS.md` · `docs/ADDONS.md` · `docs/PLAYTEST.md` (test plan, PT-n bug log) | read only the section you need |
| `.claude/agents`, `.claude/skills` | agents and skills (their descriptions say when to use them) |
| `data/raw/`, `build/`, `shots/`, `game_*/`, `refs/` | gitignored, never committed |
| `game/map/index.*`, `sectors/`, `proxies.scn`, `shared/`, `lod2.*`, `terrain.json` | derived, gitignored; a fresh clone runs `tools/setup_map.sh` once (`--full` for GUGiK data) |

## Model routing

Pick the model by the work, not by habit. **Opus**: map geometry, gameplay design and feel,
performance, device-gated work, root causes, accepting art. **Sonnet** (the default): content,
text, site, docs, object polish, applying a spec, CI and check fixes. **Haiku**: lookups, counts,
logs, waiting on CI. Agent files carry their model; a brief does not override it. A worker that
comes back with an open question sends that question to Opus; the task is not re-run a tier up.

These names are aliases for the newest model (2026-12-21: Opus 5.6, Sonnet 5.6, Haiku 5.5, Fable
5.2; 5.6 needs Claude Code 2.1.354 or later, `claude update`), so agents, skills and briefs name no
version. Never switch the model inside a running thread (it re-reads the whole history); a new item
gets a new thread. **Effort** defaults to `medium` on these models: agent files set their own; raise a
session to `high` for a root cause, map geometry, performance or gameplay design.

**Codex** (F, 2026-12-21): plans, builds and critiques run on Claude (Opus 5.6 for the hard ones);
Codex runs the daily batched review and what F asks it for. Astra plans and reviews, never builds,
and only when the best is needed: a whole-game bug hunt or a cross-system architecture plan.
Never buy Codex credits. Astra means `gpt-6.3-astra` (F, 2026-12-11); never fall back to 6.2 Astra.
**Fable** only for one final critique of a plan that is more than a day of work or cannot be
undone. A fix of an hour or less gets no critique pass. Only the main session spawns agents;
delegate file dumps, logs and shot sets and keep the summary. Say which model each delegation used.

## Work and merging

- **Plan with research** (F, 2026-12-13): a gameplay, design or UX change of a day or more, or a
  new system, starts with skill `design-research` (how other games do it, what fits ours), then
  the plan, then the critique (docs/WORKFLOW.md "The loop").
- **One item per thread, and the thread ends with its merge** (F, 2026-12-22: four long threads used
  half of all usage, 90 % of it re-reading their own history). The next item, even in the same area,
  gets a fresh thread with a short brief: goal, files, what was ruled out, how to check. Turn on
  auto-merge when a PR needs nothing more, instead of waking to look at CI. Put several notes for a
  busy thread into one message.
- A question for F that has a safe default is parked as one file
  `docs/questions/YYYY-MM-DD-name.md` (never an edit of `docs/QUESTIONS.md`) and the work goes on
  with the default. Irreversible things, paid tools, device runs and store submissions wait for F's yes.
- Finished work always gets a PR (unmerged branches get lost). Run `tools/verify.sh --quick` (or
  the steps you touched) before the first push, and push once per fix: every push restarts CI.
  A hook runs `tools/prepush.py` before each `git push` (text rules, and that changed scripts
  compile; ~5-30 s) and stops one CI would fail.
  Wait on CI with one foreground wait of up to ~9.5 min and post only on a change.
- **Merge your own PR** once `gate` is green on the PR's head sha (the run for that exact commit,
  not an older one). Merge main into the PR only for a real conflict.
- **Releases** (F, 2026-12-21; docs/build-train.md): no fixed times and no automatic releases. F says
  when; then the build is cut from main's newest reviewed commit, and what is not merged goes into
  the next one. After the cut only S1 fixes, cherry-picked onto the release branch. `tools/release.sh` needs CI
  evidence on the exact commit (`tools/release_evidence.py`). Something red on main gets an owner
  within a day (the daily red check, `tools/ci_health.py`).
- **Audit GO** (the audit thread) is needed only when the PR touches map data or bakes, shaders,
  per-frame or performance code, save data, platform/export or CI and gates. The audit posts its
  verdict and the reviewed sha on the PR itself; ask for its checklist when the PR opens and bring
  that evidence in one go. A GO carries over later commits that only merge
  main, add docs or sort `tools/ci_steps.txt`; new code gets a re-read.
- **Code review** (F, 2026-12-11): no Codex review per PR. A daily run at 07:00 Warsaw reviews
  main's merges since the last reviewed sha in one batch (skill `codex`,
  `tools/codex_review.py --checkpoint`), verifies each finding, fixes S1 at once and S2 that day
  (root cause + guard, usual gate and audit rules) and logs the rest. A store build waits until
  the accepted review covers its sha. Every Codex run goes through skill `codex`
  (`tools/codex_run.py`, sign-in by `tools/codex_auth.py`). A thread runs the skill on its own PR (`--pr=N`) only when F asks.
- **Play it before "done".** A change a player can meet is played in the real game once its checks
  are green (agent `play-tester`, skill `play-test`, `tools/playtest.py`). If the game doesn't do what
  the change claims, it is not finished; anything else found goes to its owner and holds no merge.
- **Checks.** Every bug fix removes the root cause and is guarded: extend an existing check
  first; add a new `check_*.gd` only for a failure class nothing covers. A guard asserts an
  invariant, not a hash, an order or an exact count, unless that is the thing protected.
  `python3 -I tools/ci_tier.py --fix` sorts `tools/ci_steps.txt`.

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
  A paid tool or service needs the user's yes. Never write any key into a
  file; no project `.mcp.json`. 2D images, icons and portraits are made with Codex image generation.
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

## Conventions

- GDScript: static types, tabs, `##` doc comments saying what and why. Python: `python3 -I`,
  standard library, a usage docstring. Checks are `game/tools/check_*.gd` printing `<name>: OK`
  and exiting 0/1; a new check joins `tools/verify.sh` in the same change. New test flags are
  parsed in `main.gd` and noted in the archive's flags table.
- **Docs bookkeeping: one change note per pull request** (`docs/changes/YYYY-MM-DD-name.md`,
  format in `docs/changes/README.md`): the plain line a player or visitor can see (it feeds the
  live /progress/ page), what the change fixed and found for the BACKLOG, and the ROADMAP "v1.0
  checklist" line it ticks or adds. A pull request does not edit `docs/CHANGELOG.md`,
  `docs/BACKLOG.md`, `docs/ROADMAP.md`, `docs/PHONE-CHECK.md` or `docs/QUESTIONS.md`; the fold after each store build
  moves the notes there. A phone check (only for a named risk only the phone can show, at most one per PR) is one file `docs/phone-check/<id>.md` and a parked question or
  lane one file `docs/questions/YYYY-MM-DD-name.md` (formats in their READMEs; `tools/pr_lists.py`).
- **Architecture.** A new activity, text, call, map target, sound, saved value or per-frame system plugs into the owner
  named in `docs/architecture/extending.md`, never a private copy. A needed workaround is marked
  `# WORKAROUND(arch)` and gets a row in `docs/architecture/tech-debt.md`; a new script gets a row in
  `systems.md` or `city-ai.md` (`tools/check_architecture.py`, verify step `architecture`). The PR says which owner it used.
- **Decision records** only for the global architecture (F, 2026-12-10): an owner or pattern
  across systems, a platform or export path, a quality tier or budget, a gate or CI rule, a
  pipeline tool everything depends on, a root cause that must never return. Format in
  `docs/architecture/decisions/README.md`. A feature's or fix's own choices go in its change note.
  `tools/check_decisions.py` only reminds.
- **Definition of done** is light or full by change kind (docs/WORKFLOW.md): light for content,
  text, site, docs, polish; full (verify, shots, bench, `--ios`) for gameplay, geometry and
  anything per-frame. Name what only the phone can show.

## Landmark and building models

Every build or refit follows the model-from-photos skill, whose "Gates" section holds F's rules
(turntable and facade sheets in the PR, shape first from the 3D view, the Night section, a photo
of every side; `tools/check_spec.py` rules S5 to S7 enforce them).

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

## Git

Work on your thread's branch; commit and push there, and merge your own PR as in "Work and
merging". Never force-push, rewrite published history or delete a remote branch. Never commit
`data/raw/`, `build/`, `shots/`, `game_*/` copies, logs, keys, device identifiers or personal data.
Subagents don't touch git unless their brief says so.
