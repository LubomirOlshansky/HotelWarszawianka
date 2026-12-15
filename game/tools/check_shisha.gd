extends SceneTree
## Bitok po 200 (scripts/shisha.gd, scripts/lounge.gd; F 2026-11-08, redone 2026-12-11 with Stas in
## place of Ivan and Bogdan): the hidden shisha night's rules headless, from the committed map data
## (map/centrum.json) and data/shisha.json:
##   1. the lines: every scene the quest and the lounge play is there, each line [speaker, pl, en]
##      with both languages under 90 characters and no real brand (brand_denylist.json); every
##      tappable person in the lounge has 2+ lines; six jars with sweet/cool 0..5, ids unique, the
##      rugpull legend among them;
##   2. the votes: each card has three answers, a timed-out card takes a real answer, the scenes
##      after a vote exist; the door quiz (a table goes on to the password, two misses get in out of
##      pity, every password gets in, each with its scene); the pay is full for smoking, half and no
##      respect for leaving; the BTC ticker (a crash a rugpull, a hard brake a liquidation, two
##      seconds over 60 km/h a pump, cruising none; its text "BTC 47 312 $ +0,4%");
##   3. the mini-game: hearts 0..3, the rugpull a legend (Edik 0, Stas 3), strong pleases Stas and
##      light pleases Edik, a perfect mix (6 hearts) reachable only strong, the coal's band narrower
##      when stronger and a tap in its middle good, early and late not; the draw's band; the total
##      0..9 and its verdict scene;
##   4. the meshes: the lounge (room and terrace) one surface, its light pose no NaN; the arrival
##      (the door quiz answered by nobody, the lift, the table);
##   5. the real lane graph: Stas's spot at the Browary meet with a ground kerb near it, the
##      lounge's door on Emilii Plater, the hours wrapping past midnight; the entrance's door ring in
##      front of the revolving door on the kerb's side (F 2026-11-11);
##   6. the play (the night on the activity kit, with the shared stand-ins of tools/fakes.gd and
##      two kerbs on a line): the hidden spot (stopped by Stas he leans in, not rolling, not flying,
##      not while something else is on, not out of hours; after a no he waits until the car has
##      gone and a minute passed); Stas's own call clock (the reel's ring only, held while something
##      else is on); a call missed, declined, the offer declined and missed, each with its words;
##      the pickup (the dashed amber ring beside the kerb, stopped inside it for a moment); the lines
##      over the car; the ticker on the status line and its reactions; the entrance's two rings and
##      both ways in; inside (no target, no ✕, the lounge opened once with the night's votes); the
##      way back, the pay, the stacked result card and its life; a night that left early; the ✕
##      only on the way there; the rescue calls held and given back as they were; the autopilot.
## Prints "check_shisha: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_shisha.gd [-- --verbose]

