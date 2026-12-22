extends SceneTree
## Every photo-front house keeps its body (F 2026-12-14, a phone shot at Emilii Plater 18 by Hoża:
## "just a hole in the model"). A photo front (game/data/photo_fronts.json, landmarks/fronts.gd
## `_pf_front`) is a street wall with windows drawn 0.12-0.28 m proud of LoD2's measured mass, which
## stays as the house's body in its skin. LoD2 holds a whole block's houses in one run, and a
## modelled street block that replaces the run by its centre (map_builder.gd `_build_lod2`) dropped
## all of the run's walls, the photo-front house next door included: its front stood alone over a
## dark gap under a floating roof. On every LoD2 run a site replaces, built by the game's own
## `_replaced_lod2_run`:
##   - BODY: no wall triangle whose middle stands in a skin site's house and in no model's zone is
##     dropped (the house keeps its LoD2 walls);
##   - FRONT: every photo front over LoD2 has a kept LoD2 wall within BEHIND m behind its middle
##     (Emilii Plater 18's Hoża-corner wing, b1560, among them);
##   - MODEL: the replaced block's own walls still go (no LoD2 wall kept inside a model's zone);
##   - ROOF: no wall of a modelled block under a measured roof sticks out over it (F 2026-12-22,
##     scripts/block_fit.gd), but a parapet and a tower LoD2 doesn't have.
## Needs game/map/lod2.bin (the map pack); without it says it skipped, OK, and exits 0.
## Prints `check_front_bodies: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_front_bodies.gd

