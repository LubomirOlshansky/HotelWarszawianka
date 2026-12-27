extends SceneTree
## The garage loop (2026-10-31): Warsztat u Mirka's rules without the map (garage.gd,
## garage_card.gd's words, wallet.gd's [garage] section, car.gd `set_paint`, eggs E01 and E21).
##   - the paints: 8, ids unique, the factory red free and the default, black and green there
##     (the eggs need them), the gold one behind GOLD_EGGS egg cards, prices 50-150 zł (beta, F 2026-11-17) (ten paints since loop 3h slice 2: the Syrenki ones are free, opened by 5 and 20 Syrenki);
##   - the rule: on / switch / buy / short / locked for each case; when it shows (`open_rule`);
##   - the place (F 2026-11-24): SPOT is mirek.gd's platform, FACE its door, off the street;
##     MOJE AUTO (`mine_shows`) lists only the cars and paints owned;
##   - buying with enough money pays the price once and owns the paint; too little pays nothing;
##     switching to an owned paint (or the factory red) is free; the gold one opens at 5 eggs;
##   - a seeded walk of 200 taps (10 seeds): the złoty never go below 0, what was paid is the sum
##     of the prices of what was bought, nothing is bought twice;
##   - the save: paint and owned paints survive a save and a load (a scratch file);
##   - the car: `set_paint` recolours the body (its vertex colours), keeps its material and its
##     node count;
##   - the shop meshes at both detail levels, with and without the GT wing;
##   - Mirek's lines (dialogue.json "garage"): every tag the card asks for, Polish and English,
##     at most 70 characters;
##   - E01 (crowds.gd `door_egg` at Lusterko, egg_book.gd `fire` with its conditions: black, a
##     Friday or Saturday night, 23-06) and E21 (stop 2 s at Glon, green) fire on synthetic inputs,
##     not without their paint or time, and reward once (+50, +15).
##   - saving for one thing: pin, pay, reach (one toast, only once it is on the screen), buy, reload, a goal
##     that no longer exists; the card's button and the HUD's money after a payment;
## Prints `check_garage: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_garage.gd

