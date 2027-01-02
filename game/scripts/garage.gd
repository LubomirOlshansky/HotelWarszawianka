extends Node3D
## The garage loop (2026-10-31; docs/DEMO.md 6.2's 10:00 beat and 6.3 "Progression", checklist
## F4): "Warsztat u Mirka", a tuning workshop on Emilii Plater in Śródmieście (an invented business on a
## real street; Mirek is an invented type). It moved from Brzeska in Praga, 3 km from the start, to
## Twarda on 2026-11-22 (F: "капец далеко"), and on 2026-11-24 off the street into a building of
## its own on the empty plot on Grzybowska's south side by Q22 (F: "a real garage, lit up, supercars
## and stripped cars beside it; drive up, press a button, buy upgrades; always on the map"). The
## building is the landmark site `warsztat_mirka` (landmarks/mirek.gd). On 2026-12-22 it moved to the empty
## plot on Emilii Plater between InterContinental and the Warsaw Financial Center (F: "it stands among the
## houses, hard to find; there is an empty lot in the centre"), with a bay to drive into. The złoty buy paint jobs,
## cars and parts; the eggs found open a gold paint.
##  - **The place**: the lift platform in the drive-in bay (SPOT, 36 m off the carriageway), a diamond on the minimap and the full map from the very start
##    (F: "always on the map"). The first earnings still bring the toast that says where
##    (`open_rule`, the guide's garage beat: `is_shown`).
##  - **The way in** (F 2026-11-24): roll onto the forecourt (within RING of SPOT, under STOP_SPEED
##    m/s, no job, race, rescue or chase on, not flying) and a side card asks: WJEŻDŻAM / NIE TERAZ
##    (Enter on a keyboard is the first). When the card closes the platform has turned the car round, nose
##    to the street (`turn_out`). WJEŻDŻAM opens the card (garage_card.gd): the game pauses
##    under it like the settings card. The paints, their prices, Mirek's line; buy one (the wallet
##    pays), or switch to one owned (free). NIE TERAZ: the question waits until the car has left.
##  - **The paints** (PAINTS): factory red (free, the default), six more for 50-150 zł (beta prices,
##    F 2026-11-17: the first delivery's money buys one; black 120: egg E01 at Lusterko's door; pea
##    green 60: egg E21 at Glon) and gold, free once GOLD_EGGS
##    egg cards are found. Owned paints are kept (wallet.gd `paints`, the day each was bought) and
##    the one on the car (`paint`): the save's [garage] section. car.gd `set_paint` rebuilds the
##    body's one mesh once (the same material: no new draw call).
##  - **Saving for** (Mirek's shop part 1, step 2): one thing the wallet can't pay for yet can be pinned as
##    the goal (`save_for`; a paint or a shop item, wallet `keep` SAVING). The HUD's money shows it for a
##    moment after each payment (`goal_text`), one toast says when it is reached, and buying it clears it.
## Nothing runs per frame but a 4 Hz look at the forecourt (`spent_usec`: the bench's "garage" line).

signal opened
signal closed
## A paint went on the car (bought or switched): its id.
signal painted(id: String)
## G13: a car, the nitro or a part was bought (or a car switched to): its shop id.
signal upgraded(id: String)
## The action and actual charge for a shop selection.
signal shop_action(action: String, id: String, price: int)

