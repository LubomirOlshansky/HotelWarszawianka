## Backlog
- fixed: a pull request that only registers a new check (new lines in tools/ci_steps.txt, new case arms in tools/verify.sh) no longer runs the full CI tier; it keeps its other paths' tier and runs its new map steps in a shard of their own
- fixed: `.claude/...` paths were classified `full` (ci_tier stripped the leading dot)
- fixed: `gate` passed when the tier asked for map checks and they were skipped (unpublished map pack)
- fixed: decision records only for the global architecture; a decision path without a record is a reminder, not a failure

## Decisions
- ADR-0001
- fixed: CLAUDE.md lean rules (F, 2026-12-10): the never-stop backlog mode and the street-by-street rule are gone; "Work and merging" (merge on a green gate on the head sha, audit GO only for risky paths and carried over merge/docs-only commits, extend a check before adding one); Codex Sol by default, Astra only when the best is needed, Fable only for one final critique of a big plan; the landmark gates moved into the model-from-photos skill
- fixed: skills backlog-loop, loop-brief, beehave-trees, dialogue-scenes (folded into docs/ADDONS.md) and road-objects-sweep, and agents road-auditor and qa-tester retired; model-from-photos split into a 17 KB core and reference.md (was 38 KB, preloaded into three agents); verify-game's hand-kept step inventory replaced by "ci_steps.txt is the list"
