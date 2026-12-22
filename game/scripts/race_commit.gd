extends RefCounted
## Keeps the selected turn and racing line while the car occupies the approach or junction.
## The traffic driver still owns braking, lane reservations and proof of cut clearance.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")

const WRONG_BACK := 2.44
const BACK_DOT := cos(WRONG_BACK)
const WRONG_BACK_M := 120.0
const WRONG_LINK := 25.0
const SWITCH_GAIN := 3.0
const HOP_WAIT := 3.0

enum Reversal { NONE, OBSTRUCTION, DEAD_END, CHECKPOINT, TARGET }

var choice_edge := -1
var locked := false
var clearing_edge := -1
var clear_at := INF
var suffix_dirty := false
var corner_roll := -1.0
var preview_rolls := PackedFloat32Array()
var prior_edge := -1
var reversal: Reversal = Reversal.NONE
var reversal_move := Vector2i(-1, -1)
var awaiting_retarget_plan := false
var leave_after_clear := false
var waiting_hop := -1
var hop_retry_until := -INF
var backing_from := -1
var return_from := -1


## Latch the approach distance. Slowing down at a red or in a queue leaves the latch set.
static func lock_if_due(traffic: Traffic, d: Traffic.Driver) -> bool:
	var state := d.commit
	if state == null or d.next_edge < 0:
		return false
	if d.in_conn:
		state.locked = true
		return true
	if d.back != Traffic.BACK_NONE or state.choice_edge != d.edge:
		return false
	if not state.locked:
		state.locked = d.hop_go or traffic.graph.e_s1[d.edge] - d.s <= clampf(1.2 * d.v + 4.0, 10.0, 35.0)
	return state.locked


## The lane-move owner cancels a request, or ends a crossing where the car stands: it keeps its
## footprint while it recentres on the lane it is in.
static func interrupt_lane_move(traffic: Traffic, d: Traffic.Driver) -> void:
	if d.move_request >= 0 or d.move_reservation >= 0:
		traffic._lane_moves.interrupt(traffic, d, true)


## Transfer lane ownership without delaying the forward cursor. Ordinary traffic
## uses its original detach path. A competitive curve takes over any body offset.
static func enter_connector(traffic: Traffic, d: Traffic.Driver) -> void:
	if d.move_request < 0 and d.move_reservation < 0:
		return
	if d.commit != null:
		interrupt_lane_move(traffic, d)
		if d.move_reservation < 0:
			return
		# An interrupted crossing retains its footprint while it recentres.
		# The connector now owns that footprint and the racing line carries the offset.
		d.off_target = traffic.graph.lane_offset(d.edge, d.lane)
	traffic._lane_moves.detach(d)


## A recovery arc uses the same handoff for competitive drivers.
static func enter_back_connector(traffic: Traffic, d: Traffic.Driver) -> void:
	if d.commit != null:
		enter_connector(traffic, d)


## The connector stays intact up to a proved failure before entry.
static func valid(traffic: Traffic, d: Traffic.Driver, road_only := false) -> bool:
	if d.in_conn:
		return true
	var e := d.edge
	var f := d.next_edge
	if f < 0 or d.edge_exits.has(f) or not usable(traffic.graph, f, d.length * 0.5) \
			or traffic.graph.e_shut[e] < INF:
		return false
	if d.plan != null and not d.plan.movement_open(e, f, d.on_cut, false):
		return false
	if d.on_cut:
		return not road_only and not d.no_cut.has(Vector2i(traffic.graph.e_b[e], traffic.graph.e_a[f]))
	return f in traffic.graph.node_out[traffic.graph.e_b[e]]


## The clearance owner proved this choice unusable before entry.
static func invalidate(d: Traffic.Driver) -> void:
	if d.commit != null and not d.in_conn:
		d.commit.locked = false
		d.commit.choice_edge = -1
		d.plan_edge = -1
		d.wrong_edge = -1


## A map exit must have room to enter. Partial roads can still lead to boundary recovery.
static func usable(graph: LaneGraph, f: int, nose := 0.0) -> bool:
	return graph.e_open[f] <= graph.e_s0[f] and graph.e_shut[f] > graph.e_s0[f] + nose