const Gamepad := preload("res://scripts/gamepad.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const Lang := preload("res://scripts/lang.gd")
const Beacon := preload("res://scripts/beacon.gd")
const GarageCard := preload("res://scripts/garage_card.gd")
## G13: the second tab, "Części i auta" (a faster car, nitro, tyres and engine): upgrades.gd.
const Upgrades := preload("res://scripts/upgrades.gd")
const Lines := preload("res://scripts/quest_lines.gd")

## The lift platform in the drive-in bay (map metres), mirek.gd's WM_PAD in its frame (WM_O, WM_A), checked
## by check_garage.gd: 41 m off the middle of Emilii Plater's southbound carriageway, ~590 m from the guided start.
const SPOT := Vector2(-1484.1, 127.1)
## The way in from the street (mirek.gd's v axis): the car
## --garage puts there faces it.
const FACE := Vector2(-0.9459, 0.3245)
const NAME := ["Warsztat u Mirka", "Mirek's garage"]
const STREET := "Emilii Plater"
const GARAGE_COLOUR := Color("#5aa0ff")
## Roll onto the forecourt (within RING m of SPOT) under this speed (m/s) and the card asks; leave
## COOL m for it to ask again.
const RING := 5.0
const STOP_SPEED := 2.5
const COOL := 20.0
const CHECK_EVERY := 0.25
## F 2026-12-21 ("Mirek's workshop is not prominent in the game"): a slab block hides the hall from half
## the camera's sides, so within MARK_NEAR m a blue circle with a low wall of light (beacon.gd)
## stand on the forecourt while nothing else is on; MARK_R is the circle's radius.
const MARK_NEAR := 260.0
const MARK_R := 3.5
## Egg cards found that open the gold paint (DEMO 6.3: collectibles unlock a gold paint).
const GOLD_EGGS := 5
const DEFAULT := "red"
## The goal's id in wallet.gd `keep`, and whether its toast has been on the screen.
const SAVING := "saving_for"
const SAVING_TOLD := "saving_told"
## Mirek's one free roof load, in wallet.gd `keep`: GIFT_WAITING once earned, GIFT_TAKEN after.
const GIFT := "roof_gift"
const GIFT_WAITING := "waiting"
const GIFT_TAKEN := "taken"
## His one invitation (mirek_call.gd), in `keep` too: INVITE_PENDING until it has its answer.
const INVITE := "mirek_invite"
const INVITE_PENDING := "pending"
const INVITE_DONE := "done"
## Seconds the toast has to stand to count as read (under messages.gd `moving_time`'s least, 2.5 s).
const TOLD_AFTER := 2.0
## id, name [pl, en], the body's colour and glow (car.gd HERO_PAINT is 1.4), the stripes' colour
## and glow (HERO_STRIPE 0.3), the price (zł), `eggs`: egg cards needed instead of money (loop 3h
## slice 2: `syrenki`: Syrenki found needed, the same way: "scale" at 5, "silver" at 20). Black
## glows more than its colour gives (a near-black lit by 1.4 stays near-black at night) and wears
## silver stripes that glow, so the car reads on a dark street.
const PAINTS: Array[Dictionary] = [
	{"id": "red", "name": ["Fabryczna czerwień", "Factory red"], "paint": Color("#d8432f"), "glow": 1.4,
			"stripe": Color("#f4efe4"), "stripe_glow": 0.3, "price": 0},
	{"id": "cream", "name": ["Kremowy", "Cream"], "paint": Color("#e9dfc6"), "glow": 0.9,
			"stripe": Color("#c43b2c"), "stripe_glow": 0.6, "price": 50},
	{"id": "green", "name": ["Zielony groszek", "Pea green"], "paint": Color("#5aa83a"), "glow": 1.4,
			"stripe": Color("#f4efe4"), "stripe_glow": 0.3, "price": 60},
	{"id": "blue", "name": ["Wiślany błękit", "Vistula blue"], "paint": Color("#2f72c8"), "glow": 1.5,
			"stripe": Color("#f4efe4"), "stripe_glow": 0.3, "price": 80},
	{"id": "yellow", "name": ["Żółty jak tramwaj", "Tram yellow"], "paint": Color("#ecc02a"), "glow": 1.2,
			"stripe": Color("#23211f"), "stripe_glow": 0.0, "price": 100},
	{"id": "black", "name": ["Czarny lakier", "Black paint"], "paint": Color("#1d1e24"), "glow": 4.5,
			"stripe": Color("#b9bec8"), "stripe_glow": 0.9, "price": 120},
	{"id": "pink", "name": ["Różowy pączek", "Doughnut pink"], "paint": Color("#e87aa6"), "glow": 1.3,
			"stripe": Color("#f4efe4"), "stripe_glow": 0.3, "price": 150},
	{"id": "gold", "name": ["Złoto Syrenki", "Mermaid gold"], "paint": Color("#d6a630"), "glow": 1.5,
			"stripe": Color("#2b2620"), "stripe_glow": 0.0, "price": 0, "eggs": GOLD_EGGS},
	{"id": "scale", "name": ["Łuska Syreny", "Mermaid scale"], "paint": Color("#2a9d8f"), "glow": 1.4,
			"stripe": Color("#f4efe4"), "stripe_glow": 0.3, "price": 0, "syrenki": 5},
	{"id": "silver", "name": ["Srebro Syreny", "Mermaid silver"], "paint": Color("#c9ced6"), "glow": 1.1,
			"stripe": Color("#2b2620"), "stripe_glow": 0.0, "price": 0, "syrenki": 20},
	# PR 3 of the drift side quest (drift_event.gd): the prize of the Puchar Bokiem, WNRC's neon red; owned
	# only by winning it (`prize`: the questline's id), never bought.
	{"id": "bokiem", "name": ["Neon Bokiem", "Bokiem neon"], "paint": Color("#ff2d55"), "glow": 1.8,
			"stripe": Color("#111318"), "stripe_glow": 0.0, "price": 0, "prize": "bokiem"},
]

var wallet: Node
var hud: CanvasLayer
var dialogue: Node
var car: CharacterBody3D
var map: Node3D
## lane_graph.gd (unused since the forecourt left the street; main.gd still hands it over).
var graph
## Is anything else on (a job, a race, a rescue, the police, the helicopter)? -> bool.
var busy: Callable
## The egg cards found, -> int (egg_book.gd found_total; unset: the wallet's eggs).
var eggs_found: Callable
## Loop 3h slice 2: the Syrenki found, -> int (unset: the wallet's `syrenki`).
var syrenki_found: Callable
## --garage: shown whatever the wallet says (no toast), and the card opens without the question.
var force := false
## Loop 3h slice 4: the guided first 10 minutes (first10.gd) keep the "it's open" toast back until
## their garage beat, earnings or not. The place itself is on the map and open the whole time.
var held := false
## Automatic workshop invitations yield to the story, even during a temporary start block.
var story_pending: Callable
## A friend's story call is owed (story_quests.gd `owes`): the goal's toast waits for it.
var story_owed: Callable
## --garage=parts: the card opens on the parts tab (G13).
var start_tab := GarageCard.HUB
## --garage-log: the card, the buys and the paints.
var log_on := false
## Time spent in this script since the bench last read it (µs).
var spent_usec := 0
## The forecourt's middle, on the ground.
var at := Vector3.INF
## The card (built at the first open).
var card: Control
var _shown := false
## The circle of light on the forecourt (MARK_NEAR).
var _beacon: Node3D
## The side card's question (WJEŻDŻAM / NIE TERAZ) is up and this garage's.
var _asking := false
var _cool := false
## How long the goal's toast has stood so far.
var _telling := 0.0
var _t := 0.0
var _open := false
## Keep the cover up through the equipped cabin's actual draw, even on a fast exit.
var cabin_pending := false


# --- the rules (static: check_garage.gd) -----------------------------------------------------

## The paint `id`'s row, or {} if there is none.
static func find(id: String) -> Dictionary:
	for p in PAINTS:
		if str(p["id"]) == id:
			return p
	return {}


## What a tap on `id` would do with `zl` złoty, `owned` (id -> day) and `eggs` egg cards found:
## "on" (on the car now), "switch" (owned: free), "buy" (affordable), "short" (too little money),
## "locked" (gold, too few eggs; loop 3h slice 2: or too few `syrenki`; PR 3 of the drift quest: a prize not
## won yet), "" (no such paint).
static func rule(id: String, current: String, zl: int, owned: Dictionary, eggs: int, syrenki := 0, respect := 0) -> String:
	var p := find(id)
	if p.is_empty():
		return ""
	if id == current:
		return "on"
	if owned.has(id) or id == DEFAULT:
		return "switch"
	if p.has("prize"):
		return "locked"  # a quest's prize: owned once won (drift_event.gd puts it in `paints`)
	if p.has("eggs"):
		return "switch" if eggs >= int(p["eggs"]) else "locked"
	if p.has("syrenki"):
		return "switch" if syrenki >= int(p["syrenki"]) else "locked"
	return "buy" if zl >= Upgrades.with_respect(int(p["price"]), respect) else "short"


## The garage shows once the player has earned anything: a job done, złoty in hand or a paint
## bought.
static func open_rule(jobs: Dictionary, zl: int, owned: Dictionary) -> bool:
	var n := 0
	for k in jobs:
		n += int(jobs[k])
	return n > 0 or zl > 0 or not owned.is_empty()


# --- setup -----------------------------------------------------------------------------------

## The forecourt on the ground at SPOT, its diamond on the maps from the start; the car's saved paint.
## The one line that tells a player what the nitro they just bought does, for the controls in use.
static func nitro_words() -> Array[String]:
	if Gamepad.in_use():
		return [Gamepad.fmt("Nitro gotowe: {lb} albo {rb}. Dwie butle."), Gamepad.fmt("Nitro fitted: {lb} or {rb}. Two bottles.")]
	return ["Nitro gotowe: stuknij błyskawicę. Dwie butle.", "Nitro fitted: tap the bolt. Two bottles."]


func setup(_world: Node3D) -> void:
	var y: float = map.ground_height(SPOT.x, SPOT.y) if map != null else 0.0
	at = Vector3(SPOT.x, y, SPOT.y)
	if hud != null:
		# F 2026-12-21: his name stands under the spanner on the full map (the same word in both languages).
		hud.markers.put_all("garage", [{"key": "workshop", "layer": MapMarkers.Layer.SERVICE, "at": SPOT, "colour": GARAGE_COLOUR,
				"shape": MapIcons.POI_WRENCH, "group": "garage", "extra": {"name": "MIREK"}}])
		hud.goal_text = goal_text
	_beacon = Beacon.new()
	_beacon.name = "GarageMark"
	add_child(_beacon)
	_beacon.setup(GARAGE_COLOUR, GARAGE_COLOUR)
	apply_saved()
	apply_car()
	_refresh(true)
	if dialogue != null and "garage_ad" in dialogue:
		dialogue.garage_ad = can_buy  # the host's ad for Mirek's (a method: safe once the garage is freed)
	print("garage: %s at %.0f, %.0f (%s); paint %s, %d owned%s" % [NAME[0], at.x, at.z, STREET,
			current(), owned().size() + 1, ", told" if _shown else ", not told yet"])


# --- the paints --------------------------------------------------------------------------------

func current() -> String:
	return str(wallet.paint) if wallet != null and not find(str(wallet.paint)).is_empty() else DEFAULT


func owned() -> Dictionary:
	return wallet.paints if wallet != null else {}


func eggs_now() -> int:
	if eggs_found.is_valid():
		return int(eggs_found.call())
	return wallet.eggs_found() if wallet != null else 0


func syrenki_now() -> int:
	if syrenki_found.is_valid():
		return int(syrenki_found.call())
	return wallet.syrenki.size() if wallet != null else 0


## What a tap on `id` would do now (`rule`).
func rule_now(id: String) -> String:
	return rule(id, current(), int(wallet.zl) if wallet != null else 0, owned(), eggs_now(), syrenki_now(), respect_now())


## Buys or switches to `id` when the rule allows: the wallet pays a buy, the paint is owned and on
## the car, saved. Returns the rule that applied ("buy", "switch"), or why not.
func choose(id: String) -> String:
	var r := rule_now(id)
	if r not in ["buy", "switch"]:
		return r
	var price := price_now(id) if r == "buy" else 0
	var refusal: String = wallet.commit_shop(price, func() -> void:
		if id != DEFAULT and not wallet.paints.has(id):
			wallet.paints[id] = today()
		if r == "buy":
			_goal_bought(id)
		wallet.paint = id
	)
	if refusal != "":
		return refusal
	paint_car(id)
	painted.emit(id)
	_refresh(true)
	shop_action.emit("paint", id, price)
	if r == "buy":
		print("garage: bought %s for %d zł -> %d zł left" % [id, price, wallet.zl])
	else:
		print("garage: switched to %s (owned, free)" % id)
	return r


## The car wears paint `id` (car.gd `set_paint`: the body mesh made again once).
func paint_car(id: String) -> void:
	var p := find(id)
	if p.is_empty() or car == null:
		return
	car.set_paint(p["paint"], p["stripe"], float(p["glow"]), float(p["stripe_glow"]))


## The saved paint on the car (at the start; --paint sets the wallet's first).
func apply_saved() -> void:
	if current() != DEFAULT:
		paint_car(current())


## --paint=<id>: the car starts with that paint, owned for this run (with --nosave nothing stays).
func preset(id: String) -> bool:
	if find(id).is_empty() or wallet == null:
		push_warning("--paint=%s: no such paint (%s)" % [id, ", ".join(PAINTS.map(func(p: Dictionary) -> String: return str(p["id"])))])
		return false
	if id != DEFAULT:
		wallet.paints[id] = today()
	wallet.paint = id
	paint_car(id)
	print("garage: --paint=%s" % id)
	return true


static func today() -> int:
	var d := Time.get_date_dict_from_system()
	return int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])


