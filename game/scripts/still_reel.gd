class_name StillReel
extends Node3D
## The posed cast of a still-shot reel (F 2026-12-23, "bring life into all of this"), --reel=still,NAME[,START]:
## the cars, cyclists and people of data/still_reels/NAME.json moving through the frame in a loop
## that closes. Videos only: built by promo_mode.gd `make_video_rigs` when the flag is given, left out
## of every store export. The camera uses --cam / --yaw / --pitch / --size and an optional "cam" path.
##
## Why it closes. Everything is a function of one clock, and every mover is a row of identical copies
## exactly one loop apart: when the loop ends, each copy stands where the one ahead of it stood at the
## start. A mover's copies are only as many as its way takes loops to travel, so a long loop shows a
## thing once and a short one shows it two or three times at once.
##
## A place's file is:
##   frames, fps    the loop, in whole frames (733 at 30 fps = 24.43 s: the walkers' shader swing, 9 rad/s,
##                  also ends where it began)
##   view           [x, y, z, yaw, pitch, size]: F's frame as given to --cam, --yaw, --pitch and --size, 9:16. Nothing
##                  may appear or vanish inside it, unless its line says "behind": what hides that place
##   roads          name -> {"y": "top" | "ground", "pts": [x, z, metres to the right, ...]}: a way in the
##                  direction of travel; "y" is the level it starts on (a bridge or what is under it), and
##                  from there it stays on its own level, over the bridge and under it
##   clear          [[x, z], ...]: parked cars of the map taken out of the picture (centrum.json "parked"), so that a mover
##                  can use their bays
##   movers         [{"id", "mesh", "road", "at" (metres along the road at the loop's start) or "start" (the second it
##                  sets off), "speed": [[metres, m/s], ...], "wait": [seconds before it moves, after it stops],
##                  "stay": second of the loop it stands at the end until (where the next way takes the same car over),
##                  "from", "to" (metres), "side" (metres more to the right), "back": true drives in reverse,
##                  "laps": n goes round a closed road n times a loop (its speed follows)}]
##   cast           [{"id", "mesh", "y", "keys": [[second, x, z, heading, lean, metres up], ...]}]: one of a kind, posed by
##                  keys; the last flows into the first. Heading in degrees, 0 north (-z), clockwise. "hide": [from, to]
##                  seconds out of the picture (from later than to: across the loop's end); "y" may be a map height; "link": [id, id] stretches a line between two others; "linear": no
##                  stop at each key
##                  "flock": n draws it n times, scattered in the air round its own place; "flap": wingbeats and "spin":
##                  turns a loop, in whole numbers; "size": [[second, times], ...] lets it (and its flock's spread)
##                  grow or shrink, so nothing pops into the picture
## "pose" on a "boar" or "piglet" of the cast: "yoga", "fall", "back", "sit", "graze" or "dance" (`_boar_pose`).
## "slide": [[metres, degrees], ...] turns a mover's nose off its way, eased between the marks: a car that drifts on snow (+ to the right).
## "take": [first, last] seconds that are used, for a reel with a hard cut that never closes its loop: only they are checked.
## "match": a match day in Stadion Leguminy (match_show.gd, and match_ultras.gd for one with "flares", have the line's format).
## "rave": a techno rave under a bridge, with a lens of its own (rave_show.gd has the line's format).
## "cam": [[second, [x, y, z] in the middle of the picture, metres of height], ...]: the camera's way, at the frame's own angle.
## "lamps": [{"at": [x, z], "up", "range", "paint", "energy": [[second, energy], ...]}]: lights on the
## boars alone, whose coats are dark in the evening.
## "air": true on a mover or a figure: it flies, so it touches nobody and may be faster than a car.
## "lift": a camera on a bridge that a boar knocks over, then a flight to the skyline (lift_show.gd).
## "season": "winter" (beside "fps") dresses everyone for snow. "streets": another reel's street card (tools/reel_traffic.py).
## The winter props are meshes too: still_reel_winter.gd IDS. A "cast" row with "throw" is one shovelful of snow (its `thrown`).
## So are boats and what floats: still_reel_river.gd IDS, and a summer evening's props: still_reel_evening.gd IDS.
## Plac Zamkowy's parade and procession: still_reel_square.gd IDS; Zamek Ujazdowski's hats, scarf and helicopter: still_reel_knit.gd IDS.
## Karowa's night rally: still_reel_rally.gd IDS; Fabryka Norblina's conga and its choir: still_reel_norblin.gd IDS.
## Hotel Warszawa's star and its roof snow: still_reel_hotel.gd IDS.
## Towarowa in a few years, its flying cars: still_reel_future.gd IDS.
## Dworzec Wileński's lads, regulars and boar riders: still_reel_praga.gd IDS.
## "stride": metres of a mover whose mesh ends in "_a": its "_b" is drawn every other stride (a step, a fan that opens), with a bound of "bound" metres (0.28).
## "swing": true with it: seven poses from one side to the other in place of two, for the meshes that have them (still_reel_norblin.gd);
## "reach": half the wheelbase it is turned on, where a lamp has to turn like the lorry that carries it.
## "phase": strides ahead of the others, so that a line of dancers moves as a wave.
## "sway": [degrees, times a loop] of a mover that leans from side to side as it goes, everybody together: a choir.
## "marks": [[x, z, x, z, ...], ...]: dark tyre marks on what one walks on there (a bridge's deck), each one brush of rubber.
## "door": true lets one walk into a house: its way ends inside a real doorway.
## A figure that rides on another says "on": its id. "y" is also "roof": the roof under the first key.
## Both take "paint", "shape" (the mesh family's shape; for people 0..1 picks trousers, +2 stands still), "scale", "up".
## A rowing boat is four movers on one road: "eight" (the hull and cox) with "eight_crew", "eight_port" and
## "eight_star" in the same place, each with "stroke": strokes a loop, in whole numbers, so all oars keep time.
## A tram is a mover with "mesh": "tram_smile" (the newest), "tram_classic" (today's yellow one), "tram_pair", "tram_pair_new"
## (the old boxy pair and the same rebuilt) "tram_old" (the red and cream one of the summer weekends), or for the night "tram_lit" and "tram_lit_back" (one can see into it); its "road" is the track
## and its place on it is the first car's middle. Its cars follow each other round the bends.
## A show car keeps its own colour; "show_maluch#5f8fb4" is the same car in another factory colour.
## A van also takes "livery": 1 to 5, the courier paints of fleet_looks.gd LIVERIES (its "paint" is then not used).

