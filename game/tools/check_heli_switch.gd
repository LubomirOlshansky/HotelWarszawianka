extends SceneTree
## The car <-> helicopter switch stays quick (F, 2026-12-03): on a flat world, the take-off reaches
## the cruise height in LIMIT_UP s, a landing from the cruise height touches down in LIMIT_DOWN s
## (4.8 s and 3.2 s before heli.gd's LAUNCH_/LAND_ constants), softly (the last sink under 4 m/s), and a
## cancelled landing still lets the helicopter climb away. Prints "check_heli_switch: OK" or the problems.
##   godot --headless --path game --script res://tools/check_heli_switch.gd
const Heli := preload("res://scripts/heli.gd")
const Main := preload("res://scripts/main.gd")
const StoryQuests := preload("res://scripts/story_quests.gd")
const Hud := preload("res://scripts/hud.gd")
const Missions := preload("res://scripts/missions.gd")
const Fakes := preload("res://tools/fakes.gd")
const DT := 1.0 / 60.0
const LIMIT_UP := 3.5
const LIMIT_DOWN := 4.0


class FlightHome extends "res://scripts/tajny_klient.gd":
	var palm_queries := 0

	func _kerb_at(_id: String) -> Dictionary:
		return {"ring": Vector3.ZERO, "heading": Vector2.RIGHT}

	func _find_palm_kerb() -> Dictionary:
		palm_queries += 1
		return {}

	func _open_window() -> void:
		pass


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var bad: Array[String] = []
	var h := Heli.new()
	root.add_child(h)
	h.place(Vector3(0, 6, 0), 0.0, Heli.CRUISE)
	var t := 0.0
	while h.above_ground < Heli.CRUISE - 3.0 and t < 20.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_switch: take-off %.2f s" % t)
	if t > LIMIT_UP:
		bad.append("take-off to the cruise height took %.1f s (limit %.1f)" % [t, LIMIT_UP])
	# Landing from the cruise height, at speed.
	h.place(Vector3(0, Heli.CRUISE, 0), 0.0, Heli.CRUISE)
	h.vel = Vector3(Heli.MAX_SPEED, 0, 0)
	h.landing = true
	t = 0.0
	var last_vy := 0.0
	var landed := false
	while t < 20.0:
		last_vy = h.vy
		h._physics_process(DT)
		t += DT
		if not h.landing:
			landed = true
			break
	if not landed:
		bad.append("the landing never finished")
	elif t > LIMIT_DOWN:
		bad.append("landing from the cruise height at full speed took %.1f s (limit %.1f)" % [t, LIMIT_DOWN])
	if landed and last_vy < -4.0:
		bad.append("touched down at %.1f m/s" % -last_vy)
	print("check_heli_switch: landing %.2f s, touch %.1f m/s" % [t, -last_vy])
	h.free()
	# A landing on a roof (the surface 8 m over the ground, as the cruise-height take-off spot's
	# neighbour might be) and with a car on the sling ends as softly.
	for sling in [0.0, 1.0]:
		var r := Heli.new()
		root.add_child(r)
		await process_frame
		r.top_height = func(_x: float, _z: float, _r: float) -> float: return 8.0
		r.place(Vector3(0, Heli.CRUISE, 0), 0.0, Heli.CRUISE)
		r.sling = sling
		r.vel = Vector3(10.0, 0, 0)
		r.landing = true
		t = 0.0
		var vy_before := 0.0
		while r.landing and t < 20.0:
			vy_before = r.vy
			r._physics_process(DT)
			t += DT
		if r.landing:
			bad.append("roof landing (sling %.0f) never finished" % sling)
		elif vy_before < -4.0 or absf(r.global_position.y - 8.0) > 0.1:
			bad.append("roof landing (sling %.0f): touch %.1f m/s, rest at y %.2f" % [sling, -vy_before, r.global_position.y])
		r.free()
	_map_jump(bad)
	_notebook_height(bad)
	_vehicle_handoff(bad)
	_guided_landing_recovery(bad)
	await _opening_skip_takeoff(bad)
	if bad.is_empty():
		print("check_heli_switch: OK")
		quit(0)
	else:
		for b in bad:
			print("check_heli_switch: " + b)
		quit(1)


