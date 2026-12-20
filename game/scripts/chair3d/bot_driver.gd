extends RefCounted
## One controller per Cup opponent. Reads a common pre-move snapshot and writes only its own Cmd/state.

const Lines := preload("res://scripts/chair3d/bot_lines.gd")
const Rules := preload("res://scripts/chair3d/cup_rules.gd")
const Track := preload("res://scripts/chair3d/track.gd")
const Furniture := preload("res://scripts/chair3d/furniture.gd")
const FORECAST := [.25, .55, .85]
const LEFT := 0
const RIGHT := 2
enum { CRUISE, OVERTAKE, DEFEND, RECOVER }


class Pose:
	extends RefCounted
	var s := 0.0
	var x := 0.0
	var v := 0.0
	var vx := 0.0
	var branch := 0
	var active := false
	var protected_target := false
	var disrupted := false
	var tow := false
	var locked := false
	var warned := false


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
			p.protected_target = r.rehired > 0.0 or r.terminated > 0.0
			p.disrupted = r.spin > 0.0 or r.snag > 0.0 or r.deflect or r.wall > 0.0
			p.tow = r.draft_cue > 0.0 or r.slingshot > 0.0
			p.locked = r.lock_armed and r.lock > 0.0
			p.warned = r.lock_alert > 0.0


var command: RefCounted
var state := CRUISE
var line := 1
var pass_side := 0.0
var target_slot := -1
var _slot: int
var _track: Track
var _lines: Lines
var _draw: Callable
var _preference: float
var _kick_chance: float
var _slide_chance: float
var _risk: float
var _challenger: bool
var _front := -1
var _rear := -1
var _left := -1
var _right := -1
var _attack := -1
var _race_front := -1
var _race_rear := -1
var _near := PackedInt32Array()
var _obstacles: Array = []
var _scores := PackedFloat64Array([INF, INF, INF])
var _alternative := -1
var _votes := 0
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
var _defend_after := 0.0
var _recover_after := 0.0
var _progress_at := 0.0
var _progress := 0.0
var _launched := false
var _defend_x := 0.0
var _technique := 0
var _technique_until := 0.0
var _was_straight := false


func _init(slot: int, race: RefCounted, cmd: RefCounted, draw: Callable) -> void:
	_slot = slot
	_track = race.track
	_lines = Lines.get_shared()
	command = cmd
	_draw = draw
	var r: RefCounted = race.riders[slot]
	var profile: Array = race.PROFILES[r.id]
	_preference = profile[1]
	_kick_chance = profile[2] * .83
	_slide_chance = profile[3] * .54
	_risk = profile[4]
	_challenger = slot in race.candidates
	line = LEFT if r.x < 0.0 else RIGHT


static func same_branch(a: Pose, b: Pose) -> bool:
	return a.branch * b.branch != -1


func _sense(view: Snapshot, me: Pose, props: Array) -> void:
	_front = -1
	_rear = -1
	_left = -1
	_right = -1
	_attack = -1
	_race_front = -1
	_race_rear = -1
	_near.clear()
	_obstacles.clear()
	var front := 22.0
	var rear := 18.0
	var left := 3.25
	var right := 3.25
	var attack := 26.0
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
			elif d < 0.0 and -d < rear:
				rear = -d
				_rear = i
		if absf(d) < 2.0:
			if dx < -.25 and -dx < left:
				left = -dx
				_left = i
			elif dx > .25 and dx < right:
				right = dx
				_right = i
		var progress := p.s - me.s
		if progress > .1 and progress < attack and absf(dx) < 4.4 and not p.protected_target:
			attack = progress
			_attack = i
		if absf(dx) < 1.35:
			if progress >= 1.5 and progress < race_front:
				race_front = progress
				_race_front = i
			elif progress <= -2.0 and -progress < race_rear:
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
	var wood := next >= Rules.WOOD_START and next < Rules.WOOD_END and goal < Rules.WOOD_EDGE
	var ramp := id == RIGHT and next >= Rules.RAMP_START and s < Rules.RAMP_END
	var meeting := id == RIGHT and next >= Rules.BOARD_DOOR and s < Rules.BOARD_END and _board_open(view, me, s)
	return score - .9 * int(wood or ramp or meeting)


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
		_votes = 0
	elif not _boxed and best != line and _scores[line] - _scores[best] >= .60:
		_votes = _votes + 1 if best == _alternative else 1
		_alternative = best
		if _votes >= 2:
			line = best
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


func _pass_offset(p: Pose, lap: int, s: float, me: Pose, id: int, side: float) -> float:
	var ahead := s + maxf(3.0, me.v * .55)
	return _prediction(p, .55) + 1.45 * side - _goal(id, lap, ahead, me.x)


