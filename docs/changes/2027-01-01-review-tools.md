## Backlog

- fixed: Android export reinstalls a matching Gradle template when its install-time asset-pack build script is missing.
- fixed: dialogue changes run both touch replays. The replay requires a moving Behind view, exactly one first-delivery payment, distinct quest buttons, and an acknowledged quit with a clean child exit.
- fixed: the launch-memory gate samples the deferred HUD with the main scene resident.
- fixed: playtests capture consecutive camera frames during a single move, show when a full-screen cover hides the city, and keep benchmark reports in the run folder.
- fixed: city and map setup jobs fail when their map pack is unavailable.
- found: the timed camera bench can miss a Classic → Top Down → Classic switch. Its frame counter needs the view saved at the start of measurement.
- found: camera loans restore the saved view after a launch-only camera override. The camera owner needs to restore the effective driving choice.

## Evidence

- The replay self-test reproduced the shutdown, stationary-camera, Polish-choice, and duplicate-payment false passes, the missing continuous capture request, and the shared playtest data directory. It passes with the fixes.
- The Android export fixture reproduced reuse of a partial template. It now checks complete reuse and partial reinstall.
- The CI self-test reproduced the missing dialogue shard and the green exit on a missing map pack. It now checks both workflows' exit status and the dialogue plan.
- Source checks confirm the HUD is loaded before the memory sample and the camera report uses the effective city cover. The Godot memory budget, camera pose fixture, choice and cover checks, and rendered replays still need an engine run.
