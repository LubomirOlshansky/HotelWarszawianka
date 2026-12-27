extends RefCounted
## One controller per Cup opponent. Reads a common pre-move snapshot and writes only its own Cmd/state.

const Lines := preload("res://scripts/chair3d/bot_lines.gd")
const Rules := preload("res://scripts/chair3d/cup_rules.gd")
const Track := preload("res://scripts/chair3d/track.gd")
const Furniture := preload("res://scripts/chair3d/furniture.gd")
const FORECAST := [.25, .55, .85]
const PASS_GAP := 1.45
# Allow for lateral acceleration and the steering preview before the short tow cue expires.
const DRAFT_PASS_GAP := 2.05
const LEFT := 0
const RIGHT := 2
enum { CRUISE, OVERTAKE, DEFEND, RECOVER }
enum { ESPRESSO, REPLY_ALL, WET_FLOOR, OUT_OF_OFFICE, TAKEOVER, TRIPLE_SHOT, PRIORITY, AIRLINE, HANDSHAKE }


class Pose:
	extends RefCounted
	var s := 0.0
	var x := 0.0
	var v := 0.0
	var vx := 0.0
	var branch := 0
	var active := false
	var disrupted := false


class Snapshot:
	extends RefCounted
	var poses: Array[Pose] = []
	var tick := 0
	var time := 0.0
	var badge_until := 0.0

	func _init() -> void:
		for i in 8:
			poses.append(Pose.new())
		poses.make_read_only()

	func capture(race: RefCounted) -> void:
		tick = race.tick
		time = race.time
		badge_until = race.badge_until
		for r: RefCounted in race.riders:
			var p := poses[int(r.slot)]
			p.s = r.s
			p.x = r.x
			p.v = r.v
			p.vx = r.vx
			var s: float = race.track.wrap_s(p.s)
			p.branch = (1 if r.meeting else -1) if s >= Rules.BOARD_DOOR and s < Rules.BOARD_END else 0
			p.active = r.finish <= 0.0
			p.disrupted = r.spin > 0.0 or r.snag > 0.0 or r.deflect or r.wall > 0.0


var command: RefCounted
var state := CRUISE
var line := 1
var pass_side := 0.0
var target_slot := -1
var _slot: int
var _track: Track
var _lines: Lines
var _draw: Callable
var _level: Dictionary
var _intern: bool
var _director: bool
var _pace: float
var _variation: float
var _preference: float
var _kick_chance: float
var _slide_chance: float
var _risk: float
var _challenger: bool
var _front := -1
var _left := -1
var _right := -1
var _race_front := -1
var _race_rear := -1
var _near := PackedInt32Array()
var _obstacles: Array = []
var _scores := PackedFloat64Array([INF, INF, INF])
var _alternative := -1
var _votes := 0
var _plan_after := 0.0
var _boxed := false
var _speed_limit := INF
var _route_lap := 0
var _board := 0
var _outside := false
var _inspection_decided := false
var _inspection_coast := false
var _ramp := -1
var _pantry := -1
var _since := 0.0
var _clear_since := -1.0
var _pass_after := 0.0
var _pass_gap := PASS_GAP
var _defend_after := 0.0
var _recover_after := 0.0
var _progress_at := 0.0
var _progress := 0.0
var _launched := false
var _defend_x := 0.0
var _defence_candidate := -1
var _kick_segment := false
var _kick_ready := false
var _drift_ready := false
var _drift_release_at := -1.0
var _next_drift := 0.0
var _cluster := false
var _shallow_from := INF
var _mistake_at := -INF
var _line_error := 0.0
var _brake_error := 0.0
var _nitro_at := -INF
var _nitro_used := 0
var _extra_windows := 0
var _gas := false
var _held_item := -1
var _item_since := 0.0
var _shot_at := -INF
var _file_side := 0.0
var _file_slot := -1


func _init(slot: int, race: RefCounted, cmd: RefCounted, draw: Callable, level: Dictionary) -> void:
	_slot = slot
	_track = race.track
	_lines = Lines.get_shared()
	command = cmd
	_draw = draw
	_level = level
	_intern = race.cup_config.level == "intern"
	_director = race.cup_config.level == "director"
	var r: RefCounted = race.riders[slot]
	var profile: Array = race.PROFILES[r.id]
	_preference = profile[1]
	_kick_chance = minf(.95, profile[2] * level.kick)
	_slide_chance = minf(.95, profile[3] * level.drift)
	_risk = profile[4]
	# Include the kit and the forward impulse from normal strides in the free-running pace.
	_pace = float(race.CHAIRS[r.chair][1]) * 1.037 + (.58 if r.kit == 1 else -.23 if r.kit == 2 else 0.0) + .15
	_variation = lerpf(-level.variation, level.variation, _draw.call())
	_challenger = slot in race.candidates
	line = LEFT if r.x < 0.0 else RIGHT


static func same_branch(a: Pose, b: Pose) -> bool:
	return a.branch * b.branch != -1


func _sense(view: Snapshot, me: Pose, props: Array) -> void:
	_front = -1
	_left = -1
	_right = -1
	_race_front = -1
	_race_rear = -1
	_near.clear()
	_obstacles.clear()
	var front := 22.0
	var left := 3.25
	var right := 3.25
	var race_front := 8.01
	var race_rear := 6.01
	for i in view.poses.size():
		var p := view.poses[i]
		if i == _slot or not p.active or not same_branch(me, p):
			continue
		var d: float = _track.diff(p.s, me.s)
		var dx := p.x - me.x
		if absf(d) < 32.0:
			_near.append(i)
		if absf(dx) < 1.35:
			if d >= 0.0 and d < front:
				front = d
				_front = i
		if absf(d) < 2.0:
			if dx < -.25 and -dx < left:
				left = -dx
				_left = i
			elif dx > .25 and dx < right:
				right = dx
				_right = i
		var progress := p.s - me.s
		if progress > 1.0 and progress < race_front and absf(dx) < 1.65:
			race_front = progress
			_race_front = i
		elif progress <= -2.0 and -progress < race_rear and absf(dx) < 1.35:
			race_rear = -progress
			_race_rear = i
	for p: Furniture.Body in props:
		if p.fixed:
			continue
		var gap: float = _track.diff(p.s, me.s)
		if gap >= -4.0 and gap <= 34.0:
			_obstacles.append(p)


