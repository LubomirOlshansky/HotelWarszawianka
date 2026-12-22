extends Node3D
## The Młotek light reel's rig (F 2026-12-22), --reel=mlotek[,START]: a 10 s loop at F's frame in which
## the tower is a hammer. It strikes, the light falls down its floors, one window stays awake, and each
## later strike wakes the flats around that window, wider every time, until the whole hill is lit; the
## last strike puts it all out. Score and frame: docs/mlotek-reel/README.md.
##
## How it plays: the city's own lights are one global, `lights_on`, held here after time_of_day.gd wrote
## it (0.002 is a dark city whose night branches still run). The heroes' windows are this rig's panes: one
## MultiMesh of quads just in front of the glass (shaders/promo_pane.gdshader), each flat with its own
## lamp, warmth and curtains, so they read as homes. Nothing here runs without the flag.

const Models := preload("res://scripts/models.gd")
const TramFleet := preload("res://scripts/tram_fleet.gd")
const Srodmiescie := preload("res://scripts/landmarks/srodmiescie.gd")
const FacadeKit := preload("res://scripts/facade_kit.gd")
const PANE_SHADER := preload("res://shaders/promo_pane.gdshader")

const LENGTH := 10.0
## `lights_on` when the city is out: over 0, so that the shaders' night branches (and the dark
## glass they draw) still run.
const DARK := 0.002
## A pane of glass between two mullions, and the mullion left clear between panes (m).
const LEAF := 0.80
const MULLION := 0.09
const OUT := 0.13
## The window that never sleeps: south face, floor, flat.
const AWAKE := Vector2i(9, 1)
## The second one, waking in the last half second under it.
const NEIGHBOUR := Vector2i(7, 1)
## Strikes that wake flats: time, and how far from the awake flat they reach (in flats and floors).
const KNOCKS := [[4.0, 2.2], [4.5, 3.8], [5.0, 5.6], [5.5, 8.0], [6.0, 40.0]]
## Lamps in Polish flats, linear: a warm bulb, warm white, neutral, a kitchen's cooler tube.
const LAMPS := [Color(1.0, 0.52, 0.20), Color(1.0, 0.62, 0.30), Color(1.0, 0.72, 0.44), Color(1.0, 0.84, 0.66)]
const TELEVISION := Color(0.42, 0.62, 1.0, 0.5)
const STRIKE_WHITE := Color(1.0, 0.90, 0.74, 0.0)
const HEAD_LEFT := Color(0.30, 0.22, 1.0, 0.0)
const HEAD_RIGHT := Color(1.0, 0.05, 0.42, 0.0)
## The share of flats that never light: people are away.
const AWAY := 0.16
## The share of rooms left dark in a flat that is up: nobody lights the whole flat.
const ROOM_OFF := 0.34
## The sky's and the moon's light on the ground while the city is out, of its usual night.
const NIGHT_DIP := 0.5
## Smolna 10 answers on the groove: the shop, its sign, then the flats one after another to 3.8 s.
const SHOP_ON := 2.0
const SIGN_ON := 2.25
const SMOLNA_FROM := 2.5
const SMOLNA_TO := 3.9
const SHOP_LIGHT := Color(1.0, 0.86, 0.68, 0.0)
const SIGN_RED := Color(1.0, 0.04, 0.05, 0.0)
const SIGN_WHITE := Color(1.0, 0.95, 0.88, 0.0)
const TRAM_SPEED := 13.0
## The track along Aleje and out on the viaduct (centrum.json trams), with the deck of each leg, and how
## far along it the picture's left edge is.
const TRAM_WAY := [[-51.9, 192.5, 189.1, 111.5, -1], [189.1, 111.5, 472.5, 17.0, 3]]
const TRAM_EDGE := 222.5

var _map: Node3D
var _main: Node
var _start := 0.0
var _elapsed := 0.0
var _rolling := false
var _panes: MultiMesh
## Per pane: the flat it belongs to, or -1 for the head's.
var _flat_of := PackedInt32Array()
var _head_u := PackedFloat32Array()
var _flats: Array[Dictionary] = []
var _flat_ids := {}
var _tram: Node3D
var _tram_panes: MultiMesh
var _tram_way := Curve3D.new()
var _head_lamp: OmniLight3D
var _ambient := -1.0
var _moon := 0.0