## A resumed flight has no Palm kerb. If landing fails, look for a grid before awarding a result.
func _guided_landing_recovery(bad: Array[String]) -> void:
	var heli := Heli.new()
	root.add_child(heli)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var dialogue := Main.Dialogue.new()
	root.add_child(dialogue)
	var opening := FlightHome.new()
	opening.hud = hud
	opening.heli = heli
	opening.dialogue_node = dialogue
	opening.wallet = Main.Wallet.new()
	opening.wallet.persistent = false
	opening.saved = opening.Saved.BOUGHT
	opening._save_cp(opening.Cp.TASTED)
	opening._porsza = Node3D.new()
	root.add_child(opening._porsza)
	opening.phase = opening.Phase.RUN
	opening.stage = opening.Stage.FLIGHT
	opening._target = Vector3.ZERO
	var down := [false]
	opening.step_down = func() -> void: down[0] = true
	opening._flight.start(heli, [Vector3(0, 0, 60)])
	hud.set_guided(true)
	opening._flight.leg = opening.FirstFlight.Leg.LAND
	opening._flight.tries = 1
	heli.landing = true
	opening._fly_tick(DT, [Vector3.ZERO, 0.0, true])
	if down[0] or not hud.guided or hud.status_title.is_empty() or hud.hint_en.is_empty():
		bad.append("the loan ended before the last touchdown was checked")
	heli.landing = false
	opening._fly_tick(DT, [Vector3.ZERO, 0.0, true])
	if not down[0] or hud.guided or heli.guide.is_valid():
		bad.append("a refused last touchdown left the pilot circling in the loan helicopter")
	if opening.palm_queries != 1:
		bad.append("a resumed flight did not look for a race grid at the Palm")
	if not opening.idle() or opening.won or opening.wallet.intro[opening.CP_KEY] != opening.Cp.TASTED:
		bad.append("landing failure with no race grid advanced the tasting checkpoint or awarded a result")
	opening._porsza.free()
	opening.wallet.free()
	opening.free()
	dialogue.free()
	hud.free()
	heli.free()


## On the same HUD, HELI goes from locked to taking off after Tajny is skipped and Bartek deferred.
func _opening_skip_takeoff(bad: Array[String]) -> void:
	var game := Main.new()
	var rig := Node3D.new()
	root.add_child(rig)
	var hud := Hud.new()
	game.hud = hud
	game.car = Main.Car.new()
	game.heli = Heli.new()
	game.map = LandingMap.new()
	game.wallet = Main.Wallet.new()
	game.wallet.persistent = false
	Main.First10.prepare_career(game.wallet)
	game.wallet.intro[Main.Wallet.FIRST_WIN_KEY] = Main.Wallet.FIRST_WIN_SKIPPED
	for node: Node in [hud, game.car, game.heli, game.map]:
		rig.add_child(node)
	game.car.set_physics_process(false)
	game.heli.process_mode = Node.PROCESS_MODE_DISABLED
	var guide := Main.First10.new()
	guide.wallet = game.wallet
	guide.hud = hud
	guide.setup(false)
	var opening: Node = load("res://scripts/tajny_klient.gd").new()
	opening.active = true
	guide.link_tajny(opening)
	var stories := StoryQuests.new()
	stories.wallet = game.wallet
	stories.hud = hud
	stories.opening_available = Main.First10.phone_available.bind(game.wallet)
	stories.tester_skip = func() -> bool: return true
	stories.bind_opening(opening.call_now)
	stories.add({"id": "tesla", "call": func() -> bool: return true})
	hud.vehicle_pressed.connect(game._toggle_vehicle)
	hud._on_vehicle_pressed()
	if game.flying or not hud._vehicle_locked:
		bad.append("HELI should be locked before chapter one is skipped")
	var id := Main.First10.StoryArc.TAJNY_KEY
	if stories.skip_current(id, stories.skip_attempt(id)):
		await process_frame
		if hud.card_is(stories):
			hud._press_card(1)
		else:
			bad.append("the confirmed skip should offer the next chapter")
		hud._on_vehicle_pressed()
		if not game.flying or hud._vehicle_locked or hud.messages.opening_active:
			bad.append("HELI should take off immediately after skipping Tajny and deferring Bartek")
	else:
		bad.append("a confirmed, eligible Tajny skip should commit")
	stories.free()
	guide.free()
	opening.free()
	game.wallet.free()
	game.free()
	rig.free()