func _board_open(view: Snapshot, me: Pose, s: float) -> bool:
	var travel := maxf(0.0, Rules.BOARD_DOOR - s) / maxf(me.v, 1.0)
	var arrival := view.time + travel
	if arrival + .25 <= view.badge_until:
		return true
	# The inner lane covers less distance than the centreline. Reject a future opening
	# if the chair can reach the door before it begins. .70 is the course path factor's floor.
	var earliest := view.time + travel * .70
	var cycle := floori((arrival + Rules.BOARD_PHASE) / Rules.BOARD_PERIOD)
	return floori((earliest + Rules.BOARD_PHASE) / Rules.BOARD_PERIOD) == cycle and Rules.door_open(arrival, .25)


func _route_legal(id: int, lap: int, s: float, me: Pose, view: Snapshot) -> bool:
	if me.branch != 0:
		return (id == RIGHT) == (me.branch > 0)
	if s >= 201.0 and s < Rules.BOARD_DOOR:
		if id == RIGHT and not _board_open(view, me, s):
			return false
		if _board != 0:
			return (id == RIGHT) == (_board > 0)
	if s >= Rules.COPIER_FIRST - 9.0 and s < Rules.RAMP_END and _ramp != -1:
		return id == _ramp
	if s >= Rules.PANTRY_S - 15.0 and s <= Rules.PANTRY_S + Lines.PANTRY_CLEAR and _pantry != -1:
		return (id == RIGHT) == (_pantry == RIGHT)
	if lap > 1 and s >= Rules.INSPECTION_CHOICE and s <= Rules.INSPECTION_END and _inspection_decided:
		return (id == LEFT) == _outside
	return true


func _route_locked(lap: int, s: float) -> bool:
	return (s >= Rules.COPIER_FIRST - 9.0 and s < Rules.RAMP_END) \
		or (s >= Rules.PANTRY_S - 15.0 and s < Rules.BOARD_END) \
		or (lap > 1 and s >= Rules.INSPECTION_CHOICE and s <= Rules.INSPECTION_END)


func _goal(id: int, lap: int, s: float, x: float, offset := 0.0) -> float:
	var f := _lines.station(s)
	if lap == 1 and s < Rules.OPENING_END:
		return 1.05 if _slot % 2 else -1.05
	if lap == 1 and s <= Rules.OPENING_PANEL + Rules.PANEL_LEN * .5:
		var opening := -1.05 if id == LEFT or (id == 1 and x < 0.0) else 1.05
		return _lines.clamp_road(f, opening + offset)
	var goal := _lines.lane(id, lap, f)
	if offset == 0.0 or _route_locked(lap, s):
		return goal
	return _lines.clamp_road(f, goal + offset)


func _prediction(p: Pose, t: float) -> float:
	var x := clampf(p.x + p.vx * minf(t, .4), -Lines.EDGE, Lines.EDGE)
	if p.branch != 0 and _track.wrap_s(p.s + p.v * t) < Rules.BOARD_END:
		x = maxf(x, Lines.BOARD_RIGHT) if p.branch > 0 else minf(x, Lines.BOARD_LEFT)
	return x


func _traffic(id: int, lap: int, s: float, me: Pose, view: Snapshot, offset := 0.0) -> float:
	var cost := 0.0
	for t: float in FORECAST:
		var ds := me.v * t
		var goal := _goal(id, lap, s + ds, me.x, offset)
		var x := _lines.clamp_road(_lines.station(s + ds), move_toward(_prediction(me, t), goal, 5.0 * t))
		for i in _near:
			var p := view.poses[i]
			if not p.active or not same_branch(me, p):
				continue
			var dz: float = _track.diff(p.s + p.v * t, me.s + ds)
			if absf(dz) >= 1.35:
				continue
			var dx := _prediction(p, t) - x
			var d2 := dz * dz + dx * dx
			if d2 < 1.10 * 1.10:
				return INF
			if d2 < 1.35 * 1.35:
				cost += 8.0
	return cost


func _world_clear(id: int, lap: int, s: float, me: Pose, race: RefCounted, offset := 0.0) -> bool:
	for p: Furniture.Body in _obstacles:
		var gap: float = _track.diff(p.s, me.s)
		var t := clampf(gap / maxf(5.0, me.v - p.vs), 0.0, 1.1)
		gap += p.vs * t
		var cc := absf(cos(p.yaw))
		var ss := absf(sin(p.yaw))
		var depth := (p.d * cc + p.w * ss) * .5 + .55
		if gap < -depth or gap > maxf(10.0, me.v * .85) + depth:
			continue
		var goal := _goal(id, lap, s + maxf(gap, 0.0), me.x, offset)
		var x := move_toward(me.x, goal, maxf(0.0, gap) * .5)
		if absf(x - p.x - p.vx * t) < (p.w * cc + p.d * ss) * .5 + .55:
			return false
	for hz: RefCounted in race.hazards:
		var gap: float = _track.diff(hz.s, me.s)
		if hz.owner != race.riders[_slot].id and gap > 0.0 and gap < 10.0 \
				and absf(_goal(id, lap, s + gap, me.x, offset) - hz.x) < 1.35:
			return false
	return true


