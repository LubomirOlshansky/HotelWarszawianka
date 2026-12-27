extends RefCounted
## Shared step order for the first-drive lesson and its HUD. The indices are saved in [intro]. The order
## is the road's: the stand's ring needs the brake before the delivery's first turn needs the wheel.
## Reversing is no step (F 2026-12-22): hints.gd says it to a player who is stuck.

enum LessonStep { GAS, BRAKE, STEER, COUNT }

const STEP_KEY := "lesson_next"
const DONE_KEY := "lesson_done"
## The step's key until 2026-12-22, when the order was GAS, STEER, BRAKE, REVERSE.
const OLD_STEP_KEY := "lesson_step"
## Where a save with that order goes on: STEER or BRAKE next still owe BRAKE, and REVERSE next is done.
const FROM_OLD := {0: LessonStep.GAS, 1: LessonStep.BRAKE, 2: LessonStep.BRAKE}


## An older save's step in today's order, on load (wallet.gd): no control still to learn is skipped.
static func migrate(intro: Dictionary) -> void:
	if not intro.has(OLD_STEP_KEY):
		return
	var old := int(intro[OLD_STEP_KEY])
	intro.erase(OLD_STEP_KEY)
	if intro.has(STEP_KEY) or intro.has(DONE_KEY):
		return
	if FROM_OLD.has(old):
		intro[STEP_KEY] = FROM_OLD[old]
	else:
		intro[DONE_KEY] = 1
