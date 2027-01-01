# How a store build is cut

When and how a store build is cut. Rewritten on 2026-12-20 after the week review: build 21 was
meant to start on 12–13 Dec, had about 14 "final" commits and 5 scope reversals, and was still
not uploaded on 20 Dec. Every addition restarted a 3–5 hour cut (re-bake, review, CI, phones).
A fixed scope at the cut, and a next build that is never far, end that.

**Status:** F answered on 2026-12-21: no scheduled builds and no automatic releases. F says when,
and then it has to be fast. "Train" below means one such build. The order of work is the skill `release`
(`.claude/skills/release/SKILL.md`); this page holds the rules and the reasons. Before the first cut, run `python3 -I tools/release_evidence.py --selftest` once on the Mac.

## 1. When, and what goes in

- **F says when.** Nothing starts a build but F's word in the release thread.
- **Scope = what is on main at the cut.** Nothing is held open for a PR. A PR that misses the cut
  goes into the next build. F can widen the scope before the cut; after it the scope is closed.
- **Main never freezes** (F, 2026-12-23). The build lives on its own release branch and is tested
  there; everyone keeps merging into main. The one cost is the queue: the release's runs share the
  runners with the pull requests and can wait up to about an hour in the evening.
- **After the cut, only S1 fixes and fixes of a red release check go in.** S1 means a crash, a lost
  save, or a blocked first 10 minutes. Each one lands on main first and is cherry-picked onto the
  release branch; main is never merged into it. A wish
  or a finished model is not an S1, whoever asks.
- **A reminder, not a trigger:** at 15 open phone-check lines the release thread tells F a build is due.

## 2. The cut (the release thread, one per build)

1. **The commit:** main's head at the cut. The upload waits until the review
   (`/mnt/project-files/code-review/checkpoint-accepted.txt`) covers it with no open S1: run
   one review range from the last accepted sha (skill `codex` section 6), started before the cut. There are no tiny reviews per
   cherry-pick, unless it touches saves, platform/export or shaders.
   A **rehearsal** a few hours earlier (the same runs on a branch from main) finds the red steps
   before the cut; main's own runs are mostly cancelled by the next merge.
2. **The release branch:** push `claude/release-bNN-<time>` at that commit. Dispatch `verify`,
   `nightly` and `release smoke` on it (the commands are printed by `python3 -I tools/release_evidence.py
   --sha=FULL --branch=BRANCH`). A dispatched run on its own branch is never cancelled by
   main's next merge.