const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Garage := preload("res://scripts/garage.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Wallet := preload("res://scripts/wallet.gd")
const EggBook := preload("res://scripts/egg_book.gd")
## The bottle's head start over 12 s of full gas from a stand (m), on the shared speed curve.
const NITRO_AHEAD := 25.0
const Crowds := preload("res://scripts/crowds.gd")
const Car := preload("res://scripts/car.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const RoofLoads := preload("res://scripts/roof_loads.gd")
const RoofTricks := preload("res://scripts/roof_tricks.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Messages := preload("res://scripts/messages.gd")
const Eggs := preload("res://scripts/eggs.gd")
const Buses := preload("res://scripts/buses.gd")
const Props := preload("res://scripts/props.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const SCRATCH := "user://check_garage.cfg"
const TAGS := ["hello", "buy", "black", "green", "gold", "switch", "short", "locked", "parts", "tt", "nitro", "part", "max",
		"mine", "ask", "ask_yes", "ask_no", "cars", "style", "wing", "neon", "wing_buy", "neon_buy", "call", "go", "bag", "bag_buy", "seat", "seat_buy", "seat_saved",
		"save_on", "save_off", "save_short", "save", "unsave", "save_reached", "put_on", "take_off", "bare",
		"roof_taxi", "roof_taxi_buy", "roof_tree", "roof_tree_buy", "roof_kebab", "roof_kebab_buy", "roof_sofa", "roof_sofa_buy"]
const GarageCard := preload("res://scripts/garage_card.gd")
## F 2026-11-24: the workshop's building (the forecourt the game stops the car on is its frame's).
const Mirek := preload("res://scripts/landmarks/mirek.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MirekCall := preload("res://scripts/mirek_call.gd")
const Fakes := preload("res://tools/fakes.gd")
const Main := preload("res://scripts/main.gd")
const Hud := preload("res://scripts/hud.gd")
const FullMap := preload("res://scripts/full_map.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const OfferSlot := preload("res://scripts/offer_slot.gd")


## Stock triangle counts before the detailed bodies, including both lamp surfaces.
## Keep the baseline independent of the builder so a change at both tiers is visible.
const STOCK_TRIANGLES := {
	"hatch": 292, "tt": 540, "bolonez": 564, "paszat": 564, "mjata": 548,
	"kadilak": 610, "gr86": 496, "porsza": 530, "bawarka": 790, "mruczelago": 566,
}


## A car that only stands and is put somewhere (garage.gd `turn_out`).
class TurnCar extends CharacterBody3D:
	func relocate(to: Transform3D) -> void:
		global_transform = to


## A fixed wall clock lets a fresh session load a missed call on either side of its deadline.
class TimedMirek extends "res://scripts/mirek_call.gd":
	var wall_time := 1800000000.0

	func _wall_time() -> float:
		return wall_time

var problems: Array[String] = []


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_check_paints()
	_check_rules()
	_check_place()
	_check_call()
	_check_forecourt_during_opening()
	_check_missed_call()
	await _check_discovery()
	_check_card_language()
	_check_buying()
	for seed_value in 10:
		_check_walk(seed_value + 1)
	_check_save()
	await _check_car()
	_check_lines()
	_check_eggs()
	_check_meshes()
	_check_shop_rules()
	_check_shop_buying()
	_check_shop_save()
	_check_saving()
	await _check_saving_screen()
	await _check_shop_car()
	await _check_looks()
	await _check_roof_loads()
	_check_roof_fit()
	await _check_roof_tricks()
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
	if problems.is_empty():
		print("check_garage: OK (%d paints, the rules, buying and switching, 10 seeded walks, the save, the car's paint, Mirek's %d tags, E01 and E21 once; G13: %d cars, nitro, %d parts x 3 levels, the shop's rules, buying, save, the car's model, tuning and nitro tank; %d looks)" % [
				Garage.PAINTS.size(), TAGS.size(), Upgrades.CARS.size(), Upgrades.PARTS.size(), Upgrades.LOOKS.size()])
		quit(0)
	else:
		for p in problems:
			print("FAIL: " + p)
		print("check_garage: %d problems" % problems.size())
		quit(1)


func _wallet(zl := 0) -> Node:
	var w: Node = Wallet.new()
	w.persistent = false
	w.zl = zl
	root.add_child(w)
	return w


func _garage(w: Node, eggs := 0) -> Node:
	var g: Node = Garage.new()
	g.wallet = w
	g.eggs_found = func() -> int: return eggs
	return g


func _check_paints() -> void:
	var ids := {}
	for p: Dictionary in Garage.PAINTS:
		var id := str(p["id"])
		if ids.has(id):
			problems.append("paint %s twice" % id)
		ids[id] = true
		var name: Array = p["name"]
		if name.size() != 2 or str(name[0]) == "" or str(name[1]) == "":
			problems.append("paint %s: a name without Polish and English" % id)
		var price := int(p["price"])
		if id == Garage.DEFAULT or p.has("eggs") or p.has("syrenki") or p.has("prize"):
			if price != 0:
				problems.append("paint %s: %d zł (want free)" % [id, price])
		elif price < 50 or price > 150:
			problems.append("paint %s: %d zł (want 50-150)" % [id, price])
	if Garage.PAINTS.size() < 6 or Garage.PAINTS.size() > 11:  # 11: the drift quest's prize (PR 3)
		problems.append("%d paints (want 6-11)" % Garage.PAINTS.size())
	for need in ["red", "black", "green", "gold"]:
		if not ids.has(need):
			problems.append("no %s paint" % need)
	if int(Garage.find("black")["price"]) != 120:
		problems.append("black costs %d zł (want 120)" % int(Garage.find("black")["price"]))
	if int(Garage.find("gold").get("eggs", 0)) != Garage.GOLD_EGGS:
		problems.append("gold wants %d eggs (want %d)" % [int(Garage.find("gold").get("eggs", 0)), Garage.GOLD_EGGS])


func _expect(what: String, got: Variant, want: Variant) -> void:
	if got != want:
		problems.append("%s: %s (want %s)" % [what, got, want])


func _check_rules() -> void:
	var owned := {"blue": 1}
	_expect("rule red on", Garage.rule("red", "red", 0, {}, 0), "on")
	_expect("rule red from blue", Garage.rule("red", "blue", 0, owned, 0), "switch")
	_expect("rule blue owned", Garage.rule("blue", "red", 0, owned, 0), "switch")
	var black_zl := int(Garage.find("black")["price"])
	_expect("rule black at its price", Garage.rule("black", "red", black_zl, {}, 0), "buy")
	_expect("rule black a złoty short", Garage.rule("black", "red", black_zl - 1, {}, 0), "short")
	_expect("rule gold 4 eggs", Garage.rule("gold", "red", 9999, {}, 4), "locked")
	_expect("rule scale 4 syrenki", Garage.rule("scale", "red", 9999, {}, 99, 4), "locked")
	_expect("rule bokiem not won", Garage.rule("bokiem", "red", 9999, {}, 99, 99), "locked")
	_expect("rule bokiem won", Garage.rule("bokiem", "red", 0, {"bokiem": 1}, 0), "switch")
	_expect("rule scale 5 syrenki", Garage.rule("scale", "red", 0, {}, 0, 5), "switch")
	_expect("rule gold 5 eggs", Garage.rule("gold", "red", 0, {}, 5), "switch")
	_expect("rule nothing", Garage.rule("chrome", "red", 0, {}, 0), "")
	_expect("shown, nothing earned", Garage.open_rule({}, 0, {}), false)
	_expect("shown, a kebab done", Garage.open_rule({"kebab": 1}, 0, {}), true)
	_expect("shown, money", Garage.open_rule({}, 25, {}), true)
	_expect("shown, a paint bought, spent out", Garage.open_rule({}, 0, {"black": 1}), true)


## F 2026-11-24, 2026-12-22: the lift platform (SPOT) is the building's (mirek.gd WM_PAD), the door faces the
## way the car is put there (FACE), the place is off the street (RING clear of the carriageway's
## middle, WM_O), and MOJE AUTO shows only what is owned (garage_card.gd `mine_shows`).
func _check_place() -> void:
	var f: Vector2 = Mirek.mr_world(Mirek.WM_PAD.x, Mirek.WM_PAD.y)
	if f.distance_to(Garage.SPOT) > 0.3:
		problems.append("place: SPOT %s is %.2f m from mirek.gd's platform %s" % [Garage.SPOT, f.distance_to(Garage.SPOT), f])
	var v: Vector2 = Mirek.mr_world(0.0, 1.0) - Mirek.mr_world(0.0, 0.0)
	if v.dot(Garage.FACE) < 0.999:
		problems.append("place: FACE %s is not the hall's way in %s" % [Garage.FACE, v])
	if Mirek.WM_PAD.y - Garage.RING < 5.0:
		problems.append("place: the platform's ring reaches the carriageway (v %.1f)" % (Mirek.WM_PAD.y - Garage.RING))
	# The bay is there to drive in: the ring stays inside it, clear of the portal and of the tool wall.
	if Mirek.WM_PAD.y - Garage.RING < float(Mirek.WM_BAY[2]) or Mirek.WM_PAD.y + 3.0 > float(Mirek.WM_BAY[3]):
		problems.append("place: the platform's ring is not inside the drive-in bay")
	# Closing Mirek's screen leaves the car on the platform with its nose to the street; a car elsewhere stays.
	var turner := Garage.new()
	var stand := TurnCar.new()
	root.add_child(stand)
	turner.car = stand
	turner.at = Vector3(Garage.SPOT.x, 0.0, Garage.SPOT.y)
	stand.global_position = turner.at + Vector3(1.0, 0.0, 0.0)
	turner.turn_out()
	var nose := -stand.global_transform.basis.z
	_expect("turn out: nose to the street", Vector2(nose.x, nose.z).dot(-Garage.FACE) > 0.999, true)
	stand.global_transform = Transform3D(Basis(), turner.at + Vector3(40.0, 0.0, 0.0))
	turner.turn_out()
	_expect("turn out: not a car elsewhere", stand.global_position.distance_to(turner.at) > 39.0, true)
	stand.queue_free()
	turner.free()
	_expect("mine: a car owned", GarageCard.mine_shows("car", "switch"), true)
	_expect("mine: the car driven", GarageCard.mine_shows("car", "on"), true)
	_expect("mine: a car not bought", GarageCard.mine_shows("car", "buy"), false)
	_expect("mine: a car too dear", GarageCard.mine_shows("car", "short"), false)
	_expect("mine: a part", GarageCard.mine_shows("part", "on"), false)
	_expect("mine: the nitro owned", GarageCard.mine_shows("nitro", "owned"), false)
	_expect("mine: a paint owned", GarageCard.mine_shows("paint", "switch"), true)
	_expect("mine: a paint not bought", GarageCard.mine_shows("paint", "buy"), false)
	_expect("mine: a locked paint", GarageCard.mine_shows("paint", "locked"), false)
	# F 2026-12-10 ("how to tell the player there is Mirek's garage"): the maps show the garage as a
	# spanner icon (a plain diamond said nothing), on both maps in free driving and in the air.
	var src := FileAccess.get_file_as_string("res://scripts/garage.gd")
	if not (src.contains("\"layer\": MapMarkers.Layer.SERVICE, \"at\": SPOT") and src.contains("\"shape\": MapIcons.POI_WRENCH")):
		problems.append("map: the garage's mark is not the spanner icon (MapIcons.POI_WRENCH)")
	if not MapIcons.POI_WRENCH in MapIcons.SERVICE_ICONS:
		problems.append("map: the spanner is not drawn as a SERVICE icon (map_icons.gd SERVICE_ICONS)")
	# F 2026-12-21 ("not prominent on the map"): bigger than the other services, under the main mission's spot.
	for full in [false, true]:
		var half := MapIcons.service_half(MapIcons.POI_WRENCH, full)
		if half <= MapIcons.service_half(MapIcons.POI_MUG, full):
			problems.append("map: Mirek's spanner is no bigger than the other services (%.1f pt)" % half)
		var main_r := Hud.MAIN_SPOT_R * (FullMap.MAIN_PIN_K if full else 1.0)
		if half * 1.25 >= main_r * 0.8:
			problems.append("map: Mirek's spanner (%.1f pt) competes with the main mission's spot (%.1f pt)" % [half * 1.25, main_r])
	for ctx in [MapMarkers.Context.FREE, MapMarkers.Context.AIR]:
		for view in [MapMarkers.View.MINIMAP, MapMarkers.View.FULL_MAP]:
			if not MapMarkers.shows(MapMarkers.Layer.SERVICE, view, ctx):
				problems.append("map: the garage should show on both maps, free and in the air")


## Mirek's one call (mirek_call.gd, F 2026-12-10: "how do we tell the player about Mirek's garage?"):
## due only once something is earned and the car is not already by the forecourt; it rings once per
## save; ODBIERZ sends the player to SPOT with the kit's arrow, no second
## card; the run ends at the forecourt; the first-earnings toast gives way to the call.
func _check_call() -> void:
	var hud: CanvasLayer = Fakes.Hud.new()
	root.add_child(hud)
	var world := Node3D.new()
	root.add_child(world)
	var w := _wallet(0)
	var g := _garage(w)
	g.hud = hud
	var at := [Vector3(Garage.SPOT.x + 900.0, 0.0, Garage.SPOT.y)]
	var m: Node = MirekCall.new(g)
	m.hud = hud
	m.wallet = w
	m.vehicle = func() -> Array: return [at[0], 0.0, false, 0.0]
	root.add_child(m)
	m.setup(world)
	m.set_process(false)
	_expect("call: not due with nothing earned", m.due(), false)
	g.at = Vector3(Garage.SPOT.x, 0, Garage.SPOT.y)
	for cash in [0, 100, 120, 299, 300]:
		w.zl = cash
		_expect("shop promotion at %d" % cash, m.due(), cash >= 300)
	g.story_pending = func() -> bool: return true
	_expect("story before workshop", m.due(), false)
	g.story_pending = Callable()
	w.cars["bolonez"] = 1
	w.tune = {"tyres": 3, "engine": 3}
	_expect("owned, locked and cosmetic items cannot trigger a call", m.due(), false)
	w.tune.clear()
	_expect("a part still qualifies", m.due(), true)
	at[0] = Vector3(Garage.SPOT.x + 40.0, 0.0, Garage.SPOT.y)
	_expect("call: not due by the forecourt (found it already)", m.due(), false)
	at[0] = Vector3(Garage.SPOT.x + 900.0, 0.0, Garage.SPOT.y)
	g.call_tells = true
	var toasts: int = hud.toasts.size()
	g._refresh()
	_expect("call: no first-earnings toast when the call tells", hud.toasts.size(), toasts)
	var director := Activities.new()
	director.add(m)
	_expect("call: rings", m.ring(), true)
	m._process(m.card_life + 0.1)
	_expect("call: a real timeout puts Mirek in the inbox", director.inbox().size(), 1)
	_expect("call: still affordable, the callback rings", director.take_from_inbox(m.tag), true)
	hud.press(0)
	_expect("call: ODBIERZ starts the drive, no second card", int(m.phase), int(m.Phase.RUN))
	_expect("call: answering settles the introduction", bool(w.keep.get("mirek_called", false)), true)
	_expect("call: due no more", m.due(), false)
	_expect("call: the arrow leads to the forecourt", Vector2(m.target_position().x, m.target_position().z).distance_to(Garage.SPOT) < 0.5, true)
	at[0] = Vector3(Garage.SPOT.x + Garage.RING + 1.0, 0.0, Garage.SPOT.y)
	m._run_tick(0.1)
	_expect("call: the drive goes on outside the garage's own ring (where WJEŻDŻAM asks)", m.has_target(), true)
	at[0] = Vector3(Garage.SPOT.x + Garage.RING - 1.0, 0.0, Garage.SPOT.y)
	m.vehicle = func() -> Array: return [at[0], 0.0, true, 0.0]
	m._run_tick(0.1)
	_expect("call: flying over the forecourt does not end the drive", m.has_target(), true)
	m.vehicle = func() -> Array: return [at[0], 0.0, false, 0.0]
	m._run_tick(0.1)
	_expect("call: the drive ends at the forecourt, the arrow down", m.idle() and not m.has_target(), true)
	# The game joins the introduction and draws the spanner.
	if not FileAccess.get_file_as_string("res://scripts/main.gd").contains("_join(MirekCall.new(garage), world)"):
		problems.append("call: main.gd no longer joins Mirek's call")
	if not FileAccess.get_file_as_string("res://scripts/hud.gd").contains("MapIcons.POI_WRENCH:"):
		problems.append("map: hud.gd `poi_mark` has no spanner drawing (it falls back to a square)")
	# CO TERAZ?'s garage suggestion (garage.gd `best_buy`): something the wallet pays for now, none when broke.
	w.zl = 0
	_expect("best buy: nothing with 0 zł", g.best_buy().is_empty(), true)
	w.zl = 5000
	_expect("best buy: a thing named with 5000 zł", g.best_buy().size() == 2 and str(g.best_buy()[0]) != "", true)
	# CO TERAZ?'s garage row pins this entry (garage.gd `quest_entry`), also when QUESTS lists only the next stand;
	# the radio host's ad for Mirek's (dialogue.gd `garage_ad`) is wired by the same setup and follows best_buy.
	g.at = Vector3.INF
	_expect("quest entry: none before setup", g.quest_entry().is_empty(), true)
	var d := Dialogue.new()
	g.dialogue = d
	g.setup(world)
	_expect("quest entry: Mirek's row and pin once set up (CO TERAZ?, QUESTS)", str(g.quest_entry().get("id", "")) == "garage" and g.quest_entry()["at"] == Garage.SPOT, true)
	_expect("radio ad: setup wires dialogue.garage_ad", d.garage_ad.is_valid(), true)
	_expect("radio ad: on with an upgrade affordable", d.garage_ad.is_valid() and bool(d.garage_ad.call()), true)
	w.zl = 0
	_expect("radio ad: off when broke", d.garage_ad.is_valid() and bool(d.garage_ad.call()), false)
	d.free()
	m.free()
	g.free()
	w.free()
	world.free()
	hud.free()


## Mirek waits for the opening to finish even if the car stops on the forecourt.
func _check_forecourt_during_opening() -> void:
	var game := Main.new()
	var world := Node3D.new()
	root.add_child(world)
	game.wallet = _wallet(40) as Wallet
	game.wallet.keep["mirek_called"] = true
	game.dialogue = Dialogue.new()
	world.add_child(game.dialogue)
	game.hud = Hud.new()
	world.add_child(game.hud)
	game.missions = preload("res://scripts/missions.gd").new()
	world.add_child(game.missions)
	game._build_garage(world)
	var car: CharacterBody3D = Car.new()
	world.add_child(car)
	game.car = car
	game._pause = Main.PauseReasons.new(self)
	game.garage.car = car
	var apron: Vector3 = game.garage.at
	car.global_position = apron + Vector3(Garage.RING + 2.0, 0, 0)
	game._open_my_car()
	_expect("AS04: MOJE AUTO opens outside the forecourt", game.garage.is_open(), true)
	game.garage.close_card()
	car.global_position = apron
	game.garage.tick()
	_expect("AS04: closing MOJE AUTO leaves the workshop available", game.hud.card_is(game.garage), true)
	game.garage.card_pressed(0)
	game.garage.close_card()
	game.garage.tick()
	_expect("AS04: closing the workshop cools its invitation", game.hud.card_is(game.garage), false)
	car.global_position = apron + Vector3(Garage.COOL + 1.0, 0, 0)
	game.garage.tick()
	car.global_position = apron
	game.tajny = preload("res://scripts/tajny_klient.gd").new()
	world.add_child(game.tajny)
	game.activities.add(game.tajny)
	game.tajny.phase = game.tajny.Phase.RUN
	game.garage.tick()
	_expect("forecourt: no garage offer during Tajny klient", game.hud.card_is(game.garage), false)
	game.tajny.phase = game.tajny.Phase.IDLE
	game.garage.tick()
	_expect("forecourt: the garage asks once the opening is over", game.hud.card_is(game.garage), true)
	game.wallet.free()
	world.free()
	game.free()


## Reload the missed call with a fresh wallet and activity director, using the original deadline.
func _check_missed_call() -> void:
	const PATH := "user://check_garage_missed.cfg"
	var world := Node3D.new()
	root.add_child(world)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var ctx := GameCtx.new()
	ctx.flags = {"autopilot": false}
	ctx.hud = hud
	ctx.world = world
	var w := Wallet.new()
	w.path = PATH
	w.zl = 300
	w.save()
	ctx.wallet = w
	var shop := _garage(w) as Garage
	shop.at = Vector3(Garage.SPOT.x, 0, Garage.SPOT.y)
	world.add_child(shop)
	var m := TimedMirek.new(shop)
	var director := Activities.new()
	_expect("missed call: an earned introduction installs", m.install(ctx), true)
	world.add_child(m)
	m.setup_in(ctx)
	director.add(m)
	_expect("missed call: the purchase qualifies", m.due(), true)
	m.ring()
	m._process(m.card_life + 0.1)
	_expect("missed call: it starts in the inbox", director.inbox().size(), 1)
	_expect("missed call: it doesn't also ring by itself", m.due(), false)
	w.zl = 299
	_expect("missed call: spending before callback blocks the route", director.take_from_inbox(m.tag), false)
	_expect("missed call: stale entry removed without ringing", m.idle() and director.inbox().is_empty(), true)
	m.free()
	w.free()

	var reloaded := Wallet.new()
	reloaded.path = PATH
	reloaded.load_save()
	ctx.wallet = reloaded
	shop.wallet = reloaded
	var resumed := TimedMirek.new(shop)
	resumed.wall_time += OfferSlot.INBOX_LIFE - 10.0
	var fresh := Activities.new()
	var uptime := [0.0]
	fresh.now = func() -> float: return uptime[0]
	var installed := resumed.install(ctx)
	_expect("missed call: install after restart before the deadline", installed, true)
	if installed:
		world.add_child(resumed)
		resumed.setup_in(ctx)
		shop.story_pending = func() -> bool: return true
		_expect("missed call: a waiting chapter blocks restoration", resumed.missed_call_age(), -1.0)
		shop.story_pending = Callable()
		reloaded.zl = 299
		_expect("missed call: an unaffordable shop blocks restoration", resumed.missed_call_age(), -1.0)
		reloaded.zl = 300
		fresh.add(resumed)
		_expect("missed call: restored to the fresh director's inbox", fresh.inbox().size(), 1)
		uptime[0] = 10.1
		_expect("missed call: restart does not extend the window", fresh.inbox().size(), 0)
	resumed.free()
	reloaded.free()

	var expired := Wallet.new()
	expired.path = PATH
	expired.load_save()
	ctx.wallet = expired
	var late := TimedMirek.new()
	late.wall_time += OfferSlot.INBOX_LIFE + 1.0
	var late_director := Activities.new()
	var late_installed := late.install(ctx)
	if late_installed:
		late_director.add(late)
	_expect("missed call: restart after the deadline keeps Mirek quiet", late_installed or not late_director.inbox().is_empty(), false)
	late.free()
	expired.free()
	world.free()
	hud.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## The workshop is discovered while the tree is paused. Opening MOJE AUTO does not discover it.
func _check_discovery() -> void:
	# A call only rings out once its card is really laid out (hidden rings retry), so the HUD gets a
	# sized viewport (the phone's, like check_call_cards).
	var vp := SubViewport.new()
	vp.size = Vector2i(1266, 585)
	vp.disable_3d = true
	root.add_child(vp)
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	vp.add_child(hud)
	var w := _wallet(300)
	var g := Garage.new()
	g.at = Vector3.ZERO
	g.wallet = w
	g.hud = hud
	g.opened.connect(func() -> void: paused = true)
	g.closed.connect(func() -> void: paused = false)
	var ctx := GameCtx.new()
	ctx.flags = {"autopilot": false}
	ctx.wallet = w
	ctx.hud = hud
	var m := MirekCall.new(g)
	_expect("discovery: the introduction installs", m.install(ctx), true)
	g.open_card("parts", "mine")
	g.close_card()
	_expect("discovery: MOJE AUTO leaves the introduction due", m.due(), true)
	var director := Activities.new()
	m._beacon = Node3D.new()
	m.add_child(m._beacon)
	director.add(m)
	m.ring()
	for i in 3:
		await process_frame
	m._process(m.card_life + 0.1)
	_expect("discovery: missed call before visiting", director.inbox().size(), 1)
	# PT-91: the First Steps reward lands on `opened`, after the card drew; the header follows it.
	var reward := func() -> void: w.pay(50)
	g.opened.connect(reward)
	g.open_card()
	g.opened.disconnect(reward)
	_expect("PT-91: the garage header shows money paid on opening", g.card._money.text, w.money(350))
	_expect("discovery: the forecourt open is recorded synchronously", paused and bool(w.keep.get("mirek_called", false)), true)
	_expect("discovery: visiting retires the missed invitation", director.inbox().is_empty() and not w.keep.has(MirekCall.MISSED_UNTIL), true)
	g.close_card()
	_expect("discovery: the introduction stays quiet after driving away", m.due(), false)
	m.free()
	g.free()
	w.free()
	vp.queue_free()


func _check_buying() -> void:
	var w := _wallet(119)
	var g := _garage(w)
	_expect("buy black with 119 zł", g.choose("black"), "short")
	_expect("119 zł after", int(w.zl), 119)
	_expect("black owned after short", w.paints.has("black"), false)
	w.zl = 270
	_expect("buy black with 270 zł", g.choose("black"), "buy")
	_expect("zł after black", int(w.zl), 150)
	_expect("black owned", w.paints.has("black"), true)
	_expect("paint after buying", str(w.paint), "black")
	_expect("black again", g.choose("black"), "on")
	_expect("back to red", g.choose("red"), "switch")
	_expect("zł after red", int(w.zl), 150)
	_expect("back to black", g.choose("black"), "switch")
	_expect("zł after switching", int(w.zl), 150)
	_expect("gold with 4 eggs", g.choose("gold"), "locked")
	g.eggs_found = func() -> int: return 5
	_expect("gold with 5 eggs", g.choose("gold"), "switch")
	_expect("zł after gold", int(w.zl), 150)
	_expect("gold kept", w.paints.has("gold"), true)
	g.free()
	w.free()


## 200 seeded taps on random paints with random money coming in.
func _check_walk(seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 7919
	var w := _wallet(0)
	var eggs := [0]
	var g := _garage(w)
	g.eggs_found = func() -> int: return eggs[0]
	var paid := 0
	var earned := 0
	var bought := {}
	for i in 200:
		if rng.randf() < 0.3:
			var pay := rng.randi_range(10, 120)
			w.zl += pay
			earned += pay
		if rng.randf() < 0.03:
			eggs[0] += 1
		var p: Dictionary = Garage.PAINTS[rng.randi() % Garage.PAINTS.size()]
		var id := str(p["id"])
		var before := int(w.zl)
		var r: String = g.choose(id)
		if r == "buy":
			if bought.has(id):
				problems.append("seed %d: %s bought twice" % [seed_value, id])
			bought[id] = true
			paid += int(p["price"])
			if before - int(w.zl) != int(p["price"]):
				problems.append("seed %d: %s took %d zł (price %d)" % [seed_value, id, before - int(w.zl), int(p["price"])])
		elif int(w.zl) != before:
			problems.append("seed %d: a %s tap on %s changed the wallet" % [seed_value, r, id])
		if int(w.zl) < 0:
			problems.append("seed %d: the wallet went to %d zł" % [seed_value, w.zl])
		if r in ["buy", "switch"] and str(w.paint) != id:
			problems.append("seed %d: %s chosen, %s on the car" % [seed_value, id, w.paint])
	if earned - paid != int(w.zl):
		problems.append("seed %d: earned %d, paid %d, left %d" % [seed_value, earned, paid, w.zl])
	g.free()
	w.free()


func _check_save() -> void:
	var w := _wallet(500)
	w.persistent = true
	w.path = SCRATCH
	var g := _garage(w)
	var before: int = w.write_count()
	g.choose("green")
	_expect("green purchase writes once", w.write_count() - before, 1)
	var back := _wallet(0)
	back.persistent = true
	back.path = SCRATCH
	back.load_save()
	_expect("green purchase reloads equipped and owned", back.paint == "green" and back.paints.has("green"), true)
	_expect("green purchase reloads the debit", int(back.zl), 500 - int(Garage.find("green")["price"]))
	before = w.write_count()
	g.choose("blue")
	_expect("blue purchase writes once", w.write_count() - before, 1)
	back.load_save()
	_expect("saved paint", str(back.paint), "blue")
	_expect("saved owned", back.paints.keys().size(), 2)
	_expect("saved zł", int(back.zl), 500 - int(Garage.find("green")["price"]) - int(Garage.find("blue")["price"]))
	_expect("green kept", back.paints.has("green"), true)
	# An old save (no [garage] section): the factory red, nothing owned.
	var old := ConfigFile.new()
	old.set_value("wallet", "zl", 77)
	old.save(SCRATCH)
	var w2 := _wallet(0)
	w2.persistent = true
	w2.path = SCRATCH
	w2.load_save()
	_expect("old save's paint", str(w2.paint), "red")
	_expect("old save's zł", int(w2.zl), 77)
	_expect("old save's paints", w2.paints.size(), 0)
	g.free()
	for n in [w, back, w2]:
		n.free()


func _check_car() -> void:
	var car: CharacterBody3D = Car.new()
	root.add_child(car)
	await process_frame
	var body: MeshInstance3D = car.get("_body_mesh")
	if body == null:
		problems.append("car: no body mesh")
		car.free()
		return
	var mat := body.material_override
	var nodes := car.find_children("*", "", true, false).size()
	var w := _wallet(1000)
	var g := _garage(w)
	g.car = car
	g.choose("black")
	var black: Dictionary = Garage.find("black")
	if car.get("paint") != black["paint"]:
		problems.append("car: paint %s after black (want %s)" % [car.get("paint"), black["paint"]])
	if body.material_override != mat:
		problems.append("car: the body's material changed")
	if car.find_children("*", "", true, false).size() != nodes:
		problems.append("car: %d nodes after painting (was %d)" % [car.find_children("*", "", true, false).size(), nodes])
	var cols: PackedColorArray = (body.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var has_black := false
	var has_red := false
	for c in cols:
		has_black = has_black or c.is_equal_approx(black["paint"])
		has_red = has_red or c.is_equal_approx(Color("#d8432f"))
	if not has_black or has_red:
		problems.append("car: the body's colours after black: black %s, red %s" % [has_black, has_red])
	g.free()
	w.free()
	car.free()


func _check_lines() -> void:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var group: Array = (d as Dictionary).get("garage", []) if d is Dictionary else []
	var seen := {}
	for l: Array in group:
		if l.size() < 2 or str(l[0]) == "" or str(l[1]) == "":
			problems.append("garage line without Polish and English: %s" % [l])
			continue
		if str(l[0]).length() > 70:
			problems.append("garage line over 70 characters: %s" % l[0])
		var only: Variant = (l[2] as Dictionary).get("only", "") if l.size() > 2 and l[2] is Dictionary else ""
		seen[str(only)] = true
	for t in TAGS:
		if not seen.has(t):
			problems.append("no garage line for '%s'" % t)


func _check_eggs() -> void:
	var w := _wallet(0)
	var book: EggBook = EggBook.new()
	book.wallet = w
	root.add_child(book)
	if not book.load_eggs():
		problems.append("eggs: no eggs.json")
		return
	for id in ["e01", "e21"]:
		if not id in book.reachable():
			problems.append("%s still waits" % id)
	# E01: the black car at Lusterko's door (crowds.gd), its night and hours (egg_book.gd).
	_expect("door egg, black at Lusterko", Crowds.door_egg("lusterko", "black"), "e01")
	_expect("door egg, red at Lusterko", Crowds.door_egg("lusterko", "red"), "")
	_expect("door egg, black at Smoła", Crowds.door_egg("smola", "black"), "")
	var night := {"pos": Vector3.ZERO, "kmh": 3.0, "look": "Night", "hour": 1.5, "weekday": 6, "paint": "black"}
	var tue := night.duplicate()
	tue["weekday"] = 3
	var early := night.duplicate()
	early["hour"] = 21.0
	early["weekday"] = 5
	var sun_night := night.duplicate()
	sun_night["weekday"] = 7  # Sunday 01:30 is Saturday's night
	var red := night.duplicate()
	red["paint"] = "red"
	_expect("E01 red", book.fire("e01", red), false)
	_expect("E01 Tuesday night", book.fire("e01", tue), false)
	_expect("E01 Friday 21:00", book.fire("e01", early), false)
	var r0 := int(w.respect)
	_expect("E01 Saturday's night, 01:30 Sunday", book.fire("e01", sun_night), true)
	_expect("E01 again", book.fire("e01", night), false)
	_expect("E01 respect", int(w.respect) - r0, 50)
	# E21: stop 2 s within 25 m of Glon, green.
	var e21: Dictionary = book.eggs[book.by_id["e21"]].duplicate(true)
	e21["at"] = Vector2(100.0, 200.0)
	var green := {"pos": Vector3(110.0, 0.0, 200.0), "kmh": 0.0, "flying": false, "paint": "green"}
	var not_green := green.duplicate()
	not_green["paint"] = "red"
	var mem := {}
	var fired := false
	for i in 8:
		if EggBook.step(e21, not_green, mem, 0.5):
			fired = true
	_expect("E21 red", fired, false)
	mem = {}
	var n := -1
	for i in 8:
		if EggBook.step(e21, green, mem, 0.5):
			n = i
			break
	_expect("E21 green, steps of 0.5 s to fire", n, 3)
	var r1 := int(w.respect)
	_expect("E21 recorded", book.record("e21"), true)
	_expect("E21 again", book.record("e21"), false)
	_expect("E21 respect", int(w.respect) - r1, 15)
	book.free()
	w.free()


# --- G13: the upgrade shop (upgrades.gd) ---------------------------------------------------------

func _check_shop_rules() -> void:
	var tt := Upgrades.car("tt")
	var hatch := Upgrades.car("hatch")
	if tt.is_empty() or hatch.is_empty():
		problems.append("shop: the hatch or the TT is missing")
		return
	_expect("TT price", int(tt["price"]), 1500)
	_expect("nitro price", int(Upgrades.NITRO["price"]), 350)
	_expect("hatch is free", int(hatch["price"]), 0)
	for k in ["top", "pull", "grip"]:
		if float(tt[k]) <= float(hatch[k]):
			problems.append("shop: the TT's %s is not above the hatch's" % k)
	for p: Dictionary in Upgrades.PARTS:
		var prices: Array = p["prices"]
		if prices.size() != Upgrades.MAX_LEVEL:
			problems.append("shop: %s has %d levels" % [p["id"], prices.size()])
		for i in prices.size():
			if int(prices[i]) < 100 or int(prices[i]) > 400:
				problems.append("shop: %s level %d costs %d zł (want 100-400)" % [p["id"], i + 1, int(prices[i])])
			if i > 0 and int(prices[i]) <= int(prices[i - 1]):
				problems.append("shop: %s level %d is not dearer than the last" % [p["id"], i + 1])
	for id: String in Upgrades.ORDER:
		var row := Upgrades.find(id)
		var said: bool = Upgrades.kind(id) in ["look", "gear", "roof"] or (row.get("blurb", []) as Array).size() == 2
		if row.is_empty() or (row["name"] as Array).size() != 2 or not said:
			problems.append("shop: %s without names or blurbs in both languages" % id)
		# The card's tile shows the short name whole (F 2026-11-24: everything reads).
		for n: String in (row.get("short", row["name"]) as Array):
			if n.length() > 15:
				problems.append("shop: %s's tile name \"%s\" is over 15 characters" % [id, n])
		if GarageCard.tab_of(id) == "paint":
			problems.append("shop: %s is on no tab of the card" % id)
		if str(row["name"][0]).length() > 32:
			problems.append("shop: %s's Polish name is over 32 characters" % id)
	var st := {"car": "hatch", "cars": {}, "nitro": false, "tune": {}}
	_expect("rule mjata 800", Upgrades.rule("mjata", 800, st), "buy")
	_expect("rule mjata 799", Upgrades.rule("mjata", 799, st), "short")
	_expect("rule tt off sale", Upgrades.rule("tt", 99999, st), Upgrades.RETIRED)
	_expect("rule hatch on", Upgrades.rule("hatch", 0, st), "on")
	_expect("rule nitro 350", Upgrades.rule("nitro", 350, st), "buy")
	_expect("rule nitro 349", Upgrades.rule("nitro", 349, st), "short")
	_expect("rule tyres 100", Upgrades.rule("tyres", 100, st), "buy")
	_expect("rule engine 119", Upgrades.rule("engine", 119, st), "short")
	_expect("rule nothing", Upgrades.rule("turbo", 9999, st), "")
	st = {"car": "tt", "cars": {"tt": 1}, "nitro": true, "tune": {"tyres": 3, "engine": 1}}
	_expect("rule tt on", Upgrades.rule("tt", 0, st), "on")
	_expect("rule hatch back", Upgrades.rule("hatch", 0, st), "switch")
	_expect("rule nitro owned", Upgrades.rule("nitro", 0, st), "owned")
	_expect("rule tyres max", Upgrades.rule("tyres", 9999, st), "max")
	_expect("rule engine level 2", Upgrades.rule("engine", 220, st), "buy")
	_expect("engine 2 price", Upgrades.price("engine", st["tune"]), 220)
	_expect("tyres maxed price", Upgrades.price("tyres", st["tune"]), 0)
	# The numbers: the hatch as it was, the TT and the parts above it.
	var base := Upgrades.stats("hatch", {}, false)
	_expect("hatch top speed km/h", int(base["top_kmh"]), 108)
	_expect("hatch pull", float(base["pull"]), 1.0)
	_expect("hatch grip", float(base["grip"]), 1.0)
	var fast := Upgrades.stats("tt", {"tyres": 3, "engine": 3}, true)
	if int(fast["top_kmh"]) <= int(Upgrades.stats("tt", {}, false)["top_kmh"]) or int(Upgrades.stats("tt", {}, false)["top_kmh"]) <= 108:
		problems.append("shop: the TT and the engine do not add speed")
	if float(fast["grip"]) <= float(Upgrades.stats("tt", {}, false)["grip"]):
		problems.append("shop: the tyres do not add grip")
	_expect("after the TT", int(Upgrades.stats_after("tt", {"car": "hatch", "tune": {}, "nitro": false})["top_kmh"]), int(Upgrades.stats("tt", {})["top_kmh"]))
	_expect("after the nitro", bool(Upgrades.stats_after("nitro", {"car": "hatch", "tune": {}, "nitro": false})["nitro"]), true)
	_check_meme_cars()


## C1a/C1b (F 2026-11-27): the meme cars and the Bawarka: their classes (the TT and the Bawarka
## A, so the Trzy mosty final stays the hardest race; nothing in the shop S), a body each, the top two behind respect, the
## Bawarka locked until the night meet's drag, and the drag's prize.
func _check_meme_cars() -> void:
	const Ladder := preload("res://scripts/ladder.gd")
	var want := {"hatch": 0, "bolonez": 0, "paszat": 1, "mjata": 1, "kadilak": 1, "gr86": 2, "tt": 3, "porsza": 3, "bawarka": 3, "mruczelago": 3}
	for id: String in want:
		var c := Upgrades.car(id)
		if c.is_empty():
			problems.append("cars: %s is missing" % id)
			continue
		_expect("class of %s" % id, Ladder.car_class(float(c["top"]), float(c["pull"])), int(want[id]))
		if not Models.PLAYER_BODIES.has(id):
			problems.append("cars: %s has no body" % id)
		if not (id in (Upgrades.TABS["cars"] as Array)):
			problems.append("cars: %s is not on AUTA" % id)
	var maxed := Upgrades.stats("bawarka", {"engine": Upgrades.MAX_LEVEL})
	if Ladder.car_class(float(maxed["top_mult"]), float(maxed["pull"])) > 4:
		problems.append("cars: the Bawarka with engine 3 is above S")
	if float(Upgrades.car("bawarka")["price"]) <= float(Upgrades.car("tt")["price"]):
		problems.append("cars: the Bawarka is not dearer than the TT")
	for c: Dictionary in Upgrades.CARS:
		var f: Dictionary = c.get("feel", {})
		for k: String in f:
			if not Car.FEEL_PLAIN.has(k) or float(f[k]) < 0.5 or float(f[k]) > 1.7:
				problems.append("cars: %s's feel %s = %s (a known key, 0.5-1.7)" % [c["id"], k, f[k]])
	var st := {"car": "hatch", "cars": {}, "nitro": false, "tune": {}, "open": []}
	_expect("bawarka locked", Upgrades.rule("bawarka", 99999, st), "locked")
	_expect("bolonez to buy", Upgrades.rule("bolonez", 300, st), "buy")
	# The driving feel rethink (F 2026-12-10): seven cars for sale; the TT, GieR 86 and Porsza are off
	# sale (no tile, no purchase) but an owner keeps switching to them and they drive with their parts.
	var for_sale: Array = []
	for c: Dictionary in Upgrades.CARS:
		var cid := str(c["id"])
		if Upgrades.rule(cid, 99999, {"car": "hatch", "cars": {}, "nitro": false, "tune": {}, "open": ["bawarka"], "respect": 99999}) != Upgrades.RETIRED:
			for_sale.append(cid)
	_expect("cars for sale", ",".join(for_sale), "hatch,bolonez,paszat,mjata,kadilak,bawarka,mruczelago")
	for rid: String in ["tt", "gr86", "porsza"]:
		var owned := {"car": "hatch", "cars": {rid: 20261201}, "nitro": false, "tune": {"engine": 2}, "open": [], "respect": 0}
		_expect("%s off sale" % rid, Upgrades.rule(rid, 99999, {"car": "hatch", "cars": {}, "nitro": false, "tune": {}, "open": [], "respect": 99999}), Upgrades.RETIRED)
		_expect("%s kept by its owner" % rid, Upgrades.rule(rid, 0, owned), "switch")
		owned["car"] = rid
		_expect("%s on the road" % rid, Upgrades.rule(rid, 0, owned), "on")
		var drives := Upgrades.stats(rid, owned["tune"])
		if not is_equal_approx(float(drives["top_mult"]), float(Upgrades.car(rid)["top"]) * (1.0 + 2.0 * float(Upgrades.part("engine")["top"]))):
			problems.append("cars: an owned %s does not drive as itself with its parts" % rid)
	# F 2026-11-27: the top cars open with respect (wallet.respect), not at once.
	for id: String in ["mruczelago"]:
		var need := int(Upgrades.car(id).get("respect", 0))
		if need <= 0:
			problems.append("cars: %s has no respect gate" % id)
		st["respect"] = need - 1
		_expect("%s locked under %d respect" % [id, need], Upgrades.rule(id, 99999, st), "locked")
		st["respect"] = need
		_expect("%s open at %d respect" % [id, need], Upgrades.rule(id, 99999, st), "buy")
	st["respect"] = 0
	st["open"] = ["bawarka"]
	_expect("bawarka open", Upgrades.rule("bawarka", 2500, st), "buy")
	_expect("bawarka open, short", Upgrades.rule("bawarka", 2499, st), "short")
	var cars := {}
	var keep := {}
	_expect("drag lost: opened", Upgrades.meet_prize(cars, keep, false, 20261127), "opened")
	_expect("drag lost again", Upgrades.meet_prize(cars, keep, false, 20261127), "")
	_expect("drag won: given", Upgrades.meet_prize(cars, keep, true, 20261127), "given")
	_expect("the Bawarka owned", cars.has("bawarka"), true)
	_expect("drag won again", Upgrades.meet_prize(cars, keep, true, 20261128), "")
	_expect("bawarka owned rule", Upgrades.rule("bawarka", 0, {"car": "hatch", "cars": cars, "tune": {}}), "switch")


## Buying walks: exact prices, levels stop at 3, the nitro once, a car once then free to switch.
func _check_shop_buying() -> void:
	var w := _wallet(0)
	var g := _garage(w)
	_expect("tyres with 0 zł", g.choose_item("tyres"), "short")
	w.zl = 100 + 180 + 280 + 120 + 220 + 320 + 350 + 800 + 10
	var total := int(w.zl)
	for lv in 3:
		_expect("tyres level %d" % (lv + 1), g.choose_item("tyres"), "buy")
	_expect("tyres level after", Upgrades.level(w.tune, "tyres"), 3)
	_expect("tyres past 3", g.choose_item("tyres"), "max")
	for lv in 3:
		_expect("engine level %d" % (lv + 1), g.choose_item("engine"), "buy")
	_expect("engine past 3", g.choose_item("engine"), "max")
	_expect("nitro", g.choose_item("nitro"), "buy")
	_expect("nitro owned", bool(w.nitro), true)
	_expect("nitro again", g.choose_item("nitro"), "owned")
	_expect("the TT, off sale", g.choose_item("tt"), Upgrades.RETIRED)
	_expect("the Mjata", g.choose_item("mjata"), "buy")
	_expect("the Mjata on the road", str(w.car), "mjata")
	_expect("zł left", int(w.zl), 10)
	_expect("the Mjata again", g.choose_item("mjata"), "on")
	_expect("back to the hatch (free)", g.choose_item("hatch"), "switch")
	_expect("on the hatch", str(w.car), "hatch")
	_expect("the Mjata, owned, free", g.choose_item("mjata"), "switch")
	_expect("zł after switching", int(w.zl), 10)
	_expect("paid in all", total - int(w.zl), 100 + 180 + 280 + 120 + 220 + 320 + 350 + 800)
	# Everything the shop lists and sells hands something over for its price: a kind `choose_item` does not
	# know would take the money and give nothing.
	for id: String in Upgrades.ORDER:
		var wb := _wallet(99999)
		wb.respect = 99999
		wb.keep[Upgrades.OPEN_KEY + "bawarka"] = true
		var gb := _garage(wb)
		if gb.item_rule_now(id) == "buy":
			var was := str(gb.shop_state())
			var cost := Upgrades.price(id, wb.tune)
			_expect("buys %s" % id, gb.choose_item(id), "buy")
			_expect("%s costs its price" % id, int(wb.zl), 99999 - cost)
			_expect("%s is handed over" % id, str(gb.shop_state()) != was, true)
			if Upgrades.kind(id) in ["gear", "look", "nitro"]:
				_expect("%s once" % id, gb.choose_item(id), "owned")
		gb.free()
		wb.free()
	# A save that bought the TT before it went off sale keeps it, free to switch to.
	w.cars["tt"] = 20261201
	_expect("an owned TT, off sale, free", g.choose_item("tt"), "switch")
	_expect("zł after the owned TT", int(w.zl), 10)
	g.free()
	w.free()


func _check_shop_save() -> void:
	var w := _wallet(5000)
	w.persistent = true
	w.path = SCRATCH
	var g := _garage(w)
	for id: String in ["mjata", "nitro", "tyres", "tyres", "engine", "bag"]:
		var before: int = w.write_count()
		_expect("buy %s" % id, g.choose_item(id), "buy")
		_expect("%s purchase writes once" % id, w.write_count() - before, 1)
	var back := _wallet(0)
	back.persistent = true
	back.path = SCRATCH
	back.load_save()
	_expect("saved car", str(back.car), "mjata")
	_expect("saved cars", back.cars.has("mjata"), true)
	_expect("saved nitro", bool(back.nitro), true)
	_expect("saved tyres", Upgrades.level(back.tune, "tyres"), 2)
	_expect("saved engine", Upgrades.level(back.tune, "engine"), 1)
	_expect("saved warm bag", Upgrades.has_look(back.tune, "bag"), true)
	_expect("saved zł", int(back.zl), 5000 - 800 - 350 - 100 - 180 - 120 - 80)
	_expect("has progress", back.has_progress(), true)
	# A save from before G13 (a [garage] section with paints only): the hatch, untuned, no nitro.
	var old := ConfigFile.new()
	old.set_value("wallet", "zl", 40)
	old.set_value("garage", "paint", "blue")
	old.set_value("garage", "own_blue", 20261030)
	old.save(SCRATCH)
	var w2 := _wallet(0)
	w2.persistent = true
	w2.path = SCRATCH
	w2.load_save()
	_expect("old save's car", str(w2.car), "hatch")
	_expect("old save's nitro", bool(w2.nitro), false)
	_expect("old save's tune", w2.tune.size(), 0)
	_expect("old save's paint", str(w2.paint), "blue")
	# An edited file naming a car that was never bought, and a level of 9: the hatch, level 3.
	var edited := ConfigFile.new()
	edited.set_value("garage", "car", "tt")
	edited.set_value("garage", "tune_tyres", 9)
	edited.save(SCRATCH)
	var w3 := _wallet(0)
	w3.persistent = true
	w3.path = SCRATCH
	w3.load_save()
	_expect("an unowned car in the file", str(w3.car), "hatch")
	# Driving feel rethink PR 2 (audit): that car is retired, so no tile is left to show for it.
	var st3 := {"car": str(w3.car), "cars": w3.cars, "nitro": false, "tune": w3.tune, "open": [], "respect": 0}
	_expect("the retired TT after the fall-back", Upgrades.rule("tt", 99999, st3), Upgrades.RETIRED)
	# A save that owns a retired car and drives it keeps it on the road after loading.
	var keeps := ConfigFile.new()
	keeps.set_value("garage", "car", "porsza")
	keeps.set_value("garage", "ownc_porsza", 20261120)
	keeps.save(SCRATCH)
	var w4 := _wallet(0)
	w4.persistent = true
	w4.path = SCRATCH
	w4.load_save()
	_expect("an owned retired car loads", str(w4.car), "porsza")
	_expect("its tile", Upgrades.rule("porsza", 0, {"car": str(w4.car), "cars": w4.cars, "nitro": false, "tune": w4.tune, "open": [], "respect": 0}), "on")
	w4.free()
	_expect("a level of 9 in the file", Upgrades.level(w3.tune, "tyres"), 3)
	w3.reset()
	_expect("reset car", str(w3.car), "hatch")
	_expect("reset nitro", bool(w3.nitro), false)
	g.free()
	for n in [w, back, w2, w3]:
		n.free()


## Saving for one thing (garage.gd `goal`): pin, pay, reach, buy, reload, and goals that stop being any.
func _check_saving() -> void:
	for p: Dictionary in Garage.PAINTS:
		_expect("no shop item shares the paint's id %s" % p["id"], Upgrades.kind(str(p["id"])), "")
	var w := _wallet(180)
	w.persistent = true
	w.path = SCRATCH
	var g := _garage(w)
	var hud := Fakes.Hud.new()
	g.hud = hud
	g.dialogue = Dialogue.new()
	root.add_child(g.dialogue)
	var asked: Array = []
	g.shop_action.connect(func(action: String, id: String, price: int) -> void: asked.append([action, id, price]))
	_expect("no goal at first", g.goal(), "")
	_expect("no goal's words", g.goal_text(), "")
	_expect("a thing you can pay for is not saved for", g.save_for("tyres"), "")
	_expect("a locked car is not saved for", g.save_for("mruczelago"), "")
	_expect("an unknown thing is not saved for", g.save_for("rocket"), "")
	_expect("pins the nitro", g.save_for("nitro"), "on")
	_expect("one goal at a time", g.save_for("bolonez"), "on")
	_expect("the goal is the last one pinned", g.goal(), "bolonez")
	_expect("what the stats hear", asked, [["goal", "nitro", 350], ["goal", "bolonez", 300]])
	_expect("pinning costs nothing", int(w.zl), 180)
	_expect("the goal's words", g.goal_text(), "Bolonez 180/300")
	g._tell_goal()
	_expect("no toast before the goal", hud.toasts.size(), 0)
	# Reload: the goal is in the save.
	var back := _wallet(0)
	back.persistent = true
	back.path = SCRATCH
	back.load_save()
	var g2 := _garage(back)
	_expect("the goal after a reload", g2.goal(), "bolonez")
	# Reached: silent under a job and under an owed story call, asked again until it is on the screen, then never.
	w.pay(150)
	_expect("the words never pass the price", g.goal_text(), "Bolonez 300/300")
	var on := [true, true]
	g.busy = func() -> bool: return on[0]
	g.story_owed = func() -> bool: return on[1]
	g._tell_goal()
	on[0] = false
	g._tell_goal()
	_expect("no toast over a job or an owed call", hud.toasts.size(), 0)
	on[1] = false
	hud.toast_waits = true
	g._tell_goal()
	g._tell_goal()
	_expect("a toast not on the screen is asked for again", hud.toasts.size(), 2)
	_expect("and says what is ready", "Bolonez" in str(hud.toasts.back()), true)
	hud.toast_waits = false
	g._tell_goal()
	g._tell_goal()
	hud.toast_waits = true
	g._tell_goal()
	_expect("a toast pushed off after half a second is asked for again", hud.toasts.size(), 3)
	hud.toast_waits = false
	for i in ceili(Garage.TOLD_AFTER / Garage.CHECK_EVERY):
		g._tell_goal()
	hud.toast_waits = true
	g._tell_goal()
	_expect("a toast read is not repeated", hud.toasts.size(), 3)
	_expect("buys the goal", g.choose_item("bolonez"), "buy")
	_expect("buying clears the goal", w.keep.has(Garage.SAVING) or w.keep.has(Garage.SAVING_TOLD), false)
	back.load_save()
	# A part: its level is the goal, the next one is not.
	w.zl = 0
	_expect("pins the tyres", g.save_for("tyres"), "on")
	w.zl = 100
	_expect("buys the tyres", g.choose_item("tyres"), "buy")
	_expect("the next level is not a goal by itself", g.goal(), "")
	# A paint, unpinned and pinned again.
	_expect("pins a paint", g.save_for("black"), "on")
	_expect("the paint's words", g.goal_text(), "Czarny 0/120")
	_expect("the second tap takes the pin off", g.save_for("black"), "off")
	_expect("no goal after it", g.goal(), "")
	g.save_for("black")
	w.zl = 120
	_expect("buys the paint", g.choose("black"), "buy")
	_expect("buying the paint clears the goal", w.keep.has(Garage.SAVING), false)
	# Goals that stop being any: got another way, off sale, from another build, a broken file.
	w.zl = 0
	g.save_for("mjata")
	w.cars["mjata"] = 20261223
	_expect("a goal got another way", g.goal(), "")
	for bad: Variant in ["rocket", "porsza", "hatch", "gold", 7, ["bolonez"]]:
		w.keep[Garage.SAVING] = bad
		_expect("the goal %s is none" % [bad], g.goal(), "")
		_expect("the goal %s has no words" % [bad], g.goal_text(), "")
	g.dialogue.free()
	for n: Node in [g, g2, w, back]:
		n.free()
	hud.free()


## The same on the real screen: the card's button pins, the tile shows it, the HUD's money tells after a payment.
func _check_saving_screen() -> void:
	var lang: GDScript = load("res://scripts/lang.gd")
	var before: String = lang.code
	lang.set_code("pl")
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	await process_frame
	var w := _wallet(180)
	var g := _garage(w)
	g.hud = hud
	g.dialogue = Dialogue.new()
	root.add_child(g.dialogue)
	hud.goal_text = g.goal_text
	w.changed.connect(hud.set_wallet)
	hud.set_wallet(180, 0)
	w.pay(5)
	_expect("without a goal the money goes back to the total", _money_after(hud, 1.7), "185 zł")
	g.open_card("cars")
	g.card.pick_item("bolonez")
	var action: Button = g.card._action
	_expect("the button of a thing you can't afford is live", action.disabled, false)
	_expect("and says what is missing", (action.get_child(0).get_child(1) as Label).text, "brakuje 115 zł")
	action.pressed.emit()
	_expect("the button pins it", g.goal(), "bolonez")
	_expect("its tile has the pin", (g.card._items["bolonez"].get_node("pin") as Control).visible, true)
	_expect("no money was taken", int(w.zl), 185)
	action.pressed.emit()
	_expect("the button takes the pin off", g.goal(), "")
	_expect("its tile has no pin", (g.card._items["bolonez"].get_node("pin") as Control).visible, false)
	action.pressed.emit()
	g.close_card()
	w.pay(15)
	_expect("the payment first", hud._money_text(), "+15 zł")
	_expect("then the goal", _money_after(hud, 1.7), "Bolonez 200/300")
	_expect("its words fit the plate", hud._wallet_width() >= hud._cash.size.x and hud._cash.size.x >= UiKit.measure_text("Bolonez 200/300", UiKit.T_SUB, hud.pt, UiKit.font_for(600)).x, true)
	_expect("for four seconds", _money_after(hud, 3.7), "Bolonez 200/300")
	_expect("then the total", _money_after(hud, 0.5), "200 zł")
	w.spend(20)
	_expect("spending does not show the goal", _money_after(hud, 1.7), "180 zł")
	lang.set_code(before)
	g.dialogue.free()
	g.free()
	w.free()
	hud.free()


## What the wallet's plate says `seconds` later.
func _money_after(hud: CanvasLayer, seconds: float) -> String:
	for i in roundi(seconds / 0.05):
		hud._frame(0.05)
	return hud._money_text()


## The car: the model swap (the same nodes), the tuning's multipliers, the nitro tank, and a real
## 12 s run of the car script on the gas for each model, with and without the nitro.
func _check_shop_car() -> void:
	var car: CharacterBody3D = Car.new()
	root.add_child(car)
	await process_frame
	var nodes := car.find_children("*", "", true, false).size()
	var mesh_before: Mesh = (car.get("_body_mesh") as MeshInstance3D).mesh
	var w := _wallet(100000)
	# The TT and the GieR 86 are off sale (F 2026-12-10): a save that owns them drives them as ever.
	w.cars["tt"] = 20261201
	w.cars["gr86"] = 20261201
	var g := _garage(w)
	g.car = car
	g.choose_item("tt")
	_expect("car model", str(car.get("model")), "tt")
	if (car.get("_body_mesh") as MeshInstance3D).mesh == mesh_before:
		problems.append("car: the TT left the hatch's mesh on")
	# The TT alone carries one more node, its active spoiler (car.gd _fit_spoiler).
	_expect("car nodes after the swap", car.find_children("*", "", true, false).size(), nodes + 1)
	if car.find_child("Spoiler", true, false) == null:
		problems.append("car: the TT has no active spoiler")
	var st := Upgrades.stats("tt", {}, false)
	_expect("car top_mult", is_equal_approx(float(car.get("top_mult")), float(st["top_mult"])), true)
	g.choose_item("tyres")
	var grip_cruise := float(car.get("grip"))
	var base_grip: float = float(Car.PROFILES[Car.Handling.CRUISE]["grip"])
	if grip_cruise <= base_grip * 1.1:
		problems.append("car: grip %.1f with the TT and tyres 1 (profile %.1f)" % [grip_cruise, base_grip])
	car.set_handling(Car.Handling.SPORT)
	if float(car.get("grip")) <= float(Car.PROFILES[Car.Handling.SPORT]["grip"]):
		problems.append("car: the tuning's grip is lost on switching to Sport")
	car.set_handling(Car.Handling.CRUISE)
	g.choose_item("hatch")
	_expect("car back on the hatch", str(car.get("model")), "hatch")
	await process_frame
	if car.find_child("Spoiler", true, false) != null:
		problems.append("car: the hatch kept the TT's spoiler")
	# C1a: each car's own feel: the GieR 86 turns quicker than the hatch, the Bolonez slower, and
	# the hatch is back to the plain numbers after them.
	var plain_turn := float(car.get("turn_cap"))
	g.choose_item("gr86")
	_expect("car model gr86", str(car.get("model")), "gr86")
	if float(car.get("turn_cap")) <= plain_turn or float(car.get("engine_note")) <= 1.0:
		problems.append("car: the GieR 86 turns %.2f (hatch %.2f), note %.2f" % [float(car.get("turn_cap")), plain_turn, float(car.get("engine_note"))])
	g.choose_item("bolonez")
	if float(car.get("turn_cap")) >= plain_turn or float(car.get("steer_time")) <= float(Car.PROFILES[Car.Handling.CRUISE]["steer_time"]):
		problems.append("car: the Bolonez is not heavier to steer than the hatch")
	g.choose_item("hatch")
	_expect("hatch's turn back", is_equal_approx(float(car.get("turn_cap")), plain_turn), true)
	_expect("hatch's note back", float(car.get("engine_note")), 1.0)
	# N1 nitro: not owned = never on; owned: a press (the tap) fires one bottle for NITRO_BURN s,
	# holding adds nothing, the next press fires the next bottle, an empty kit stays off, a bottle
	# refills in NITRO_REFILL s, BRAKE ends a burn and keeps the rest, a press on the drag's line
	# (`nitro_wait`) waits for the green, a press while parked is kept only NITRO_KEEP s.
	var press := func() -> void:
		car.set("nitro_hold", false)
		car.call("_nitro_tick", 0.0)
		car.set("nitro_hold", true)
	press.call()
	car.call("_nitro_tick", 0.1)
	_expect("nitro without owning", bool(car.get("nitro_on")), false)
	g.choose_item("nitro")
	_expect("car owns the nitro", bool(car.get("nitro_owned")), true)
	_expect("the kit holds two bottles", int(car.get("nitro_bottles")), 2)
	var lit := [0]
	car.connect("nitro_started", func() -> void: lit[0] += 1)
	car.set("nitro_charge", 1.0)
	press.call()
	car.call("_nitro_tick", 0.1)
	_expect("nitro on after a tap", bool(car.get("nitro_on")), true)
	car.call("_nitro_tick", 0.1)
	_expect("nitro_started fires once per burn (G13b)", lit[0], 1)
	if absf(float(car.call("top_speed")) - float(car.get("max_speed")) * Car.NITRO_TOP) > 0.01:
		problems.append("car: top speed %.1f with the nitro on" % float(car.call("top_speed")))
	var t := 0.2
	while bool(car.get("nitro_on")) and t < 10.0:
		car.call("_nitro_tick", 0.05)  # the button stays held: it adds nothing
		t += 0.05
	if absf(t - Car.NITRO_BURN) > 0.15:
		problems.append("car: a bottle burned %.2f s, button held (want %.1f)" % [t, Car.NITRO_BURN])
	_expect("one bottle left after a burn", int(car.call("nitro_ready")), 1)
	press.call()
	car.call("_nitro_tick", 0.05)
	_expect("the second tap fires the second bottle", bool(car.get("nitro_on")), true)
	for i in int(Car.NITRO_BURN / 0.05) + 4:
		car.call("_nitro_tick", 0.05)
	_expect("both bottles burned", int(car.call("nitro_ready")), 0)
	press.call()
	car.call("_nitro_tick", 0.05)
	_expect("an empty kit stays off", bool(car.get("nitro_on")), false)
	car.set("nitro_hold", false)
	for i in int(Car.NITRO_REFILL / 0.05) + 4:
		car.call("_nitro_tick", 0.05)
	_expect("a bottle refills in NITRO_REFILL s", int(car.call("nitro_ready")), 1)
	for i in int(Car.NITRO_REFILL / 0.05) + 4:
		car.call("_nitro_tick", 0.05)
	if float(car.get("nitro_charge")) < 0.999:
		problems.append("car: the kit is at %.2f after %.0f s" % [float(car.get("nitro_charge")), 2.0 * Car.NITRO_REFILL])
	_expect("lit once a bottle", lit[0], 2)
	# BRAKE ends the burn; what is left of the bottle stays.
	press.call()
	car.call("_nitro_tick", 0.5)
	car.set("braking", true)
	car.call("_nitro_tick", 0.05)
	car.set("braking", false)
	_expect("BRAKE ends the burn", bool(car.get("nitro_on")), false)
	var left := float(car.get("nitro_charge"))
	if left < 0.75:
		problems.append("car: a burn braked after 0.5 s left the kit at %.2f (want the rest kept)" % left)
	car.set("nitro_charge", 1.0)
	# The drag's line: a tap waits for the green, however long, then fires.
	car.set("nitro_wait", true)
	press.call()
	for i in 100:
		car.call("_nitro_tick", 0.05)
	_expect("a tap on the line waits", bool(car.get("nitro_on")), false)
	car.set("nitro_wait", false)
	car.call("_nitro_tick", 0.05)
	_expect("the kept tap fires with the green", bool(car.get("nitro_on")), true)
	for i in int(Car.NITRO_BURN / 0.05) + 4:
		car.call("_nitro_tick", 0.05)
	car.set("nitro_charge", 1.0)
	# Parked: a tap is kept only NITRO_KEEP s.
	car.set("parked", true)
	press.call()
	for i in int(Car.NITRO_KEEP / 0.05) + 6:
		car.call("_nitro_tick", 0.05)
	car.set("parked", false)
	car.call("_nitro_tick", 0.05)
	_expect("an old tap from a stop does not fire later", bool(car.get("nitro_on")), false)
	car.set("nitro_hold", false)
	car.call("_nitro_tick", 0.0)
	# A run on the gas, 12 s: the TT is quicker than the hatch, the nitro quicker still. Since the 6 s
	# speed curve (pull_curve.gd, 2026-12-13) a car is not at its top in 12 s and the bottle's head
	# start fades into the curve, so the nitro is measured by the road it gains (ahead of the same
	# car without it by NITRO_AHEAD m at the end) instead of a higher top.
	var tops := {}
	var ways := {}
	for run in [["hatch", false], ["tt", false], ["hatch", true], ["tt", true]]:
		g.choose_item(str(run[0]))
		car.global_position = Vector3.ZERO
		car.rotation = Vector3.ZERO
		car.vel = Vector3.ZERO
		car.set("nitro_charge", 1.0)
		car.set("throttle", 1.0)
		car.set("target_dir", Vector3.ZERO)
		car.set("nitro_hold", bool(run[1]))
		var peak := 0.0
		var way := 0.0
		for i in 720:
			car.call("_nitro_tick", 0.0)
			car.call("_step", 1.0 / 60.0)
			peak = maxf(peak, car.vel.length())
			way += car.vel.length() / 60.0
			if bool(run[1]) and i == 120:
				car.set("nitro_hold", false)
		tops["%s%s" % [run[0], "+nitro" if run[1] else ""]] = peak
		ways["%s%s" % [run[0], "+nitro" if run[1] else ""]] = way
	if not (tops["tt"] > tops["hatch"] + 1.0 and ways["hatch+nitro"] > ways["hatch"] + NITRO_AHEAD and ways["tt+nitro"] > ways["tt"] + NITRO_AHEAD):
		problems.append("car: top speeds %s, metres in 12 s %s (want TT > hatch, nitro %.0f m ahead)" % [tops, ways, NITRO_AHEAD])
	g.free()
	w.free()
	car.free()


## F 2026-11-24 (upgrades.gd LOOKS): the GT wing and the underglow are bought once, kept, change
## no numbers, show on the car (the wing in the body's mesh, the underglow a pad), and MOJE AUTO
## lists them once owned.
func _check_looks() -> void:
	var st := {"car": "hatch", "cars": {}, "nitro": false, "tune": {}}
	_expect("rule wing 250", Upgrades.rule("wing", 250, st), "buy")
	_expect("rule neon 299", Upgrades.rule("neon", 299, st), "short")
	_expect("look kind", Upgrades.kind("neon"), "look")
	_expect("mine: a look owned", GarageCard.mine_shows("look", "owned"), true)
	_expect("mine: a look not bought", GarageCard.mine_shows("look", "buy"), false)
	var car: CharacterBody3D = Car.new()
	root.add_child(car)
	await process_frame
	var mesh_before: Mesh = (car.get("_body_mesh") as MeshInstance3D).mesh
	var w := _wallet(600)
	var g := _garage(w)
	g.car = car
	var stats_before := Upgrades.stats("hatch", w.tune, false)
	_expect("buy the wing", g.choose_item("wing"), "buy")
	_expect("the wing again", g.choose_item("wing"), "owned")
	_expect("buy the underglow", g.choose_item("neon"), "buy")
	_expect("zł after the looks", int(w.zl), 600 - 250 - 300)
	_expect("looks change no numbers", Upgrades.stats("hatch", w.tune, false), stats_before)
	_expect("car wing", bool(car.get("wing")), true)
	if (car.get("_body_mesh") as MeshInstance3D).mesh == mesh_before:
		problems.append("looks: the wing left the plain body on")
	var pad := car.find_child("Underglow", true, false) as MeshInstance3D
	if pad == null or not pad.visible:
		problems.append("looks: no underglow under the car after buying it")
	# Distinct paint and stripe glow values identify the two HERO finishes after a repaint.
	var tier := Tiers.level
	Tiers.level = Tiers.HIGH
	Models.rich_road = Tiers.level >= Tiers.HIGH
	for id: String in RICH_LENGTHS:
		car.set_model(id)
		car.set_paint(Color.BLUE, Color.YELLOW, 0.75, 0.25)
		var body := (car.get("_body_mesh") as MeshInstance3D).mesh
		_check_finishes(id, body.surface_get_arrays(0))
		_expect(id + " underglow", pad != null and pad.visible, true)
		if id == "mruczelago":
			var factory := Garage.find(Garage.DEFAULT)
			car.set_paint(factory.paint, factory.stripe, factory.glow, factory.stripe_glow)
			body = (car.get("_body_mesh") as MeshInstance3D).mesh
			var surface := body.surface_get_arrays(0)
			var uv: PackedVector2Array = surface[Mesh.ARRAY_TEX_UV]
			var colours: PackedColorArray = surface[Mesh.ARRAY_COLOR]
			var hero := uv.find(Vector2(Models.HERO, factory.glow))
			# The rich body keeps the garage paint, so a quality swap never recolours the car.
			_expect("Mruczelago keeps the factory paint", hero >= 0 and colours[hero].is_equal_approx(factory.paint), true)
	Tiers.level = tier
	Models.rich_road = Tiers.level >= Tiers.HIGH
	# The filming body (--film-car, F 22 Dec 2026: videos only) never reaches a player: off, no car
	# makes it; on, only the Bolonez wears it, over the game's own body, and gives it back.
	_expect("no filming body without --film-car", Models.film_body, false)
	car.set_model("bolonez")
	_expect("the player's Bolonez has no filming body", car.get("_film") == null, true)
	Models.film_body = true
	car.set_model("bolonez")
	_expect("--film-car: the filming body on", car.get("_film") != null and not (car.get("_body_mesh") as Node3D).visible, true)
	car.set_model("hatch")
	_expect("--film-car: only on the Bolonez", car.get("_film") == null and (car.get("_body_mesh") as Node3D).visible, true)
	Models.film_body = false
	# The show cars (show_cars.gd, data/show_cars): every file builds a car that stands on the road and stays
	# light enough for a street.
	var show_cars: GDScript = load("res://scripts/show_cars.gd")
	var shown_ids: PackedStringArray = show_cars.call("ids")
	_expect("the show cars' files are found", shown_ids.is_empty(), false)
	for id: String in shown_ids:
		var shown: ArrayMesh = show_cars.call("mesh", id)
		var triangles := Models.arrays_triangles(shown.surface_get_arrays(0)) if shown != null and shown.get_surface_count() == 1 else 0
		# A car marked "reel" is filmed close up, a few at a time, so it may be finer.
		var most := 5000 if bool((JSON.parse_string(FileAccess.get_file_as_string("res://data/show_cars/%s.json" % id)) as Dictionary).get("reel", false)) else 1000
		_expect("show car %s: one surface, 200 to %d triangles (%d)" % [id, most, triangles], triangles >= 200 and triangles <= most, true)
		_expect("show car %s stands on the road" % id, shown != null and absf(shown.get_aabb().position.y) < 0.02, true)
	car.set_model("tt")
	_expect("the wing kept on the TT", bool(car.get("wing")), true)
	car.set_model("bike")
	if pad != null and pad.visible:
		problems.append("looks: the underglow stays on under the ROWERILO bike")
	car.set_model("hatch")
	if pad != null and not pad.visible:
		problems.append("looks: the underglow did not come back off the bike")
	# Audit 18 Dec (PR #1687): a quality change that crosses High swaps the body only when the car
	# stands still, never mid-drive.
	Tiers.level = Tiers.MEDIUM
	Models.rich_road = Tiers.level >= Tiers.HIGH
	car.set_model("hatch")
	var plain: Mesh = (car.get("_body_mesh") as MeshInstance3D).mesh
	Tiers.level = Tiers.HIGH
	Models.rich_road = Tiers.level >= Tiers.HIGH
	car.set("detail_pending", true)
	car.set("forward_speed", 12.0)
	car.call("_process", 0.016)
	_expect("detail swap waits while driving", (car.get("_body_mesh") as MeshInstance3D).mesh == plain and bool(car.get("detail_pending")), true)
	car.set("forward_speed", 0.0)
	car.call("_process", 0.016)
	_expect("detail swap when stopped", (car.get("_body_mesh") as MeshInstance3D).mesh != plain and not bool(car.get("detail_pending")), true)
	Tiers.level = tier
	Models.rich_road = Tiers.level >= Tiers.HIGH
	g.free()
	w.free()
	car.queue_free()
	await process_frame


## Mirek's shop part 1 step 4 (upgrades.gd ROOFS): a load is bought once and worn at once, one at a time, put
## on, swapped and taken off for free, and none of it ever touches the car on the road or its numbers.
func _check_roof_loads() -> void:
	var car: CharacterBody3D = Car.new()
	root.add_child(car)
	await process_frame
	var w := _wallet(300)
	w.cars["mjata"] = 20261223
	var g := _garage(w)
	g.car = car
	g.dialogue = Dialogue.new()
	root.add_child(g.dialogue)
	g.choose_item("mjata")
	var bare: Mesh = (car.get("_body_mesh") as MeshInstance3D).mesh
	var nodes := car.find_children("*", "", true, false).size()
	var numbers := Upgrades.stats("mjata", w.tune, false)
	_expect("roof: a load not owned", g.item_rule_now("roof_sofa"), "buy")
	_expect("roof: taking off what is not owned", str(g.shop_state()["roof"]), "")
	_expect("roof: buy the sofa", g.choose_item("roof_sofa"), "buy")
	_expect("roof: zł after the sofa", int(w.zl), 150)
	_expect("roof: worn from the buy", str(car.get("roof")), "roof_sofa")
	_expect("roof: the sofa is on the body", (car.get("_body_mesh") as MeshInstance3D).mesh != bare, true)
	_expect("roof: no node of its own", car.find_children("*", "", true, false).size(), nodes)
	_expect("roof: buy the sign", g.choose_item("roof_taxi"), "buy")
	_expect("roof: one at a time", [str(car.get("roof")), g.item_rule_now("roof_taxi"), g.item_rule_now("roof_sofa")], ["roof_taxi", "worn", "switch"])
	_expect("roof: back to the sofa", g.choose_item("roof_sofa"), "switch")
	_expect("roof: the sofa worn", str(car.get("roof")), "roof_sofa")
	_expect("roof: the car is still the Mjata", [str(w.car), str(car.get("model"))], ["mjata", "mjata"])
	_expect("roof: swapping is free", int(w.zl), 110)
	_expect("roof: no numbers changed", Upgrades.stats("mjata", w.tune, false), numbers)
	# Another paint and another car keep it.
	g.choose("cream")
	g.choose_item("hatch")
	_expect("roof: kept on another car", str(car.get("roof")), "roof_sofa")
	var worn := (car.get("_body_mesh") as MeshInstance3D).mesh.get_aabb().end.y
	_expect("roof: the hatch carries it", worn > 1.9, true)
	car.set_model("bike")
	car.set_model("hatch")
	_expect("roof: back after the ROWERILO bike", is_equal_approx((car.get("_body_mesh") as MeshInstance3D).mesh.get_aabb().end.y, worn), true)
	# The save keeps what is owned and what is worn.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
	w.persistent = true
	w.path = SCRATCH
	w.save()
	var again: Node = Wallet.new()
	again.path = SCRATCH
	root.add_child(again)
	again.load_save()
	_expect("roof: the save keeps it", Upgrades.roof_worn(again.keep, again.tune), "roof_sofa")
	again.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
	w.persistent = false
	_expect("roof: take it off", g.choose_item("roof_sofa"), "worn")
	_expect("roof: bare", [str(car.get("roof")), g.item_rule_now("roof_sofa"), w.keep.has(Upgrades.ROOF_ON)], ["", "switch", false])
	_expect("roof: the bare body back", (car.get("_body_mesh") as MeshInstance3D).mesh.get_aabb().end.y < 1.5, true)
	# A save naming a load this build doesn't have, or one not owned, is a bare roof.
	for bad: String in ["roof_piano", "roof_kebab", "hatch"]:
		w.keep[Upgrades.ROOF_ON] = bad
		_expect("roof: %s in the save" % bad, str(g.shop_state()["roof"]), "")
	w.keep.erase(Upgrades.ROOF_ON)
	_expect("roof: MOJE AUTO shows what is owned", [GarageCard.mine_shows("roof", "worn"), GarageCard.mine_shows("roof", "switch"), GarageCard.mine_shows("roof", "buy")], [true, true, false])
	# The screen: a load picked is tried on, its button puts it on and takes it off, and then the car is bare.
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	await process_frame
	g.hud = hud
	w.zl = 100
	g.open_card("style")
	var action: Button = g.card._action
	g.card.pick_item("roof_kebab")
	_expect("roof screen: tried on before buying", g.card.stage.roof_load(), "roof_kebab")
	action.pressed.emit()
	_expect("roof screen: too dear, saved for", g.goal(), "roof_kebab")
	w.zl = 130
	g.card.pick_item("roof_kebab")
	action.pressed.emit()
	_expect("roof screen: bought and worn", [str(car.get("roof")), g.goal(), int(w.zl)], ["roof_kebab", "", 10])
	g.card.pick_item("wing")
	_expect("roof screen: the load stays on under the wing", g.card.stage.roof_load(), "roof_kebab")
	g.card.pick_item("roof_kebab")
	_expect("roof screen: it can be taken off", action.disabled, false)
	action.pressed.emit()
	_expect("roof screen: off, and the car shown bare", [str(car.get("roof")), g.card.stage.roof_load()], ["", ""])
	action.pressed.emit()
	_expect("roof screen: on again", [str(car.get("roof")), g.card.stage.roof_load()], ["roof_kebab", "roof_kebab"])
	g.close_card()
	g.dialogue.free()
	g.free()
	w.free()
	hud.free()
	car.queue_free()
	await process_frame


## Every load on every car, simple and detailed, with and without the GT wing: one surface, inside the
## width, few triangles, its feet in the body and its bars not sunk into it, and nothing through the wing.
func _check_roof_fit() -> void:
	_expect("roof: the shader parts", [RoofLoads.FIXED, RoofLoads.LIT_SIGN, RoofLoads.HERO], [Models.FIXED, Models.LIT_SIGN, Models.HERO])
	var paint := Models.fin(Color.RED, Models.HERO, 1.0)
	var stripe := Models.fin(Color.WHITE, Models.HERO, 0.3)
	var elevation := deg_to_rad(30.0)
	var camera := Vector3(0.0, sin(elevation), cos(elevation))
	var readable: Dictionary[String, Array] = {"roof_kebab": RoofLoads.KEBAB_FILL, "roof_sofa": RoofLoads.SOFA_CUSHIONS}
	for item: Dictionary in Upgrades.CARS:
		var kind := str(Models.PLAYER_BODIES[str(item["id"])])
		if not RoofLoads.fits(kind):
			problems.append("roof: %s has no place for a load (roof_loads.gd AT)" % kind)
			continue
		for rich: bool in [false, true]:
			var plain := Models.player_meshes(paint, stripe, kind, false, rich)[0]
			var known := {}
			for p: Vector3 in plain.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				known[p] = true
			for wing: bool in [false, true]:
				var where := "roof: %s%s%s" % [item["id"], " detailed" if rich else "", " with the wing" if wing else ""]
				var body := Models.player_meshes(paint, stripe, kind, wing, rich)[0]
				var body_vertices := body.surface_get_array_len(0)
				var body_indices := body.surface_get_array_index_len(0)
				var faces := body.get_faces()
				var at: Dictionary = RoofLoads.AT[kind]
				var foot := RoofLoads.FOOT
				if wing and at.has("wing"):
					at = at["wing"]
					foot = float(at["foot"])
				for x: float in [-RoofLoads.FOOT_X, RoofLoads.FOOT_X]:
					for z: float in [-RoofLoads.BAR_Z, RoofLoads.BAR_Z]:
						var top := _top_at(faces, x, float(at["rack"]) + z)
						if top < float(at["y"]) - foot or top > float(at["y"]) + 0.04:
							problems.append("%s: a rack foot at %.2f, %.2f misses the body (%.2f, the rack %.2f)" % [where, x, float(at["rack"]) + z, top, float(at["y"])])
				var spoiler := AABB()
				for p: Vector3 in body.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					if not known.has(p):
						spoiler = AABB(p, Vector3.ZERO) if spoiler == AABB() else spoiler.expand(p)
				for load_row: Dictionary in Upgrades.ROOFS:
					var id := str(load_row["id"])
					var meshes := Models.player_meshes(paint, stripe, kind, wing, rich, id)
					var added := _triangles("%s %s" % [where, id], meshes) - _triangles(where, Models.player_meshes(paint, stripe, kind, wing, rich))
					if added <= 0 or added > RoofLoads.MAX_TRIANGLES:
						problems.append("%s: %s adds %d triangles (1 to %d)" % [where, id, added, RoofLoads.MAX_TRIANGLES])
					var surface := meshes[0].surface_get_arrays(0)
					var pos: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
					var box := AABB(pos[pos.size() - 1], Vector3.ZERO)
					for i in range(body_vertices, pos.size()):
						box = box.expand(pos[i])
					if box.position.x < -RoofLoads.LOAD_HALF_WIDTH or box.end.x > RoofLoads.LOAD_HALF_WIDTH:
						problems.append("%s: %s is %.2f to %.2f m wide" % [where, id, box.position.x, box.end.x])
					if box.end.y > float(at["y"]) + 1.0:
						problems.append("%s: %s stands %.2f m over the roof" % [where, id, box.end.y - float(at["y"])])
					if spoiler != AABB() and not at.has("foot") and box.end.z > spoiler.position.z:
						problems.append("%s: %s reaches %.2f, into the wing at %.2f" % [where, id, box.end.z, spoiler.position.z])
					if not readable.has(id):
						continue
					# HERO excludes the rack. Godot's clockwise front faces give c × b for outward area.
					var indices: PackedInt32Array = surface[Mesh.ARRAY_INDEX]
					var colours: PackedColorArray = surface[Mesh.ARRAY_COLOR]
					var parts: PackedVector2Array = surface[Mesh.ARRAY_TEX_UV]
					var by_colour: Dictionary[int, float] = {}
					var total := 0.0
					for i in range(body_indices, indices.size(), 3):
						var a := indices[i]
						if parts[a].x != RoofLoads.HERO:
							continue
						var b := pos[indices[i + 1]] - pos[a]
						var c := pos[indices[i + 2]] - pos[a]
						var area := c.cross(b).dot(camera) * 0.5
						if area <= 0.0:
							continue
						var colour := colours[a].to_rgba32()
						by_colour[colour] = by_colour.get(colour, 0.0) + area
						total += area
					var featured := 0.0
					for hex: String in readable[id]:
						featured += by_colour.get(Color(hex).to_rgba32(), 0.0)
					var share := featured / total if total > 0.0 else 0.0
					if share < 0.25:
						problems.append("%s: %s shows %.1f%% filling or upholstery (need 25%%)" % [where, id, share * 100.0])


## A car for the roof tricks: its load, and what keeps a trick away.
class TrickCar extends CharacterBody3D:
	var roof := ""
	var parked := false
	var in_water := false
	var lent := false

	func borrowed() -> bool:
		return lent


## The HUD's context can be set (0 free roam, 1 a quest, 2 a race or a chase).
class TrickHud extends Fakes.Hud:
	var context := 0
	var ringing := false

	func context_now() -> int:
		return context

	func call_showing() -> bool:
		return ringing


## The loads' tricks (roof_tricks.gd): each once per cause, GAP s apart, none where it does not belong; a bus
## stop's own line is not used up by one; and the kebab's pigeons queue, order once, and still fly off.
func _check_roof_tricks() -> void:
	var words := Dialogue.new()
	root.add_child(words)
	for row: Dictionary in Upgrades.ROOFS:
		var id := str(row["id"])
		_expect("roof trick: a first line for " + id, words.line("roof_tricks", "first_" + id, true).size() >= 2, true)
		_expect("roof trick: lines for " + id, words.line("roof_tricks", id, true).size() >= 2, true)
		_expect("roof trick: how to for " + id, words.line("garage", "trick_" + id, true).size() >= 2, true)
	# The tree speaks to a moving car: messages.gd drops a longer caption there without a word.
	for l: Array in words.lines["roof_tricks"]:
		if "roof_tree" in (l[2] as Dictionary)["only"]:
			_expect("roof trick: short enough to read in reverse: " + str(l[1]), maxi(Messages.word_count(l[0]), Messages.word_count(l[1])) <= int(Messages.BURST), true)
	words.free()
	var car := TrickCar.new()
	var hud := TrickHud.new()
	var said := Fakes.Dialogue.new()
	said.say_words = ["…", "…"]
	var w := _wallet()
	var now := [Vector3.ZERO, 0.0, false, 0.0]
	var t: Node = RoofTricks.new()
	t.car = car
	t.hud = hud
	t.dialogue = said
	t.wallet = w
	t.vehicle = func() -> Array: return now
	t.set_process(false)
	for n: Node in [car, hud, said, t]:
		root.add_child(n)
	var tricks: Array[String] = []
	t.tricked.connect(func(id: String) -> void: tricks.append(id))
	var run := func(kmh: float, ahead: float, seconds: float) -> void:
		now[1] = kmh
		now[3] = ahead
		for i in roundi(seconds / 0.1):
			t._process(0.1)
	# The tree: once per reversing, GAP apart, the clinks all played out.
	car.roof = "roof_tree"
	run.call(10.0, -3.0, 2.0)
	_expect("tree: not before the car has driven", tricks, [] as Array[String])
	run.call(20.0, 5.0, 1.0)
	run.call(10.0, -3.0, 60.0)
	_expect("tree: once while it reverses", [tricks, said.said], [["roof_tree"] as Array[String], ["roof_tricks:first_roof_tree"] as Array[String]])
	_expect("tree: the rattle ends", t._rattle.size(), 0)
	run.call(20.0, 5.0, 1.0)
	run.call(10.0, -3.0, 1.0)
	_expect("tree: again after GAP, its other lines", said.said[-1], "roof_tricks:roof_tree")
	run.call(20.0, 5.0, 1.0)
	run.call(10.0, -3.0, 1.0)
	_expect("tree: not within GAP", tricks.size(), 2)
	_expect("tree: kept as seen", w.keep.get(RoofTricks.SEEN, []), ["roof_tree"])
	var budget: RefCounted = Chatter.new()
	budget.sense(false, 25.0, false)
	_expect("tree: the chatter budget lets it speak at a car's reversing speed", budget.allows(Chatter.REACTION, 0, RoofTricks.KEY), true)
	# Where none belongs: then the same reversing works.
	run.call(20.0, 5.0, 45.0)
	var gates := {"a race": func(on: bool) -> void: hud.context = 2 if on else 0, "a card": func(on: bool) -> void: hud.card = "X" if on else "",
			"a call": func(on: bool) -> void: hud.ringing = on, "a lent car": func(on: bool) -> void: car.lent = on,
			"a held car": func(on: bool) -> void: car.parked = on, "the air": func(on: bool) -> void: now[2] = on,
			"a bare roof": func(on: bool) -> void: car.roof = "" if on else "roof_tree"}
	for what: String in gates:
		gates[what].call(true)
		run.call(10.0, -3.0, 2.0)
		_expect("tree: none in or with " + what, tricks.size(), 2)
		gates[what].call(false)
		run.call(0.0, 0.0, 0.1)
	said.say_words = []
	run.call(10.0, -3.0, 2.0)
	_expect("tree: a line the budget refused is no trick", tricks.size(), 2)
	said.say_words = ["…", "…"]
	run.call(10.0, -3.0, 2.0)
	_expect("tree: tried again while it reverses", tricks.size(), 3)
	# The bus stop: the taxi sign gets the word, once; the stop's own line stays for the next.
	tricks.clear()
	said.forget()
	var b: Buses = Buses.new()
	b.dialogue = said
	b.first_word = t.at_stop
	var key := 0
	while Buses.stop_people(key, 12.0) == 0:
		key += 1
	b.stops.append({"at": Vector2(5.0, 0.0), "key": key, "side": Vector2.UP, "e": 0, "s": 0.0})
	b._near = [0]
	car.roof = "roof_taxi"
	run.call(30.0, 8.0, 45.0)
	now[1] = 0.0  # the stop asks in the first frame the car stands, before roof_tricks has seen it stand
	b._now = 100.0
	b._stop_bubble(Vector2.ZERO, 0.0, false, 12.0)
	_expect("taxi: a fare at the stop", [tricks, said.said], [["roof_taxi"] as Array[String], ["roof_tricks:first_roof_taxi"] as Array[String]])
	_expect("taxi: the stop's own line is kept", b._bubbled.is_empty(), true)
	b._now = 200.0
	run.call(0.0, 0.0, 60.0)
	b._stop_bubble(Vector2.ZERO, 0.0, false, 12.0)
	_expect("taxi: once per stop, then the stop's own line", [tricks.size(), said.said[-1].get_slice(":", 0)], [1, "bus_stop"])
	b.free()
	# The sofa: a standing person near, not a sitting one or one up on a roof.
	tricks.clear()
	said.forget()
	var c: Crowds = Crowds.new()
	t.crowds = c
	car.roof = "roof_sofa"
	for bad: Array in [[Vector3(4, 0, 0), 0.0, 1], [Vector3(4, 40, 0), 0.0, 0], [Vector3(30, 0, 0), 0.0, 0]]:
		c.sites = [{"inst": [bad]}] as Array[Dictionary]
		run.call(30.0, 8.0, 45.0)
		run.call(0.0, 0.0, 2.0)
		_expect("sofa: nobody at %s, pose %d" % [bad[0], bad[2]], tricks.size(), 0)
	c.sites = [{"inst": [[Vector3(4, 0, 0), 0.0, 0]]}] as Array[Dictionary]
	run.call(0.0, 0.0, 60.0)
	_expect("sofa: a buyer, once while the car stands", tricks, ["roof_sofa"] as Array[String])
	c.free()
	# The kebab: the real flock on a flat square.
	tricks.clear()
	said.forget()
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var e: Eggs = Eggs.new()
	e.map = map
	e.wallet = w
	e.hud = hud
	root.add_child(e)
	e.set_process(false)
	for i in Eggs.PIGEONS:
		var at := Vector3(cos(i * 1.7), 0.0, sin(i * 1.7)) * (1.0 + i * 0.17)
		e._home.append(at)
		e._pos.append(at)
		e._vel.append(Vector3.ZERO)
		e._yaw.append(0.0)
		e._phase.append(float(i))
	e._ground_mm = e._pigeon_mm(Props.pigeon(false))
	e._air_mm = e._pigeon_mm(Props.pigeon(true))
	t.eggs = e
	car.roof = "roof_kebab"
	car.position = Vector3(0, 0, 20)
	await physics_frame
	now[0] = car.position
	var both := func(speed: float, seconds: float) -> void:
		e.player = car.position
		e.player_vel = Vector3(0, 0, speed)
		now[1] = absf(speed) * 3.6
		now[3] = -speed
		for i in roundi(seconds / 0.05):
			e._t += 0.05
			e._pigeons(0.05)
			t._process(0.05)
	both.call(-8.0, 45.0)
	both.call(0.0, 12.0)
	_expect("kebab: they queue and one orders, once", [tricks, said.said], [["roof_kebab"] as Array[String], ["roof_tricks:first_roof_kebab"] as Array[String]])
	_expect("kebab: the flock's state", e._flock, Eggs.Flock.QUEUE)
	var out_of_line := 0
	for i in Eggs.PIGEONS:
		if e._pos[i].distance_to(e._line[e._place[i]]) > 0.2 or e._pos[i].z < car.position.z + 2.0:
			out_of_line += 1
	_expect("kebab: birds not in their place behind the car", out_of_line, 0)
	both.call(0.0, 60.0)
	_expect("kebab: one order while it stands", tricks.size(), 1)
	both.call(-6.0, 0.2)
	_expect("kebab: driving off flushes them", e._flock, Eggs.Flock.AIR)
	both.call(0.0, 1.0)
	_expect("kebab: not back at once", e._flock, Eggs.Flock.AIR)
	# Taken off the roof in the middle of a queue: they go home and settle.
	both.call(-8.0, 45.0)
	both.call(0.0, 12.0)
	_expect("kebab: a second queue", [tricks.size(), e._flock], [2, Eggs.Flock.QUEUE])
	car.roof = ""
	both.call(0.0, 30.0)
	_expect("kebab: home when it is off the roof", e._flock, Eggs.Flock.GROUND)
	# Too fast past them with the kebab on: they fly, as ever.
	car.roof = "roof_kebab"
	car.position = Vector3(0, 0, 8)
	both.call(-10.0, 0.2)
	_expect("kebab: a fast car still scares them", e._flock, Eggs.Flock.AIR)
	# Backing up at the queue, too slowly to scare them by speed: they are up before the bumper is there.
	car.position = Vector3(0, 0, 20)
	both.call(-8.0, 45.0)
	both.call(0.0, 12.0)
	_expect("kebab: a third queue", e._flock, Eggs.Flock.QUEUE)
	car.position.z += 0.2
	both.call(0.5, 0.1)
	_expect("kebab: a small roll back leaves them", e._flock, Eggs.Flock.QUEUE)
	car.position.z += 0.4
	both.call(0.5, 0.1)
	_expect("kebab: slowly backing at them flushes them", e._flock, Eggs.Flock.AIR)
	for n: Node in [e, map, t, said, hud, car, w]:
		n.queue_free()
	await process_frame


## The highest point of `faces` over (x, z), -1 for none.
func _top_at(faces: PackedVector3Array, x: float, z: float) -> float:
	var top := -1.0
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(Vector3(x, 5.0, z), Vector3.DOWN, faces[i], faces[i + 1], faces[i + 2])
		if hit != null:
			top = maxf(top, (hit as Vector3).y)
	return top


## The bought wings take the secondary finish. The race coupe and V12 keep
## their own wings. Check the special paint rules on the actual road meshes.
func _check_finishes(id: String, surface: Array) -> void:
	var colours: PackedColorArray = surface[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = surface[Mesh.ARRAY_TEX_UV]
	var positions: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
	var paint := uv.find(Vector2(Models.HERO, 0.75))
	if id == "bawarka":
		for pair: Array in [[1.1, "#a3abb6"], [0.4, "#1d3f8f"], [0.6, "#5aa8e6"]]:
			var index := uv.find(Vector2(Models.HERO, pair[0]))
			_expect(id + " livery " + str(pair[1]), index >= 0 and colours[index].is_equal_approx(Color(pair[1])), true)
		_expect(id + " keeps own paint", paint, -1)
	else:
		_expect(id + " body colour and glow", paint >= 0 and colours[paint] == Color.BLUE, true)
	if id == "kadilak":
		var vinyl := uv.find(Vector2(Models.HERO, 1.0))
		_expect("vinyl roof", vinyl >= 0 and colours[vinyl].is_equal_approx(Color("#4a5160")), true)
	var wing := false
	var striped := {}
	for i in positions.size():
		if uv[i] != Vector2(Models.HERO, 0.25) or colours[i] != Color.YELLOW:
			continue
		var p := positions[i]
		var side := "left" if p.x < 0 else "right"
		if id != "hatch" or p.y > 1.55:
			wing = true
		elif p.y > 1.35:
			striped[side + " roof"] = true
		elif p.z < -1.8 and p.y < 0.75:
			striped[side + " nose"] = true
		elif p.z < -0.7 and p.y > 0.8:
			striped[side + " bonnet"] = true
		elif p.z > 1.8 and p.y > 0.75:
			striped[side + " tailgate"] = true
	_expect(id + " GT wing colour and glow", wing, id not in ["bawarka", "mruczelago"])
	if id == "hatch":
		_expect("twin stripes across four panels", striped.size(), 8)


## The card is kept between visits, including when the language changes between them.
func _check_card_language() -> void:
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	root.add_child(hud)
	var garage := Garage.new()
	garage.hud = hud
	garage.wallet = _wallet(119)
	var lang: GDScript = load("res://scripts/lang.gd")
	var before: String = lang.code
	lang.set_code("pl")
	garage.open_card()
	_expect("A24 the Polish garage opens with Polish tabs", UiKit.pill_text(garage.card._tab_buttons["paint"]), "LAKIER")
	garage.close_card()
	lang.set_code("en")
	garage.open_card()
	var paint: Button = garage.card._swatches["red"]
	var paint_name: Label = paint.find_child("name", true, false)
	_expect("A24 reopened garage tab after switching to English", UiKit.pill_text(garage.card._tab_buttons["paint"]), "PAINT")
	_expect("A24 reopened garage paint after switching to English", paint_name.text, str(Garage.PAINTS[0]["name"][1]).get_slice(" ", 0))  # screens v3: the tile shows the first word
	garage.close_card()
	lang.set_code(before)
	garage.wallet.free()
	garage.free()
	hud.free()


## Count indexed triangles, not unique vertices. Three single-surface meshes keep
## the body, headlamps and brake lights on their existing three draws.
func _triangles(label: String, meshes: Array[ArrayMesh]) -> int:
	_expect(label + " meshes", meshes.size(), 3)
	var total := 0
	for m in meshes:
		if m == null or m.get_surface_count() != 1:
			problems.append(label + ": expected one surface per mesh")
			continue
		_expect(label + " primitive", m.surface_get_primitive_type(0), Mesh.PRIMITIVE_TRIANGLES)
		var count := m.surface_get_array_index_len(0)
		if count == 0:
			count = m.surface_get_array_len(0)
		_expect(label + " complete triangles", count > 0 and count % 3 == 0, true)
		total += count / 3
	return total


## Registered shop ids and original nominal lengths in metres.
const RICH_LENGTHS := {"hatch": 4.0, "bolonez": 4.34, "paszat": 4.67, "mjata": 3.97,
		"kadilak": 5.6, "bawarka": 4.5, "mruczelago": 4.58}


## Exercise the road default on either side of the quality cut and the car sheet
## override while on Medium. Include the bought wing in the budget.
func _check_meshes() -> void:
	var before := Tiers.level
	var paint := Models.fin(Color.RED, Models.HERO, 1.0)
	var stripe := Models.fin(Color.WHITE, Models.HERO, 0.3)
	for item: Dictionary in Upgrades.CARS:
		var id := str(item["id"])
		var kind := str(Models.PLAYER_BODIES.get(id, ""))
		var own_wing: Array = []
		for wing: bool in [false, true]:
			var label := id + (" with wing" if wing else "")
			Tiers.level = Tiers.MEDIUM
			Models.rich_road = Tiers.level >= Tiers.HIGH
			var low := Models.player_meshes(paint, stripe, kind, wing)
			var stock := _triangles(label + " Medium", low)
			if not wing:
				_expect(label + " stock triangles", stock, STOCK_TRIANGLES.get(id, -1))
			var sheet := Models.player_meshes(paint, stripe, kind, wing, true)
			var preview := _triangles(label + " car sheet", sheet)
			Tiers.level = Tiers.HIGH
			Models.rich_road = Tiers.level >= Tiers.HIGH
			var high := Models.player_meshes(paint, stripe, kind, wing)
			var rich := _triangles(label + " High", high)
			_expect(label + " car sheet detail", preview, rich)
			if Models.has_rich_body(kind):
				_expect(label + " rich body built once", Models.player_meshes(paint, stripe, kind, wing)[0] == high[0], true)
			if rich > 10000:
				problems.append("%s: %d triangles at High (budget 10000)" % [label, rich])
			var detailed := RICH_LENGTHS.has(id)
			_expect(label + " detailed body registered", Models.has_rich_body(kind), detailed)
			if detailed:
				_expect(label + " has a detailed body", rich > stock, true)
				if not high.is_empty() and high[0] != null:
					var bounds := high[0].get_aabb()
					for m in high:
						if m != null:
							bounds = bounds.merge(m.get_aabb())
					_expect(label + " bumper length", is_equal_approx(bounds.size.z, float(RICH_LENGTHS[id])), true)
					_expect(label + " width", bounds.position.x >= -0.9 and bounds.end.x <= 0.9, true)
				if id in ["mruczelago", "bawarka"] and not high.is_empty() and high[0] != null:
					if wing:
						_expect(label + " retains its own wing", high[0].surface_get_arrays(0) == own_wing, true)
					else:
						own_wing = high[0].surface_get_arrays(0)
				print("%s triangles: %d stock, %d detailed" % [label, stock, rich])
				for level: int in [Tiers.LOW, Tiers.ULTRA, Tiers.EXPERIMENTAL]:
					Tiers.level = level
					Models.rich_road = Tiers.level >= Tiers.HIGH
					var meshes := Models.player_meshes(paint, stripe, kind, wing)
					var count := _triangles(label + " " + Tiers.NAMES[level], meshes)
					_expect(label + " " + Tiers.NAMES[level], count, stock if level == Tiers.LOW else rich)
			else:
				_expect(label + " unchanged triangles", rich, stock)
				for i in mini(high.size(), low.size()):
					var a := low[i]
					var b := high[i]
					if a != null and b != null and a.get_surface_count() == 1 and b.get_surface_count() == 1:
						_expect(label + " same surface %d" % i, a.surface_get_arrays(0) == b.surface_get_arrays(0), true)
	Tiers.level = before
	Models.rich_road = Tiers.level >= Tiers.HIGH