const Models := preload("res://scripts/models.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const CityLife := preload("res://scripts/city_life.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const MotoModels := preload("res://scripts/moto_models.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const MatchShow := preload("res://scripts/match_show.gd")
const MatchUltras := preload("res://scripts/match_ultras.gd")
const MatchBear := preload("res://scripts/match_bear.gd")
const RaveShow := preload("res://scripts/rave_show.gd")
const LiftShow := preload("res://scripts/lift_show.gd")
const Beacon := preload("res://scripts/beacon.gd")
const TramFleet := preload("res://scripts/tram_fleet.gd")
const OldTram := preload("res://scripts/old_tram.gd")
const Trams := preload("res://scripts/trams.gd")
const BoarModels := preload("res://scripts/boar_models.gd")
const Winter := preload("res://scripts/still_reel_winter.gd")
const Square := preload("res://scripts/still_reel_square.gd")
const River := preload("res://scripts/still_reel_river.gd")
const Evening := preload("res://scripts/still_reel_evening.gd")
const Knit := preload("res://scripts/still_reel_knit.gd")
const Rally := preload("res://scripts/still_reel_rally.gd")
const Norblin := preload("res://scripts/still_reel_norblin.gd")
const Future := preload("res://scripts/still_reel_future.gd")
const Hotel := preload("res://scripts/still_reel_hotel.gd")
const Praga := preload("res://scripts/still_reel_praga.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const DIR := "res://data/still_reels/"
## Samples along a road (m), and how far a line's corners and the ground's kerb steps are eased (m).
const STEP := 0.5
const EASE := 3.0
const FENCE_CELL := 16.0
## Half the wheelbase each kind is pitched and turned on (m), and half its length and width for `overlaps`.
## Coats, knitted hats and scarves: the reels so far are summer ones; a winter figure asks for its `look`.
const WINTER := 1 << Models.LOOK_COAT | 1 << Models.LOOK_BEANIE | 1 << Models.LOOK_SCARF
const REACH := {"car": 1.3, "bike": 0.5, "person": 0.2, "thing": 0.2, "line": 0.2, "bus": 3.0, "tram": 3.2}
const HALF := {"car": Vector2(2.3, 0.95), "bike": Vector2(0.9, 0.3), "person": Vector2(0.25, 0.3), "thing": Vector2(0.4, 0.3), "line": Vector2(0.4, 0.3), "bus": Vector2(6.1, 1.3), "tram": Vector2(5.2, 1.2)}
## What cannot stand where something else stands: people may stand close, a car needs its own room.
const SOLID := ["car", "bus", "bike", "tram"]

var frames := 0
var fps := 30.0
## The frames that are checked: the whole loop, or the reel's "take".
var first_frame := 0
var last_frame := 0
var span := 0.0  ## the loop, s
var view := PackedFloat32Array()  ## the starting frame: x, y, z, yaw, pitch, size
var _camera_way: Array = []
var roads := {}  ## name -> {"p": PackedVector2Array, "y": PackedFloat32Array}
var movers: Array[Dictionary] = []
var cast: Array[Dictionary] = []
var _map: Node = null
var _main: Node = null
var _show: Node3D = null  ## the match day, if the place has one
const BOAR_LIGHT := 1 << 15  ## the layer that the reel's own "lamps" shine on
var _lamps: Array = []  ## the place's own "lamps": [light, [[second, energy], ...]]
var _clear: Array = []  ## the parked cars still to be taken away: [x, z]
var _t := 0.0
var shown := 0.0  ## the second that this picture shows
var _rolling := false  ## the first frame of the take has been told
var _pools := {}  ## mesh name -> {"mm": MultiMesh, "n": int, "at": int} or {"nodes": Array}


## Builds the rig under `world`; `v` is the --reel list (["still", NAME, START]).
static func make(v: PackedStringArray, map: Node, world: Node3D, m: Node) -> Node3D:
	var place := v[1] if v.size() > 1 else ""
	var text := FileAccess.get_file_as_string(DIR + place + ".json") if place.is_valid_identifier() else ""
	var spec: Variant = JSON.parse_string(text) if text != "" else null
	if not spec is Dictionary:
		push_error("still reel: no %s%s.json" % [DIR, place])
		return null
	var r: Node3D = (load("res://scripts/still_reel.gd") as GDScript).new()
	r.name = "StillReel"
	r.set("_main", m)
	r.set("_t", float(v[2]) if v.size() > 2 else 0.0)
	# Posed every frame from the clock: no physics interpolation (the project has it on).
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(r)
	r.call("setup", spec, map)
	# A directed take (promo_play.gd) leaves by its cut, not by a loop: the slow loop check is for still shots.
	for line: String in (r.call("report") if v[0] == "still" else []):
		print("still reel: ", line)
	return r


## The place's file read into roads, movers and cast, and the pools they are drawn from.
func setup(spec: Dictionary, map: Node) -> void:
	_map = map
	frames = int(spec["frames"])
	fps = float(spec.get("fps", 30.0))
	span = frames / fps
	view = PackedFloat32Array(spec.get("view", []))
	_camera_way = spec.get("cam", [])
	_clear = (spec.get("clear", []) as Array).duplicate()
	for id: String in spec["roads"]:
		roads[id] = _road(spec["roads"][id])
	var take: Array = spec.get("take", [0.0, span])
	first_frame = roundi(float(take[0]) * fps)
	last_frame = roundi(float(take[1]) * fps)
	var winter: bool = spec.get("season", "") == "winter"
	if winter:
		Winter.bare_trees(map)
		Winter.snowy_edge(map)
	for d: Dictionary in spec["movers"]:
		for one: Dictionary in _train(d):
			movers.append(_mover(one.merged({"winter": winter})))
	var rows: Array[Dictionary] = []
	for d: Dictionary in spec["cast"]:
		if d.has("throw"):
			rows.append_array(Winter.thrown(d))
		else:
			rows.append(d)
	for d in rows:
		var c := d.merged({"winter": winter})
		c["kind"] = _kind(d["mesh"])
		if d.has("keys"):
			var level: Variant = d.get("y", "ground")
			c["fixed"] = level is float or str(level) == "roof"
			c["level"] = level if level is float else _level(Vector2(d["keys"][0][1], d["keys"][0][2]), str(level))
		cast.append(c)
	if spec.has("marks"):
		_tyre_marks(spec["marks"])
	_build_pools()
	for d: Dictionary in spec.get("lamps", []):
		var o := OmniLight3D.new()
		var at := Vector2(d["at"][0], d["at"][1])
		o.position = Vector3(at.x, _level(at, "ground") + float(d["up"]), at.y)
		o.omni_range = float(d["range"])
		o.light_color = Color(str(d["paint"]))
		o.shadow_enabled = false
		o.light_cull_mask = BOAR_LIGHT
		add_child(o)
		_lamps.append([o, d["energy"]])
	if spec.has("match") and map != null:
		var day: Dictionary = spec["match"]
		_show = MatchBear.new() if day.has("bear") else (MatchUltras.new() if day.has("flares") else MatchShow.new())
		add_child(_show)
		_show.call("setup", spec["match"], map)
	elif spec.has("lift") and map != null:
		_show = LiftShow.new()
		add_child(_show)
		_show.call("setup", spec["lift"], map)
	elif not _camera_way.is_empty() and map != null:
		var fly := Flight.new()
		fly.way = _camera_way
		fly.reel = self
		if _main != null and _main.get("flags") is Object:
			(_main.get("flags") as Object).set("no_ghost", true)  # the see-through hole round the player's car, which nobody sees here
		for m: ShaderMaterial in map.get("cut_materials"):
			m.set_shader_parameter("fade_radius", 0.0)  # and the trunks' own, which waits in the middle of the picture
		add_child(fly)
	elif spec.has("rave") and map != null:
		_show = RaveShow.new()
		add_child(_show)
		_show.call("setup", spec["rave"], map)
	_place(_t)


## No pick-up circles, nor who waits in them: the game draws them wherever a job is, in the middle of the picture too.
func _hide_marks() -> void:
	for n: VisualInstance3D in _main.find_children("*", "VisualInstance3D", true, false):
		if n.layers != 0 and (n is Beacon.Circle or n.get_parent() is Beacon or (n.get_parent() != null and n.get_parent().get_parent() is Beacon) \
				or (n.get_parent() != null and n.get_parent().get_parent() != null and n.get_parent().get_parent().get_parent() is Beacon)):
			n.layers = 0


func _process(dt: float) -> void:
	_hold_clock()
	_clear_bays()
	if _main != null and "_started" in _main and not bool(_main.get("_started")):
		return
	if not _rolling:
		_rolling = true
		print("still reel: second %.2f of the loop is frame %d, drawn at x%s" % [_t, Engine.get_process_frames(),
				OS.get_environment("AW_SS") if OS.has_environment("AW_SS") else "1"])
	if OS.has_environment("AW_SS"):
		# A take can draw the city at this multiple of the picture's size and scale it down: far edges come out clean.
		(_main.get("sv") as SubViewport).scaling_3d_scale = clampf(float(OS.get_environment("AW_SS")), 1.0, 2.0)
	if Engine.get_process_frames() % 5 == 0:
		_hide_marks()
	shown = _t
	_place(_t)
	_t += dt


## The take's light stands still: the game clock runs 30x, so shadows would creep and the loop would not close.
func _hold_clock() -> void:
	var tod: Variant = _main.get("tod") if _main != null else null
	if tod is Object and tod != null:
		(tod as Object).set("speed", 0.0)
		(tod as Object).set("hold_speed", 0.0)


# --- roads -----------------------------------------------------------------------------------

## A road's points every STEP m, moved to their side of the line, corners eased; and its height at each.
func _road(d: Dictionary) -> Dictionary:
	var v: Array = d["pts"]
	var line := Curve2D.new()
	var offs := PackedVector2Array()  # distance along, metres to the right
	line.bake_interval = 0.2
	for i in range(0, v.size(), 3):
		var p := Vector2(v[i], v[i + 1])
		var at := 0.0 if offs.is_empty() else offs[-1].x + p.distance_to(line.get_point_position(line.point_count - 1))
		line.add_point(p)
		offs.append(Vector2(at, v[i + 2]))
	var long := line.get_baked_length()
	# A way that ends where it begins goes round and round: eased across its own seam too.
	var closed: bool = v.size() > 6 and Vector2(v[0], v[1]).is_equal_approx(Vector2(v[-3], v[-2]))
	var pts := PackedVector2Array()
	var n := int(long / STEP)
	var k := 0
	for i in n + 1:
		var s := i * STEP
		while k < offs.size() - 2 and s > offs[k + 1].x:
			k += 1
		var t := clampf((s - offs[k].x) / maxf(offs[k + 1].x - offs[k].x, 0.01), 0.0, 1.0)
		var a := line.sample_baked(fposmod(s - EASE, long) if closed else maxf(s - EASE, 0.0))
		var b := line.sample_baked(fposmod(s + EASE, long) if closed else minf(s + EASE, long))
		var fwd := (b - a).normalized()
		pts.append(line.sample_baked(s) + Vector2(-fwd.y, fwd.x) * lerpf(offs[k].y, offs[k + 1].y, smoothstep(0.0, 1.0, t)))
	if not closed:  # to the last point itself, where the next way may take over
		var out := (line.sample_baked(long) - line.sample_baked(maxf(long - EASE, 0.0))).normalized()
		pts.append(line.sample_baked(long) + Vector2(-out.y, out.x) * offs[-1].y)
	var half := int(EASE / STEP)
	for turn in 2:
		var soft := pts.duplicate()
		for i in pts.size():
			var w := half if closed else mini(half, mini(i, pts.size() - 1 - i))
			var sum := Vector2.ZERO
			for j in range(i - w, i + w + 1):
				sum += pts[posmod(j, pts.size())]
			soft[i] = sum / (2 * w + 1)
		pts = soft
	# The moved and eased line has its own length: laid out again in equal steps of about STEP m, end to end.
	var c := Curve2D.new()
	c.bake_interval = STEP * 0.5
	for p in pts:
		c.add_point(p)
	if closed:
		c.add_point(pts[0])
	pts.clear()
	var steps := maxi(roundi(c.get_baked_length() / STEP), 1)
	for i in steps + 1:
		pts.append(c.sample_baked(c.get_baked_length() * i / steps))
	var ys := PackedFloat32Array()
	var y := _level(pts[0], str(d.get("y", "ground")))
	for p in pts:
		y = _height(p, y)
		ys.append(y)
	var eased := ys.duplicate()
	for i in ys.size():
		var w := mini(2, mini(i, ys.size() - 1 - i))
		var sum := 0.0
		for j in range(i - w, i + w + 1):
			sum += ys[j]
		eased[i] = sum / (2 * w + 1)
	return {"p": pts, "y": eased, "closed": closed}


## The level a way starts on: a bridge's deck ("top") or what lies under it ("ground").
func _level(p: Vector2, which: String) -> float:
	if _map == null:
		return 0.0
	if which == "roof":
		return float(_map.call("roof_height", p.x, p.y))
	return float(_map.call("ground_height" if which == "top" else "terrain_height", p.x, p.y))


## The height at `p` for something at height `near`: it stays on its own level (map_builder.gd
## drive_height), and on the ground it stands on the drawn street, whose coarse mesh lies up to 18 cm above it.
func _height(p: Vector2, near: float) -> float:
	if _map == null or not _map.has_method("drive_height"):
		return 0.0
	var h := float(_map.call("drive_height", p.x, p.y, near))
	if _map.has_method("_drawn_height") and absf(h - float(_map.call("terrain_height", p.x, p.y))) < 0.05:
		h = maxf(h, float(_map.call("_drawn_height", p.x, p.y)))
	return h


func _at(road: Dictionary, s: float) -> Vector3:
	var p: PackedVector2Array = road["p"]
	var y: PackedFloat32Array = road["y"]
	# Round again on a closed way; straight on past the ends of an open one, so a car stands on its last point.
	var f := fposmod(s / STEP, p.size() - 1.0) if road["closed"] else s / STEP
	var i := clampi(int(f), 0, p.size() - 2)
	var q := p[i].lerp(p[i + 1], f - i)
	return Vector3(q.x, lerpf(y[i], y[i + 1], f - i), q.y)


# --- movers ----------------------------------------------------------------------------------

## A tram as its cars, each a mover on the same timetable, "trail" metres behind the first; anything else as it is.
static func _train(d: Dictionary) -> Array[Dictionary]:
	var mesh := str(d["mesh"])
	if not mesh.begins_with("tram_"):
		return [d]
	var pair := mesh.begins_with("tram_pair")
	var step := TramFleet.PAIR_CAR + TramFleet.PAIR_JOINT if pair else Trams.CAR + Trams.JOINT
	var out: Array[Dictionary] = []
	for i in _tram_meshes(mesh).size():
		var car := d.duplicate()
		car["id"] = "%s car %d" % [d["id"], i + 1]
		car["mesh"] = "%s/%d" % [mesh, i]
		car["trail"] = i * step
		car["tram"] = d["id"]
		car["turned"] = i == 2  # the rear cab looks back
		out.append(car)
	return out


static func _tram_meshes(mesh: String) -> Array:
	match mesh.get_slice("/", 0):
		"tram_smile": return TramFleet.meshes(TramFleet.Kind.SMILE)
		"tram_pair": return TramFleet.meshes(TramFleet.Kind.PAIR)
		"tram_pair_new": return TramFleet.meshes(TramFleet.Kind.PAIR_NEW)
		"tram_old": return OldTram.vintage_meshes()
		"tram_lit": return RaveShow.tram_meshes("23 PRAGA")
		"tram_lit_back": return RaveShow.tram_meshes("23 BEMOWO")
	return TramFleet.meshes(TramFleet.Kind.CLASSIC)


static func _kind(mesh: String) -> String:
	if mesh.begins_with("tram_"):
		return "tram"
	if mesh in ["person", "walker", "runner", "bride", "photographer", "star_bearer"] or mesh.get_slice("_", 0) in ["fan", "drummer", "crowned", "dragon", "goer0", "goer1", "goer2", "goer3", "angel", "shepherd", "legion", "lung", "banner"]:
		return "person"
	if mesh in ["bus", "plough", "coach"]:
		return "bus"
	if mesh in ["bike", "roadie", "moto", "scooter", "sledge", "mounted"]:
		return "bike"
	if mesh in ["flake", "wurst", "puff", "mat", "yoga_mat", "confetti", "scarf", "scarf_knot", "scarf_fringe", "scarf_pole", "sausages", "sling", "spray", "flash", "flood_pool", "camera_flash", "star_shades", "star_chain", "star_hat", "roof_slab", "roof_burst", "roof_heap", "snow_lump"]:  # snow or paper in the air, a cloth and a mat on the ground are in nobody's way
		return "line"
	if mesh in Norblin.PROPS or mesh in ["glow_pool", "glow_beam"]:  # snow, paint and light on the ground
		return "line"
	if Norblin.owns(mesh):
		return "person"
	return "car" if mesh in ["car", "taxi", "van", "police", "teslo", "teslo_fly", "city_sedan", "city_suv", "city_hatch", "city_van", "ball_float", "mermaid_float", "king_float"] or mesh.begins_with("camel") or mesh.begins_with("player_") or mesh.begins_with("show_") else "thing"


## A mover with its timetable: the second it passes each STEP of its way, from the speeds eased between
## their marks, so where it is at any second is one lookup.
func _mover(d: Dictionary) -> Dictionary:
	var m := d.duplicate()
	m["kind"] = _kind(d["mesh"])
	var road: Dictionary = roads[d["road"]]
	var last := ((road["p"] as PackedVector2Array).size() - 1) * STEP
	m["from"] = clampf(float(d.get("from", 0.0)), 0.0, last)
	m["to"] = clampf(float(d.get("to", last)), 0.0, last)
	var marks: Array = d["speed"]
	var times := PackedFloat32Array([0.0])
	var s: float = m["from"]
	while s < float(m["to"]):
		var v := float(marks[-1][1])
		for k in marks.size():
			if s < float(marks[k][0]):
				v = float(marks[k][1])
				if k > 0:
					v = lerpf(float(marks[k - 1][1]), v, smoothstep(float(marks[k - 1][0]), float(marks[k][0]), s))
				break
		times.append(times[-1] + STEP / maxf(v, 0.1))
		s += STEP
	m["period"] = span
	if d.has("laps"):
		m["period"] = span / float(d["laps"])
		var pace: float = m["period"] / times[-1]
		for i in times.size():
			times[i] *= pace
	m["times"] = times
	var wait: Array = (d.get("wait", [0.0, 0.0]) as Array).duplicate()
	if d.has("stay"):
		wait[1] = fposmod(float(d["stay"]) - float(d["start"]) - float(wait[0]) - times[-1], span)
	m["wait"] = wait
	m["t0"] = -float(d["start"]) if d.has("start") else float(wait[0]) + _when(m, float(d.get("at", m["from"])))
	m["copies"] = 1 if d.has("laps") else ceili((times[-1] + float(wait[0]) + float(wait[1])) / span)
	return m


## Seconds from the start of a mover's way to `s` metres along the road.
static func _when(m: Dictionary, s: float) -> float:
	var times: PackedFloat32Array = m["times"]
	var f := clampf((s - float(m["from"])) / STEP, 0.0, times.size() - 1.001)
	return lerpf(times[int(f)], times[int(f) + 1], f - int(f))


## Copy `k` of a mover at second `t`: metres along its road, or NAN while it is not on its way.
func along(m: Dictionary, k: int, t: float) -> float:
	var times: PackedFloat32Array = m["times"]
	var u := fposmod(t + float(m["t0"]), float(m["period"])) + k * span - float(m["wait"][0])
	if u >= times[-1] + float(m["wait"][1]):
		return NAN
	u = clampf(u, 0.0, times[-1] - 0.0001)
	var i := maxi(times.bsearch(u, false) - 1, 0)
	return float(m["from"]) + (i + (u - times[i]) / maxf(times[i + 1] - times[i], 0.0001)) * STEP


## Everything in the picture at second `t`: [id, kind, mesh, Transform3D, custom Color].
func figures(t: float) -> Array:
	var out := []
	for m in movers:
		var road: Dictionary = roads[m["road"]]
		var reach: float = m.get("reach", REACH[m["kind"]])
		for k: int in m["copies"]:
			var s := along(m, k, t)
			if is_nan(s):
				continue
			s -= float(m.get("trail", 0.0))
			var a := _at(road, s + reach)
			var b := _at(road, s - reach)
			var side := (a - b).cross(Vector3.UP).normalized() * float(m.get("side", 0.0))
			side.y += float(m.get("up", 0.0))
			var fwd := b - a if m.get("back", m.get("turned", false)) else a - b
			if m.has("slide"):
				fwd = fwd.rotated(Vector3.UP, -deg_to_rad(_eased(m["slide"], s)))
			var mesh := str(m["mesh"])
			if m.has("stride"):
				var u := s / float(m["stride"]) + float(m.get("phase", 0.0))
				side.y += float(m.get("bound", 0.28)) * absf(sin(PI * u))
				if m.has("swing"):
					mesh = "%s_p%d" % [mesh.trim_suffix("_a"), roundi(sin(PI * u) * 3.0) + 3]
				elif mesh.ends_with("_a") and int(u) % 2 == 1:
					mesh = mesh.trim_suffix("_a") + "_b"
			var one := _stand((a + b) * 0.5 + side, fwd, 0.0, m)
			if m.has("sway"):
				one *= Transform3D(Basis(Vector3.BACK, deg_to_rad(float(m["sway"][0])) * sin(TAU * float(m["sway"][1]) * t / span)), Vector3.ZERO)
			if m.has("stroke"):
				one *= River.stroke(str(m["mesh"]), TAU * float(m["stroke"]) * t / span + float(m.get("beat", 0.0)))
			out.append([m["id"], m["kind"], mesh, one, _boar_step(m, s) if _is_boar(mesh) else _paint(m)])
	for c in cast:
		if c.has("link"):
			var ends: Array[Vector3] = []
			for f: Array in out:
				if f[0] in c["link"]:
					ends.append((f[3] as Transform3D).origin + Vector3(0.0, 1.2, 0.0))
			if ends.size() == 2:
				var d := ends[1] - ends[0]
				out.append([c["id"], "line", c["mesh"], Transform3D(Basis.looking_at(d) * Basis.from_scale(Vector3(1.0, 1.0, d.length())), (ends[0] + ends[1]) * 0.5), _paint(c)])
			continue
		var f: Variant = _keyed(c, fposmod(t, span))
		var size := _eased(c["size"], fposmod(t, span)) if c.has("size") else 1.0
		for i in int(c.get("flock", 1)) if f != null else 0:
			var one: Transform3D = f
			one.basis = one.basis.scaled(Vector3.ONE * size)
			if i > 0:  # a spiral, each a little higher or lower than the last
				one.origin += Vector3(cos(i * 2.4), 0.45 * sin(i * 1.7), sin(i * 2.4)) * 2.1 * sqrt(i) * size
			if c.has("flap"):
				one.basis *= Basis.from_scale(Vector3(1.0, 1.1 + sin(TAU * (float(c["flap"]) * t / span + i * 0.37)), 1.0))
			if c.has("pose"):
				one *= _boar_pose(c, t)
			out.append([c["id"], c["kind"], c["mesh"], one, _boar_rest(c, t) if _is_boar(c["mesh"]) else _paint(c)])
	return out


static func _is_boar(mesh: String) -> bool:
	return mesh in ["boar", "piglet"]


## A boar's stride at `s` metres along its way, as boar.gdshader reads it. Its speed is constant.
static func _boar_step(m: Dictionary, s: float) -> Color:
	var kind := BoarModels.PIGLET if m["mesh"] == "piglet" else BoarModels.SOW
	var speed := float(m["speed"][-1][1])
	var size := float(m.get("scale", 1.0))
	var key := hash(str(m["id"]))
	return BoarModels.custom(kind, BoarModels.step(fposmod(key * 0.37, 1.0), s, speed, size, kind), BoarModels.gait(speed, size, kind), 0.0,
			kind == BoarModels.PIGLET or key % 2 == 0, fposmod(key * 0.013, 1.0))


## What a boar of the cast does where it stands, in its own measures: "yoga" (nose down, up into the tree), "fall" (the
## same, but it loses its balance), "back" (on its back, rocking), "sit", "graze". boar_herd.gd has the first two for
## the game; here every move closes with the loop.
func _boar_pose(c: Dictionary, t: float) -> Transform3D:
	var k := 0.55 if c["mesh"] == "piglet" else 1.0
	var own := float(hash(str(c.get("on", c["id"]))) % 100) * 0.01
	var sway := sin(TAU * (12.0 * t / span + own))
	match str(c.get("pose", "")):
		"yoga", "fall":
			var u := fposmod(5.0 * t / span, 1.0) * span / 5.0
			var falls: bool = c["pose"] == "fall"
			var up := smoothstep(1.0 + own * 0.25, 1.4 + own * 0.25, u) * (1.0 - smoothstep(4.0, 4.4, u))
			var down := smoothstep(2.0, 2.8, u) * (1.0 - smoothstep(4.0, 4.4, u)) if falls else 0.0
			var a := lerpf(-0.5, 1.4, up) * (1.0 - down)
			var roll := sin(u * (13.0 if falls else 9.0)) * (0.22 if falls else 0.04) * up * (1.0 - down) - PI * 0.5 * down
			var h := (0.38 if a > 0.0 else -0.27) * sin(a) * k
			return Transform3D(Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, a), Vector3(-0.2 * k * down, h + 0.4 * k * down, -0.4 * k * up * (1.0 - down)))
		"dance":  # up on its hind legs when it comes ("hide"), then from side to side, a beat a side at 120 a minute
			var since := float(c["hide"][1]) if c.has("hide") else 0.0
			var rise := smoothstep(since + own * 0.3, since + 0.4 + own * 0.3, t)
			var beat := sin(TAU * t)
			return Transform3D(Basis(Vector3.BACK, 0.3 * beat * rise) * Basis(Vector3.RIGHT, 1.2 * rise), Vector3(0.12 * beat * rise, (0.36 + 0.12 * absf(beat)) * k * rise, 0.0))
		"back":
			return Transform3D(Basis(Vector3.BACK, PI + sway * 0.16), Vector3(0.0, 1.15 * k, 0.0))
		"sit":
			return Transform3D(Basis(Vector3.BACK, sway * 0.05) * Basis(Vector3.RIGHT, 0.62), Vector3(0.0, 0.38 * sin(0.62) * k, 0.0))
	return Transform3D.IDENTITY


## The same boar's legs, nose and coat, as boar.gdshader reads them: on its back it paddles, else only nose and tail move.
func _boar_rest(c: Dictionary, t: float) -> Color:
	var kind := BoarModels.PIGLET if c["mesh"] == "piglet" else BoarModels.SOW
	var key := hash(str(c["id"]))
	var graze := 0.5 + 0.5 * sin(TAU * (5.0 * t / span + key % 7 * 0.1)) if c.get("pose") == "graze" else 0.0
	return BoarModels.custom(kind, fposmod(key % 10 * 0.1 + 15.0 * t / span, 1.0), 0.6 if c.get("pose") == "back" else 0.0, graze, true, fposmod(key * 0.013, 1.0))


## The value at `s` of [[metres, value], ...], eased between the marks and held at both ends.
static func _eased(marks: Array, s: float) -> float:
	for k in marks.size():
		if s < float(marks[k][0]):
			if k == 0:
				return float(marks[0][1])
			return lerpf(float(marks[k - 1][1]), float(marks[k][1]), smoothstep(float(marks[k - 1][0]), float(marks[k][0]), s))
	return float(marks[-1][1])


static func _paint(d: Dictionary) -> Color:
	var c := Color(str(d.get("paint", "#e9e9e6")))
	if d.has("livery"):
		c = FleetLooks.pack_livery(int(d["livery"]))
	c.a = _looks(str(d["mesh"]), float(d.get("shape", 0.0)), hash(str(d["id"])), int(d.get("look", -1)), bool(d.get("winter", false)))
	return c


## What a figure wears, as the number its shader reads: from its own name, so every copy of it is the same
## person, or `look` (the bits of rider_models.gd Run and Ride and of models.gd LOOK_*) for a uniform. The
## part of `shape` after the point is still the trousers.
static func _looks(mesh: String, shape: float, key: int, look: int, winter := false) -> float:
	match mesh:
		"runner": return RiderModels.alpha(look if look >= 0 else RiderModels.runner_look(key)) + fposmod(shape, 1.0)
		"roadie": return RiderModels.alpha(look if look >= 0 else RiderModels.roadie_look(key, false))
		"person", "walker", "sledge", "tow_sledge":
			return 16.0 * (look if look >= 0 else Models.person_look(key, true) if winter else Models.person_look(key) & ~WINTER) + fposmod(shape, 1.0)
		"bike": return RiderModels.city_alpha(int(shape), key, false)
		"scooter": return RiderModels.roller_alpha(int(shape), key)
		"moto": return float(int(shape) | MotoModels.rider_bits(key))
	return shape


## The stride and the pedals. Everyone's own moment comes from what he wears, not from his place in the list
## (rider_models.gd's material): the list closes up when somebody leaves it, and all legs would jump.
static func _gait() -> ShaderMaterial:
	var m := RiderModels.material().duplicate() as ShaderMaterial
	var mine := "float at = float(INSTANCE_ID) * 1.7"
	if m.shader.code.count(mine) != 1:
		push_error("still_reel: actor.gdshader's gait has changed; legs will jump when somebody leaves")
	var shader := Shader.new()
	shader.code = m.shader.code.replace(mine, "float at = floor(INSTANCE_CUSTOM.a / 16.0) * 1.7")
	m.shader = shader
	return m


## Upright people, cars and bikes pitched to the slope.
static func _stand(at: Vector3, fwd: Vector3, lean: float, d: Dictionary) -> Transform3D:
	if d["kind"] in ["person", "thing"]:
		fwd.y = 0.0
	var basis := Basis.looking_at(fwd.normalized()) if fwd.length() > 0.001 else Basis.IDENTITY
	return Transform3D(basis * Basis(Vector3.RIGHT, deg_to_rad(-lean)) * Basis.from_scale(Vector3.ONE * float(d.get("scale", 1.0))), at)


## A posed figure at second `t` between its keys (the last flows into the first), or null while hidden.
func _keyed(c: Dictionary, t: float) -> Variant:
	var hide: Array = c.get("hide", [])
	if hide.size() == 2:
		var gone := t >= float(hide[0])
		var back := t >= float(hide[1])
		if (gone and not back) if float(hide[0]) < float(hide[1]) else (gone or not back):
			return null
	var keys: Array = c["keys"]
	var a: Array = keys[-1]
	var b: Array = keys[0]
	var ta := float(a[0]) - span
	var tb := float(b[0])
	for i in keys.size():
		if t >= float(keys[i][0]):
			a = keys[i]
			b = keys[(i + 1) % keys.size()]
			ta = float(a[0])
			tb = float(b[0]) + (span if i == keys.size() - 1 else 0.0)
	var u := clampf((t - ta) / maxf(tb - ta, 0.001), 0.0, 1.0)
	if not c.get("linear", false):
		u = smoothstep(0.0, 1.0, u)
	var p := Vector2(a[1], a[2]).lerp(Vector2(b[1], b[2]), u)
	var yaw := lerp_angle(deg_to_rad(a[3]), deg_to_rad(b[3]), u)
	var y: float = c["level"] if c["fixed"] else _height(p, float(c["level"]))
	y += lerpf(a[5] if a.size() > 5 else 0.0, b[5] if b.size() > 5 else 0.0, u)
	yaw += TAU * float(c.get("spin", 0.0)) * t / span
	return _stand(Vector3(p.x, y, p.y), Vector3(sin(yaw), 0.0, -cos(yaw)), lerpf(a[4], b[4], u), c)


# --- drawing ---------------------------------------------------------------------------------

## The traffic, bike and people meshes the city uses, and the few a reel needs of its own.
static func _mesh(id: String) -> ArrayMesh:
	if id in MatchShow.IDS:
		return MatchShow.mesh(id)
	if id in MatchUltras.CAST:
		return MatchUltras.sausages()
	if id.begins_with("tram_"):
		return _tram_meshes(id)[int(id.get_slice("/", 1))]
	if id in Winter.IDS:
		return Winter.mesh(id)
	if id in Square.IDS:
		return Square.mesh(id)
	if id in River.IDS:
		return River.mesh(id)
	if id in Evening.IDS:
		return Evening.mesh(id)
	if id in Knit.IDS:
		return Knit.mesh(id)
	if id in Rally.IDS:
		return Rally.mesh(id)
	if Norblin.owns(id):
		return Norblin.mesh(id)
	if id in Future.IDS:
		return Future.mesh(id)
	if id in Praga.IDS:
		return Praga.mesh(id)
	if id in Hotel.IDS:
		return Hotel.mesh(id)
	if id.begins_with("show_"):  # the colourful cars made for the reels (show_cars.gd)
		return (load("res://scripts/show_cars.gd") as GDScript).call("mesh", id.trim_prefix("show_").get_slice("#", 0), "#" + id.get_slice("#", 1) if "#" in id else "")
	match id:
		"moto": return MotoModels.bike_mesh()
		"walker": return PeopleModels.walker_mesh()
		"runner": return RiderModels.runner_mesh()
		"roadie": return RiderModels.roadie_mesh()
		"police": return Models.police_mesh()
		"car": return Models.traffic_mesh(0)
		"taxi": return Models.traffic_mesh(1)
		"van": return Models.traffic_mesh(2, true)  # the couriers' names are only on the rich one
		"bus": return Models.bus_mesh()
		"bird": return _boxes([[Vector3(0.0, 0.0, 0.0), Vector3(0.24, 0.18, 0.7), ""], [Vector3(0.3, 0.08, 0.0), Vector3(0.4, 0.05, 0.36), ""],
				[Vector3(-0.3, 0.08, 0.0), Vector3(0.4, 0.05, 0.36), ""], [Vector3(0.66, 0.2, 0.06), Vector3(0.36, 0.05, 0.26), ""],
				[Vector3(-0.66, 0.2, 0.06), Vector3(0.36, 0.05, 0.26), ""]])
		"sprinkler": return _sprinkler()
		"ladder": return _boxes([[Vector3(0.3, 1.35, 0.0), Vector3(0.06, 0.06, 2.6), "#c9a26a"], [Vector3(0.3, 1.6, 0.0), Vector3(0.06, 0.06, 2.6), "#c9a26a"],
				[Vector3(0.3, 1.47, -0.8), Vector3(0.05, 0.3, 0.05), "#c9a26a"], [Vector3(0.3, 1.47, 0.0), Vector3(0.05, 0.3, 0.05), "#c9a26a"],
				[Vector3(0.3, 1.47, 0.8), Vector3(0.05, 0.3, 0.05), "#c9a26a"]])
		"bike": return RiderModels.city_mesh()
		"scooter": return RiderModels.roller_mesh()
		"dog": return CityLife.dog_mesh()
		"umbrella": return Models.umbrella_mesh()
		"bride": return _bride()
		"balloons": return _balloons()
		"piano": return _piano()
		"hoist": return _hoist()
		"kite": return _kite("#f8f8f4", "#e8283c")
		"kite_sun": return _kite("#ffd21f", "#f08a2c")
		"moon": return _moon()
		"laundry": return _laundry()
		"deckchair": return _deckchair(false)
		"deckchair_taken": return _deckchair(true)
		"meadow_stage": return _meadow_stage()
		"yoga_mat": return _boxes([[Vector3(0.0, 0.04, 0.0), Vector3(0.75, 0.05, 1.9), ""]])
		"daffodils": return _daffodils()
		"balloon_boar": return _balloon_boar(false)
		"balloon_boar_winter": return _balloon_boar(true)  # the same one in a red hat and a scarf
		"kayak": return _boxes([[Vector3.ZERO, Vector3(0.62, 0.3, 2.6), "#f8f8f4"], [Vector3(0.0, 0.03, 0.0), Vector3(0.34, 0.24, 4.4), "#f8f8f4"],
				[Vector3(0.0, 0.14, 0.2), Vector3(0.36, 0.06, 0.9), "#26282e"]])
		"line": return _boxes([[Vector3.ZERO, Vector3(0.05, 0.05, 1.0), "#f4f4f0"]])
		"rope": return _boxes([[Vector3.ZERO, Vector3(0.34, 0.34, 1.0), "#f4e9c8"]])
		"speck": return _boxes([[Vector3.ZERO, Vector3.ONE * 0.1, "#f4e9c8"]])  # a rope's end
		"photographer": return _photographer()
		"orange_load", "oranges", "crates": return _fruit(id)
		"ring": return _ring()
		"orange_balloon": return _orange_balloon()
		"cradle": return _boxes([[Vector3(0.0, 0.1, 0.0), Vector3(4.6, 0.2, 1.1), "#c8322c"], [Vector3(0.0, 0.7, 0.5), Vector3(4.6, 1.0, 0.1), "#e8402f"],
				[Vector3(0.0, 0.7, -0.5), Vector3(4.6, 1.0, 0.1), "#e8402f"], [Vector3(-2.2, 4.4, 0.0), Vector3(0.12, 8.0, 0.12), "#30343a"],
				[Vector3(2.2, 4.4, 0.0), Vector3(0.12, 8.0, 0.12), "#30343a"], [Vector3(-1.0, 1.35, 0.0), Vector3(0.5, 1.1, 0.4), "#f2c230"],
				[Vector3(-1.0, 2.0, 0.0), Vector3(0.3, 0.3, 0.3), "#e2b48c"], [Vector3(1.1, 1.35, 0.0), Vector3(0.5, 1.1, 0.4), "#f2c230"],
				[Vector3(1.1, 2.0, 0.0), Vector3(0.3, 0.3, 0.3), "#e2b48c"]])
	return PeopleModels.poses_mesh()


## A bride seen from high above: a white dress wide at the hem, a veil down her back, a bunch of flowers.
static func _bride() -> ArrayMesh:
	var s := Models.Shape.new()
	var white := Models.fin(Color("#f8f8f4"))
	var skin := Models.fin(Color("#e2b48c"))
	for k: Array in [[0.12, 0.98], [0.36, 0.82], [0.6, 0.62], [0.84, 0.44]]:
		s.box(Vector3(0.0, k[0], 0.06), Vector3(k[1], 0.24, k[1]), white)
	s.box(Vector3(0.0, 1.2, 0.0), Vector3(0.38, 0.5, 0.25), white)
	s.box(Vector3(0.0, 1.58, 0.0), Vector3(0.25, 0.26, 0.25), skin)
	s.box(Vector3(0.0, 1.72, 0.02), Vector3(0.28, 0.09, 0.29), Models.fin(Color("#5a3a22")))
	s.box(Vector3(0.0, 1.32, 0.2), Vector3(0.42, 0.84, 0.05), white)
	for x: float in [-0.23, 0.23]:
		s.box(Vector3(x, 1.18, -0.12), Vector3(0.09, 0.1, 0.36), skin)
	s.box(Vector3(0.0, 1.18, -0.34), Vector3(0.26, 0.2, 0.2), Models.fin(Color("#e8476a")))
	return s.mesh()


## Boxes of [centre, size, colour] ("" takes the instance's paint).
static func _boxes(list: Array) -> ArrayMesh:
	var s := Models.Shape.new()
	for k: Array in list:
		s.box(k[0], k[1], Models.fin(Color.WHITE, Models.PAINT) if k[2] == "" else Models.fin(Color(str(k[2]))))
	return s.mesh()


## A bunch of balloons over a hand 1.2 m up, on a string.
static func _balloons() -> ArrayMesh:
	var list := [[Vector3(0.0, 1.9, 0.0), Vector3(0.03, 1.5, 0.03), "#f4f4f0"]]
	var at := [Vector3(0, 3.7, 0), Vector3(0.55, 3.3, 0.1), Vector3(-0.5, 3.35, 0.25), Vector3(0.1, 3.2, -0.55), Vector3(-0.15, 3.05, 0.6),
			Vector3(0.4, 2.8, -0.3), Vector3(-0.35, 2.75, -0.2)]
	var tint := ["#e8283c", "#ff7fa8", "#f8f8f4", "#e8283c", "#ff7fa8", "#f8f8f4", "#e8283c"]
	for i in at.size():
		list.append([at[i], Vector3(0.5, 0.62, 0.5), tint[i]])
		list.append([at[i], Vector3(0.62, 0.4, 0.4), tint[i]])
		list.append([at[i], Vector3(0.4, 0.4, 0.62), tint[i]])
	return _boxes(list)


## A washing line between two poles on a balcony: small things of different shape and colour, so that it
## reads as washing from a reel's height (big white sheets read as stickers, F 2026-12-23).
static func _laundry() -> ArrayMesh:
	var list := [[Vector3(-1.55, -0.55, 0.0), Vector3(0.06, 1.2, 0.06), "#8a8d91"], [Vector3(1.55, -0.55, 0.0), Vector3(0.06, 1.2, 0.06), "#8a8d91"],
			[Vector3.ZERO, Vector3(3.1, 0.05, 0.05), "#e9e9e6"]]
	for k: Array in [[-1.2, 0.5, 0.8, "#f8f8f4"], [0.05, 0.42, 0.6, "#e8b23a"], [0.55, 0.3, 0.9, "#3f6fb0"], [1.05, 0.5, 0.65, ""]]:
		list.append([Vector3(k[0], -0.03 - k[2] * 0.5, 0.0), Vector3(k[1], k[2], 0.05), k[3]])
	list.append([Vector3(-0.5, -0.2, 0.0), Vector3(0.72, 0.24, 0.05), ""])  # a shirt: the sleeves, then the body
	list.append([Vector3(-0.5, -0.4, 0.0), Vector3(0.42, 0.72, 0.06), ""])
	return _boxes(list)


## A wooden deckchair, its canvas in the instance's paint, empty or with somebody lying back in it.
static func _deckchair(taken: bool) -> ArrayMesh:
	var list := [[Vector3(-0.34, 0.2, 0.0), Vector3(0.06, 0.4, 1.3), "#c9a26a"], [Vector3(0.34, 0.2, 0.0), Vector3(0.06, 0.4, 1.3), "#c9a26a"]]
	for i in 5:  # the canvas climbs from the feet to the head
		list.append([Vector3(0.0, 0.34 + 0.05 * i * i, -0.5 + 0.27 * i), Vector3(0.6, 0.08, 0.3), ""])
	if taken:
		list.append_array([[Vector3(0.0, 0.5, -0.62), Vector3(0.3, 0.14, 0.75), "#35506e"], [Vector3(0.0, 0.8, 0.12), Vector3(0.42, 0.26, 0.55), "#e9e2d0"],
				[Vector3(0.0, 1.2, 0.5), Vector3(0.24, 0.26, 0.26), "#e2b48c"], [Vector3(0.0, 1.32, 0.56), Vector3(0.27, 0.12, 0.28), "#4a3222"]])
	return _boxes(list)


## A low wooden stage on a lawn: two loudspeakers, a keyboard, a double bass, a string of paper flags behind. It plays towards -z.
static func _meadow_stage() -> ArrayMesh:
	var list := [[Vector3(0.0, 0.2, 0.0), Vector3(6.4, 0.4, 4.0), "#c39a63"], [Vector3(0.0, 0.42, 0.2), Vector3(4.6, 0.04, 2.4), "#b2483c"],
			[Vector3(-1.7, 1.25, -0.6), Vector3(1.3, 0.12, 0.4), "#26282e"], [Vector3(-1.7, 0.8, -0.6), Vector3(0.1, 0.8, 0.1), "#26282e"],
			[Vector3(0.55, 1.1, -0.35), Vector3(0.6, 1.0, 0.3), "#8a4a24"], [Vector3(0.55, 1.95, -0.35), Vector3(0.1, 0.8, 0.1), "#5a3018"]]
	for x: float in [-2.9, 2.9]:
		list.append([Vector3(x, 1.1, -1.5), Vector3(0.6, 1.4, 0.55), "#26282e"])
		list.append([Vector3(x, 1.9, 1.8), Vector3(0.1, 3.2, 0.1), "#c9a26a"])
	var flags := ["#ffd21f", "#f8f8f4", "#ef6a4c", "#38a3c9"]
	for i in 12:
		var u := (i + 0.5) / 12.0
		list.append([Vector3(lerpf(-2.9, 2.9, u), 3.35 - 2.2 * u * (1.0 - u), 1.8), Vector3(0.36, 0.42, 0.05), flags[i % 4]])
	return _boxes(list)


## A bunch of yellow daffodils laid on the ground.
static func _daffodils() -> ArrayMesh:
	var list := [[Vector3(0.0, 0.1, 0.35), Vector3(0.22, 0.12, 0.6), "#4f8f3f"]]
	for i in 9:
		var at := Vector3((i % 3 - 1) * 0.2, 0.18 + 0.06 * (i % 2), (floori(i / 3.0) - 1) * 0.18 - 0.1)
		list.append([at, Vector3(0.17, 0.12, 0.17), "#ffd21f"])
		list.append([at + Vector3.UP * 0.08, Vector3(0.08, 0.08, 0.08), "#f08a2c"])
	return _boxes(list)


## The art centre's inflatable wild boar: the game's boar (boar_models.gd) as pink foil, blown up fat on short
## legs, its tusks and eyes kept; at scale 1 it is an animal's size, a reel draws it house high.
static func _balloon_boar(winter: bool) -> ArrayMesh:
	var from := BoarModels.mesh().surface_get_arrays(0)
	var pts: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
	var tint: PackedColorArray = from[Mesh.ARRAY_COLOR]
	var order: PackedInt32Array = from[Mesh.ARRAY_INDEX]
	var s := Models.Shape.new()
	for i in range(0, order.size(), 3):
		var q: Array[Vector3] = []
		for k in 3:
			var v := pts[order[i + k]]
			var fat := 1.22 + 0.22 * sin(clampf(v.y / 1.1, 0.0, 1.0) * PI)
			q.append(Vector3(v.x * fat, v.y if v.y > 0.45 else lerpf(0.2, 0.45, v.y / 0.45), v.z))
		var c := tint[order[i]]
		var light := c.get_luminance()
		if light < 0.55 and light > 0.03:  # the coat, the mane and the snout: three pinks by how dark they are
			c = Color("#d8327f") if light < 0.06 else (Color("#ff5c9e") if light < 0.25 else Color("#ff9cc4"))
		var out := (q[2] - q[0]).cross(q[1] - q[0]).normalized()
		s.tri(q[0], q[1], q[2], Models.fin(c), out)
	if winter:
		for k in 4:  # the scarf's stripes, round the neck, and its end on the chest
			var ink := Models.fin(Color("#d8202c") if k % 2 == 0 else Color("#f8f8f4"))
			s.box(Vector3(0.0, 0.62, -0.32 + 0.06 * k), Vector3(1.02, 0.7, 0.06), ink)
			s.box(Vector3(0.34, 0.22 - 0.09 * k, -0.42), Vector3(0.22, 0.09, 0.08), ink)
		var tip := Transform3D(Basis(Vector3.BACK, -0.35), Vector3(0.0, 1.06, -0.58)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.7), Vector3.ZERO)
		s.box(tip * Vector3(0.0, 0.04, 0.0), Vector3(0.66, 0.15, 0.6), Models.fin(Color("#f8f8f4")))
		for k in 4:
			var wide := 0.5 - 0.12 * k
			s.box(tip * Vector3(0.05 * k * k * 0.5, 0.2 + 0.17 * k, 0.0), Vector3(wide, 0.18, wide), Models.fin(Color("#d8202c")))
		s.box(tip * Vector3(0.36, 0.84, 0.0), Vector3.ONE * 0.2, Models.fin(Color("#f8f8f4")))
	return s.mesh()


