# Decision records

One file per technical decision: what was chosen, why, what it costs, and what keeps it true. They
exist so that a later change (an optimisation, a regression fix, a new system) can see why the
game is built the way it is before it changes it (F, 2026-12-06).

- The index is the table at the top of [../decisions.md](../decisions.md). The older short rows
  below it stay in force; a record replaces a row only when that decision changes.
- `python3 -I tools/check_decisions.py` checks every record and the index (verify step
  `decisions`, quick; CI runs it with `--changed` on every pull request).

## When a pull request writes one

Only for the **global architecture** (F, 2026-12-10): a decision a later change in another part of
the game could undo by accident.

- a new owner, pattern or rule across systems (who writes a value, where a kind of code lives,
  what a thread may call);
- a platform or export path, a quality tier or a performance budget, a gate or a CI rule;
- a pipeline tool everything depends on, or a root cause that showed a pattern must never come
  back (the record names the guard).

A feature's or a fix's own choices go in its change note and its PR, not in a record.

The check can only see paths. A pull request that touches `DECISION_PATHS` in
`tools/check_decisions.py` (project settings, export and release scripts, CI, the quality tiers,
the architecture pages, the TDD) and adds no record gets a **reminder** in the run's summary, not a
failure. If it applies an existing record you may name it in the change note:

```markdown
## Decisions
- ADR-0021
```

A `- none: why` line is still accepted but no longer needed.

A record that only grows a guard of an existing decision changes that record (its `Guards` line
and a line under History) rather than starting a new one.

## The file

`NNNN-short-name.md`, numbered in order (the next free number; two open pull requests that took
the same number: the second to merge renumbers).

```markdown
# ADR-0021: One line that states the decision

- Status: accepted
- Date: 2026-12-06
- PRs: #1411, #1413
- Area: map | city | graphics | performance | gameplay | audio | tools | pipeline | process | platform
- Owner: the script, file or document that holds the decision
- Guards: the verify steps or checks that fail when it is broken (or `none`, and why)

## Context
What was true, what went wrong or what had to be chosen. Numbers where there are numbers.

## Decision
What we do now, stated so an agent can follow it.

## Consequences
What it costs, what it rules out, what other code must do because of it.

## Revisit when
The fact that would reopen it.

## History
- 2026-12-06: written (backfilled from #1411).
```

- **Status** is `accepted`, `proposed (lands with #NNNN)` while its pull request is open,
  `replaced by ADR-NNNN`, or `retired` (the code it governed is gone).
- To change a decision: bring the new fact to F, write the new record, and set the old one to
  `replaced by ADR-NNNN` in the same pull request. Records are never deleted.
- Facts in a record are dated; write numbers as measured, with where.
