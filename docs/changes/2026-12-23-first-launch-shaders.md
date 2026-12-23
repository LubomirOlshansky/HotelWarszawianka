- The very first start after installing the game is a few seconds shorter on Android, and its longest still moment about half as long.

## Backlog
- fixed: on a first launch the loading stood still in one frame while the shaders of everything built so far were compiled. The hidden warm-up view now looks at nothing until the build is nearly done, so they compile beside it (load_yield.gd `_away`). Only when the engine starts with no saved pipelines: with them the empty view made each launch longer
- found: the iPhone 11 has the same still frame on a first launch (14 s), but the game can't see on Metal whether the shaders are kept, so the iPhone stays as it was

## Decisions
- ADR-0028

## Evidence
- Samsung A56, empty view on every launch against main, two fresh installs each: the city built in 22.3 / 22.8 s against 27.0 / 26.8 s, the longest frame 4.7 / 4.6 s against 10.3 / 10.1 s. Later launches 15.3 to 15.7 s against 10.0 to 10.2 s, which is why it is for the first one only.
- Guard: `check_tiers.gd` (`_check_first_launch`).
