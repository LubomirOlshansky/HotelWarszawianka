# How the work is run

Around Warsaw is made by one person (F) and AI agents. This page says how work moves from an
idea or a note from the phone to a merged, verified change. The rules every session follows are
in `CLAUDE.md` ("Work and merging", "Model routing"); agents and skills are in `.claude/`. This
page does not repeat them.

## The loop

One item per thread: F's ask, a bug, or a backlog line.

1. **Plan** (only for a gameplay, design or UX change of about a day or more, or a new system):
   - **Research first** (F, 2026-12-13). Skill `design-research`: how comparable games solve the
     same problem (talks, postmortems, articles, forums) and what fits our game. The result is
     a brief of at most 2 pages with links, in `docs/research/`.
   - **Plan** (skill `make-plan`, F, 2026-12-25), linking that brief: owners from `docs/architecture/extending.md`, phases from
     quick wins up, estimates in agent days.
   - **Critique** (skill `critique`, agent `critic`) by a second Claude (Opus, high) that sees the plan and the code, not the
     author's opinion (Astra only for cross-system work or on F's word). Fable gives
     one final critique only when the plan is over a day of work or can't be undone.
   - Show F the plan before the build when it changes what the player sees or feels.

   Fixes, content, text, polish and docs skip this step.
2. **Build.** Prove the cause first: a measurement, a replay or a failing check comes before
   the change. A Codex run goes through skill `codex`.
3. **Check.** Run the definition of done below, open the PR, turn on auto-merge when nothing else is
   owed (step 4 included), and end the thread with the merge. The next item gets a fresh thread (CLAUDE.md "Work and merging").
4. **Play it.** For a change a player can meet, agent `play-tester` plays the finished branch from the
   title with touches only (skill `play-test`), the plain path and two or three wrong moments; a new
   quest, mission, activity, call or card gets the skill's whole break-it list (edge cases). A FAIL
   on the claim goes back to step 2; whatever else it finds goes to the area's owner. It runs beside
   CI, so it adds no wait.

- **Quality gates** (F, 2026-12-31): `docs/QUALITY-GATES.md`, one page. A visible change is merged only with a PASS of agent
  `crooked-check` on the pull request; it stands beside the best of its kind before F sees it; and what a rule repeats across the city starts with a sample.
  Modelling starts from `docs/design/street-rounds.md`.
- **Roads and performance before content.** A feature that breaks the phone's budget or sits on
  a broken road is not done, however good it looks.
- **The phone is the playtest.** Each report ends with what to try on the iPhone. Those notes
  become the next items.
- **Waiting on CI** (F, 2026-12-13): use one foreground wait of up to about 9.5 minutes (a poll
  loop, or `codex_run.py wait` for Codex), and post to F only when something changes. Don't
  spend a turn every 10 minutes repeating "still running".
- **The daily red check** (week review, 20 Dec 2026): every morning `python3 -I tools/ci_health.py`
  lists what is red on main (verify, nightly by step, release smoke, models, site, wiki), since when
  and who owns it. A red with no owner after 24 h gets a fix thread the same morning, and its known-red
  line (tools/ci_tier.py NIGHTLY_KNOWN_RED with a KNOWN_RED_UNTIL date at most two weeks out) names
  that thread. Red is never "normal": from 5 to 20 Dec the nightly was red every night, and its calls
  soak showed the missing Kebabulo call a day before F found it on the phone.
- **The weekly crash look** (2026-12-22): every Monday, with the red check, read Google Play Console →
  Monitor and improve → Android vitals (crash rate, ANR rate, by version and phone) and Xcode →
  Organizer → Crashes. They count the players who crash and never come back, whom our own
  `launch_lost` and `session_end how=lost` (docs/STATS.md) can't. Google's bad-behaviour limits are 1.09 % for crashes and
  0.47 % for ANRs. Compare with PostHog's `launch_lost` by `stage`, `exit` and `device_model`; a cause
  seen on two phones or more gets a fix thread, ranked by players hit.
- **The weekly dead code hunt** (F, 2026-12-24; Wednesdays, a scheduled task):
  `python3 -I tools/dead_code.py --open=lubomirolshansky/hotelwarszawianka` lists functions, constants, scripts,
  sounds, pictures, data and tools that nothing uses. It only lists, so check every row by hand: who
  would have called it, is the name put together at run time, did somebody plan to use it soon.
  Delete what is truly dead with its comment, and what only it used (run the tool again). Leave
  alone the rows marked `new` or `open`, the areas a running thread is rebuilding, and a function
  only the checks call (`test-only`) unless its check goes too. A row checked and left gets a line with
  the reason in `tools/dead_code_keep.txt`. A dead row whose comment says it should work is a bug to
  report, not code to delete. One pull request a week, no change to what the game does.