## A lawn sprinkler: three arcs of drops that turn with it.
static func _sprinkler() -> ArrayMesh:
	var list := [[Vector3(0.0, 0.2, 0.0), Vector3(0.12, 0.4, 0.12), "#3a4048"]]
	for arm in 3:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * arm / 3.0)
		for i in range(1, 12):
			var u := i / 11.0
			var at := way.rotated(Vector3.UP, -0.5 * u) * 4.6 * u + Vector3.UP * (0.4 + 5.6 * u * (1.0 - u))
			list.append([at, Vector3.ONE * lerpf(0.14, 0.3, u), "#e4f4ff"])
	return _boxes(list)


## A white grand piano (a black one is lost before a shaded wall) on the hoist's yellow platform, its lid up, facing the street.
static func _piano() -> ArrayMesh:
	return _boxes([[Vector3(0.0, -0.08, 0.0), Vector3(2.3, 0.14, 1.7), "#e8a020"], [Vector3(-0.8, 0.4, -0.5), Vector3(0.14, 0.8, 0.14), "#f6f3ea"],
			[Vector3(0.8, 0.4, -0.5), Vector3(0.14, 0.8, 0.14), "#f6f3ea"], [Vector3(0.0, 0.4, 0.6), Vector3(0.14, 0.8, 0.14), "#f6f3ea"],
			[Vector3(0.0, 0.95, -0.2), Vector3(1.9, 0.36, 1.0), "#f6f3ea"], [Vector3(-0.3, 0.95, 0.5), Vector3(1.2, 0.36, 0.6), "#f6f3ea"],
			[Vector3(0.0, 0.9, -0.78), Vector3(1.5, 0.1, 0.2), "#1a1a1c"], [Vector3(-0.9, 1.55, 0.1), Vector3(0.1, 0.95, 1.3), "#ffffff"]])


