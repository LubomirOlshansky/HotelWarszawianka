extends "res://scripts/activity.gd"
## Mirek's one call (F 2026-12-10: "how do we tell the player Mirek's garage is there?"; the one offer
## model's garage beat, docs plan "One way in"). Once the player has earned something (garage.gd
## `open_rule`: a job done, złoty in hand or a paint bought), Mirek phones once through the one offer
## slot: "you've got cash now, come by Grzybowska, I'll pimp your ride". ODBIERZ sends the player to
## the forecourt with the kit's arrow for that drive only (no second card: the answer is the yes); the
## run ends at the forecourt, where the garage asks its own WJEŻDŻAM card. Turned down or rung out, the
## call is not made again (the missed one waits in the phone's inbox; the spanner on both maps stays).
## It replaces the garage's first-earnings toast (`garage.call_tells`).
## Kept: wallet `keep.mirek_called` (set when the phone rings). Cost: idle, the kit's twice-a-second
## clock; on the drive one beacon and the status line.

const Garage := preload("res://scripts/garage.gd")
const Lang := preload("res://scripts/lang.gd")

## The run ends inside the garage's own ring (Garage.RING), on the ground: there the garage asks its
## WJEŻDŻAM card once the car stops (Codex review: ending at 16 m left the player short of the ask).
const THERE := Garage.RING
## Already this close to the forecourt when the call is due: no call (the player found it).
const NEAR := 150.0

## The garage (main.gd `_build_garage` joins this call beside it): its words and whether its card is open.
var garage: Node
var _wc := {}


func _init(g: Node = null) -> void:
	garage = g


func install(ctx: GameCtx) -> bool:
	if ctx.wallet == null or bool(ctx.wallet.keep.get("mirek_called", false)):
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
	if garage != null and "call_tells" in garage:
		garage.call_tells = true  # the call says where, not the first-earnings toast
	return true


## Due: never called on this save, something earned, the garage card not open and the car not already
## by the forecourt.
func due() -> bool:
	if wallet == null or bool(wallet.keep.get("mirek_called", false)):
		return false
	if not Garage.open_rule(wallet.jobs, int(wallet.zl), wallet.paints):
		return false
	if garage != null and garage.has_method("is_open") and bool(garage.is_open()):
		wallet.keep_set("mirek_called", true)  # found the garage by themselves: no call needed
		return false
	if vehicle.is_valid():
		var p: Vector3 = vehicle.call()[0]
		if Vector2(p.x, p.z).distance_to(Garage.SPOT) < NEAR:
			return false
	return true


func _idle_tick(dt: float) -> void:
	if due():
		super(dt)


# --- the words -----------------------------------------------------------------------------------

## Mirek's line for `t` (dialogue.json "garage", `only` call / go), kept once read.
func _w(t: String) -> Array:
	if not _wc.has(t):
		var l: Array = dialogue.line("garage", t, true) if dialogue != null else []
		_wc[t] = [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]
	return _wc[t]


func _call_card() -> Dictionary:
	return {"who": "Mirek", "about": _w("call"), "face": "mirek"}


## The phone rang: the call is made, whatever the answer (F: Mirek calls once).
func _show_ring() -> void:
	super()
	if wallet != null:
		wallet.keep_set("mirek_called", true)
		wallet.keep_set("garage_told", true)


## ODBIERZ is the yes: the drive starts at once, no offer card to answer again.
func _offer() -> void:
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
