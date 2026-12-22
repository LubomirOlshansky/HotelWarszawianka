extends RefCounted
## Shared step order for the first-drive lesson and its HUD. The indices are saved in [intro]. The order
## is the road's: the stand's ring needs the brake before the delivery's first turn needs the wheel.
## Reversing is no step (F 2026-12-22): hints.gd says it to a player who is stuck. A save from before
## then with REVERSE next (3) has nothing left to learn.

enum LessonStep { GAS, BRAKE, STEER, COUNT }

const STEP_KEY := "lesson_step"
const DONE_KEY := "lesson_done"
