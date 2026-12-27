## Backlog
- changed: both casts of the footbridge's still-shot reel (`game/data/still_reels/kladka.json`, `kladka_winter.json`) show what really happens there (F 2026-12-25). Summer: a motorboat with the river police behind it in place of the old sailing boat, midsummer wreaths, skaters on the plaza of the Kościuszkowcy monument, thirteen more cyclists, full steps at both bends. Winter: the paddleboard trip in Santa costumes in place of the icebreaker, no swimmers (their beach is at Saska Kępa)
- added: a reel's file may give `marks`, dark tyre lines on a deck; reel props in `still_reel_river.gd`: police boat, wreaths, Santas and snowflakes on boards, a board with a Christmas tree, skaters
- removed: the galar, icebreaker, swimmer and old Santa props, which nothing else used
- found: a transparent StandardMaterial3D put into the reel's world was not drawn at all in a Max take (opaque was); the cause was not looked for
