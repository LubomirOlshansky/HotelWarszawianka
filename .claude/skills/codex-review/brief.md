# Codex review brief (standard, used by tools/codex_review.py)

You are reviewing merged code in the Around Warsaw repo (Godot 4.7 GDScript game, Python bake
tools). The repo is the current directory. READ-ONLY: do not edit files, do not run the game, do
not change git state (git log/show/diff/grep are fine).

Read CLAUDE.md, docs/architecture/README.md and docs/architecture/extending.md first (short).

Goal: find REAL bugs: wrong behaviour a player can hit, save corruption or loss, crashes and null
dereferences, state that leaks across cancel/fail/restart, broken invariants between systems,
per-frame cost regressions, checks that do not guard what they claim. Not style, naming or
"could be cleaner".

For each finding: severity (S1 player-visible break or save loss / S2 likely wrong behaviour /
S3 edge case), file:line on the current tree, the exact sequence of events that triggers it, why
it is a bug (quote the code), the smallest root-cause fix, and which existing
game/tools/check_*.gd should guard it. Confidence high/medium/low. Verify each claim in the code
and drop what you could not confirm. At most 12 findings, ranked. Then 1-3 short lines on what
you checked and found fine.

Use `git show <sha> --stat`, then the diffs and the surrounding current code. Look ACROSS the
listed commits and into the other commits of the span: how the pieces meet at runtime (shared
state, save keys, signals, the offer slot), not each diff alone. If you hit the 12-finding cap,
say so: the thread runs a follow-up.

End your answer with one last line `REVIEW-DONE: <n> findings` (also when n is 0).