## A theatre's golden crescent moon, 2.8 m tall, carried upright.
static func _moon() -> ArrayMesh:
	var list := []
	for i in 11:
		var a := lerpf(-1.25, 1.25, i / 10.0)
		var thick := 0.75 * cos(a) + 0.12
		list.append([Vector3(0.0, 1.4 + 1.4 * sin(a), 0.9 - 1.25 * cos(a) + thick * 0.3), Vector3(0.14, 0.42, thick), "#f2c230"])
	return _boxes(list)


## The mover's ladder: two yellow rails with rungs, 17 m, leaned by its keys.
static func _hoist() -> ArrayMesh:
	var list := [[Vector3(-0.5, 8.5, 0.0), Vector3(0.16, 17.0, 0.2), "#f2c230"], [Vector3(0.5, 8.5, 0.0), Vector3(0.16, 17.0, 0.2), "#f2c230"]]
	for i in 17:
		list.append([Vector3(0.0, i + 0.5, 0.0), Vector3(1.0, 0.1, 0.1), "#c79a1c"])
	return _boxes(list)


## A diamond kite of `top` colour with a `tail`, its face to whoever holds it: white and red, or the sunny yellow one.
static func _kite(top: String, tail: String) -> ArrayMesh:
	var list := []
	for i in 9:
		var y := -1.2 + i * 0.3
		var w := 2.1 * (1.0 - absf(y - 0.3) / 1.6)
		list.append([Vector3(0.0, y, 0.0), Vector3(maxf(w, 0.2), 0.3, 0.08), top if y > 0.2 else tail])
	for i in 6:
		list.append([Vector3(0.12 * (1 if i % 2 == 0 else -1), -1.6 - i * 0.35, 0.0), Vector3(0.34, 0.16, 0.06), tail if i % 2 == 0 else top])
	return _boxes(list)