const Shisha := preload("res://scripts/shisha.gd")
const GameTime := preload("res://scripts/game_time.gd")
const Lounge := preload("res://scripts/lounge.gd")
const Lang := preload("res://scripts/lang.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const Beacon := preload("res://scripts/beacon.gd")
const Fakes := preload("res://tools/fakes.gd")
const LoudCars := preload("res://scripts/loud_cars.gd")
const DT := 1.0 / 60.0
const BUBBLE := 90
## The people of the night with a portrait (game/art/portraits/<name>.png).
const FACES := ["Stas", "Artur", "Edik", "Vika", "Tima"]
const SCENES := ["board", "leg", "arrive", "pump", "liquidation", "rugpull", "after", "leave", "drop", "abort",
		"door", "door_table", "door_question", "door_smoke", "door_pity", "door_bitok", "door_seed", "door_chart",
		"lift", "order", "flavour_stas", "flavour_tima", "flavour_master", "strength_low", "strength_mid",
		"strength_high", "name", "jars", "two_hoses", "soup", "coal", "coal_good", "coal_early", "coal_late",
		"draw_good", "draw_bad", "result_high", "result_mid", "result_low", "smoke", "terrace", "finale", "ring"]
const TAPPED := ["Artur", "Recepcja", "Kelner", "Barman", "Goście", "Oliwka", "Edik", "Stas", "Tima", "Vika"]


var problems: Array[String] = []
var verbose := false
## The play's stand-ins and inputs.
var _night: Shisha
var _hud: Fakes.Hud
var _bubbles: Fakes.Bubbles
var _wallet: Fakes.Wallet
var _calls: Fakes.Calls
var _director: Activities
var _pos := Vector3.ZERO
var _kmh := 0.0
var _hour := 21.0
var _world_free := true
var _entered: Array = []
var _plays := 0


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	var data := Shisha.load_data()
	_check_lines(data, digest)
	_check_votes(digest)
	_check_game(data.get("jars", []), digest)
	_check_smoke_lines(data)
	_check_meshes(digest)
	await _check_jar_layout(data.get("jars", []))
	await _check_arrival(digest)
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(m["graph"], map)
	_check_map(g, m.get("origin", [52.234, 21.024]), digest)
	_play(digest)
	if problems.is_empty():
		print("check_shisha: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("check_shisha: " + p)
		quit(1)


func _check_lines(data: Dictionary, digest: PackedStringArray) -> void:
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var banned: Array = []
	for k in ["names", "rejected"]:
		banned.append_array(deny.get(k, []))
	var scenes: Dictionary = data.get("scenes", {})
	var n := 0
	for id: String in SCENES:
		var rows: Array = scenes.get(id, [])
		if rows.is_empty():
			problems.append("scene '%s' missing or empty" % id)
		for r: Array in rows:
			n += 1
			if r.size() != 3 or String(r[0]) == "":
				problems.append("scene %s: a line is not [speaker, pl, en]: %s" % [id, r])
				continue
			_line_ok(id, [r[1], r[2]], banned)
	var taps: Dictionary = data.get("taps", {})
	for who: String in TAPPED:
		var rows: Array = taps.get(who, [])
		if rows.size() < 2:
			problems.append("taps: %s has %d lines (2+)" % [who, rows.size()])
		for r: Array in rows:
			n += 1
			_line_ok("tap " + who, r, banned)
	var jars: Array = data.get("jars", [])
	var ids := {}
	for j: Dictionary in jars:
		ids[String(j["id"])] = true
		for k in ["sweet", "cool"]:
			if float(j[k]) < 0.0 or float(j[k]) > 5.0:
				problems.append("jar %s: %s %s outside 0..5" % [j["id"], k, j[k]])
		_line_ok("jar", [j["pl"], j["en"]], banned)
	if jars.size() != 6 or ids.size() != 6 or not ids.has(Lounge.LEGEND):
		problems.append("jars: %d (%d ids), want six and the %s legend" % [jars.size(), ids.size(), Lounge.LEGEND])
	digest.append("%d lines, %d jars" % [n, jars.size()])
	# PR 3 (2026-12-11): the night's people speak with their own Codex portrait, never the
	# initial-on-a-disc fallback or another caller's face file.
	for who: String in FACES:
		var face := Portraits.face(who)
		if not Portraits.has_face(who) or face == null:
			problems.append("faces: %s speaks in the night but has no portrait" % who)
		elif face.resource_path != Portraits.DIR + who.to_lower() + ".png":
			problems.append("faces: %s resolves to '%s'" % [who, face.resource_path])


func _line_ok(group: String, l: Array, banned: Array) -> void:
	if l.size() < 2 or String(l[0]).strip_edges() == "" or String(l[1]).strip_edges() == "":
		problems.append("%s: a line without both languages: %s" % [group, l])
		return
	for k in 2:
		var t := String(l[k])
		if t.length() > BUBBLE:
			problems.append("%s: %d characters (max %d): %s" % [group, t.length(), BUBBLE, t])
		var low := t.to_lower()
		for b in banned:
			var w := String(b).to_lower()
			if w.length() >= 3 and (" " + low + " ").contains(" " + w) and low.contains(w):
				problems.append("%s: brand '%s' in %s" % [group, b, t])


## A vote card's three answers in one row, letters (PT-46: stacked or longer answers left the side
## card beside the car no room, so it never showed; 'HERBATA RANDKA POLITYKA' was too wide).
const VOTE_ROW := 20


func _check_votes(digest: PackedStringArray) -> void:
	var scenes := Shisha.load_scenes()
	for k in 3:
		var c := Shisha.vote_card(k)
		if (c[4] as PackedStringArray).size() != 3:
			problems.append("vote %d: %d answers (3)" % [k, (c[4] as PackedStringArray).size()])
		# PT-46: a vote card rides in the side column beside the car, its answers in one row.
		for side in 2:
			var row := 0
			for b: String in c[4]:
				row += b.get_slice("|", side).length()
			if row > VOTE_ROW:
				problems.append("vote %d: answers %d letters in a row (over %d: the side card won't fit)" % [k, row, VOTE_ROW])
		for i in 3:
			var v := {}
			Shisha.apply_vote(v, k, i)
			if not scenes.has(Shisha.vote_scene(v, k)):
				problems.append("vote %d answer %d: no scene %s" % [k, i, Shisha.vote_scene(v, k)])
		var d := {}
		Shisha.apply_vote(d, k, Shisha.default_vote(k))
		if d.is_empty():
			problems.append("vote %d: the default sets nothing" % k)
	var full := Shisha.pay_for("smoke", 9)
	var half := Shisha.pay_for("leave", 9)
	if int(half[0]) * 2 != int(full[0]) or int(half[1]) != 0 or int(full[1]) <= Shisha.RESPECT:
		problems.append("pay: smoke %s, leave %s" % [full, half])
	if not Shisha.open_at(23.0) or not Shisha.open_at(1.0) or Shisha.open_at(12.0):
		problems.append("hours: 23 %s, 1 %s, 12 %s" % [Shisha.open_at(23.0), Shisha.open_at(1.0), Shisha.open_at(12.0)])
	# The door quiz (lounge.gd): a table goes on to the password; a miss asks again until the
	# DOOR_MISSES-th, which gets in out of pity; every password gets in. Each answer has its scene.
	for k in 2:
		var c := Lounge.door_card(k)
		if (c[4] as PackedStringArray).size() != 3:
			problems.append("door %d: %d answers (3)" % [k, (c[4] as PackedStringArray).size()])
		for i in 3:
			for misses in Lounge.DOOR_MISSES:
				var r := Lounge.door_answer(k, i, misses)
				if not scenes.has(String(r[0])):
					problems.append("door %d answer %d: no scene %s" % [k, i, r[0]])
	if Lounge.door_answer(0, 0, 0) != ["door_table", 1] or int(Lounge.door_answer(0, 1, 0)[1]) != 0 \
			or Lounge.door_answer(0, 2, Lounge.DOOR_MISSES - 1) != ["door_pity", 2]:
		problems.append("door: table %s, a miss %s, the last miss %s" % [Lounge.door_answer(0, 0, 0), Lounge.door_answer(0, 1, 0),
				Lounge.door_answer(0, 2, Lounge.DOOR_MISSES - 1)])
	for i in 3:
		if int(Lounge.door_answer(1, i, 0)[1]) != 2:
			problems.append("door: password %d does not get in" % i)
	# The ticker (shisha.gd): the driving moves Bitcoin.
	var crash := Shisha.tick_btc(47000.0, 10.0, 10.0 + Shisha.CRASH_KMH, 0.25, 0.0, 0.5)
	var brake := Shisha.tick_btc(47000.0, 40.0 - Shisha.BRAKE_KMH, 40.0, 0.25, 0.0, 0.5)
	var soft := Shisha.tick_btc(47000.0, 15.0 - Shisha.BRAKE_KMH, 15.0, 0.25, 0.0, 0.5)
	var cruise := Shisha.tick_btc(47000.0, 40.0, 40.0, 0.25, 0.0, 0.5)
	var pump := Shisha.tick_btc(47000.0, Shisha.PUMP_KMH + 5.0, Shisha.PUMP_KMH + 5.0, 0.25, Shisha.PUMP_S - 0.1, 0.5)
	var early := Shisha.tick_btc(47000.0, Shisha.PUMP_KMH + 5.0, Shisha.PUMP_KMH + 5.0, 0.25, 0.0, 0.5)
	if crash[1] != "rugpull" or float(crash[0]) >= 47000.0 or brake[1] != "liquidation" or float(brake[0]) >= 47000.0:
		problems.append("ticker: crash %s, hard brake %s" % [crash, brake])
	if soft[1] != "" or cruise[1] != "" or float(cruise[0]) <= 46900.0 or float(cruise[0]) >= 47100.0:
		problems.append("ticker: a slow brake %s or cruising %s says something or jumps" % [soft, cruise])
	if pump[1] != "pump" or float(pump[0]) <= 47000.0 or early[1] != "" or float(early[2]) <= 0.0:
		problems.append("ticker: pump %s, before %s s %s" % [pump, Shisha.PUMP_S, early])
	for sc: String in ["rugpull", "liquidation", "pump"]:
		if not scenes.has(sc):
			problems.append("ticker: no scene %s" % sc)
	var tk := Shisha.ticker(47312.0, 47124.0)
	if tk != "BTC 47 312 $ +0,4%" or Shisha.ticker(46000.0, 47000.0) != "BTC 46 000 $ -2,1%":
		problems.append("ticker text: %s, %s" % [tk, Shisha.ticker(46000.0, 47000.0)])
	digest.append("votes, door, ticker, pay %s/%s" % [full, half])


func _check_game(jars: Array, digest: PackedStringArray) -> void:
	var by := {}
	for j: Dictionary in jars:
		by[String(j["id"])] = j
	if by.size() < 6:
		return
	for a: Dictionary in jars:
		for b: Dictionary in jars:
			for s in [1, 3, 5]:
				var h := Lounge.friends_hearts(a, b, s)
				if h.x < 0 or h.x > 3 or h.y < 0 or h.y > 3:
					problems.append("hearts %s+%s at %d: %s" % [a["id"], b["id"], s, h])
	if Lounge.friends_hearts(by[Lounge.LEGEND], by["altsezon"], 3) != Vector2i(0, 3):
		problems.append("the rugpull is not a legend")
	var mid := Lounge.friends_hearts(by["stablecoin"], by["portfel"], 3)
	var strong := Lounge.friends_hearts(by["stablecoin"], by["portfel"], 5)
	var light := Lounge.friends_hearts(by["stablecoin"], by["portfel"], 1)
	if strong.y <= mid.y or light.x < mid.x or light.y >= mid.y:
		problems.append("strength: mid %s strong %s light %s" % [mid, strong, light])
	var best5: Array = Lounge.best_jars(jars, 5)
	var best3: Array = Lounge.best_jars(jars, 3)
	var h5 := Lounge.friends_hearts(by[best5[0]], by[best5[1]], 5)
	var h3 := Lounge.friends_hearts(by[best3[0]], by[best3[1]], 3)
	if h5.x + h5.y != 6 or h3.x + h3.y >= 6:
		problems.append("perfect mix: strong %s %s, mid %s %s" % [best5, h5, best3, h3])
	var w1 := Lounge.coal_band(1)
	var w5 := Lounge.coal_band(5)
	if w5.y - w5.x >= w1.y - w1.x or w5.x <= 0.0 or w1.y >= 1.0:
		problems.append("coal bands: 1 %s, 5 %s" % [w1, w5])
	for s in [1, 3, 5]:
		var band := Lounge.coal_band(s)
		if int(Lounge.coal_result((band.x + band.y) * 0.5, s)[0]) != 2 or int(Lounge.coal_result(band.x - 0.05, s)[0]) != 0 \
				or String(Lounge.coal_result(band.y + 0.05, s)[1]) != "coal_late":
			problems.append("coal at strength %d" % s)
	if not Lounge.draw_ok((Lounge.DRAW_BAND.x + Lounge.DRAW_BAND.y) * 0.5) or Lounge.draw_ok(0.2) or Lounge.draw_ok(1.0):
		problems.append("draw band")
	if Lounge.total(Vector2i(3, 3), 2, true) != 9 or Lounge.total(Vector2i.ZERO, 0, false) != 0:
		problems.append("total")
	if Lounge.result_scene(9) != "result_high" or Lounge.result_scene(5) != "result_mid" or Lounge.result_scene(1) != "result_low":
		problems.append("verdicts")
	for f: String in ["stas", "tima", "master"]:
		if not by.has(Lounge.first_jar(f)):
			problems.append("first jar for %s" % f)
	digest.append("perfect %s strong" % "+".join(best5))


## The last smoke line still has a full reading interval when the scene's minimum time has passed.
func _check_smoke_lines(data: Dictionary) -> void:
	var room := Lounge.new()
	root.add_child(room)
	room.enter(room, {})
	room.set_process(false)
	room._arrive()
	room._lines.clear()
	room._set_step(Lounge.Step.RESULT)
	room._start_smoke("smoke")
	var final_line: Array = data["scenes"]["finale"].back()
	var expected := Lang.pick(final_line[1], final_line[2])
	const DT := 0.25
	for i in 240:
		room._process(DT)
		if not room.inside or room._line.text == expected:
			break
	_ok(room.inside and room._talk.visible and room._line.text == expected, "SMOKE shows the final line before closing")
	for i in range(roundi(Lounge.LINE_S / DT) - 1):
		room._process(DT)
	_ok(room.inside and room._talk.visible and room._line.text == expected, "SMOKE keeps the final line up for LINE_S")
	room._process(DT)
	_ok(not room.inside, "SMOKE closes once the final line has elapsed")
	room.free()


func hx_room() -> float:
	return Lounge.ROOM.x * 0.5


func _check_meshes(digest: PackedStringArray) -> void:
	var mesh := Lounge.room_mesh()
	if mesh.get_surface_count() != 1:
		problems.append("lounge mesh: %d surfaces" % mesh.get_surface_count())
	var tris := (mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	if tris > 40000:
		problems.append("lounge mesh: %d triangles (40k max)" % tris)
	for where: String in ["sala", "taras", "lobby", "winda"]:
		var pose := Lounge.light_pose(where, 3.0)
		if pose.size() != 6:
			problems.append("light pose %s: %d cones (6)" % [where, pose.size()])
		for row: Array in pose:
			var t: Transform3D = row[0]
			if not t.origin.is_finite() or not t.basis.x.is_finite():
				problems.append("light pose NaN")
	# The arrival (F 2026-11-11): the lobby and the cabin stand apart from the room, the terrace
	# and each other (out of each other's view); the walk stays on the lobby's floor until it goes
	# through our lift's door, which is in the left wall; the cabin's spots inside the cabin.
	var hx := Lounge.LOB.x * 0.5
	var hz := Lounge.LOB.y * 0.5
	var spots := {"room": Vector3.ZERO, "terrace": Lounge.TERRACE, "lobby": Lounge.LOBBY, "cabin": Lounge.CAB}
	for a: String in spots:
		for b: String in spots:
			if a < b and (spots[a] as Vector3).distance_to(spots[b]) < 50.0:
				problems.append("%s and %s only %.0f m apart (50 min)" % [a, b, (spots[a] as Vector3).distance_to(spots[b])])
	for p: Vector3 in [Lounge.REV_IN, Lounge.MEET, Lounge.LIFT_FRONT, Lounge.DOORMAN]:
		if absf(p.x) > hx - 0.5 or absf(p.z) > hz - 0.3:
			problems.append("lobby point %s off the floor" % p)
	if not Lounge.LIFT_IN.x < -hx - 0.3 or absf(Lounge.LIFT_IN.z - Lounge.LIFT_Z) > 0.01 or not Lounge.LIFT_Z in Lounge.LIFTS_Z:
		problems.append("lift %s: not behind our lift's door in the left wall" % Lounge.LIFT_IN)
	for p: Vector3 in Lounge.CAB_SPOTS:
		if absf(p.x) > Lounge.CAB_SIZE.x * 0.5 - 0.2 or absf(p.z) > Lounge.CAB_SIZE.y * 0.5 - 0.2:
			problems.append("cabin spot %s outside the cabin" % p)
	# Big enough to tap on the phone (F 2026-11-11): the answers a thumb high, full width; the jars.
	if Lounge.CHOICE_BTN.y < 52.0 or Lounge.CHOICE_BTN.x < 260.0 or Lounge.JAR_BTN.y < 48.0:
		problems.append("buttons: answers %s, jars %s (52 pt high and 260 wide; jars 48 high)" % [Lounge.CHOICE_BTN, Lounge.JAR_BTN])
	# Bitok po 200's props (F 2026-12-11): every fan stands on the room's floor, clear of the
	# banquettes and armchair rings, and pushes a puff in front of it at head height along its
	# yaw, nothing behind it or up under the ceiling.
	for f: Array in Lounge.FANS:
		var at: Vector3 = f[0]
		var dir := Vector3(sin(float(f[1])), 0.0, cos(float(f[1])))
		if absf(at.x) > hx_room() - 0.4 or absf(at.z) > Lounge.ROOM.y * 0.5 - 0.4:
			problems.append("fan %s off the room's floor" % at)
		for b: Vector3 in [Lounge.OURS, Vector3(-5.0, 0, -3.9), Vector3(0.6, 0, -3.9), Vector3(5.4, 0, -3.9),
				Vector3(4.6, 0, 1.4), Vector3(5.6, 0, 4.4), Vector3(1.6, 0, 4.4)]:
			if Vector2(at.x, at.z).distance_to(Vector2(b.x, b.z)) < 1.8:
				problems.append("fan %s within 1.8 m of the table at %s" % [at, b])
		var front := Lounge.fan_push(at + dir * 1.0 + Vector3(0, Lounge.FAN_H, 0))
		if front.dot(dir) <= 0.0 or Lounge.fan_push(at - dir * 1.0 + Vector3(0, Lounge.FAN_H, 0)).dot(dir) > 0.0 \
				or Lounge.fan_push(at + dir * 1.0 + Vector3(0, Lounge.WALL_H, 0)) != Vector3.ZERO:
			problems.append("fan %s: push in front %s, behind or under the ceiling not zero" % [at, front])
	# Stas's phone and compass patch: one surface; the patch on his left sleeve (+X), at the arm.
	var bm := Shisha.badge_mesh()
	var bv := bm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var on_arm := 0
	for v in bv:
		if v.x > 0.34 and v.x < 0.38 and v.y > 1.2 and v.y < 1.37:
			on_arm += 1
	if bm.get_surface_count() != 1 or on_arm < 8:
		problems.append("Stas's badge mesh: %d surfaces, %d vertices on the left sleeve" % [bm.get_surface_count(), on_arm])
	# The fans' cost a frame at peak smoke: every one of the 180 puffs in the room, timed.
	var pts := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in Lounge.PUFFS:
		pts.append(Vector3(rng.randf_range(-8, 8), rng.randf_range(0.5, 3.5), rng.randf_range(-5, 5)))
	var t0 := Time.get_ticks_usec()
	for rep in 20:
		for q in pts:
			Lounge.fan_push(q)
	var us := float(Time.get_ticks_usec() - t0) / 20.0
	digest.append("lounge %d tris, lobby and lift, %d fans (%.0f µs for %d puffs)" % [tris, Lounge.FANS.size(), us, Lounge.PUFFS])


## The arrival played on a clock (F 2026-11-11, the door quiz 2026-12-11): from the kerb into the
## lobby, Artur's two questions (nobody answers: Stas does), our lift's doors open and shut, the ride with the floor number up to
## 38, the cabin's doors open, then the room, the waiter and the first choice at the table.
func _check_jar_layout(jars: Array) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1266, 585)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := preload("res://scripts/hud.gd").new()
	vp.add_child(hud)
	# The run's jar buttons were 170 px wide at 92 pt.
	hud.pt = 170.0 / Lounge.JAR_BTN.x
	var lounge := Lounge.new()
	lounge.hud = hud
	lounge._jars = jars
	vp.add_child(lounge)
	lounge._build_ui()
	lounge._set_step(Lounge.Step.JARS)
	for i in 3:
		await process_frame
	var screen := Rect2(Vector2.ZERO, Vector2(vp.size))
	var leave := lounge._out_btn.get_global_rect()
	_ok(screen.encloses(leave), "PT-102: LEAVE is inside the screen")
	for id: String in lounge._jar_btns:
		var jar := (lounge._jar_btns[id] as Button).get_global_rect()
		_ok(screen.encloses(jar) and not jar.intersects(leave), "PT-102: %s is visible and clear of LEAVE" % id)
	vp.free()


## The door, lift and first questions of a visit, played without input.
func _check_arrival(digest: PackedStringArray) -> void:
	var world := Node3D.new()
	root.add_child(world)
	var l := Lounge.new()
	root.add_child(l)
	await process_frame
	l.set_process(false)
	l.enter(world, {})
	var seen: Array = [l.step_now]
	var door_max := 0.0
	var cab_max := 0.0
	var floor_max := 0
	var lobby_floor_min := 99
	var t := 0.0
	var asked := {}
	while t < 160.0 and l.step_now != Lounge.Step.CHOOSE:
		l._process(0.1)
		t += 0.1
		if seen.back() != l.step_now:
			seen.append(l.step_now)
		if l.door_q >= 0:
			asked[l.door_q] = true
		door_max = maxf(door_max, l._door)
		cab_max = maxf(cab_max, l._cab_door)
		if l.step_now == Lounge.Step.LIFT:
			floor_max = maxi(floor_max, l._floor_now)
		elif l.step_now == Lounge.Step.LOBBY and l._floor_now >= 0:
			lobby_floor_min = mini(lobby_floor_min, l._floor_now)
	var want := [Lounge.Step.LOBBY, Lounge.Step.LIFT, Lounge.Step.ORDER, Lounge.Step.CHOOSE]
	if seen != want:
		problems.append("arrival steps %s (want LOBBY, LIFT, ORDER, CHOOSE)" % [seen.map(func(s: int) -> String: return Lounge.Step.keys()[s])])
	if not (asked.has(0) and asked.has(1)) or l.door_misses != 0:
		problems.append("arrival: the door asked %s with %d misses (both questions, none missed when nobody answers)" % [asked.keys(), l.door_misses])
	if door_max < 1.0 or cab_max < 1.0:
		problems.append("arrival: the lift doors opened %.2f (lobby) and %.2f (cabin), not fully" % [door_max, cab_max])
	if floor_max != Lounge.FLOOR or lobby_floor_min != 0:
		problems.append("arrival: the floor number went down to %d in the lobby and up to %d in the lift (0 and %d)" % [lobby_floor_min, floor_max, Lounge.FLOOR])
	if l.area != "sala" or (l._choice_btns[0] as Button).custom_minimum_size.y < Lounge.CHOICE_BTN.y:
		problems.append("arrival: at the table in %s, answer %s high" % [l.area, (l._choice_btns[0] as Button).custom_minimum_size.y])
	digest.append("arrival %.0f s to the first choice" % t)
	l.queue_free()
	world.queue_free()


func _check_map(g: LaneGraph, org: Array, digest: PackedStringArray) -> void:
	var s2 := LoudCars.at(Shisha.SPOT_ST.x, Shisha.SPOT_ST.y)
	var f := Shisha.find_kerbs(g, org, s2)
	var want := {"home": s2, "door": Notebook.project(org, float(Shisha.LOUNGE_LL[0]), float(Shisha.LOUNGE_LL[1]))}
	for k: String in want:
		var kerb: Dictionary = f[k]
		if kerb.is_empty():
			problems.append("%s: no kerb" % k)
			continue
		var q: Vector2 = want[k]
		var at: Vector3 = kerb["at"]
		var d := Vector2(at.x, at.z).distance_to(q)
		if d > 90.0:
			problems.append("%s: kerb %.0f m from its place" % [k, d])
		if verbose:
			print("%s: %.0f,%.0f on %s (%.0f m)" % [k, at.x, at.z, kerb["street"], d])
	# The spot is the Browary meet's, a short walk from Stas's kerb, and far from the lounge.
	var browary := Notebook.project(org, 52.2335, 20.9895)
	if s2.distance_to(browary) > 250.0:
		problems.append("Stas's spot %s is %.0f m from Browary Warszawskie" % [s2, s2.distance_to(browary)])
	if f["door"].is_empty() or f["home"].is_empty():
		return
	if not "Plater" in String(f["door"]["street"]):
		problems.append("door on %s, not Emilii Plater" % f["door"]["street"])
	# The entrance (F 2026-11-11): the gold door ring stands in front of the revolving door, on
	# the kerb's side of the facade, and close enough to the kerb to read as one entrance.
	var en := Shisha.entry_point(f["door"]["at"])
	var kd: Vector3 = f["door"]["at"]
	var a0: Vector2 = Landmarks.WCF_LOW[0]
	var a1: Vector2 = Landmarks.WCF_LOW[1]
	var revolving := a0.lerp(a1, Landmarks.WCF_DOOR_T)
	var e2 := Vector2(en.x, en.z)
	var k2 := Vector2(kd.x, kd.z)
	if absf(e2.distance_to(revolving) - Shisha.ENTRY_OUT) > 0.5 or e2.distance_to(k2) >= revolving.distance_to(k2):
		problems.append("entry %s: not in front of the revolving door %s toward the kerb" % [e2, revolving])
	if e2.distance_to(k2) > 45.0:
		problems.append("entry %.0f m from the door kerb (45 max)" % e2.distance_to(k2))
	var h: Vector3 = f["home"]["at"]
	var trip := Vector2(h.x, h.z).distance_to(k2)
	if trip < 600.0 or trip > 2500.0:
		problems.append("Browary to the lounge %.0f m (a drive of 0.6 to 2.5 km)" % trip)
	digest.append("spot %.0f m from its kerb, entry %.0f m from the door kerb, trip %.0f m" % [s2.distance_to(Vector2(h.x, h.z)), e2.distance_to(k2), trip])


# --- the play ---------------------------------------------------------------------------------

func _ok(cond: bool, what: String) -> void:
	_plays += 1
	if not cond:
		problems.append("the play: " + what)


func _kerb(x: float, street: String) -> Dictionary:
	return {"at": Vector3(x, 1.5, 0.0), "side": Vector3(x, 1.5, 3.0), "street": street}


func _make() -> void:
	var world := Node3D.new()
	root.add_child(world)
	_hud = Fakes.Hud.new()
	_bubbles = Fakes.Bubbles.new()
	_wallet = Fakes.Wallet.new()
	_calls = Fakes.Calls.new()
	var talk := Fakes.Dialogue.new()
	talk.bubbles = _bubbles
	var map := Fakes.FlatMap.new()
	for node: Node in [_hud, _bubbles, _wallet, _calls, talk, map]:
		world.add_child(node)
	_night = Shisha.new()
	_night.hud = _hud
	_night.dialogue = talk
	_night.wallet = _wallet
	_night.map = map
	_night.rng_seed = 7
	_night.vehicle = func() -> Array: return [_pos, _kmh, false]
	_night.clock = func() -> float: return _hour
	world.add_child(_night)
	_night.setup(world)
	_night.set_process(false)
	_director = Activities.new()
	_director.world_free = func() -> bool: return _world_free
	_director.add(_night)
	_director.add(_calls)


func _step(seconds: float) -> void:
	for i in roundi(seconds / DT):
		_night._process(DT)


func _park() -> void:
	_pos = _night.target_position()
	_kmh = 0.0


## Taking off interrupts a partial stop. Hovering over the same ring cannot finish it.
func _hover(stage: int) -> void:
	_step(Shisha.HOLD * 0.5)
	_night.vehicle = func() -> Array: return [_pos + Vector3.UP * 40.0, 0.0, true]
	_step(Shisha.HOLD + 0.5)
	_ok(_at(stage) and _night._hold_t == 0.0, "hovering at %s must reset the stop" % Shisha.Stage.keys()[stage])
	_night.vehicle = func() -> Array: return [_pos, _kmh, false]


func _far(kmh: float) -> void:
	var t: Vector3 = _night.target_position()
	_pos = Vector3(t.x - 200.0, t.y, t.z + 80.0)
	_kmh = kmh


func _at(stage: int) -> bool:
	return _night.phase == Activity.Phase.RUN and _night.stage == stage


func _toast(text: String) -> bool:
	for t in _hud.toasts:
		if text in t:
			return true
	return false


func _line(scene: String, i := 0) -> String:
	return String(_night.scenes[scene][i][1])


func _spot_wait(seconds: float) -> void:
	_pos = _night.spot + Vector3(4.0, 0.0, 0.0)
	_kmh = 0.0
	_step(seconds)


func _play(digest: PackedStringArray) -> void:
	_make()
	var c := _night
	var b: Node3D = c._beacon

	# Without the places: no call, no meeting, no spot, the clock stands.
	_ok(not c.ring() and not c.meet() and not c.lean_in() and c.idle() and _hud.card == "", "without the places Stas neither rings, nor is met, nor leans in")
	var first: float = c.call_in
	_ok(first >= Shisha.FIRST_CALL.x and first <= Shisha.FIRST_CALL.y, "the first call is in pacing's span (%.0f s)" % first)
	_step(2.0)
	_ok(c.call_in == first, "without the places the call's clock stands")
	c.home = _kerb(300.0, "Haberbuscha i Schielego")
	c.door = _kerb(1100.0, "Emilii Plater")
	c.entry = Vector3(1100.0, 0.0, 30.0)
	c.spot = Vector3(310.0, 1.5, 12.0)
	_pos = Vector3(-500.0, 1.5, 0.0)

	# The reel's call clock (the game never lets it count: main.gd sets auto off).
	_step(2.0)
	_ok(c.call_in < first - 1.5 and c.call_in > first - 2.5, "the call's clock counts in the evening (%.2f of %.2f)" % [c.call_in, first])
	var left: float = c.call_in
	_hour = 10.0
	GameTime.BY_DAY = 0.0
	_step(2.0)
	_ok(c.call_in == left, "not by day")
	_hour = 1.0
	_step(2.0)
	_ok(c.call_in < left - 1.5, "past midnight, before the lounge shuts, it counts")
	_hour = 21.0
	left = c.call_in
	_world_free = false
	_step(2.0)
	_ok(c.call_in == left, "not while something else is on")
	_world_free = true
	c.auto = false
	_step(2.0)
	_ok(c.call_in == left, "not when the timer is off (the game itself)")

	# The hidden spot (F 2026-12-11): Stas waits at the Browary meet; stop by him and he leans in.
	_hour = 12.0
	_spot_wait(2.0)
	_ok(c.idle() and not c.stas_waits(), "by day he is not at the meet")
	_hour = 21.0
	_pos = c.spot + Vector3(4.0, 0.0, 0.0)
	_kmh = 30.0
	_step(2.0)
	_ok(c.idle() and c.stas_waits(), "in the evening he stands there; driving past at 30 is not a stop")
	_kmh = 0.0
	_pos = c.spot + Vector3(Shisha.SPOT_R + 2.0, 0.0, 0.0)
	_step(2.0)
	_ok(c.idle(), "stopped %d m from him is too far" % int(Shisha.SPOT_R + 2.0))
	_world_free = false
	_spot_wait(2.0)
	_ok(c.idle(), "not while something else is on")
	_world_free = true
	_night.vehicle = func() -> Array: return [_pos, _kmh, true]
	_spot_wait(2.0)
	_ok(c.idle(), "not from the helicopter")
	_night.vehicle = func() -> Array: return [_pos, _kmh, false]
	_spot_wait(Shisha.HOLD + 0.6)
	_ok(c.phase == Activity.Phase.OFFER and _hud.card == "👋 STAS" and _hud.buttons == 2 and "Bitok po 200" in _hud.body and _hud.card_is(c),
			"stopped beside him: he leans to the window, his offer, no call (%s)" % _hud.card)
	_ok(not c.stas_waits(), "and he is no longer standing there")
	_hud.toasts.clear()
	_hud.press(1)
	_ok(c.idle() and _toast("Ty nie w holdzie"), "NIE DZIŚ: idle, with his words")
	_spot_wait(Shisha.SPOT_COOL + 5.0)
	_ok(c.idle(), "after a no, he does not lean in again while the car stays")
	_pos = c.spot + Vector3(Shisha.SPOT_AWAY + 5.0, 0.0, 0.0)
	_step(1.0)
	_spot_wait(Shisha.HOLD + 0.6)
	_ok(c.phase == Activity.Phase.OFFER and _hud.card == "👋 STAS", "gone and back after a minute: he leans in again")
	_hud.toasts.clear()
	_bubbles.said.clear()
	_hud.press(0)
	_ok(_at(Shisha.Stage.TO_LOUNGE) and _calls._held(), "BIORĘ: Stas is in at once, the rescue calls held")
	_ok(not _toast("Jedź po Stasa"), "no 'go and pick up Stas'")
	_step(0.3)
	_ok(_bubbles.said.size() == 1 and _bubbles.said[0] == _line("board"), "his first line as he gets in (%s)" % [_bubbles.said])
	_ok(not c.meet() and not c.ring() and not c.lean_in(), "no second meeting, call or spot during the night")
	_hud.abort_pressed.emit()
	_ok(c.idle() and _toast("piechotą"), "the ✕ on the way there: Stas walks back")
	_ok(not _calls._held() and c.nights == 0, "the calls back, no night counted")
	_step(Shisha.SCENE_GAP + 0.5)
	_ok(_line("abort") in _bubbles.said, "and his goodbye is said (%s)" % [_bubbles.said])
	c.spot_on = false

	# The reel's call: missed, declined, the offer declined and missed.
	c.auto = true
	GameTime.BY_DAY = 1.0  # pacing.json's (check_game_time)
	c.call_in = 0.5
	_pos = Vector3(-500.0, 1.5, 0.0)
	_step(1.0)
	_ok(c.phase == Activity.Phase.RING and "STAS" in _hud.card and _hud.card_is(c), "it rings when the clock is out: Stas's call (%s)" % _hud.card)
	_ok(not c.busy() and not _director.busy(), "a ringing phone is not busy")
	_step(Shisha.RING_LIFE + 0.5)
	_ok(c.idle() and _hud.card == "" and _toast("Nieodebrane połączenie: Stas"), "a call nobody answers goes, with the missed call's words")
	_ok(c.call_in >= Shisha.NEXT_CALL.x - 1.0 and c.call_in <= Shisha.NEXT_CALL.y, "and the next call drawn (%.0f s)" % c.call_in)
	c.ring()
	_hud.press(1)
	_ok(c.idle() and _toast("Odrzucono"), "a call declined: idle, with its words")
	c.ring()
	_hud.press(0)
	_ok(c.phase == Activity.Phase.OFFER and _hud.card == "📞 STAS" and _hud.buttons == 2 and "kalik" in _hud.body,
			"answered: Stas's offer by phone (%s)" % _hud.card)
	_ok(c.busy() and _director.busy() and _director.busy_tag() == "shisha" and _director.current() == c, "from the offer card on the night is busy")
	_hud.toasts.clear()
	_hud.press(1)
	_ok(c.idle() and _toast("w strachu") and not _toast("Odrzucono"), "the offer declined: idle, with Stas's words")
	c.ring()
	_hud.press(0)
	_hud.toasts.clear()
	_step(Shisha.RING_LIFE + 0.5)
	_ok(c.idle() and _hud.card == "" and _toast("Nieodebrane połączenie"), "an offer nobody answers goes too")
	c.auto = false

	# JADĘ!: Stas at his kerb by the meet.
	c.ring()
	_hud.press(0)
	_hud.toasts.clear()
	_hud.press(0)
	_ok(_at(Shisha.Stage.TO_STAS) and _calls._held() and _toast("Jedź po Stasa"), "BIORĘ by phone: on the way to Stas, the calls held, the toast")
	_ok(c.has_target() and c.target_position() == Vector3(300.0, 1.5, 0.0) and c.target_colour() == Shisha.PICK_COLOUR, "the target is Stas's kerb, in amber")
	_ok(b.visible and b.position == Vector3(300.0, 1.5, 3.0) and b.pattern == Beacon.Pattern.DASHED and is_equal_approx(b._ring_radius, Shisha.PICK_R)
			and b._person.visible and b._colour == Shisha.PICK_COLOUR, "the dashed amber ring beside the kerb, Stas in it")
	_far(40.0)
	_step(1.0)
	_ok(_hud.status_title == "STAS · Browary Warszawskie" and _hud.tint == Shisha.PICK_COLOUR and "Zatrzymaj się przy Stasie" in _hud.status, "the status names Stas, in amber (%s)" % _hud.status_title)
	_park()
	_kmh = 12.0
	_step(1.6)
	_ok(_at(Shisha.Stage.TO_STAS), "rolling through the ring is not stopping")
	_kmh = 0.0
	_pos = c.target_position() + Vector3(Shisha.PICK_R + 1.0, 0.0, 0.0)
	_step(1.6)
	_ok(_at(Shisha.Stage.TO_STAS), "stopped a metre outside the ring is not at Stas's")
	_park()
	_bubbles.said.clear()
	_step(1.1)
	_ok(_at(Shisha.Stage.TO_LOUNGE), "stopped in the ring: Stas is in")

	# The entrance and the ticker.
	_ok(c.target_position() == Vector3(1100.0, 1.5, 0.0) and c.target_colour() == Shisha.COLOUR, "the target is the lounge's kerb, in teal")
	_ok(b.visible and b.position == Vector3(1100.0, 1.5, 3.0) and b.pattern == Beacon.Pattern.SOLID and not b._person.visible
			and b._colour == Shisha.COLOUR, "a solid teal ring at the kerb, nobody in it")
	var m: Node3D = c._mark
	_ok(m != null and m.visible and m.position == c.entry and is_equal_approx(m._ring_radius, Shisha.ENTRY_R * 0.5) and m._colour == Shisha.GOLD,
			"the gold ring at the revolving door")
	_ok(c.btc_open >= Shisha.BTC_START.x and c.btc_open <= Shisha.BTC_START.y and absf(c.btc - c.btc_open) < 200.0, "the night opens near 47k (%.0f, now %.0f)" % [c.btc_open, c.btc])
	_far(40.0)
	var lines: int = c.scenes["board"].size() + 4 + c.scenes["arrive"].size()
	_step(Shisha.SCENE_GAP * lines + 1.0)
	var leg: Array = c.scenes["leg"].map(func(r: Array) -> String: return String(r[1]))
	_ok(_bubbles.said.size() == lines and _bubbles.said[0] == _line("board") and _bubbles.said.slice(c.scenes["board"].size(), c.scenes["board"].size() + 4).all(func(l: String) -> bool: return l in leg),
			"his first line, four of the leg's and the arrival's, one every %.1f s (%d said)" % [Shisha.SCENE_GAP, _bubbles.said.size()])
	_ok(_hud.status_title == "SENATOREK · Emilii Plater 53" and _hud.count.begins_with("BTC ") and "$" in _hud.count and _hud.tint == Shisha.COLOUR,
			"the status names the lounge with the ticker (%s)" % _hud.count)
	var before: float = c.btc
	_bubbles.said.clear()
	_kmh = 50.0
	_step(0.5)
	_kmh = 50.0 - Shisha.CRASH_KMH - 5.0
	_step(0.8)
	_ok(c.btc < before - 1000.0 and _bubbles.said.size() == 1 and String(_bubbles.said[0]) in c.scenes["rugpull"].map(func(r: Array) -> String: return String(r[1])),
			"a crash: a rugpull on the ticker and Stas's line for it (%.0f -> %.0f, %s)" % [before, c.btc, _bubbles.said])
	_kmh = 50.0
	_step(0.5)
	_kmh = 50.0 - Shisha.CRASH_KMH - 5.0
	_bubbles.said.clear()
	_step(0.5)
	_ok(_bubbles.said.is_empty(), "the next reaction waits %.0f s" % Shisha.REACT_GAP)
	_kmh = 40.0

	# In: stopped within the kerb's reach.
	_entered.clear()
	c.enter_lounge = func(v: Dictionary) -> void: _entered.append(v)
	_pos = c.target_position() + Vector3(Shisha.DOOR_R + 1.0, 0.0, 0.0)
	_kmh = 0.0
	_step(1.6)
	_ok(_at(Shisha.Stage.TO_LOUNGE), "stopped a metre past the lounge's reach: not there yet")
	_pos = c.target_position() + Vector3(Shisha.DOOR_R - 1.0, 0.0, 0.0)
	_hover(Shisha.Stage.TO_LOUNGE)
	_step(1.6)
	_ok(c.inside() and _entered.size() == 1 and is_same(_entered[0], c.votes), "stopped within %d m of the kerb: the two go in, the lounge opens once with the night's votes" % Shisha.DOOR_R)
	_ok(not c.has_target() and not b.visible and not m.visible and _hud.status == "", "inside: no target, no ring, no status line")
	_ok(c.busy() and _director.current() == c and _calls._held(), "busy inside, the calls still held")
	_hud.abort_pressed.emit()
	_ok(c.inside(), "the ✕ does nothing inside (the lounge has its own way out)")
	_bubbles.said.clear()
	_step(8.0)
	_ok(_bubbles.said.is_empty() and c.inside(), "the car's lines stop at the door")

	# Out: back to Browary, the pay, the card.
	before = c.btc
	c.lounge_done("smoke", 7)
	_ok(_at(Shisha.Stage.DROP_STAS) and c.outcome == "smoke" and c.score == 7 and c.btc > before, "out of the lounge: back to Browary, the pump moved the price")
	_ok(c.target_position() == Vector3(300.0, 1.5, 0.0) and b.visible and b.pattern == Beacon.Pattern.DASHED and b._colour == Shisha.PICK_COLOUR
			and not m.visible, "the amber dashed ring at Stas's kerb again, the gold one gone")
	c.lounge_done("leave", 0)
	_ok(c.outcome == "smoke" and c.score == 7, "a second word from the lounge changes nothing")
	_hud.abort_pressed.emit()
	_ok(_at(Shisha.Stage.DROP_STAS), "the ✕ does nothing on the way back")
	_far(40.0)
	_step(1.0)
	_ok(_hud.status_title == "STAS · na Browary" and _hud.count.begins_with("BTC ") and _hud.tint == Shisha.PICK_COLOUR, "the status takes Stas back, ticker on (%s)" % _hud.count)
	_ok(_bubbles.said.size() == 1 and _bubbles.said[0] == _line("after"), "with the evening's first line (%s)" % [_bubbles.said])
	_park()
	var money := _wallet.money
	_hover(Shisha.Stage.DROP_STAS)
	_ok(_wallet.money == money, "a hover cannot earn the fare")
	_step(1.6)
	_ok(_at(Shisha.Stage.RESULT), "stopped at his kerb: the night's result")
	var want := Shisha.pay_for("smoke", 7)
	_ok(_wallet.money - money == int(want[0]) and _wallet.respect == int(want[1]) and _wallet.kinds == ["shisha"], "paid for the ride, the respect by the mix (%d zł, %d)" % [_wallet.money - money, _wallet.respect])
	_ok(_hud.card == "BITOK PO 200" and _hud.card_is(c) and _hud.stacked and _hud.buttons == 1
			and ("za kurs: %d zł" % int(want[0])) in _hud.body and "satosz" in _hud.body, "the result card is the night's own, stacked, with the pay and the satoshi joke (%s: %s)" % [_hud.card, _hud.body])
	_ok(not c.has_target() and not b.visible and _hud.status == "", "no target, no ring, no status line under it")
	_ok(c.nights == 1 and c.last_pay == {"zl": want[0], "respect": want[1], "outcome": "smoke", "score": 7}, "one night done, its pay kept (%s)" % [c.last_pay])
	_hud.abort_pressed.emit()
	_ok(_at(Shisha.Stage.RESULT) and _hud.card != "", "the ✕ does nothing on the result card")
	_hud.press(0)
	_ok(c.idle() and _hud.card == "" and not _director.busy() and not _calls._held(), "OK closes it: idle, the calls back")
	_step(Shisha.SCENE_GAP + 1.0)
	_ok(_line("drop") in _bubbles.said, "Stas's goodbye is said after the card (%s)" % [_bubbles.said])

	# No lounge to open (a run without one): the default votes, straight out. In by the gold ring.
	c.enter_lounge = Callable()
	c.meet()
	_ok(_at(Shisha.Stage.TO_LOUNGE), "met at his kerb: in at once")
	_pos = c.entry + Vector3(Shisha.ENTRY_R + 1.0, 0.0, 0.0)
	_kmh = 0.0
	_step(1.6)
	_ok(_at(Shisha.Stage.TO_LOUNGE), "stopped a metre outside the gold ring, far from the kerb: not in")
	_pos = c.entry + Vector3(Shisha.ENTRY_R - 1.0, 0.0, 0.0)
	_step(1.6)
	_ok(_at(Shisha.Stage.DROP_STAS) and c.outcome == "smoke" and c.score == 5 and c.votes.size() >= 3,
			"stopped in the gold ring at the door: in; with no lounge to open, the default votes and out (%s)" % [c.votes.keys()])
	_park()
	# Count the card's life from the tick it appeared, regardless of the arrival poll's phase.
	for i in roundi(1.6 / DT):
		_step(DT)
		if _at(Shisha.Stage.RESULT):
			break
	_ok(_at(Shisha.Stage.RESULT) and ("„%s”" % String(c.votes["name"][0])) in _hud.body, "back: the card names the pipe they voted for")
	_step(Shisha.RESULT_LIFE - 1.0)
	_ok(_hud.card == "BITOK PO 200", "the card stays for its life (%s)" % _hud.card)
	_step(1.5)
	_ok(c.idle() and _hud.card == "" and c.nights == 2, "then closes by itself: idle, two nights")

	# A night they left early: half the pay, no respect, Stas's line.
	c.enter_lounge = func(v: Dictionary) -> void: _entered.append(v)
	c.meet()
	_ok(c.votes.is_empty(), "a new night starts with no votes")
	_park()
	_step(1.6)
	_ok(c.inside(), "the third night: inside")
	c.lounge_done("leave", 4)
	_bubbles.said.clear()
	_step(Shisha.SCENE_GAP + 0.5)
	_ok(_bubbles.said.size() == 1 and _bubbles.said[0] == _line("leave"), "left early: Stas's line for it (%s)" % [_bubbles.said])
	_park()
	money = _wallet.money
	var respect := _wallet.respect
	_step(1.6)
	_ok(_at(Shisha.Stage.RESULT) and _wallet.money - money == Shisha.PAY / 2 and _wallet.respect == respect, "half the pay and no respect for a night they left")
	_ok("przed pampem" in _hud.body and not "szacunku" in _hud.body, "the card has Stas's sigh, no respect on it")
	_hud.press(0)

	# The autopilot: it answers, takes the offer and lets the result go; the car stands on each target.
	c.enter_lounge = Callable()
	c.autopilot = true
	var nights: int = c.nights
	_pos = Vector3.ZERO
	c.ring()
	for i in 60 * 120:
		if c.has_target():
			_park()
		c._process(DT)
		if c.nights > nights and c.idle():
			break
	_ok(c.nights == nights + 1 and c.idle() and _hud.card == "", "the autopilot plays a night by itself")
	c.autopilot = false
	digest.append("the play: %d nights, %d checks" % [c.nights, _plays])
