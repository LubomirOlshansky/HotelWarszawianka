---
name: codex-review
description: Runs one batched Codex (Sol, high) code review over merged main or named PRs with tools/codex_review.py and the standard brief, then verifies and fixes the real findings. Use for the daily review of a day's merges, when asked for a Codex review, or before merging a PR in an audit area.
argument-hint: "[--since=24h | --range=A..B | --pr=N]"
---

# Codex review

One standard brief, one Codex run per area (gameplay, render, map, tools), findings in files.
A day's merges are reviewed together, so interactions between PRs are seen.

## 1. Run

```zsh
python3 -I tools/codex_review.py --since=24h        # the daily batch over main
python3 -I tools/codex_review.py --pr=1509           # one PR (open or merged)
python3 -I tools/codex_review.py --since=24h --dry-run   # only write the briefs
```

- Login: env `CODEX_AUTH_JSON_B64` (written to `~/.codex/auth.json` only, never printed, never in
  the repo). `npm i -g @openai/codex` if `codex` is missing. Never buy credits.
- Model: Sol at high effort (the default). Astra (`--model=...`) only for a whole-game hunt or a
  cross-system plan. A run of a day's merges takes ~10-20 min; runs go in parallel.
- Output: `build/review/<stamp>/out-<area>.md` (gitignored). Copy the summary you keep to
  `/mnt/project-files/code-review/` in a cloud thread.

## 2. Act on findings

1. **Verify each finding yourself in the code** before acting: Codex is often right on the
   mechanism and wrong on reachability. Mark each: confirmed / not reachable / already guarded.
2. Fix confirmed S1/S2 at the root cause with a guard (CLAUDE.md "Checks": extend an existing
   `check_*.gd` first). One PR per area or per related group, with a change note.
3. S3 and design questions: list them in the change note's Backlog section, or park a question
   file (`docs/questions/`) when F has to choose.
4. Report in plain words: what was found, what was fixed (PR links), what was dropped and why.

## 3. Brief

`brief.md` beside this file is the standard brief; the script adds the commit list, the area's
questions and the other merges of the span. Change the brief here, not per run.
