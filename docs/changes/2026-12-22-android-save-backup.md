- On Android your progress now comes back on a new phone or after you reinstall the game, from your own Google backup.
- Started a new game by mistake? Settings → Game now has a button that brings the previous one back.

## Backlog
- fixed: Android backup was off, so a new phone or a reinstall lost the career; only the save, the previous game and the settings are backed up
- fixed: the game NEW GAME replaces was kept but no screen offered it; a second NEW GAME straight after the first overwrote it with an empty one
- fixed: one bad job count or night-meet value rejected the whole save; now that value is mended and the rest stays (PostHog `save_problem` kind `repaired`)
- fixed: a settings file from another phone kept that phone's quality choice and Auto steps
- found: /privacy/ needs its deploy before the first Android build with the backup reaches players

## Decisions
- ADR-0052