static func make(reel: PackedStringArray, map: Node3D, world: Node3D, m: Node) -> Node3D:
	var r: Node3D = (load("res://scripts/promo_reel_mlotek.gd") as GDScript).new()
	r.name = "PromoReelMlotek"
	r._map = map
	r._main = m
	if reel.size() >= 2 and reel[1].is_valid_float():
		r._start = maxf(0.0, float(reel[1]))
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	r.process_priority = 1000   # after time_of_day.gd, which writes `lights_on` too
	world.add_child(r)
	r._build()
	return r


static func _hash(a: float, b: float) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)


func _build() -> void:
	var g: float = _map.ground_height(Srodmiescie.ML_AT.x, Srodmiescie.ML_AT.y) - 0.75
	var list: Array[Dictionary] = []
	_tower_windows(g, list)
	_head_windows(g, list)
	_table_windows("smolna_10", list)
	_panes = _pane_mesh(self, list)
	_build_tram()
	_head_lamp = OmniLight3D.new()
	_head_lamp.omni_range = 26.0
	_head_lamp.shadow_enabled = false
	var under := _at(ML_TIP, Srodmiescie.ML_WID * 0.5)
	_head_lamp.position = Vector3(under.x, g + 53.0, under.y)
	add_child(_head_lamp)
	print("reel: mlotek %d panes, %d flats" % [list.size(), _flats.size()])


const ML_TIP := 40.0


## A point of the tower's own plan: u along it from the west end, v across from the north face.
static func _at(u: float, v: float) -> Vector2:
	var a: Vector2 = Srodmiescie.ML_A
	return Srodmiescie.ML_O + a * u + Vector2(-a.y, a.x) * v


## Cut a window from `a` to `b` (x, z) into its panes and add them. `flat` < 0 is a hall.
func _cut(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, flat: int, from: float, share: float,
		list: Array[Dictionary]) -> void:
	var width := a.distance_to(b) - 0.24
	var n := maxi(1, roundi(width / LEAF))
	var step := width / n
	var along := (b - a).normalized()
	for i in n:
		var p := a + along * (0.12 + step * (i + 0.5)) + out * OUT
		list.append({"at": Vector3(p.x, (y0 + y1) * 0.5, p.y), "right": Vector3(along.x, 0.0, along.y),
				"w": step - MULLION, "h": y1 - y0 - 0.24, "flat": flat,
				"u": from + share * i / n, "du": share / n})


func _flat(face: int, floor_no: int, bay: int) -> int:
	var id := Vector3i(face, floor_no, bay)
	if not _flat_ids.has(id):
		_flat_ids[id] = _flats.size()
		var h := _hash(floor_no + face * 31.0, bay * 7.0 + 1.0)
		_flats.append({"id": id, "seed": h, "wake": _wake_time(face, floor_no, bay, h),
				"lamp": TELEVISION if h > 0.95 else Color(LAMPS[int(h * 53.0) % 4], 1.0),
				"gain": lerpf(0.5, 1.45, _hash(h * 90.0, 3.0))})
	return _flat_ids[id]


## When a flat's light goes on for good: the first strike that reaches it, then a moment for the person
## to find the switch. Never before that strike, and INF for the flats that stay dark.
func _wake_time(face: int, floor_no: int, bay: int, h: float) -> float:
	if face == 0 and Vector2i(floor_no, bay) == AWAKE:
		return -1.0
	if h < AWAY:
		return INF
	var d := Vector2((bay - AWAKE.y) * 1.8 + face * 3.0, floor_no - AWAKE.x).length()
	for k: Array in KNOCKS:
		if d <= k[1] and _hash(h * 50.0, k[0]) < (0.72 if k[1] < 10.0 else 1.0):
			return k[0] + minf(d * 0.018, 0.28) + _hash(h * 70.0, 9.0) * 0.16
	return INF


## The south face's strips and the east loggias, from the tower's measured plan.
func _tower_windows(g: float, list: Array[Dictionary]) -> void:
	var out := _at(0.0, 1.0) - _at(0.0, 0.0)
	var end := _at(1.0, 0.0) - _at(0.0, 0.0)
	for k: int in Srodmiescie.ML_FLOORS:
		var y: float = g + Srodmiescie.ML_GROUND + Srodmiescie.ML_FLOOR * k
		for i: int in Srodmiescie.ML_STRIPS.size():
			var s: Vector2 = Srodmiescie.ML_STRIPS[i]
			var pair := i < 4
			_cut(_at(s.x, Srodmiescie.ML_WID), _at(s.y, Srodmiescie.ML_WID), y + 0.85, y + 2.35, out,
					_flat(0, k, i / 2), 0.5 * (i % 2) if pair else 0.0, 0.5 if pair else 1.0, list)
		for i in 3:
			var v1 := Srodmiescie.ML_WID - 1.0 - i * 5.0
			_cut(_at(33.0, v1), _at(33.0, v1 - 4.6), y + 0.1, y + 2.2, end, _flat(1, k, i), 0.0, 1.0, list)