## The market's oranges (drawn far too big, or a reel's height loses them): the load on a van's roof, some rolling
## on the road, or a tower of crates in front of whoever carries it.
static func _fruit(id: String) -> ArrayMesh:
	var list := []
	var orange := ["#f58a1c", "#ff9d2e", "#e87812"]
	if id == "oranges":
		for i in 11:
			var at := Vector3(cos(i * 2.4), 0.0, sin(i * 2.4) * 1.5) * 0.62 * sqrt(i)
			list.append([at + Vector3.UP * 0.3, Vector3(0.6, 0.6, 0.6), orange[i % 3]])
		return _boxes(list)
	if id == "crates":
		for i in 4:
			list.append([Vector3(0.05 * (i % 2), 0.85 + i * 0.42, 0.0), Vector3(0.9, 0.32, 0.65), "#b98a4e"])
			list.append([Vector3(0.05 * (i % 2), 1.03 + i * 0.42, 0.0), Vector3(0.78, 0.14, 0.54), orange[0] if i % 2 == 0 else "#5aa53a"])
		return _boxes(list)
	list.append([Vector3(0.0, 2.3, 0.4), Vector3(1.9, 0.3, 3.9), "#9a6a34"])
	for layer in 3:
		var n := 5 - layer
		for i in n * (n + 4):
			var at := Vector3((i % n - (n - 1) * 0.5) * 0.37, 2.58 + layer * 0.3, 0.4 + (i / n - (n + 3) * 0.5) * 0.42)
			list.append([at, Vector3(0.38, 0.38, 0.4), orange[(i * 2 + layer) % 3]])
	return _boxes(list)