func _score(id: int, lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted) -> float:
	if not _route_legal(id, lap, s, me, view) or not _world_clear(id, lap, s, me, race):
		return INF
	var traffic := _traffic(id, lap, s, me, view)
	if is_inf(traffic):
		return INF
	var horizon := clampf(me.v * .9, 8.0, 18.0)
	var goal := _goal(id, lap, s + horizon, me.x)
	if lap == 1 and s >= Rules.OPENING_END and s <= Rules.OPENING_PANEL:
		goal = _goal(id, lap, Rules.OPENING_PANEL, me.x)
	var f: float = _lines.station(s + horizon)
	var score: float = absf(goal - me.x) + .65 * absf(goal - _lines.apex(f)) \
		+ .25 * absf(goal - _preference) + 1.5 * int(id != line) + traffic
	var finish: float = _track.length * 3.0 - me.s if lap == 3 else INF
	for panel: Array in Rules.PANELS:
		var d: float = _track.diff(panel[0], me.s)
		if d > 0.0 and d <= horizon and d < finish and absf(_goal(id, lap, s + d, me.x) - panel[1]) < Rules.PANEL_W * .5:
			score -= 1.1
			break
	if race.riders[_slot].item < 0:
		for tray: RefCounted in race.trays:
			var d: float = _track.diff(tray.s, me.s)
			if tray.active and d > 0.0 and d <= horizon and d < finish and absf(_goal(id, lap, s + d, me.x) - tray.x) < .9:
				score -= .6
				break
	var next := s + horizon
	var wood := id == LEFT and next >= Rules.WOOD_START and s < Rules.WOOD_END
	var ramp := id == RIGHT and next >= Rules.RAMP_START and s < Rules.RAMP_END
	var meeting := id == RIGHT and next >= Rules.BOARD_DOOR and s < Rules.BOARD_END and _board_open(view, me, s)
	var outside_pantry := id == RIGHT and s < Rules.PANTRY_S and next >= Rules.PANTRY_S - 8.0
	if _director and s >= 168.0 and s < Rules.PANTRY_S - 15.0:
		# Price the shorter inside arc as soon as it enters the preview.
		var apex := 192.0
		var bend := _track.bend(apex)
		score -= 10.0 * bend * _goal(id, lap, apex, me.x)
	return score - 2.0 * int(wood) - 3.0 * int(ramp or meeting) + 3.5 * int(outside_pantry)


func _select_line(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted) -> void:
	var best := 0
	for id in _scores.size():
		_scores[id] = _score(id, lap, s, me, view, race)
		if _scores[id] < _scores[best]:
			best = id
	_boxed = is_inf(_scores[best])
	if not _route_legal(line, lap, s, me, view):
		line = best
		if _boxed:
			for id in _scores.size():
				if _route_legal(id, lap, s, me, view):
					line = id
					break
		_plan_after = view.time + _level.plan_hold
		_votes = 0
	elif not _boxed and best != line and _scores[line] - _scores[best] >= .60:
		_votes = _votes + 1 if best == _alternative else 1
		_alternative = best
		if _votes >= 2 and view.time >= _plan_after:
			line = best
			_plan_after = view.time + _level.plan_hold
			_votes = 0
	else:
		_votes = 0


func _commit_routes(lap: int, s: float, me: Pose, view: Snapshot) -> void:
	if lap != _route_lap:
		_route_lap = lap
		_board = 0
		_ramp = -1
		_pantry = -1
		_inspection_decided = false
		_inspection_coast = false
		_nitro_used = 0
		_extra_windows = 0
	if s >= Rules.COPIER_FIRST - 9.0 and s < Rules.RAMP_END and _ramp == -1:
		_ramp = line
	if s >= Rules.PANTRY_S - 15.0 and s <= Rules.PANTRY_S + Lines.PANTRY_CLEAR and _pantry == -1:
		_pantry = line
	if s >= Rules.BOARD_CHOICE and s < Rules.BOARD_DOOR:
		if _board == 0:
			_board = 1 if line == RIGHT and _board_open(view, me, s) and me.x >= .5 else -1
		elif _board > 0 and not _board_open(view, me, s):
			_board = -1
		if _board < 0 and line == RIGHT:
			line = 1
	if lap > 1 and s >= Rules.INSPECTION_CHOICE and s <= Rules.INSPECTION_END and not _inspection_decided:
		_outside = line == LEFT and me.x <= -.5
		_inspection_decided = true
		if not _outside and line == LEFT:
			line = 1


func _pass_offset(p: Pose, lap: int, s: float, me: Pose, id: int, side: float, width: float) -> float:
	var ahead := s + maxf(3.0, me.v * .55)
	return _prediction(p, .55) + width * side - _goal(id, lap, ahead, me.x)


func _pass_requested(me: Pose, r: RefCounted, view: Snapshot) -> bool:
	if _race_front < 0 or view.time < _pass_after:
		return false
	var p := view.poses[_race_front]
	var gap := p.s - me.s
	var closing_speed := me.v - p.v
	return gap >= 1.5 and gap <= 8.0 and absf(p.x - me.x) < 1.35 \
		and (closing_speed >= .65 or r.slingshot > 0.0)


func _clear_side(p: Pose, lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted, width := PASS_GAP) -> float:
	var best := INF
	var side := 0.0
	for id in [LEFT, RIGHT]:
		var dir := -1.0 if id == LEFT else 1.0
		if (id == LEFT and _left >= 0) or (id == RIGHT and _right >= 0) or not _route_legal(id, lap, s, me, view):
			continue
		var offset := _pass_offset(p, lap, s, me, id, dir, width)
		var f := _lines.station(s + maxf(3.0, me.v * .55))
		var target := _prediction(p, .55) + width * dir
		if absf(_lines.clamp_road(f, target) - target) > .01 or not _world_clear(id, lap, s, me, race, offset):
			continue
		var score := _traffic(id, lap, s, me, view, offset) + absf(target - me.x)
		if score < best:
			best = score
			side = dir
	return side


func _start_pass(slot: int, side: float, now: float, width := PASS_GAP) -> void:
	if state == DEFEND:
		_end_defence(now)
	line = LEFT if side < 0.0 else RIGHT
	_plan_after = now + _level.plan_hold
	pass_side = side
	_pass_gap = width
	target_slot = slot
	state = OVERTAKE
	_since = now
	_clear_since = -1.0
	_boxed = false


func _end_pass(now: float, aborted: bool) -> void:
	state = CRUISE
	target_slot = -1
	pass_side = 0.0
	_votes = 0
	if aborted:
		_pass_after = now + 1.8


func _check_pass(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted, strategy: bool) -> void:
	var p := view.poses[target_slot]
	var gap := p.s - me.s
	var time := view.time - _since
	var unsafe := not p.active or not same_branch(me, p) or _route_locked(lap, s) \
		or _route_locked(lap, s + me.v * .25)
	if strategy and not unsafe:
		var offset := _pass_offset(p, lap, s, me, line, pass_side, _pass_gap)
		var f: float = _lines.station(s + maxf(3.0, me.v * .55))
		var aim := _prediction(p, .55) + _pass_gap * pass_side
		unsafe = absf(_lines.clamp_road(f, aim) - aim) > .01 or not _world_clear(line, lap, s, me, race, offset) \
			or is_inf(_traffic(line, lap, s, me, view, offset))
	if unsafe or gap > 11.0 or time >= 2.4:
		_end_pass(view.time, true)
		return
	if gap <= -1.60:
		if _clear_since < 0.0:
			_clear_since = view.time
		if time >= .55 and view.time - _clear_since >= .20:
			_end_pass(view.time, false)
	else:
		_clear_since = -1.0


