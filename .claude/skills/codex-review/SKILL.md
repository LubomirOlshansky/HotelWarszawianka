---
name: codex-review
description: Runs the batched Codex (Sol, high) code review of main's merges (the daily run, from a checkpoint) or of named PRs with tools/codex_review.py, then verifies, logs and fixes the real findings. Use for the daily review, before a store build, or when F asks for a Codex review of a PR.
argument-hint: "[--checkpoint=FILE | --range=A..B | --since=24h | --pr=N]"
---

# Codex review (CLAUDE.md "Code review", F 2026-12-11)

No Codex review per PR. One batched run per area (gameplay, render, map, platform, tools) over
main's merges since the last reviewed sha, so interactions between PRs are seen. The audit GO for
risky areas stays as it is.

## 1. Run

```zsh
CP=/mnt/project-files/code-review/checkpoint.txt         # the last reviewed main sha (cloud)
python3 -I tools/codex_review.py --checkpoint=$CP         # the daily run: everything since it
python3 -I tools/codex_review.py --pr=1509                # one PR (open: base..head; merged: its commit)
python3 -I tools/codex_review.py --checkpoint=$CP --dry-run   # only write the briefs
```

- Login: env `CODEX_AUTH_JSON_B64` (written to `~/.codex/auth.json` only, never printed, never in
  the repo). `npm i -g @openai/codex` if `codex` is missing. Never buy credits.
- Model: Sol (`MODEL` in the script) at high effort, at most 4 runs at once, 45 min each. Astra
  only for a whole-game hunt or a cross-system plan.
- The checkpoint moves to the reviewed sha only when every part ended with `REVIEW-DONE:`. A
  failed part: re-run the same command (a missed day is caught up the same way, weekends too).
- Output: `build/review/<stamp>/` (briefs, `out-<part>.md`, `manifest.json`; gitignored). Copy the
  outputs to `/mnt/project-files/code-review/<date>/`. A part that says it hit the 12-finding cap
  gets a follow-up run of that part alone (`--range` of its commits).
- The script names changed paths no area covers: add them to `AREAS` or `QUIET`.

## 2. Act on findings

1. **Verify each finding in the code** before acting (Codex is often right on the mechanism and
   wrong on reachability): confirmed / not a bug / already fixed on main or in an open PR.
2. **Log** every confirmed finding in `/mnt/project-files/code-review/log.md`: date, id,
   severity, one line, owner (this thread), status, PR. Read the log first: a finding another
   run already took is not taken again; open rows from earlier days carry forward.
3. **Fix** confirmed S1 at once (a fix PR, or a revert of the PR that caused it); S2 the same day;
   S3 in the same PR when small, else a Backlog line in the change note. Each fix removes the
   root cause and is guarded (CLAUDE.md "Checks"). A worker (Codex Sol build in a worktree) may
   make the fixes; give it the finding, the files and "confirm with a failing check first".
   Small PRs by area; the usual gate and audit GO rules.
4. **Report** in plain words: what was found, fixed (PR links), dropped and why.

## 3. Before a store build

The coordinator checks that the checkpoint covers the build's sha. If not, run the review on
`--range=<checkpoint>..<build sha>` first; no open S1 in the log.

## 4. Brief

`brief.md` beside this file is the standard brief; the script adds the reviewed sha, the commit
list, the area's questions, the span's other commits and every changed path. Change it here.
