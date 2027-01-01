extends RefCounted
## chair_race.json and the few names the office-chair race's host (chair_race.gd) needs before anyone goes in: the
## words, the pay, the after-hours times, the `--chairs` flag's values. Apart from the race's rules (chair_sim.gd,
## which reads the table from here too), so the game starts without compiling the race (tools/check_load_memory.gd).

const DATA := "res://data/chair_race.json"
const FEELS := ["kick", "roll"]
const TRACKS := ["tour", "oval"]
const LEAGUES := ["gentle", "staz", "etat", "zarzad"]
## Pixels a metre across the race's world canvas: the view's own, and the limits of the flag's `:zoom:`.
const ZOOM_DEFAULT := 20.0
const ZOOM_MIN := 14.0
const ZOOM_MAX := 28.0
## The race's ring on the service drive off Łucka, and the Spire's staff door beside it (map x, z). Here, so that
## the door (spire_staff_door.gd) and `--chairs=door` place themselves without compiling the race.
const RING := Vector2(-2712.5, 237.6)
const DOOR := Vector2(-2719.6, 230.4)

static var _table: Dictionary = {}


## chair_race.json, read once.
static func table() -> Dictionary:
	if _table.is_empty():
		var f := FileAccess.open(DATA, FileAccess.READ)
		if f == null:
			push_error("chair_table.gd: %s missing" % DATA)
			return {}
		var d: Variant = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_table = d
		else:
			push_error("chair_table.gd: %s does not parse" % DATA)
	return _table


## A [pl, en] label of "ui" with {bank} filled in (["", ""] when missing).
static func ui(key: String) -> Array:
	var u: Dictionary = table().get("ui", {})
	var p: Array = u.get(key, ["", ""])
	var bank: Array = table().get("bank", ["", ""])
	return [str(p[0]).replace("{bank}", str(bank[0])), str(p[1]).replace("{bank}", str(bank[1]))]