func _try_defence(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted) -> bool:
	if _race_rear < 0 or view.poses[_race_rear].v - me.v < 1.0:
		_defence_candidate = -1
		return false
	if _race_rear == _defence_candidate or view.time < _defend_after or _left >= 0 or _right >= 0 or _level.defence == 0.0:
		return false
	var p := view.poses[_race_rear]
	var gap := me.s - p.s
	if gap < 2.0 or gap > 6.0 or p.v - me.v < 1.0:
		return false
	# Give up the defensive move when it would pull the chair off the inside of a bend.
	var bend: float = _track.bend(me.s + 6.0)
	if absf(bend) > .025:
		return false
	var f := _lines.station(s + me.v * .55)
	var x := me.x + (.65 if me.x >= 0.0 else -.65)
	var offset := x - _goal(line, lap, s + me.v * .55, me.x)
	if absf(_lines.clamp_road(f, x) - x) > .01 or not _world_clear(line, lap, s, me, race, offset):
		return false
	if is_inf(_traffic(line, lap, s, me, view, offset)):
		return false
	_defence_candidate = _race_rear
	if _draw.call() >= _level.defence:
		return false
	state = DEFEND
	_since = view.time
	target_slot = _race_rear
	_defend_x = x
	_boxed = false
	return true


func _end_defence(now: float) -> void:
	state = CRUISE
	target_slot = -1
	_defend_after = now + 3.5


func _check_defence(lap: int, s: float, me: Pose, view: Snapshot) -> void:
	var p := view.poses[target_slot]
	if not p.active or not same_branch(me, p) or me.s - p.s <= 1.35 \
			or view.time - _since >= .65 or _route_locked(lap, s) or _route_locked(lap, s + me.v * .4):
		_end_defence(view.time)
		return
	for rival in view.poses:
		if rival != me and rival.active and same_branch(me, rival) \
				and absf(_track.diff(rival.s, me.s)) < 1.35 and absf(rival.x - me.x) < 2.0:
			_end_defence(view.time)
			return


func _recover(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted) -> void:
	if not _launched or me.s - _progress >= .6:
		_progress = me.s
		_progress_at = view.time
	_launched = true
	var stuck := view.time - _progress_at
	if state != RECOVER and (me.disrupted or stuck >= .75):
		if state == OVERTAKE:
			_end_pass(view.time, true)
		elif state == DEFEND:
			_end_defence(view.time)
		state = RECOVER
		_clear_since = -1.0
	if state != RECOVER:
		return
	if not me.disrupted and me.v > 6.0 and absf(me.vx) < 2.0:
		if _clear_since < 0.0:
			_clear_since = view.time
		elif view.time - _clear_since >= .18:
			state = CRUISE
			_votes = 0
			return
	else:
		_clear_since = -1.0
	if stuck >= 1.25 and view.time >= _recover_after and _clear_reset(lap, s, me, view, race):
		command.recover = true
		_recover_after = view.time + 6.0
		_progress = me.s
		_progress_at = view.time


func _clear_reset(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted) -> bool:
	if _route_locked(lap, s):
		return false
	var x := -1.2 if s > 217.0 and s < 248.0 else 0.0
	for p in view.poses:
		if p != me and p.active and absf(_track.diff(p.s, me.s)) < 1.6 and absf(p.x - x) < 1.6:
			return false
	var pt: PackedFloat64Array = _track.at(s, x)
	for p: Furniture.Body in race.props:
		if absf(_track.diff(p.s, me.s)) < p.w + p.d + 1.0 and Furniture.sweep(_track, p, pt, pt, Lines.CLEARANCE) != null:
			return false
	return true


func _nearest_line(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted) -> void:
	var closest := INF
	for id in _scores.size():
		if not _route_legal(id, lap, s, me, view) or not _world_clear(id, lap, s, me, race):
			continue
		var distance := absf(me.x - _goal(id, lap, s + maxf(3.0, me.v * .4), me.x))
		if distance < closest and not is_inf(_traffic(id, lap, s, me, view)):
			line = id
			closest = distance
	_boxed = is_inf(closest)


func drive(view: Snapshot, race: RefCounted) -> void:
	var r: RefCounted = race.riders[_slot]
	var me := view.poses[_slot]
	command.recover = false
	command.item = false
	command.nitro = false
	command.sustain = false
	command.drift = false
	command.back = 0
	command.brake = false
	command.gas = false
	command.steer = 0.0
	if view.time < r.delay:
		return
	if r.item != _held_item:
		_held_item = r.item
		_item_since = view.time
	var s: float = _track.wrap_s(me.s) if me.s >= 0.0 else me.s
	var lap: int = r.lap
	var phase := view.tick + _slot
	var strategy := phase % 12 == 0
	if phase % 6 == 0:
		_sense(view, me, race.props)
	_commit_routes(lap, s, me, view)
	if not _launched:
		_plan_after = view.time + _level.plan_hold
	_recover(lap, s, me, view, race)
	var locked := (lap == 1 and s < Rules.OPENING_PANEL + Rules.PANEL_LEN * .5) \
		or _route_locked(lap, s) or _route_locked(lap, s + me.v * .55)
	var checked_pass := state == OVERTAKE
	var aligning: bool = r.lock > 0.0 and not r.lock_armed and _file_side != 0.0 and state != RECOVER and not locked
	var draft := _draft_target(r, me, view) if not locked and state == CRUISE and not aligning else -1
	if checked_pass:
		if r.draft_cue <= 0.0:
			_pass_gap = PASS_GAP
		_check_pass(lap, s, me, view, race, strategy)
	elif state == DEFEND:
		_check_defence(lap, s, me, view)
	if state == CRUISE and not checked_pass and not locked and _file_side != 0.0 and r.lock > 0.0 and r.lock_armed:
		var p := view.poses[_file_slot]
		var side := _clear_side(p, lap, s, me, view, race) if p.active and same_branch(me, p) else 0.0
		if side != 0.0:
			_start_pass(_file_slot, side, view.time)
			_file_side = 0.0
	elif r.lock <= 0.0:
		_file_side = 0.0
	if draft >= 0 and r.draft_cue > 0.0 and state == CRUISE and view.time >= _pass_after and (strategy or r.draft_lock > 1.23):
		var side := _clear_side(view.poses[draft], lap, s, me, view, race, DRAFT_PASS_GAP)
		if side != 0.0:
			_start_pass(draft, side, view.time, DRAFT_PASS_GAP)
	if strategy:
		if state == RECOVER:
			_nearest_line(lap, s, me, view, race)
		elif not checked_pass and not aligning and not (r.lock > 0.0 and _file_side != 0.0) and (state == CRUISE or state == DEFEND):
			var filed := false
			if not locked and state == CRUISE and r.item == TAKEOVER and _item_ready(r, view):
				filed = _file_takeover(lap, s, me, view, race, r)
			aligning = filed
			if not locked and not filed and draft < 0 and _pass_requested(me, r, view):
				var slot := _race_front
				var p := view.poses[slot]
				var side := _clear_side(p, lap, s, me, view, race)
				if side != 0.0:
					_start_pass(slot, side, view.time)
				else:
					_boxed = p.s - me.s < maxf(3.0, (me.v - p.v) * .60 + 1.35)
			elif state == CRUISE:
				if not filed and draft < 0 and (locked or not _try_defence(lap, s, me, view, race)):
					_select_line(lap, s, me, view, race)
	_steer(lap, s, me, view, race, r, draft, aligning, strategy)