## A move on the full map invalidates the landing check made before the move.
func _map_jump(bad: Array[String]) -> void:
	var main: Node = load("res://scripts/main.gd").new()
	main.heli = Heli.new()
	main.heli.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(main.heli)
	main.flying = true
	main.heli.place(Vector3(0.0, 80.0, 0.0), 0.0, Heli.CRUISE)
	main.heli.landing = true
	main._teleport_from_map(Vector2(50.0, 50.0))
	if main.heli.landing:
		bad.append("B-07 a map jump keeps a descent authorized for the old spot")
	var h: Heli = main.heli
	h.place(Vector3(0.0, Heli.CRUISE, 0.0), 0.0, Heli.CRUISE)
	h._launching = false
	h.lift_y = Heli.CRUISE + 40.0
	h._lift_hold = 2.0
	main._teleport_from_map(Vector2(50.0, 50.0))
	for i in 60:
		h._physics_process(DT)
	if absf(h.global_position.y - Heli.CRUISE) > 1.0:
		bad.append("PC07 a map jump takes the old spot's auto-lift along")
	main.heli.free()
	main.free()


## Read Main's probe, then resolve the reported height against the notebook's flight limit.
func _notebook_height(bad: Array[String]) -> void:
	var source := FileAccess.get_file_as_string("res://scripts/main.gd")
	var probe := source.get_slice("notes.probe = ", 1).get_slice("if flags.place_flag", 0)
	var height_member := probe.get_slice("true, heli.", 1).get_slice(",", 0)
	var h := Heli.new()
	h.height_above = 10.0
	h.above_ground = 100.0
	var height: Variant = h.get(height_member)
	var notebook: GDScript = load("res://scripts/notebook.gd")
	if height == null or notebook.finds(5.0, 0.0, 0.0, true, float(height), 25.0, 25.0):
		bad.append("A26 the notebook sees a helicopter over a tall roof as below 60 m")
	h.free()


## An approach starts over open ground but drifts over a low roof during descent.
func _vehicle_handoff(bad: Array[String]) -> void:
	var game := Main.new()
	var rig := Node3D.new()
	root.add_child(rig)
	var hud := Hud.new()
	var heli := Heli.new()
	var car := preload("res://scripts/car.gd").new()
	var city := LandingMap.new()
	var photo := preload("res://scripts/fotka.gd").new()
	var missions := Missions.new()
	game.car = car
	game.heli = heli
	game.map = city
	game.hud = hud
	game.fotka = photo
	game.cam = Camera3D.new()
	game.missions = missions
	game._started = true
	for node: Node in [hud, heli, car, city, photo, game.cam, missions]:
		rig.add_child(node)
	heli.ground_height = city.ground_height
	heli.top_height = city.top_height
	heli.landed.connect(game._on_heli_landed)
	photo.closed.connect(game._on_fotka_closed)
	missions.hud = hud
	missions.places.hospitals.append({"pos": Vector3.ZERO})
	missions.places.peacock = {"pos": Vector3(20.0, 20.0, 0.0)}
	missions.free_now = func() -> bool: return true
	missions.state = Missions.State.CLOSED
	hud.set_vehicle_shown(false)
	if not hud._vehicle_locked or missions.can_request() or _rescue_rows(game).size() > 0:
		bad.append("locked HELI still allows a helicopter rescue request or QUESTS row")
	hud.set_vehicle_shown(true)
	var rescue_rows := _rescue_rows(game)
	if not missions.can_request() or not rescue_rows.has("call") or not rescue_rows.has("peacock"):
		bad.append("unlocked HELI should allow both helicopter rescue requests")
	hud.set_vehicle_shown(false)
	car.position = Vector3(-50.0, 0.0, 0.0)
	game._open_fotka()
	if game._fotka_car != car.global_transform:
		bad.append("Fotka should keep the parked car's position on the ground")
	heli.place(Vector3(0.0, Heli.CRUISE, 0.0), 0.0, Heli.CRUISE)
	game._set_flying(true)
	if game._fotka_car != Transform3D.IDENTITY:
		bad.append("take-off kept a photo snapshot of the parked car")
	photo.close()
	hud.set_vehicle_shown(false)
	if not hud._vehicle_button.visible or hud._vehicle_locked or hud._phone_button.visible:
		bad.append("CAR must be shown and open in flight even when HELI is locked and the phone hidden")
	if missions.can_request():
		bad.append("the temporary CAR chip should leave heli-only rescue requests locked")
	var grounded := preload("res://scripts/boat_race.gd").new()
	grounded.phase = grounded.Phase.RUN
	grounded.stage = grounded.Stage.RACE
	game.activities.list.append(grounded)
	heli.vel = Vector3(Heli.MAX_SPEED, 0.0, 0.0)
	game._toggle_vehicle()
	if not heli.landing:
		bad.append("an activity's take-off restriction prevented a descent over open ground")
	game._open_fotka()
	if game._fotka_car != Transform3D.IDENTITY:
		bad.append("Fotka in flight stored the parked car's position")
	for i in 360:
		heli._physics_process(DT)
		if not heli.landing:
			break
	if not game.flying or heli.landing or heli.position.x < city.ROOF_EDGE or car.position.x != -50.0:
		bad.append("drifting onto a roof during descent handed back the car")
	var roof_y := heli.position.y
	for i in 60:
		heli._physics_process(DT)
	if heli.position.y <= roof_y + 1.0:
		bad.append("a rejected touchdown did not lift the helicopter clear")
	heli.place(Vector3(-20.0, Heli.CRUISE, 0.0), 0.0, Heli.CRUISE)
	game._toggle_vehicle()
	for i in 360:
		heli._physics_process(DT)
		if not heli.landing:
			break
	photo.close()
	if game.flying or not hud._vehicle_locked or not is_equal_approx(car.position.x, -20.0):  # #1560: locked HELI stays shown, greyed
		bad.append("a safe landing during Fotka must keep the car at the landing site and restore the chip's lock")
	_fotka_water(game, bad)
	grounded.free()
	game.free()
	rig.free()


