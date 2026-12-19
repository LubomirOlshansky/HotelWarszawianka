- Kebabulo's call after the first delivery no longer dims the whole city behind it.

## Backlog

- fixed: code review 18 Dec: `show_call` reused the card panel while the receipt's dim flag was still set, so the scrim came back for the whole call; guarded by check_hud (a call after the dimmed first receipt keeps the scrim hidden; fails on the old code)
- found: Continue can undo a completed walk-up drive-away (story_quests.gd step, `_greeted` rebuilt from the presentation flag); an owed story call is cleared before the HUD shows it (story_quests.gd `_dispatch`), both open for the story thread

## Roadmap

- none