func _steer(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted, r: RefCounted,
		draft: int, aligning: bool, strategy: bool) -> void:
	var lead := clampf(me.v * _level.preview, 3.0, 12.0)
	var goal := _goal(line, lap, s + lead, me.x)
	if lap == 1 and s < Rules.OPENING_END:
		goal = _goal(line, lap, s, me.x)
	elif lap == 1 and s < Rules.OPENING_PANEL + Rules.PANEL_LEN * .5 and s + lead > Rules.OPENING_PANEL:
		goal = _goal(line, lap, Rules.OPENING_PANEL, me.x)
	if state == OVERTAKE:
		var p := view.poses[target_slot]
		goal = _lines.clamp_road(_lines.station(s + lead), _prediction(p, .55) + _pass_gap * pass_side)
	elif state == DEFEND:
		goal = _lines.clamp_road(_lines.station(s + lead), _defend_x)
	elif aligning or draft >= 0:
		var slot: int = _file_slot if aligning else draft
		if slot >= 0:
			goal = _lines.clamp_road(_lines.station(s + lead), _prediction(view.poses[slot], .25))
	var tight := _route_locked(lap, s)
	# Maintain the approach until the rear wheels are past the route boundary.
	if tight:
		if me.branch > 0:
			goal = maxf(goal, Lines.BOARD_RIGHT + .45)
		elif me.branch < 0 or (_board < 0 and s >= Rules.BOARD_CHOICE and s < Rules.BOARD_DOOR):
			goal = minf(goal, Lines.BOARD_LEFT - .60)
		if lap > 1 and _inspection_decided and _outside and s >= Rules.INSPECTION_COAST:
			goal = minf(goal, Lines.INSPECTION_OUTSIDE - .35)
	var inspection := lap > 1 and s >= Rules.INSPECTION_COAST and s <= Rules.INSPECTION_END
	if inspection and (not _outside or me.x > Lines.INSPECTION_OUTSIDE):
		_inspection_coast = true
	var coasting := inspection and _inspection_coast
	var blocked := false
	if _front >= 0:
		var p := view.poses[_front]
		var d: float = _track.diff(p.s, me.s)
		var close := me.v - p.v
		if p.active and same_branch(me, p) and d >= 0.0 and d < maxf(2.0, close * .45 + 1.1) \
				and absf(_prediction(p, .25) - move_toward(me.x, goal, 1.25)) < 1.10:
			blocked = true
	var boxed := _boxed and state != RECOVER and _front >= 0
	var curv := absf(_track.bend(s))
	var mistake_safe := state == CRUISE and not aligning and draft < 0 and not boxed and not blocked \
		and not _route_locked(lap, s - 5.0) and not _route_locked(lap, s + lead)
	_sample_corner(curv, me, view, mistake_safe)
	var mistake: bool = mistake_safe and view.time < _mistake_at + _level.mistake_duration and _mistake_clear(me, view)
	if mistake:
		goal = _lines.clamp_road(_lines.station(s + lead), goal + _line_error)
	goal = _safe_goal(lap, s, me, goal)
	var turn := clampf(.62 * (goal - me.x - .25 * me.vx) + 4.6 * _track.bend(s + lead), -1.0, 1.0)
	command.steer = floor(turn * 127.0 + .5) / 127.0 if r.snag <= 0.0 else -.62 * r.snag_dir
	var safe: bool = not coasting and not blocked and not command.recover
	var clear: bool = safe and is_inf(_speed_limit) and state != RECOVER and not aligning
	var station: float = _lines.station(s)
	_technique(lap, s, curv, station, me, view, race, r, clear)
	var bend_target := _bend_target(r)
	var target := _speed_target(s, curv, turn, me, r)
	var brake: bool = _needs_brake(me.v, target, 0.0) if not is_inf(_speed_limit) or state == RECOVER else false
	var distance := 0.0 if curv > .034 else _lines.bend_ahead(station)
	if mistake:
		distance += _brake_error
	var approach := maxf(0.0, (me.v * me.v - bend_target * bend_target) / 36.0)
	var lift := me.v > bend_target + .30 and distance < approach
	brake = brake or _needs_brake(me.v, bend_target, distance)
	if blocked and _front >= 0:
		var front := view.poses[_front]
		brake = brake or _needs_brake(me.v, maxf(0.0, front.v), maxf(0.0, _track.diff(front.s, me.s) - 1.1))
	if aligning or (draft >= 0 and state == CRUISE):
		var slot: int = _file_slot if aligning else draft
		if slot >= 0:
			var front := view.poses[slot]
			var gap := front.s - me.s
			target = minf(target, maxf(0.0, front.v + (gap - 3.5) * 1.4))
			brake = brake or _needs_brake(me.v, target, maxf(0.0, gap - 2.0))
	command.brake = not coasting and me.v > 0.0 and brake
	_gas = safe and not command.brake and not lift and me.v < target + (.30 if _gas else -.30)
	command.gas = _gas
	if command.brake:
		command.back = 0
		command.drift = false
	_nitro(lap, s, me, view, race, r, strategy, safe and not aligning and not command.brake and state != RECOVER)
	if strategy and not aligning and not command.recover and _item_ready(r, view):
		_documents(lap, s, curv, me, view, race, r, safe and state != RECOVER)