## A hot-air balloon made as an orange, 17 m across, with its leaf and the basket: the market's advertisement.
static func _orange_balloon() -> ArrayMesh:
	var s := Models.Shape.new()
	var tint := [Models.fin(Color("#f58a1c")), Models.fin(Color("#ff9d2e"))]
	var at := func(ring: int, seg: int) -> Vector3:
		var a := PI * ring / 10.0
		var b := TAU * seg / 14.0
		return Vector3(sin(a) * cos(b) * 8.5, 8.0 * cos(a) + 16.0, sin(a) * sin(b) * 8.5)
	for ring in 10:
		for seg in 14:
			var p: Array[Vector3] = [at.call(ring, seg), at.call(ring, seg + 1), at.call(ring + 1, seg + 1), at.call(ring + 1, seg)]
			var out := (p[0] + p[2]) * 0.5 - Vector3(0.0, 16.0, 0.0)
			var f: Array = tint[(ring + seg) % 2]
			if ring > 0:
				s.tri(p[0], p[1], p[2], f, out)
			if ring < 9:
				s.tri(p[0], p[2], p[3], f, out)
	s.box(Vector3(0.0, 24.6, 0.0), Vector3(0.8, 1.6, 0.8), Models.fin(Color("#6b4a26")))
	s.box(Vector3(2.0, 24.8, 0.0), Vector3(4.0, 0.4, 2.2), Models.fin(Color("#3d9a3a")))
	s.box(Vector3(0.0, 2.0, 0.0), Vector3(2.2, 1.6, 2.2), Models.fin(Color("#8a5a2c")))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			s.box(Vector3(x * 1.2, 5.6, z * 1.2), Vector3(0.14, 6.0, 0.14), Models.fin(Color("#5a3a1c")))
	return s.mesh()


## A boxing ring on the square, 6 m: the white canvas, a red and a blue corner, three ropes.
static func _ring() -> ArrayMesh:
	var list := [[Vector3(0.0, 0.45, 0.0), Vector3(6.4, 0.9, 6.4), "#2b3f73"], [Vector3(0.0, 0.94, 0.0), Vector3(6.2, 0.1, 6.2), "#f1efe6"]]
	for i in 4:
		var x := -3.0 if i in [0, 3] else 3.0
		var z := -3.0 if i < 2 else 3.0
		list.append([Vector3(x, 1.7, z), Vector3(0.3, 1.6, 0.3), ["#e0202c", "#f4f4f0", "#2257d6", "#f4f4f0"][i]])
		for k in 3:
			var size := Vector3(6.0, 0.07, 0.07) if i % 2 == 0 else Vector3(0.07, 0.07, 6.0)
			var at := Vector3(0.0, 1.4 + k * 0.4, z) if i % 2 == 0 else Vector3(x, 1.4 + k * 0.4, 0.0)
			list.append([at, size, ["#e0202c", "#f4f4f0", "#2257d6"][k]])
	return _boxes(list)


## The photographer: dark clothes, both arms up to a camera at the eye.
static func _photographer() -> ArrayMesh:
	var s := Models.Shape.new()
	var dark := Models.fin(Color("#26282e"))
	for x: float in [-0.11, 0.11]:
		s.box(Vector3(x, 0.43, x), Vector3(0.17, 0.86, 0.22), Models.fin(Color("#3d4b5c")))
		s.box(Vector3(x * 2.3, 1.42, -0.2), Vector3(0.12, 0.13, 0.46), dark)
	s.box(Vector3(0.0, 1.15, 0.0), Vector3(0.46, 0.62, 0.28), dark)
	s.box(Vector3(0.0, 1.58, 0.0), Vector3(0.26, 0.26, 0.26), Models.fin(Color("#e2b48c")))
	s.box(Vector3(0.0, 1.72, 0.02), Vector3(0.28, 0.08, 0.3), Models.fin(Color("#2a211b")))
	s.box(Vector3(0.0, 1.56, -0.3), Vector3(0.24, 0.17, 0.3), Models.fin(Color("#121214")))
	return s.mesh()