## Mirek's line for `tag` (dialogue.json "garage": hello, buy, black, green, gold, switch, short,
## locked, plus G13's parts, tt, nitro, part, max) as [pl, en].
func line(tag: String) -> Array:
	if dialogue == null:
		return ["", ""]
	var l: Array = dialogue.line("garage", tag, true)
	return [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]


# --- the shop: cars, nitro, parts (G13) -------------------------------------------------------

## The shop's state for upgrades.gd's rules.
func shop_state() -> Dictionary:
	if wallet == null:
		return {"car": Upgrades.DEFAULT_CAR, "cars": {}, "nitro": false, "tune": {}}
	var open: Array = []
	for c: Dictionary in Upgrades.CARS:
		if c.has("open") and bool(wallet.keep.get(Upgrades.OPEN_KEY + str(c["id"]), false)):
			open.append(str(c["id"]))
	return {"car": wallet.car, "cars": wallet.cars, "nitro": wallet.nitro, "tune": wallet.tune, "open": open, "respect": wallet.respect,
			"roof": Upgrades.roof_worn(wallet.keep, wallet.tune), "gift": gift_waiting(),
			Upgrades.BOAR: Upgrades.boar_worn(wallet.keep)}


## Something at Mirek's the wallet pays for now (KEBAB FM's ad, dialogue.gd `garage_ad`).
func can_buy() -> bool:
	return not story_due() and not recommendation().is_empty()