## The head's strip: the long face's glazed half and the whole east end.
func _head_windows(g: float, list: Array[Dictionary]) -> void:
	var y0: float = g + Srodmiescie.ML_BAND + 0.1
	var y1: float = g + Srodmiescie.ML_BAND_TOP - 0.1
	var v1: float = Srodmiescie.ML_WID + 0.3
	var ue: float = Srodmiescie.ML_JAW - 0.9
	var out := _at(0.0, 1.0) - _at(0.0, 0.0)
	var end := _at(1.0, 0.0) - _at(0.0, 0.0)
	_cut(_at(19.0, v1), _at(ue, v1), y0, y1, out, -1, 0.0, 0.57, list)
	_cut(_at(ue, v1), _at(ue, -0.3), y0, y1, end, -1, 0.57, 0.43, list)


## A site's windows, shop glass and sign from the table its builder filled (facade_kit.gd reel_sites).
func _table_windows(site: String, list: Array[Dictionary]) -> void:
	# The city builds a site more than once (its sectors): each pane counts once.
	var rows: Array[Dictionary] = []
	var seen := {}
	for row: Dictionary in FacadeKit.reel_sites.get(site, []):
		var spot := [((row["centre"] as Vector3) * 50.0).round(), row["kind"], roundi(float(row["w"]) * 50.0)]
		if not seen.has(spot):
			seen[spot] = true
			rows.append(row)
	var spans := {}   # a flat's window along the wall: x from, y to
	for row: Dictionary in rows:
		var key := "%s/%d/%d" % [row["face"], row["floor"], row["flat"]]
		var at := (row["centre"] as Vector3).dot(row["right"])
		var half := float(row["w"]) * 0.5
		var had: Vector2 = spans.get(key, Vector2(INF, -INF))
		spans[key] = Vector2(minf(had.x, at - half), maxf(had.y, at + half))
	for row: Dictionary in rows:
		var key := "%s/%d/%d" % [row["face"], row["floor"], row["flat"]]
		var span: Vector2 = spans[key]
		var width := maxf(span.y - span.x, 0.01)
		var pane := {"at": (row["centre"] as Vector3) + (row["out"] as Vector3) * 0.012, "right": row["right"],
				"w": row["w"], "h": row["h"], "flat": -2,
				"u": ((row["centre"] as Vector3).dot(row["right"]) - float(row["w"]) * 0.5 - span.x) / width,
				"du": float(row["w"]) / width, "on": SHOP_ON, "lamp": SHOP_LIGHT, "gain": 1.0}
		match String(row["kind"]):
			"sign":
				pane["on"] = SIGN_ON
				pane["lamp"] = SIGN_RED if row["face"] == "sign_ten" else SIGN_WHITE
				pane["gain"] = 1.8
				if row.has("ring"):
					pane["lamp"] = Color(SIGN_RED, 0.1)
					pane["u"] = float(row["ring"]) / float(row["w"])
					pane["du"] = float(row["ring"]) / float(row["h"])
			"window", "blind":
				var id := Vector3i(100 + absi(String(row["face"]).hash()) % 1000, row["floor"], row["flat"])
				if not _flat_ids.has(id):
					var h := _hash(row["floor"] * 3.0 + id.x, row["flat"] * 11.0 + 2.0)
					_flat_ids[id] = _flats.size()
					_flats.append({"id": id, "seed": h, "wake": INF if h < AWAY else lerpf(SMOLNA_FROM, SMOLNA_TO, _hash(h * 41.0, 5.0)),
							"lamp": TELEVISION if h > 0.94 else Color(LAMPS[int(h * 53.0) % 4], 1.0),
							"gain": lerpf(0.5, 1.45, _hash(h * 90.0, 3.0))})
				pane["flat"] = _flat_ids[id]
				if row["kind"] == "blind":
					pane["cloth"] = true
		list.append(pane)
	print("reel: %s %d rows" % [site, rows.size()])