## Takes the map's parked cars at "clear" away once their part of the city is in.
func _clear_bays() -> void:
	if _clear.is_empty() or _map == null:
		return
	for root in _map.find_children("*", "Node3D", true, false):
		var lists: Dictionary = root.get_meta(&"soft_cars", {})
		var cars: PackedFloat64Array = lists.get("cars", PackedFloat64Array()) + lists.get("guard", PackedFloat64Array())
		for o in range(0, cars.size(), MapBuilder.CAR_STRIDE):
			for at: Array in _clear.duplicate():
				if cars[o + 4] > 0.5 and Vector2(cars[o], cars[o + 1]).distance_to(Vector2(at[0], at[1])) < 0.5 and _hide_car(root, cars, o):
					_clear.erase(at)
					print("still reel: the bay at %.1f, %.1f is free" % at)


## Sinks one parked car of a sector (`o`: its place in the sector's list, map_builder.gd "soft_cars").
static func _hide_car(root: Node, cars: PackedFloat64Array, o: int) -> bool:
	for c in root.get_children():
		var mmi := c as MultiMeshInstance3D
		if mmi != null and mmi.get_meta(MapBuilder.PARKED_TILE, Vector2i(1 << 30, 0)) == Vector2i(int(cars[o + 5]), int(cars[o + 6])):
			mmi.multimesh.set_instance_transform(int(cars[o + 7]), Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(cars[o], cars[o + 3] - 20.0, cars[o + 1])))
			return true
	return false


## One MultiMesh per mesh (a player's car is nodes: its paint is in its mesh), as many as can be on their way at once.
## The marks as one sheet of thin ribbons just over the deck, paler at both ends: what bicycles leave where they brake.
func _tyre_marks(marks: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for v: Array in marks:
		var n := v.size() / 2
		var line: Array[Vector3] = []
		for i in n:
			line.append(Vector3(v[i * 2], _level(Vector2(v[i * 2], v[i * 2 + 1]), "top") + 0.16, v[i * 2 + 1]))
		for i in n - 1:
			var side := (line[i + 1] - line[i]).cross(Vector3.UP).normalized() * 0.075
			for k: Array in [[i, -1.0], [i + 1, 1.0], [i + 1, -1.0], [i, -1.0], [i, 1.0], [i + 1, 1.0]]:
				st.set_color(Color("#77726a") if k[0] > 0 and k[0] < n - 1 else Color("#a39d93"))
				st.add_vertex(line[k[0]] + side * float(k[1]))
	var sheet := MeshInstance3D.new()
	sheet.name = "TyreMarks"
	sheet.mesh = st.commit()
	var ink := StandardMaterial3D.new()
	ink.vertex_color_use_as_albedo = true
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.roughness = 1.0
	sheet.material_override = ink
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sheet)


func _build_pools() -> void:
	var gait: ShaderMaterial = null
	var most := {}
	for m in movers:
		if m.has("swing"):
			for k in 7:
				var pose := "%s_p%d" % [str(m["mesh"]).trim_suffix("_a"), k]
				most[pose] = int(most.get(pose, 0)) + int(m["copies"])
			continue
		for mesh: String in [m["mesh"], str(m["mesh"]).trim_suffix("_a") + "_b"] if str(m["mesh"]).ends_with("_a") else [m["mesh"]]:
			most[mesh] = int(most.get(mesh, 0)) + int(m["copies"])
	for c in cast:
		most[c["mesh"]] = int(most.get(c["mesh"], 0)) + int(c.get("flock", 1))
	for id: String in most:
		if id.begins_with("player_"):
			_pools[id] = {"nodes": _hero_nodes(id, most[id])}
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = BoarModels.mesh() if _is_boar(id) else _mesh(id)
		mm.instance_count = most[id]
		InstanceBuffers.whiten(mm)
		# A box of its own: instances start at the origin, or the whole pool is culled away from it.
		mm.custom_aabb = AABB(Vector3(-5000.0, -200.0, -5000.0), Vector3(10000.0, 600.0, 10000.0))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		var mat := BoarModels.material() if _is_boar(id) else Models.material()
		if id in ["walker", "runner", "roadie", "bike", "scooter"]:
			if gait == null:
				gait = _gait()
			mat = gait
		elif id in Evening.GLOWS:
			mat = Models.glow_material()
			Evening.light(mmi, mm, id)
		elif id in Rally.GLOWS:
			mat = Models.glow_material()
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.set_instance_shader_parameter(&"soft_fan", true)
		mmi.material_override = Knit.material(id) if id in Knit.IDS and Knit.material(id) != null else mat
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		if _is_boar(id):
			mmi.layers |= BOAR_LIGHT
		add_child(mmi)
		_pools[id] = {"mm": mm}


func _hero_nodes(id: String, n: int) -> Array:
	var paint := "#d72b29"
	for m in movers:
		if m["mesh"] == id:
			paint = str(m.get("paint", paint))
	var parts := Models.player_meshes(Models.fin(Color(paint), Models.HERO, 1.0), Models.fin(Color("#f2efe6"), Models.HERO, 0.3), id)
	var out := []
	for i in n:
		var car := Node3D.new()
		for mesh in parts:
			var part := MeshInstance3D.new()
			part.mesh = mesh
			part.material_override = Models.material()
			car.add_child(part)
		add_child(car)
		out.append(car)
	return out


func _place(t: float) -> void:
	if _show != null:
		_show.call("pose", fposmod(t, span) if _show is RaveShow or _show is LiftShow else fposmod(t + 8.0, span) - 8.0)  # the lead-in before the first second is before the show
	for l: Array in _lamps:
		(l[0] as OmniLight3D).light_energy = _eased(l[1], fposmod(t, span))
	var used := {}
	var cam := get_viewport().get_camera_3d()
	if cam != null and has_node("TyreMarks"):
		(get_node("TyreMarks") as Node3D).position = cam.global_basis.z * 0.45  # as the cars below: the drawn deck leans to the camera
	for f: Array in figures(t):
		var pool: Dictionary = _pools[f[2]]
		if str(f[2]).begins_with("show_") and cam != null:
			(f[3] as Transform3D).origin += cam.global_basis.z * 0.45  # towards the camera, or the drawn road covers its tyres
		var i := int(used.get(f[2], 0))
		used[f[2]] = i + 1
		if pool.has("nodes"):
			(pool["nodes"][i] as Node3D).transform = f[3]
		else:
			(pool["mm"] as MultiMesh).set_instance_transform(i, f[3])
			(pool["mm"] as MultiMesh).set_instance_custom_data(i, f[4])
	for id: String in _pools:
		var n := int(used.get(id, 0))
		if _pools[id].has("nodes"):
			for i in (_pools[id]["nodes"] as Array).size():
				(_pools[id]["nodes"][i] as Node3D).visible = i < n
		else:
			(_pools[id]["mm"] as MultiMesh).visible_instance_count = n


# --- checks ----------------------------------------------------------------------------------

## The layout's faults, in words: what is in another's way, at which second, and what jumps when the loop closes.
func faults() -> PackedStringArray:
	var out := PackedStringArray()
	var seen := {}
	var ids := {}
	for m in movers + cast:
		ids[m["id"]] = true
	for m: Dictionary in movers + cast:
		if m.has("on"):
			if not ids.has(m["on"]):  # a sledge whose boar was left out glides by itself
				out.append("%s rides on %s, who is not in the cast" % [m["id"], m["on"]])
			seen["%s and %s" % [m["on"], m["id"]]] = true
			seen["%s and %s" % [m["id"], m["on"]]] = true
	var air := {}
	for m: Dictionary in movers + cast:
		if m.get("air", false):
			air[m["id"]] = true
	for n in range(first_frame, last_frame, 3):
		var figs := figures(n / fps).filter(func(f: Array) -> bool: return not air.has(f[0]))
		# Only a car, a bus or a bike can be in the way, so a crowd of thousands is not compared with itself.
		for i in figs.size():
			if not figs[i][1] in SOLID:
				continue
			for j in figs.size():
				if j == i or (j < i and figs[j][1] in SOLID) or not _touch(figs[i], figs[j]):
					continue
				var pair := "%s and %s" % [figs[mini(i, j)][0], figs[maxi(i, j)][0]]
				if not seen.has(pair):
					seen[pair] = true
					var at: Vector3 = (figs[mini(i, j)][3] as Transform3D).origin
					out.append("%s touch at %.1f s (%.1f, %.1f)" % [pair, n / fps, at.x, at.z])
	for c in cast:
		if float(c.get("level", 0.0)) < -100.0:
			out.append("%s has no roof under its first key" % c["id"])
	out.append_array(jumps())
	out.append_array(pops())
	out.append_array(crossings())
	return out


## Who walks, runs or drives through a fence, a wall or a house (F 2026-12-23, the dogs of the first draft). What is on
## another level (the bridge over its tunnel walls) or in the air is not at the fence.
func crossings() -> PackedStringArray:
	var out := PackedStringArray()
	if _map == null or view.size() != 6:
		return out
	# The fences as they are drawn, with the gaps cut for the paths. The prebuilt city's own data leaves the walls and
	# houses out: the baked map file has them (videos run from the project).
	var city: Dictionary = _map.get("data")
	var drawn: Array = city.get("cut_walls", city.get("lines", []))
	if not city.has("walls"):
		var whole: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
		city = whole if whole is Dictionary else {}
	var fences := []  # [a, b, bottom, top]; NAN: from the ground
	for l: Dictionary in drawn:
		_fence(fences, l["p"], [], [])
	for l: Dictionary in city.get("walls", []):
		_fence(fences, l["p"], l.get("b", []), l.get("t", []))
	for l: Dictionary in city.get("buildings", []):
		if l.get("p") is Array and l["p"].size() > 5 and l["p"][0] is float:
			_fence(fences, l["p"] + l["p"].slice(0, 2), [], [])
	if fences.is_empty():
		return PackedStringArray(["no fences in the map to check against"])
	var near := {}  # the fences by squares of FENCE_CELL m: a crowd is checked against those beside it only
	for w: Array in fences:
		var lo := (Vector2(minf(w[0].x, w[1].x), minf(w[0].y, w[1].y)) - Vector2(3.0, 3.0)) / FENCE_CELL
		var hi := (Vector2(maxf(w[0].x, w[1].x), maxf(w[0].y, w[1].y)) + Vector2(3.0, 3.0)) / FENCE_CELL
		for i in range(floori(lo.x), floori(hi.x) + 1):
			for j in range(floori(lo.y), floori(hi.y) + 1):
				(near.get_or_add(Vector2i(i, j), []) as Array).append(w)
	var seen := {}
	for m in movers + cast:
		if m.has("door") or m.get("air", false):
			seen[m["id"]] = true
	var was := {}
	for n in range(first_frame, last_frame + 1, 3):
		var count := {}
		for f: Array in figures(n / fps):
			if f[1] in ["line", "thing"] and not f[2] in ["dog", "boar", "piglet"]:
				continue
			count[f[0]] = int(count.get(f[0], 0)) + 1
			var key := "%s %d" % [f[0], count[f[0]]]
			var at: Vector3 = (f[3] as Transform3D).origin
			var from: Vector3 = was.get(key, at)
			was[key] = at
			if seen.has(f[0]) or from == at or from.distance_squared_to(at) > 9.0:
				continue
			for w: Array in near.get(Vector2i(floori(at.x / FENCE_CELL), floori(at.z / FENCE_CELL)), []):
				var hit: Variant = Geometry2D.segment_intersects_segment(Vector2(from.x, from.z), Vector2(at.x, at.z), w[0], w[1])
				if hit == null:
					continue
				var low: float = float(_map.call("terrain_height", hit.x, hit.y)) if is_nan(w[2]) else w[2]
				if at.y > low - 1.0 and at.y < (low + 2.0 if is_nan(w[3]) else w[3]) - 0.3:
					seen[f[0]] = true
					out.append("%s goes through a fence, wall or house at %.1f s (%.1f, %.1f)" % [f[0], n / fps, at.x, at.z])
					break
	return out


