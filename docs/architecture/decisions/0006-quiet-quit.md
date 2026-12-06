# ADR-0006: Sounds are stopped at the quit by one node, `quiet_quit.gd`, owned by sound

- Status: accepted
- Date: 2026-12-06
- PRs: #1407
- Area: audio
- Owner: game/scripts/quiet_quit.gd, installed by game/scripts/sfx.gd
- Guards: verify step `quietquit` (check_quiet_quit.gd keeps 9 looping sounds playing up to the quit and fails on a leak WARNING or "still in use" ERROR)

## Context
Build 19's gate showed "ObjectDB instances leaked at exit" on the Mac's `kebab` and `ride` runs.
The leaks were `AudioStreamPlaybackWAV`: Godot's AudioServer frees a stopped playback only after
the mix thread takes it off its list and the main loop runs once more, and `AudioServer::finish()`
frees nothing still on the list (audio_server.cpp, 4.7.2). Any sound playing at the quit leaked,
by timing: 9 runs of 10 with 9 loops.

## Decision
`quiet_quit.gd` sits first under the root, so its `_exit_tree` runs after every other node's. It
stops every AudioStreamPlayer (2D and 3D too) and waits `QUIET_MS` = 250 ms of real time. It
covers `--quit-after` and every quit by the game; no script quits "quietly" on its own.

## Consequences
- Every quit with a sound player waits 250 ms. Nothing per frame, no cost on suspend (a phone
  pause does not exit the tree) or on a scene change.
- A new way to quit needs nothing extra; a second copy of the wait is a duplicate to remove.

## Revisit when
The engine frees playbacks in `AudioServer::finish()`.

## History
- 2026-12-06: written (backfilled from #1407).