const Landmarks := preload("res://scripts/landmarks.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Fakes := preload("res://tools/fakes.gd")

## How far behind a front's middle (plan, m) a kept LoD2 wall must stand.
const BEHIND := 2.5
## The fronts that lost their body before the fix (pinned, so the case can't drift away).
const PINNED := ["b1560"]
## ROOF: a block's wall this much (m) over every roof within ROOF_NEAR of it sticks out (a parapet is 0.6).
## Over TOWER it is a tower LoD2 doesn't have, which keeps its height.
const OVER_MAX := 0.75
const ROOF_NEAR := 1.6
## Blocks whose house LoD2 doesn't have.
const BARE_MAX := 3

var problems: Array[String] = []
var _all_grid := {}   ## 4 m cell -> every LoD2 wall triangle


func _initialize() -> void:
	if not FileAccess.file_exists("res://map/lod2.bin"):
		print("check_front_bodies: OK (skipped: no map/lod2.bin; tools/map_pack.py fetch)")
		quit(0)
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Hills.new()
	var bounds: Array = data.get("bounds", [-3200.0, -2200.0, 3200.0, 2200.0])
	map._roof_x0 = float(bounds[0])
	map._roof_z0 = float(bounds[1])
	map._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / map.ROOF_CELL)
	map._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / map.ROOF_CELL)
	var marks = Landmarks.new(map, data)
	marks.block_fit = BlockFit.new()
	var mb: Node3D = MapBuilder.new()
	var bytes := FileAccess.get_file_as_bytes("res://map/lod2.bin")
	var count := bytes.decode_u32(0)
	var f := bytes.slice(4).to_float32_array()
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var col := PackedColorArray()
	var uv2 := PackedVector2Array()
	pos.resize(count)
	nrm.resize(count)
	col.resize(count)
	uv2.resize(count)
	for i in count:
		pos[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
		nrm[i] = Vector3(f[count * 3 + i * 3], f[count * 3 + i * 3 + 1], f[count * 3 + i * 3 + 2])
		uv2[i] = Vector2(f[count * 12 + i * 2], f[count * 12 + i * 2 + 1])
	var dropped := PackedByteArray()
	dropped.resize(count / 3)
	var replaced := PackedByteArray()   # 1: the triangle's run is replaced by a model
	replaced.resize(count / 3)
	var runs := 0
	var run_starts := PackedInt32Array()   # every building run of lod2.bin, for the SECTOR check
	var t0 := 0
	while t0 < count:
		# the run as map_builder.gd's monolithic path finds it: one style seed, within 300 m
		var seed := uv2[t0].x
		var first := Vector2(pos[t0].x, pos[t0].z)
		var lo := first
		var hi := first
		var t1 := t0
		while t1 < count and uv2[t1].x == seed and Vector2(pos[t1].x, pos[t1].z).distance_to(first) < 300.0:
			for k in 3:
				lo = lo.min(Vector2(pos[t1 + k].x, pos[t1 + k].z))
				hi = hi.max(Vector2(pos[t1 + k].x, pos[t1 + k].z))
			t1 += 3
		run_starts.append(t0)
		if marks.replaces((lo + hi) * 0.5):
			runs += 1
			pos = mb._replaced_lod2_run(marks, pos, nrm, col, uv2, t0, t1, Rect2(lo, hi - lo), dropped)
			for t in range(t0, t1, 3):
				replaced[t / 3] = 1
		elif marks.skin_at(Rect2(lo, hi - lo)).is_empty():
			pos = mb._shared_lod2_run(marks, pos, nrm, t0, t1, Rect2(lo, hi - lo), dropped)
		t0 = t1
	mb.free()
	_check_blocks(marks)
	# SECTOR (K17-7): the phone's sectors read their buildings from their own `lod2_runs`; a building that
	# no sector lists (a lost wall behind a photo front) is invisible to the whole-file reads below.
	var listed := {}
	var sector_files := 0
	var sdir := DirAccess.open("res://map/sectors")
	if sdir != null:
		for fn in sdir.get_files():
			if not fn.ends_with(".json"):
				continue
			var sd: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/sectors/" + fn))
			if not sd is Dictionary:
				continue
			sector_files += 1
			var pairs: Array = (sd as Dictionary).get("lod2_runs", [])
			for k in range(0, pairs.size() - 1, 2):
				listed[int(pairs[k])] = true
	if sector_files > 0:
		var unlisted := 0
		for st in run_starts:
			if not listed.has(st):
				unlisted += 1
		if unlisted > 0:
			problems.append("SECTOR: %d of %d LoD2 buildings are in no sector's lod2_runs (tools/bake_sectors.py)" % [unlisted, run_starts.size()])
	# BODY
	var all_skins: Array = marks.skins_near(Rect2(-1e6, -1e6, 2e6, 2e6))
	var lost := 0
	var lost_at := {}
	for t in range(0, count, 3):
		if not replaced[t / 3] or not dropped[t / 3] or absf(nrm[t].y) >= 0.3:
			continue
		var mid := MapBuilder._lod2_inside(pos, nrm, t)
		if not Landmarks.skin_in(all_skins, mid).is_empty() and not marks.replaces(mid):
			lost += 1
			lost_at[Vector2i(mid / 10.0) * 10] = true
	if lost > 0:
		problems.append("BODY: %d LoD2 wall triangles of photo-front/skin houses dropped with a replaced run, near %s" % [lost, str(lost_at.keys().slice(0, 6))])
	# FRONT: a kept LoD2 wall behind every photo front over LoD2 (walls indexed on a 4 m grid)
	var grid := {}
	var leaked := 0
	for t in range(0, count, 3):
		if absf(nrm[t].y) >= 0.3:
			continue
		var cell := Vector2i(_mid(pos, t) / 4.0)
		if not _all_grid.has(cell):
			_all_grid[cell] = []
		_all_grid[cell].append(t)
		if dropped[t / 3]:
			continue
		if replaced[t / 3] and marks.replaces(MapBuilder._lod2_inside(pos, nrm, t)):
			leaked += 1
		if not grid.has(cell):
			grid[cell] = []
		grid[cell].append(t)
	if leaked > 0:
		problems.append("MODEL: %d LoD2 wall triangles kept inside a model's zone" % leaked)
	var pf: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/photo_fronts.json"))
	var fronts := 0
	var seen := {}
	for d: Dictionary in pf:
		var key := "pf_" + str(d["id"])
		var site := {}
		for s in marks.sites:
			if s["key"] == key:
				site = s
				break
		if site.is_empty():
			continue   # replaced by a whole-building site
		for fr: Dictionary in d["fronts"]:
			var a := Vector2(fr["a"][0], fr["a"][1])
			var b := Vector2(fr["b"][0], fr["b"][1])
			var mid := (a + b) * 0.5
			var dir := (b - a).normalized()
			if marks.replaces(mid + Vector2(dir.y, -dir.x) * 1.5):
				continue   # a model's walls stand behind it (fronts.gd `_b` is the front's outside)
			var near := _walls_near(grid, pos, mid, BEHIND, false)
			var any := _walls_near(grid, pos, mid, BEHIND, true)
			if not any:
				continue   # no LoD2 here (an OpenStreetMap house is the body)
			fronts += 1
			if str(d["id"]) in PINNED:
				seen[str(d["id"])] = true
			if not near:
				problems.append("FRONT: %s (%s) front %s-%s has no kept LoD2 wall within %.1f m behind it" % [key, d.get("name", ""), a, b, BEHIND])
	for id in PINNED:
		if not seen.has(id):
			problems.append("FRONT: pinned photo front %s was not checked (no LoD2 under it?)" % id)
	print("check_front_bodies: %d replaced LoD2 runs, %d photo fronts over LoD2" % [runs, fronts])
	map.free()   # a Node3D stand-in (fakes.gd BuilderMap), not in the tree
	if problems.is_empty():
		print("check_front_bodies: OK")
		quit(0)
	else:
		for p in problems:
			print("check_front_bodies: " + p)
		quit(1)


## ROOF (F 2026-12-22, Emilii Plater by Wilcza: "the walls come out from behind the roof"): the modelled
## blocks that keep LoD2's roof, fitted by the builder's own block_fit.gd and `_fit_tri`.
func _check_blocks(marks) -> void:
	var fronts = marks._owners[&"_fit_open"]
	var blocks := 0
	var bare: Array[String] = []
	var was := 0
	var out: Array[String] = []
	for s: Dictionary in marks.sites:
		if not s.has("lod2_roof") or not s.has("block"):
			continue
		blocks += 1
		fronts.block_fit = marks.block_fit
		var fit: BlockFit.Block = fronts.fit_block(s)
		if fit == null:
			bare.append("%s at %s" % [s["block"], (s["box"] as Rect2).get_center().round()])
			continue
		var data := FileAccess.get_file_as_bytes("res://data/street_blocks/%s.bin" % s["block"]) \
				.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
		var head := data.decode_u32(0)
		var d: Dictionary = JSON.parse_string(data.slice(4, 4 + head).get_string_from_utf8())
		var g: float = marks._ground_under(s["raw"])
		var at := 4 + head
		var roofs: Array = fit.tris
		var before := 0.0
		var after := 0.0
		var where := Vector2.ZERO
		for pass_no in 2:
			at = 4 + head
			for grp: Dictionary in d["groups"]:
				for i in int(grp["n"]):
					var q: Array[Vector3] = []
					for k in 3:
						var o := at + i * 18 + k * 6
						q.append(Vector3(data.decode_s16(o) * 0.01 + float(d["ox"]), data.decode_s16(o + 2) * 0.01 + g,
								data.decode_s16(o + 4) * 0.01 + float(d["oz"])))
					var c := (q[1] - q[0]).cross(q[2] - q[0])
					if c.length_squared() < 1e-8 or absf(c.normalized().y) >= 0.3:
						continue
					if pass_no == 0:
						fit.note(q)
						continue
					var b := _stands_out(q, roofs)[0] as float
					before = maxf(before, b if b < BlockFit.TOWER else 0.0)
					if fronts._fit_tri(fit, q, c.normalized()):
						var r := _stands_out(q, roofs)
						if r[0] > after and not fit.tower_at(r[1]):
							after = r[0]
							where = r[1]
				at += int(grp["n"]) * (19 if grp["role"] == "glass" else 18)
		if before > OVER_MAX:
			was += 1
		if after > OVER_MAX:
			out.append("%s by %.1f m at %s" % [s["block"], after, where.round()])
	print("check_front_bodies: %d modelled blocks on a measured roof: %d had walls over it, %d have; %d without a roof" % [
			blocks, was, out.size(), bare.size()])
	if not out.is_empty():
		problems.append("ROOF: the walls of %d blocks stand over their roof: %s" % [out.size(), str(out.slice(0, 12))])
	if bare.size() > BARE_MAX:
		problems.append("ROOF: %d blocks keep a LoD2 roof that is not there (at most %d known): %s" % [bare.size(), BARE_MAX, str(bare)])


## How far a wall triangle's highest point stands over every roof corner and roof within ROOF_NEAR of
## it, and where; 0 with no roof that near (told apart from the builder's own rule: no slope, no step).
func _stands_out(q: Array[Vector3], roofs: Array) -> Array:
	var v := q[0]
	for k in 2:
		if q[k + 1].y > v.y:
			v = q[k + 1]
	var p := Vector2(v.x, v.z)
	var top := -INF
	for t: Array in roofs:
		var c := BlockFit.Block._closest(p, t)
		if c.distance_to(p) < ROOF_NEAR:
			top = maxf(top, BlockFit.Block._height(c, t))
	return [v.y - top if top > -INF else 0.0, p]


## The game's real ground (terrain.json) under the fake builder: a block's model stands on it, LoD2 has its own heights.
class Hills extends Fakes.BuilderMap:
	var _h := PackedFloat32Array()
	var _t: Dictionary = {}

	func terrain_height(x: float, z: float) -> float:
		if _t.is_empty():
			_t = JSON.parse_string(FileAccess.get_file_as_string("res://map/terrain.json"))
			_h = PackedFloat32Array(_t["h"])
		var u := clampf((x - float(_t["x0"])) / float(_t["step"]), 0.0, float(_t["nx"]) - 1.001)
		var v := clampf((z - float(_t["z0"])) / float(_t["step"]), 0.0, float(_t["nz"]) - 1.001)
		var i := int(u)
		var j := int(v)
		var n := int(_t["nx"])
		return lerpf(lerpf(_h[j * n + i], _h[j * n + i + 1], u - i), lerpf(_h[(j + 1) * n + i], _h[(j + 1) * n + i + 1], u - i), v - j)


static func _mid(pos: PackedVector3Array, t: int) -> Vector2:
	return Vector2(pos[t].x + pos[t + 1].x + pos[t + 2].x, pos[t].z + pos[t + 1].z + pos[t + 2].z) / 3.0


## Whether a kept LoD2 wall triangle (any LoD2 wall with `all`) has an edge within `reach` of p.
func _walls_near(grid: Dictionary, pos: PackedVector3Array, p: Vector2, reach: float, all: bool) -> bool:
	var g: Dictionary = _all_grid if all else grid
	var c := Vector2i(p / 4.0)
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for t: int in g.get(c + Vector2i(dx, dz), []):
				for k in 3:
					var a := Vector2(pos[t + k].x, pos[t + k].z)
					var b := Vector2(pos[t + (k + 1) % 3].x, pos[t + (k + 1) % 3].z)
					if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < reach:
						return true
	return false