func _pane_mesh(parent: Node3D, list: Array[Dictionary]) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = list.size()
	for i in list.size():
		var p := list[i]
		var right: Vector3 = p["right"]
		mm.set_instance_transform(i, Transform3D(Basis(right * float(p["w"]), Vector3.UP * float(p["h"]),
				right.cross(Vector3.UP)), p["at"]))
		mm.set_instance_color(i, Color.WHITE)
		if parent == self:
			_flat_of.append(p["flat"])
			_head_u.append(p["u"])
		p.erase("at")
	mm.set_meta(&"panes", list)
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	var mat := ShaderMaterial.new()
	mat.shader = PANE_SHADER
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return mm


## One tram on the viaduct's track, its windows lit by the rig: the city is dark when it comes in.
func _build_tram() -> void:
	for leg: Array in TRAM_WAY:
		var a := Vector2(leg[0], leg[1])
		var b := Vector2(leg[2], leg[3])
		var n := ceili(a.distance_to(b) / 2.0)
		for i in n:
			var p := a.lerp(b, float(i) / n)
			_tram_way.add_point(Vector3(p.x, _map.deck_height(leg[4], p.x, p.y) + 0.1, p.y))
	_tram = Node3D.new()
	add_child(_tram)
	var list: Array[Dictionary] = []
	var meshes := TramFleet.meshes(TramFleet.Kind.PAIR_NEW)
	for k in meshes.size():
		var car := MeshInstance3D.new()
		car.mesh = meshes[k]
		car.material_override = Models.material()
		_tram.add_child(car)
	for k in meshes.size():
		for side: float in [-1.0, 1.0]:
			for i in 7:
				list.append({"at": Vector3(side * 1.27, 2.05, (i - 3) * 1.7), "right": Vector3(0.0, 0.0, -side),
						"w": 1.45, "h": 0.95, "flat": -1, "u": i / 7.0, "du": 1.0 / 7.0, "car": k})
	_tram_panes = _pane_mesh(_tram, list)
	for i in list.size():
		_tram_panes.set_instance_color(i, Color(1.0, 0.80, 0.52, 0.0))


## 1 at a strike, gone `fall` seconds later.
static func _hit(t: float, at: float, fall: float) -> float:
	return 0.0 if t < at else exp(-(t - at) / fall * 3.0)


## A lamp going on: a bulb is up in two frames; a kitchen's tube stutters once first.
static func _switch(since: float, h: float) -> float:
	if since < 0.0:
		return 0.0
	if h > 0.8 and h < 0.95 and since > 0.07 and since < 0.17:
		return 0.15
	return clampf(since / 0.06, 0.25, 1.0)


## How far flat `f`'s light is up at `t`.
func _flat_level(f: Dictionary, t: float) -> float:
	var id: Vector3i = f["id"]
	var h: float = f["seed"]
	if id.x == 0 and Vector2i(id.y, id.z) == AWAKE:
		return 1.25
	if t >= 9.0:
		return 0.9 * _switch(t - 9.5, 0.0) if id.x == 0 and Vector2i(id.y, id.z) == NEIGHBOUR else 0.0
	var fall := 0.0
	if t < 1.1 and id.x < 100:
		# The first strike's light runs down the floors: a band four floors tall.
		var front := lerpf(20.0, -5.0, clampf((t - 0.1) / 0.8, 0.0, 1.0))
		fall = clampf(1.0 - absf(id.y - front - 2.0) / 2.4, 0.0, 1.0) * (0.45 + 0.75 * h) if t >= 0.1 else 0.0
	return maxf(fall, _switch(t - float(f["wake"]), h)) * float(f["gain"])


func _head_colour(u: float, t: float) -> Color:
	var c := HEAD_LEFT.lerp(HEAD_RIGHT, smoothstep(0.35, 0.95, u))
	var flash := 0.0
	for at: float in [0.0, 4.0, 4.5, 5.0, 5.5, 6.0, 7.0, 8.0]:
		flash = maxf(flash, _hit(t, at, 0.55 if at in [0.0, 6.0] else 0.3))
	return c.lerp(STRIKE_WHITE, flash)


func _head_level(t: float) -> float:
	if t >= 9.0:
		return 0.0
	var base := 0.28 if t < 2.0 else (0.55 if t < 4.0 else 1.0)
	var top := 0.0
	for at: float in [0.0, 4.0, 4.5, 5.0, 5.5, 6.0, 7.0, 8.0]:
		top = maxf(top, _hit(t, at, 0.55) * (2.4 if at in [0.0, 6.0] else 1.5))
	return maxf(base * clampf(t * 2.0, 0.0, 1.0), top)


