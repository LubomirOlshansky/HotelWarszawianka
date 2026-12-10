# ADR-0001: Technical decisions are recorded as one file each, and a PR that makes one writes it

- Status: accepted
- Date: 2026-12-06
- PRs: this record's pull request
- Area: process
- Owner: docs/architecture/decisions/, tools/check_decisions.py
- Guards: verify step `decisions` (format, index, and `--changed` in CI)

## Context
The why of the code was spread over `decisions.md` (a short table last grown on 2026-11-26),
`TECHNICAL_DESIGN.md`, `tech-debt.md`, 600+ change notes, pull request bodies and project memory.
The notes are folded weekly and deleted, PR bodies are not in the repo, and memory is not read by
every session. A later optimisation or a regression fix could not see why something was built a
given way: TD-10's ladder of `extends` (2026-11-15) was a sound split for review but no record
said what it cost at load time, and it crashed every Android phone three weeks later (ADR-0002).

## Decision
- One Markdown file per decision in `docs/architecture/decisions/` (context, decision,
  consequences, revisit when, history), indexed in `docs/architecture/decisions.md`.
- A pull request that touches the decision-bearing paths (`DECISION_PATHS` in
  `tools/check_decisions.py`) adds or changes a record, or writes `## Decisions` / `- none: why`
  in its change note. The check cannot see every decision, so the README's list of kinds applies
  to every PR.
- The short table rows of `decisions.md` stay in force; the key decisions from 2026-11-12 to
  2026-12-06 are backfilled as ADR-0002 to ADR-0019.

## Consequences
- One more small file in a deciding PR; nothing in a PR that only applies a rule.
- `changelog.py` accepts a `## Decisions` section; the weekly fold prints it and keeps it in the
  fold archive like the others.

## Revisit when
The path list catches mostly PRs with nothing to record (then narrow it), or decisions keep
landing without a record (then widen it).

## History
- 2026-12-06: written (F asked for every technical decision to be recorded).
- 2026-12-10: narrowed (F: "ADR only for the global architecture, not every change"): DECISION_PATHS lose settings.gd, pacing.json, CLAUDE.md, AGENTS.md and the check scripts; tech-debt.md is not a decision path; a change there without a record is a reminder in the run summary, not a failure (workflow critique, https://claude.ai/artifact/3DakXQU5VAKtvLeNgzQ2Nu).
