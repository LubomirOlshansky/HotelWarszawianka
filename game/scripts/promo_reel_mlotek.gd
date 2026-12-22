extends Node3D
## The Młotek light reel's rig (F 2026-12-22), --reel=mlotek[,START[,bare][,mistN][,fromN]] (bare: the trees without
## leaves; mistN: N % of the mist): a 10 s loop at F's frame, a mood and not a joke (F). The first picture is the whole hill lit.
## Then the night goes out from the top down until one window is left, alone with a passing tram. One
## window answers it, then Smolna 10, then the flats round it, until the hill is lit again and the loop
## closes on its own first frame. Music: 96 BPM, four bars, so a bar is 2.5 s. Nothing flashes.
##
## How it plays: the city's own lights are one global, `lights_on`, held here after time_of_day.gd wrote
## it (0.002 is a dark city whose night branches still run). The heroes' windows are this rig's panes: one
## MultiMesh of quads just in front of the glass (shaders/promo_pane.gdshader), each flat with its own
## lamp, warmth and curtains, so they read as homes. Nothing here runs without the flag.

const Models := preload("res://scripts/models.gd")
const TramFleet := preload("res://scripts/tram_fleet.gd")
const MlotekLights := preload("res://scripts/mlotek_lights.gd")
const FacadeKit := preload("res://scripts/facade_kit.gd")
const GLOW_SHADER := preload("res://shaders/promo_glow.gdshader")
const MIST_SHADER := preload("res://shaders/promo_mist.gdshader")
const PANE_SHADER := preload("res://shaders/promo_pane.gdshader")

