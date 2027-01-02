## Backlog
- fixed: every tool that builds one house (preview, turntable, close-ups, single mesh check) loaded all 131 landmark scripts first
- found: every landmark check on CI pays about 75 s for loading the landmark scripts and finding the sites before it starts
- found: the front preview does not draw chain signs, kebab stands or the ground's height, so those are still judged in the baked city

## Evidence
Cloud container, 4 cores. Same house, same run, before and after:

| Tool | Before | After | Result |
|---|---|---|---|
| `turntable.sh jerozolimskie57 --looks=lit,night` | 232 s | 115 s | all 27 pictures equal to the pixel |
| `front_stage.gd`, 8 houses, 16 pictures | 94 s (earlier run of the day, other houses) | 24 s | |
| `check_mesh_quality.gd --site=jerozolimskie57` | not measured | 13 s | OK |
| `Landmarks.new` | 70 to 75 s | 2 to 12 s | the meshes of 23 sites have the same hash |

A key whose script does not name it loads everything, as before. In the game `only_keys` stays empty.
