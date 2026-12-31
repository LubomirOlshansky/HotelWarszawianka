## Backlog
- fixed: no automatic run played what a new player gets (from the title, view from behind, medium collisions, breakable fences); `opening-play` does, for both quests of the first choice
- fixed: the nightly counted a run that never reached its outcome as a warning
- fixed: `tools/street_sample.sh` passed no view and measured Classic; it now takes `--view=`, behind by default, so older samples do not compare
- found: `plain` and `firstlife` still rebuild the city in CI (up to 15 min each); they stay until `streamquit` is shown to cover their exit hang

## Evidence

| Step | On the runtime city (CI, main 6e8e041e4) | On the prebuilt city (cloud thread, 4 cores) |
| --- | --- | --- |
| ram | 816 to 931 s, all seven `runs` steps | 42 s |
| teleport | same | 34 s |
| chairs-invite | same | 54 s |
| chairs-run | same | 85 s |
| chairs-night | same | 100 s |

`opening-play`: story 119 s of machine time (77 s of play to the quest), boars about 100 s. With the Classic view forced by a flag it fails:
"the view from behind is not on: drawn classic, set high". `--selftest` names 14 faults, among them the false pass of the first draft (a standing car, money by itself).
