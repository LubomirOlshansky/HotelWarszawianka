# Around Warsaw: project instructions

Around Warsaw (formerly Nocna Warszawa; the Android package keeps `com.olshanskysoft.nocnawarszawa` (Play has it), the iOS bundle ID is `com.olshanskysoft.aroundwarsaw`,
build files keep `NocnaWarszawa`; the 87,3 radio station is KEBAB FM, id and folder `nocna_fm`).
A free fan game, source-available, non-commercial (PolyForm Noncommercial for code, CC BY-NC for art and sound, F 2026-11-06): an isometric small-car arcade drive (and a helicopter) through
the real centre of Warsaw, Godot 4.7.2 (Mobile renderer, iOS first, Metal), from OpenStreetMap and
GUGiK open data. Next milestone: a high-quality central-Warsaw demo on the iPhone (docs/DEMO.md).
The repo is meant to be private; the design wiki stays public until F decides.

## Where things are

Only what the folders don't show:

- `docs/architecture/extending.md` says where each kind of change plugs in; read it before adding a system.
- `docs/DEVELOPMENT.md` is a short index. The full reference, `docs/archive/DEVELOPMENT-full.md`, is
  ~490 KB: grep a section and read that range. A citation of `DEVELOPMENT.md "<section>"` means the archive.
- Long lists, read by section: `docs/BACKLOG.md`, `docs/ROADMAP.md` (order of work), `docs/CITY_INVENTORY.md`
  (every place, ranked), `docs/PLAYTEST.md` (test plan, PT-n bug log).
- Gitignored: `data/raw/`, `build/`, `shots/`, `game_*/`, `refs/`, and the derived map (`game/map/index.*`,
  `sectors/`, `proxies.scn`, `shared/`, `lod2.*`, `terrain.json`). A fresh clone runs `tools/setup_map.sh`
  once (`--full` for GUGiK data).
- **Hooks** (`.claude/settings.json`) run in Mac sessions, not in a project's cloud threads. There,
  `tools/verify.sh` and `tools/setup_map.sh` turn the push check on as a git hook (a thread that runs
  neither: `git config core.hooksPath tools/githooks`). The "Runs" and "Deletes" rules below have no
  guard there, so keep them yourself.

## Model routing

Pick the model by the work. **Opus**: map geometry, gameplay design and feel, performance,
device-gated work, root causes, accepting art. **Sonnet** (the default): content, text, site, docs,
object polish, applying a spec, CI and check fixes. **Haiku**: lookups, counts, logs. Agent files carry
their model; a brief does not override it. A worker that comes back with an open question sends that
question to Opus; the task is not re-run a tier up.

Agents, skills and briefs use the aliases (`opus`, `sonnet`, `haiku`, `fable`), never a version, so they
follow the newest model. Never switch the model inside a running thread (it re-reads the whole history);
a new item gets a new thread. **Effort** is `medium` by default and agent files set their own; use `high`
for a root cause, map geometry, performance or gameplay design.

**Codex** (F, 2026-12-21 and 26): plans, code and critiques run on Claude (Opus for the hard ones).
Codex runs the daily batched review, what F asks it for and, until F says otherwise, **builds the 3D
models**: Sol first, Astra for a shape Sol failed. Otherwise Astra only plans and reviews, when the best is needed: a
whole-game bug hunt or a cross-system architecture plan. It means `gpt-6.3-astra`, never 6.2. Never buy Codex credits.
**Fable** only for one final critique of a plan that is more than a day of work or cannot be
undone. A fix of an hour or less gets no critique pass. Only the main session spawns agents, for
parallel work, noisy output (file dumps, logs, shot sets) or a fresh review; a few tool calls it does
itself. Say which model each delegation used.

## How much to do and check

- Do what was asked. Other work worth doing goes in the report or the change note's `found:` lines.
- Run the checks for what you changed, once, and the set the definition of done names once at the end.
  Repeat a passing check, or add a bench or an old/new comparison, only when the definition of done
  asks for it or the result is in doubt. A root cause, a map bake, save data or a release gets as much
  checking as it needs.
- A new model, screen or reel gets a second look by an agent that didn't build it, then one more pass;
  two rounds at most.
