- (No player-visible change: tooling note.)

## Backlog

- found: every building PR edits the same `check_solids.gd` comment block and `const TOTAL`, so they conflict on each main move (rows 77-95 conflicted on it seven times). Tooling item: make the TOTAL note a per-PR record file (like phone rows and questions, #1316), folded into the baseline by the weekly fold, so building PRs stop touching that file. Audit reviews it as its own small PR.

## Roadmap
- added: "check_solids TOTAL as a per-PR record" (tooling)