## Prepare to install an objective. A new course leg replaces an unentered movement.
static func retarget(traffic: Traffic, d: Traffic.Driver, planned: bool, same_leg: bool) -> void:
	if not traffic.commit_preview:
		d.commit = null
	var competitive := traffic.commit_preview and planned and d.crazy == 0 and not d.ghost
	if d.commit == null and competitive:
		d.commit = new()
		d.commit.preview_rolls.resize(traffic.graph.e_len.size())
		d.commit.preview_rolls.fill(-1.0)
	if d.commit == null:
		d.plan_edge = -1
		d.wrong_edge = -1
		d.way.clear()
		d.way_cut.clear()
		d.way_wrong.clear()
		return
	if not competitive and not d.in_conn:
		d.commit = null
	elif same_leg or d.in_conn:
		d.commit.leave_after_clear = not competitive
		lock_if_due(traffic, d)
		d.commit.suffix_dirty = true
		d.commit.awaiting_retarget_plan = competitive and same_leg
		return
	else:
		d.commit.awaiting_retarget_plan = false
		d.commit.return_from = -1
		release(d)
	d.plan_edge = -1
	d.wrong_edge = -1
	traffic._way_clear(d)


## Keep a held exit and its geometry, or invalidate it before choosing a replacement.
static func keep(traffic: Traffic, d: Traffic.Driver, road_only: bool) -> bool:
	if d.commit == null:
		return false
	var state := d.commit
	if state.choice_edge != d.edge and not d.in_conn:
		return false
	if valid(traffic, d, road_only):
		if lock_if_due(traffic, d) or state.clearing_edge == d.edge:
			update_finish(d)
			return true
	else:
		invalidate(d)
		traffic._way_clear(d)
	if state.suffix_dirty:
		state.suffix_dirty = false
		traffic._way_clear(d)
		d.wrong_edge = -1
	return false


## Set finish-circle arrival data even when the turn itself stays committed.
static func update_finish(d: Traffic.Driver) -> void:
	d.end_from = INF
	if d.plan != null:
		var end: Vector2 = d.plan.end_of(d.edge)
		if d.s <= end.y:
			d.end_from = end.x


## Store the selection even when an unfinished time plan chose by the metres.
static func observe_choice(traffic: Traffic, d: Traffic.Driver) -> void:
	if d.commit == null or d.commit.leave_after_clear:
		return
	d.commit.choice_edge = d.edge if d.next_edge >= 0 else -1
	lock_if_due(traffic, d)


## The tail still occupies the previous connector after the driver's cursor has changed edges.
static func entered(traffic: Traffic, d: Traffic.Driver, edge: int, s: float, replacing: bool) -> void:
	if d.commit == null:
		return
	var state := d.commit
	if d.edge >= 0:
		state.preview_rolls[d.edge] = -1.0
	state.corner_roll = -1.0
	state.prior_edge = -1
	state.waiting_hop = -1
	release(d)
	if not replacing and d.in_conn and d.plan != null:
		if d.back == Traffic.BACK_UTURN and state.backing_from == d.edge:
			state.return_from = d.edge
		elif not d.on_cut and d.plan.is_backout_return(state.return_from, d.edge, edge):
			state.return_from = -1
	if state.return_from >= 0 and (d.plan == null or not d.plan.backout_corridor(state.return_from, edge)):
		state.return_from = -1
	state.backing_from = -1
	if not replacing and d.in_conn and d.back == Traffic.BACK_NONE and d.next_edge == edge:
		# Once the car has physically turned around, its next junction starts
		# with the new heading. A short return link must not count the turn twice.
		state.prior_edge = -1 if d.on_cut or is_reversal(traffic.graph, d.edge, edge) else d.edge
		state.clearing_edge = edge
		state.clear_at = traffic.graph.e_s0[edge] + Vector2(d.length, d.size.x).length() * 0.5
		if s >= state.clear_at:
			state.clearing_edge = -1
	if state.leave_after_clear and state.clearing_edge < 0:
		d.commit = null


## Forget approach geometry once it is no longer the physically occupied movement.
static func release(d: Traffic.Driver) -> void:
	if d.commit != null:
		d.commit.locked = false
		d.commit.choice_edge = -1
		d.commit.clearing_edge = -1
		d.commit.clear_at = INF


## Retain the physical proof while the car checks and drives its reverse arc.
static func back_out(d: Traffic.Driver, landing: int) -> void:
	note_reversal(d, landing, Reversal.OBSTRUCTION)
	release(d)
	if d.commit != null:
		d.commit.backing_from = d.edge


