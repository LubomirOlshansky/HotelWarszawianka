extends SceneTree
## The night clock and the night kit (night build plan, docs/design/night-build-plan.md sections
## 1 and 3 B4). B0: time_of_day.gd `night_share_at` gives each phase's lit shares on a weekday and
## at the weekend, blends between phases instead of jumping, keeps the evening's day after
## midnight; the shader global is declared; and building.gdshader has no window rule left that
## rolls `rank < k * lights_on` without the night clock (stairwells, lobbies and lanterns, on all
## night by the plan's Q2, are listed below). Crown materials use the mapped parts on a flat
## test map, with no sector bake or renderer.
## Prints `check_night_kit: OK`, else what failed, and exits 0 / 1.
## `--part=I/N` checks every N-th reel site. Part 1 also runs the non-reel checks.
##   godot --headless --path game --quit-after 60000 --script res://tools/check_night_kit.gd -- --nosave [--part=I/N]

const UiKit := preload("res://scripts/ui_kit.gd")
const TOD := preload("res://scripts/time_of_day.gd")
const KIT := preload("res://scripts/facade_kit.gd")
const Fakes := preload("res://tools/fakes.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const SHADER := "res://shaders/building.gdshader"
## Window rules that stay on all night by design (plan section 1, Q2): a post-war stairwell.
const ALL_NIGHT := ["0.85 * lights_on"]
## Position, normal, colour, UV and material stream at 5c100c1.
const KEEP_MESH := {
	"palace": "c880d6c7fba428641edd690cc3bf81e6e336bf0928373b05038d6af7fb3da500",  # 2026-12-26: the wings, roofs and terraces from the 3D view
	"zlota44": "94817ffd1ed87ae83b2f9da060cc57a2e208c5fc21ad8f958b54b6e05ce96089",  # 2026-12-25: the outline measured from the 3D view
	"warsaw_towers": "dd645540f0c544f1099468685089fd0767c8c5c9aed0e6a7ccdd97597efdb851",
	"asbud": "2851e714757eb9265032e1c6dc6092b3881e4f95e4ead5c4fd45049e7e7c3f83",  # 2026-12-27: the quarter rebuilt whole, asbud.md
}

var _fails: PackedStringArray = []


func _initialize() -> void:
	var part := 1
	var parts := 1
	for a: String in OS.get_cmdline_user_args():
		if not a.begins_with("--part="):
			continue
		var pn := a.trim_prefix("--part=").split("/")
		if pn.size() == 2 and pn[0].is_valid_int() and pn[1].is_valid_int():
			part = int(pn[0])
			parts = int(pn[1])
			if part >= 1 and part <= parts:
				continue
		print("check_night_kit: invalid part %s (expected --part=I/N with 1 <= I <= N)" % a)
		quit(1)
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("check_night_kit: missing map/centrum.json for the crown and reel materials")
		quit(1)
		return
	if part == 1:
		_check_clock_and_kit()
		_check_crowns(data)
	_check_reel_sites(data, part, parts)
	if part == 1:
		_check_tall_fallback()
	if _fails.is_empty():
		print("check_night_kit: OK")
		quit(0)
	else:
		for f in _fails:
			print("  " + f)
		print("check_night_kit: %d failed" % _fails.size())
		quit(1)


func _check_clock_and_kit() -> void:
	var size := Vector2(990, 876)
	if UiKit.rail_rect(size, 3, UiKit.R_TICKET) != Rect2(42, 3, 900, 6) or UiKit.rail_rect(size, 3, UiKit.R_SHEET) != Rect2(48, 3, 894, 6):
		_fails.append("the ticket or sheet rail crosses a curve or the cut")
	if UiKit.NEON_PINK != Color("#ff4fd8") or UiKit.PURPLE != Color("#b45cff") or UiKit.NEON_CYAN != Color("#5fd4ff") or UiKit.RAIL_STOP != 0.55 or UiKit.LINE2 != Color(1, 1, 1, 0.24):
		_fails.append("Night rim or gradient stops changed")
	var sunset := 15.6  # late November in Warsaw
	# (hour, weekday, homes range, work range, shops range); weekday 5 Friday, 6 Saturday, 1 Monday
	var cases := [
		["dusk", 15.7, 5, [0.30, 0.42], [0.45, 0.62], [0.85, 0.92]],
		["evening", 20.0, 5, [0.54, 0.56], [0.29, 0.31], [0.79, 0.81]],
		["late", 23.5, 5, [0.27, 0.29], [0.12, 0.13], [0.49, 0.51]],
		["dead of night, Friday's", 3.0, 6, [0.12, 0.13], [0.06, 0.065], [0.29, 0.31]],
		["dawn", 5.5, 6, [0.19, 0.21], [0.085, 0.095], [0.34, 0.36]],
		["Saturday evening", 20.0, 6, [0.54, 0.56], [0.07, 0.09], [0.79, 0.81]],
		["Sunday night, small hours of Monday", 23.5, 7, [0.27, 0.29], [0.06, 0.065], [0.49, 0.51]],
		["Monday 00:30 is still Sunday's", 0.5, 1, [0.27, 0.29], [0.06, 0.065], [0.49, 0.51]],
		["Friday 00:30 is Thursday's", 0.5, 5, [0.27, 0.29], [0.12, 0.13], [0.49, 0.51]],
	]
	for c in cases:
		var v: Vector4 = TOD.night_share_at(c[1], c[2], sunset)
		for i in 3:
			var r: Array = c[3 + i]
			if v[i] < r[0] or v[i] > r[1]:
				_fails.append("%s (%.2f, day %d): %s %.3f outside %s" % [c[0], c[1], c[2], ["homes", "work", "shops"][i], v[i], r])
	# Summer: a sunset at 21:00 still reaches the Evening before the Late blend.
	var summer: Vector4 = TOD.night_share_at(21.8, 3, 21.0)
	if absf(summer.x - 0.55) > 0.02:
		_fails.append("a summer evening at 21:48 has homes %.3f, not the Evening's 0.55" % summer.x)
	# No jumps: over a whole night, one game minute never moves a share by more than 0.03.
	var prev: Vector4 = TOD.night_share_at(12.0, 5, sunset)
	for m in range(1, 24 * 60):
		var h := fposmod(12.0 + m / 60.0, 24.0)
		var v: Vector4 = TOD.night_share_at(h, 5 if h >= 12.0 else 6, sunset)
		var d := (v - prev).abs()
		if maxf(maxf(d.x, d.y), d.z) > 0.03 and m != 24 * 60 - 1:
			_fails.append("the share jumps at %02d:%02d: %s to %s" % [int(h), int(fmod(h, 1.0) * 60.0), prev, v])
			break
		prev = v
	# The fixed looks pin Evening (shots, closeups), the global is declared.
	if not is_equal_approx((TOD.NIGHT_PHASES[1] as Vector4).x, 0.55):
		_fails.append("NIGHT_PHASES[1] is not the Evening (homes 0.55)")
	if not ProjectSettings.has_setting("shader_globals/night_share"):
		_fails.append("project.godot [shader_globals] has no night_share")
	# The shader: every lit-window roll reads the night clock.
	var code := FileAccess.get_file_as_string(SHADER)
	var rule := RegEx.create_from_string("[0-9.]+ \\* lights_on")
	for m in rule.search_all(code):
		var line_start := code.rfind("\n", m.get_start()) + 1
		var line := code.substr(line_start, code.find("\n", m.get_start()) - line_start)
		if line.strip_edges().begins_with("//") or line.contains("HOUR_SHARE") or m.get_string() in ALL_NIGHT:
			continue
		if line.contains("hash12") or line.contains("< "):
			_fails.append("building.gdshader rolls a window without the night clock: %s" % line.strip_edges())
	if not code.contains("#define HOUR_SHARE"):
		_fails.append("building.gdshader has no HOUR_SHARE")
	_check_kit()
	_check_occupancy(code, sunset)
	_check_houses()


## B1 and B2: the pane packer round-trips; each profile's lit share at the Evening, Late and Dead phases
## is in its range; two builds deal the same ranks; every profile a landmark script names exists.
func _check_kit() -> void:
	for cls in range(KIT.PANE_HOME, KIT.PANE_OFFICE_ROOM + 1):
		var rank_step := 1.0 / (2 * KIT.PANE_RANKS if cls == KIT.PANE_OFFICE_ROOM else KIT.PANE_RANKS)
		var pick_step := 1.0 / (KIT.PANE_PICKS / 2 if cls == KIT.PANE_OFFICE_ROOM else KIT.PANE_PICKS)
		for r in [0.0, 0.03, 0.5, 0.97, 0.999]:
			for p in [0.0, 0.2, 0.71, 0.99]:
				var m := KIT.pack_pane(cls, r, p)
				var back := KIT.unpack_pane(m)
				if int(back.x) != cls or absf(back.y - r) > 0.5 * rank_step + 0.001 or absf(back.z - p) > pick_step:
					_fails.append("pack_pane(%d, %.3f, %.2f) comes back as %s" % [cls, r, p, back])
				if int(m) != int(KIT.M_PANE):
					_fails.append("pack_pane(%d, %.3f, %.2f) leaves M_PANE: %f" % [cls, r, p, m])
	var phases := {"evening": TOD.NIGHT_PHASES[1], "late": TOD.NIGHT_PHASES[2], "dead": TOD.NIGHT_PHASES[3]}
	# profile -> {phase: [min, max] lit share over a 40-floor, 40-bay front; -1 = the class's share +- tol}
	var want := {
		"flats_warm": {"tol": 0.06},
		"panel_estate": {"tol": 0.1},
		"public_dark": {"evening": [0.0, 0.08], "dead": [0.0, 0.03]},
		"retail_podium": {"evening": [0.04, 0.07], "dead": [0.04, 0.07]},
		"glass_lantern": {"evening": [0.99, 1.0], "dead": [0.99, 1.0]},
		"industrial": {"evening": [0.005, 0.03], "dead": [0.0, 0.01]},
	}
	for prof in want:
		var a := _deal(prof)
		if a != _deal(prof):
			_fails.append("%s: two builds deal different ranks" % prof)
		for ph in phases:
			var share: Vector4 = phases[ph]
			var lit := 0
			for m in a:
				var u := KIT.unpack_pane(m)
				if u.y < (share.y if u.x > 0.5 else share.x):
					lit += 1
			var got := float(lit) / a.size()
			var rule: Dictionary = want[prof]
			var lo := 0.0
			var hi := 1.0
			if rule.has("tol"):
				var s: float = share.x
				lo = s - rule["tol"]
				hi = s + rule["tol"]
			elif rule.has(ph):
				lo = rule[ph][0]
				hi = rule[ph][1]
			if got < lo or got > hi:
				_fails.append("%s at %s lights %.3f, wanted %.2f..%.2f" % [prof, ph, got, lo, hi])
	# B2: kit_flood's presets land in the shader's three bands of the M_STONE fraction (> 0.6, then
	# 0.8 and 0.9) and only stone and monument walls take them
	var bands := {KIT.FLOOD_CREAM: 0, KIT.FLOOD_WARM: 1, KIT.FLOOD_COOL: 2}
	for preset: float in bands:
		var k = KIT.new()
		k.kit_flood(preset)
		var stone: float = k._flooded(KIT.M_STONE) - KIT.M_STONE
		var band := (1 if stone >= 0.8 else 0) + (1 if stone >= 0.9 else 0)
		if stone <= 0.6 or band != bands[preset]:
			_fails.append("kit_flood(%.2f) gives stone %.2f, not its band %d" % [preset, stone, bands[preset]])
		if k._flooded(KIT.M_PANE + 0.3) != KIT.M_PANE + 0.3 or k._flooded(KIT.M_SKIN) != KIT.M_SKIN:
			_fails.append("kit_flood(%.2f) floods panes or skins" % preset)
	if not is_equal_approx(KIT.FLOOD_CREAM, KIT.M_STONE_FLOOD - KIT.M_STONE):
		_fails.append("FLOOD_CREAM is not Krakowskie's M_STONE_FLOOD")
	# every kit_night("...") in the landmark scripts names a profile
	var call := RegEx.create_from_string("kit_night\\(\"([a-z_]+)\"")
	for dir in ["res://scripts/", "res://scripts/landmarks/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd"):
				for m in call.search_all(FileAccess.get_file_as_string(dir + f)):
					if not m.get_string(1) in KIT.NIGHT_PROFILES:
						_fails.append("%s calls kit_night(\"%s\"), not a profile" % [f, m.get_string(1)])


## The panes of one 40-floor front of 40 bays (1.6 m) under `prof`, as M_PANE materials.
func _deal(prof: String) -> Array:
	var kit = KIT.new()
	kit.kit_front(Vector2(10.0, 20.0), Vector2(74.0, 20.0))
	kit.kit_night(prof, 40.0 * KIT.NIGHT_STOREY)
	var out := []
	for f in 40:
		for b in 40:
			out.append(kit._lit(b * 1.6 + 0.8, f * KIT.NIGHT_STOREY + 1.0))
	return out


## A3: sample both procedural rooms and actual facade-kit pane ranks before geometry masking.
func _check_occupancy(shader: String, sunset: float) -> void:
	var weights := RegEx.create_from_string("OFFICE_FLOOR_RUN = vec2\\(([0-9.]+), ([0-9.]+)\\)").search(shader)
	if weights == null or not shader.contains("min(hash12(floor_key + 9.1) / OFFICE_FLOOR_RUN.x,") \
			or not shader.contains("hash12(run_key + 11.7) / OFFICE_FLOOR_RUN.y)") \
			or not shader.contains("float(rank < p)"):
		_fails.append("building shader must union independent floor and run ranks")
		return
	var whole := float(weights.get_string(1))
	var run := float(weights.get_string(2))
	if not is_equal_approx(whole, 0.4) or not is_equal_approx(run, 0.6):
		_fails.append("office floor and run weights must be 0.4 and 0.6")
		return
	var office := PackedFloat64Array()
	var kit_office := PackedFloat64Array()
	var hotels := PackedFloat64Array()
	var flats := PackedFloat64Array()
	var shops := PackedFloat64Array()
	var kit := KIT.new()
	for site in 48:
		var seed := fposmod((1000 + site) * 0.618034, 1.0)
		var origin := Vector2(site * 13.4, site * 19.1)
		kit.kit_front(origin, origin + Vector2(64.0, 0.0))
		for level in 40:
			var floor_key := Vector2(level, seed * 71.0)
			var span := 3.0 + floorf(5.0 * _shader_hash(floor_key + Vector2.ONE * 2.0))
			var shift := floorf(span * _shader_hash(floor_key + Vector2.ONE * 5.1))
			var floor_rank := _shader_hash(floor_key + Vector2.ONE * 9.1) / whole
			for bay in 40:
				var run_key := Vector2(floorf((bay + shift) / span), level) + Vector2.ONE * seed * 53.0
				office.append(minf(floor_rank, _shader_hash(run_key + Vector2.ONE * 11.7) / run))
				var u := bay * 1.6 + 0.8
				var y := level * KIT.NIGHT_STOREY + 1.0
				kit.kit_night("office_rows")
				kit_office.append(KIT.unpack_pane(kit._lit(u, y)).y)
				kit.kit_night("hotel_grid")
				hotels.append(KIT.unpack_pane(kit._lit(u, y)).y)
				kit.kit_night("flats_warm")
				flats.append(KIT.unpack_pane(kit._lit(u, y)).y)
				kit.kit_use(KIT.Use.RETAIL)
				shops.append(KIT.unpack_pane(kit._lit(u, y)).y)
	var cases := [
		["Dusk blend", 15.8, 5, 0.55, -1.0],
		["Weekday Evening", 20.0, 5, 1.0, 0.278],
		["Saturday Evening", 20.0, 6, 1.0, 0.078],
		["Weekday Late blend", 22.15, 5, 1.0, -1.0],
		["Weekday Late after midnight", 0.5, 6, 1.0, -1.0],
		["Saturday Late after midnight", 0.5, 7, 1.0, -1.0],
		["Weekday Dead", 3.0, 6, 1.0, 0.062],
		["Saturday Dead", 3.0, 7, 1.0, 0.062],
		["Dawn blend", 5.15, 6, 1.0, -1.0],
		["Weekday Dawn", 5.5, 6, 1.0, -1.0],
		["Saturday Dawn", 5.5, 7, 1.0, -1.0],
	]
	for row in cases:
		var share := TOD.night_share_at(row[1], row[2], sunset) * float(row[3])
		var expected: float = row[4] if row[4] >= 0.0 else 1.0 - (1.0 - whole * share.y) * (1.0 - run * share.y)
		var measured := _share_below(office, share.y)
		var packed := _share_below(kit_office, share.y)
		print("office %s: %.1f%% procedural, %.1f%% modelled" % [row[0], measured * 100.0, packed * 100.0])
		for check in [[measured, expected, "procedural offices"], [packed, expected, "modelled offices"],
				[_share_below(hotels, share.x), share.x, "hotels"], [_share_below(flats, share.x), share.x, "flats"],
				[_share_below(shops, share.z), share.z, "retail"]]:
			if absf(check[0] - check[1]) > 0.02:
				_fails.append("%s %s: %.3f outside %.3f ± .02" % [row[0], check[2], check[0], check[1]])


func _shader_hash(p: Vector2) -> float:
	var f := Vector3(fposmod(p.x * 0.1031, 1.0), fposmod(p.y * 0.1031, 1.0), fposmod(p.x * 0.1031, 1.0))
	var d := f.dot(Vector3(f.y, f.z, f.x) + Vector3.ONE * 33.33)
	return fposmod((f.x + f.y + 2.0 * d) * (f.z + d), 1.0)


func _share_below(ranks: PackedFloat64Array, threshold: float) -> float:
	var occupied := 0
	for rank in ranks:
		occupied += int(rank < threshold)
	return float(occupied) / ranks.size()


## B3: every house type carries a night row (HOUSE_N): class 0 or 1, a share in (0, 1.2]; the office
## family's types follow the office hours, every other type the flats'.
func _check_houses() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/house_types.json"))
	for key: String in d["types"]:
		var t: Dictionary = d["types"][key]
		var f: Array = t.get("facade", [])
		if f.size() != 20:
			_fails.append("house type %s has no night row" % key)
			continue
		var cls := float(f[16])
		var share := float(f[17])
		var office: bool = t.get("family", "") == "office" or t.get("name", "") == "factory"
		if not (cls in [0.0, 1.0]) or share <= 0.0 or share > 1.2:
			_fails.append("house type %s night row %s, %s" % [key, cls, share])
		if (cls == 1.0) != office:
			_fails.append("house type %s (%s) follows the %s hours" % [key, t.get("name"), "office" if cls == 1.0 else "homes'"])


class CrownRecorder extends MeshProbe.Recorder:
	var colours := PackedColorArray()
	var _colour := Color.WHITE

	var uvs := PackedVector2Array()
	var _uv := Vector2.ZERO

	func set_uv(uv: Vector2) -> void:
		_uv = uv

	func set_color(colour: Color) -> void:
		_colour = colour

	func add_vertex(p: Vector3) -> void:
		super.add_vertex(p)
		colours.append(_colour)
		uvs.append(_uv)


## Inspect emitted wall materials. The swatches identify which faces the builders clad as crowns
## and strips. WTT uses the neutral S_TILE branch and its real glass ring stays windowed.
func _check_crowns(data: Dictionary) -> void:
	var map := Fakes.BuilderMap.new()
	var marks_script: GDScript = load("res://scripts/landmarks.gd")
	var marks: RefCounted = marks_script.new(map, data)
	var stone := KIT.M_STONE
	var tile := KIT.M_SKIN + float(KIT.S_TILE) / 16.0
	var ribbon := KIT.skin_use(KIT.S_RIBBON, KIT.Use.OFFICE)
	var walls := {
		"q22": {Color("#40464b"): stone},
		"rondo1": {Color("#6c6561"): stone},
		"skyliner": {Color("#1e2226"): stone},
		"unit": {Color("#1b1e22"): stone, Color("#20252c"): stone},
		"wtt": {Color("#c5c6c5"): tile},
	}
	for key: String in walls:
		var rec := CrownRecorder.new()
		marks.build(rec, Rect2(), key)
		var expected: Dictionary = walls[key]
		var missing := expected.duplicate()
		var glazing := false
		for i in range(0, rec.pos.size(), 3):
			if absf(rec.norms[i].y) > 0.5:
				continue
			var colour := rec.colours[i]
			if expected.has(colour):
				missing.erase(colour)
				if not is_equal_approx(rec.codes[i], expected[colour]):
					_fails.append("%s emits a crown or strip wall with material %s" % [key, rec.codes[i]])
					break
			if key == "wtt" and colour == Color("#36434e") and is_equal_approx(rec.codes[i], ribbon):
				glazing = glazing or maxf(rec.pos[i].y, maxf(rec.pos[i + 1].y, rec.pos[i + 2].y)) > 162.0
		if not missing.is_empty():
			_fails.append("%s is missing crown or strip walls in %s" % [key, missing.keys()])
		if key == "wtt" and not glazing:
			_fails.append("wtt has no ribbon glazing above 162 m")
	_check_tower_uses(marks, marks_script.get_script_constant_map()["TOWERS"])
	_check_b1a_uses(marks)
	_check_b1b_uses(marks)
	_check_keep(marks)
	map.free()


## The reel's light table (facade_kit.gd `reel_sites`): a filmed site builds the same geometry with
## every listed pane dark, each row can be lit from its place and size alone, and a game build lists nothing.
func _check_reel_sites(data: Dictionary, part: int, parts: int) -> void:
	var map := Fakes.BuilderMap.new()
	var landmarks: GDScript = load("res://scripts/landmarks.gd")
	var sites: Array[String] = ["smolna_10", "smolna_10a", "szczygla_slab", "foksal_10", "foksal_city",
			"okolnik_9", "okolnik_9a", "szczygla_8", "kopernika_6", "kopernika_8"]
	for site_index in range(part - 1, sites.size(), parts):
		var key := sites[site_index]
		var plain := CrownRecorder.new()
		landmarks.new(map, data).build(plain, Rect2(), key)
		KIT.reel_sites = {key: []}
		var filmed := CrownRecorder.new()
		landmarks.new(map, data).build(filmed, Rect2(), key)
		var rows: Array = KIT.reel_sites[key]
		KIT.reel_sites = {}
		if plain.pos != filmed.pos:
			_fails.append("%s: the reel's switch changes its shape" % key)
			continue
		var changed := 0
		for i in range(0, plain.pos.size(), 3):
			if not is_equal_approx(plain.codes[i], filmed.codes[i]):
				changed += 1
			if filmed.codes[i] >= KIT.M_LAMP and filmed.codes[i] < KIT.M_LAMP + 1.0:
				_fails.append("%s: a lamp at %s still glows for the reel" % [key, filmed.pos[i]])
				break
		if rows.is_empty() or changed == 0:
			_fails.append("%s: the reel's switch lists %d panes and darkens %d triangles" % [key, rows.size(), changed])
		for row: Dictionary in rows:
			var facing: Vector3 = (row["right"] as Vector3).cross(row["up"])
			if row["face"] == "" or row["w"] <= 0.0 or row["h"] <= 0.0 or facing.dot(row["out"]) < 0.99:
				_fails.append("%s: a reel pane without a face, a size or a front: %s" % [key, row])
				break
		print("check_night_kit reel: %s lists %d panes" % [key, rows.size()])
	map.free()


## KEEP fingerprints the emitted geometry, colour and facade codes on the flat test map.
func _check_keep(marks: RefCounted) -> void:
	for key: String in KEEP_MESH:
		var rec := CrownRecorder.new()
		marks.build(rec, Rect2(), key)
		var digest := HashingContext.new()
		digest.start(HashingContext.HASH_SHA256)
		digest.update(rec.pos.to_byte_array())
		digest.update(rec.norms.to_byte_array())
		digest.update(rec.colours.to_byte_array())
		digest.update(rec.uvs.to_byte_array())
		digest.update(rec.codes.to_byte_array())
		if digest.finish().hex_encode() != KEEP_MESH[key]:
			_fails.append("%s KEEP geometry, colour, UV or materials changed" % key)


## Inspect actual emitted UV2 codes on the sites with procedural and physical window streams.
## Loads landmarks.gd at run time (a const preload here kept script cycles alive and leaked at exit).
func _check_tower_uses(marks: RefCounted, towers: Array) -> void:
	for tower: Dictionary in towers:
		if KIT.USES.find(tower.get("use", "")) <= KIT.Use.LEGACY:
			_fails.append("%s has no valid use" % tower["key"])
	var kit := KIT.new()
	kit.kit_front(Vector2.ZERO, Vector2.RIGHT)
	kit.kit_night("office_rows")
	kit.kit_front(Vector2.RIGHT, Vector2.ONE)
	if KIT.unpack_pane(kit._lit(0.5, 6.0)).x != KIT.PANE_OFFICE_ROOM:
		_fails.append("kit_front lost the office profile on the return")

	var offices := ["gpxz", "v_tower", "prosta_office", "gbc", "intraco", "intraco_prime", "metropolitan",
			"central_point", "pepeo_tower", "blk_238772839", "blk_105154470",
			"blk_947207791", "blk_947207792"]
	var seeded := ["blk_31002630", "blk_305521858"]
	var service := {
		"skyliner": [Color("#c9a24a")],
		"bridge": [Color("#24282c")],
		"central_point": [Color("#536f83").darkened(0.27)],
		"cosmopolitan": [Color("#1d2630"), Color("#8d7a58"), Color("#58564f"), Color("#a9c4c4").lightened(0.15)],
		"spektrum": [Color("#9cc6c2"), Color("#a8cbcb")],
		"v_tower": [Color("#253b58").darkened(0.16)],
		"lim": [Color("#1b1d20")],
		"forest": [Color("#2b2d2f")],
		"metropolitan": [Color("#56747f"), Color("#dfe3e6"), Color("#d9dde2")],
	}
	var sites := {}
	for key: String in offices + seeded + service.keys():
		sites[key] = true
	sites["unique"] = true
	for key: String in sites:
		var rec := CrownRecorder.new()
		marks.build(rec, Rect2(), key)
		if rec.pos.is_empty():
			_fails.append("%s emitted no faces for the use check" % key)
			continue
		var found_office := false
		var found_service := false
		var found_hotel := false
		var found_flat := false
		var seen := {}
		for i in range(0, rec.pos.size(), 3):
			if absf(rec.norms[i].y) > 0.5:
				continue
			var mode := rec.codes[i]
			if key in offices and int(mode) == int(KIT.M_PANE):
				var cls := int(KIT.unpack_pane(mode).x)
				if key == "pepeo_tower" and cls != KIT.PANE_OFFICE_ROOM:
					seen["panes outside the office-room class"] = true
				if cls == KIT.PANE_HOME:
					seen["home-class panes on office faces"] = true
				found_office = found_office or cls in [KIT.PANE_OFFICE, KIT.PANE_OFFICE_ROOM]
			elif key in seeded and mode < 0.0:
				found_office = true
			elif key == "unique" and int(mode) == int(KIT.M_PANE):
				var cls := int(KIT.unpack_pane(mode).x)
				found_hotel = found_hotel or cls == KIT.PANE_HOTEL
				found_flat = found_flat or cls == KIT.PANE_HOME
			var swatches: Array = service.get(key, [])
			var deck := key == "v_tower" and rec.colours[i] == Color("#253b58") \
					and minf(rec.pos[i].y, minf(rec.pos[i + 1].y, rec.pos[i + 2].y)) >= 74.39
			if rec.colours[i] in swatches or deck:
				found_service = true
				if not _service_material(mode):
					seen["occupied service faces"] = true
		if (key in offices or key in seeded) and not found_office:
			seen["no office glazing detected"] = true
		if service.has(key) and not found_service:
			seen["no service faces detected"] = true
		if key == "unique" and not (found_hotel and found_flat):
			seen["missing hotel or residential glazing"] = true
		for problem: String in seen:
			_fails.append("%s has %s" % [key, problem])


## The hotel and twins deliberately mix profiled glass and physical base panes.
func _check_b1a_uses(marks: RefCounted) -> void:
	var parts := {
		"grzybowska63": [KIT.GlassProfiles.HILTON, 10.0, [KIT.PANE_RETAIL, KIT.PANE_LOBBY]],
		"platinum_a": [KIT.GlassProfiles.PLATINUM_A_RECESS, 5.0, [KIT.PANE_LOBBY]],
		"platinum_b": [KIT.GlassProfiles.PLATINUM_B_RECESS, 5.0, [KIT.PANE_LOBBY]],
	}
	var flats := KIT.skin_use(KIT.S_PUNCHED, KIT.Use.FLAT)
	for key: String in parts:
		var rec := CrownRecorder.new()
		var first_sign: int = marks.signs.size()
		marks.build(rec, Rect2(), key)
		if key == "grzybowska63":
			var crown_signs: Array = marks.signs.slice(first_sign)
			if crown_signs.size() != 2 or crown_signs.any(func(sign: Array) -> bool:
					return sign[0] != "CHILTON" or (sign[1] as Vector3).y < 86.0):
				_fails.append("grzybowska63 needs both CHILTON crown signs")
		var expected: Array = parts[key]
		var curtain := KIT.kit_glass_mode(expected[0])
		var bottom := INF
		var pane_classes := {}
		var skin_top := 0.0
		var invalid := {}
		for i in range(0, rec.codes.size(), 3):
			var code := rec.codes[i]
			match int(code):
				int(KIT.M_GLASS):
					if code != curtain:
						invalid[code] = true
					else:
						bottom = minf(bottom, minf(rec.uvs[i].y, minf(rec.uvs[i + 1].y, rec.uvs[i + 2].y)))
				int(KIT.M_PANE):
					pane_classes[int(KIT.unpack_pane(code).x)] = true
				int(KIT.M_SKIN):
					if key == "grzybowska63" or code != flats:
						invalid[code] = true
					else:
						skin_top = maxf(skin_top, maxf(rec.uvs[i].y, maxf(rec.uvs[i + 1].y, rec.uvs[i + 2].y)))
		if not is_equal_approx(bottom, float(expected[1])):
			_fails.append("%s has a missing curtain or a shifted first floor: %s" % [key, bottom])
		if key != "grzybowska63" and not is_equal_approx(skin_top, 21.0 * 2.95):
			_fails.append("%s needs 21 flat-class punched rows aligned to the balcony floors" % key)
		var seen := pane_classes.keys()
		seen.sort()
		if seen != expected[2] or not invalid.is_empty():
			_fails.append("%s has pane classes %s and unexpected materials %s" % [key, seen, invalid.keys()])


func _check_b1b_uses(marks: RefCounted) -> void:
	var jm := CrownRecorder.new()
	marks.build(jm, Rect2(), "jm")
	var office := KIT.kit_glass_mode(KIT.GlassProfiles.JM_OFFICES)
	var hotel := KIT.kit_glass_mode(KIT.GlassProfiles.JM_HOTEL)
	# Levels 2–17 are offices, 18–27 hotel rooms. Both start counting at grade + 7.
	var rows := PackedInt32Array()
	rows.resize(26)
	var lobby := false
	for i in range(0, jm.pos.size(), 3):
		var code := jm.codes[i]
		var low := minf(jm.pos[i].y, minf(jm.pos[i + 1].y, jm.pos[i + 2].y))
		var high := maxf(jm.pos[i].y, maxf(jm.pos[i + 1].y, jm.pos[i + 2].y))
		match int(code):
			int(KIT.M_GLASS):
				var row := roundi((low - 7.55) / 3.3)
				if row < 0 or row >= rows.size() or code != (office if row < 16 else hotel) \
						or absf(low - (7.55 + row * 3.3)) > 0.001 or absf(high - (10.3 + row * 3.3)) > 0.001:
					_fails.append("jm has wrong glazing at %.2f–%.2f m (code %s)" % [low, high, code])
					break
				for v in range(i, i + 3):
					if not is_equal_approx(jm.uvs[v].y, jm.pos[v].y):
						_fails.append("jm curtain UV resets above the grade datum")
						break
				rows[row] += 1
			int(KIT.M_PANE):
				if high > 7.0 or int(KIT.unpack_pane(code).x) != KIT.PANE_LOBBY:
					_fails.append("jm has an occupied pane outside the lobby")
					break
				lobby = true
			int(KIT.M_SKIN):
				_fails.append("jm emitted a legacy skin over the mapped ribs or crown")
				break
	if not lobby or rows.count(8) != rows.size():
		_fails.append("jm needs a lobby and four profiled faces on each occupied floor")

	var m32 := CrownRecorder.new()
	marks.build(m32, Rect2(), "m32")
	var office_panes := 0
	for code in m32.codes:
		if int(code) != int(KIT.M_PANE):
			continue
		if int(KIT.unpack_pane(code).x) != KIT.PANE_OFFICE_ROOM:
			_fails.append("m32 emitted a pane outside its office profile")
			break
		office_panes += 1
	if office_panes == 0 or not m32.codes.has(KIT.M_PAVILION):
		_fails.append("m32 needs office panes and its warm lobby")

	# PEPEO ŻUBR's name is part of its crown: a sign record would hang on the wide base's outline,
	# in the air beside the shaft (F, 2026-12-22).
	var bank := CrownRecorder.new()
	var first_sign: int = marks.signs.size()
	marks.build(bank, Rect2(), "pepeo_tower")
	if bank.pos.is_empty() or marks.signs.size() != first_sign:
		_fails.append("pepeo_tower must build its whole body, with its name on the crown and no sign record")


func _service_material(mode: float) -> bool:
	if int(mode) == int(KIT.M_SKIN):
		return roundi((mode - KIT.M_SKIN) * 128.0) % 8 == KIT.Use.SERVICE
	if int(mode) == int(KIT.M_GLASS):
		return mode == KIT.kit_glass_mode(KIT.GlassProfiles.SPEKTRUM_FIN)
	return int(mode) == int(KIT.M_STONE) or mode == KIT.M_PAVILION + 0.96875


## Limit lightness and saturation of unmapped tall-wall colours to keep the fallback subdued.
func _check_tall_fallback() -> void:
	var builder: GDScript = load("res://scripts/map_builder.gd")
	for i in builder.TALL_WALLS.size():
		var colour: Color = builder._tall_wall_colour("", i)
		if colour.srgb_to_linear().get_luminance() > 0.20 or colour.s > 0.55:
			_fails.append("tall building fallback is too light or saturated: %s" % colour)