const LENGTH := 10.0
## `lights_on` when the city is out: over 0, so that the shaders' night branches (and the dark
## glass they draw) still run.
const DARK := 0.002
## The window that never sleeps: its floor and its row in mlotek_lights.gd's ROW (the south face's middle).
const AWAKE := Vector2i(9, 4)
## The one that answers it first, a little under it.
const NEIGHBOUR := Vector2i(7, 3)
## How far each of a storey's flats is from the awake one, in flats, and the stairs last.
const FLAT_FAR := [1.0, 0.0, 1.0, 3.0, 3.0, 2.0, 3.0]
## A lamp's glow coming up and going down (s): slow enough to be seen, a bulb and not a switch.
const GLOW_UP := 0.32
const GLOW_OUT := 0.4
## The night goes out: the tower's top floor first, its lowest one last, the city meanwhile.
const FALL_FROM := 0.35
const FALL_TO := 1.9
## The answer: when the first window joins, and how fast the others follow outward from there.
const ANSWER := 3.1
const RIPPLE_FROM := 4.4
const RIPPLE := 0.26
const RIPPLE_END := 8.0
## The city behind, the street lamps, the station and the walls' floodlight come back over this time.
const CITY_FROM := 5.6
const CITY_TO := 8.3
## Lamps in Polish flats, linear: a warm bulb, warm white, neutral, a kitchen's cooler tube.
const LAMPS := [Color(1.0, 0.52, 0.20), Color(1.0, 0.62, 0.30), Color(1.0, 0.72, 0.44), Color(1.0, 0.84, 0.66)]
const TELEVISION := Color(0.42, 0.62, 1.0, 0.5)
const HEAD_LEFT := Color(0.30, 0.22, 1.0, 0.0)
const HEAD_RIGHT := Color(1.0, 0.05, 0.42, 0.0)
## The share of flats that never light: people are away.
const AWAY := 0.16
## The share of rooms left dark in a flat that is up: nobody lights the whole flat.
const ROOM_OFF := 0.34
## The sky's and the moon's light on the ground while the city is out, of its usual night.
const NIGHT_DIP := 0.5
## Smolna 10 answers: a few flats first, then more and more; the shop and its sign with the third bar.
const SMOLNA_TO := 6.8
const SHOP_ON := 5.0
const SIGN_ON := 5.3
const SHOP_LIGHT := Color(1.0, 0.86, 0.68, 0.0)
const SIGN_RED := Color(1.0, 0.04, 0.05, 0.0)
const SIGN_WHITE := Color(1.0, 0.95, 0.88, 0.0)
const TRAM_SPEED := 17.0
const TRAM_AT := 2.3
## The bridge towers: one belfry, then the other, then every light from the foot up.
const BELFRY_ON := {"S": 5.0, "N": 5.6}
const TOWERS_ON := 6.2
const TOWERS_RISE := 1.2
## In two rows of the car park a few cars have their headlights on: when, and each car's x, z and yaw
## (rows B and D of tools/mlotek_carpark.py).
const CARS := [
	[5.6, [
		[89.65, 87.72, -2.704], [91.82, 87.08, 0.313], [96.76, 86.04, 0.244], [98.77, 84.96, 0.328],
		[100.83, 84.04, 0.316], [103.41, 83.79, -2.762], [105.65, 82.84, -2.821], [112.49, 80.67, -2.707],
		[114.84, 79.96, 0.262], [116.89, 78.94, -2.817], [119.18, 78.02, -2.791], [121.53, 77.35, 0.292]]],
	[6.2, [
		[95.72, 102.51, -2.861], [97.83, 101.47, 0.257], [100.47, 100.80, -2.922], [105.16, 99.59, 0.361],
		[107.27, 98.79, -2.777], [109.58, 97.67, 0.424], [111.79, 97.09, -2.846], [114.09, 96.08, 0.306],
		[116.33, 95.80, -2.741], [118.56, 94.60, -2.712], [123.12, 93.09, -2.936], [125.53, 92.86, -2.886],
		[127.61, 91.97, -2.815], [131.22, 90.56, -2.229]]],
]
## The share of a row that stays dark, so that it reads as cars and not as a string of bulbs.
const QUIET_CARS := 0.62
const HEADLIGHT := Color(1.0, 0.80, 0.52)
## From a car's middle to its lamps, along and across, and their height (m).
const CAR_LAMP := Vector3(0.62, 0.62, 2.1)
const BELFRY_AMBER := Color(1.0, 0.50, 0.14, 0.2)
const TOWER_WARM := Color(1.0, 0.68, 0.36, 0.2)
## The mist (F): how much of it, and over how many metres above the tower's ground it thins out.
const MIST := 1.0
const MIST_DEPTH := 9.0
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
var _headlights: Array[ShaderMaterial] = []
## The landmarks' own neon (the station's name): it burns by day too, so the dark city hides it by hand.
var _signs: Array[Node] = []
var _bare := false
var _mist: ShaderMaterial
var _mist_amount := MIST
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
	r._bare = reel.has("bare")
	for word: String in reel:
		if word.begins_with("mist"):   # mist0 none, mist150 half as much again
			r._mist_amount = float(word.trim_prefix("mist")) / 100.0
		elif word.begins_with("from"):   # from50: begin 5.0 s into the loop, to render it in parts
			r._elapsed = r._start + float(word.trim_prefix("from")) / 10.0
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	r.process_priority = 1000   # after time_of_day.gd, which writes `lights_on` too
	world.add_child(r)
	r._build()
	return r


static func _hash(a: float, b: float) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)


func _build() -> void:
	var g: float = MlotekLights.ground
	var list: Array[Dictionary] = []
	_tower_windows(g, list)
	_table_windows("smolna_10", list)
	_bridge_towers(list)
	_panes = _pane_mesh(self, list)
	_build_headlights()
	_build_tram()
	_build_mist(g)
	_head_lamp = OmniLight3D.new()
	_head_lamp.omni_range = 26.0
	_head_lamp.shadow_enabled = false
	var under := MlotekLights.O + MlotekLights.A * TIP + MlotekLights.B * MlotekLights.WID * 0.5
	_head_lamp.position = Vector3(under.x, g + 53.0, under.y)
	add_child(_head_lamp)
	print("reel: mlotek %d panes, %d flats" % [list.size(), _flats.size()])


## Where along the tower the head's own lamp hangs, just past the head's glazed end.
const TIP := 40.0


## The flat behind a tower window. The awake window and its neighbour are flats of their own, so that
## one window stays lit and not the whole flat.
func _flat(floor_no: int, row: int, flat: int) -> int:
	var spot := Vector2i(floor_no, row)
	var id := Vector3i(row if spot == AWAKE or spot == NEIGHBOUR else -1, floor_no, flat)
	if not _flat_ids.has(id):
		_flat_ids[id] = _flats.size()
		var h := _hash(floor_no + 3.0, flat * 7.0 + 1.0)
		_flats.append({"floor": floor_no, "seed": h, "wake": ANSWER if spot == NEIGHBOUR else _wake_time(floor_no, flat, h), "off": _fall_time(floor_no, h),
				"lamp": TELEVISION if h > 0.95 else Color(LAMPS[int(h * 53.0) % 4], 1.0),
				"gain": lerpf(0.5, 1.45, _hash(h * 90.0, 3.0)), "awake": spot == AWAKE, "late": spot == NEIGHBOUR})
	return _flat_ids[id]