## The same tow must finish whether Fotka closes just before or just after it expires.
func _fotka_water(game: Main, bad: Array[String]) -> void:
	var car: Main.Car = game.car
	var bank := Transform3D(Basis(Vector3.UP, 0.5), Vector3(80.0, 0.0, 5.0))
	game.wallet = Main.Wallet.new()
	car._nitro_burn = 3.0  # review 13 Dec: a map jump ends the burn
	car.relocate(bank)
	if car._nitro_burn != 0.0:
		bad.append("nitro keeps burning after a relocate")
	for close_before_tow: bool in [true, false]:
		car.relocate(bank)
		game._water_frame(DT)
		car.global_position = Vector3(110.0, -0.5, 5.0)
		car.in_water = true
		car.water_tow_wait = Main.TOW_DELAY
		game._splash_at = game._clock
		game._open_fotka()
		game._water_frame(Main.TOW_DELAY - DT * 0.5)
		if close_before_tow:
			var remaining := car.water_tow_wait
			game.fotka.close()
			if not car.in_water or remaining <= 0.0 or car.water_tow_wait != remaining:
				bad.append("closing Fotka before the tow expires changed the pending tow")
		game._water_frame(DT)
		if not close_before_tow:
			game.fotka.close()
		if car.in_water or car.water_tow_wait >= 0.0 or not car.global_transform.is_equal_approx(bank):
			var when := "before" if close_before_tow else "after"
			bad.append("closing Fotka %s tow expiry must leave the car on the bank after the tow" % when)
	game.wallet.free()


func _rescue_rows(game: Main) -> Array:
	return game._quest_entries().filter(func(e: Dictionary) -> bool: return e["id"] in ["call", "peacock"]) \
			.map(func(e: Dictionary) -> String: return e["id"])


class LandingMap extends "res://tools/fakes.gd".FlatMap:
	const ROOF_EDGE := 6.0
	const POND_EDGE := 100.0

	func top_height(x: float, _z: float, _radius := 0.0) -> float:
		return 8.0 if x >= ROOF_EDGE else 0.0

	func in_water(x: float, _z: float, _y: float) -> bool:
		return x >= POND_EDGE

	func drive_height(_x: float, _z: float, _y: float) -> float:
		return 0.0

	func shore_distance(x: float, _z: float) -> float:
		return maxf(0.0, x - POND_EDGE)

	func beach_spot(_from: Vector3, _at: Vector3) -> Array:
		return []
