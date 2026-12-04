- Closing the game in the middle of any story chapter now brings it back on the next launch, for all six friends, not only two of them.

## Backlog
- fixed: Astra critique S1 #5. The auto-resume (#1288) ran inside Activity._idle_tick, which chapters' own activities override, and it rang the activity's default `ring()`, so a multi-questline activity resumed the wrong line or none. It now runs in Activity._process before the subclass's idle tick, and rings the chapter's own call by id (`resume_rings`, wired by main.gd for every resumable chapter).
- changed: the resume used to wait while the player flies; now only activities that are not `flown` wait, so a flown chapter (Bartek's TESŁO tow, played by helicopter) can resume from the air. check_activity asserts both cases.
