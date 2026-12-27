- The red NEW mark on QUESTS now always leads to a row you can open, and goes away once you have looked at it.

## Backlog
- fixed: B23-Q1 (S2, from #1864): turning down a friend's race call (Darek's drift), or an old save's leftover mark, lit the NEW badge with no NEW row behind it. The mark sat on the friend's own row, which the menu hides because the race or the chapter stands for it. `QuestBook.tabs` now moves the mark to the row that is shown, and looking at that row clears it in the save. Guards: `check_quest_book` (every questline's mark stands on one shown row), `check_hud` (looking at it puts the badge out).
- fixed: the chair race's NEW mark stayed on the badge until the map was opened again.
- fixed: B23-S1 (S3): the FRIENDS group was offered empty when each of its rows stands in another group.