func story_due() -> bool:
	return story_pending.is_valid() and bool(story_pending.call())


## The first replacement car sets the threshold. Never advertise cosmetics or a locked item.
## The guide can hold the introduction while the forecourt itself is already usable.
func recommendation() -> Array:
	if at == Vector3.INF or wallet == null or wallet.zl < Upgrades.price("bolonez", wallet.tune):
		return []
	for id: String in Upgrades.ORDER:
		if Upgrades.kind(id) in ["car", "part", "nitro"] and item_rule_now(id) == "buy":
			return Upgrades.find(id)["name"]
	return []


## The garage's row in QUESTS and the pin CO TERAZ?'s garage suggestion puts (main.gd `_quest_entries`,
## phone.gd `_next`): {} before setup.
func quest_entry() -> Dictionary:
	if at == Vector3.INF:
		return {}
	return Lines.entry("garage", "garage", Lines.Line.CAR, NAME[0], NAME[1], Vector2(at.x, at.z), GARAGE_COLOUR)


## The first thing in the shop's order (Upgrades.ORDER) the wallet pays for now, else the first paint
## (PAINTS): its name [pl, en]; [] when nothing is affordable or the garage is not shown yet (CO TERAZ?'s
## garage suggestion, phone.gd).
func best_buy() -> Array:
	if not _shown or wallet == null:
		return []
	for id: String in Upgrades.ORDER:
		if item_rule_now(id) == "buy":
			return Upgrades.find(id).get("name", ["", ""])
	for p: Dictionary in PAINTS:
		if rule_now(str(p["id"])) == "buy":
			return p["name"]
	return []


