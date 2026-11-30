## Backlog
- fixed: TD-40 spike, a nightly smoke runs the game on the release engine (a player's launch and an autopilot drive) and fails on a crash; a planted null typed call is caught
- found: the release smoke runs headless and on Linux only, so it does not cover a crash in the renderer or in Metal and Adreno shaders