3. **The gate**, on the Mac: `tools/release.sh --ref=origin/BRANCH --notes=DIR`. Before touching
   the folder it refuses without CI evidence for that exact commit (`release_evidence.py`: the
   newest completed verify is green, and the nightly on the commit is green or red only on lines F
   allowed in `tools/release_known_red.txt`). The local steps are not run again (2026-12-25): that
   nightly proves every one but `streaming`, which `--thorough` runs on the Mac with all the others.
   Extra steps, only when their files changed since the last build, each result on the release page:
   - `lane_graph.gd`, `traffic.gd`, `race_*.gd` or `tools/lane_links.py`: `tools/race_bench.sh` against
     `game/data/race_bench.json` (#762, #841), and one REWANŻ run: lose, press REWANŻ, both cars back
     on the line (#862).
   - `foliage.gdshader` or the trees in `map_builder.gd`: the bench framed on Pole Mokotowskie
     (`--at=950,-850 --heading=60 --size=150`, by day, shadows on, High and Low; #857).
   - `application/short_version` in `game/export_presets.cfg`: `config/version` in
     `game/project.godot` moves in the same commit (#875).

   Dropped on 2026-12-23, because something else proves the same: `verify.sh --ios` (`release.sh`
   archives the same Xcode project), the Mac bench on both city paths (the phone comparison in
   step 4), the 60-second run on the release template (`release smoke` without a
   picture, and the finished build on the phones with one; TD-21, #798) and the rival race
   run (the nightly's `race` step). None of them was run for build 22.

   A red step is fixed with an S1 cherry-pick, or its feature is switched off for this build.
   The build does not wait for a redesign.
4. **Phones:** start with `tools/phones_status.sh` (phones, lock state, disk). The finished
   build against the last one that shipped on the Samsung A56 (busy streets, a chase, the wide view, loading): this one
   comparison replaces the single benches that pull requests still owe. Then a look on an iPhone,
   and F's 10 minutes of play.
5. **Upload:** to the internal tracks (TestFlight internal, Play internal), on F's word for
   this train, asked for at the cut: with it `release.sh` runs once and F tries the same files the
   testers get; without it the upload run repeats the bake and the gate. External testers and invites only on F's own word, always.
6. **The release page:** `docs/releases/bNN.md` (template in `docs/releases/README.md`): commit,
   evidence, review accept, phones, upload, rows owed. It is the one place other threads read.
   Status goes there, not into thread messages.
7. **The progress page** for F (F, 2026-12-23): which steps are done, running, waiting or blocked, and what
   needs F. The link and the format are in the skill.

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

## 4. Where each check runs, and the way off the Mac

F asked on 2026-12-23 for a machine of its own, because the Mac also films reels, runs benches and holds the
phones. Measured on build 22: GitHub 1 h 43 min, the Mac gate about 2 h.

| Work | Today | Can it leave the Mac? |
| --- | --- | --- |
| `verify`, `nightly`, `release smoke` | GitHub, Linux | already there |
| the local steps once more in the Mac gate | the Mac | yes: the nightly on the same commit proves all of them but `streaming` |
| the city bake | the Mac | yes: CI bakes the same city on Linux; its look has to be compared once |
| the Android app | the Mac | yes: a cloud container built a real one on 2026-12-22 with a test key |
| the iPhone app | the Mac | yes, all but the signature: GitHub's Mac built it on 2026-12-25 |
| phone comparisons, looks on Metal, reels | the Mac | no: they need the phones on a cable or a real Apple GPU |

The order (1 and 2 are built, 2026-12-25; F answered 3 the same day: the Mac signs and uploads, no
key goes to GitHub):

1. `tools/release.sh` drops the repeated local steps (CI's results are the gate) and refuses to make
   an iPhone app from a folder that holds Android's bake.
2. The `release` workflow (`.github/workflows/release.yml`) bakes and builds both apps on GitHub
   **without any store key**. Below.
3. `tools/release.sh --github` starts that workflow for the release branch, fetches the apps, signs
   them on the Mac and uploads them. `--run=ID` uploads the same files again after a failed upload.
   **Opt-in until it has passed on the Mac**: sign with `--no-upload` first, then it becomes the default.
4. A second Mac only if the phones and the reels still get in each other's way after that. Never connect
   one to this repo as a self-hosted runner: a stranger's pull request could run code on it.

### The `release` workflow, measured on 2026-12-25

Two runs, 22 and 18 minutes from start to both apps, with free runners at once. GitHub's standard runners cost nothing for
a public repo. The summary of every run has these numbers again (`tools/runner_usage.py`).

| Job | Time | Peak memory | Disk added at the peak |
| --- | --- | --- | --- |
| city, iPhone fences (Linux, 4 cores, 16 GB) | 18 min | 4.5 GB | 1.1 GB |
| city, Android fences (Linux) | 15 min | 4.5 GB | 1.0 GB |
| Android app, 368 MB AAB, test key (Linux) | 2.5 min | 5.3 GB | 5.2 GB |
| iPhone app, unsigned Release archive, 420 MB, Xcode 26.6 (Mac, 3 cores, 7 GB) | 3.5 min | 4.4 GB | 2.5 GB |

The city baked on GitHub's Mac takes 23 min, so it is baked on Linux. `compare_mac_city` bakes it on both
and compares every saved mesh, collider and scene (`tools/city_compare.py`): 6,730 of 6,731
hold the same. The one that differs is The Tides' irregular window pattern (a rounding of `sin()`), listed as
known in that script. GitHub's Mac stood in for F's here.

What it does not prove: the signatures, an upload, and the look on a phone.

### Test apps for the phones

`.github/workflows/phone-app.yml` builds the Android test app of any commit, so that the Mac only installs
and measures. It is apart from the `release` workflow and uploads nothing to a store. `tools/phone_app.py`
has both ends:

1. `python3 -I tools/phone_app.py start --commit=FULL_SHA --suffix=perfNAME` from anywhere with GitHub access
   prints `run=ID`. For a pair on one phone start two builds with two suffixes. A change that only a
   measurement needs goes on a branch of its own, and that commit is built; a commit on no branch of this
   repository is refused, because the build runs its code.
2. On the Mac, `python3 -I tools/phone_app.py fetch --run=ID --commit=FULL_SHA --suffix=perfNAME --dir=DIR --keystore=JKS --alias=NAME`
   waits, downloads, decrypts and signs the app with the Mac's test key, and refuses one under the Play id.
   It installs nothing.

The app is the release template's, arm64, with typed fences and its city baked from that commit, without the
statistics key. Its flags come from `args.txt` and the fixed bench's result goes to `result.json` (paths in
`phone_app.py`); only the test app's copy of the game has that code, and `--nosave` is always on there. It is encrypted to the Mac's key from `release_github.py setup` and kept for 5 days.

### What GitHub needs for a store build

- **The apps stay private.** The repo is public, so an app is kept only encrypted to a key that
  exists on the Mac (`tools/release_github.py`), for 5 days, and only when a build number is given.
- **Once, on the Mac:** `python3 -I tools/release_github.py setup --stats-key=game/data/stats_key.json`.
  It makes the key pair and gives GitHub the public half (variable `RELEASE_PUBLIC_KEY`) and the
  play statistics' token (secret `STATS_KEY_JSON`; the token is in every shipped app, and it is no
  store key).
- **`game/icons` in the repo:** the four app icons. A numbered run refuses without them.
- **Godot's files** are checked against `tools/godot_checksums.txt` before anything runs them.
