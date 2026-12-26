## Backlog
- fixed: the Mac's disk filled up with old test apps, Metal traces and worktrees; `tools/mac_cleanup.py` clears them once a day (launchd, installed on F's word)

## Evidence
`python3 -I tools/mac_cleanup.py --selftest` (part of verify step `safedelete`): what goes, what stays, on a throwaway tree.
