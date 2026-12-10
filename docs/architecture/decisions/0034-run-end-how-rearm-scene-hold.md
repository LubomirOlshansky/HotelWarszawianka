# ADR-0034: A run ends as done, failed, quit or timeout; a run's start or end re-arms its greeting; scenes hold the world's sound

- Status: accepted (#1451, merged 2026-12-10)
- Date: 2026-12-10
- PRs: #1451
- Area: gameplay
- Owner: game/scripts/activity.gd (`finish(how)`), story_quests.gd (`step`, `_was_busy`), sfx.gd (`scene_hold`, `SCENE_DUCKS`, the Scene bus)
- Guards: check_trend_job Q (court quit = "quit", late DESKA = "failed"), check_story_quests `_rearm_after_run`, check_sfx (stand hold, overlapping holds, padel)

## Context
Build 20 feedback (F, 8 Dec) and its two bug hunts (Astra + Opus, 10 Dec, /mnt/project-files/build20-feedback/):
a finished padel chapter was replayed 3 s after its `chapter_done` (S942B): the car was still parked at the
DESKA gate and Kuba walked up with the pre-chapter WCHODZĘ card. Leaving the court was logged as `how=done`.
At Kemal's counter, the Palm tasting and on the padel court the engine, rotor, city and radio kept playing.

## Decision
- `Activity.finish(how := "done")`: "done" reached its end, "failed" failed by itself, "quit" the player left,
  "timeout" a card nobody answered. Only "done" writes a chapter result; play stats count `chapter_done` and
  the first `job_done` only for "done".
- story_quests re-arms a questline's greeting (`_greeted[id] = REARM_R`) whenever its `busy` flips, wherever
  the car is. A chapter that ends at its own start can't be re-offered until the car leaves 80 m; a replay
  stays the player's choice (MISSIONS RULE).
- A scene that holds the world (`KebabStandUi.hold_world`, the padel court) calls `Sfx.scene_hold(reason, on)`:
  a set of reasons; the first fades radio, SFX, Ambience and Voice to -60 dB over 0.6 s through the TD-5 mixer,
  the last one out brings them back over 1.5 s. The scene's own sounds play on Master or the new Scene bus.

## Consequences
- PostHog `activity_end.how` now also carries "failed"; a declined kebab order is "quit", no longer a first job.
- The money ting (SFX bus) is quiet during a stand scene.

## Revisit when
Phone checks of build 21 (first win, padel end, Kemal's counter) are in.

## History
- 2026-12-10: written (build 20 feedback step 0, F chose "start now with Claude").
