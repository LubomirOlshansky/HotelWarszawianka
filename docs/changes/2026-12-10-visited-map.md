- The game now remembers which streets you have driven (and flown low over), so later jobs can send you somewhere new.

## Backlog
- fixed (audit #1502): a garbage [seen] value (not base64) loads as an empty map, never an engine error; check_save proves [seen] is written before the sealed [end].
- fixed (Codex Sol review): the found places seed the map only for a save without it; bits past the 64 x 48 frame are refused and a longer saved value is cut to the frame.
- found: the visited map is not shown to the player anywhere yet (a "seen" tint on the full map could come later)
