## Backlog
- fixed: project cloud threads don't run the hooks in `.claude/settings.json`, so the check before a push never ran there; `tools/githooks/pre-push` runs it as a git hook
- fixed: the gameplay, map and performance agents were told to edit BACKLOG or CHANGELOG, which CLAUDE.md forbids; they now write the change note
- fixed: the design-research and area-pass skills still sent critiques to Codex by default
- found: `guard_godot.py` and `guard_delete.py` run only in Mac sessions, not in project cloud threads

## Decisions
- none: instruction text, deny rules for Mac sessions and a git hook around an existing check