## Called from the drive cursor. Reconsider a hard failure immediately and a new suffix on clearance.
static func tick(traffic: Traffic, d: Traffic.Driver) -> void:
	var state := d.commit
	if state == null or d.edge < 0 or d.in_conn or d.back != Traffic.BACK_NONE or d.parked:
		return
	if state.clearing_edge == d.edge and d.s >= state.clear_at:
		state.clearing_edge = -1
		if state.leave_after_clear:
			d.commit = null
			return
		if state.suffix_dirty:
			traffic._choose_next(d)
			return
	if d.next_edge >= 0 and not usable(traffic.graph, d.next_edge, d.length * 0.5):
		traffic._choose_next(d)
	elif d.next_edge < 0 and state.return_from >= 0 and _proved_fallback(traffic, d) >= 0:
		traffic._choose_next(d)
	elif not state.locked:
		lock_if_due(traffic, d)


## Preview rolls survive changes to the suffix until that approach is driven.
static func wrong_roll(traffic: Traffic, d: Traffic.Driver, edge: int) -> float:
	if d.commit == null:
		return traffic._race_roll(d)
	if d.commit.preview_rolls[edge] < 0.0:
		d.commit.preview_rolls[edge] = traffic._race_roll(d)
	return d.commit.preview_rolls[edge]


## A reroute reuses the corner mistake draw for this approach.
static func corner_mistake(traffic: Traffic, d: Traffic.Driver) -> bool:
	if d.commit == null:
		return traffic._race_roll(d) < d.race_mistake
	if d.commit.corner_roll < 0.0:
		d.commit.corner_roll = traffic._race_roll(d)
	return d.commit.corner_roll < d.race_mistake


## A reversal can occur in one turn or across a short median link.
static func is_reversal(graph: LaneGraph, from: int, to: int) -> bool:
	return to == graph.e_reverse[from] or absf(graph.direction(from, graph.e_s1[from]).angle_to(
			graph.direction(to, graph.e_s0[to]))) > WRONG_BACK


## Exceptions are local to the movement and use physical or course evidence.
static func allow_reversal(graph: LaneGraph, e: int, exit: int, obstruction: bool, dead_end: bool,
		checkpoint: bool, heading: Vector2) -> Reversal:
	if obstruction:
		return Reversal.OBSTRUCTION
	if dead_end:
		return Reversal.DEAD_END
	if checkpoint:
		return Reversal.CHECKPOINT
	if heading != Vector2.ZERO and graph.direction(e, graph.e_s1[e]).dot(heading) < -0.5 \
			and graph.direction(exit, graph.e_s0[exit]).dot(heading) > 0.5:
		return Reversal.TARGET
	return Reversal.NONE


## The traffic owner's physical back-out is evidence against this turn.
static func failed_movement(d: Traffic.Driver) -> bool:
	if d.plan == null or d.next_edge < 0:
		return false
	if d.commit == null:
		return d.plan.block(PackedInt32Array([d.next_edge]))
	return d.plan.block_movement(d.edge, d.next_edge)


## A moving car can clear the hop. Hold at the mouth and retry the full clearance
## check for a bounded time before teaching the plan to avoid this hop.
static func wait_for_hop(traffic: Traffic, d: Traffic.Driver, hop: int) -> bool:
	var state := d.commit
	if state == null:
		return false
	var now := traffic.graph.clock
	if state.waiting_hop != hop:
		state.waiting_hop = hop
		state.hop_retry_until = now + (HOP_WAIT if _hop_clears_soon(traffic, d, hop) else 0.0)
	return now < state.hop_retry_until


## A moving occupant far from the far mouth is still a reason to take the road.
## Use the registered lane cursor, which includes cars in a connector into the hop.
static func _hop_clears_soon(traffic: Traffic, d: Traffic.Driver, hop: int) -> bool:
	var g := traffic.graph
	if g.e_shut[hop] < INF or (traffic.player_vel.length_squared() < 0.01 and traffic._player_in_hop(d)):
		return false
	for lane in g.e_lanes[hop]:
		for other: Traffic.Driver in traffic._lane_cars[g.e_lane0[hop] + lane]:
			if other.parked or g.e_s1[hop] - other.ls > other.v * HOP_WAIT:
				return false
	for other: Traffic.Driver in traffic._active:
		if other.edge == hop and other.parked:
			return false
	return true


