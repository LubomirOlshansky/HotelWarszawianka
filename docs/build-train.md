# How a store build is cut

When and how a store build is cut. Rewritten on 2026-12-20 after the week review: build 21 was
meant to start on 12–13 Dec, had about 14 "final" commits and 5 scope reversals, and was still
not uploaded on 20 Dec. Every addition restarted a 3–5 hour cut (re-bake, review, CI, phones).
A fixed scope at the cut, and a next build that is never far, end that.

**Status:** F answered on 2026-12-21: no scheduled builds and no automatic releases. F says when,
and then it has to be fast. "Train" below means one such build. Before the first cut, run `python3 -I tools/release_evidence.py --selftest` once on the Mac.

## 1. When, and what goes in

- **F says when.** Nothing starts a build but F's word in the release thread.
- **Scope = what is on main at the cut.** Nothing is held open for a PR. A PR that misses the cut
  goes into the next build. F can widen the scope before the cut; after it the scope is closed.
- **After the cut, only S1 fixes go in.** S1 means a crash, a lost save, or a blocked first
  10 minutes. Each one is cherry-picked onto the release branch, never merged from main. A wish
  or a finished model is not an S1, whoever asks.
- **A reminder, not a trigger:** at 15 open phone-check lines the release thread tells F a build is due.

## 2. The cut (the release thread, one per build)

1. **The commit:** the newest main commit that the daily review has accepted
   (`/mnt/project-files/code-review/checkpoint-accepted.txt`), with no open S1 in the log. The
   cheapest one is last night's nightly commit, because its nightly already ran. Otherwise run
   one review range from the last accepted sha (skill `codex` section 6). There are no tiny reviews per
   cherry-pick, unless it touches saves, platform/export or shaders.
2. **The release branch:** push `claude/release-bNN-<time>` at that commit. Dispatch `verify`
   and `nightly` on it (the commands are printed by `python3 -I tools/release_evidence.py
   --sha=FULL --branch=BRANCH`). A dispatched run on its own branch is never cancelled by
   main's next merge.
3. **The gate**, on the Mac: `tools/release.sh --ref=origin/BRANCH --notes=DIR`. Before touching
   the folder it refuses without CI evidence for that exact commit (`release_evidence.py`: the
   newest completed verify is green, and the nightly on the commit is green or red only on lines F
   allowed in `tools/release_known_red.txt`). Then it re-bakes and runs the local steps on the Mac
   (the long ones are already proven by that nightly; `streaming` only with `--thorough`).
   The Mac-only steps, each result on the release page:
   - `tools/verify.sh --ios`, and the bench on both city paths against the last build's numbers.
   - One 60-second run of the build exported with the release template, with no flags: the title,
     the city, and no error (TD-21, #798).
   - When `lane_graph.gd`, `traffic.gd`, `race_*.gd` or `tools/lane_links.py` changed since the last
     build: `tools/race_bench.sh` against `game/data/race_bench.json` (#762, #841).
   - When `foliage.gdshader` or the trees in `map_builder.gd` changed: the bench framed on Pole
     Mokotowskie (`--at=950,-850 --heading=60 --size=150`, by day, shadows on, High and Low; #857).
   - One rival race smoke run (`godot --path game --quit-after 7200 -- --race=6 --nosave`), and one
     REWANŻ run: lose, press REWANŻ, both cars back on the line (#862).
   - When `application/short_version` in `game/export_presets.cfg` moves, `config/version` in
     `game/project.godot` moves in the same commit (#875).

   A red step is fixed with an S1 cherry-pick, or its feature is switched off for this build.
   The build does not wait for a redesign.
4. **Phones:** start with `tools/phones_status.sh` (phones, lock state, disk). Install the store
   build itself (the same export flags) on F's phone and one Android, then do the first-10 hand check.
5. **Upload:** to the internal tracks (TestFlight internal, Play internal), on F's word for
   this train. External testers and invites only on F's own word, always.
6. **The release page:** `docs/releases/bNN.md` (template in `docs/releases/README.md`): commit,
   evidence, review accept, phones, upload, rows owed. It is the one place other threads read.
   Status goes there, not into thread messages.

## 3. Between builds

- **The daily red check** (docs/WORKFLOW.md) keeps main green, so a cut never finds a red
  that is days old.
- **No default a player feels changes between builds** without a phone-check line.
- **At each build the Waiting list of `docs/QUESTIONS.md` is triaged.** An entry older than two
  builds, whose default is built and blocks nothing, moves to Answered as "default stands".
- After the upload, one sitting with `docs/PHONE-CHECK.md`, top to bottom. Answered lines
  leave the page.
- **The fold.** After the upload the release thread runs `python3 -I tools/changelog.py --fold` and opens the
  result as one docs pull request (docs/changes/README.md).
