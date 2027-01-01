extends RefCounted
## The ground-floor kit's part of check_fronts.gd (ground_kit.gd, docs/design/shopfronts.md): rows of every kind are built
## on flat ground and on an 8 % slope and must hold, whatever the seed:
##   - HOLE: no line of sight through the wall, looked at straight, from both sides along the street, from above and from below;
##   - ZFIGHT, DEGENERATE, BADNORMAL, FLOAT, plain: mesh_probe.gd's counts, all 0 (FLOAT on flat ground only: it knows no slope);
##   - WINDING: a triangle faces the way its normal says (the building material culls the back);
##   - DOOR: every opening lies inside the row, in order, on its own pavement; a door and a gate leave 2.05 m to walk through;
##   - REPEAT: the same spec gives the same mesh, and a kit made with `on` draws into its host's mesh and lists;
##   - TRADE: every trade of shopfronts.json has goods, a hanging sign and names that the letters can write and no brand owns.

const GroundKit := preload("res://scripts/ground_kit.gd")
const Fakes := preload("res://tools/fakes.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const KINDS := ["kamienica", "interwar", "mdm", "pawilon", "blok", "biuro"]
const SEEDS := [3, 11, 42]
const DOOR := 2.05
const STEP := 0.35   ## the sight lines' grid on the wall
const EDGE := 1.0    ## and how far from the row's ends they start: the neighbour's wall closes those
const SIGHTS := [Vector2(0, 0), Vector2(1, 0), Vector2(-1, 0), Vector2(0.4, -0.6), Vector2(-0.4, 0.5)]   ## (along, up) for each metre in

class Slope extends Fakes.BuilderMap:
	var grade := 0.0
	func terrain_height(x: float, _z: float) -> float: return x * grade
	func ground_height(x: float, _z: float) -> float: return x * grade

var map := Slope.new()   ## under every row; only its grade changes

var problems: Array[String] = []
var rows := 0
var most := {}   ## kind -> the most triangles in a metre of front


func run(probe: MeshProbe) -> void:
	for kind: String in KINDS:
		for seed: int in SEEDS:
			for grade: float in [0.0, 0.08]:
				_row(probe, "%s/%d/%d%%" % [kind, seed, roundi(grade * 100)], {"kit": kind, "seed": seed}, 12.0 + seed % 9, grade)
	_row(probe, "mdm arcade", {"kit": "mdm", "seed": 5, "arcade": true}, 20.0, 0.0)
	_row(probe, "pawilon under a slab", {"kit": "pawilon", "seed": 7, "slab": false}, 20.0, 0.0)
	for grade: float in [0.0, 0.08]:
		_row(probe, "measured/%d%%" % roundi(grade * 100), _measured(), 19.0, grade)
	_trades()
	_selftest(probe)
	map.free()


## The probe must see what it is for: a sound row is broken in four ways, and each break must be found.
func _selftest(probe: MeshProbe) -> void:
	var kept := problems
	var sound: MeshProbe.Recorder = _build({"kit": "kamienica", "seed": 3}, 15.0, 4.6, 0.0)["rec"]
	var widest := 0
	var most_area := 0.0
	for t in sound.pos.size() / 3:   # the largest face to the street that nothing else covers: a window's back wall
		var area := (sound.pos[t * 3 + 1] - sound.pos[t * 3]).cross(sound.pos[t * 3 + 2] - sound.pos[t * 3]).length()
		if area > most_area and sound.norms[t * 3].z > 0.9 and sound.pos[t * 3].z < -0.2:
			most_area = area
			widest = t
	for fault: String in ["hole", "turned", "doubled", "hanging"]:
		var rec := MeshProbe.Recorder.new()
		rec.pos = sound.pos.duplicate()
		rec.norms = sound.norms.duplicate()
		rec.codes = sound.codes.duplicate()
		problems = []
		var tri := rec.pos.slice(widest * 3, widest * 3 + 3)
		match fault:
			"hole":
				for i in 3:
					rec.pos[widest * 3 + i] = tri[0]
			"turned":
				rec.pos[widest * 3 + 1] = tri[2]
				rec.pos[widest * 3 + 2] = tri[1]
			"doubled", "hanging":
				for i in 3:
					rec.pos.append(tri[i] + (Vector3(0.0, 0.0, 0.008) if fault == "doubled" else Vector3(0.0, 9.0, 9.0)))
					rec.norms.append(Vector3.BACK)
					rec.codes.append(3.0)
		_judge(probe, "selftest", rec, 0.0)
		for sight: Vector2 in SIGHTS:
			_sight("selftest", rec, sight, 15.0, 4.6, 0.0)
		var word: String = {"hole": "holes", "turned": "wrong way", "doubled": "zfight", "hanging": "float"}[fault]
		if not problems.any(func(line: String) -> bool: return word in line):
			kept.append("selftest: a row with a %s face passed" % fault)
	problems = kept


## A plain wall with every sort of opening at its own place, and what may hang on it.
func _measured() -> Dictionary:
	return {"kit": "kamienica", "seed": 63, "courses": 0.45, "number": "63", "white_frames": true, "units": [
		{"k": "door", "at": 2.0, "w": 1.7, "glazed": true}, {"k": "shop", "at": 5.0, "w": 1.6, "trade": "kawa", "band": ["#a3202e", "KAWA"]},
		{"k": "gate", "at": 8.4, "w": 2.4, "arch": true}, {"k": "shop", "at": 11.8, "w": 1.5, "trade": "moda", "arch": true, "bulbs": true},
		{"k": "window", "at": 14.6, "w": 1.2, "poster": "#efe2c4", "transom": false, "garland": "#d23b8e"}, {"k": "gate", "at": 17.3, "w": 2.2, "closed": true}],
		"signs": [{"over": [5.0, 5.0], "text": "KAWA", "style": "gold letters"},
			{"over": [11.0, 12.6], "text": "WIĄZANKA", "style": "cream board"}],
		"awnings": [{"span": [10.6, 13.0], "color": "#1f3a6e", "text": "MODA"}]}


func _build(spec: Dictionary, w: float, top: float, grade: float) -> Dictionary:
	var host := GroundKit.new()
	map.grade = grade
	host.map = map
	host.st = MeshProbe.Recorder.new()
	host._night_site = Vector2.ZERO
	host.kit_night("flats_warm", 20.0)
	host.kit_front_out(Vector2.ZERO, Vector2(w, 0.0), Vector2(0.0, 1.0))
	var kit := GroundKit.on(host)
	var units: Array[Dictionary] = kit.kit_ground_units(w, spec)
	var levels: Array[float] = []
	var u := 0.0
	for unit: Dictionary in units:
		levels.append(float(unit.get("at", u + float(unit["w"]) * 0.5)) * grade)
		u += float(unit["w"])
	var records: Array[Dictionary] = kit.kit_ground_row(0.0, w, -0.6, top, levels, spec.merged({"units": units}, true))
	return {"rec": host.st, "records": records, "units": units}


func _row(probe: MeshProbe, name: String, spec: Dictionary, w: float, grade: float) -> void:
	rows += 1
	var top := 4.6 + w * grade
	var built := _build(spec, w, top, grade)
	var rec: MeshProbe.Recorder = built["rec"]
	if rec.pos.is_empty():
		problems.append("%s: nothing drawn into the host's mesh" % name)
		return
	var kind: String = spec["kit"]
	most[kind] = maxf(most.get(kind, 0.0), rec.pos.size() / 3.0 / w)
	_judge(probe, name, rec, grade)
	_openings(name, built["records"], w, top)
	for sight: Vector2 in SIGHTS:
		_sight(name, rec, sight, w, top, grade)
	var again: MeshProbe.Recorder = _build(spec, w, top, grade)["rec"]
	if again.pos != rec.pos or again.codes != rec.codes:
		problems.append("%s: the same spec built another mesh" % name)


func _judge(probe: MeshProbe, name: String, rec: MeshProbe.Recorder, grade: float) -> void:
	var f := probe.examine("ground_row", rec)
	for key: String in ["zfight", "degenerate", "badnormal", "float", "plain"]:
		if int(f[key]) > 0 and not (key == "float" and grade > 0.0):
			problems.append("%s: %d %s%s" % [name, f[key], key, " at %s" % [f["at_" + key].slice(0, 3)] if f.has("at_" + key) else ""])
	var turned := 0
	for t in rec.pos.size() / 3:
		if (rec.pos[t * 3 + 1] - rec.pos[t * 3]).cross(rec.pos[t * 3 + 2] - rec.pos[t * 3]).dot(rec.norms[t * 3]) > 0.0:
			turned += 1
	if turned > 0:
		problems.append("%s: %d triangles face the wrong way" % [name, turned])


func _openings(name: String, records: Array[Dictionary], w: float, top: float) -> void:
	var last := -0.001
	for r: Dictionary in records:
		var span: Vector2 = r["u"]
		if span.x < last or span.y > w + 0.001 or span.y <= span.x or float(r["head"]) > top:
			problems.append("%s: a %s at %s lies outside its place" % [name, r["kind"], span])
		last = span.y - 0.001
		if r["kind"] in ["door", "gate"] and float(r["clear_head"]) - float(r["threshold"]) < DOOR - 0.001:
			problems.append("%s: a %s leaves only %.2f m to walk through" % [name, r["kind"], float(r["clear_head"]) - float(r["threshold"])])


## Every line of sight in one direction meets a face turned to the viewer. The faces are slid along the sight onto the wall's
## plane, so the test is a point in a flat triangle.
func _sight(name: String, rec: MeshProbe.Recorder, sight: Vector2, w: float, top: float, grade: float) -> void:
	var look := Vector3(sight.x, sight.y, -1.0)
	var cells := {}
	for t in rec.pos.size() / 3:
		if rec.norms[t * 3].dot(look) > -0.001:
			continue
		var flat := PackedVector2Array()
		for i in 3:
			var p := rec.pos[t * 3 + i]
			flat.append(Vector2(p.x + p.z * sight.x, p.y + p.z * sight.y))
		var lo := flat[0].min(flat[1]).min(flat[2])
		var hi := flat[0].max(flat[1]).max(flat[2])
		for i in range(floori(lo.x), floori(hi.x) + 1):
			for j in range(floori(lo.y), floori(hi.y) + 1):
				if not cells.has(Vector2i(i, j)):
					cells[Vector2i(i, j)] = []
				cells[Vector2i(i, j)].append(flat)
	var missed := 0
	var at := Vector2.ZERO
	var u := EDGE
	while u < w - EDGE:
		var y := u * grade + 0.06
		while y < top - 0.05:
			var p := Vector2(u, y)
			var met := false
			for flat: PackedVector2Array in cells.get(Vector2i(floori(u), floori(y)), []):
				if Geometry2D.point_is_inside_triangle(p, flat[0], flat[1], flat[2]):
					met = true
					break
			if not met:
				missed += 1
				at = p
			y += STEP
		u += STEP
	if missed > 0:
		problems.append("%s: %d holes seen along %s, one at %.2f m, %.2f m up" % [name, missed, sight, at.x, at.y])


func _trades() -> void:
	var kit := GroundKit.new()
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var banned: Array = deny.get("names", []) + deny.get("rejected", [])
	for trade: String in GroundKit._shop_trades:
		var row: Dictionary = GroundKit._shop_trades[trade]
		for word: String in row.get("names", []):
			if banned.any(func(brand: String) -> bool: return " %s " % brand.to_upper() in " %s " % word):
				problems.append("shopfronts.json %s: %s is on the brand denylist" % [trade, word])
			for ch: String in word:
				if ch != " " and not GroundKit._shop_glyphs.has(ch):
					problems.append("shopfronts.json %s: no letter for '%s' in %s" % [trade, ch, word])
		for part: String in ["goods", "blade"]:
			var rec := MeshProbe.Recorder.new()
			map.grade = 0.0
			kit.map = map
			kit.st = rec
			kit.kit_front_out(Vector2.ZERO, Vector2(6.0, 0.0), Vector2(0.0, 1.0))
			if part == "goods":
				kit.kit_shop_goods(1.0, 4.0, 0.6, 2.8, -0.5, -0.05, trade, 3)
			else:
				kit.kit_shop_blade(3.0, 3.4, row["blade"], row["names"][0], Color.DARK_RED, Color.WHITE, true)
			if rec.pos.is_empty():
				problems.append("shopfronts.json %s: no %s are drawn" % [trade, part])
