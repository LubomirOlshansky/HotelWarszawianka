extends SceneTree
## The night clock and the night kit (night build plan, docs/design/night-build-plan.md sections
## 1 and 3 B4). B0: time_of_day.gd `night_share_at` gives each phase's lit shares on a weekday and
## at the weekend, blends between phases instead of jumping, keeps the evening's day after
## midnight; the shader global is declared; and building.gdshader has no window rule left that
## rolls `rank < k * lights_on` without the night clock (stairwells, lobbies and lanterns, on all
## night by the plan's Q2, are listed below). Crown materials use the mapped parts on a flat
## test map, with no sector bake or renderer.
## Prints `check_night_kit: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_night_kit.gd

const UiKit := preload("res://scripts/ui_kit.gd")
const TOD := preload("res://scripts/time_of_day.gd")
const KIT := preload("res://scripts/facade_kit.gd")
const Fakes := preload("res://tools/fakes.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const SHADER := "res://shaders/building.gdshader"
## Window rules that stay on all night by design (plan section 1, Q2): a post-war stairwell.
const ALL_NIGHT := ["0.85 * lights_on"]

var _fails: PackedStringArray = []


func _initialize() -> void:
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
	_check_houses()
	_check_crowns()
	_check_reel_sites()
	_check_tall_fallback()
	if _fails.is_empty():
		print("check_night_kit: OK")
		quit(0)
	else:
		for f in _fails:
			print("  " + f)
		print("check_night_kit: %d failed" % _fails.size())
		quit(1)


## B1 and B2: the pane packer round-trips; each profile's lit share at the Evening, Late and Dead phases
## is in its range; two builds deal the same ranks; every profile a landmark script names exists.
func _check_kit() -> void:
	for cls in 2:
		for r in [0.0, 0.03, 0.5, 0.97, 0.999]:
			for p in [0.0, 0.2, 0.71, 0.99]:
				var m := KIT.pack_pane(cls, r, p)
				var back := KIT.unpack_pane(m)
				if int(back.x) != cls or absf(back.y - r) > 0.5 / KIT.PANE_RANKS + 0.001 or absf(back.z - p) > 1.0 / KIT.PANE_PICKS:
					_fails.append("pack_pane(%d, %.3f, %.2f) comes back as %s" % [cls, r, p, back])
				if int(m) != int(KIT.M_PANE):
					_fails.append("pack_pane(%d, %.3f, %.2f) leaves M_PANE: %f" % [cls, r, p, m])
	var phases := {"evening": TOD.NIGHT_PHASES[1], "late": TOD.NIGHT_PHASES[2], "dead": TOD.NIGHT_PHASES[3]}
	# profile -> {phase: [min, max] lit share over a 40-floor, 40-bay front; -1 = the class's share +- tol}
	var want := {
		"flats_warm": {"tol": 0.06},
		"panel_estate": {"tol": 0.1},
		"office_rows": {"tol": 0.16},
		"hotel_grid": {"tol": 0.05},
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
				var cls := 1 if prof == "office_rows" else 0
				var s: float = share.y if cls == 1 else share.x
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

	func set_color(colour: Color) -> void:
		_colour = colour

	func add_vertex(p: Vector3) -> void:
		super.add_vertex(p)
		colours.append(_colour)


## Inspect emitted wall materials. The swatches identify which faces the builders clad as crowns
## and strips. WTT uses the neutral S_TILE branch and its real glass ring stays windowed.
func _check_crowns() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		_fails.append("missing map/centrum.json for the crown materials")
		return
	var map := Fakes.BuilderMap.new()
	var marks: RefCounted = (load("res://scripts/landmarks.gd") as GDScript).new(map, data)
	var stone := KIT.M_STONE
	var tile := KIT.M_SKIN + float(KIT.S_TILE) / 16.0
	var ribbon := KIT.M_SKIN + float(KIT.S_RIBBON) / 16.0
	var walls := {
		"q22": {Color("#40464b"): stone},
		"rondo1": {Color("#3b4147"): stone},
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
	map.free()


## The reel's light table (facade_kit.gd `reel_sites`): a filmed site builds the same geometry with
## every listed pane dark, each row can be lit from its place and size alone, and a game build lists nothing.
func _check_reel_sites() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		return  # _check_crowns says so
	var map := Fakes.BuilderMap.new()
	var landmarks: GDScript = load("res://scripts/landmarks.gd")
	for key: String in ["smolna_10", "smolna_10a", "szczygla_slab", "foksal_10", "foksal_city", "okolnik_9", "okolnik_9a", "szczygla_8",
			"kopernika_6", "kopernika_8"]:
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


## Limit lightness and saturation of unmapped tall-wall colours to keep the fallback subdued.
func _check_tall_fallback() -> void:
	var builder: GDScript = load("res://scripts/map_builder.gd")
	for i in builder.TALL_WALLS.size():
		var colour: Color = builder._tall_wall_colour("", i)
		if colour.srgb_to_linear().get_luminance() > 0.20 or colour.s > 0.55:
			_fails.append("tall building fallback is too light or saturated: %s" % colour)