## When a flat's light comes back: outward from the awake one, each with its own moment. INF for the
## flats that stay dark.
func _wake_time(floor_no: int, flat: int, h: float) -> float:
	if h < AWAY:
		return INF
	var d := Vector2(FLAT_FAR[flat] * 1.8, floor_no - AWAKE.x).length()
	return minf(RIPPLE_FROM + d * RIPPLE + _hash(h * 70.0, 9.0) * 1.1, RIPPLE_END)


## When a flat goes out: the night comes down the tower.
func _fall_time(floor_no: int, h: float) -> float:
	return lerpf(FALL_TO, FALL_FROM, floor_no / float(MlotekLights.FLOORS - 1)) - 0.12 + _hash(h * 31.0, 4.0) * 0.24


## The tower's windows and its head's glass, every leaf from the model's own table (mlotek_lights.gd).
func _tower_windows(g: float, list: Array[Dictionary]) -> void:
	var leaves := MlotekLights.panes(g, 0.01)
	var spans := {}   # a window along its wall: x from, y to
	for leaf: Dictionary in leaves:
		var key := Vector3i(leaf["face"], leaf["floor"], leaf["group"])
		var at := (leaf["centre"] as Vector3).dot(leaf["right"])
		var had: Vector2 = spans.get(key, Vector2(INF, -INF))
		spans[key] = Vector2(minf(had.x, at - leaf["width"] * 0.5), maxf(had.y, at + leaf["width"] * 0.5))
	for leaf: Dictionary in leaves:
		var face: int = leaf["face"]
		var group: int = leaf["group"]
		var span: Vector2 = spans[Vector3i(face, leaf["floor"], group)]
		var pane := {"at": leaf["centre"], "right": leaf["right"], "w": leaf["width"], "h": leaf["height"], "flat": -1,
				"u": ((leaf["centre"] as Vector3).dot(leaf["right"]) - leaf["width"] * 0.5 - span.x) / (span.y - span.x),
				"du": leaf["width"] / (span.y - span.x)}
		match face:
			MlotekLights.Face.HEAD_SOUTH:
				pane["u"] = (group + 0.5) / 15.0
			MlotekLights.Face.HEAD_EAST:
				pane["u"] = (group + 6.5) / 15.0
			MlotekLights.Face.HEAD_NORTH:
				pane["u"] = 1.0
			MlotekLights.Face.SLIT_SOUTH, MlotekLights.Face.SLIT_NORTH:
				pane["u"] = 0.0
			_:
				pane["flat"] = _flat(leaf["floor"], group, leaf["flat"] if leaf["flat"] >= 0 else 6)
				pane["room"] = MlotekLights.ROW[group][5]
		list.append(pane)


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
				"du": float(row["w"]) / width, "on": SHOP_ON, "off": 1.6, "lamp": SHOP_LIGHT, "gain": 1.0}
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
					_flats.append({"seed": h, "wake": INF if h < AWAY else lerpf(ANSWER + 0.6, SMOLNA_TO, sqrt(_hash(h * 41.0, 5.0))),
							"off": 0.5 + _hash(h * 17.0, 8.0) * 1.2,
							"lamp": TELEVISION if h > 0.94 else Color(LAMPS[int(h * 53.0) % 4], 1.0),
							"gain": lerpf(0.5, 1.45, _hash(h * 90.0, 3.0))})
				pane["flat"] = _flat_ids[id]
				if row["kind"] == "blind":
					pane["cloth"] = true
		list.append(pane)
	print("reel: %s %d rows" % [site, rows.size()])


