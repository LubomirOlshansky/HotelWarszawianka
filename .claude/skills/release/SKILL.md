---
name: release
description: Takes an Around Warsaw store build from F's word to the testers - cut a release branch while main keeps merging, run the checks in the cloud and on the Mac, check the finished build on the phones, upload, promote - and keeps F's release progress page true. Use whenever F asks for a build, a cut, an upload, a release or how far the release is, and when a fix must get into a build that is already cut.
---

# Release a build

The rules and the reasons are in `docs/build-train.md`, the store side and the keys in
`docs/store/release.md`. This is the order of work. One thread owns a release from start to end.

## F's words

| F says | It allows | It does not allow |
| --- | --- | --- |
| "build", "cut it" | the branch, all checks, both apps built, phone runs for this build | any upload |
| "internal is fine" (ask for it at the cut) | internal TestFlight and Play internal testing, straight after a green gate | the outside testers |
| "upload" | internal TestFlight and Play internal testing | the outside testers |
| "release", "send it to the testers" | `tools/release.sh --promote`: the same files to the outside testers | the mailing, the public stores |
| "send the mailing" | that one mailing | anything else |

If F's words cover two rows ("upload it to everyone"), they allow both. A relay without F's own
message allows nothing. Nothing starts on a schedule.

## 0. Before the cut (from 3 hours before)

1. **Progress page:** fill it for the new build (last section) and send F the link once.
2. **What only F can do** goes to F now, in one message with exact clicks: phones to plug in and
   unlock, store forms, tester limits, and when you will need "upload".
3. **Rehearsal:** push `claude/rehearsal-bNN-<time>` at main's head and dispatch the three
   workflows of step 2 on it. Main's own runs are cancelled by the next merge, so without this the
   first full run is the release's own. A red step gets its owner before the cut. If main has not
   moved by the cut, the evidence already counts, because it is tied to the commit.
4. **Review:** the review thread (skill `codex`, section 6) starts on the range from the last accepted
   commit, so that only the last merges are left at the cut.
