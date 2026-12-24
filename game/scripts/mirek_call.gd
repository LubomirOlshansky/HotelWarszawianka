extends "res://scripts/activity.gd"
## Mirek's one call (F 2026-12-10: "how do we tell the player Mirek's garage is there?"; the one offer
## model's garage beat, docs plan "One way in"). After the story, once a meaningful purchase is
## affordable (garage.gd `recommendation`), Mirek phones once through the one offer
## slot: "you've got cash now, come by Emilii Plater, I'll pimp your ride". ODBIERZ sends the player to
## the forecourt with the kit's arrow for that drive only (no second card: the answer is the yes); the
## run ends at the forecourt, where the garage asks its own WJEŻDŻAM card. Turned down or rung out, the
## call is not made again (the missed one waits in the phone's inbox; the spanner on both maps stays).
## It replaces the garage's first-earnings toast (`garage.call_tells`).
## Kept: wallet `keep.mirek_called` after an answer or discovery, and an absolute expiry for a
## missed call so the phone can restore it on launch.

const Garage := preload("res://scripts/garage.gd")
const Lang := preload("res://scripts/lang.gd")

## The run ends inside the garage's own ring (Garage.RING), on the ground: there the garage asks its
## WJEŻDŻAM card once the car stops (Codex review: ending at 16 m left the player short of the ask).
const THERE := Garage.RING
## Already this close to the forecourt when the call is due: no call (the player found it).
const NEAR := 150.0
const MISSED_UNTIL := "mirek_missed_until"

## The garage reports its forecourt opening, including visits while a missed call is pending.
var garage: Garage
var _wc := {}


func _init(g: Garage = null) -> void:
	garage = g
	commit_on_start = false


func install(ctx: GameCtx) -> bool:
	if ctx.wallet == null or bool(ctx.wallet.keep.get("mirek_called", false)):
		return false
	if ctx.wallet.keep.has(MISSED_UNTIL) and float(ctx.wallet.keep[MISSED_UNTIL]) <= _wall_time():
		return false
	super(ctx)
	name = "MirekCall"
	tag = "mirek"
	colour = Garage.GARAGE_COLOUR
	first_call = Pacer.num("mirek", "first_call")
	call_cool = Pacer.num("mirek", "call_cool")
	rescue_calls = RescueCalls.HOLD
	vehicle = ctx.vehicle
	clock = ctx.hour
	dialogue = ctx.dialogue
	car = ctx.car
	log_on = bool(ctx.flags.garage_log) if "garage_log" in ctx.flags else false
	autopilot = ctx.flags.autopilot
	if garage != null:
		garage.call_tells = true  # the call says where, not the first-earnings toast
		garage.opened.connect(_garage_opened)
	return true


## Automatic calls, saved invitations and callbacks share the live shop and story rules.
func _shop_ready() -> bool:
	return wallet != null and not wallet.intro.has("fs_garage") and garage != null and garage.can_buy()


func due() -> bool:
	if wallet == null or bool(wallet.keep.get("mirek_called", false)) or wallet.keep.has(MISSED_UNTIL):
		return false
	if not _shop_ready():
		return false
	if vehicle.is_valid():
		var p: Vector3 = vehicle.call()[0]
		if Vector2(p.x, p.z).distance_to(Garage.SPOT) < NEAR:
			return false
	return true


func _idle_tick(dt: float) -> void:
	if due():
		super(dt)


## The garage pauses the tree on open, so record the visit in the signal handler.
func _garage_opened() -> void:
	if garage.mode == "garage" and idle():
		_settle_call()
		missed_call_cleared.emit()


## Close out the introduction after an answer, refusal or visit.
func _settle_call() -> void:
	if wallet != null and not bool(wallet.keep.get("mirek_called", false)):
		wallet.keep_unset(MISSED_UNTIL)
		wallet.keep_set("mirek_called", true)


func _wall_time() -> float:
	return Time.get_unix_time_from_system()


## The fresh director restores only the time left on the original missed call.
func missed_call_age() -> float:
	if not _shop_ready() or bool(wallet.keep.get("mirek_called", false)):
		return -1.0
	var left := float(wallet.keep.get(MISSED_UNTIL, 0.0)) - _wall_time()
	return maxf(0.0, OfferSlot.INBOX_LIFE - left) if left > 0.0 else -1.0


## The wallet or the outstanding chapter can change while the invitation sits in the inbox.
func rings_for(story: String) -> bool:
	return story.is_empty() and missed_call_age() >= 0.0


# --- the words -----------------------------------------------------------------------------------

## Mirek's line for `t` (dialogue.json "garage", `only` call / go), kept once read.
func _w(t: String) -> Array:
	if not _wc.has(t):
		var l: Array = dialogue.line("garage", t, true) if dialogue != null else []
		_wc[t] = [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]
	return _wc[t]


func _call_card() -> Dictionary:
	return {"who": "Mirek", "about": _w("call"), "face": "mirek"}


## The phone announced the garage, so its first-earnings toast can stay quiet.
func ring_shown() -> void:
	super()
	if _offered_phase == "ring" and wallet != null and not bool(wallet.keep.get("garage_told", false)):
		wallet.keep_set("garage_told", true)


## Keep a missed call until the inbox's deadline. A player who answered or declined is done.
func _call_said(choice: String) -> void:
	if choice == "rang_out" and wallet != null:
		wallet.keep_set(MISSED_UNTIL, _wall_time() + OfferSlot.INBOX_LIFE)
	elif choice != "displaced" or _offered_phase == "ring":
		_settle_call()
	super(choice)


## ODBIERZ is the yes: the drive starts at once, no offer card to answer again.
func _offer() -> void:
	if not _shop_ready():
		_end(call_cool)
		return
	phase = Phase.OFFER
	start()


# --- the run -------------------------------------------------------------------------------------

func _begin() -> void:
	set_target(Garage.SPOT, true)
	var t := _w("go")
	hud.toast(str(t[0]), str(t[1]))
	_log("to Mirek's garage")


func _run_tick(_dt: float) -> void:
	if not vehicle.is_valid():
		return
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	var d := Vector2(p.x, p.z).distance_to(Garage.SPOT)
	status(Lang.pick(Garage.NAME[0], Garage.NAME[1]), "", "%d m" % roundi(d), _w("go"), 0.0)
	if d < THERE and not bool(v[2]):
		_log("at the forecourt")
		finish("done")