## The bridge towers' belfries, slits, windows and lamps from the list their builder keeps (facade_kit.gd
## site_lights). Its floods are the walls' own wash, which comes back with the city.
func _bridge_towers(list: Array[Dictionary]) -> void:
	var marks: Object = _map.get("_marks")
	var rows: Array[Dictionary] = []
	for row: Dictionary in marks.get("site_lights"):
		if String(row["id"]).begins_with("powisle_towers/") and not String(row["id"]).contains("/flood/"):
			rows.append(row)
	var low := INF
	var high := -INF
	for row: Dictionary in rows:
		low = minf(low, row["at"].y)
		high = maxf(high, row["at"].y)
	for row: Dictionary in rows:
		var id := String(row["id"]).split("/")   # site, part, kind, side, number
		var belfry := id[2] == "belfry"
		var lamp := id[2] == "lantern" or id[2] == "pendant"
		var out: Vector3 = row["out"]
		var pane := {"at": (row["at"] as Vector3) + out * (0.22 if lamp else (0.06 if belfry else 0.012)), "right": Vector3.UP.cross(out),
				"w": row["w"], "h": row["h"], "flat": -3, "u": 0.0, "du": 0.0, "gain": 1.1 if belfry else 0.9,
				"lamp": BELFRY_AMBER if belfry else TOWER_WARM, "off": 1.5 - 0.6 * (row["at"].y - low) / maxf(high - low, 0.01),
				"on": BELFRY_ON.get(id[1], TOWERS_ON) if belfry else TOWERS_ON + TOWERS_RISE * (row["at"].y - low) / maxf(high - low, 0.01)}
		if id[2] == "oculus":
			pane["lamp"] = Color(TOWER_WARM, 0.1)
			pane["u"] = 0.499
			pane["du"] = 0.499
		elif row["arched"]:
			pane["u"] = clampf(row["w"] * 0.5 / row["h"], 0.0, 1.0)
		list.append(pane)
	print("reel: bridge towers %d lights" % rows.size())


## The two rows' headlights: a spot at each lamp and a pool on the asphalt in front.
func _build_headlights() -> void:
	for row: Array in CARS:
		var spots: Array[Transform3D] = []
		var pools: Array[Transform3D] = []
		for car: Array in row[1]:
			if _hash(car[0], car[1]) < QUIET_CARS:
				continue
			var ahead := -Vector3(sin(car[2]), 0.0, cos(car[2]))
			var side := ahead.cross(Vector3.UP)
			var mid := Vector3(car[0], _map.ground_height(car[0], car[1]), car[1])
			for s: float in [-1.0, 1.0]:
				spots.append(Transform3D(Basis.from_scale(Vector3.ONE * 1.15), mid + ahead * (CAR_LAMP.z + 0.1)
						+ side * s * CAR_LAMP.x + Vector3.UP * CAR_LAMP.y))
			pools.append(Transform3D(Basis(side * 4.2, ahead * 4.6, Vector3.UP), mid + ahead * 4.0 + Vector3.UP * 0.12))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = QuadMesh.new()
		mm.instance_count = spots.size() + pools.size()
		for i in mm.instance_count:
			var spot := i < spots.size()
			mm.set_instance_transform(i, spots[i] if spot else pools[i - spots.size()])
			mm.set_instance_color(i, HEADLIGHT * (2.4 if spot else 0.5))
			mm.set_instance_custom_data(i, Color(1.0 if spot else 0.0, 0.0, 0.0, 0.0))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		var mat := ShaderMaterial.new()
		mat.shader = GLOW_SHADER
		mat.render_priority = 1   # after the post-process quad, or it paints over them
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_headlights.append(mat)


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
func _build_mist(g: float) -> void:
	if _mist_amount <= 0.0:
		return
	var noise := FastNoiseLite.new()
	noise.seed = 8
	noise.frequency = 0.012
	noise.fractal_octaves = 4
	var tex := NoiseTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.seamless = true
	tex.generate_mipmaps = true
	tex.noise = noise
	_mist = ShaderMaterial.new()
	_mist.shader = MIST_SHADER
	_mist.render_priority = 2   # over the post-process quad and the headlights' glow
	_mist.set_shader_parameter(&"noise_tex", tex)
	_mist.set_shader_parameter(&"amount", _mist_amount)
	_mist.set_shader_parameter(&"ground", g)
	_mist.set_shader_parameter(&"depth_m", MIST_DEPTH)
	_mist.set_shader_parameter(&"tower", Vector3(MlotekLights.O.x, g, MlotekLights.O.y))
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	var node := MeshInstance3D.new()
	node.mesh = quad
	node.material_override = _mist
	node.extra_cull_margin = 16384.0
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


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