func _pass_requested(me: Pose, view: Snapshot) -> bool:
	if _race_front < 0 or view.time < _pass_after:
		return false
	var p := view.poses[_race_front]
	var gap := p.s - me.s
	return gap >= 1.5 and gap <= 8.0 and (me.v - p.v >= .65 or me.tow or me.locked)


func _try_pass(lap: int, s: float, me: Pose, view: Snapshot, race: RefCounted) -> void:
	var p := view.poses[_race_front]
	var best := INF
	var choice := -1
	var side := 0.0
	for id in [LEFT, RIGHT]:
		var dir := -1.0 if id == LEFT else 1.0
		if (id == LEFT and _left >= 0) or (id == RIGHT and _right >= 0) or not _route_legal(id, lap, s, me, view):
			continue
		var offset := _pass_offset(p, lap, s, me, id, dir)
		var f := _lines.station(s + maxf(3.0, me.v * .55))
		var target := _prediction(p, .55) + 1.45 * dir
		if absf(_lines.clamp_road(f, target) - target) > .01 or not _world_clear(id, lap, s, me, race, offset):
			continue
		var score := _traffic(id, lap, s, me, view, offset) + absf(target - me.x)
		if score < best:
			best = score
			choice = id
			side = dir
	if choice < 0:
		# Hold our lane. Give the front chair space as the closing gap shrinks.
		_boxed = p.s - me.s < maxf(3.0, (me.v - p.v) * .60 + 1.35)
		return
	if state == DEFEND:
		_end_defence(view.time)
	line = choice
	pass_side = side
	target_slot = _race_front
	state = OVERTAKE
	_since = view.time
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
		var offset := _pass_offset(p, lap, s, me, line, pass_side)
		var f: float = _lines.station(s + maxf(3.0, me.v * .55))
		var aim := _prediction(p, .55) + 1.45 * pass_side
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
	if _race_rear < 0 or view.time < _defend_after or _left >= 0 or _right >= 0:
		return false
	var p := view.poses[_race_rear]
	var gap := me.s - p.s
	if gap < 2.0 or gap > 6.0 or p.v - me.v < 1.0:
		return false
	# Outside of the upcoming bend. On a straight choose away from centre.
	var bend: float = _track.bend(me.s + 6.0)
	var side := -signf(bend) if absf(bend) > .025 else (1.0 if me.x >= 0.0 else -1.0)
	var x := me.x + .65 * side
	var offset := x - _goal(line, lap, s + me.v * .55, me.x)
	var f := _lines.station(s + me.v * .55)
	if absf(_lines.clamp_road(f, x) - x) > .01 or not _world_clear(line, lap, s, me, race, offset):
		return false
	if is_inf(_traffic(line, lap, s, me, view, offset)):
		return true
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
		elif view.time - _clear_since >= .35:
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
	command.drift = false
	command.back = 0
	command.brake = false
	command.gas = false
	command.steer = 0.0
	if view.time < r.delay:
		return
	var s: float = _track.wrap_s(me.s) if me.s >= 0.0 else me.s
	var lap: int = r.lap
	var phase := view.tick + _slot
	var strategy := phase % 12 == 0
	if phase % 6 == 0:
		_sense(view, me, race.props)
	_commit_routes(lap, s, me, view)
	_recover(lap, s, me, view, race)
	var checked_pass := state == OVERTAKE
	if checked_pass:
		_check_pass(lap, s, me, view, race, strategy)
	elif state == DEFEND:
		_check_defence(lap, s, me, view)
	if strategy:
		if state == RECOVER:
			_nearest_line(lap, s, me, view, race)
		elif not checked_pass and (state == CRUISE or state == DEFEND):
			var locked := (lap == 1 and s < Rules.OPENING_PANEL + Rules.PANEL_LEN * .5) \
				or _route_locked(lap, s) or _route_locked(lap, s + me.v * .55)
			if not locked and _pass_requested(me, view):
				_try_pass(lap, s, me, view, race)
			elif state == CRUISE:
				var checked_defence := not locked and _try_defence(lap, s, me, view, race)
				if not checked_defence:
					_select_line(lap, s, me, view, race)
		var straight: bool = _lines.straight(_lines.station(s))
		if view.time >= _technique_until or straight != _was_straight:
			_technique_until = view.time + .86 + .94 * _draw.call()
			_technique = (1 if _draw.call() < _kick_chance else 0) if straight else (2 if _draw.call() < _slide_chance else 0)
			_was_straight = straight
	_steer(lap, s, me, view, r)


