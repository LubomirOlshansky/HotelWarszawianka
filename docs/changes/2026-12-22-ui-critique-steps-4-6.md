- QUESTS is easier to scan: story, friends, side jobs and races stay in view on the left, one short list shows the group you picked, and it opens on your next step.
- A quieter driving screen: money shows for a few seconds after it changes, the radio folds into one round button, and the zoom buttons go away once you zoom with two fingers.
- COLLECTION is now a page of your city notebook, with stamps for places, mermaids and tapes to fill in.
- Settings open on the controls, picture and sound share one tab, and the tow truck is on the pause screen.

## Backlog
- fixed: the map's NEXT line said "Unavailable to call right now" for a call that works, since #1850: it was asked with the map already open (guard: `check_pause` B7d)
- fixed: an activity that is both a friend's questline and a story chapter or race stood twice in QUESTS
- found: the critique's "introduce one new activity after each delivery, on the receipt" is not built

## Evidence

The save gains one key, `wallet.intro["pinched"]` (absent means the zoom buttons show, as before).
The driving screen gains one tick of two timers per frame and draws less once they end.
Checks: `check_hud` (`_check_groups`, `_check_quiet_hud`), `check_quest_book` (`_menu`), `check_pause`.
The QUESTS layout was picked from three (docs/research/2026-12-22-quests-menu.md); a first version with three
big cards was dropped because it showed too little at once.
