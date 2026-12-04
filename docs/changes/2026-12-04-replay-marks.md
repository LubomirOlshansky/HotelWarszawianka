- A replay you start from QUESTS now picks up again if the app closes mid-run, a stranger's car towed from the helicopter no longer brings Bartek's "shall we finish?" call, and turning down a replay no longer marks a finished story NEW.

## Backlog
- fixed: Astra critique #17, a chosen replay cut short by a closed app was forgotten (`cut_short` needed no `qdone_`); a replay's run mark now says so (quest_book.gd RUN_REPLAY) and resumes like a first run, while an older stray mark on a done chapter still does not
- fixed: Astra critique #32, a stranger's tow wrote Bartek's `qrun_tesla` before `_begin` cleared `run_story`; ev_tow.gd's `_invite` names no questline for a stranger's car, so the kit never marks it
- fixed: Astra critique #35, a declined replay marked a finished questline NEW again (`mark_invite` now skips done questlines; the toast still says where it waits)