## What a tap on shop item `id` would do now (upgrades.gd `rule`).
func item_rule_now(id: String) -> String:
	return Upgrades.rule(id, int(wallet.zl) if wallet != null else 0, shop_state())


## Buys or switches to shop item `id` when the rule allows (the wallet pays; a car is bought once and
## then switched to for free, a part's next level is bought, the nitro once; a roof load is worn from the
## moment it is bought, swapped for another for free and taken off by choosing it again), saved and put on
## the car. Returns the rule that applied ("buy", "switch", "worn") or why not.
func choose_item(id: String) -> String:
	var r := item_rule_now(id)
	if r == "gift":
		return take_gift(id)
	if r not in ["buy", "switch", "worn"]:
		return r
	var kind := Upgrades.kind(id)
	var price := price_now(id) if r == "buy" else 0
	if kind == "dashboard":
		if not wallet.try_keep_toggle(Upgrades.BOAR, r == "switch"):
			return "failed"
	else:
		var refusal: String = wallet.commit_shop(price, func() -> void:
			match kind:
				"car":
					if r == "buy":
						wallet.cars[id] = today()
					wallet.car = id
				"nitro":
					wallet.nitro = true
				"look", "gear":
					wallet.tune[id] = 1
				"roof":
					if r == "buy":
						wallet.tune[id] = 1
					if r == "worn":
						wallet.keep_unset(Upgrades.ROOF_ON)
					else:
						wallet.keep_progress(Upgrades.ROOF_ON, id)
				"part":
					wallet.tune[id] = Upgrades.level(wallet.tune, id) + 1
			if r == "buy":
				_goal_bought(id)
		)
		if refusal != "":
			return refusal
	if r == "buy":
		print("garage: bought %s for %d zł -> %d zł left" % [id, price, wallet.zl])
	elif kind == "roof":
		print("garage: %s %s the roof" % [id, "on" if r == "switch" else "off"])
	elif kind == "car":
		print("garage: switched to the %s (owned, free)" % id)
	apply_car()
	upgraded.emit(id)
	shop_action.emit({"buy": "upgrade", "worn": "take_off"}.get(r, "switch"), id, price)
	return r


# --- Mirek's gift: one roof load free --------------------------------------------------------------

func gift_waiting() -> bool:
	return wallet != null and str(wallet.keep.get(GIFT, "")) == GIFT_WAITING


## The first mission is over: the gift waits and Mirek may call, once per save. A save with both starters
## already gets neither; one whose player met or refused Mirek before `quiet`ly keeps the gift in MY CAR.
func earn_gift(quiet := false) -> void:
	if wallet == null or wallet.keep.has(INVITE) or wallet.keep.has(GIFT):
		return
	var both := Upgrades.STARTERS.all(func(id: String) -> bool: return Upgrades.has_look(wallet.tune, id))
	if not both:
		wallet.keep_progress(GIFT, GIFT_WAITING)
	wallet.keep_set(INVITE, INVITE_DONE if both or quiet else INVITE_PENDING)


## Mirek has had his answer: he never asks again.
func settle_invite() -> void:
	if wallet != null and str(wallet.keep.get(INVITE, "")) == INVITE_PENDING:
		wallet.keep_set(INVITE, INVITE_DONE)


## The invitation shown or answered, for the play stats (play_stats.gd "garage").
func invite_said(action: String) -> void:
	mode = "remote"
	shop_action.emit(action, "", 0)


## Takes starter `id` as the gift: owned, on the roof and the gift gone in one write. Returns "gift", or
## "failed" with everything as it was when the save could not be written.
func take_gift(id: String) -> String:
	if item_rule_now(id) != "gift":
		return ""
	var kept := {Upgrades.ROOF_ON: id, GIFT: GIFT_TAKEN, INVITE: INVITE_DONE}
	if str(wallet.keep.get(SAVING, "")) == id:
		kept.merge({SAVING: null, SAVING_TOLD: null})
	if not wallet.take_free(id, kept):
		return "failed"
	print("garage: %s taken as Mirek's gift" % id)
	apply_car()
	upgraded.emit(id)
	shop_action.emit("gift", id, 0)
	return "gift"


