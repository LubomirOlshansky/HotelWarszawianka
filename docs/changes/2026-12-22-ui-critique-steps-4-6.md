- QUESTS opens on three suggestions: your next story step, the nearest job and something you haven't tried yet. The full list is one tap away, and later chapters stay folded until you want them.
- A quieter driving screen: money shows for a few seconds after it changes, the radio folds into one round button, and the zoom buttons go away once you zoom with two fingers.
- COLLECTION is now a page of your city notebook, with stamps for places, mermaids and tapes to fill in.
- Settings open on the controls, picture and sound share one tab, and the tow truck is on the pause screen.

## Backlog
- fixed: an activity that is both a friend's questline and a story chapter or race stood twice in QUESTS
- found: the critique's "introduce one new activity after each delivery, on the receipt" is not built

## Evidence

The save gains one key, `wallet.intro["pinched"]` (absent means the zoom buttons show, as before).
The driving screen gains one tick of two timers per frame and draws less once they end.
Checks: `check_hud` (`_check_front`, `_check_quiet_hud`), `check_quest_book` (`_front`), `check_pause`.
