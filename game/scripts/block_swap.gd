extends RefCounted
## To and from the Blocks level (tiers.gd, docs/design/blocks-level.md) while the game runs. Every house, tree and
## car is another mesh there, so the choice is saved and the scene loads again, as after a new game, with the car
## where it stood. With a run on, the first delivery not made yet or in the air it waits for the next launch: the
## load would drop the run. main.gd `m` calls it from `_set_quality`, `_load_settings` and `_resume_start`.

const Tiers := preload("res://scripts/tiers.gd")
const First10 := preload("res://scripts/first10.gd")

const NONE := -2
## What a choice does to the city: nothing, it waits for the next launch, or the scene loads now.
enum { SAME, WAITS, LOADS }
## A saved choice that waits for the next launch: until then the game stays on the level it draws.
static var waiting := NONE
## The choice carried over the load, for a run that saves nothing (--nosave) or began with --quality=.
static var _choice := NONE
## The car's place [position, yaw, in a tunnel] carried over it; the game then goes on without the title's tap.
static var _spot: Array = []


## The saved choice is the next launch's, not the level on the screen.
static func waits() -> bool:
	return waiting != NONE


static func _wanted(m: Node) -> bool:
	return Tiers.wants_blocks(m.quality_choice, m.auto_quality,
			RenderingServer.get_video_adapter_name() if m.flags._flag_model == "" else "", int(m.settings.auto_blocks) > 0)


## The launch's level: main.gd's `quality_choice` and `quality`, and whether the city is blocks.
static func launch(m: Node) -> void:
	waiting = NONE
	if _choice != NONE:
		m.quality_choice = _choice
		m.settings.quality = _choice
		_choice = NONE
	Tiers.blocks = _wanted(m)
	m.quality = Tiers.drawn(m.quality_choice, m.auto_quality)


## What the load would drop: a run, the first delivery, an order on its way to the stand, a chase.
static func _busy(m: Node) -> bool:
	return m.flying or m.activities.focus(m._quest_running(), m.missions) or First10.first_win_due(m.wallet) \
			or m.activities.automatic_offers_held() or (m.jobs != null and m.jobs.short_on()) \
			or (m.police != null and m.police.chasing())


## The load reads the career back from the file: one that can't be written (a full phone) would lose what was earned.
static func _career_kept(m: Node) -> bool:
	if m.wallet == null or m._phone_bench:
		return true
	m.wallet.flush()
	return m.wallet.save_error == OK


## The player picked `m.quality_choice` in place of `was`. When it has to wait it is saved, and `m` goes back
## to `was`: the city on the screen is still that level's, so its governor and materials stay too.
static func picked(m: Node, save_now: bool, was: int) -> int:
	waiting = NONE
	if _wanted(m) == Tiers.blocks:
		return SAME
	m.settings.quality = m.quality_choice
	if _busy(m) or not _career_kept(m):
		m.hud.toast("Nowe miasto po ponownym starcie", "New city after a restart")
		waiting = m.quality_choice
		m.quality_choice = was
		if save_now:
			m.settings.save()
		return WAITS
	_choice = m.quality_choice
	var p: Vector3 = m.car.global_position
	_spot = [p, m.car.rotation.y, m.map.in_tunnel(p.x, p.z, p.y)]
	if save_now:
		m.settings.save()
	# What a trip to the background saves (main.gd `_notification`).
	m._remember_frame(0.0, true)
	if m.wallet != null and not m._phone_bench:
		m.wallet.flush()
	m._keep.paused(m)
	if m.play_stats != null:
		m.play_stats.pause()
	m._pause.release_all()
	m.get_tree().call_deferred("reload_current_scene")
	return LOADS


## Puts the start where the car stood before the load; false when this launch is no such load.
static func resume(m: Node) -> bool:
	if _spot.is_empty():
		return false
	m.start_at = _spot[0]
	m._resume_yaw = _spot[1]
	m.start_in_tunnel = _spot[2]
	return true


## Whether the title goes on by itself (once).
static func auto_go() -> bool:
	var go := not _spot.is_empty()
	_spot = []
	return go