- **Audit checklist first** (F, 2026-12-13): a PR that needs the audit's GO asks for the
  audit's checklist when it opens, or before the build for a big change, and brings that
  evidence (shots, timings, counts) in one go. A condition raised after that must be S1-level,
  or it becomes a follow-up row.

## Reels: model the place first, then shoot (F, 2026-12-18)

Why: `docs/research/2026-12-18-reel-remodel-workflow.md`. The night-drive reel took more than 11
days and six shoot rounds without a final cut. The reels whose models were merged before the shoot
finished in 2-3 days.

1. **Brief.** The reel thread writes the numbered shot list, one place per shot, in a **shot ledger**:
   `/mnt/project-files/<reel>/shots.md`, with columns # | place | address and x,z | status | owner
   thread | sha | F's verdict. The ledger is the only list of shots. F's picks and fixes go into it in
   the same turn they arrive, and every reply about shots refers to the ledger's numbers.
2. **Scout, once.** One cheap still per shot (cloud, 540p, the reel's time and weather, the car in
   frame at the shot's framing). F marks each one keep, fix or drop in one pass. Each place becomes
   READY, MODEL or DROP. Don't shoot video to find out what is missing.
3. **Model in an owner thread.** Every MODEL place goes to one modelling thread per area (ask the
   coordinator). That thread pins the place's identity before anything else: address, game x,z,
   which side of the street it is on, and a street photo showing the house number. Then it builds by
   the `model-from-photos` gates, opens a PR, merges it, and sends the reel "place ready: <sha>". It
   models what the shot shows: the hero building in full, and neighbours only where the scout still
   shows them wrong. A wider remodel is F's choice.
4. **The reel thread never models.** No stand-in, film-only box, branch-only facade, sign or light,
   in the cloud or on the Mac. Anything that changes how the city looks is a game change in its
   owner's PR. Reel tools are fine and stay reel-side: camera paths, a held clock, a posed car,
   hiding actors, crowd holds, the grade. They are committed (a `promo_*` rig behind a flag merged
   to main, or `tools/reel/`), never a shell variable on one machine.
5. **Shoot READY places only**, on main or a merged sha (a still-shot reel: `tools/still_place.py film` checks it), while other places are still being
   modelled. Each round is one numbered take video, with the car always driving and in frame.
   A changed concept (route, length, grade) after a shoot round goes to F as a choice, with what it
   costs to re-shoot.
6. **Cut** from the ledger's picks. The type of the reel, its length and its one page are in skill `shoot-video`; no draft or film goes to F before skill `reel-check`.

## Playtesting and the bug log

Two testers, two jobs. **play-tester** asks of one finished change "does it really work?", in the
cloud, before the merge. **Autopilot** hunts for bugs in free play on the Mac, after the merge.

Free play is tested with **Autopilot** (an AI player in the Godot editor on the Mac; skill
`autopilot-playtest`), by the plan in `docs/PLAYTEST.md`. Findings go into its bug log as
`PT-<n>`, one fix thread per confirmed bug. Runs cost Aura credit, so ask F before running more
than three rows at once. **Autopilot never gates a merge** (F, 2026-11-08).

## Review sheet, status page, resumable bakes

- **Review sheet.** A look change takes the same fixed cameras before and after (`--cam=X,Z --yaw=
  --size=`, see the screenshot-review skill): `tools/shots.sh --set=... --tag=before` on main,
  then `--tag=after`, then `python3 -I tools/shot_sheet.py BEFORE_DIR AFTER_DIR`. The PR shows
  that one sheet.
- **Status page.** `python3 -I tools/status_page.py` writes `build/status/index.html`, a map of
  the ranked places coloured by stage. A row that lands without a dot needs its map name in that
  script's `ALIASES`.
- **Resumable map bake.** `tools/bake_all.sh --resume` skips the steps that already finished.

## The documents

| Document | Holds | Updated |
| --- | --- | --- |
| `docs/DEVELOPMENT.md` | a short index; the full reference is `docs/archive/DEVELOPMENT-full.md` (read a section, never the whole file) | a note in the matching section when a flag or behaviour changes |
| `docs/changes/` | one change note per PR (`docs/changes/README.md`) | every PR adds its own file |
| `docs/ROADMAP.md`, `docs/BACKLOG.md`, `docs/CHANGELOG.md` | the v1.0 checklist, the issues found, the player's lines by day | only the bookkeeping PR after a store build, from the change notes |
| `docs/QUESTIONS.md`, `docs/PHONE-CHECK.md` | parked questions and lanes, what only the iPhone can show | a PR adds one file in `docs/questions/` or `docs/phone-check/`, folded in after a store build |
| `docs/research/` | design research briefs (skill `design-research`) | one file per planned change |
| `docs/DEMO.md` | the demo plan and milestones | when the plan changes |
| `docs/build-train.md` | when and how a store build is cut | when the build steps change |
| `CREDITS.md` | data and asset licences, add-ons | with every new source |
| `.claude/skills/screenshot-review/art-bible.md` | the art bible | only with F's agreement |

## Definition of done

There are two sizes, picked by the kind of change.

**Light** (content, text, site, docs, object polish, tooling, and small fixes that touch no driving, map geometry or per-frame code):

1. CI's **gate** is green, and `tools/verify.sh --only=` passes for the checks the change touches.
2. A visible change was seen in one phone-size shot (2532x1170).
3. There is a change note, and CREDITS lists anything new from outside.

**Full** (gameplay, driving feel, police and AI, map geometry, roads, streaming, anything per-frame or adding geometry, materials or lights, anything for the phone):

1. **It works.** `tools/verify.sh` passes, and the item's own checks pass with numbers. **gate** is green on the PR's head. A red **gate** on main stops the line: it is fixed or reverted before anything else merges.
2. **It was seen.** There are phone-size before and after shots (2868x1320 for HUD work), on both city paths when the map builder changed.
3. **It fits the phone.** The bench before and after is within the "Performance budgets".
4. **It ships.** `tools/verify.sh --ios` gives BUILD SUCCEEDED at the end of the work.
5. **It is written down.** There is a change note, an archive note for a new flag, and CREDITS for anything new.
6. **It is honest.** Whatever only the phone can tell (feel, heat, sound, touch) is named, and every default taken is listed.

**Landmark code** (`landmarks.gd`, `facade_kit.gd`) adds two things to either size:
- A facade element comes from the kit or is added to it (verify step `facadekit`).
- A change meant to leave other sites alone proves it in the PR with `tools/site_parity.py`.

## CI by change kind

`tools/ci_tier.py` reads the paths a PR changes and picks the highest tier any of them asks for.
A path no rule knows is `full`.

| Tier | Paths | CI runs | About |
| --- | --- | --- | --- |
| docs | `docs/` text, `site/`, `wiki/`, `.claude/`, root `*.md` | the Python checks in the `tier` job | 1 min |
| content | dialogue, audio, art, `game/data` the city build doesn't read, helper tools no map step uses (`QUICK_TOOLS`) | `quick` | 13 min |
| code | gameplay and check scripts, fonts, the rules data gameplay reads (`CODE_DATA`) | `quick` + the prebuilt city smoke runs | 20 min on a city cache hit |
| landmarks | landmark, model, sign and prop code and data | code + `landmarks` | 20 min on a cache hit |
| full | `game/map/`, the rest of `tools/`, the map builder, streaming, shaders, `.github/`, anything unknown | every group | median 54 min wall on PRs |

- A PR that only registers a new check keeps the tier of its other paths, and its new map steps run in a "new checks" shard.
- **Main runs the full set** after merges, one run at a time. **Green is one check, `gate`.** **Red main stops the line**: one fix thread, and revert first when the fix is not obvious.
- `city.yml` warms the derived city cache on main in its own queue. Verification restores the
  exact key when it can and still bakes on a miss. The tier selftest checks that both workflows
  use identical city setup steps.
- **A new check** gets one line in `tools/ci_steps.txt` (then `python3 -I tools/ci_tier.py --fix`) and its case in `tools/verify.sh`.
- **A new `game/data` file or tool** starts as `full`. Add it to its list in `tools/ci_tier.py` in the
  same PR when no bake or map step reads it; the selftest fails when one does.
- **Before the push**, `tools/prepush.py` (a hook in `.claude/settings.json`) runs the `tier` job's text
  checks and compiles the changed scripts. `NW_PREPUSH=off git push` skips it, for a branch that is red on purpose.
- Group `local` runs only in the nightly (`.github/workflows/nightly.yml`) and in the build gate.
- A CI job runs two map steps or three quick steps side by side (`tools/ci_lanes.py`). A step that judges real time and fails beside others goes in its `ALONE` list.
- When a job grows past about 30 min, re-measure from a main run and add a part (`QUICK_PARTS`, `FULL_SHARDS` in `tools/ci_tier.py`).

## Milestone gates

Each gate is a **build that plays on the iPhone**, not a list of tasks. If a gate slips, cut
scope; never skip the testing.

| Gate | Passes when |
| --- | --- |
| **Foundations** | no known road defect class left (checks count zero); the river is off-limits; 60 fps on F's iPhone within budget; the HUD sized for the phone |
| **Demo** | the docs/DEMO.md area at final quality; every activity playable start to finish; day and night; all text Polish + English; outside players finish the first ten minutes without help |
| **TestFlight** | no crash or soft-lock in repeated sessions; settings and save survive updates; onboarding; licences checked; no tracking; a channel for testers' notes |
| **Launch** | the v1.0 device pass (iPhone 13 to current: 60 fps, memory under 1.5 GB, load under 4 s), store assets and review notes |

### The build train

When and how a store build is cut (the review covering it, the Mac build gate, F's yes, the
phone-check sitting) is in `docs/build-train.md`; the order of work is skill `release`.