## A light that is up in the first picture, goes out at `off` and comes back at `on`.
static func _breath(t: float, off: float, on: float) -> float:
	return maxf(1.0 - smoothstep(off, off + GLOW_OUT, t), smoothstep(on, on + GLOW_UP, t))


func _head_colour(u: float) -> Color:
	return HEAD_LEFT.lerp(HEAD_RIGHT, smoothstep(0.35, 0.95, u))


## The head keeps a last ember while the tower sleeps.
func _head_level(t: float) -> float:
	return lerpf(0.16, 1.0, maxf(1.0 - smoothstep(0.1, 1.2, t), smoothstep(5.0, 7.5, t)))


## The city's own lamps and windows.
func _city_level(t: float) -> float:
	return clampf(maxf(1.0 - smoothstep(0.1, 1.7, t), smoothstep(CITY_FROM, CITY_TO, t)), DARK, 1.0)


func _pose(t: float) -> void:
	var list: Array = _panes.get_meta(&"panes")
	var head := _head_level(t)
	for i in list.size():
		var p: Dictionary = list[i]
		var level := head
		var seed_ := 0.4
		if _flat_of[i] <= -2:
			level = _breath(t, p["off"], p["on"]) * float(p["gain"])
			_panes.set_instance_color(i, p["lamp"])
		elif _flat_of[i] < 0:
			_panes.set_instance_color(i, _head_colour(_head_u[i]))
		else:
			var f := _flats[_flat_of[i]]
			level = 1.25 if f.get("awake", false) else _breath(t, f["off"], f["wake"]) * float(f["gain"])
			if is_inf(f["wake"]):
				level = 0.0
			seed_ = f["seed"]
			# Nobody lights the whole flat.
			var room: int = p.get("room", 0)
			if room > 0 and _hash(seed_ * 33.0, 2.0 + room) < ROOM_OFF and not (f.get("awake", false) or f.get("late", false)):
				level = 0.0
			seed_ = fposmod(seed_ + room * 0.37, 1.0)   # each room hangs its own curtains
			var lamp: Color = f["lamp"]
			_panes.set_instance_color(i, Color(lamp * 0.5, 0.2) if p.has("cloth") else lamp)
		_panes.set_instance_custom_data(i, Color(level, seed_, p["u"], p["du"]))
	_head_lamp.light_color = _head_colour(0.8)
	_head_lamp.light_energy = head * 0.9
	_head_lamp.visible = head > 0.01
	for k in CARS.size():
		_headlights[k].set_shader_parameter(&"level", _breath(t, 1.0, CARS[k][0]))
	RenderingServer.global_shader_parameter_set("lights_on", _city_level(t))
	if _mist != null:
		_mist.set_shader_parameter(&"phase", t / LENGTH)
		_mist.set_shader_parameter(&"city", _city_level(t))
	for sign: Node3D in _signs:
		sign.visible = _city_level(t) > 0.35
	# The moonlit ground goes down with the city, or the lawn and the crowns outshine the one window.
	var tod: Object = _main.get("tod")
	if tod != null:
		var env: Environment = tod.get("env")
		var sun: DirectionalLight3D = tod.get("sun")
		if _ambient < 0.0:
			_ambient = env.ambient_light_energy
			_moon = sun.light_energy
		var night := lerpf(NIGHT_DIP, 1.0, _city_level(t))
		env.ambient_light_energy = _ambient * night
		sun.light_energy = _moon * night
	_pose_tram(t)


func _pose_tram(t: float) -> void:
	var s := TRAM_EDGE - 6.0 + TRAM_SPEED * (t - TRAM_AT)
	_tram.visible = t >= TRAM_AT - 0.4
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
			_signs = _map.find_children("LandmarkSigns*", "Node3D", true, false)
			print("reel: %d neon holders" % _signs.size())
			if _bare:
				RenderingServer.global_shader_parameter_set("tree_season", Vector4(1.0, 1.0, 0.0, 0.0))
			print("reel: mlotek t 0 at game frame %d" % int(_main.get("frame")))
		_elapsed += dt
	_pose(fposmod(t, LENGTH) if t >= 0.0 else 0.0)