func _bend_target(r: RefCounted) -> float:
	var target: float = _level.drift_bend if command.drift or r.drifting else _level.bend
	return maxf(target, _level.boost_bend) if r.boost > 0.0 or r.nitro_time > 0.0 else target


func _speed_target(s: float, curv: float, turn: float, me: Pose, r: RefCounted) -> float:
	var target: float
	if state == RECOVER:
		target = 10.0
	elif curv > .034:
		target = _bend_target(r)
	elif r.boost > 0.0 or r.nitro_time > 0.0:
		target = _level.boost
	else:
		var wood := s >= Rules.WOOD_START and s < Rules.WOOD_END and me.x < Rules.WOOD_EDGE
		var surface := 1.1 if wood else (-.95 if s >= 55.0 and s < 132.0 else 0.0)
		var pace := _pace + surface + 1.35 * int(r.meeting) - absf(turn) * .65
		var kick := (3.895 if r.id == 4 else 4.1) if command.back == 1 else 0.0
		target = minf(_level.free + _variation, pace + .35) + kick
	return minf(target, _speed_limit)


static func _needs_brake(speed: float, target: float, distance: float) -> bool:
	return speed > target + 2.0 and (speed * speed - target * target) / 36.0 > distance + 1.0


func _sample_corner(curv: float, me: Pose, view: Snapshot, safe: bool) -> void:
	if curv < .025:
		_shallow_from = minf(_shallow_from, me.s)
		if me.s - _shallow_from >= 12.0:
			_cluster = false
	else:
		_shallow_from = INF
	if curv <= .034 or _cluster:
		return
	_cluster = true
	_drift_ready = _draw.call() < _slide_chance
	if not safe or view.time < _mistake_at + 3.0 or not _mistake_clear(me, view) or _draw.call() >= _level.mistake:
		return
	_mistake_at = view.time
	var error := 2.0 * float(_draw.call()) - 1.0
	var brake: bool = _draw.call() < _risk
	_line_error = 0.0 if brake else error * _level.lateral_error
	_brake_error = error * _level.brake_error if brake else 0.0


func _mistake_clear(me: Pose, view: Snapshot) -> bool:
	for i in _near:
		var p := view.poses[i]
		if p.active and same_branch(me, p) and absf(_track.diff(p.s, me.s)) < 6.0 and absf(p.x - me.x) < 2.0:
			return false
	return true


func _technique(lap: int, s: float, curv: float, station: float, me: Pose, view: Snapshot, race: RefCounted, r: RefCounted, safe: bool) -> void:
	var straight: bool = _lines.straight(station)
	if straight != _kick_segment:
		_kick_segment = straight
		_kick_ready = straight and _draw.call() < _kick_chance
	if not r.drifting:
		_drift_release_at = -1.0
	if not safe or r.impact > 0.0 or r.spin > 0.0 or r.wall > 0.0 or r.snag > 0.0:
		return
	if r.airborne:
		command.drift = r.drifting and (r.vy >= 0.0 or r.y >= .56)
		return
	if r.kick:
		command.back = int(straight and r.kick_age < 1.12 and (r.kick_age < .48 or not r.ready_spin))
	elif r.drifting:
		if curv < .017 and (r.charge >= .36 or absf(_track.bend(s + 4.0)) < .023):
			return
		if r.charge >= _level.release_charge and _drift_release_at < 0.0:
			_drift_release_at = view.time
		command.drift = _drift_release_at < 0.0 or absf(me.vx) >= 5.4 \
			or (_director and not r.perfect and view.time - _drift_release_at < .18)
	elif not r.drift_held and _kick_ready and me.v >= 8.0 and r.kick_lock <= 0.0 and absf(command.steer) < .23 \
			and _front < 0 and _world_clear(line, lap, s, me, race) and _kick_line_clear(lap, s, me.x):
		command.back = 1
		_kick_ready = false
	elif not r.drift_held and _cluster and (_drift_ready or _director) \
			and view.time >= _next_drift and maxf(curv, absf(_track.bend(s + 4.0))) > .034 \
			and me.v > 7.0 and (absf(command.steer) > .15 or _director):
		command.drift = true
		_next_drift = view.time + .75
		_drift_ready = false


func _safe_goal(lap: int, s: float, me: Pose, goal: float) -> float:
	# Aim through an approaching crossing until the chair actually clears it.
	_speed_limit = INF
	var projected := me.x + me.vx * .18
	if s >= Rules.COPIER_FIRST - 10.0 and s < Rules.COPIER_FIRST:
		var left := line == LEFT and lap == 1
		goal = minf(goal, Lines.COPIER_LEFT) if left else maxf(goal, Lines.COPIER_RIGHT)
		var side := -1.0 if left else 1.0
		if side * (projected - Rules.COPIER_FIRST_X) < 1.40:
			_speed_limit = 7.5 if s >= Rules.COPIER_FIRST - 5.0 else 12.5
	elif lap > 1 and s >= Rules.COPIER_FIRST and s < Rules.COPIER_SECOND:
		goal = maxf(goal, Lines.COPIER_SECOND_RIGHT)
		if projected < Rules.COPIER_SECOND_X + 1.40:
			_speed_limit = 7.5
	if line == RIGHT and s >= Rules.COPIER_FIRST + 1.0 and s < Rules.RAMP_END:
		goal = Lines.RAMP_LANE
	if s >= Rules.PANTRY_S - 15.0 and s <= Rules.PANTRY_S + Lines.PANTRY_CLEAR:
		var side := 1.0 if line == RIGHT else -1.0
		var clearance := Lines.PANTRY_CLEAR + .30
		var gap := Rules.PANTRY_S - s
		var crossing_x := projected
		var required := 2.35
		if _director:
			# Set up the crossing early and allow the line to unwind around the circular hazard.
			crossing_x = me.x + me.vx * clampf(gap / maxf(10.0, me.v), 0.0, .25)
			var past := minf(gap, 0.0)
			required = sqrt(maxf(0.0, required * required - past * past))
			clearance = lerpf(clearance + .45, clearance, clampf((s - 193.0) / 5.0, 0.0, 1.0))
		goal = Rules.PANTRY_X + side * maxf(clearance, side * (goal - Rules.PANTRY_X))
		if gap <= 5.0 and side * (crossing_x - Rules.PANTRY_X) < required:
			_speed_limit = minf(_speed_limit, 11.0)
	if s >= Rules.BOARD_DOOR - 4.0 and s < Rules.BOARD_DOOR:
		if (_board < 0 and projected > Lines.BOARD_LEFT) or (_board > 0 and projected < Lines.BOARD_RIGHT):
			_speed_limit = minf(_speed_limit, 7.5)

	var near_f := _lines.station(s + clampf(me.v * .26, 1.0, 5.0))
	var inside := _lines.clamp_road(near_f, projected, .25)
	if absf(inside - projected) > .10:
		goal = _lines.clamp_road(near_f, goal, .55)
		_speed_limit = minf(_speed_limit, 7.5)
	return goal