## The fallback follows the same turn filter while a fresh time plan is being searched.
static func metre_choice(traffic: Traffic, d: Traffic.Driver, road_only: bool) -> int:
	var g := traffic.graph
	var e := d.edge
	var outs := g.node_out[g.e_b[e]]
	var dist := d.cut_roads if road_only and not d.cut_roads.is_empty() else d.route
	var pending: bool = d.plan != null and d.plan.private_distances_pending
	var best := -1
	var best_cost := INF
	var second := -1
	var second_cost := INF
	var held_cost := INF
	var held_reason := Reversal.NONE
	var best_reason := Reversal.NONE
	var best_cut := false
	for f in outs:
		if not _open(d, g, e, f):
			continue
		var turn := _metre_reversal(d, g, dist, e, f, pending)
		var reason := _fallback_reason(d, g, e, f, turn) if turn >= 0 else Reversal.NONE
		if turn >= 0 and reason == Reversal.NONE:
			continue
		var cost := _metre_cost(d, g, dist, e, f, pending)
		if cost == INF:
			var goal := d.goal if d.goal != Vector2.INF else g.node_pos[d.finish]
			cost = 1.0e6 + g.node_pos[g.e_b[f]].distance_to(goal)
		if f == d.next_edge and not d.on_cut:
			held_cost = cost
			held_reason = reason
		if cost < best_cost:
			second = best if best_reason == Reversal.NONE else -1
			second_cost = best_cost
			best = f
			best_cost = cost
			best_reason = reason
		elif reason == Reversal.NONE and cost < second_cost:
			second = f
			second_cost = cost
	if not pending and not road_only and d.cuts.has(g.e_b[e]):
		var list: PackedFloat32Array = d.cuts[g.e_b[e]]
		for k in range(0, list.size(), 2):
			var f := int(list[k])
			if not _open(d, g, e, f, true):
				continue
			var cost := RaceCuts.cost(list[k + 1], _metre_cost(d, g, dist, e, f, false))
			if f == d.next_edge and d.on_cut:
				held_cost = cost
			if cost < best_cost:
				best_cost = cost
				best = f
				best_reason = Reversal.NONE
				best_cut = true
	if traffic.commit_preview and d.commit.choice_edge == e:
		if pending and d.on_cut and valid(traffic, d, road_only):
			held_cost = best_cost if best_cost < INF else 0.0
		if held_cost < INF and held_cost - best_cost < SWITCH_GAIN * g.e_speed[e]:
			best = d.next_edge
			best_cut = d.on_cut
			best_reason = held_reason
	if best_cut:
		traffic._cut_to(d, e, best)
		return best
	d.on_cut = false
	if best < 0:
		best = _proved_fallback(traffic, d)
		if best >= 0:
			note_reversal(d, best, Reversal.OBSTRUCTION)
			return best
	if not road_only and not pending and second >= 0 and second != best and d.race_wrong > 0 \
			and not d.way_rolled and dist[g.e_b[e]] > Traffic.WRONG_FAR:
		d.way_rolled = true
		if wrong_roll(traffic, d, e) < Traffic.WRONG_CHANCE:
			best = second
			best_reason = Reversal.NONE
			d.race_wrong -= 1
			d.wrong_turns += 1
			d.wrong_edge = e
	note_reversal(d, best, best_reason)
	return best


## A time search can settle the road beyond a proved turnaround before it
## settles this approach. Use that known continuation if the metres give no exit.
static func _proved_fallback(traffic: Traffic, d: Traffic.Driver) -> int:
	if d.plan == null or d.commit.return_from < 0:
		return -1
	var g := traffic.graph
	var e := d.edge
	var best := -1
	var least := INF
	for f in g.node_out[g.e_b[e]]:
		if not _open(d, g, e, f):
			continue
		var t: float = d.plan.backout_choice_time(d.commit.return_from, e, f, d.s, d.v)
		if t < least:
			least = t
			best = f
	return best


static func _open(d: Traffic.Driver, g: LaneGraph, e: int, f: int, cut := false) -> bool:
	return usable(g, f, d.length * 0.5) and not d.edge_exits.has(f) \
			and (d.plan == null or d.plan.movement_open(e, f, cut)) \
			and (not cut or d.no_cut.is_empty() or not d.no_cut.has(Vector2i(g.e_b[e], g.e_a[f])))


static func _metre_cost(d: Traffic.Driver, g: LaneGraph, dist: PackedFloat32Array, e: int, f: int, pending: bool) -> float:
	if pending:
		return absf(g.direction(e, g.e_s1[e]).angle_to(g.direction(f, g.e_s0[f])))
	var left: float = d.plan.metre_after(f, dist[g.e_b[f]]) if d.plan != null else dist[g.e_b[f]]
	return g.e_len[f] + left + (60.0 if f == g.e_reverse[e] else 0.0)