## The roof loads owned and all there are: the shelf's count.
func roof_count() -> Vector2i:
	var n := 0
	for r: Dictionary in Upgrades.ROOFS:
		n += 1 if wallet != null and Upgrades.has_look(wallet.tune, str(r["id"])) else 0
	return Vector2i(n, Upgrades.ROOFS.size())


## What the map's MOJE AUTO button adds to its name while the gift waits (full_map.gd `my_car_gift`), else [].
func my_car_gift() -> Array:
	return line("my_car_gift") if gift_waiting() else []


## MOJE AUTO from the map: Mirek's roof screen while his gift waits, else the player's own things.
func open_my_car() -> void:
	if gift_waiting():
		open_card(GarageCard.ROOF, "remote")
	else:
		open_card(GarageCard.HUB, "mine")


## The car wears the wallet's model, tuning and nitro (at the start, and after every purchase).
func apply_car() -> void:
	if car == null or wallet == null:
		return
	var st := Upgrades.stats(str(wallet.car), wallet.tune, bool(wallet.nitro))
	if car.has_method("set_feel"):
		car.feel = car.FEEL_PLAIN.merged(Upgrades.feel(str(wallet.car)), true)
	car.set_tuning(float(st["top_mult"]), float(st["pull"]), float(st["grip"]), float(st["high"]), float(st["turn"]))
	car.nitro_owned = bool(wallet.nitro)
	if str(wallet.car) != car.model:
		car.set_model(str(wallet.car))
	if car.has_method("set_dashboard_boar"):
		car.set_dashboard_boar(Upgrades.boar_worn(wallet.keep))
	if car.has_method("set_looks"):
		car.set_looks(Upgrades.has_look(wallet.tune, "wing"), Upgrades.has_look(wallet.tune, "neon"),
				Upgrades.roof_worn(wallet.keep, wallet.tune))
	if hud != null and hud.has_method("set_nitro"):
		hud.set_nitro(car.nitro_owned, car.nitro_charge, car.nitro_bottles, car.nitro_on)


## --upgrades=all: every car, the nitro and every part at level 3, for this run (with --nosave nothing
## stays); --upgrades=tt|nitro (or any car id of upgrades.gd CARS): just that.
func preset_upgrades(what: String) -> void:
	if wallet == null:
		return
	if what.ends_with("+boar"):
		wallet.keep_progress(Upgrades.BOAR, true)
		what = what.trim_suffix("+boar")
	if what in ["all", "tt"]:
		wallet.cars["tt"] = today()
		wallet.car = "tt"
	elif not Upgrades.car(what).is_empty():
		# --upgrades=bolonez|paszat|mjata|kadilak|gr86|porsza|bawarka|mruczelago: that car, owned and on the road.
		wallet.cars[what] = today()
		wallet.car = what
	if what in ["all", "nitro"]:
		wallet.nitro = true
	if what == "all" or Upgrades.kind(what) in ["look", "gear", "roof"]:  # --upgrades=seat|bag|wing|neon|roof_sofa
		wallet.tune = {"tyres": 3, "engine": 3} if what == "all" else {what: 1}
		if Upgrades.kind(what) == "roof":
			wallet.keep_progress(Upgrades.ROOF_ON, what)
	apply_car()
	print("garage: --upgrades=%s" % what)


# --- saving for one thing ------------------------------------------------------------------------

## What a tap on `id` would do, a paint or a shop item (no id is both: check_garage.gd).
func any_rule_now(id: String) -> String:
	return item_rule_now(id) if Upgrades.kind(id) != "" else rule_now(id)


func respect_now() -> int:
	return int(wallet.respect) if wallet != null and "respect" in wallet else 0


## What `id`, a paint or a shop item, costs this player now, the discount for respect taken off.
func price_now(id: String) -> int:
	if Upgrades.kind(id) != "":
		return Upgrades.price(id, wallet.tune, respect_now())
	return Upgrades.with_respect(int(find(id).get("price", 0)), respect_now())


## The id saved for, or "". A goal that can't be bought any more (owned another way, off sale, unknown to
## this build) is dropped, and the next save writes that; a locked one only waits.
func goal() -> String:
	if wallet == null or not wallet.keep.has(SAVING):
		return ""
	var id := str(wallet.keep[SAVING])
	var r := any_rule_now(id)
	if r in ["buy", "short"]:
		return id
	if r != "locked":
		_drop_goal()
	return ""