## The city's own lamps and windows: out until the big hit, then up street by street.
func _city_level(t: float) -> float:
	return clampf(lerpf(DARK, 1.0, smoothstep(6.0, 7.2, t)), DARK, 1.0) if t < 9.0 else DARK


func _pose(t: float) -> void:
	var list: Array = _panes.get_meta(&"panes")
	var head := _head_level(t)
	for i in list.size():
		var p: Dictionary = list[i]
		var level := head
		var seed_ := 0.4
		if _flat_of[i] == -2:
			level = _switch(t - float(p["on"]), 0.85) * float(p["gain"]) if t < 9.0 else 0.0
			_panes.set_instance_color(i, p["lamp"])
		elif _flat_of[i] < 0:
			_panes.set_instance_color(i, _head_colour(_head_u[i], t))
		else:
			var f := _flats[_flat_of[i]]
			level = _flat_level(f, t)
			seed_ = f["seed"]
			# A flat's second room keeps to itself, except while the strike's light runs past.
			var id: Vector3i = f["id"]
			if t > 1.1 and float(p["u"]) >= (0.5 if id.x == 0 else 0.55) and id.x < 100 and _hash(seed_ * 33.0, 2.0) < ROOM_OFF and Vector2i(id.y, id.z) != AWAKE:
				level = 0.0
			var lamp: Color = f["lamp"]
			_panes.set_instance_color(i, Color(lamp * 0.5, 0.2) if p.has("cloth") else lamp)
		_panes.set_instance_custom_data(i, Color(level, seed_, p["u"], p["du"]))
	_head_lamp.light_color = _head_colour(0.8, t)
	_head_lamp.light_energy = head * 0.9
	_head_lamp.visible = head > 0.01
	RenderingServer.global_shader_parameter_set("lights_on", _city_level(t))
	# The moonlit ground goes down with the city, or the lawn and the crowns outshine the one window.
	var tod: Object = _main.get("tod")
	if tod != null:
		var env: Environment = tod.get("env")
		var sun: DirectionalLight3D = tod.get("sun")
		if _ambient < 0.0:
			_ambient = env.ambient_light_energy
			_moon = sun.light_energy
		var night := lerpf(NIGHT_DIP, 1.0, smoothstep(6.0, 7.0, t) if t < 9.0 else 0.0)
		env.ambient_light_energy = _ambient * night
		sun.light_energy = _moon * night
	_pose_tram(t)


func _pose_tram(t: float) -> void:
	var s := TRAM_EDGE - 6.0 + TRAM_SPEED * (t - 1.0)
	_tram.visible = t >= 0.6 and t < 9.0
	if not _tram.visible:
		return
	var list: Array = _tram_panes.get_meta(&"panes")
	var cars: Array[Transform3D] = []
	for k in 2:
		var mid := clampf(s - k * 14.6, 3.0, _tram_way.get_baked_length() - 3.0)
		var front := _tram_way.sample_baked(mid + 3.0)
		var back := _tram_way.sample_baked(mid - 3.0)
		cars.append(Transform3D(Basis.looking_at((front - back).normalized()), (front + back) * 0.5))
		(_tram.get_child(k) as Node3D).transform = cars[k]
	for i in list.size():
		var p: Dictionary = list[i]
		var right: Vector3 = p["right"]
		var side := -right.z
		var at := Vector3(side * 1.27, 2.05, (i % 7 - 3) * 1.7)
		_tram_panes.set_instance_transform(i, cars[p["car"]] * Transform3D(Basis(right * float(p["w"]),
				Vector3.UP * float(p["h"]), right.cross(Vector3.UP)), at))
		_tram_panes.set_instance_custom_data(i, Color(1.15, 0.2, p["u"], p["du"]))


func _process(dt: float) -> void:
	var tod: Object = _main.get("tod")
	if tod != null:
		tod.set("speed", 0.0)
		tod.set("hold_speed", 0.0)
	var t := _elapsed - _start
	if bool(_main.get("_started")):
		if not _rolling and t >= 0.0:
			_rolling = true
			print("reel: mlotek t 0 at game frame %d" % int(_main.get("frame")))
		_elapsed += dt
	_pose(fposmod(t, LENGTH) if t >= 0.0 else 0.0)