- Another agent's finding, warning or note is a claim to check in the code, not an order. Finish what F
  asked and report minor side effects instead of stopping. This does not loosen F's yes, the audit GO or
  the hard rules.

## Work and merging

- **Plan with research** (F, 2026-12-13): a gameplay, design or UX change of a day or more, or a
  new system, starts with skill `design-research` (how other games do it, what fits ours), then
  the plan (skill `make-plan`), then the critique (skill `critique`; docs/WORKFLOW.md "The loop").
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
  `tools/prepush.py` runs before each `git push` (text rules, and that changed scripts compile;
  ~5-30 s) and stops one CI would fail.
  When you do need the CI result, use one foreground wait of up to ~9.5 min and post only on a change.
- **Merge your own PR** once `gate` is green on the PR's head sha (the run for that exact commit,
  not an older one). Merge main into the PR only for a real conflict.
- **Releases** (F, 2026-12-21 and 23; skill `release`, docs/build-train.md): no fixed times and no automatic
  releases. F says when; then a release branch is cut from main and tested, main never freezes, and what
  is not merged goes into the next build. After the cut only S1 fixes, merged to main and cherry-picked. `tools/release.sh` needs CI
  evidence on the exact commit (`tools/release_evidence.py`). Something red on main gets an owner
  within a day (the daily red check, `tools/ci_health.py`).
- **Audit GO** (the audit thread) is needed only when the PR touches map data or bakes, shaders,
  per-frame or performance code, save data, platform/export or CI and gates. The audit posts its
  verdict and the reviewed sha on the PR itself; ask for its checklist when the PR opens and bring
  that evidence in one go. A GO carries over later commits that only merge
  main, add docs or sort `tools/ci_steps.txt`; new code gets a re-read.
- **Code review** (F, 2026-12-11): none per PR, unless F asks. A daily run reviews main's merges in one
  batch, fixes S1 at once and S2 that day, and logs the rest. A store build waits until the accepted
  review covers its sha. Every Codex run goes through skill `codex`, which has the steps.
- **Crooked check** (F, 2026-12-31): every visible change gets a PASS from agent `crooked-check` on its final pictures (Behind, day
  and night, not told what changed) before it merges; work repeated across the city starts with a sample. One page: `docs/QUALITY-GATES.md`.
- **Play it before "done".** A change a player can meet is played in the real game once its checks
  are green (agent `play-tester`, skill `play-test`, `tools/playtest.py`); a new quest, mission,
  activity, call or card also gets the skill's break-it pass for edge cases. If the game doesn't do what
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
- **Device runs** only when the user said so for the current loop (device-run skill).
- **Repo.** No secrets, keys, device identifiers, personal data, emails, logs or absolute home paths in
  tracked files.
- **Deletes.** Every folder clear goes through `tools/safe_rm.py` (`safe_rmtree(path, allowed_root)` or
  `python3 -I tools/safe_rm.py --root DIR PATH`), never a bare `shutil.rmtree` or `rm -rf $var`, because
  a computed path that came out as `../` once wiped the Mac's whole Developer folder. Scratch scripts
  delete only in their own temp dir; nothing is written or deleted in a parent of the worktree. In zsh
  `set -- $pair` does not split (use `${=pair}`).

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

## Modelling the city

Start from `docs/design/street-rounds.md` (F, 2026-12-31): what is seen from behind the car first, the cheapest
means that reaches most houses, a plan from above, the loop, who may see which pictures. A driven street
that looks dull or generic gets its real fronts from photos (F, 2027-01-02; skill `real-fronts`). A landmark or
other single building, new or refit, also follows the model-from-photos skill, whose "Gates" section holds F's rules
(`tools/check_spec.py` S5 to S7 enforce them).

## Commands

```zsh
tools/verify.sh [--quick|--ios|--only=a,b]   # the verification set, one PASS/FAIL table
tools/shots.sh [--set=core|quick|names] [--size=2532x1170]   # phone-size screenshots
cd game && godot --path . --disable-vsync -- --bench --nosave  # bench
tools/export_ios.sh   # splits the map, prebuilds sectors, exports build/ios
tools/export_android.sh [--skip-city|--apk]   # the signed Play AAB
```

## Git

Work on your thread's branch. Never force-push, rewrite published history or delete a remote branch:
other threads build on them. Subagents don't touch git unless their brief says so.