## Pins `id` as the goal in place of any other, or takes the pin off when it is the goal already. Only a
## thing short of money can be pinned. Returns "on", "off" or "" (nothing changed).
func save_for(id: String) -> String:
	if wallet == null or any_rule_now(id) != "short":
		return ""
	var off := goal() == id
	_drop_goal()
	wallet.keep_set(SAVING, null if off else id)
	shop_action.emit("goal_off" if off else "goal", id, price_now(id))
	return "off" if off else "on"


func _drop_goal() -> void:
	wallet.keep_unset(SAVING)
	wallet.keep_unset(SAVING_TOLD)


## The purchase's own save writes it. A part's next level is a new goal, to be pinned again.
func _goal_bought(id: String) -> void:
	if str(wallet.keep.get(SAVING, "")) == id:
		_drop_goal()


## The HUD's money after a payment (hud.gd `goal_text`): "Bolonez 180/300", "" without a goal.
func goal_text() -> String:
	var id := goal()
	if id == "":
		return ""
	var word := GarageCard.short_name(id) if Upgrades.kind(id) != "" else GarageCard.paint_word(find(id))
	var need := price_now(id)
	return "%s %d/%d" % [word, mini(int(wallet.zl), need), need]


## The goal is reached: one toast, once, when nothing else is on and no friend is about to call. It counts
## as told only once it has stood TOLD_AFTER s: a queued toast can expire unread, and a First Steps reward
## for the same payment can push it off after a second or two (seen in play, 2026-12-23).
func _tell_goal() -> void:
	if hud == null or wallet == null or not wallet.keep.has(SAVING) or bool(wallet.keep.get(SAVING_TOLD, false)):
		return
	var id := goal()
	if id == "" or any_rule_now(id) != "buy":
		return
	if (busy.is_valid() and bool(busy.call())) or (story_owed.is_valid() and bool(story_owed.call())):
		return
	var row: Dictionary = Upgrades.find(id) if Upgrades.kind(id) != "" else find(id)
	var say := line("save_reached")
	var pl := str(say[0]).replace("{what}", str(row["name"][0]))
	var en := str(say[1]).replace("{what}", str(row["name"][1]))
	if hud.toast_is(pl):
		_telling += CHECK_EVERY
		if _telling >= TOLD_AFTER:
			_telling = 0.0
			wallet.keep_set(SAVING_TOLD, true)
	else:
		_telling = 0.0
		hud.toast(pl, en)


# --- the forecourt -----------------------------------------------------------------------------

func is_shown() -> bool:
	return _shown


func is_open() -> bool:
	return _open


## Mirek's one invitation tells of him (mirek_call.gd, joined beside the garage): no first-earnings toast then.
var call_tells := false


## The rule says the player has earned something (the first time: a toast saying where). The
## diamond on the maps does not wait for it (F 2026-11-24: always on the map; put in `setup`).
func _refresh(quiet := false) -> void:
	var on := force or (not held and wallet != null and open_rule(wallet.jobs, int(wallet.zl), wallet.paints))
	if on == _shown:
		return
	_shown = on
	if on and not quiet and not force and not call_tells and hud != null and can_buy() and not bool(wallet.keep.get("garage_told", false)):
		wallet.keep["garage_told"] = true
		wallet.save()
		hud.toast("Warsztat Mirka otwarty: Emilii Plater",
				"Mirek's garage is open: Emilii Plater")
		if log_on:
			print("garage: shown (the first earnings)")


func _process(dt: float) -> void:
	_t += dt
	if _t < CHECK_EVERY:
		return
	_t = 0.0
	var t0 := Time.get_ticks_usec()
	tick()
	spent_usec += Time.get_ticks_usec() - t0


## One look: the rule, and the car on the forecourt, slow, nothing else on -> the question (with
## --garage: the card at once). The question goes when the car leaves or something else starts.
func tick() -> void:
	_refresh()
	if _open or car == null or at == Vector3.INF:
		return
	_tell_goal()
	var p := car.global_position
	var d := Vector2(p.x - at.x, p.z - at.z).length()
	_mark(d)
	if _asking:
		if hud == null or not hud.card_is(self):
			_asking = false  # another card took its place: asked again when it has gone
		elif d > RING + 3.0 or (busy.is_valid() and bool(busy.call())):
			_drop_question()
		return
	if _cool:
		_cool = d < COOL
		return
	if d > RING or car.vel.length() > STOP_SPEED:
		return
	if busy.is_valid() and bool(busy.call()):
		return
	if force:
		open_card(start_tab)
		return
	if hud == null or hud.card_showing():
		return
	_ask()


## The forecourt's circle of light: near it, with nothing else on (`busy`: the main mission's
## own marks stand alone while it runs), and not once the car stands there.
func _mark(d: float) -> void:
	if _beacon == null:
		return
	var on := d < MARK_NEAR and d > RING and not (busy.is_valid() and bool(busy.call()))
	if on and not _beacon.visible:
		_beacon.place(at, MARK_R, true, false)
	elif not on:
		_beacon.visible = false


