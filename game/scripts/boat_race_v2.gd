class_name BoatRaceV2
extends RefCounted
## Flagged Szprotka rules. BoatRace owns the course, activity lifecycle and shared simulation.
## This script owns v2 input, charge, race handling, passes, tricks and their feedback.

const Boat := preload("res://scripts/boat.gd")
const Models := preload("res://scripts/models.gd")
const Access := preload("res://scripts/access.gd")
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


## Remove the optional legacy gold hoops and line up Szymek abreast of the player.
static func configure_course(race: Node) -> void:
	race.rings = race.rings.filter(func(g: Dictionary) -> bool: return not bool(g["gold"]))
	var p := Vector2(float(race.grid[0][0]), float(race.grid[0][1]))
	var o := Vector2(float(race.grid[1][0]), float(race.grid[1][1]))
	var f: Vector2 = race.flow_dir.normalized()
	o -= f * (o - p).dot(f)
	race.grid[1] = [o.x, o.y]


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
			if r.taps > 0:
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
	var b: Boat = race.boats[k]
	if r.burn > 0.000001 or r.energy < CHARGE:
		return
	var g: Dictionary = race.rings[mini(int(race.racers[k]["next"]), race.rings.size() - 1)]
	var ahead := Vector2(float(g["x"]), float(g["z"])) - b.pos
	var straight := not b.air and not b.braking and b.throttle > 0.8 and absf(b.steer) < 0.22 \
			and b.forward_speed() > 23.0 and ahead.length_squared() > 55.0 * 55.0 \
			and b.forward().dot(ahead.normalized()) > 0.98
	if not straight or race.clock_t < 7.0:
		r.tell = 0.0
		return
	if k != 1:
		_ignite(r)
	elif r.tell <= 0.0:
		r.tell = TELL_TIME
	else:
		r.tell = maxf(0.0, r.tell - dt)
		if r.tell <= 0.000001:
			r.tell = 0.0
			_ignite(r)


static func _player_burn(race: Node, burning: bool, fired: bool) -> void:
	var lit: bool = burning and (fired or not race.nitro_on)
	race.nitro_on = burning
	if lit:
		race.nitro_burns += 1
		race._play("nitro_whoosh")
		Access.buzz(65, 0.7)
		if not Access.calm:
			race._view_k = race.NITRO_VIEW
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
static func gate(race: Node, k: int, g: Dictionary, across: float) -> void:
	var r: Racer = race.v2_states[k]
	var wedge := across * float(g["in"]) >= float(g["w"]) * 0.5 - GATE_INSET - WEDGE_WIDTH
	_gain(race, k, 35 if wedge else 12)
	r.clean_gates += 1
	r.draft_awarded = false
	r.draft_time = 0.0
	if k == 0:
		race._play("boat_gate_tick", 1.0 + 0.045 * mini(r.clean_gates - 1, 10))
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
	var place: int = race.place_now()
	for k in race.boats.size():
		if not race.racers[k]["out"] and not race.racers[k]["finished"]:
			_passes(race, k, previous_place, place)
	_sync_disc(race)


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
