# ADR-0014: Every folder clear goes through `safe_rm.py`; a hook blocks the rest

- Status: accepted
- Date: 2026-12-04
- PRs: #1340, #2161
- Area: tools
- Owner: tools/safe_rm.py, tools/hooks/guard_delete.py
- Guards: verify step `safedelete` (tools/check_safe_delete.py: no bare `rmtree` or `rm -r` in tools/, the hook wired, the refusals tested on a throwaway tree)

## Context
On 2026-12-04 a scratch script's unchecked `shutil.rmtree` got `../` from a worktree (zsh's
`set -- $pair` does not split) and deleted the Mac's whole Developer folder: every checkout,
worktree, Mac-only branch and `data/raw`.

## Decision
- Folder clears call `safe_rmtree(path, allowed_root)` or `python3 -I tools/safe_rm.py --root DIR PATH`,
  which refuses $HOME, home and top-level folders, Developer folders, the repo, its parents, the
  working folder and any path ending in `..`.
- The allowed root can't be in another project of a Developer folder, except that project's `build/`
  or `shots/`, and no list of paths may empty a project or the checkout. A refusal is final: a person
  decides, no other root is tried.
- A PreToolUse hook blocks `rm -r`, `find -delete` and `rmtree` that reach those, any `rm -r` on a
  path it cannot see (`$var`, `$(...)`), and scratch scripts that delete without `safe_rm`.
- Scratch scripts never delete outside their own temp dir; nothing is written or deleted in a
  parent of the worktree.

## Consequences
- Some legitimate one-off deletes need the tool's `--root`.

## Revisit when
Never relaxed without F.

## History
- 2026-12-04: merged; CLAUDE.md hard rule "Deletes". 2026-12-06: written (backfilled).
- 2026-12-26: a session refused twice named an old copy as its own root and emptied it child by child
  (a clean-up F had approved); other projects as roots and emptying lists are refused.
