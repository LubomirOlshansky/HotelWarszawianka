extends Node3D
## The Młotek light reel's rig (F 2026-12-22), --reel=mlotek[,START[,bare][,mistN][,fromN][,deep|,cold][,two_step|,two_step_drop|,two_step_breath|,dance_NAME]] (bare: the trees without
## leaves; mistN: N % of the mist): a 10 s loop at F's frame (7 s was too quick to follow, F), a mood and not a joke (F), but a play of
## light and not a switch (F, after v7). Sound and light are one score (F: an audio-visual performance):
## slow post-punk, sixteen beats at 96 BPM, counted here in eighths (STEP). Who plays what:
## the first chord = the whole hill, and its echo is the dark running out from the head; the bass alone =
## homes waking in the tower, a note a window, low notes low; the guitar = the bridge towers' belfries;
## the snare = flats of Smolna 10; the kick = the cars' headlights; the synth's melody = a light walking
## along the head, by its pitch, and the mist round it; the drum fill = the run up the floors. In the
## half beat of silence at the end the lit hill just stands there, so that the story reads: all lit, dark,
## one window, others answer, all lit.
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
const PromoMist := preload("res://scripts/promo_mist.gd")
const PromoDance := preload("res://scripts/promo_dance.gd")
const PANE_SHADER := preload("res://shaders/promo_pane.gdshader")

