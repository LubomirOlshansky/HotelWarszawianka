extends RefCounted
## The street's filler: a car with something on its roof that should not be there (roof_models.gd). Every other
## small scene needs a free stretch of kerb 6 to 12 seconds ahead, so bridges, one-lane streets and the run-up to
## a junction stayed empty for minutes (the play of 2026-12-31: nothing for five). This one needs only a car, and
## there is always one.
##
## road_life.gd owns it and steps it at 4 Hz, on the beat of the small moments (road_rules.gd): it comes only
## after QUIET moving seconds without any other moment, so the staged scenes keep their turn (one that waits for the
## player longer than PATIENCE no longer holds the street empty, nor does a siren nobody has met). It takes a town car on
## the player's road that is outside the clear view, going the same way or coming towards them, or puts one
## out there. The car drives slowly until the load has been seen, then it is ordinary traffic again. No card, no
## toast, no pay. Each load rests as any kind of moment does, and they come in a shuffled order.
##
## The load is one mesh that follows its car; only what is on the road is in memory (two at most), built on a worker.

const RoofModels := preload("res://scripts/roof_models.gd")
const RouteAhead := preload("res://scripts/route_ahead.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Models := preload("res://scripts/models.gd")
const Pacer := preload("res://scripts/pacer.gd")

## Moving seconds since the last moment of either size, and before the first one of a game.
static var QUIET: float = Pacer.num("street_moments", "roof_quiet")
static var FIRST: float = Pacer.num("street_moments", "roof_first")
## Seconds between two looks for a car.
const LOOK := 1.5
## Where a car may take its load from above, metres ahead of the player. The lens looks beyond its clear stretch.
const AHEAD := Vector2(40.0, 120.0)
## One coming towards them may be this far.
const COMING := 175.0
## Give approaching cars room before the encounter, and let a met load retire when it draws away out of sight.
const SEPARATION := 92.0
const SIDE := 14.0
## Its share of the town's speed until it has been seen: the player catches up, and one coming towards them
## is in the picture for 3 s.
const PACE := 0.45
## While it is too far to read through the street lens (SEPARATION) one ahead crawls, so they meet sooner.
const CRAWL := 0.2
## Seconds it goes on like that once it has been seen.
const SHOWN := 5.0
## Then it pulls away, so that it makes room for the next thing.
const LEAVE := 1.3
## One that still rides in the picture HOLD s after it was seen (the same queue at a light) is old news: another may come.
const HOLD := 18.0
## The ordinary time to give up on an unobserved load. A longer street-lens approach gets more time.
const LIFE := 50.0
## Every CHECK s a driving player must have come CLOSER m nearer, or it turned off: over, and another at once.
const CHECK := 6.0
const CLOSER := 16.0
## Seconds past QUIET after which another owner's unseen scene is no longer waited for; and the head start of a siren.
const PATIENCE := 8.0
const SIREN := 10.0
const BEHIND := 15.0
const FAR := 230.0
## The driver or the passenger speaks within TALK m; the horn is answered within HORN m.
const TALK := 50.0
const HORN := 24.0
## Between two tries of a line that the street's talk had no room for.
const RETRY := 0.4
const TALL := 3.4
const BUBBLE := Color("#ffd23f")
const MUSIC := 5.0

var life: Node
var on := true
## A load a test asks for, at once and out of the beat ("" none, "now" any).
var forced := ""
## The one on the road: {d, generation, kind, node, pace, age, seen, shown, spoke, answered, music, flip}; {}: none.
var out := {}
## The one before it, while somebody may still see it.
var past := {}
var sent := 0
var seen := 0
var missed := 0
var _bag: Array[StringName] = []
var _next := &""
var _task := -1
var _ready: SurfaceTool
var _wait := 0.0
## What the player sees of it. Apart from road_life's record: a filler must not push back the staged scenes.
var _watch := Rules.Recency.new()
var _met_at := -INF


func _init(owner: Node) -> void:
	life = owner


func active() -> bool:
	return not out.is_empty()


## Just seen: no other small scene starts for APART. One still on its way holds nobody back. It takes some 22 s to
## be met, and while it held the street that long the real scenes lost half their turns (tools/street_districts.sh).
func waiting() -> bool:
	return life._recency.moving - _met_at < Rules.APART


## Something else has just been met: the quiet time starts again.
func met() -> void:
	_met_at = life._recency.moving


## Every frame: a load stands where its car is drawn.
func frame() -> void:
	if not out.is_empty():
		_place(out)
	if not past.is_empty():
		_place(past)


func _place(load: Dictionary) -> void:
	var d: Traffic.Driver = load["d"]
	var node: MeshInstance3D = load["node"]
	## A newly sent or culled car has no submitted row. Its load should wait with it.
	node.visible = _rides(load) and d.row >= 0
	if node.visible:
		var roof := Transform3D(Basis(Vector3.UP, PI) if load["flip"] else Basis.IDENTITY, Vector3.UP * (float(load["top"]) - 0.01))
		node.global_transform = d.drawn * roof


func step(dt: float, v: Array) -> void:
	_watch.advance(dt, float(v[1]) / 3.6 >= Rules.PACING_SPEED)
	if not past.is_empty() and (not _rides(past) or _unread((past["d"] as Traffic.Driver).pos)):
		_drop(past, "met")
		past = {}
	if active() and past.is_empty() and float(out["shown"]) > HOLD:
		past = out
		out = {}
	if active():
		_follow(dt, v)
		return
	if not on or (life._recency.moving < FIRST and forced == ""):
		return
	_wait -= dt
	if _wait > 0.0 or bool(v[2]) or life._quiet() or not life._prepared_near.is_empty() or (life.kamikaze != null and life.kamikaze.waiting()):
		return
	_wait = LOOK
	if not _prepare():
		return
	if forced == "" and (float(v[1]) < 18.0 or not _room()):
		return
	if not _send(v):
		Exposure.no_room(&"road_life", StringName("roof_" + _next))


## The street has been quiet for long enough, and nothing else is about to end that.
func _room() -> bool:
	var others := Rules.ask(life.peers)
	var quiet: float = life._recency.moving - _met_at
	for row: Dictionary in [life._recency.status(false)] + others:
		quiet = minf(quiet, minf(float(row["small_age"]), float(row["major_age"])))
	if quiet < QUIET or (life._big_out() and life._recency.clock - life._recency._staged_at < SIREN):
		return false
	if not life.stall.is_empty() and minf(quiet, life._recency.moving) < QUIET + PATIENCE:
		return false
	for other: Dictionary in others:
		if not (other["prepared_near"] as Dictionary).is_empty() or ((bool(other["small_waiting"]) or bool(other.get("small_owed", false))) and minf(quiet, life._recency.moving) < QUIET + PATIENCE):
			return false
	return true


## The next load's triangles are being made or ready. False: not yet.
func _prepare() -> bool:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return false  # `_ready` is the worker's until then
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	if _ready != null and _watch.rested(_family(_next)):
		return true
	_ready = null
	_next = _pick()
	if _next != &"":
		var kind := _next
		_task = WorkerThreadPool.add_task(func() -> void: _ready = RoofModels.build(kind), false, "roof cargo")
	return false


## Every load once before one comes again; one that still rests waits for the next round.
func _pick() -> StringName:
	if forced != "" and RoofModels.BEATS.has(StringName(forced)):
		return StringName(forced)
	for attempt in 2:
		for i in range(_bag.size() - 1, -1, -1):
			if _watch.rested(_family(_bag[i])):
				return _bag.pop_at(i)
		_bag.assign(RoofModels.kinds())
		for i in range(_bag.size() - 1, 0, -1):
			var j: int = life._rng.randi_range(0, i)
			var held := _bag[i]
			_bag[i] = _bag[j]
			_bag[j] = held
	return &""


static func _family(kind: StringName) -> StringName:
	return StringName("roof_" + kind)


func _send(v: Array) -> bool:
	var me: Vector3 = v[0]
	var b: Vector3 = life.car.global_basis.z
	var way := -Vector2(b.x, b.z).normalized()
	var d := _town_car(me, way)
	var borrowed := d != null
	if d == null:
		d = _new_car(me, way, maxf(float(v[1]) / 3.6, 8.0))
	if d == null:
		return false
	sent += 1
	var node := MeshInstance3D.new()
	node.name = "RoofCargo"
	node.mesh = RoofModels.mesh(_ready)
	node.material_override = RoofModels.material(_next)
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # its car is drawn where traffic.gd says, this frame
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	life.traffic.add_child(node)
	var towards := Vector2(-sin(d.yaw), -cos(d.yaw)).dot(way) < 0.0
	out = {"d": d, "generation": d.generation, "kind": _next, "n": sent, "node": node, "pace": d.pace(), "age": 0.0, "seen": false,
			"shown": 0.0, "spoke": false, "answered": false, "try_at": 0.0, "music": 0.0, "check": CHECK, "from": d.pos.distance_to(me), "top": life.traffic.roof_height(d), "coming": towards, "flip": towards and _next != &"kayak" and _next != &"tree"}
	_ready = null
	d.drawn = Transform3D(Basis(Vector3.UP, d.yaw), d.pos)
	life.traffic.carriers.append(d)
	d.persistent = true
	d.set_pace(Vector2.ONE * PACE)
	_watch.reset_action()
	frame()
	var generation := d.generation
	var family := _family(_next)
	Exposure.report(&"road_life", family, sent, Exposure.Stage.ACTION,
			func() -> Variant: return d.pos if d.active and d.generation == generation else null, false, "", Exposure.Moment.SMALL)
	life._log("roof cargo: %s on a car %s %d m off, %s" % [_next, "of the town's" if borrowed else "put there",
			roundi(d.pos.distance_to(me)), "coming" if towards else "ahead"])
	return true


## Cargo can hang over either end. In the street lens guard its full bounds above a town car's roof.
func _unread(at: Vector3) -> bool:
	var traffic: Traffic = life.traffic
	var height := 2.0 + RoofModels.BOUNDS.end.y if traffic.through_lens() else TALL
	return not traffic.birth_visible(at, height, RoofModels.BOUNDS.size.z * 0.5)


## A load may come onto a car that is there already from LENS_SEEN on, where it is a few dots; a whole car only out of sight.
func _town_car(me: Vector3, way: Vector2) -> Traffic.Driver:
	var best: Traffic.Driver
	var best_cost := INF
	var traffic: Traffic = life.traffic
	var reach := traffic.scene_reach(AHEAD.y)
	var coming := maxf(COMING, reach)
	for d: Traffic.Driver in traffic.drivers():
		if d.kind != Traffic.Kind.CAR or d.persistent or d.parked or d.ghost or d.crazy != 0 or d.node != null or d.dress != Traffic.DRESS_NONE \
				or d.race_accel > 0.0 or d.tag != "" or d.edge < 0 or traffic.short_roof(d) or absf(d.pos.y - me.y) > Traffic.BODY_LEVEL_GAP or life.graph.e_tn[d.edge] >= 0:
			continue
		var rel := Vector2(d.pos.x - me.x, d.pos.z - me.z)
		var along := rel.dot(way)
		if along < AHEAD.x or along > coming or absf(rel.cross(way)) > SIDE or not (_unread(d.pos) or (traffic.through_lens() and d.pos.distance_to(me) > Traffic.LENS_SEEN)):
			continue
		var facing := Vector2(-sin(d.yaw), -cos(d.yaw)).dot(way)
		if absf(facing) < 0.9 or (facing < 0.0 and along < SEPARATION) or (facing > 0.0 and along > reach):
			continue
		var cost := along if facing > 0.0 else along + 60.0
		if cost < best_cost:
			best_cost = cost
			best = d
	return best


## None of the town's will do: one put on the player's way, where they can't see it appear.
func _new_car(me: Vector3, way: Vector2, speed: float) -> Traffic.Driver:
	var traffic: Traffic = life.traffic
	var graph: LaneGraph = life.graph
	var reach := traffic.scene_reach(AHEAD.y)
	var ask := RouteAhead.Request.new()
	ask.arrival = Vector2(AHEAD.x / speed, reach / speed)
	ask.reach = reach
	ask.limit = reach
	ask.surfaces = RouteAhead.Surface.GROUND | RouteAhead.Surface.DECK
	## A visible sample must not use up one of RouteAhead's eight candidate slots.
	ask.suitable = _unread
	for c: Dictionary in RouteAhead.candidates(graph, {}, me, way, speed, ask):
		var e: int = c["edge"]
		var s: float = c["s"]
		var lane: int = c["lane"]
		if not traffic.lane_free(e, lane, s - 9.0, s + 9.0, 0.0):
			continue
		var shape: int = life._rng.randi_range(0, 3)
		var paints: Array = Models.TRAFFIC[Traffic.Kind.CAR][shape]["paint"]
		var d := traffic.add_car(e, lane, s, shape, Color(paints[life._rng.randi() % paints.size()]))
		if d != null:
			d.v = 6.0
		return d
	return null


func _follow(dt: float, v: Array) -> void:
	var d: Traffic.Driver = out["d"]
	if not _rides(out):
		end("gone")
		return
	out["age"] = float(out["age"]) + dt
	var me: Vector3 = v[0]
	var away := d.pos.distance_to(me)
	var visible: bool = not bool(v[2]) and life.traffic.moment_visible(d.pos, me.y) \
			and (not life.sees.is_valid() or bool(life.sees.call(d.pos + Vector3.UP, me)))
	if not bool(out["seen"]):
		_watch.observe(visible, dt, _family(out["kind"]), Vector2(d.pos.x, d.pos.z), false)
		if not _watch.needs_observation():
			out["seen"] = true
			met()  # not in road_life's record: the next real scene owes a filler only APART
			seen += 1
			life._log("roof cargo: %s seen at %d m after %.0f s" % [out["kind"], roundi(away), out["age"]])
		if not bool(out["coming"]):
			d.set_pace(Vector2.ONE * (CRAWL if life.traffic.through_lens() and away > SEPARATION else PACE))
	if bool(out["seen"]):
		out["shown"] = float(out["shown"]) + dt
		if float(out["shown"]) > SHOWN:
			d.set_pace(Vector2.ONE * LEAVE)
		if visible and away < TALK:
			if not bool(out["spoke"]) and life._clock >= float(out["try_at"]):
				out["try_at"] = life._clock + RETRY
				out["spoke"] = _say("roof_%s" % out["kind"])
			if out["kind"] == &"piano" and life.sfx != null and life._clock >= float(out["music"]):
				out["music"] = life._clock + MUSIC
				life.sfx.play_at("roof_piano", d.pos + Vector3.UP * 2.0)
	var lost := false
	if not bool(out["seen"]) and float(v[1]) > 18.0:
		out["check"] = float(out["check"]) - dt
		if float(out["check"]) <= 0.0:
			lost = float(out["from"]) - away < CLOSER
			out["check"] = CHECK
			out["from"] = away
	## Keep the load until it leaves the clear view, even after its time or distance runs out.
	if not _unread(d.pos):
		return
	var b: Vector3 = life.car.global_basis.z
	var along := Vector2(d.pos.x - me.x, d.pos.z - me.z).dot(-Vector2(b.x, b.z))
	var traffic: Traffic = life.traffic
	var reach := traffic.scene_reach(AHEAD.y)
	## Give the extra approach distance time at the minimum closing pace the progress check accepts.
	var patience := LIFE + (reach - AHEAD.y) * CHECK / CLOSER
	var far := maxf(FAR, reach + 20.0)
	if lost or (bool(out["seen"]) and (along < -BEHIND or away > SEPARATION)) or float(out["age"]) > patience or along < -BEHIND * 2.0 or away > far or life._quiet():
		end("met" if out["seen"] else "not met")


## The player's horn near it.
func honk(at: Vector3) -> void:
	if not active() or bool(out["answered"]) or not bool(out["seen"]):
		return
	if (out["d"] as Traffic.Driver).pos.distance_to(at) < HORN:
		out["answered"] = life.dialogue == null or _say("roof_honked")  # no room for the words now: the next honk may have them
		if bool(out["answered"]):
			Exposure.report(&"road_life", _family(out["kind"]), sent, Exposure.Stage.RESPONDED, null, false, "honk")


## The player ran into a car (traffic.gd `bumped_driver`).
func bumped(d: Traffic.Driver) -> void:
	if active() and d == out["d"] and d.generation == int(out["generation"]):
		_say("roof_bumped")


## Said like a street act's line (chatter.gd LOUD_KEYS): ambient talk is mute for a driver who is moving, and the
## load is met moving. False while the street's talk has no room for it.
func _say(tag: String) -> bool:
	if life.dialogue == null:
		return false
	var d: Traffic.Driver = out["d"]
	var said: bool = not life.dialogue.say_reaction(d.speech_anchor(d.size.y + 1.2), "", life.LINES, tag, 3.2, BUBBLE, d.size.y + 1.2, true, "street_skit").is_empty()
	if said:
		life._log("roof cargo: says %s" % tag)
	return said


static func _rides(load: Dictionary) -> bool:
	var d: Traffic.Driver = load["d"]
	return d.active and d.generation == int(load["generation"])


func end(why: String) -> void:
	_drop(out, why)
	out = {}


## The load goes, its car is the town's again.
func _drop(load: Dictionary, why: String) -> void:
	if _rides(load):
		var d: Traffic.Driver = load["d"]
		d.set_pace(load["pace"])
		d.persistent = false
	life.traffic.carriers.erase(load["d"])
	(load["node"] as Node).queue_free()
	Exposure.report(&"road_life", _family(load["kind"]), load["n"], Exposure.Stage.CLEARED)
	if not bool(load["seen"]):
		missed += 1
	life._log("roof cargo: %s %s after %.0f s" % [load["kind"], why, load["age"]])


## The worker may still be drawing at the quit.
func dispose() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_ready = null