func _kick_line_clear(lap: int, s: float, x: float) -> bool:
	for d in [4.0, 8.0, 12.0]:
		if _route_locked(lap, s + d) or absf(_goal(line, lap, s + d, x) - x) > .85:
			return false
	return true


func _path_x(lap: int, s: float, d: float, me: Pose) -> float:
	return move_toward(me.x, _goal(line, lap, s + d, me.x), maxf(d, 0.0) * .35)


func _boost_clear(lap: int, s: float, distance: float, me: Pose, view: Snapshot, race: RefCounted) -> bool:
	var end := s + distance
	if s < Rules.BOARD_DOOR and end >= Rules.BOARD_DOOR and line == RIGHT and not _board_open(view, me, s):
		return false
	# An inspection approach may carry existing boost into the coast. The coast
	# itself still suppresses throttle, drift, brake and new activations.
	for d in range(0, ceili(distance) + 1, 2):
		var x := _path_x(lap, s, d, me)
		if absf(_lines.clamp_road(_lines.station(s + d), x, .20) - x) > .01:
			return false
		if absf(s + d - Rules.PANTRY_S) < 2.5 and absf(x - Rules.PANTRY_X) < 2.65:
			return false
		if (absf(s + d - Rules.COPIER_FIRST) < 1.0 and absf(x - Rules.COPIER_FIRST_X) < 1.4) \
				or (lap > 1 and absf(s + d - Rules.COPIER_SECOND) < 1.0 and absf(x - Rules.COPIER_SECOND_X) < 1.4):
			return false
	var speed := maxf(10.0, me.v + 3.0)
	for i in _near:
		var p := view.poses[i]
		if not p.active or not same_branch(me, p):
			continue
		var gap := _track.diff(p.s, me.s)
		if gap < -1.35 or gap > distance + 1.35:
			continue
		var t := maxf(gap, 0.0) / speed
		var path := _path_x(lap, s, gap, me)
		if _director and state == OVERTAKE:
			# With the pass already committed, check where the chairs can converge.
			t = clampf(gap / maxf(3.0, speed - p.v), 0.0, distance / speed)
			var target := view.poses[target_slot]
			var station := _lines.station(s + speed * t)
			var side := _lines.clamp_road(station, _prediction(target, t) + _pass_gap * pass_side)
			path = move_toward(me.x, side, 5.0 * t)
		if absf(_prediction(p, t) - path) < 1.35:
			return false
	for p: Furniture.Body in _obstacles:
		var gap := _track.diff(p.s, me.s)
		var reach := (p.w + p.d) * .5 + .55
		var t := maxf(0.0, gap) / speed
		gap += p.vs * t
		if gap >= -reach and gap <= distance + reach \
				and absf(_path_x(lap, s, gap, me) - p.x - p.vx * t) < reach:
			return false
	if _hazard_eta(lap, s, me, race, 0.0, distance / speed, speed) < INF:
		return false
	return true


func _nitro(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted, r: RefCounted, strategy: bool, safe: bool) -> void:
	var steer_limit := .37 if _director else .30
	if not safe or me.v <= 10.0 or absf(command.steer) >= steer_limit or r.nitro < 1.0 \
			or r.spin > 0.0 or r.wall > 0.0 or r.impact > 0.0:
		return
	if r.nitro_time > 0.0:
		command.sustain = _level.double and r.nitro_gate > 0.0 and view.time < _nitro_at + .38 \
			and _boost_clear(lap, s, 30.0, me, view, race)
		return
	var cooldown := 1.55 if _director else 1.8
	if not strategy or view.time < _nitro_at + cooldown:
		return
	var window := 0
	if _challenger:
		if s >= 65.0 and s <= 87.0:
			window = 1
		elif s >= 245.0 and s <= 266.0:
			window = 2
	var extra := window != 0 and (_extra_windows & window) == 0
	var boost_left := .24 if _director else .38
	if not extra and (_nitro_used >= _level.nitro or (r.boost > boost_left and r.nitro < 1.95)):
		return
	if not _boost_clear(lap, s, 18.0, me, view, race):
		return
	command.nitro = true
	command.sustain = not extra and _level.double and r.nitro >= 2.0 and _boost_clear(lap, s, 30.0, me, view, race)
	_nitro_at = view.time
	if extra:
		_extra_windows |= window
	else:
		_nitro_used += 1


func _draft_target(r: RefCounted, me: Pose, view: Snapshot) -> int:
	if r.lock > 0.0 or me.v < 10.0 or r.impact > 0.0:
		return -1
	if r.draft_cue > 0.0 and r.tail >= 0:
		var p := view.poses[int(r.tail)]
		if p.active and same_branch(me, p) and p.s > me.s and p.s - me.s < 7.0:
			return r.tail
	if r.draft_lock > 0.0 or _race_front < 0:
		return -1
	var p := view.poses[_race_front]
	var gap := p.s - me.s
	var closing_speed := me.v - p.v
	if p.active and not p.disrupted and same_branch(me, p) and gap > 2.0 and gap < 7.5 \
			and absf(_prediction(p, .25) - me.x) < 1.35 and closing_speed < 3.0 \
			and gap - maxf(0.0, closing_speed) * maxf(.15, (.54 - r.draft) * .5) > 1.7:
		return _race_front
	return -1