const STEP := 10.0 / 32.0   # an eighth of the post-punk loop
const NOTE_WIDE := 0.13
const NOTE_RINGS := 0.45
## The scores: every time (s) a light answers a sound. `post_punk` is our own loop (music/postpunk.py);
## `two_step` is a broken 135 BPM beat with a quiet lead-in: three bars from 2.685 s, 1.773 s each, whose
## bass drum lights a third of the hill at a time, and whose bell, late in each bar, answers in the head.
## melody: when and where on the head (0 its violet end, 1 its magenta one). climb: the tower's floors in
## parts, each [from, to, share of the floors at its top]. knocks: single windows (floor and row).
const BAR := 1.773
const DROP := 2.685
const BREATH := 0.906
const SCORES := {
	"post_punk": {"length": 10.0, "dark": 0.7,
		"melody": [[16 * STEP, 0.05], [19 * STEP, 0.25], [20 * STEP, 0.5], [22 * STEP, 0.38], [24 * STEP, 0.17], [26 * STEP, 0.38], [28 * STEP, 0.5], [29 * STEP, 1.0]],
		"knocks": {Vector2i(14, 3): 10 * STEP, Vector2i(12, 5): 12 * STEP, Vector2i(7, 3): 13 * STEP, Vector2i(5, 14): 15 * STEP},
		"knocks_smolna": [14 * STEP, 18 * STEP, 22 * STEP],
		"climb": [[21 * STEP, 28.5 * STEP, 1.0]], "head": 29 * STEP, "city": [23 * STEP, 29 * STEP],
		"shop": 23 * STEP, "sign": 24 * STEP, "smolna": 24 * STEP, "storey": 0.13, "offices": 26 * STEP,
		"tram": 18 * STEP, "belfries": {"S": 14 * STEP, "N": 20 * STEP}, "towers": 20 * STEP, "towers_rise": 5 * STEP,
		"cars": [20 * STEP, 16 * STEP]},
	"two_step": {"length": 8.0, "dark": 0.12,
		"melody": [[DROP + 1.34, 0.3], [DROP + BAR + 1.34, 0.65], [DROP + 2.0 * BAR + 1.34, 1.0]],
		"knocks": {Vector2i(12, 5): DROP + 0.44, Vector2i(14, 3): DROP + 0.67, Vector2i(16, 10): DROP + 1.03, Vector2i(15, 14): DROP + BAR + 0.67},
		"knocks_smolna": [DROP + 0.22, DROP + 0.67, DROP + 1.25],
		"climb": [[DROP, DROP + 0.26, 0.34], [DROP + BAR, DROP + BAR + 0.26, 0.67], [DROP + 2.0 * BAR, DROP + 2.0 * BAR + 0.3, 1.0]],
		"head": DROP + 2.0 * BAR + 1.34, "city": [DROP + 2.0 * BAR, DROP + 2.0 * BAR + 0.7],
		"shop": DROP + BAR, "sign": DROP + BAR + 0.44, "smolna": DROP + BAR, "storey": 0.05, "offices": DROP + 2.0 * BAR,
		"tram": DROP + BAR, "belfries": {"S": DROP + 1.34, "N": DROP + BAR + 1.34}, "towers": DROP + 2.0 * BAR, "towers_rise": 0.35,
		"cars": [DROP + BAR, DROP]},
	# The same beat from its first bass drum on, four bars, without the quiet lead-in (F). Bar 1 the whole
	# hill, going dark; bar 2 single windows, a hit a window; bar 3 the houses fill; bar 4 the city.
	"two_step_drop": {"length": 170.0 / 24.0, "dark": 0.35,
		"melody": [[1.345, 0.3], [BAR + 1.345, 0.65], [2.0 * BAR + 1.345, 0.9]],
		"knocks": {Vector2i(12, 5): BAR, Vector2i(14, 3): BAR + 0.44, Vector2i(7, 3): BAR + 0.67, Vector2i(16, 10): BAR + 1.03},
		"knocks_smolna": [BAR + 0.22, BAR + 0.67, BAR + 1.25],
		"climb": [[2.0 * BAR, 2.0 * BAR + 0.22, 0.34], [2.0 * BAR + 0.67, 2.0 * BAR + 0.89, 0.62], [3.0 * BAR, 3.0 * BAR + 0.3, 1.0]],
		"head": 3.0 * BAR + 1.345, "city": [3.0 * BAR, 3.0 * BAR + 0.6],
		"shop": 2.0 * BAR, "sign": 2.0 * BAR + 0.67, "smolna": 2.0 * BAR + 0.44, "storey": 0.05, "offices": 3.0 * BAR + 0.44,
		"tram": 2.0 * BAR, "belfries": {"S": BAR + 1.345, "N": 2.0 * BAR + 1.345}, "towers": 3.0 * BAR, "towers_rise": 0.35,
		"cars": [2.0 * BAR, BAR]},
	# And with one quiet second before it, in which the hill goes out (F's other idea): then every bar's
	# bass drum brings a part of it back.
	"two_step_breath": {"length": 8.0, "dark": 0.03, "dark_run": 0.5,
		"melody": [[BREATH + 1.345, 0.3], [BREATH + BAR + 1.345, 0.65], [BREATH + 2.0 * BAR + 1.345, 0.9]],
		"knocks": {Vector2i(12, 5): BREATH + 0.44, Vector2i(14, 3): BREATH + 0.67, Vector2i(16, 10): BREATH + 1.03, Vector2i(15, 14): BREATH + BAR + 0.67},
		"knocks_smolna": [BREATH + 0.22, BREATH + 0.67, BREATH + 1.25],
		"climb": [[BREATH, BREATH + 0.16, 0.34], [BREATH + BAR, BREATH + BAR + 0.22, 0.67], [BREATH + 2.0 * BAR, BREATH + 2.0 * BAR + 0.26, 1.0]],
		"head": BREATH + 3.0 * BAR, "city": [BREATH + 3.0 * BAR, BREATH + 3.0 * BAR + 0.6],
		"shop": BREATH + BAR, "sign": BREATH + BAR + 0.44, "smolna": BREATH + BAR, "storey": 0.05, "offices": BREATH + 3.0 * BAR + 0.44,
		"tram": BREATH + 2.0 * BAR, "belfries": {"S": BREATH + 1.345, "N": BREATH + BAR + 1.345}, "towers": BREATH + 2.0 * BAR + 0.67, "towers_rise": 0.35,
		"cars": [BREATH + 2.0 * BAR, BREATH]},
}
## `lights_on` when the city is out: over 0, so that the shaders' night branches (and the dark
## glass they draw) still run.
const DARK := 0.002
## The window that never sleeps: its floor and its row in mlotek_lights.gd's ROW (the south face's middle).
const AWAKE := Vector2i(9, 4)
## A lamp's glow coming up and going down (s), and how far over its own level it starts: the light that
## travels is brightest at its front.
const GLOW_UP := 0.10
const GLOW_OUT := 0.22
const FRONT := 0.9
const FRONT_FADE := 0.55
## The dark runs out from the head: how fast (m/s), from when, and how far the rows are off the line.
const DARK_SPEED := 90.0
const RAGGED := 0.16
## How the light up the tower gathers speed.
const CLIMB_RUN := 0.62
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
## Nights for this reel instead of the game's own blue and violet one (F: he does not like that colour).
## `deep` is a black, neutral night; `cold` a grey and slightly green one, wet concrete. The words of --reel.
const NIGHTS := {
	"deep": {"ambient": Color("#36415a"), "ambient_energy": 0.24, "sun": Color("#b4c3da"), "sun_energy": 0.26,
		"sky_top": Color("#010206"), "sky_bottom": Color("#0a101c"), "sky": Color(0.05, 0.065, 0.10),
		"tone_amount": 0.6, "tone_shadow": Vector3(0.94, 0.99, 1.08), "tone_light": Vector3(1.06, 1.0, 0.92),
		"moonlit": Vector3(0.016, 0.022, 0.032), "lamplit": Vector3(0.060, 0.048, 0.034)},
	"cold": {"ambient": Color("#3c4a4c"), "ambient_energy": 0.30, "sun": Color("#b9c9c6"), "sun_energy": 0.30,
		"sky_top": Color("#020405"), "sky_bottom": Color("#10191b"), "sky": Color(0.06, 0.08, 0.085),
		"tone_amount": 0.7, "tone_shadow": Vector3(0.93, 1.03, 1.02), "tone_light": Vector3(1.05, 1.01, 0.90),
		"moonlit": Vector3(0.020, 0.028, 0.030), "lamplit": Vector3(0.058, 0.050, 0.036)},
}
## Smolna 10: the shop catches the light, its sign, then the flats storey by storey. Then the offices
## between the two houses.
## Offices late in the evening: most are empty, the rest a warm white.
const OFFICE_AWAY := 0.5
const OFFICE_LIGHT := Color(1.0, 0.80, 0.56, 1.0)
const SHOP_LIGHT := Color(1.0, 0.86, 0.68, 0.0)
const SIGN_RED := Color(1.0, 0.04, 0.05, 0.0)
const SIGN_WHITE := Color(1.0, 0.95, 0.88, 0.0)
## The tram enters with the light and leaves in the next round's dark: longer than the loop is allowed.
const TRAM_SPEED := 14.0
## The bridge towers: one belfry, then the other as the tram comes by, then every light from the foot up.
## In two rows of the car park a few cars have their headlights on: when, and each car's x, z and yaw
## (rows B and D of tools/mlotek_carpark.py).
const CARS := [
	[[
		[89.65, 87.72, -2.704], [91.82, 87.08, 0.313], [96.76, 86.04, 0.244], [98.77, 84.96, 0.328],
		[100.83, 84.04, 0.316], [103.41, 83.79, -2.762], [105.65, 82.84, -2.821], [112.49, 80.67, -2.707],
		[114.84, 79.96, 0.262], [116.89, 78.94, -2.817], [119.18, 78.02, -2.791], [121.53, 77.35, 0.292]]],
	[[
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
## The mist (F, promo_mist.gd): how much of it. Over half of it washes the game's colours out (F).
const MIST := 0.45
## The head's middle: x and z, and its height over the tower's ground.
const HEAD := Vector3(100.0, 59.3, 27.0)
## The track along Aleje and out on the viaduct (centrum.json trams), with the deck of each leg, and how
## far along it the picture's left edge is.
const TRAM_WAY := [[-51.9, 192.5, 189.1, 111.5, -1], [189.1, 111.5, 472.5, 17.0, 3]]
const TRAM_EDGE := 222.5

var _map: Node3D
var _score: Dictionary = SCORES["post_punk"]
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
var _length := 10.0
var _tram_panes: MultiMesh
var _tram_way := Curve3D.new()
var _head_lamp: OmniLight3D
var _ambient := -1.0
var _moon := 0.0
var _night := {}
## A dance from a file (promo_dance.gd) instead of a score: its lights, and each one's moves.
var _dance := {}
var _dance_items: Array[Dictionary] = []
var _dance_plan: Array[Array] = []
## Where the city, the two rows of cars and the whole head stand in `_dance_items`, after the panes.
var _dance_extra := 0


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
		elif SCORES.has(word):
			r._score = SCORES[word]
			r._length = r._score["length"]
		elif word.begins_with("dance_"):
			r._dance = PromoDance.read(word.trim_prefix("dance_"))
			r._score = (SCORES["two_step_drop"] as Dictionary).duplicate()
			r._length = r._dance["length"]
			r._score["knocks"] = PromoDance.windows(r._dance)
			r._score["knocks_smolna"] = []
			r._score["tram"] = r._dance.get("tram", 0.0)
		elif NIGHTS.has(word):
			r._night = NIGHTS[word]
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
	_table_windows("smolna_10a", list)
	_table_windows("foksal_city", list)
	_bridge_towers(list)
	var head := Vector3(HEAD.x, g + HEAD.y, HEAD.z)
	for row: Dictionary in list:
		var rag := _hash(float(row["flat"]) if row["flat"] < 0 else float(_flats[row["flat"]]["seed"]) * 57.0, 4.0)
		row["off"] = float(_score["dark"]) + minf((row["at"] as Vector3).distance_to(head) / DARK_SPEED, 1.1) * float(_score.get("dark_run", 1.0)) + rag * RAGGED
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
	var knocks: Dictionary = _score["knocks"]
	var id := Vector3i(row if spot == AWAKE or knocks.has(spot) else -1, floor_no, flat)
	if not _flat_ids.has(id):
		_flat_ids[id] = _flats.size()
		var h := _hash(floor_no + 3.0, flat * 7.0 + 1.0)
		_flats.append({"floor": floor_no, "seed": h, "wake": knocks[spot] if knocks.has(spot) else _wake_time(floor_no, h),
				"lamp": TELEVISION if h > 0.95 else Color(LAMPS[int(h * 53.0) % 4], 1.0),
				"gain": lerpf(0.5, 1.45, _hash(h * 90.0, 3.0)), "spot": spot, "awake": spot == AWAKE, "whole": spot == AWAKE or knocks.has(spot)})
	return _flat_ids[id]


## When a flat's light comes back: storey by storey, faster and faster. INF for the flats that stay dark.
func _wake_time(floor_no: int, h: float) -> float:
	if h < AWAY:
		return INF
	var share := floor_no / float(MlotekLights.FLOORS)
	var low := 0.0
	var rag := (_hash(h * 70.0, 9.0) - 0.5) * RAGGED
	for part: Array in _score["climb"]:
		if share < part[2]:
			# After the beat and never before it, where the light comes in parts.
			return lerpf(part[0], part[1], pow((share - low) / (float(part[2]) - low), CLIMB_RUN)) + (rag if low == 0.0 and part[2] == 1.0 else absf(rag))
		low = part[2]
	return INF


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
	var office := site == "foksal_city"
	var first := _flats.size()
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
				"who": "offices" if office else "shop", "floor": row["floor"],
				"w": row["w"], "h": row["h"], "flat": -2,
				"u": ((row["centre"] as Vector3).dot(row["right"]) - float(row["w"]) * 0.5 - span.x) / width,
				"du": float(row["w"]) / width, "on": float(_score["shop"]), "lamp": SHOP_LIGHT, "gain": 1.0}
		match String(row["kind"]):
			"sign":
				pane["on"] = float(_score["sign"])
				pane["who"] = "sign"
				pane["lamp"] = SIGN_RED if row["face"] == "sign_ten" else SIGN_WHITE
				pane["gain"] = 1.8
				if row.has("ring"):
					pane["lamp"] = Color(SIGN_RED, 0.1)
					pane["u"] = float(row["ring"]) / float(row["w"])
					pane["du"] = float(row["ring"]) / float(row["h"])
			"window", "blind":
				var id := Vector3i(100 + absi((site + String(row["face"])).hash()) % 1000, row["floor"], row["flat"])
				if not _flat_ids.has(id):
					var h := _hash(row["floor"] * 3.0 + id.x, row["flat"] * 11.0 + 2.0)
					_flat_ids[id] = _flats.size()
					var away := OFFICE_AWAY if office else AWAY
					var from: float = _score["offices"] if office else _score["smolna"]
					_flats.append({"seed": h, "wake": INF if h < away else from + float(_score["storey"]) * float(row["floor"]) + (_hash(h * 41.0, 5.0) - 0.5) * RAGGED,
							"lamp": OFFICE_LIGHT if office else TELEVISION if h > 0.94 else Color(LAMPS[int(h * 53.0) % 4], 1.0),
							"gain": lerpf(0.5, 1.45, _hash(h * 90.0, 3.0))})
				pane["flat"] = _flat_ids[id]
				pane["who"] = "offices" if office else "smolna"
				if row["kind"] == "blind":
					pane["cloth"] = true
		list.append(pane)
	print("reel: %s %d rows" % [site, rows.size()])
	if site != "smolna_10":
		return
	# A few of its flats, spread over the front, join the knocks.
	var fit: Array[Dictionary] = []
	for i in range(first, _flats.size()):
		if not is_inf(_flats[i]["wake"]) and _flats[i]["lamp"] != TELEVISION:
			fit.append(_flats[i])
	fit.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _hash(a["seed"] * 91.0, 6.0) < _hash(b["seed"] * 91.0, 6.0))
	for k in mini((_score["knocks_smolna"] as Array).size(), fit.size()):
		fit[k]["wake"] = _score["knocks_smolna"][k]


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
		var pane := {"who": "belfry_" + id[1].to_lower() if belfry else "gates", "at": (row["at"] as Vector3) + out * (0.22 if lamp else (0.06 if belfry else 0.012)), "right": Vector3.UP.cross(out),
				"w": row["w"], "h": row["h"], "flat": -3, "u": 0.0, "du": 0.0, "gain": 1.1 if belfry else 0.9,
				"lamp": BELFRY_AMBER if belfry else TOWER_WARM,
				"on": (_score["belfries"] as Dictionary).get(id[1], _score["towers"]) if belfry else float(_score["towers"]) + float(_score["towers_rise"]) * (row["at"].y - low) / maxf(high - low, 0.01)}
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
		for car: Array in row[0]:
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
		if _dance.is_empty():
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
	_mist = PromoMist.build(self, _mist_amount, Vector3(MlotekLights.O.x, g, MlotekLights.O.y)).mat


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


## A lamp that is up in the first picture, goes out at `off` and comes back at `on`, brightest as the
## light arrives. Its age runs on over the loop's seam.
func _breath(t: float, off: float, on: float) -> float:
	var up := smoothstep(on, on + GLOW_UP, t) if t >= on else 1.0 - smoothstep(off, off + GLOW_OUT, t)
	var age := t - on if t >= on else t + _length - on
	return up * (1.0 + FRONT * exp(-age / FRONT_FADE))


func _head_colour(u: float) -> Color:
	return HEAD_LEFT.lerp(HEAD_RIGHT, smoothstep(0.35, 0.95, u))


## The head at one point of its length: an ember while the tower sleeps, the melody's note walking along
## it, all of it from the last note on. u under 0 asks for the whole head's light.
func _head_level(t: float, u := -1.0) -> float:
	if not _dance_plan.is_empty():
		return 1.5 * PromoDance.level(_dance_plan[_dance_extra + 3], t, _length)
	var dark: float = _score["dark"]
	var head_at: float = _score["head"]
	var all := maxf(1.0 - smoothstep(dark - 0.1, dark + 1.3 * float(_score.get("dark_run", 1.0)), t), smoothstep(head_at, head_at + 0.12, t))
	var note := 0.0
	for n: Array in _score["melody"]:
		var age := t - float(n[0])
		if age >= 0.0:
			var near := 0.4 if u < 0.0 else exp(-pow((u - float(n[1])) / NOTE_WIDE, 2.0))
			note = maxf(note, near * minf(age / 0.03, 1.0) * exp(-maxf(age - 0.12, 0.0) / NOTE_RINGS))
	return lerpf(maxf(0.16, note * 1.5), 1.5, all)


func _danced(i: int, t: float) -> float:
	return PromoDance.level(_dance_plan[i], t, _length)


## Every light as the dance knows it: its group, its place in the picture (a flat's rooms share one),
## its floor and its own number. After the panes: the city, the two rows of cars, the head's lamp.
func _learn_dance(list: Array) -> void:
	var cam := get_viewport().get_camera_3d()
	var size := get_viewport().get_visible_rect().size
	var sums := {}
	for i in list.size():
		var p: Dictionary = list[i]
		var at := cam.unproject_position(p["at"]) / size
		var item := {"who": p.get("who", "head"), "floor": p.get("floor", 0), "x": at.x, "y": at.y, "u": p["u"], "rand": _hash(i, 8.0)}
		if _flat_of[i] >= 0:
			var f := _flats[_flat_of[i]]
			if f.has("spot"):
				item["who"] = "awake" if f["awake"] else "tower"
				item["floor"] = f["floor"]
				if f["whole"]:
					item["window"] = f["spot"]
			item["rand"] = _hash(float(f["seed"]) * 61.0, 7.0)
			var sum: Vector3 = sums.get(_flat_of[i], Vector3.ZERO)
			sums[_flat_of[i]] = sum + Vector3(at.x, at.y, 1.0)
		_dance_items.append(item)
	for i in list.size():
		if sums.has(_flat_of[i]):
			var sum: Vector3 = sums[_flat_of[i]]
			_dance_items[i]["x"] = sum.x / sum.z
			_dance_items[i]["y"] = sum.y / sum.z
	_dance_extra = list.size()
	_dance_items.append({"who": "city", "x": 0.5, "y": 0.1, "rand": 0.5})
	for k in CARS.size():
		_dance_items.append({"who": "cars_front" if k == 1 else "cars_back", "x": 0.3, "y": 0.65, "rand": 0.5})
	_dance_items.append({"who": "head", "u": 0.8, "x": 0.8, "y": 0.2, "rand": 0.5})
	_dance_plan = PromoDance.compile(_dance, _dance_items)
	var boxes := {}
	for item: Dictionary in _dance_items:
		var b: Array = boxes.get_or_add(item["who"], [0, 9.0, -9.0, 9.0, -9.0, 99, -9])
		boxes[item["who"]] = [b[0] + 1, minf(b[1], item["x"]), maxf(b[2], item["x"]), minf(b[3], item["y"]), maxf(b[4], item["y"]), mini(b[5], item.get("floor", 0)), maxi(b[6], item.get("floor", 0))]
	for who: String in boxes:
		print("dance: %s n %d x %.2f..%.2f y %.2f..%.2f floors %d..%d" % ([who] + boxes[who]))


## The city's own lamps and windows.
func _city_level(t: float) -> float:
	if not _dance_plan.is_empty():
		return clampf(PromoDance.level(_dance_plan[_dance_extra], t, _length), DARK, 1.0)
	var dark: float = _score["dark"]
	return clampf(maxf(1.0 - smoothstep(dark, dark + 1.4 * float(_score.get("dark_run", 1.0)), t), smoothstep(_score["city"][0], _score["city"][1], t)), DARK, 1.0)


func _pose(t: float) -> void:
	var list: Array = _panes.get_meta(&"panes")
	if not _dance.is_empty() and _dance_plan.is_empty():
		_learn_dance(list)
	var head := _head_level(t)
	for i in list.size():
		var p: Dictionary = list[i]
		var level := head
		var seed_ := 0.4
		if _flat_of[i] <= -2:
			level = (_breath(t, p["off"], p["on"]) if _dance.is_empty() else _danced(i, t)) * float(p["gain"])
			_panes.set_instance_color(i, p["lamp"])
		elif _flat_of[i] < 0:
			level = _head_level(t, _head_u[i]) if _dance.is_empty() else 1.5 * _danced(i, t)
			_panes.set_instance_color(i, _head_colour(_head_u[i]))
		else:
			var f := _flats[_flat_of[i]]
			level = 1.25 if f.get("awake", false) else _breath(t, p["off"], f["wake"]) * float(f["gain"])
			if not _dance.is_empty():
				level = _danced(i, t) * (1.25 if f.get("whole", false) else float(f["gain"]))
			if is_inf(f["wake"]) and not f.get("whole", false):
				level = 0.0
			seed_ = f["seed"]
			# Nobody lights the whole flat.
			var room: int = p.get("room", 0)
			if room > 0 and _hash(seed_ * 33.0, 2.0 + room) < ROOM_OFF and not (f.get("whole", false)):
				level = 0.0
			seed_ = fposmod(seed_ + room * 0.37, 1.0)   # each room hangs its own curtains
			var lamp: Color = f["lamp"]
			_panes.set_instance_color(i, Color(lamp * 0.5, 0.2) if p.has("cloth") else lamp)
		_panes.set_instance_custom_data(i, Color(level, seed_, p["u"], p["du"]))
	_head_lamp.light_color = _head_colour(0.8)
	_head_lamp.light_energy = head * 0.9
	_head_lamp.visible = head > 0.01
	for k in CARS.size():
		_headlights[k].set_shader_parameter(&"level", _danced(_dance_extra + 1 + k, t) if not _dance.is_empty() else _breath(t, float(_score["dark"]) + 0.7 * float(_score.get("dark_run", 1.0)), _score["cars"][k]))
	RenderingServer.global_shader_parameter_set("lights_on", _city_level(t))
	if _mist != null:
		_mist.set_shader_parameter(&"phase", t / _length)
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
			if not _night.is_empty():
				_ambient = _night["ambient_energy"]
				_moon = _night["sun_energy"]
		var night := lerpf(NIGHT_DIP, 1.0, _city_level(t))
		env.ambient_light_energy = _ambient * night
		sun.light_energy = _moon * night
		if not _night.is_empty():
			_grade(env, sun, tod.get("post"))
	_pose_tram(t)


## The reel's own night over the game's: moon and sky light, the picture's tones, the mist.
func _grade(env: Environment, sun: DirectionalLight3D, post: ShaderMaterial) -> void:
	env.ambient_light_color = _night["ambient"]
	sun.light_color = _night["sun"]
	var sky: Color = _night["sky"]
	RenderingServer.global_shader_parameter_set("sky_colour", Vector3(sky.r, sky.g, sky.b))
	var dark := sky.srgb_to_linear()
	RenderingServer.global_shader_parameter_set("night_sky", Vector3(dark.r, dark.g, dark.b))
	for key: String in ["sky_top", "sky_bottom"]:
		var c := (_night[key] as Color).srgb_to_linear()
		post.set_shader_parameter(key, Vector3(c.r, c.g, c.b))
	for key: String in ["tone_amount", "tone_shadow", "tone_light"]:
		post.set_shader_parameter(key, _night[key])
	if _mist != null:
		_mist.set_shader_parameter(&"moonlit", _night["moonlit"])
		_mist.set_shader_parameter(&"lamplit", _night["lamplit"])


func _pose_tram(t: float) -> void:
	# The one that came in at the end of a round is still on its way in the next one's dark.
	var s := TRAM_EDGE - 6.0 + TRAM_SPEED * fposmod(t - float(_score["tram"]), _length)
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
	_pose(fposmod(t + 0.0005, _length) if t >= 0.0 else 0.0)   # the hair keeps a frame on the seam from landing before it