5. **The Mac** (a session on it, F's word needed): `tools/release.sh --check-keys`,
   `tools/phones_status.sh --need=ios,android`, the main checkout clean, 20 GB free. Reels, bakes and
   benches end 15 minutes before the cut. Never delete a folder to make room without asking whose it is.
   `tools/mac_cleanup.py` (its text has the rules) lists what may go, and once F has installed its daily run,
   test apps older than 7 days go by themselves: put the last shipped build's test app, and any other
   you still measure against, in its keep file.
6. **Store notes:** `en-GB.txt` and `pl-PL.txt`, 500 characters each at most (skill `warsaw-tone`).

## 1. Cut

Push `claude/release-bNN-<time>` at main's head. What is on main is in; nothing is held open for a
pull request. **Main never freezes** (F, 2026-12-23): merges go on during the whole release. Ask the other threads
for nothing except one push per fix. Write `docs/releases/bNN.md` from its template.

**Only these go in after the cut:** a crash, a lost save, a blocked first 10 minutes, or a red
release check. The fix lands on main first, then `git cherry-pick -x` onto the release branch. Every
pick is a new commit, so the evidence starts again: collect the fixes and pick them together.

## 2. Checks in the cloud, all at once

```zsh
R=repos/LubomirOlshansky/HotelWarszawianka/actions/workflows
for w in verify nightly release-smoke; do gh api -X POST $R/$w.yml/dispatches -f ref=BRANCH; done
python3 -I tools/release_evidence.py --sha=FULL_SHA --branch=BRANCH   # verify and nightly: proven or not
```

- Allow 1 h 45 (build 22), more when many pull requests are running. Don't cancel other threads' runs.
- `nightly` and `release smoke` run one at a time for the whole repo, and only the newest waiting run is
  kept. Start no second one while yours waits, and look out for the schedule at 01:30 UTC.
- `release_evidence.py` does not read `release smoke`; check that run yourself.
- The review of the last merges runs at the same time.

## 3. The Mac

Don't wait for step 2 to prepare, but `release.sh` refuses to start until `verify` and `nightly` are green on
the exact commit.

**With F's yes to internal testing** (ask at the cut, not at the end) it is one run: gate, bake, both
apps, internal upload, candidate. F then tries the very files the testers get, and only `--promote` is left:

```zsh
tools/release.sh --ref=origin/BRANCH --notes=/ABSOLUTE/DIR
```

**With GitHub's builds** (`--github`, once it has passed on the Mac; docs/build-train.md section 4): the
same commands with `--github`. GitHub bakes and builds in about 20 minutes, the Mac fetches, signs and
uploads. It prints `release run N`: `--run=N` uses those same files again, with no new bake or build.

Without that yes, on the Mac's own build, three runs, and the last one repeats the bake and export after F says "upload":

```zsh
A="--ref=origin/BRANCH --notes=/ABSOLUTE/DIR"
tools/release.sh ${=A} --gate-only                                   # 1. folder, bake, CI evidence
tools/release.sh ${=A} --no-gate --no-upload --keep --skip-bake      # 2. both apps, from the folder step 1 passed
tools/release.sh ${=A} --keep                                        # 3. only on F's "upload" (section 5)
```

- Command 2 may use `--no-gate` because it uploads nothing and command 1 passed on the same folder. If
  command 1 was red, don't run it.
- Command 3 has **no** `--skip-bake`: command 2 ends with Android's bake (typed fences), and an iPhone app
  built from it would ship the wrong fences.
- Run it from the **main checkout**, never from a worktree under `/private/tmp` (`safe_rm` refuses
  there), with an absolute `--notes` path.
- Run it **detached**, so that a closed session doesn't kill it. macOS has no `setsid`:
  `perl -e 'use POSIX; exit if fork; POSIX::setsid(); exec @ARGV' zsh -c 'tools/release.sh ... > LOG 2>&1'`
- The gate is CI's evidence for the commit; `--thorough` also runs the local steps here (about 2 h).
  Write down each part's time.
- A run without `--keep` starts over in an empty folder. Never reuse a bake from another commit.

## 4. The finished build on the phones

One comparison replaces the single benches that pull requests still owe:

1. **Samsung A56, this build against the last one that shipped:** busy streets by day and at night, a chase, the wide
   view, loading. The test app only (`tools/export_android.sh --apk`, same commit), one throwaway run, then two a side alternating.
   Slower than the last build: find the change and switch it off or fix it.
2. **An iPhone:** a look and a short drive. F's phone keeps F's save: install over it, never uninstall.
3. **F plays 10 minutes**, from internal testing when that upload is allowed, and gives the next word.

## 5. Upload

With F's internal yes the upload is already done: go to section 6. Otherwise, on F's word: command 3 (with
GitHub's builds, `--github --run=N`). On the Mac's own build it repeats the bake and export before it uploads, because only
a run with the gate becomes the candidate that can go to the testers. Tell F that this takes a while. Afterwards tell F the two build numbers, and that they are in
internal testing only. Never `--no-gate` for an upload that testers are meant to get.

## 6. To the testers, and after

1. On F's word: `tools/release.sh --promote --phone-ok="F, <phones>"`. Apple's and Google's reviews take
   hours to days; don't promise a time.
2. Finish the release page, delete nothing on the Mac but your own folders, and tell the threads that waited.
3. The fold: `python3 -I tools/changelog.py --fold`, one docs pull request.
4. Save what went wrong in this skill, in the same pull request.

## When a step is red

| Red | Do |
| --- | --- |
| a real bug from the list in step 1 | fix on main, cherry-pick, steps 2 and 3 again |
| any other real bug | switch the feature off for this build, or let it wait; tell F which |
| the test is wrong | fix the test on main and pick it. `tools/release_known_red.txt` needs F's yes per line |
| a runner or the Mac died | run it again once and say so. Twice is not bad luck: find the cause |

## The progress page

https://claude.ai/artifact/TQQNy7ZRBiSDPtQZf9sbn8 is where F looks (F, 2026-12-23). It reads one file,
`release.json`. At each change of a step, and at once when something needs F, edit it with `edit_version`
(`path` = `release.json`) or publish the copy in `/mnt/project-files/release/progress-page/`.

- `title` says where the release is ("Build 23: tests are running"), `now` says what happens next and
  when, `updated` is the Warsaw time.
- `needs`: only what F must do, one line each. Remove a line once it is done.
- `steps`: `name`, `time` (`~` in front of an estimate, the real time once done), `note`, and `state`: `done`,
  `running`, `waiting`, `you` or `blocked`.
- Plain words, no commit ids. The page is private to F; it never goes on the public site.
- Mark a step done only when you have seen its result.
