---
name: codex
description: "Runs OpenAI Codex (Sol by default, Astra 6.3 rarely) for Around Warsaw: sign-in, briefs, read-only hunts, reviews and critiques, builds in a worktree, the daily batched code review (tools/codex_review.py), and verifying, logging and fixing what Codex finds. Use whenever a thread calls Codex for anything."
argument-hint: "[review --checkpoint=FILE | --pr=N] | [start --brief=FILE ...]"
---

# Codex (F 2026-12-13, Codex/skills plan; replaces codex-review)

One way to run Codex in every thread. The scripts hold the flags; this file holds the judgment.

## 1. Pick the model

- **Sol** (`--profile=sol`, gpt-6.2-sol, high): the default. The daily review, **building 3D models, kits and rows of street data** (F, 2026-12-26, until F says
  otherwise), and any other build, review or critique F asks Codex for. Who does what: CLAUDE.md "Model routing".
- **Astra** (`--profile=astra`, gpt-6.3-astra, high, never 6.2): only a whole-game bug hunt, a
  cross-system architecture plan, a shape Sol failed, or F's word. It costs about 3x Sol's share of the week.
- Fable (Claude) only for one final critique of a plan over a day or one that can't be undone.
  Never buy Codex credits. `python3 -I tools/codex_run.py usage` shows the week's use.

## 2. Sign-in (tools/codex_auth.py)

`codex_run.py` and `codex_review.py` sign in by themselves: the newest of the env var
`CODEX_AUTH_JSON_B64`, the live copy on the project mount (`/mnt/project-files/.codex-auth/`) and
`~/.codex/auth.json`. A refresh is copied back to the mount while you wait, so every thread keeps
working. Install the CLI first if missing: `npm i -g @openai/codex`.

- On a sign-in error the run is re-synced and restarted once by itself.
- If it still fails: run `python3 -I tools/codex_auth.py relogin` in the background, post the
  code and https://auth.openai.com/codex/device to F, wait. The result serves every thread.
- Never print, attach, commit or copy the login anywhere else. Never seed the cloud from the
  Mac's own login (the two would rotate each other out). `codex_auth.py status` shows dates only.

## 3. Write the brief (under 2 KB of task text)

Goal; the files or areas in scope (one `scope-*.md` per parallel part, split by owner so two
parts don't own one cause); the questions; what is already known (point at
`/mnt/project-files/code-review/log.md`: "read it, don't re-report"); what done looks like. The
script prepends the hard rules (no git writes, no deletes outside the tree, `--nosave`, renderer
steps left to Claude, findings table first, S1 needs a repro, no quotas, final message under
about 25 KB) and the commit. Repo rules a task needs (the facade-kit rule for buildings, the
architecture owner for a new system) go in the brief. **Modelling**: a closed job with one owner file; what Google's pictures show goes in as text and measures, never
as a picture or a folder; start memory and the switch for the part are named (docs/design/street-rounds.md sections 5 and 6).

## 4. Run and wait

```zsh
OUT=build/codex/$(date +%Y%m%d)-SLUG
python3 -I tools/codex_run.py start --out=$OUT --brief=brief.md [--scope=scope-a.md ...] [--profile=astra]
python3 -I tools/codex_run.py wait --out=$OUT        # returns in under 10 min; call again until done
python3 -I tools/codex_run.py resume --out=$OUT --part=a   # a part cut by a container restart
```

- Keep the turn alive with `wait` calls; a run left in the background dies minutes after the
  turn ends. Post to F only when something changes, not after every wait.
- Read only `out-*.md`; events and logs stay in their files.
- **Builds** (`--mode=build`) run only in their own worktree (`git worktree add ...`,
  `--cwd=THAT`), at most 2 at once; read-only runs up to 4. Codex cannot open Xvfb: after a
  build the thread runs the renderer steps (bake_city, shots, turntable, closeups) once.
- Keep worth-keeping outputs in `/mnt/project-files/codex/DATE-SLUG/` (copy them; `-o` cannot
  write to the mount). Google imagery never goes there.

## 5. Verify, log, fix

1. **Don't read big outputs in the main thread.** One subagent (Sonnet) per `out-*.md` checks
   each finding in the code (confirmed / not a bug / already fixed on main or in an open PR) and
   returns at most 3 KB. Opus checks only S1 and disputed rows. Codex is often right on the
   mechanism and wrong on reachability; Astra over-rates S1 (13 rated, 1 held on 12 Dec).
2. **One log for every Codex source** (daily review, hunts, design reviews, diff reviews):
   `/mnt/project-files/code-review/log.md`, one row per cause: date, id, severity, finding,
   owner thread, status, PR. Read it first; a row another thread owns is not taken again.
3. **Fix** S1 at once, S2 the same day, small S3 in the same PR. Root cause plus a guard
   (CLAUDE.md "Checks"). A Sol build may make the fix: give it the rows, the files and "confirm
   with a failing check first". The usual gate and audit rules apply.
4. **Report** in plain words: found, fixed (PR links), dropped and why.

The build loop: Opus plans, Sol builds in a worktree, the thread reads the builder's own test, runs the checks
and renderer steps, Opus accepts. An Astra review of the diff only on F's word or for a
cross-system change.

## 6. The daily code review (CLAUDE.md "Code review")

No Codex review per PR. One batched read-only Sol run per area over main's merges since the
checkpoint, so interactions between PRs are seen.

```zsh
CP=/mnt/project-files/code-review/checkpoint.txt
python3 -I tools/codex_review.py --checkpoint=$CP          # the daily run (catches up missed days)
python3 -I tools/codex_review.py --pr=1509                 # one PR, only when F asks
python3 -I tools/codex_review.py --accept --checkpoint=$CP # after section 5 is done for the batch
```

- The checkpoint moves (collected) only when every part ended with `REVIEW-DONE:`; re-run a
  failed part with the same command. A part at the 12-finding cap gets a `--range` follow-up.
- `--accept` marks the batch verified and logged (`checkpoint-accepted.txt`). **A store build
  waits until the accepted sha covers it** and the log has no open S1; if not, run
  `--range=<accepted>..<build sha>` first.
- Output: `build/review/<stamp>/`; copy the outputs to `/mnt/project-files/code-review/<date>/`.
- Paths no area covers are printed: add them to `AREAS` or `QUIET` in the script.
- The standard brief is `review-brief.md` beside this file; change it there.

## Not here

No skill per run kind, no Codex agent files, no dedupe database: the log and this file are enough.