func _item_ready(r: RefCounted, view: Snapshot) -> bool:
	if r.item < 0 or r.charges <= 0 or r.item_wait > 0.0 or r.cool > 0.0 or view.time - _item_since < _level.reaction:
		return false
	var offensive: bool = r.item == REPLY_ALL or r.item == WET_FLOOR or r.item == TAKEOVER
	return not (offensive and _intern and r.lap == 3 and r.s >= 3.0 * _track.length - 35.0)


func _file_takeover(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted, r: RefCounted) -> bool:
	if r.lock > 0.0 or r.impact > 0.0:
		return false
	var target: RefCounted = race.opponent(r)
	if target == null or target.shield > 0.0:
		return false
	var p := view.poses[int(target.slot)]
	var gap := p.s - me.s
	if not same_branch(me, p) or gap < 2.0 or gap > 6.5 or absf(p.x - me.x) >= 1.05 \
			or gap - (me.v - p.v) * .12 <= 1.1 or absf(_prediction(p, .12) - _prediction(me, .12)) >= 1.15:
		return false
	var side := _clear_side(p, lap, s, me, view, race)
	if side == 0.0:
		return false
	command.item = true
	_file_side = side
	_file_slot = target.slot
	_boxed = false
	return true


func _documents(lap: int, s: float, curv: float, me: Pose, view: Snapshot, race: RefCounted, r: RefCounted, safe: bool) -> void:
	match r.item:
		ESPRESSO:
			command.item = safe and curv < .035 and r.boost < .35 and _boost_clear(lap, s, 20.0, me, view, race)
		REPLY_ALL, WET_FLOOR:
			command.item = _pursuer(r.item == REPLY_ALL, me, view)
		OUT_OF_OFFICE:
			command.item = r.lock_alert > 0.0 or (r.shield <= 0.0 and view.time - _item_since >= 2.5) \
				or _hazard_eta(lap, s, me, race, 0.0, .65, me.v) < INF
		TRIPLE_SHOT:
			command.item = safe and view.time >= _shot_at + .62 and (_director or _shot_bend_clear(s)) \
				and _boost_clear(lap, s, 14.0, me, view, race)
			if command.item:
				_shot_at = view.time
		PRIORITY:
			var gap := Rules.BOARD_DOOR - s
			var eta := gap / maxf(1.0, me.v)
			var arrival := view.time + eta
			command.item = safe and eta >= .25 and eta <= 2.75 and not Rules.door_open(arrival) \
				and arrival >= view.badge_until and _board >= 0 \
				and (_pantry < 0 or _pantry == RIGHT or s > Rules.PANTRY_S + Lines.PANTRY_CLEAR) \
				and move_toward(_prediction(me, .25), Lines.BOARD_RIGHT, 5.0 * eta) >= Lines.BOARD_RIGHT \
				and _world_clear(RIGHT, lap, s, me, race) and not is_inf(_traffic(RIGHT, lap, s, me, view))
			if command.item:
				_board = 1
				line = RIGHT
				_plan_after = view.time + _level.plan_hold
		AIRLINE:
			command.item = not r.airborne and not r.ramp \
				and (_paper_soon(lap, s, me) or _hazard_eta(lap, s, me, race, .24, .43, me.v) < INF)
		HANDSHAKE:
			if safe and state == OVERTAKE:
				var p := view.poses[target_slot]
				var gap := p.s - me.s
				command.item = gap >= 1.5 and gap <= 6.0 and (me.v - p.v) * 4.0 > gap + 1.3


func _shot_bend_clear(s: float) -> bool:
	for d in range(0, 15, 2):
		if absf(_track.bend(s + d)) >= .055:
			return false
	return true


func _pursuer(mail: bool, me: Pose, view: Snapshot) -> bool:
	for i in _near:
		var p := view.poses[i]
		var gap := me.s - p.s
		if not p.active or not same_branch(me, p) or gap < (3.0 if mail else 2.0) or gap > (15.0 if mail else 12.0):
			continue
		var t := (gap - 1.25) / maxf(.1, p.v + (7.0 if mail else 0.0))
		if mail and t < 1.65:
			var reach := .44 + 3.35 * t
			var dx := _prediction(p, t) - me.x
			var wing := clampf(roundf(dx / reach), -1.0, 1.0)
			var aim := me.x + wing * reach
			if absf(aim) <= Track.EDGE + .3 and absf(_prediction(p, t) - aim) <= .65:
				return true
		elif not mail and t < 5.25 and absf(_prediction(p, t) - me.x) <= 1.05:
			return true
	return false


func _hazard_eta(lap: int, s: float, me: Pose, race: RefCounted, from: float, until: float, speed: float) -> float:
	var eta := INF
	for hz: RefCounted in race.hazards:
		if hz.owner == race.riders[_slot].id:
			continue
		var v := speed + (7.0 if hz.mail else 0.0)
		if v <= 0.0:
			continue
		var gap: float = _track.diff(hz.s, me.s)
		var t := gap / v
		if t < from or t > until or t >= hz.life:
			continue
		var x: float = hz.x + (hz.wing * 3.35 * t if hz.mail else 0.0)
		if absf(x) <= Track.EDGE + .3 and absf(x - _path_x(lap, s, speed * t, me)) <= (.65 if hz.mail else 1.27):
			eta = minf(t, eta)
	return eta


func _paper_soon(lap: int, s: float, me: Pose) -> bool:
	if me.v <= 0.0:
		return false
	var first := s < Rules.COPIER_FIRST
	if not first and lap == 1:
		return false
	var d := (Rules.COPIER_FIRST if first else Rules.COPIER_SECOND) - s
	var t := d / me.v
	var center := Rules.COPIER_FIRST_X if first else Rules.COPIER_SECOND_X
	return t >= .24 and t <= .43 and absf(_path_x(lap, s, d, me) - center) < 1.1