func _steer(lap: int, s: float, me: Pose, view: Snapshot, r: RefCounted) -> void:
	var lead := maxf(2.5, me.v * .40)
	var goal := _goal(line, lap, s + lead, me.x)
	if lap == 1 and s < Rules.OPENING_END:
		goal = _goal(line, lap, s, me.x)
	elif lap == 1 and s < Rules.OPENING_PANEL + Rules.PANEL_LEN * .5 and s + lead > Rules.OPENING_PANEL:
		goal = _goal(line, lap, Rules.OPENING_PANEL, me.x)
	if state == OVERTAKE:
		var p := view.poses[target_slot]
		goal = _lines.clamp_road(_lines.station(s + lead), _prediction(p, .55) + 1.45 * pass_side)
	elif state == DEFEND:
		goal = _lines.clamp_road(_lines.station(s + lead), _defend_x)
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
	if blocked and state == OVERTAKE:
		_end_pass(view.time, true)
		goal = _goal(line, lap, s + lead, me.x)
	var boxed := _boxed and state != RECOVER and _front >= 0
	if boxed and not tight:
		goal = _lines.clamp_road(_lines.station(s + lead), me.x)
	goal = _safe_goal(lap, s, me, goal)
	var slow := not is_inf(_speed_limit)
	var k := _track.bend(s + 4.0)
	var caution: float = maxf(absf(k), absf(_track.bend(s + 8.0)))
	var turn := clampf((goal - me.x - me.vx * (.14 if slow else .26)) * (.95 if slow else .55) + k * 4.1, -1.0, 1.0)
	if r.snag > 0.0:
		turn = -.62 * r.snag_dir
	command.steer = turn
	var fast := _technique == 2 and state == CRUISE
	var target := (15.5 if fast else 13.6) + _risk * .55 - minf(1.05, caution * 9.0)
	if state == RECOVER:
		target = 10.0
	elif caution <= .034:
		target = 30.25
	target = minf(target, _speed_limit)
	var safe := not coasting and not blocked and not boxed
	command.gas = safe and (me.v < target or (r.boost > 0.0 and fast))
	command.brake = not coasting and me.v > 0.0 and (blocked and me.v > 4.0 or (state == RECOVER or slow) and me.v > target + 1.0)
	var f: float = _lines.station(s)
	var straight: bool = _lines.straight(f)
	if safe and not tight and not slow and state == CRUISE:
		if r.kick:
			command.back = int(r.kick_age < .70 or (not r.ready_spin and r.kick_age < .90))
		elif _technique == 1 and me.v >= 8.0 and r.kick_lock <= 0.0 and absf(turn) < .18 and _lines.kick_clear(f) \
				and _front < 0 and _obstacles.is_empty() and _kick_line_clear(lap, s, me.x):
			command.back = 1
		elif fast and not straight and me.v > 7.0 and (r.drifting or absf(turn) > .15) and r.charge < .94:
			command.drift = true
		command.nitro = command.gas and r.nitro_time <= 0.0 and r.nitro >= 1.0 and \
			((_challenger and me.v > 9.0 and ((s >= 65.0 and s <= 87.0) or (s >= 245.0 and s <= 266.0))) \
			or (s >= 0.0 and s < 24.0 and straight and me.v > 10.0 and absf(turn) < .25 and _risk > .5))
	if r.item_wait <= 0.0 and r.cool <= 0.0 and r.item >= 0:
		match r.item:
			0: command.item = absf(k) < .036 and safe
			1, 2: command.item = _rear >= 0
			3: command.item = true
			4, 8: command.item = _attack >= 0
			5: command.item = straight and safe
			6: command.item = s > 189.0 and s < 225.0
			7: command.item = s > 134.0 and s < 148.0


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
		if s < Rules.RAMP_START and (me.x < 2.95 or projected < 3.05):
			_speed_limit = minf(_speed_limit, 7.5)
	if s >= Rules.PANTRY_S - 15.0 and s <= Rules.PANTRY_S + Lines.PANTRY_CLEAR:
		var side := 1.0 if line == RIGHT else -1.0
		var clearance := Lines.PANTRY_CLEAR + .65
		goal = Rules.PANTRY_X + side * maxf(clearance, side * (goal - Rules.PANTRY_X))
		if side * (projected - Rules.PANTRY_X) < clearance:
			_speed_limit = minf(_speed_limit, 6.5 if s > Rules.PANTRY_S - 8.0 else 11.0)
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
		if _route_locked(lap, s + d) or absf(_goal(line, lap, s + d, x) - x) > .65:
			return false
	return true