## The side card at the door: WARSZTAT U MIRKA, Mirek's call, WJEŻDŻAM / NIE TERAZ; its buttons
## come to `card_pressed` (hud.gd `own_card`).
func _ask() -> void:
	var say := line("ask")
	var yes := line("ask_yes")
	var no := line("ask_no")
	_asking = true
	hud.show_side_card(str(NAME[0]).to_upper(), str(say[0]), PackedStringArray(["%s|%s" % yes, "%s|%s" % no]),
			GARAGE_COLOUR, str(NAME[1]), str(say[1]))
	hud.own_card(self)
	if log_on:
		print("garage: asked at the door")


func _drop_question() -> void:
	_asking = false
	if hud != null and hud.card_is(self):
		hud.hide_card()


## A button of the question: 0 drives in (the card opens), 1 not now (asked again once the car
## has left the forecourt).
func card_pressed(index: int) -> void:
	_drop_question()
	if index == 0:
		open_card(start_tab)
	else:
		_cool = true


## Enter on a keyboard answers the question with its first button (F: "press enter").
func _unhandled_key_input(event: InputEvent) -> void:
	if not _asking:
		return
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		card_pressed(0)


## The card opens (main.gd pauses the game under it: `opened`).
## G2: "garage" at Mirek's (buy, tune, paint), "mine" from the full map's MOJE AUTO (look and
## switch what is owned; buying waits for the workshop), "remote" for Mirek's roof screen opened from the
## street (his invitation, or MOJE AUTO while the gift waits), "lot" for the car lot (later).
var mode := "garage"
var _card_language := ""


## The player's car belongs to a race for now: a drag has its tuning, a rally has lent another one, a closed race is under way.
## Rivals and Kebabulo are matched to the class on the start line, so MOJE AUTO waits for their races too.
## The sightseeing bus and every other lent vehicle count too: a switch mid-run would finish the job in the wrong one.
static func car_races(player: Node, meet: Node, tajny: Node = null) -> bool:
	return (player.has_method("borrowed") and player.borrowed()) or (meet != null and meet.tuned()) \
			or (tajny != null and tajny.racing()) or player.get("rally") != null \
			or player.get_tree().get_nodes_in_group(&"rivals").any(func(r: Node) -> bool: return r.racing()) \
			or not player.get_tree().get_nodes_in_group(&"town_closed").is_empty()


func open_card(start_tab := GarageCard.HUB, how := "garage") -> void:
	if _open or hud == null:
		return
	_open = true
	# Astra bug hunt 2026-12-07 A24: tabs and swatches take their language when built.
	if card != null and _card_language != Lang.code:
		hud.remove_child(card)
		card.queue_free()
		card = null
	if card == null:
		_card_language = Lang.code
		card = GarageCard.new()
		card.name = "garage_card"
		card.garage = self
		card.pt = hud.pt
		card.safe = hud.menu_rect()
		hud.add_child(card)
		card.closed.connect(close_card)
		# PT-91: money that lands while the card is open (First Steps pays on `opened`) shows at once.
		if wallet != null and wallet.has_signal("changed"):
			wallet.changed.connect(card.wallet_changed)
	hud.release_all()
	hud.move_child(card, -1)
	card.pt = hud.pt
	card.safe = hud.menu_rect()
	mode = how
	if how == "garage" and gift_waiting():
		start_tab = GarageCard.ROOF  # the gift first; the shop is one tap away
	card.open(start_tab, how)
	if hud.has_method("stand_alone"):
		hud.stand_alone(card)  # screens v3 (mock 9): the card and its stage alone, no HUD over the box
	if log_on:
		print("garage: the card open (%d zł, paint %s, owned %s, eggs %d)" % [wallet.zl, current(), owned().keys(), eggs_now()])
	opened.emit()


## The platform turns the car round while Mirek's screen is up, so the player drives straight out (the bay
## has one way in). Only a car standing on it: a run may open the card elsewhere (--garage, checks).
func turn_out() -> void:
	if car == null or not car.has_method("relocate") or at == Vector3.INF:
		return
	var p: Vector3 = car.global_position
	if Vector2(p.x - at.x, p.z - at.z).length() > RING + 1.0:
		return
	# The car's front is -Z.
	car.relocate(Transform3D(Basis(Vector3.UP, atan2(FACE.x, FACE.y)), Vector3(at.x, p.y, at.z)))


func close_card() -> void:
	while cabin_pending and _open:
		await get_tree().process_frame
	if not _open:
		return
	_open = false
	if mode == "garage":
		_cool = true
		turn_out()
	if card != null and card.is_open():
		card.close()
	if mode != "mine":
		settle_invite()  # he showed what he has; the gift waits on if it was not taken
	if log_on:
		print("garage: the card closed (paint %s)" % current())
	closed.emit()