static func _metre_reversal(d: Traffic.Driver, g: LaneGraph, dist: PackedFloat32Array, e: int, f: int, pending: bool) -> int:
	var previous := prior(d)
	if previous >= 0 and g.e_len[e] < WRONG_LINK and is_reversal(g, previous, f):
		return f
	var run := 0.0
	while f >= 0 and run <= WRONG_BACK_M:
		if is_reversal(g, e, f):
			return f
		if g.e_b[f] == d.finish or (d.plan != null and d.plan.ends_on(f, g.e_s0[f])):
			break
		run += maxf(g.e_len[f], 0.1)
		if run > WRONG_BACK_M:
			break
		var next := -1
		var cost := INF
		for k in g.node_out[g.e_b[f]]:
			if _open(d, g, f, k):
				var candidate := _metre_cost(d, g, dist, f, k, pending)
				if candidate < cost:
					cost = candidate
					next = k
		if next >= 0 and g.e_len[f] < WRONG_LINK and is_reversal(g, e, next):
			return next
		e = f
		f = next
	return -1


static func _fallback_reason(d: Traffic.Driver, g: LaneGraph, e: int, f: int, turn: int) -> Reversal:
	if d.cut_road_edge == e:
		return Reversal.OBSTRUCTION
	if d.plan != null:
		if d.commit != null and (d.plan.is_backout_return(d.commit.return_from, e, turn)
				or d.plan.is_backout_return(d.commit.return_from, f, turn)):
			return Reversal.OBSTRUCTION
		var previous := prior(d)
		if previous >= 0 and g.e_len[e] < WRONG_LINK and turn == f and is_reversal(g, previous, f):
			return d.plan.reversal_reason(previous, e, turn)
		return d.plan.reversal_reason(e, f, turn)
	return Reversal.NONE


## Record the reason and directed movement of the last allowed reversal.
static func note_reversal(d: Traffic.Driver, exit: int, reason: Reversal) -> void:
	if d.commit != null and reason != Reversal.NONE:
		d.commit.reversal = reason
		d.commit.reversal_move = Vector2i(d.edge, exit)


## A ready time plan may replace a preview after the metre route has been installed.
static func plan_ready(traffic: Traffic, d: Traffic.Driver) -> void:
	var state := d.commit
	if state == null or not state.awaiting_retarget_plan or d.plan == null or d.in_conn or d.back != Traffic.BACK_NONE or d.edge_wait >= 0.0 or d.arrived:
		return
	state.awaiting_retarget_plan = false
	traffic._choose_next(d)


## Route previews hold the previous choice while comparing the new plan.
static func held(traffic: Traffic, d: Traffic.Driver) -> int:
	if d.commit == null:
		return d.next_edge if d.plan_edge == d.edge else -1
	# _enter_edge can install a choice from the racing line before the
	# physical connector for that choice has been bound.
	return d.next_edge if traffic.commit_preview and (d.commit.choice_edge == d.edge or d.plan_edge == d.edge) else -1


## Compare the settled preview with the marked turnaround of a physical back-out.
static func planned_choice(d: Traffic.Driver, held_exit: int, held_cut: bool) -> int:
	var best: int = d.plan.choose(d.edge, d.s, d.v, held_exit, held_cut, prior(d))
	if d.commit != null and d.commit.return_from >= 0:
		var returning: int = d.plan.backout_return(d.commit.return_from, d.edge, d.s, d.v)
		if returning >= 0:
			return returning
	return best


## A stalled turnaround must be compared with its own time before probing a detour.
static func wait_time(d: Traffic.Driver, station: float) -> float:
	if d.commit != null and d.commit.return_from >= 0:
		var returning: float = d.plan.backout_choice_time(d.commit.return_from, d.edge, d.next_edge, station, 0.0)
		if returning < INF:
			return returning
	return d.plan.left(d.edge, station, 0.0)


static func uses_fallback(d: Traffic.Driver) -> bool:
	return d.commit != null and not d.commit.leave_after_clear and not d.route.is_empty()


static func preserve_line(d: Traffic.Driver, more_only: bool) -> bool:
	return more_only and d.commit != null and d.commit.suffix_dirty \
			and (d.in_conn or d.commit.locked or d.commit.clearing_edge == d.edge)


static func prior(d: Traffic.Driver) -> int:
	return d.commit.prior_edge if d.commit != null else -1


static func preview_prior(traffic: Traffic, d: Traffic.Driver) -> int:
	if d.commit == null:
		return -1
	var size := d.way.size()
	if size == 0:
		return -1 if d.on_cut or is_reversal(traffic.graph, d.edge, d.next_edge) else d.edge
	if d.way_cut[size - 1] == 1:
		return -1
	var incoming := d.next_edge if size == 1 else d.way[size - 2]
	return -1 if is_reversal(traffic.graph, incoming, d.way[size - 1]) else incoming
