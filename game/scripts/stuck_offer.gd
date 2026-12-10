extends RefCounted
## The stuck offer (G14's "later", 2026-11-03; F: "if the user is stuck in textures, click and
## move to the main road"): driven for Car.STALL_TIME s and still in one spot (car.gd `stalled`,
## whatever holds it: a wall nothing pins it against, a gap inside a building), POMOC DROGOWA comes
## up on the context button once it is free, with one toast; a tap tows (main.gd `_unstuck`). It
## goes when the car leaves the spot, takes to the air or is towed. The pinned car's own turn-out
## and tow (car.gd) still come first: this is for what they miss.
##
## PT-60 (2026-11-23): a rescue call waited on the button and a stalled car never got the offer. Since
## the one offer slot (F 2026-12-10, PR 2) the rescue call rings in the call card like every call and
## the button holds actions only, so the tow never has to give a call's button back.
##
## Out of main.gd (architecture plan, task D): main.gd decides whether the offer is wanted (it
## knows the helicopter, the title, Fotka and the bench) and calls `frame` once a frame and
## `pressed` on the button's tap. Checked by `check_stuck_offer.gd` (part `call`).

const Car := preload("res://scripts/car.gd")
const Gamepad := preload("res://scripts/gamepad.gd")

## The HUD whose context button this uses (hud.gd `show_pill`, `pill_shown`, `pill_free_for`).
var hud: CanvasLayer
## The log line for an offer held back was written for this stall (Autopilot's runs read it).
var _noted := false


func _init(h: CanvasLayer) -> void:
	hud = h


## Once a frame: `want` is main.gd's test (stalled long enough, on the ground, nothing parked it);
## `ringing` is the rescue line's call ringing (missions.gd `ringing`): in the call card now, not on the
## button, so it no longer changes what the button does.
func frame(want: bool, car: Car, _ringing: bool, frame_no: int) -> void:
	if car.stalled < Car.STALL_TIME:
		_noted = false
	var up: bool = hud.pill_shown("unstuck")
	if want and not up and hud.pill_free_for("unstuck"):
		hud.show_pill("POMOC DROGOWA", "tow truck", "unstuck")
		if Gamepad.in_use():
			hud.toast(Gamepad.fmt("Utknąłeś? {a}: pomoc drogowa."), Gamepad.fmt("Stuck? {a}: tow truck."))
		else:
			hud.toast("Utknąłeś? Stuknij POMOC DROGOWA.", "Stuck? Tap TOW TRUCK.")
		print("stuck offer: %.0f s trying at %.1f, %.1f, frame %d" % [car.stalled, car.global_position.x, car.global_position.z, frame_no])
	elif not want and up:
		hud.hide_pill()
	elif want and not up and not _noted and car.stalled >= Car.STALL_TIME + 5.0:
		# The offer is due and the button is held by something else: say so in the log.
		_noted = true
		print("stuck offer held back: %.0f s trying at %.1f, %.1f, the button is '%s'" % [car.stalled,
				car.global_position.x, car.global_position.z, hud.pill_owner])


## The button's tap on POMOC DROGOWA (main.gd tows after it).
func pressed(_ringing: bool) -> void:
	hud.hide_pill()
