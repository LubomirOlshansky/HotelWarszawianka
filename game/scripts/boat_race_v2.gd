class_name BoatRaceV2
extends RefCounted
## Flagged Szprotka rules. BoatRace owns the course, activity lifecycle and shared simulation.
## This script owns the course overlay, v2 race rules and camera framing.

const Boat := preload("res://scripts/boat.gd")
const Models := preload("res://scripts/models.gd")
const Access := preload("res://scripts/access.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const BoatStreaks := preload("res://scripts/boat_streaks.gd")
const CHARGE := 100
const CAPACITY := 200
const BURN_TIME := 1.65
const BUFFER_TIME := 0.20
const TRICK_MARGIN := 0.12
const TELL_TIME := 0.45
const PASS_CLEAN_TIME := 0.35
const PASS_COOLDOWN := 30.0
const WEDGE_WIDTH := 5.0
const GATE_INSET := 0.4
const WEDGE_COLOUR := Color("#ffd23f")
const TRAINING_LINE := 34
const FORK_LINE := 100
const FORK_ORIGIN := Vector2(1036.0, -171.0)
const FORK_ACROSS := Vector2(0.949, -0.316)
const FORK_DOWN := Vector2(-0.316, -0.949)
const NITRO_VIEW := 1.05
const DUEL_SETUP := 260.0
const DUEL_START := 288.0


## State belongs to one grid entry and is rebuilt on every rematch.
class Racer:
	var energy := CHARGE
	var burn := 0.0
	var buffered := false
	## Set by _ignite so a chained burn (buffered press, no off frame) still counts and punches.
	var fired := false
	var tell := 0.0
	var clean_gates := 0
	var draft_time := 0.0
	var draft_awarded := false
	var flight_time := 0.0
	var was_air := false
	var ramp_id := -1
	var ramps_paid := {}
	var flight_contacts := 0
	var trick := false
	var tricks := 0
	var spin := 0.0
	var last_bump := -INF
	var pass_pending := {}
	var pass_paid := {}
	var last_szymek_line := -INF
	var place_pop := ""
	var place_pop_until := 0.0
	var gas_judged := false
	var taps := 0
	var key_down := false
	var pad_down := false
	var ramp_hint := false
	var narrow_route := false
	var duel_started := false
	var duel_burns := 0


## Apply the race handling profile once. Matching hulls retain their existing speed ratios.
static func configure_boats(race: Node) -> void:
	var runabout_top := float(Boat.SPECS[Boat.Kind.RUNABOUT]["top"]) * Boat.SPEED_SCALE
	for b: Boat in race.boats:
		b.spec["top"] = float(b.spec["top"]) / runabout_top * 40.0
		b.spec["grip1"] = 4.2
		b.spec["bleed"] = 0.045
		b.spec["land_keep"] = 0.96
		b.yaw_response = 9.0
		b.yaw_release = 12.0
		b.rudder_loss = 0.22
		b.air_steering = 0.32
		b.wall_speed_keep = 0.60
	var szymek: Dictionary = race.RIVALS[0]
	var paint := Color(szymek["paint"])
	var deck := Color("#a0a4aa")
	var shirt := Color(szymek["shirt"])
	var hair := Color(szymek["hair"])
	race.v2_stern_normal = Boat.runabout_mesh(paint, deck, shirt, hair, 0.3, Color("#7f5539"))
	race.v2_stern_mesh = Boat.runabout_mesh(paint, deck, shirt, hair, 0.3, Color("#ffdc74"), true)


## The overlay keeps the baked progress line and replaces the gates around the new features.
static func configure_course(race: Node) -> void:
	race.rings = race.rings.filter(func(g: Dictionary) -> bool: return not bool(g["gold"]))
	var line: PackedVector2Array = race.line
	var training := _gate(line[TRAINING_LINE], line[TRAINING_LINE + 1] - line[TRAINING_LINE - 1], 18.0)
	training.merge({"len": 8.0, "training": true})
	race.ramps.push_front(training)
	# The original ramp under the bridge pulls the driver out of the narrow opening.
	race.ramps = race.ramps.filter(func(rp: Dictionary) -> bool:
		return absf((centre(rp) - FORK_ORIGIN).dot(FORK_DOWN)) > 20.0)

	var wide := _gate(_bridge_point(26.0, 0.0), FORK_DOWN, 26.0)
	var narrow := _gate(_bridge_point(-24.0, 0.0), FORK_DOWN, 12.0)
	wide.merge({"i": FORK_LINE, "gold": false, "finish": false, "narrow": narrow,
			"narrow_offset": (centre(narrow) - centre(wide)).dot(across(wide))})
	var overlaid: Array = []
	for g: Dictionary in race.rings:
		var i := int(g["i"])
		match i:
			22:
				g.merge(_gate(centre(g).lerp(line[i], 0.68), line[30] - centre(race.rings[0]), 24.0), true)
			30, 38, 46:
				g.merge(_gate(line[i], line[i + 3] - line[i - 3], 24.0), true)
			88:
				g.merge(_gate(_bridge_point(-8.0, -100.0), FORK_DOWN, 24.0), true)
			96:
				g = wide
			104:
				continue
			112:
				g.merge(_gate(_bridge_point(-8.0, 110.0), FORK_DOWN, 24.0), true)
		overlaid.append(g)
	for i in range(overlaid.size() - 1):
		var g: Dictionary = overlaid[i]
		g["in"] = 1.0 if (centre(overlaid[i + 1]) - centre(g)).dot(across(g)) >= 0.0 else -1.0
	race.rings = overlaid
	var p := Vector2(float(race.grid[0][0]), float(race.grid[0][1]))
	var o := Vector2(float(race.grid[1][0]), float(race.grid[1][1]))
	var f: Vector2 = race.flow_dir.normalized()
	o -= f * (o - p).dot(f)
	race.grid[1] = [o.x, o.y]


static func _bridge_point(side: float, down: float) -> Vector2:
	return FORK_ORIGIN + FORK_ACROSS * side + FORK_DOWN * down


static func _gate(at: Vector2, forward: Vector2, width: float) -> Dictionary:
	return {"x": at.x, "z": at.y, "yaw": atan2(forward.x, forward.y), "w": width}


static func centre(g: Dictionary) -> Vector2:
	return Vector2(float(g["x"]), float(g["z"]))


static func across(g: Dictionary) -> Vector2:
	var yaw := float(g["yaw"])
	return Vector2(cos(yaw), -sin(yaw))


## Reuse the wide gate's plane intersection. Two lateral intervals resolve one crossing.
static func fork_hit(g: Dictionary, offset: float) -> int:
	if absf(offset - float(g["narrow_offset"])) <= float(g["narrow"]["w"]) * 0.5 - GATE_INSET:
		return 2
	return 1 if absf(offset) <= float(g["w"]) * 0.5 - GATE_INSET else -1


static func fork_aim(race: Node, k: int, g: Dictionary) -> Vector2:
	var r: Racer = race.v2_states[k]
	return centre(g["narrow"] if r.narrow_route else g)


## Bake both striped hoops into the same surface, with the wide opening as mesh origin.
static func fork_mesh(wide: ArrayMesh, narrow: ArrayMesh, offset: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(wide, 0, Transform3D.IDENTITY)
	st.append_from(narrow, 0, Transform3D(Basis.IDENTITY, Vector3(offset, 0.0, 0.0)))
	return st.commit()


## Keep only the nearest upcoming pad visible. Leave a pad up as the player jumps it.
static func show_ramp(race: Node) -> void:
	var b: Boat = race.boats[0]
	var selected := -1
	var closest := 160.0 * 160.0
	for i in race.ramps.size():
		var offset := centre(race.ramps[i]) - b.pos
		if offset.dot(b.forward()) >= -8.0 and offset.length_squared() < closest:
			selected = i
			closest = offset.length_squared()
	for i in race._ramp_nodes.size():
		race._ramp_nodes[i].visible = i == selected


## The race ticks after main.gd places and shakes the city's camera for this frame.
static func guide_tick(race: Node, overlay: BoatStreaks, camera: Camera3D) -> void:
	var i := int(race.racers[0]["next"])
	if camera == null or i >= race.rings.size():
		overlay.off()
		return
	var g: Dictionary = race.rings[i]
	var openings: Array[Dictionary] = [g]
	if g.has("narrow"):
		openings.append(g["narrow"])
	var container := camera.get_viewport().get_parent() as SubViewportContainer
	var scale := float(container.stretch_shrink) if container != null and container.stretch else 1.0
	var targets: Array[Dictionary] = []
	for opening: Dictionary in openings:
		var p := centre(opening)
		var world := Vector3(p.x, race.water_y, p.y)
		targets.append({"at": camera.unproject_position(world) * scale,
				"in_front": not camera.is_position_behind(world),
				"distance": p.distance_to(race.boats[0].pos),
				"ink": race.RING_NEXT if opening == g else WEDGE_COLOUR})
	var panels: Array[Rect2] = race.hud.panel_rects().duplicate()
	var status: Rect2 = race.hud.status_rect()
	if status.has_area():
		panels.append(status)
	overlay.set_guide(targets, race.hud.safe_rect(), panels)


## Add the painted band to the gate's existing surface. Its five metres on the
## crossing plane match the scoring band, and its point faces upstream.
static func paint_wedge(st: SurfaceTool, half_width: float, side: float) -> void:
	var outer := side * (half_width - GATE_INSET)
	var inner := outer - side * WEDGE_WIDTH
	var tip := Vector3(outer, 0.18, -4.0)
	var a := Vector3(inner, 0.18, 0.45)
	var b := Vector3(outer, 0.18, 0.45)
	for point: Vector3 in ([tip, b, a] if side > 0.0 else [tip, a, b]):
		st.set_color(WEDGE_COLOUR)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(Models.FIXED, 0.0))
		st.add_vertex(point)


## Reset input and the shared display state at the grid.
static func reset(race: Node) -> void:
	race.v2_states.clear()
	for k in race.boats.size():
		race.v2_states.append(Racer.new())
		_project_progress(race, k, race.boats[k].pos)
	race.v2_states[1].narrow_route = race._rng.randf() < 0.6
	race.v2_states[3].narrow_route = true
	race.boats[1].set_mesh(race.v2_stern_normal)
	race.hud.consume_nitro_taps()
	_sync_disc(race)


## Clear interaction state carried by a hull that has just been repositioned.
static func recover(race: Node) -> void:
	var r: Racer = race.v2_states[0]
	r.was_air = false
	r.trick = false
	r.spin = 0.0
	r.pass_pending.clear()
	for other: Racer in race.v2_states:
		other.pass_pending.erase(0)


## Sample touch, keyboard and gamepad edges once per control frame.
static func input_frame(race: Node, racing: bool, started: bool, key: bool, pad: bool) -> void:
	var touch: int = race.hud.consume_nitro_taps()
	if not racing:
		return
	var r: Racer = race.v2_states[0]
	if started:
		r.taps += touch + int(key and not r.key_down) + int(pad and not r.pad_down)
	r.key_down = key
	r.pad_down = pad


## Run the new rules around the same boat movement and course events as v1.
static func step_race(race: Node, dt: float) -> void:
	var previous_place: int = race.place_now()
	begin_frame(race)
	race._step_race_boats(dt, 0.0,
			func(k: int, step: float, active: bool) -> void: before_boat(race, k, step, active),
			func(k: int, step: float) -> void: after_boat(race, k, step))
	end_frame(race, previous_place)


## At START the charge is already available. A fresh gas press within the window pays once.
static func begin_frame(race: Node) -> void:
	var r: Racer = race.v2_states[0]
	if not r.gas_judged:
		if race.clock_t > 0.25:
			r.gas_judged = true
		elif race.gas_hold and not race._gas_was:
			r.gas_judged = true
			_gain(race, 0, 25)
			race._toast_words("hud_v2_rocket")
			Access.buzz(50, 0.7)
	race._gas_was = race.gas_hold


## One equal tank per boat. A fresh air press is routed exclusively to the trick.
static func before_boat(race: Node, k: int, dt: float, active: bool) -> void:
	var r: Racer = race.v2_states[k]
	var b: Boat = race.boats[k]
	if active:
		if k == 0:
			if r.taps > 0 or (race.autopilot and r.burn <= 0.000001 and r.energy >= CHARGE
					and race.clock_t >= 7.0 and r.ramp_hint and _straight(race, 0)):
				_use_tap(race, r, b)
			r.taps = 0
			if r.burn <= 0.000001 and r.buffered:
				r.buffered = false
				_ignite(r)
		else:
			_rival_burn(race, k, dt)
		_draft(race, k, dt)
	else:
		r.burn = 0.0
		r.buffered = false
		r.tell = 0.0
		r.taps = 0
	var burning := r.burn > 0.000001
	b.boost = 1.30 if burning else 1.0
	b.surge = 1.8 if burning else 1.0
	b.turn_mult = 0.94 if burning else 1.0
	if k == 1 and active:
		_duel_rubber(race, b, r)
	if k == 0:
		_player_burn(race, burning, r.fired)
	elif k == 1:
		var stern: ArrayMesh = race.v2_stern_mesh if r.tell > 0.0 else race.v2_stern_normal
		if b._mesh.mesh != stern:
			b.set_mesh(stern)
	r.fired = false
	r.burn = maxf(0.0, r.burn - dt)


static func _use_tap(race: Node, r: Racer, b: Boat) -> void:
	if b.air:
		if not r.trick and r.flight_time >= TRICK_MARGIN and b.landing_eta() >= TRICK_MARGIN:
			r.trick = true
			r.tricks += 1
		return
	if r.burn > 0.000001:
		if r.burn <= BUFFER_TIME and r.energy >= CHARGE:
			r.buffered = true
	else:
		r.buffered = false
		_ignite(r)


static func _ignite(r: Racer) -> void:
	if r.energy >= CHARGE:
		r.energy -= CHARGE
		r.burn = BURN_TIME
		r.fired = true


static func _rival_burn(race: Node, k: int, dt: float) -> void:
	var r: Racer = race.v2_states[k]
	if r.burn > 0.000001 or r.energy < CHARGE:
		return
	if k == 1 and r.duel_started:
		if r.duel_burns < 2 and _tell(r, dt):
			r.duel_burns += 1
		return
	if not _straight(race, k) or race.clock_t < 7.0:
		r.tell = 0.0
		return
	if k != 1:
		_ignite(r)
	else:
		_tell(r, dt)


static func _straight(race: Node, k: int) -> bool:
	var b: Boat = race.boats[k]
	var g: Dictionary = race.rings[mini(int(race.racers[k]["next"]), race.rings.size() - 1)]
	var aim := fork_aim(race, k, g) if g.has("narrow") else centre(g)
	var ahead := aim - b.pos
	return not b.air and not b.braking and b.throttle > 0.8 and absf(b.steer) < 0.22 \
			and b.forward_speed() > 23.0 and ahead.length_squared() > 55.0 * 55.0 \
			and b.forward().dot(ahead.normalized()) > 0.98


static func _tell(r: Racer, dt: float) -> bool:
	if r.tell <= 0.0:
		r.tell = TELL_TIME
		return false
	r.tell -= dt
	if r.tell > 0.000001:
		return false
	r.tell = 0.0
	_ignite(r)
	return true


static func _player_burn(race: Node, burning: bool, fired: bool) -> void:
	var lit: bool = burning and (fired or not race.nitro_on)
	race.nitro_on = burning
	if lit:
		race.nitro_burns += 1
		race._play("nitro_whoosh")
		Access.buzz(65, 0.7)
		if not Access.calm:
			race._view_k = NITRO_VIEW
			race.shake = maxf(race.shake, 0.45)
	if race._flame != null:
		race._flame.visible = burning
		if burning:
			race._flame.scale.z = 0.75 + 0.35 * absf(sin(race.wave_t * 31.0))
	if race.sfx != null:
		race.sfx.set("boat_nitro", burning)
		race.sfx.set("motor_pitch", 1.15 if burning else 1.0)


static func _draft(race: Node, k: int, dt: float) -> void:
	var r: Racer = race.v2_states[k]
	if r.draft_awarded:
		return
	r.draft_time = r.draft_time + dt if race._draft_leader(k) >= 0 else 0.0
	if r.draft_time >= 0.60 - 0.000001:
		r.draft_awarded = true
		r.draft_time = 0.0
		_gain(race, k, 25)


## Resolve a regular gate or wedge for every racer, with a rising player gate tick.
static func gate(race: Node, k: int, g: Dictionary, offset: float, shortcut := false) -> void:
	var r: Racer = race.v2_states[k]
	var wedge := not g.has("narrow") and offset * float(g["in"]) >= float(g["w"]) * 0.5 - GATE_INSET - WEDGE_WIDTH
	_gain(race, k, CHARGE if shortcut else (35 if wedge else 12))
	r.clean_gates += 1
	r.draft_awarded = false
	r.draft_time = 0.0
	if k == 0:
		race._play("boat_gate_tick", 1.0 + 0.045 * mini(r.clean_gates - 1, 10))
		if shortcut:
			race._toast_words("hud_v2_shortcut")
		if wedge:
			Access.buzz(45, 0.55)


## A clip breaks the gate streak. A full miss also costs energy.
static func gate_error(race: Node, k: int, missed: bool) -> void:
	race.v2_states[k].clean_gates = 0
	if missed:
		_gain(race, k, -35)


static func _gain(race: Node, k: int, amount: int) -> void:
	var r: Racer = race.v2_states[k]
	var old := r.energy
	r.energy = clampi(old + amount, 0, CAPACITY)
	if k == 0 and (old < CHARGE and r.energy >= CHARGE or old < CAPACITY and r.energy == CAPACITY):
		race._play("boat_charge_ready")


## Track both wave and ramp flights. A trick replaces the standard ramp award
## on success. A failed trick still gets the ordinary ramp landing.
static func after_boat(race: Node, k: int, dt: float) -> void:
	var r: Racer = race.v2_states[k]
	var b: Boat = race.boats[k]
	var ramp := bool(race.racers[k]["jumping"])
	if k == 0:
		race._bump_feedback(b)
	# The legacy progress estimate plateaus halfway between samples. Project
	# around its nearest point so apparent place changes track actual travel.
	_project_progress(race, k, b.pos)
	if b.bumped > 0.0:
		r.last_bump = race.clock_t
	if b.air:
		if not r.was_air:
			r.flight_time = 0.0
			r.flight_contacts = b.wall_contacts
			r.ramp_id = int(race.racers[k]["ramp_id"]) if ramp else -1
			if k == 0 and ramp and not r.ramp_hint:
				r.ramp_hint = true
				race._toast_words("hud_v2_air_tap")
		else:
			r.flight_time += dt
		if r.trick:
			var remaining := b.landing_eta()
			r.spin = lerpf(r.spin, TAU, clampf(dt / maxf(remaining + dt, dt), 0.0, 1.0))
			b.spin_body(0.0 if Access.calm else r.spin)
	elif r.was_air:
		var clean: bool = r.trick and b.wall_contacts == r.flight_contacts \
				and b.forward().dot(b.vel.normalized()) >= cos(deg_to_rad(22.0))
		var eligible := r.ramp_id < 0 or not r.ramps_paid.has(r.ramp_id)
		if eligible and (clean or r.ramp_id >= 0):
			if r.ramp_id >= 0:
				r.ramps_paid[r.ramp_id] = true
			_gain(race, k, 50 if clean else 15)
			if k == 0:
				race._play("boat_spray")
				race._spray.burst(Vector3(b.pos.x, race.water_y + 0.2, b.pos.y), race.SPRAY_BURST)
				if clean:
					race._toast_words("hud_v2_trick")
					Access.buzz(70, 0.75)
		elif k == 0 and b.landed > 1.5:
			race._play("boat_spray")
			race._spray.burst(Vector3(b.pos.x, race.water_y + 0.2, b.pos.y), 8, 0.7)
		r.trick = false
		r.spin = 0.0
		b.spin_body(0.0)
	r.was_air = b.air


static func _project_progress(race: Node, k: int, pos: Vector2) -> void:
	var points: PackedVector2Array = race.line
	var near := clampi(int(race.racers[k]["li"]), 0, points.size() - 2)
	var nearest := INF
	var progress := 0.0
	for i in range(maxi(0, near - 1), mini(points.size() - 1, near + 2)):
		var segment := points[i + 1] - points[i]
		var lower := -3.0 if i == 0 else 0.0
		var part := clampf((pos - points[i]).dot(segment) / segment.length_squared(), lower, 1.0)
		var distance := pos.distance_squared_to(points[i] + segment * part)
		if distance < nearest:
			nearest = distance
			progress = float(i) + part
	race.racers[k]["li"] = progress


## Finish the simulation frame only after every hull has moved. Test the swept
## relative pass on the local course heading and defer payment through the clean window.
static func end_frame(race: Node, previous_place: int) -> void:
	_start_duel(race)
	var place: int = race.place_now()
	for k in race.boats.size():
		if not race.racers[k]["out"] and not race.racers[k]["finished"]:
			_passes(race, k, previous_place, place)
	_sync_disc(race)


## Positive gap means Szymek is ahead. Baked line samples are ten metres apart.
static func duel_gap(race: Node) -> float:
	return (float(race.racers[1]["li"]) - float(race.racers[0]["li"])) * 10.0


static func _duel_rubber(race: Node, b: Boat, r: Racer) -> void:
	var player_li := float(race.racers[0]["li"])
	if r.duel_started or player_li < DUEL_SETUP or player_li >= DUEL_START or race.seen.call(b.global_position):
		return
	var gap := duel_gap(race)
	var error := gap - clampf(gap, -10.0, 15.0)
	if error > 0.0:
		# Slow through the propulsion curve, even if the player lifts off.
		b.boost *= clampf(1.0 - error * 0.035, 0.25, 1.0)
	elif error < 0.0:
		b.boost *= clampf(1.0 - error * 0.025, 1.0, 1.65)
		b.surge *= clampf(1.0 - error * 0.05, 1.0, 2.0)


static func _start_duel(race: Node) -> void:
	var szymek: Racer = race.v2_states[1]
	if szymek.duel_started or float(race.racers[0]["li"]) < DUEL_START or race.racers[0]["out"]:
		return
	szymek.duel_started = true
	szymek.tell = 0.0
	szymek.energy = CAPACITY
	if race.v2_states[0].energy < CHARGE:
		_gain(race, 0, CHARGE)
	race._toast_words("hud_v2_duel")


static func duel_words(race: Node) -> Array:
	var szymek: Dictionary = race.racers[1]
	if szymek["out"]:
		return race.words("card_v2_duel_out")
	if szymek["finished"]:
		var time := float(szymek["time"]) - float(race.racers[0]["time"])
		if absf(time) < 0.005:
			return race.words("card_v2_duel_tie")
		return _duel_margin(race, "card_v2_duel_win" if time > 0.0 else "card_v2_duel_loss", absf(time))
	var finish: Dictionary = race.rings.back()
	var side := across(finish)
	var down := Vector2(-side.y, side.x)
	var left := maxf(0.0, (centre(finish) - race.boats[1].pos).dot(down))
	return _duel_margin(race, "card_v2_duel_pending", left)


static func _duel_margin(race: Node, key: String, margin: float) -> Array:
	var words: Array = race.words(key)
	return [str(words[0]) % margin, str(words[1]) % margin]


## Use actual travel on screen, including with a fixed camera.
static func camera_lead(b: Boat, camera: FollowCamera, size: float, dt: float) -> Vector3:
	var v := Vector3(b.vel.x, 0.0, b.vel.y)
	var distance := clampf(12.0 + 0.65 * v.length(), 16.0, 45.0)
	return camera.lead_step(v, float(b.spec["top"]), size, dt, Vector3.ZERO, 1.0, distance)


## The normal dead zone and focus easing lag the hull at race speed. Constrain
## the final projection when travelling up-screen, easing in through a turn.
static func frame_focus(b: Boat, tracked: Vector3, hull: Vector3, basis: Basis, size: float) -> Vector3:
	var v := Vector3(b.vel.x, 0.0, b.vel.y)
	var screen := Vector2(v.dot(basis.x), v.dot(basis.y))
	var up := screen.normalized().y
	var weight := smoothstep(0.65, 0.95, up) * smoothstep(0.3, 0.75, v.length() / float(b.spec["top"]))
	var offset := (tracked - hull).dot(basis.y)
	# Leave room for pixel snapping and the impact shake.
	var framed := clampf(offset, 0.13 * size, 0.17 * size)
	return tracked + basis.y * (framed - offset) * weight


static func _passes(race: Node, k: int, old_place: int, place: int) -> void:
	var r: Racer = race.v2_states[k]
	var b: Boat = race.boats[k]
	var i := clampi(floori(float(race.racers[k]["li"])), 0, race.line.size() - 2)
	var course: Vector2 = (race.line[i + 1] - race.line[i]).normalized()
	for j in race.boats.size():
		if j == k or race.racers[j]["out"] or race.racers[j]["finished"]:
			continue
		var o: Boat = race.boats[j]
		var other: Racer = race.v2_states[j]
		var last_bump := maxf(r.last_bump, other.last_bump)
		if r.pass_pending.has(j):
			var begun := float(r.pass_pending[j])
			if last_bump >= begun:
				r.pass_pending.erase(j)
			elif race.clock_t - begun >= PASS_CLEAN_TIME:
				r.pass_pending.erase(j)
				r.pass_paid[j] = race.clock_t
				_gain(race, k, 25)
				if k == 0:
					race._play("boat_pass_whoosh")
					Access.buzz(50, 0.60)
		var before: Vector2 = race.racers[k]["prev"] - race.racers[j]["prev"]
		var after := b.pos - o.pos
		var start := before.dot(course)
		var end := after.dot(course)
		if start >= 0.0 or end < 0.0 or b.vel.dot(course) <= 0.0 or o.vel.dot(course) <= 0.0 \
				or b.air or o.air:
			continue
		var clearance := before.lerp(after, start / (start - end)).length() - b.radius() - o.radius()
		var clean: bool = race.clock_t - last_bump > PASS_CLEAN_TIME and clearance >= 0.5
		var earns_charge: bool = clean and clearance <= 3.0 and b.speed() > 25.0 \
				and race.clock_t - float(r.pass_paid.get(j, -INF)) >= PASS_COOLDOWN
		if earns_charge:
			r.pass_pending[j] = race.clock_t
		if k == 0 and place < old_place and clearance < 15.0:
			r.place_pop = "%d→%d" % [old_place, place]
			r.place_pop_until = race.clock_t + 1.0
			if clean and not earns_charge:
				race._play("boat_pass_whoosh")
				Access.buzz(50, 0.60)
		if ((k == 0 and j == 1) or (k == 1 and j == 0)) and clearance < 15.0:
			var me: Racer = race.v2_states[0]
			if race.clock_t - me.last_szymek_line >= 4.0:
				me.last_szymek_line = race.clock_t
				race._say(1, "v2_passed" if k == 0 else "v2_passes")


static func _sync_disc(race: Node) -> void:
	var r: Racer = race.v2_states[0]
	race.hud.set_nitro(true, float(r.energy) / CAPACITY, 2, race.nitro_on)


## Place feedback reuses the status badge and draws no extra layer.
static func place_pop(race: Node, normal: String) -> String:
	var r: Racer = race.v2_states[0]
	return r.place_pop if race.clock_t < r.place_pop_until else normal
