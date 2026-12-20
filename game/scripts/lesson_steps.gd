extends RefCounted
## Shared step order for the first-drive lesson and its HUD. The indices are saved in [intro].

enum LessonStep { GAS, STEER, BRAKE, REVERSE, COUNT }

const STEP_KEY := "lesson_step"
const DONE_KEY := "lesson_done"
