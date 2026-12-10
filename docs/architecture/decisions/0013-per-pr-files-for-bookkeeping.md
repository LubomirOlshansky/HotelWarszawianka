# ADR-0013: Pull requests add one file each for bookkeeping; a weekly fold edits the big docs

- Status: accepted
- Date: 2026-11-12
- PRs: #665 (change notes), #1242 (fold into inboxes), the per-PR phone-check and question files (2026-12-03)
- Area: process
- Owner: docs/changes/ (tools/changelog.py), docs/phone-check/ and docs/questions/ (tools/pr_lists.py), docs/inbox/
- Guards: `changelog.py --check`, `pr_lists.py --check` and `--selftest` (CI, every PR)

## Context
`CHANGELOG.md`, `BACKLOG.md` and `ROADMAP.md` were the most edited files in the repo, and branches
merged main about twice per PR because of them. `PHONE-CHECK.md` and `QUESTIONS.md` did the same later.

## Decision
- One change note per PR (`docs/changes/YYYY-MM-DD-name.md`): the player's line, then optional
  Backlog, Roadmap and Decisions sections.
- A phone check is one file in `docs/phone-check/`, a parked question or lane one file in `docs/questions/`.
- A PR never edits `CHANGELOG.md`, `BACKLOG.md`, `ROADMAP.md`, `PHONE-CHECK.md` or `QUESTIONS.md`;
  the weekly fold moves notes there, `found:` lines to `docs/inbox/<lane>.md`, and keeps everything
  in `docs/archive/fold-YYYY-MM-DD.md`.

## Consequences
- Change notes are deleted by the fold, so a decision's why must live in a record (ADR-0001), not
  only in a note.

## Revisit when
The fold falls more than two weeks behind.

## History
- 2026-11-12: change notes. 2026-11-30: inboxes. 2026-12-03: per-PR phone and question files.
- 2026-12-06: written (backfilled).
