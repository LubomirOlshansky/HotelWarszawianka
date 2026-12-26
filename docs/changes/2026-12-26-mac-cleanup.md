## Backlog
- fixed: the Mac's disk filled up with old test apps, Metal traces and worktrees; `tools/mac_cleanup.py` clears them once a day (launchd, installed on F's word)
- found: no .xcarchive of our app is kept on the Mac, so the .symbols files of the shipped iPhone builds lie only in Xcode's temp folders (XcodeDistPipeline.*); the release should save them, or iPhone crash reports can't be read

## Evidence
`python3 -I tools/mac_cleanup.py --selftest` (part of verify step `safedelete`): what goes, what stays, on a throwaway tree.
