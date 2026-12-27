- After the first kebab, the map opens with your car in the middle of the free part, not pushed towards the edge.
- The very first start now says on the loading screen why it is slower than the next ones.

## Backlog
- fixed: the first receipt's map moved left twice, because opening posters that are already open still told the map to make room
- fixed: the first start's own loading tip (PR #2145) never showed: the title asked for it before it had read its words
- fixed: HOW TO PLAY still told players to skip the lesson, and the HELI loading tip did not know that Kebabulo lends the helicopter

## Evidence
- Found by the code review of 27 December (F01, F02, F09 for the opening).
- Owners: `play_now_panel.gd` (`fold`), `title.gd` (`_init`), `tips.json`.
- Guards: `check_hud.gd` (the first receipt's sequence leaves the map where it was), `check_boot.gd` (the first phase on a title outside the tree, with the real words), `check_settings.gd` (HOW TO PLAY never says "skip").
