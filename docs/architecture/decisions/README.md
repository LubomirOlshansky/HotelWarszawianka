# Decision records

One file per technical decision: what was chosen, why, what it costs, and what keeps it true. They
exist so that a later change (an optimisation, a regression fix, a new system) can see why the
game is built the way it is before it changes it (F, 2026-12-06).

- The index is the table at the top of [../decisions.md](../decisions.md). The older short rows
  below it stay in force; a record replaces a row only when that decision changes.
- `python3 -I tools/check_decisions.py` checks every record and the index (verify step
  `decisions`, quick; CI runs it with `--changed` on every pull request).

## When a pull request writes one

Write or update a record when the change picks one way over another and a later reader could
undo it by accident:

- a new owner, pattern or rule for a whole system (who writes a value, where a kind of code
  lives, what a thread may call);
- a default players get (quality, collisions, a look, the clock) or a platform-specific path;
- a budget, ratchet, guard or gate, or a tool or service the pipeline depends on;
- a root cause that showed a pattern must never come back (the record names the guard).

**One rule:** a new or changed decision gets a record, whatever files it touches. The check can
only see paths, so a pull request whose files are on the list in `tools/check_decisions.py`
(`DECISION_PATHS`: project settings, export and release scripts, CI, the quality tiers, settings
defaults, the game clock's numbers, the architecture pages, the TDD, CLAUDE.md) and that adds or
changes no record must say in its change note which record it applies, or that it decides
nothing:

```markdown
## Decisions
- ADR-0021
```

or

```markdown
## Decisions
- none: a new check for an existing rule
```

`none` is only for a change that applies an existing decision or decides nothing; it is never a
way to skip the record for a new decision.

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