## Files the pieces of a map line near the frame's middle as fences.
func _fence(to: Array, p: Array, low: Array, top: Array) -> void:
	var mid := Vector2(view[0], view[2])
	for i in range(0, p.size() - 3, 2):
		var a := Vector2(p[i], p[i + 1])
		var b := Vector2(p[i + 2], p[i + 3])
		if Geometry2D.get_closest_point_to_segment(mid, a, b).distance_to(mid) < maxf(260.0, float(view[5]) * 0.65):
			var j := i / 2
			to.append([a, b, minf(low[j], low[j + 1]) if low.size() > j + 1 else NAN, maxf(top[j], top[j + 1]) if top.size() > j + 1 else NAN])


## What is not where it was when the loop closes. A hard cut ("take") closes none.
func jumps() -> PackedStringArray:
	var out := PackedStringArray()
	if last_frame - first_frame < frames:
		return out
	var a := figures(0.0)
	var b := figures(span)
	if a.size() != b.size():
		out.append("the loop opens with %d figures and closes with %d" % [a.size(), b.size()])
	else:
		for i in a.size():
			if a[i][0] != b[i][0] or not (a[i][3] as Transform3D).origin.is_equal_approx((b[i][3] as Transform3D).origin):
				out.append("%s jumps where the loop closes" % a[i][0])
	return out


## What appears, vanishes or flips in plain sight: a figure in the frame with nothing of its kind in its place a
## frame before or after. A car handed from one way to the next must stand still where the next one takes it over.
func pops() -> PackedStringArray:
	var out := PackedStringArray()
	if view.size() != 6:
		return out
	var behind := {}
	for d: Dictionary in movers + cast:
		if d.has("behind") or d.has("spin") or d.get("air", false):  # blades that turn never face the same way twice
			behind[d["id"]] = true
	var was := figures(first_frame / fps)
	var was_by := _by_id(was)
	for n in range(first_frame + 1, last_frame + 1):
		var now := figures(n / fps)
		var now_by := _by_id(now)
		for way: Array in [[now, was, "appears", was_by, n], [was, now, "vanishes", now_by, n - 1]]:
			# Only what looks the same can be the same: a crowd of hundreds is not compared one by one.
			var alike := {}
			for f: Array in way[1]:
				(alike.get_or_add(_same_look(f), []) as Array).append(f)
			for f: Array in way[0]:
				if behind.has(f[0]) or f[1] == "line" or _stands(f, way[3].get(f[0], [])):
					continue
				var at := _picture((f[3] as Transform3D).origin, float(way[4]) / fps)
				if Rect2(0.0, 0.0, 1080.0, 1920.0).has_point(at) and not _stands(f, alike.get(_same_look(f), [])):
					out.append("%s %s at %.1f s (picture %d, %d)" % [f[0], way[2], n / fps, at.x, at.y])
		was = now
		was_by = now_by
	return out


static func _by_id(figs: Array) -> Dictionary:
	var out := {}
	for f: Array in figs:
		if not out.has(f[0]):
			out[f[0]] = []
		out[f[0]].append(f)
	return out


## Whether one of `figs` is figure `f` a frame away: the same mesh and paint, within 0.6 m (68 km/h), facing the same way.
static func _stands(f: Array, figs: Array) -> bool:
	var a: Transform3D = f[3]
	for g: Array in figs:
		if (g[2] == f[2] or g[0] == f[0]) and (g[4] == f[4] or _is_boar(f[2])):  # a boar's own numbers are its stride
			var b: Transform3D = g[3]
			if a.origin.distance_squared_to(b.origin) < 0.4 and a.basis.z.normalized().dot(b.basis.z.normalized()) > 0.95:
				return true
	return false


## What has to be the same for two figures to be one: the mesh and its paint, but a boar's numbers are its stride.
static func _same_look(f: Array) -> Array:
	return [f[2]] if _is_boar(f[2]) else [f[2], f[4]]


## Where a place in the city lies in the 1080x1920 picture at the second it is drawn.
func _picture(p: Vector3, second: float) -> Vector2:
	var turn := Basis(Vector3.UP, deg_to_rad(view[3])) * Basis(Vector3.RIGHT, deg_to_rad(view[4]))
	var focus := Vector3(view[0], view[1], view[2])
	var size := float(view[5])
	if not _camera_way.is_empty():
		var q := Flight.sample(_camera_way, second)
		focus = Vector3(q[0], q[1], q[2])
		size = exp(q[3])
	var local := turn.inverse() * (p - focus)
	return Vector2(540.0, 960.0) + Vector2(local.x, -local.y) * 1920.0 / size


static func _touch(a: Array, b: Array) -> bool:
	# People stand close; what must not meet is a car or a bike and anything else.
	if not (a[1] in SOLID or b[1] in SOLID) or "line" in [a[1], b[1]]:
		return false
	if a[1] == "tram" and b[1] == "tram" and str(a[0]).get_slice(" car ", 0) == str(b[0]).get_slice(" car ", 0):
		return false  # its own next car, coupled
	var ta: Transform3D = a[3]
	var tb: Transform3D = b[3]
	# Standing in the very same place is one car handed from one way to the next.
	if (a[2] == b[2] and a[4] == b[4] and ta.origin.distance_squared_to(tb.origin) < 0.04) or absf(ta.origin.y - tb.origin.y) > 2.5 or ta.origin.distance_squared_to(tb.origin) > 81.0:
		return false
	return _covers(ta, HALF[a[1]], tb, HALF[b[1]]) and _covers(tb, HALF[b[1]], ta, HALF[a[1]])


## Whether two level boxes overlap along `a`'s own two axes (both ways round = the separating-axis test).
static func _covers(a: Transform3D, ha: Vector2, b: Transform3D, hb: Vector2) -> bool:
	var d := b.origin - a.origin
	for k: Array in [[a.basis.z, ha.x], [a.basis.x, ha.y]]:
		var ax: Vector3 = k[0]
		if absf(d.dot(ax)) > float(k[1]) + absf(b.basis.z.dot(ax)) * hb.x + absf(b.basis.x.dot(ax)) * hb.y:
			return false
	return true


## The lines a take prints: the loop, each mover's way, and the faults.
func report() -> PackedStringArray:
	var out := PackedStringArray(["%d frames at %d fps = %.2f s" % [frames, int(fps), span]])
	for m in movers:
		var at := along(m, 0, 0.0)
		out.append("%s: %.0f m in %.1f s, %s when the loop starts" % [m["id"], float(m["to"]) - float(m["from"]),
				(m["times"] as PackedFloat32Array)[-1], "away" if is_nan(at) else "at %.1f m" % at])
	var bad := faults()
	out.append("layout OK" if bad.is_empty() else "layout FAIL: " + "; ".join(bad))
	return out


## Moves the game's camera along the reel's "cam" without turning it, after the game has placed it.
class Flight extends Node:
	var way: Array = []
	var reel: Node = null
	var _far := NAN  ## how far the camera stands behind the picture's plane

	func _init() -> void:
		process_priority = 1000

	func _process(_dt: float) -> void:
		var cam := get_viewport().get_camera_3d()
		if cam == null or cam.projection != Camera3D.PROJECTION_ORTHOGONAL:
			return
		var b := cam.global_basis
		var from: Array = way[0][1]
		var start := Vector3(from[0], from[1], from[2])
		if is_nan(_far):
			_far = (cam.global_position - start).dot(b.z)
		var q := sample(way, float(reel.get("shown")))
		var p := Vector3(q[0], q[1], q[2])
		p -= b.z * (p - start).dot(b.z)
		cam.global_transform = Transform3D(b, p + b.z * _far)
		cam.size = exp(q[3])

	## The same repeating camera path for drawing and for the layout check.
	static func sample(keys: Array, second: float) -> Array[float]:
		return at(keys, fposmod(second, float(keys[-1][0])))

	## x, y, z and the logarithm of the height at second `t`: a smooth curve through the keys that never swings past one.
	static func at(keys: Array, t: float) -> Array[float]:
		var i := 0
		while i < keys.size() - 2 and t > float(keys[i + 1][0]):
			i += 1
		var h := float(keys[i + 1][0]) - float(keys[i][0])
		var u := clampf((t - float(keys[i][0])) / h, 0.0, 1.0)
		var out: Array[float] = []
		for c in 4:
			var slope := [0.0, 0.0]
			for e in 2:
				var j := i + e
				if j == 0 or j == keys.size() - 1:
					continue
				var a := (_part(keys[j], c) - _part(keys[j - 1], c)) / (float(keys[j][0]) - float(keys[j - 1][0]))
				var b := (_part(keys[j + 1], c) - _part(keys[j], c)) / (float(keys[j + 1][0]) - float(keys[j][0]))
				slope[e] = 0.0 if a * b <= 0.0 else 2.0 * a * b / (a + b)
			out.append(_curve(_part(keys[i], c), _part(keys[i + 1], c), slope[0] * h, slope[1] * h, u))
		return out

	static func _part(key: Array, c: int) -> float:
		return log(float(key[2])) if c == 3 else float(key[1][c])

	## The curve from `a` to `b` that leaves with slope `m` and arrives with slope `n`.
	static func _curve(a: float, b: float, m: float, n: float, u: float) -> float:
		var u2 := u * u
		var u3 := u2 * u
		return (2.0 * u3 - 3.0 * u2 + 1.0) * a + (u3 - 2.0 * u2 + u) * m + (3.0 * u2 - 2.0 * u3) * b + (u3 - u2) * n
