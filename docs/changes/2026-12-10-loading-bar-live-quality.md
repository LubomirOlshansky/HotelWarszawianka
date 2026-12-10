- The loading bar moves at the pace your phone really loads: no more sitting at 0-3 % or stalling at 60-65 % and then jumping to 100 %.
- On Auto graphics, a phone that runs steadily under 20 fps now steps down a level during play (never for a short dip) and steps back up after two calm minutes; a hot Android phone never steps up.

## Backlog
- fixed: B20-2 loading bar stalls and snaps (phases timed by the last launch; the sectors' count followed from 0, hunt B-02)
- fixed: hunt B-22 a skipped opening kept its sectors wanted; hunt B-23 the launch census fetched mesh arrays
- fixed: A1/A2 Auto stays too high all session (live step down and up, heat-aware, ADR-0035)
- fixed: hunt B-07 fps_sample mixed levels and hid stalls (worst_ms, hitches, heat; a new window on a level or vehicle change)
- fixed: hunt B-21 a level Auto took on a resume was never a quality_change; quality_change says why
- fixed: A4 / hunt B-28 heli analytics: heli_takeoff, heli_landed with district, roof or ground and seconds, heli_end
- privacy: docs/privacy.md names the heat level, the frame stalls and the heli flights (the site workflow rebuilds /privacy/)
- found: iOS has no heat reading in Godot (needs a small native plugin for ProcessInfo.thermalState)

## Roadmap
- added: "[x] Build 20 Thread 5: the loading bar timed by the last launch, Auto's live quality steps with heat, heli and fps analytics"

## Decisions
- ADR-0035
