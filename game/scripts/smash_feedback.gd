extends RefCounted
## What the player hears, feels and reads when a soft thing breaks (soft_things.gd): the smash
## sound, the buzz and now and then a bubble. main.gd makes it and connects the signals.

const Access := preload("res://scripts/access.gd")
const SOUND_GAP := 0.12
const SAY_GAP := 25.0
const SAY_CHANCE := 0.3
const BUBBLE := Color("#9fd36a")

var sfx: Node3D
var dialogue: Node
## Game seconds.
var clock: Callable

## The last smash sound and bubble, so a fence taken lengthwise is one noise, not twenty.
var _sound_t := -10.0
var _said_t := -100.0


## An untiered line's broken panel; `mat` is its looks row's debris (metal, wood, sheet, leaf).
func broke(mat: String, kind: StringName, at: Vector3, speed: float) -> void:
	var now: float = clock.call()
	if now - _sound_t < SOUND_GAP:
		return
	_sound_t = now
	var sound := "smash_hedge" if mat == "leaf" else ("smash_fence_wood" if mat == "wood" else "smash_fence_metal")
	impact(sound, kind, at, clampf((speed - 12.0) * 0.25, -4.0, 2.0), 25, 0.25)


## SoftThings releases this signal and the burst together on its 120 ms cooldown.
func impact(sound: String, kind: StringName, at: Vector3, gain_db: float, buzz_ms: int, buzz_strength: float) -> void:
	if sfx != null:
		sfx.play_at(sound, at, gain_db)
	if buzz_ms <= 0:
		return
	Access.buzz(buzz_ms, buzz_strength)
	if kind == &"box":
		return  # the courier has his own words (crash_scenes.gd)
	var now: float = clock.call()
	if dialogue != null and now - _said_t > SAY_GAP and randf() < SAY_CHANCE:
		var said: Array = dialogue.say_reaction(func() -> Vector3: return at, "", "smash", "hedge" if kind == &"hedge" else "fence",
				3.5, BUBBLE, 2.2, false, "smash")
		if not said.is_empty():
			_said_t = now
