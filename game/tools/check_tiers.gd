extends SceneTree
## Loop G1: the device tiers and the pixel image's size (scripts/tiers.gd, what the game uses).
##   - every model id in MODELS gets its tier (docs/design/graphics.md 4.1; unknown → High);
##   - the image at the three phone sizes the loop was measured on (the iPhone 11's 1792x828, the
##     6.1" 2532x1170, the Pro Max's 2868x1320) and the SE's 1334x750, at each level and style:
##     whole-pixel scaling, inside the level's budget, the sizes in IMAGES;
##   - nothing else moved: every size, style and level gives loop 2b's scale (the style's lines,
##     Low and Medium one step coarser) except High at a scale of 1 over High's budget;
##   - Auto on the two phones: the iPhone 11 High at 896x414, the Pro Max Ultra at 1434x660 (the
##     levels' own images: what the manual levels and Auto's fallback draw).
## Auto's image on every phone (iPhone 11 slowdown, 2026-12-06; SCREENS: every iPhone id with its
## screen): at the level Auto picks, at every style, the image is the level's own (the same as the
## level picked by hand) and fits the level's budget. Loop G1b's sharp start drew the iPhone 11 at
## ×1 (1.48 MP against High's 0.96) and the bench fell from 60 to 35 fps as the city grew; this
## fails if Auto ever draws a phone over its budget again;
##   - the bench card's and log's quality text (describe);
## Mac step 1 (mac_mode.gd): the iPhone app on a Mac is told from a phone, an iPad and native
## macOS; there Auto is Ultra (High on a base M1 / M2), every level below Experimental draws x2
## (Low / Medium x3) inside 2 MP, High and up with MSAA 4x; an override still wins; the keys
## that hide the touch pads and the presses that bring them back.
## Launch time PR 1 (2026-12-20): the extras' owner (tiers.gd apply_render_extras) makes no
## pipeline-clearing call when a level is applied again or its filter is the engine's, and one on a
## real change; it is the only caller of those engine setters, and main.gd applies it before the
## build's warm-up draws.
## Launch time (2026-12-21): the warm-up starts in the launch's own light, and the loading bar's
## frames leave the build most of the time (load_yield.gd gap_after).
## Launch time (2026-12-22): the built pipelines are saved in small steps, not at a clean exit only.
## Prints `check_tiers: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_tiers.gd

const Tiers := preload("res://scripts/tiers.gd")
const MacMode := preload("res://scripts/mac_mode.gd")
const Main := preload("res://scripts/main.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const SettingsPanel := preload("res://scripts/settings_panel.gd")

## Model id -> the level Auto picks.
const MODELS := {
	"iPhone10,1": Tiers.LOW, "iPhone10,3": Tiers.LOW, "iPhone10,6": Tiers.LOW,
	"iPhone11,2": Tiers.MEDIUM, "iPhone11,6": Tiers.MEDIUM, "iPhone11,8": Tiers.MEDIUM,
	"iPhone12,1": Tiers.HIGH, "iPhone12,3": Tiers.HIGH, "iPhone12,5": Tiers.HIGH, "iPhone12,8": Tiers.HIGH,
	"iPhone13,2": Tiers.HIGH, "iPhone14,5": Tiers.HIGH, "iPhone14,6": Tiers.HIGH, "iPhone14,7": Tiers.HIGH,
	"iPhone15,2": Tiers.HIGH, "iPhone15,4": Tiers.HIGH, "iPhone15,5": Tiers.HIGH,
	"iPhone16,1": Tiers.ULTRA, "iPhone16,2": Tiers.ULTRA,
	"iPhone17,1": Tiers.ULTRA, "iPhone17,2": Tiers.ULTRA, "iPhone17,3": Tiers.ULTRA, "iPhone17,4": Tiers.ULTRA,
	"iPhone17,5": Tiers.HIGH,
	"iPhone18,1": Tiers.ULTRA, "iPhone18,3": Tiers.ULTRA, "iPhone19,4": Tiers.ULTRA,
	"iPad13,1": Tiers.HIGH, "iPad16,3": Tiers.HIGH, "Mac16,7": Tiers.HIGH, "MacBookPro18,3": Tiers.HIGH,
	"arm64": Tiers.HIGH, "x86_64": Tiers.HIGH, "GenericDevice": Tiers.HIGH, "": Tiers.HIGH,
	"iPhone": Tiers.HIGH, "iPhone12": Tiers.HIGH, "iPhoneX,1": Tiers.HIGH,
}
## Screen -> the Sharp image at Low, Medium, High, Ultra, Max (perf thread, F 2026-11-20: Ultra and Max
## keep High's budget, x2 on every phone; the Image switch's Full is the screen's own pixels).
const IMAGES := {
	Vector2i(1792, 828): [Vector2i(896, 414), Vector2i(896, 414), Vector2i(896, 414), Vector2i(896, 414), Vector2i(896, 414)],
	Vector2i(2532, 1170): [Vector2i(844, 390), Vector2i(844, 390), Vector2i(1266, 585), Vector2i(1266, 585), Vector2i(1266, 585)],
	Vector2i(2868, 1320): [Vector2i(956, 440), Vector2i(956, 440), Vector2i(1434, 660), Vector2i(1434, 660), Vector2i(1434, 660)],
	Vector2i(1334, 750): [Vector2i(667, 375), Vector2i(667, 375), Vector2i(667, 375), Vector2i(667, 375), Vector2i(667, 375)],
}
## main.gd STYLES' lines: Sharp, Fine, Clean, Chunky.
const LINES := [480.0, 360.0, 240.0, 170.0]
const ViewGraphics := preload("res://scripts/view_graphics.gd")
## Every iPhone id the game can meet and its screen (landscape pixels).
const SCREENS := {
	"iPhone10,1": Vector2i(1334, 750), "iPhone10,2": Vector2i(1920, 1080), "iPhone10,3": Vector2i(2436, 1125),
	"iPhone10,4": Vector2i(1334, 750), "iPhone10,5": Vector2i(1920, 1080), "iPhone10,6": Vector2i(2436, 1125),
	"iPhone11,2": Vector2i(2436, 1125), "iPhone11,4": Vector2i(2688, 1242), "iPhone11,6": Vector2i(2688, 1242),
	"iPhone11,8": Vector2i(1792, 828),
	"iPhone12,1": Vector2i(1792, 828), "iPhone12,3": Vector2i(2436, 1125), "iPhone12,5": Vector2i(2688, 1242),
	"iPhone12,8": Vector2i(1334, 750),
	"iPhone13,1": Vector2i(2340, 1080), "iPhone13,2": Vector2i(2532, 1170), "iPhone13,3": Vector2i(2532, 1170),
	"iPhone13,4": Vector2i(2778, 1284),
	"iPhone14,2": Vector2i(2532, 1170), "iPhone14,3": Vector2i(2778, 1284), "iPhone14,4": Vector2i(2340, 1080),
	"iPhone14,5": Vector2i(2532, 1170), "iPhone14,6": Vector2i(1334, 750), "iPhone14,7": Vector2i(2532, 1170),
	"iPhone14,8": Vector2i(2778, 1284),
	"iPhone15,2": Vector2i(2556, 1179), "iPhone15,3": Vector2i(2796, 1290), "iPhone15,4": Vector2i(2556, 1179),
	"iPhone15,5": Vector2i(2796, 1290),
	"iPhone16,1": Vector2i(2556, 1179), "iPhone16,2": Vector2i(2796, 1290),
	"iPhone17,1": Vector2i(2622, 1206), "iPhone17,2": Vector2i(2868, 1320), "iPhone17,3": Vector2i(2556, 1179),
	"iPhone17,4": Vector2i(2796, 1290), "iPhone17,5": Vector2i(2532, 1170),
	"iPhone18,1": Vector2i(2622, 1206), "iPhone18,2": Vector2i(2868, 1320), "iPhone18,3": Vector2i(2622, 1206),
	"iPhone18,4": Vector2i(2736, 1260),
}

var problems: Array[String] = []


func _initialize() -> void:
	for model in MODELS:
		var got := Tiers.for_model(model)
		if got != MODELS[model]:
			problems.append("model %s: %s, wanted %s" % [model, Tiers.NAMES[got], Tiers.NAMES[MODELS[model]]])
	print("tiers: %d model ids checked" % MODELS.size())

	for screen: Vector2i in IMAGES:
		var row := PackedStringArray()
		for q in Tiers.QUALITY.size():
			var k := Tiers.image_scale(Vector2(screen), LINES[0], q)
			var img := Vector2i(screen.x / k, screen.y / k)
			row.append("%s %dx%d (x%d)" % [Tiers.NAMES[q], img.x, img.y, k])
			if img != IMAGES[screen][q]:
				problems.append("%dx%d %s: %dx%d, wanted %dx%d" % [screen.x, screen.y, Tiers.NAMES[q], img.x, img.y,
						IMAGES[screen][q].x, IMAGES[screen][q].y])
		print("image %dx%d, Sharp: %s" % [screen.x, screen.y, ", ".join(row)])

	var compared := 0
	for screen: Vector2i in IMAGES:
		for lines in LINES:
			for q in Tiers.QUALITY.size():
				var qs: Dictionary = Tiers.QUALITY[q]
				var k := Tiers.image_scale(Vector2(screen), lines, q)
				var pixels := float(screen.x / k) * float(screen.y / k)
				if k < 1 or pixels > float(qs["budget"]) * 1e6:
					problems.append("%dx%d %s at %.0f lines: x%d, %.2f MP over the budget %.2f" % [screen.x, screen.y,
							qs["name"], lines, k, pixels / 1e6, qs["budget"]])
				if q >= Tiers.ULTRA:
					continue
				# Loop 2b's rule: the style's scale, Low and Medium one step coarser.
				var old := maxi(1, floori(screen.y / lines)) + int(qs["step"])
				var one := float(screen.x) * float(screen.y)
				var expected := old
				if q == Tiers.HIGH and old == 1 and one > float(qs["budget"]) * 1e6:
					expected = 2
				compared += 1
				if k != expected:
					problems.append("%dx%d %s at %.0f lines: x%d, loop 2b gave x%d (only High at x1 over its budget may change)" % [
							screen.x, screen.y, qs["name"], lines, k, old])
	print("against loop 2b's rule: %d sizes x styles x levels" % compared)

	for pair in [["iPhone12,1", Vector2i(1792, 828), Vector2i(896, 414)], ["iPhone17,2", Vector2i(2868, 1320), Vector2i(1434, 660)]]:
		var level := Tiers.for_model(pair[0])
		var k := Tiers.image_scale(Vector2(pair[1]), LINES[0], level)
		var img := Vector2i(pair[1].x / k, pair[1].y / k)
		print("Auto's level on %s: %s, its own image (manual, Auto's fallback) %dx%d" % [pair[0], Tiers.NAMES[level], img.x, img.y])
		if img != pair[2]:
			problems.append("Auto on %s: %dx%d, wanted %dx%d" % [pair[0], img.x, img.y, pair[2].x, pair[2].y])

	for t in [["auto", Tiers.AUTO], ["Ultra", Tiers.ULTRA], ["med", Tiers.MEDIUM], ["2", Tiers.HIGH], ["9", Tiers.ULTRA], ["fast", -2],
			["experimental", Tiers.EXPERIMENTAL], ["Exp", Tiers.EXPERIMENTAL], ["4", Tiers.ULTRA]]:
		if Tiers.parse(t[0]) != t[1]:
			problems.append("--quality=%s parsed as %d, wanted %d" % [t[0], Tiers.parse(t[0]), t[1]])

	_check_floor38()
	_check_auto_budget()
	_check_street_choices()
	_check_street_look()
	_check_experimental()
	_check_overrides()
	_check_fine_people()
	_check_shadow_trial()
	_check_android()
	_check_mac()
	_check_road_detail()
	_check_glass_mode()
	_check_boars()
	_check_blocks()
	_check_blocks_platforms()
	_check_block_houses()
	_check_render_extras()

	if problems.is_empty():
		print("check_tiers: OK (%d model ids, %d screens, %d comparisons with loop 2b, %d phones for Auto's budget)" % [
				MODELS.size(), IMAGES.size(), compared, SCREENS.size()])
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_tiers: %d problems" % problems.size())
		quit(1)


func _check_road_detail() -> void:
	var main := Main.new()
	main.flags.m = main
	for level in [Tiers.LOW, Tiers.MEDIUM, Tiers.HIGH, Tiers.ULTRA, Tiers.EXPERIMENTAL]:
		Main.Models.rich_road = level < Tiers.HIGH
		main.flags.parse_with(PackedStringArray(["--nosave", "--quality=" + Tiers.NAMES[level]]))
		main._load_settings()
		if main.quality != level or Main.Models.rich_road != (level >= Tiers.HIGH):
			problems.append("cold %s: road detail was not resolved before world setup" % Tiers.NAMES[level])
	main.wet_streaks.free()
	main.free()

	# Read a fresh settings file through Main with no --quality flag. The synthetic desktop
	# model uses High as its Auto base, and the saved drop takes it through the detail threshold.
	const PATH := "user://check_tiers_road_detail.cfg"
	for c in [[Tiers.AUTO, 1, Tiers.MEDIUM], [Tiers.HIGH, 1, Tiers.HIGH]]:
		var cfg := ConfigFile.new()
		cfg.set_value("world", "quality", c[0])
		cfg.set_value("world", "tiers", 1)
		cfg.set_value("world", "auto_drop", c[1])
		cfg.set_value("world", "auto_base", Tiers.HIGH)  # measured on this level (quality_keep.gd _forget_old)
		if cfg.save(PATH) != OK:
			problems.append("cold road detail: could not write the settings fixture")
			return
		main = Main.new()
		main.settings.path = PATH
		main.flags.m = main
		main.flags.parse_with(PackedStringArray(["--model=desktop-fixture"]))
		Main.Models.rich_road = c[2] < Tiers.HIGH
		main._load_settings()
		if main.auto_quality != Tiers.MEDIUM or main.quality_choice != c[0] or main.quality != c[2] \
				or Main.Models.rich_road != (c[2] >= Tiers.HIGH):
			problems.append("cold saved %s: expected %s road detail with Auto at Medium" % [
					Tiers.NAMES[c[0]] if c[0] != Tiers.AUTO else "Auto", Tiers.NAMES[c[2]]])
		var rich: bool = c[2] >= Tiers.HIGH
		var van := Main.Models.traffic_mesh(Main.Traffic.Kind.VAN)
		var day := Main.Models.bus_mesh()
		var night := Main.Traffic.night_bus_mesh()
		if van != Main.Models.traffic_mesh(Main.Traffic.Kind.VAN, rich) or day != Main.Models.bus_mesh(rich) \
				or night != Main.Traffic.night_bus_mesh(rich) or night == Main.Traffic.night_bus_mesh(not rich):
			problems.append("cold saved %s: VAN and both BUS signs must resolve to the saved detail" % Tiers.NAMES[c[2]])
		main.wet_streaks.free()
		main.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func _check_floor38() -> void:
	var rows := [
		[.75, .85, 0, 0.0, 0, 0, 6.0, 12.0, 1],
		[.85, 1.20, 0, 12.0, 0, 1, 8.0, 15.0, 2],
		[1.0, 99.0, 1, 22.0, 1, 3, 9.0, 17.0, 4],
		[1.0, 99.0, 1, 22.0, 1, 3, 9.0, 17.0, 5],
	]
	var keys := ["scale", "mp", "msaa", "shadow_m", "shadow_mode", "omnis", "detail_m", "proxy_m", "staff"]
	for i in rows.size():
		var profile := Tiers.floor38(i)
		for j in keys.size():
			if profile.get(keys[j]) != rows[i][j]:
				problems.append("floor 38 %s has the wrong %s" % [Tiers.NAMES[i], keys[j]])
		if not is_equal_approx(Tiers.floor38_scale(profile, Vector2i(800, 600)), rows[i][0]):
			problems.append("floor 38 %s does not cap 3D scale" % Tiers.NAMES[i])
		for size in [Vector2i(2560, 1440), Vector2i(1440, 2560)]:
			if not is_equal_approx(Tiers.floor38_scale(profile, size), minf(rows[i][0], sqrt(rows[i][1] / 3.6864))):
				problems.append("floor 38 %s does not cap internal MP" % Tiers.NAMES[i])
	# ADR-0046: High and Ultra keep the shipped floor (full 3D scale on the largest iPhone) until benches say otherwise.
	for level in [Tiers.HIGH, Tiers.ULTRA]:
		if Tiers.floor38_scale(Tiers.floor38(level), Vector2i(2868, 1320)) < 1.0:
			problems.append("floor 38 %s caps 3D scale on a phone screen" % Tiers.NAMES[level])
	if Tiers.floor38(Tiers.EXPERIMENTAL) != Tiers.floor38(Tiers.ULTRA):
		problems.append("floor 38 Max does not use Ultra")


## iPhone 11 slowdown (2026-12-06): Auto draws the level's own image on every phone, inside its budget.
func _check_auto_budget() -> void:
	var phone := Vector2(2400, 1080)
	var small := Vector2(1280, 576)
	for q in Tiers.QUALITY.size():
		var above := Tiers.image_scale(phone, LINES[0], q)
		var lens := Tiers.image_scale(phone, LINES[0], q, true)
		if (q == Tiers.LOW and (above != 3 or lens != 4)) or (q != Tiers.LOW and lens != above):
			problems.append("street scale changed the wrong tier or Above at %d" % q)
	if Tiers.image_scale(small, 480, Tiers.LOW) != Tiers.image_scale(small, 480, Tiers.LOW, true):
		problems.append("a Low image already under budget lost a step")
	Tiers.blocks = true
	if Tiers.image_scale(phone, 480, Tiers.LOW, true) != Tiers.image_scale(phone, 480, Tiers.LOW):
		problems.append("the street budget overrode Blocks")
	Tiers.blocks = false
	Tiers.full_image = true
	if Tiers.image_scale(phone, 480, Tiers.LOW, true) != 1:
		problems.append("Inside ignored Full")
	Tiers.full_image = false
	for model: String in SCREENS:
		var level := Tiers.for_model(model)
		var screen := Vector2(SCREENS[model])
		var budget := float(Tiers.value(level, "budget")) * 1e6
		for s in LINES.size():
			var k := Tiers.image_scale(screen, LINES[s], level)
			var px := floorf(screen.x / k) * floorf(screen.y / k)
			if px > budget:
				problems.append("%s (%s, %s) at %.0f lines: Auto's image x%d is %.2f MP, over the level's %.2f MP" % [
						model, Tiers.NAMES[level], SCREENS[model], LINES[s], k, px / 1e6, budget / 1e6])
	# The phones the G1b sharp start used to draw at x1: now the level's own image, as by hand.
	var cases := [["iPhone12,1", Tiers.HIGH, Vector2i(896, 414)], ["iPhone12,8", Tiers.HIGH, Vector2i(667, 375)],
			["iPhone14,6", Tiers.HIGH, Vector2i(667, 375)], ["iPhone17,2", Tiers.ULTRA, Vector2i(1434, 660)]]
	for c in cases:
		var level := Tiers.for_model(c[0])
		var screen: Vector2i = SCREENS[c[0]]
		var k := Tiers.image_scale(Vector2(screen), LINES[0], level)
		var img := Vector2i(screen.x / k, screen.y / k)
		print("Auto on %s: %s, image %dx%d" % [c[0], Tiers.NAMES[level], img.x, img.y])
		if level != c[1] or img != c[2]:
			problems.append("Auto on %s: %s %dx%d, wanted %s %dx%d" % [c[0], Tiers.NAMES[level], img.x, img.y,
					Tiers.NAMES[c[1]], c[2].x, c[2].y])
	var setters := RegEx.create_from_string("(?m)^\\s*view\\.stretch_shrink\\s*=")
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var view_src := FileAccess.get_file_as_string("res://scripts/view_graphics.gd")
	if setters.search(main_src) != null or setters.search_all(view_src).size() != 1:
		problems.append("only ViewGraphics may commit the image scale")
	var eleven := Vector2(1792, 828)
	if Tiers.image_scale(eleven, LINES[0], Tiers.HIGH) != 2 or Tiers.image_scale(eleven, LINES[0], Tiers.ULTRA) != 2:
		problems.append("manual levels on the iPhone 11: Wysoka x%d (wanted 2), Ultra x%d (wanted 2)" % [
				Tiers.image_scale(eleven, LINES[0], Tiers.HIGH), Tiers.image_scale(eleven, LINES[0], Tiers.ULTRA)])
	for d in [[Tiers.describe(Tiers.AUTO, Tiers.HIGH, "iPhone12,1", 2), "Auto→High ×2 (iPhone12,1)"],
			[Tiers.describe(Tiers.AUTO, Tiers.ULTRA, "iPhone17,2", 2), "Auto→Ultra ×2 (iPhone17,2)"],
			[Tiers.describe(Tiers.HIGH, Tiers.HIGH, "iPhone12,1", 2), "High ×2"],
			[Tiers.describe(Tiers.AUTO, Tiers.HIGH, "iPhone12,1"), "Auto→High (iPhone12,1)"]]:
		if d[0] != d[1]:
			problems.append("describe: \"%s\", wanted \"%s\"" % [d[0], d[1]])


## The original hardware assessment qualifies a device. A saved or live Auto
## demotion must still use the same scales and caps it had before the split.
func _check_street_choices() -> void:
	var rows := [
		["iPhone17,2", "", "iOS", Tiers.ULTRA, Vector2i(2868, 1320),
			Vector2i(956, 440), Vector2i(717, 330), Vector2i(1434, 660), Vector2i(956, 440)],
		["iPhone12,1", "", "iOS", Tiers.HIGH, Vector2i(1792, 828),
			Vector2i(896, 414), Vector2i(597, 276), Vector2i(896, 414), Vector2i(896, 414)],
		["SM-A566B", "Xclipse 540", "Android", Tiers.HIGH, Vector2i(2340, 1080),
			Vector2i(780, 360), Vector2i(585, 270), Vector2i(1170, 540), Vector2i(780, 360)],
		["Nothing Phone 1", "Adreno (TM) 642L", "Android", Tiers.LOW, Vector2i(2400, 1080),
			Vector2i(600, 270), Vector2i(600, 270), Vector2i(800, 360), Vector2i(800, 360)],
		["old Mali", "Mali-G52", "Android", Tiers.LOW, Vector2i(1600, 720),
			Vector2i(533, 240), Vector2i(533, 240), Vector2i(800, 360), Vector2i(800, 360)],
	]
	var perspective := Camera3D.PROJECTION_PERSPECTIVE
	for row: Array in rows:
		var base := Tiers.for_device(row[0], row[1], row[2])
		var strong := Tiers.strong_device(base, row[2], false)
		if base != row[3]:
			problems.append("%s started Auto at %s" % [row[0], Tiers.name_of(base)])
		for level: int in [Tiers.LOW, Tiers.MEDIUM]:
			for manual: bool in [true, false]:
				var choice := level if manual else Tiers.AUTO
				var enhanced := Tiers.enhanced_street(level, choice, strong, false)
				var screen: Vector2i = row[4]
				var profile := ViewGraphics.resolve(level, false, strong, ViewGraphics.View.BEHIND,
						perspective, Vector2(screen), 480.0, 0.5, 0, choice)
				var image := screen / profile.scale
				var target: Vector2i = row[5 + level * 2 + int(not manual)]
				var cap := Tiers.frame_cap(level, 60, enhanced, -1, false)
				var want_cap := 30 if level == Tiers.LOW and (not manual or row[3] < Tiers.HIGH) else 60
				if image != target or cap != want_cap or Tiers.frame_cap(level, 30, enhanced, -1, false) != 30:
					problems.append("%s %s at %s gave %s/%d, expected %s/%d" % [
							row[0], "manual" if manual else "Auto", Tiers.name_of(level), image, cap, target, want_cap])
	var fallback := ViewGraphics.resolve(Tiers.LOW, false, true, ViewGraphics.View.BEHIND,
			perspective, Vector2(2868, 1320), 480.0, 0.5, 0, Tiers.LOW, true)
	if fallback.enhanced or fallback.scale != 4:
		problems.append("the session fallback left the enhanced Low image in place")
	if not Tiers.strong_device(Tiers.LOW, "Linux", false) or not Tiers.strong_device(Tiers.LOW, "iOS", true):
		problems.append("desktop and Mac mode must qualify independently of the base")
	if Tiers.enhanced_street(Tiers.LOW, Tiers.LOW, true, true) or Tiers.enhanced_street(Tiers.LOW, Tiers.AUTO, true, true) \
			or Tiers.enhanced_street(Tiers.LOW, Tiers.BLOCKS, false, true):
		problems.append("Blocks from Auto or on a weak phone must keep the original scale and cap")
	var cubes := ViewGraphics.resolve(Tiers.LOW, true, true, ViewGraphics.View.BEHIND,
			perspective, Vector2(2340, 1080), 480.0, 0.5, 0, Tiers.BLOCKS)
	if Vector2i(2340, 1080) / cubes.scale != Vector2i(585, 270):
		problems.append("hand-picked Blocks on a strong phone gave scale %d" % cubes.scale)

	var screen := Vector2(2868, 1320)
	var mode := ViewGraphics.View.INSIDE
	Tiers.overrides = Tiers.parse_overrides("budget=0.26,step=1,cap=30")
	var pinned := ViewGraphics.resolve(Tiers.MEDIUM, false, true, mode, perspective, screen, 480.0, 0.5, 0, Tiers.MEDIUM)
	if pinned.scale != 4 or Tiers.frame_cap(Tiers.LOW, 60, true, -1, false) != 30:
		problems.append("the enhanced tier lost explicit budget, step or cap overrides")
	Tiers.overrides = Tiers.parse_overrides("lens_budget=0.26")
	if Tiers.image_scale(screen, 480.0, Tiers.LOW, true, true) != 4:
		problems.append("the enhanced street budget replaced an explicit lens_budget")
	Tiers.overrides = Tiers.parse_overrides("step=1")
	if Tiers.image_scale(screen, 480.0, Tiers.MEDIUM, true, true) != 3:
		problems.append("enhanced Medium replaced an explicit step")
	Tiers.overrides = Tiers.parse_overrides("scale=5")
	Tiers.full_image = true
	if Tiers.image_scale(screen, 480.0, Tiers.LOW, true, true) != 5:
		problems.append("Full took precedence over an explicit scale")
	if ViewGraphics.resolve(Tiers.LOW, false, true, mode, perspective, screen, 480.0, 0.5, 440, Tiers.LOW).scale != 3:
		problems.append("--lines no longer pins the scale")
	Tiers.overrides = {}
	if Tiers.image_scale(screen, 480.0, Tiers.LOW, true, true) != 1:
		problems.append("Full still follows a budget in the enhanced street profile")
	Tiers.full_image = false
	if Tiers.frame_cap(Tiers.LOW, 60, true, 25, false) != 25 or Tiers.frame_cap(Tiers.LOW, 60, true, 25, true) != 0:
		problems.append("--fps or an uncapped benchmark lost precedence")


## Projection owns the look. The two street views can diverge without adding a
## new interpretation of tier defaults elsewhere in the game.
func _check_street_look() -> void:
	var screen := Vector2(2868, 1320)
	var filters := [1, 1, 2, 2, 2]
	var outlines := [0.30, 0.32, 0.35, 0.35, 0.35]
	var benches := [40.0, 55.0, 80.0, 110.0, 140.0]
	for q in Tiers.QUALITY.size():
		for mode: ViewGraphics.View in [ViewGraphics.View.BEHIND, ViewGraphics.View.INSIDE]:
			var lens := ViewGraphics.resolve(q, false, false, mode, Camera3D.PROJECTION_PERSPECTIVE, screen, 480.0, 0.5)
			var classic := ViewGraphics.resolve(q, false, true, mode, Camera3D.PROJECTION_ORTHOGONAL, screen, 480.0, 0.5, 0, q)
			if lens.view != mode or lens.upscale != filters[q] or not is_equal_approx(lens.outline, outlines[q]) \
					or lens.lens_weather != (q == Tiers.LOW) or lens.benches != benches[q] \
					or lens.fine_visibility != ViewGraphics.Fine.SHOW:
				problems.append("%s lost the street look for %s" % [Tiers.name_of(q), ViewGraphics.View.keys()[mode]])
			if classic.scale != Tiers.image_scale(screen, 480.0, q) or classic.upscale != ViewGraphics.Filter.NEAREST \
					or classic.outline != 0.5 or classic.lens_weather or classic.benches != 0.0 or classic.fine_visibility != ViewGraphics.Fine.BY_ZOOM:
				problems.append("%s did not restore the Classic profile" % Tiers.name_of(q))
	var blocks := ViewGraphics.resolve(Tiers.LOW, true, true, ViewGraphics.View.BEHIND,
			Camera3D.PROJECTION_PERSPECTIVE, screen, 480.0, 0.5)
	if blocks.scale != 6 or blocks.upscale != ViewGraphics.Filter.NEAREST or blocks.outline != 0.35 or blocks.benches != 25.0:
		problems.append("Blocks lost its own scale, upscale, outline or bench reach")
	Tiers.overrides = Tiers.parse_overrides("lens_upscale=2,lens_outline=0.25")
	var overridden := ViewGraphics.resolve(Tiers.LOW, true, false, ViewGraphics.View.INSIDE,
			Camera3D.PROJECTION_PERSPECTIVE, screen, 480.0, 0.5)
	if overridden.upscale != ViewGraphics.Filter.SHARP_BILINEAR or overridden.outline != 0.125:
		problems.append("lens overrides did not take precedence on Blocks")
	Tiers.overrides = {}


## F 2026-11-10: Experimental is opt-in (Auto never picks it, on any model id or screen), draws the
## screen's own pixels at every style, and only it carries the trailer's extras.
func _check_experimental() -> void:
	# The car's one real light costs every surface round it a second light: off at Low only, and the level must reach the car.
	for level in [Tiers.LOW, Tiers.HIGH]:
		if bool(Tiers.value(level, "car_lamp", true)) != (level != Tiers.LOW):
			problems.append("car_lamp: the car's real light is for every level but Low (4.3 ms at p95 on the Nothing Phone)")
	if not FileAccess.get_file_as_string("res://scripts/view_graphics.gd").contains("m.car.real_lamp = bool(Tiers.value(m.quality, \"car_lamp\", true))"):
		problems.append("car_lamp: view_graphics.gd no longer gives the level's choice to the car")
	for model: String in SCREENS:
		if Tiers.for_model(model) == Tiers.EXPERIMENTAL:
			problems.append("Auto picks Experimental on %s" % model)
	for model: String in MODELS:
		if Tiers.for_model(model) == Tiers.EXPERIMENTAL:
			problems.append("Auto picks Experimental on %s" % model)
	# Perf thread (F 2026-11-20): Max (was Experimental) draws the style's own scale like High and
	# Ultra (no budget), and the Image switch's Full draws x1 on any level.
	for screen: Vector2i in IMAGES:
		for lines in LINES:
			var ultra := Tiers.image_scale(Vector2(screen), lines, Tiers.ULTRA)
			if Tiers.image_scale(Vector2(screen), lines, Tiers.EXPERIMENTAL) != ultra:
				problems.append("Max at %dx%d, %.0f lines: x%d, wanted Ultra's x%d" % [screen.x, screen.y, lines,
						Tiers.image_scale(Vector2(screen), lines, Tiers.EXPERIMENTAL), ultra])
	Tiers.full_image = true
	for q in Tiers.QUALITY.size():
		if Tiers.image_scale(Vector2(1792, 828), 480.0, q) != 1 or Tiers.image_scale(Vector2(2868, 1320), 170.0, q) != 1:
			problems.append("%s: the Full image is not x1" % Tiers.NAMES[q])
	Tiers.full_image = false
	Tiers.overrides = {"full": true}
	if Tiers.image_scale(Vector2(2868, 1320), 480.0, Tiers.EXPERIMENTAL) != 1:
		problems.append("--gfx=full=true is not x1 (the budget still binds)")
	Tiers.overrides = {}
	# The extras: MSAA and soft shadows on Ultra and Max; LOD 0, 16x anisotropic and the detailed trees on Max only.
	for q in Tiers.QUALITY.size():
		var top := q >= Tiers.ULTRA
		var mx := q == Tiers.EXPERIMENTAL
		if bool(Tiers.value(q, "simple_snow", false)) != (q <= Tiers.MEDIUM):
			problems.append("%s: only Low and Medium simplify winter" % Tiers.NAMES[q])
		if bool(Tiers.value(q, "tree_limbs", true)) != (q != Tiers.LOW) \
				or int(Tiers.value(q, "street_props", 3)) != (2 if q == Tiers.LOW else 3):
			problems.append("%s: only Low omits broadleaf limbs and bins by default" % Tiers.NAMES[q])
		if (int(Tiers.extra(q, "msaa")) != Viewport.MSAA_DISABLED) != top \
				or (int(Tiers.extra(q, "soft")) != RenderingServer.SHADOW_QUALITY_HARD) != top \
				or (float(Tiers.extra(q, "lod")) < 1.0) != mx or bool(Tiers.value(q, "fine_trees", false)) != mx:
			problems.append("%s: the extras are not as the perf thread set them" % Tiers.NAMES[q])
	# On Android no level draws the city with MSAA: its depth can come back empty, and then all of it turns to sky
	# behind the car (Galaxy A56 at Ultra, 2026-12-31). A test flag may still ask for it.
	var was_android := Tiers.android
	Tiers.android = true
	var city := SubViewport.new()
	for q in Tiers.QUALITY.size():
		Tiers.apply_render_extras(city, q, city.anisotropic_filtering_level)
		if city.msaa_3d != Viewport.MSAA_DISABLED:
			problems.append("%s on Android draws the city with MSAA: the phone may lose its depth" % Tiers.NAMES[q])
	Tiers.overrides = {"msaa": Viewport.MSAA_4X}
	if int(Tiers.extra(Tiers.HIGH, "msaa")) != Viewport.MSAA_4X:
		problems.append("--gfx=msaa=4 is ignored on Android")
	Tiers.overrides = {}
	city.free()
	Tiers.android = was_android
	# An old Adreno loses the ground and the houses with any soft filter on the sun (Nothing Phone 1 at Ultra, 2026-12-31).
	var was_lite := GpuQuirks.forced
	GpuQuirks.forced = true
	for trial: Dictionary in [{}, {"pcf": true}]:
		Tiers.overrides = trial
		for q in Tiers.QUALITY.size():
			if int(Tiers.extra(q, "soft")) != RenderingServer.SHADOW_QUALITY_HARD:
				problems.append("%s on an old Adreno has soft sun shadows: its ground and houses would not be drawn" % Tiers.NAMES[q])
	Tiers.overrides = {"soft": RenderingServer.SHADOW_QUALITY_SOFT_LOW}
	if int(Tiers.extra(Tiers.HIGH, "soft")) != RenderingServer.SHADOW_QUALITY_SOFT_LOW:
		problems.append("--gfx=soft=2 is ignored on an old Adreno")
	Tiers.overrides = {}
	GpuQuirks.forced = was_lite
	# Ultra keeps High's budget: x2 on the iPhone 11 (it was x1 at 41.8 fps).
	if Tiers.image_scale(Vector2(1792, 828), 480.0, Tiers.ULTRA) != 2:
		problems.append("Ultra on the iPhone 11: x%d, wanted x2" % Tiers.image_scale(Vector2(1792, 828), 480.0, Tiers.ULTRA))
	if int(Tiers.value(Tiers.LOW, "cap", 0)) != 30 or int(Tiers.value(Tiers.HIGH, "cap", 0)) != 0:
		problems.append("the frame cap: Low %s, High %s (wanted 30, none)" % [Tiers.value(Tiers.LOW, "cap", 0), Tiers.value(Tiers.HIGH, "cap", 0)])
	if Tiers.describe(Tiers.EXPERIMENTAL, Tiers.EXPERIMENTAL, "iPhone17,2", 2) != "Max ×2" or Tiers.parse("max") != Tiers.EXPERIMENTAL:
		problems.append("describe Max: \"%s\"" % Tiers.describe(Tiers.EXPERIMENTAL, Tiers.EXPERIMENTAL, "iPhone17,2", 2))
	print("max: opt-in on %d model ids, its own scale on %d screens x %d styles, Full x1 everywhere, the extras by level" % [
			SCREENS.size() + MODELS.size(), IMAGES.size(), LINES.size()])


func _check_shadow_trial() -> void:
	var hard := RenderingServer.SHADOW_QUALITY_HARD
	var soft := RenderingServer.SHADOW_QUALITY_SOFT_LOW
	var defaults := [hard, hard, hard, soft, RenderingServer.SHADOW_QUALITY_SOFT_HIGH]
	var sizes := [1024, 1024, 2048, 4096, 8192]
	for flag: String in ["", "pcf=off", "pcf=on", ""]:
		Tiers.overrides = Tiers.parse_overrides(flag)
		for q in Tiers.QUALITY.size():
			var trial := flag == "pcf=on" and q in [Tiers.MEDIUM, Tiers.HIGH]
			var expected: int = soft if trial else defaults[q]
			if int(Tiers.extra(q, "soft")) != expected or int(Tiers.value(q, "shadow_size")) != sizes[q] \
					or bool(Tiers.value(q, "shadows")) != (q != Tiers.LOW):
				problems.append("%s changed the wrong shadow setting on %s" % [flag, Tiers.NAMES[q]])
	Tiers.overrides = Tiers.parse_overrides("pcf=on,soft=0")
	if int(Tiers.extra(Tiers.HIGH, "soft")) != hard:
		problems.append("direct soft override lost precedence")
	Tiers.overrides = {}


## Perf thread (2026-11-19): --gfx= overrides win over the level's row at every level, parse
## their values, set the image's scale exactly, and leave the tables alone when cleared; Auto on an
## Adreno 5xx/6xx is Low.
## The low-poly people on High: only where a phone held its frame rate with them; the test flag wins.
func _check_fine_people() -> void:
	var kept := Tiers.overrides
	Tiers.overrides = {}
	for c: Array in [["iPhone12,1", true], ["iPhone18,1", true], ["iPhone11,8", false], ["iPhone10,3", false],
			["iPad8,6", false], ["SM-A566B", false], ["", false], ["iPhone", false]]:
		if Tiers.draws_fine_people(Tiers.HIGH, c[0]) != c[1]:
			problems.append("the low-poly people on High on '%s': wanted %s" % c)
		if Tiers.draws_fine_people(Tiers.MEDIUM, c[0]) or not Tiers.draws_fine_people(Tiers.ULTRA, c[0]):
			problems.append("'%s' has the low-poly people on Medium or not on Ultra" % c[0])
	Tiers.overrides = {"fine_people": false}
	if Tiers.draws_fine_people(Tiers.HIGH, "iPhone12,1"):
		problems.append("--gfx=fine_people=off leaves the low-poly people on High")
	Tiers.overrides = kept


func _check_overrides() -> void:
	var o := Tiers.parse_overrides("scale=2,msaa=4,shadow_size=2048,small_shadows=off,soft=0,rain=0.5,aniso=16,bad")
	var want := {"scale": 2, "msaa": Viewport.MSAA_4X, "shadow_size": 2048, "small_shadows": false, "soft": 0,
			"rain": 0.5, "aniso": Viewport.ANISOTROPY_16X}
	for k: String in want:
		if not o.has(k) or o[k] != want[k]:
			problems.append("--gfx= parsed %s as %s, wanted %s" % [k, o.get(k), want[k]])
	if o.size() != want.size():
		problems.append("--gfx= kept %d keys, wanted %d (a pair without = is dropped)" % [o.size(), want.size()])
	Tiers.overrides = o
	for q in Tiers.QUALITY.size():
		if int(Tiers.value(q, "shadow_size")) != 2048 or bool(Tiers.value(q, "small_shadows")) or int(Tiers.extra(q, "msaa")) != Viewport.MSAA_4X:
			problems.append("%s: an override did not win" % Tiers.NAMES[q])
		if Tiers.image_scale(Vector2(2868, 1320), 480.0, q) != 2 or Tiers.own_scale(Vector2(1792, 828), 480.0, q) != 2:
			problems.append("%s: scale=2 not exact" % Tiers.NAMES[q])
	Tiers.overrides = {}
	if int(Tiers.value(Tiers.ULTRA, "shadow_size")) != 4096 or Tiers.image_scale(Vector2(1792, 828), 480.0, Tiers.ULTRA) != 2:
		problems.append("cleared overrides: Ultra no longer its own row")
	# Perf thread (2026-11-23): Android by its GPU: Mali and PowerVR Medium, Adreno 7xx, Xclipse and
	# Immortalis High.
	for pair: Array in [["motorola edge 40", "Mali-G77 MC9", Tiers.MEDIUM], ["SM-S926B", "Samsung Xclipse 940", Tiers.HIGH],
			["X", "Immortalis-G715", Tiers.HIGH], ["X", "PowerVR B-Series BXM-8-256", Tiers.MEDIUM], ["X", "llvmpipe (LLVM 15.0.7, 256 bits)", Tiers.HIGH]]:
		if Tiers.for_device(pair[0], pair[1]) != pair[2]:
			problems.append("for_device %s / %s: %s, wanted %s" % [pair[0], pair[1], Tiers.NAMES[Tiers.for_device(pair[0], pair[1])], Tiers.NAMES[pair[2]]])
	for pair: Array in [["A063", "Adreno (TM) 642L", Tiers.LOW], ["SM-S918B", "Adreno (TM) 740", Tiers.HIGH],
			["iPhone17,2", "Apple A18 Pro GPU", Tiers.ULTRA], ["A063", "", Tiers.HIGH], ["X", "Adreno (TM) 530", Tiers.LOW]]:
		if Tiers.for_device(pair[0], pair[1]) != pair[2]:
			problems.append("for_device %s / %s: %s, wanted %s" % [pair[0], pair[1], Tiers.NAMES[Tiers.for_device(pair[0], pair[1])], Tiers.NAMES[pair[2]]])
	print("overrides: --gfx= parsed, wins at %d levels, cleared again; Auto on an old Adreno is Low" % Tiers.QUALITY.size())


## Quality audit (F 2026-12-04, PostHog fps per phone): Auto on Android reads the GPU whole. Every
## phone of the beta's samples and F's four, the spellings a driver may use, and the weak phones that
## give no GPU name.
func _check_android() -> void:
	var rows: Array = [
		# The beta's weak phones (7-29 fps on Medium) and the Nothing Phone 1: Low.
		["23108RN04Y", "Mali-G52 MC2", 0.0, Tiers.LOW], ["RMX3710", "Mali-G52 MC2", 0.0, Tiers.LOW],
		["SM-A165F", "Mali-G57 MC2", 0.0, Tiers.LOW], ["23117RA68G", "Mali-G57", 0.0, Tiers.LOW],
		["X", "mali-g52", 0.0, Tiers.LOW], ["X", "Mali G31 MP2", 0.0, Tiers.LOW], ["X", "Mali-T830 MP1", 0.0, Tiers.LOW],
		["A063", "Adreno (TM) 642L", 0.0, Tiers.LOW], ["A063", "adreno (tm) 642l", 0.0, Tiers.LOW],
		["X", "Adreno (TM) 530", 0.0, Tiers.LOW], ["X", "Adreno 610", 0.0, Tiers.LOW], ["SM-M556E", "Adreno (TM) 644", 0.0, Tiers.LOW],
		["X", "Mali-G68 MC4", 0.0, Tiers.LOW], ["SM-A546B", "Mali-G68", 0.0, Tiers.LOW], ["SM-A166B", "Mali-G68", 0.0, Tiers.LOW],
		["motorola edge 40 neo", "Mali-G610 MC3", 0.0, Tiers.LOW], ["RMX5056", "Mali-G615 MC2", 0.0, Tiers.LOW], ["X", "PowerVR Rogue GE8320", 0.0, Tiers.LOW],
		# 2026-12-25: the fast 6xx (S20, S21 FE) Medium; the Nothing Phone 1 did 30 fps there and stays Low.
		["SM-G981B", "Adreno (TM) 650", 0.0, Tiers.MEDIUM], ["SM-G990B2", "Adreno (TM) 660", 0.0, Tiers.MEDIUM],
		# Medium: the mid GPUs (27-44 fps at High) and the other Malis and PowerVRs.
		["motorola edge 40", "Mali-G77 MC9", 0.0, Tiers.MEDIUM], ["motorola edge 60 pro", "Mali-G615 MC6", 0.0, Tiers.MEDIUM],
		["Pixel 9", "Mali-G715", 0.0, Tiers.MEDIUM], ["X", "Mali-G610 MC6", 0.0, Tiers.MEDIUM],
		["RMX5051", "Adreno (TM) 810", 0.0, Tiers.MEDIUM], ["CPH2415", "Adreno (TM) 730", 0.0, Tiers.MEDIUM],
		["Pixel 10 Pro", "PowerVR D-Series DXT-48-1536", 0.0, Tiers.MEDIUM], ["moto g73 5G", "PowerVR B-Series BXM-8-256", 0.0, Tiers.MEDIUM],
		["X", "IMG BXM-8-256", 0.0, Tiers.MEDIUM], ["X", "Maleoon 910", 0.0, Tiers.MEDIUM], ["X", "Samsung Xclipse 530", 0.0, Tiers.MEDIUM],
		# Fix 3c (2026-12-10): the Xclipse 9xx (S22 Ultra's 920: 32 fps at High) Medium, 540 stays High.
		["SM-S908B", "Samsung Xclipse 920", 0.0, Tiers.MEDIUM], ["SM-S901B", "Xclipse 920", 0.0, Tiers.MEDIUM],
		["X", "Samsung Xclipse 930", 0.0, Tiers.MEDIUM],
		# 2026-12-24: 48-56 fps at High on build 20 (S24, S24+, S26, S26+), so High again.
		["SM-S921B", "Samsung Xclipse 940", 0.0, Tiers.HIGH], ["SM-S942B", "Samsung Xclipse 960", 0.0, Tiers.HIGH],
		["2602EPTC0G", "Mali-G1-Ultra MC12", 0.0, Tiers.HIGH], ["X", "Mali-G925 MC12", 0.0, Tiers.HIGH], ["X", "Mali-G1 MC6", 0.0, Tiers.MEDIUM],
		# High: the flagship GPUs (54-60 fps at High) and the Galaxy A56.
		["SM-S911B", "Adreno (TM) 740", 0.0, Tiers.HIGH], ["CPH2645", "Adreno (TM) 750", 0.0, Tiers.HIGH],
		["SM-S936B", "Adreno (TM) 830", 0.0, Tiers.HIGH], ["2512BPNDAG", "Adreno (TM) 840", 0.0, Tiers.HIGH],
		["SM-A566B", "Samsung Xclipse 540", 0.0, Tiers.HIGH], ["X", "Immortalis-G715 MC11", 0.0, Tiers.HIGH],
		# No GPU name, or one nobody knows: the weak model ids Low, then memory, else Medium (never High).
		["23108RN04Y", "", 0.0, Tiers.LOW], ["rmx3710", "", 0.0, Tiers.LOW], ["X", "", 3.6, Tiers.LOW],
		["X", "Some Future GPU", 4.0, Tiers.LOW], ["X", "Some Future GPU", 8.0, Tiers.MEDIUM], ["X", "", 0.0, Tiers.MEDIUM],
	]
	for row: Array in rows:
		var got := Tiers.for_device(row[0], row[1], "Android", row[2])
		if got != row[3]:
			problems.append("Android Auto %s / \"%s\" / %.1f GiB: %s, wanted %s" % [row[0], row[1], row[2], Tiers.NAMES[got], Tiers.NAMES[row[3]]])
	# A Mali's model is read whole, and the MC/MP count apart from it.
	for row: Array in [["Mali-G615 MC2", "g615", 2], ["Mali-G61", "g61", 0], ["mali g52 mp2", "g52", 2], ["Adreno (TM) 642L", "642", 0]]:
		var id := Tiers.gpu_id(row[0])
		if id["model"] != row[1] or int(id["cores"]) != row[2]:
			problems.append("gpu_id \"%s\": %s, wanted model %s cores %d" % [row[0], id, row[1], row[2]])
	# Android safety 2026-12-22: the memory through android.system.Os, and nothing made up without it.
	for row: Array in [[1907348, 4096, 1907348 * 4096], [-1, 4096, 0], [null, null, 0]]:
		var got := Tiers.sysconf_bytes(FakeOs.new(row[0], row[1]))
		if got != row[2]:
			problems.append("sysconf %s pages of %s: %d bytes, wanted %d" % [row[0], row[1], got, row[2]])
	if Tiers.sysconf_bytes(null) != 0 or Tiers.ram_gib() <= 0.0:
		problems.append("ram_gib: no class must be 0, and this machine's own memory must be known")
	# Off Android (a desktop run, the checks, --model=) the old rules stand, and iOS by its model id.
	if Tiers.for_device("iPhone17,2", "Apple A18 Pro GPU", "iOS") != Tiers.ULTRA or Tiers.for_device("iPhone12,1", "Apple A13 GPU", "iOS") != Tiers.HIGH:
		problems.append("iOS Auto changed with the Android rules")
	print("android: %d phones and spellings, Auto never High on a GPU it doesn't know" % rows.size())


## Mac step 1: the iPhone app on a Mac (mac_mode.gd detect, tiers.gd's `mac` rules).
func _check_mac() -> void:
	for row: Array in [
			["iOS", "arm64", "Apple M4 Pro", true], ["iOS", "MacBookPro18,3", "", true], ["iOS", "x86_64", "", true],
			["iOS", "iPhone17,2", "Apple A18 Pro GPU", false], ["iOS", "iPad16,3", "Apple M4", false],
			# Mac review 2026-12-20: what F's M4 Pro really sent (iPad8,6) with Godot's Metal name, an
			# A12X iPad Pro with that same id, M-chip iPads (iPad13,4 the first) with the suffix.
			["iOS", "iPad8,6", "Apple M4 Pro (Apple9)", true], ["iOS", "iPad8,6", "Apple A12X GPU (Apple5)", false],
			["iOS", "iPad13,4", "Apple M1 (Apple7)", false], ["iOS", "iPad14,5", "Apple M2 (Apple8)", false],
			["iOS", "iPhone14,7", "Apple M1 (Apple7)", true], ["iOS", "iPad99,1", "", true],
			["iOS", "iPhone17,2", "Apple A18 Pro GPU (Apple9)", false],
			["macOS", "MacBookPro18,3", "Apple M4 Pro", false], ["Android", "A063", "Adreno (TM) 642L", false]]:
		if MacMode.detect(row[0], row[1], row[2]) != row[3]:
			problems.append("mac detect %s / %s / %s: wanted %s" % row)
	Tiers.mac = true
	for pair: Array in [["Apple M4 Pro", Tiers.ULTRA], ["Apple M2", Tiers.HIGH], ["Apple M1", Tiers.HIGH],
			["Apple M3", Tiers.ULTRA], ["Apple M2 Max", Tiers.ULTRA], ["Apple M1 (Apple7)", Tiers.HIGH],
			["Apple M2 (Apple8)", Tiers.HIGH], ["Apple M2 Pro (Apple8)", Tiers.ULTRA], ["Apple M4 Pro (Apple9)", Tiers.ULTRA]]:
		if Tiers.for_device("arm64", pair[0]) != pair[1]:
			problems.append("mac Auto on %s: %s, wanted %s" % [pair[0], Tiers.NAMES[Tiers.for_device("arm64", pair[0])], Tiers.NAMES[pair[1]]])
	# A 14" MacBook full screen, a 16", a 4K screen, a phone-sized window.
	var want := {Vector2i(3024, 1964): [3, 3, 2, 2, 1], Vector2i(3456, 2234): [3, 3, 2, 2, 1],
			Vector2i(3840, 2160): [4, 4, 3, 3, 1], Vector2i(1704, 786): [2, 2, 1, 1, 1]}
	for screen: Vector2i in want:
		for q in Tiers.QUALITY.size():
			var k := Tiers.image_scale(Vector2(screen), 480.0, q)
			if k != want[screen][q]:
				problems.append("mac %dx%d %s: x%d, wanted x%d" % [screen.x, screen.y, Tiers.NAMES[q], k, want[screen][q]])
			if q < Tiers.EXPERIMENTAL and floorf(screen.x / float(k)) * floorf(screen.y / float(k)) > Tiers.MAC_BUDGET * 1e6:
				problems.append("mac %dx%d %s: over the Mac's budget" % [screen.x, screen.y, Tiers.NAMES[q]])
	for q in Tiers.QUALITY.size():
		var msaa := int(Tiers.extra(q, "msaa"))
		if msaa != (Viewport.MSAA_4X if q >= Tiers.HIGH else Viewport.MSAA_DISABLED):
			problems.append("mac %s: msaa %d" % [Tiers.NAMES[q], msaa])
	Tiers.overrides = {"msaa": Viewport.MSAA_DISABLED, "scale": 1}
	if int(Tiers.extra(Tiers.ULTRA, "msaa")) != Viewport.MSAA_DISABLED or Tiers.image_scale(Vector2(3024, 1964), 480.0, Tiers.ULTRA) != 1:
		problems.append("mac: --gfx= overrides no longer win")
	Tiers.overrides = {}
	Tiers.mac = false
	# The phone's rules (perf thread 2026-11-20: Ultra has MSAA 4x on a phone too; High none).
	if Tiers.image_scale(Vector2(3024, 1964), 480.0, Tiers.ULTRA) != 4 or int(Tiers.extra(Tiers.HIGH, "msaa")) != Viewport.MSAA_DISABLED:
		problems.append("mac off: the phone's rules did not come back")
	# The keys that hide the touch pads, the presses that bring them back.
	for row: Array in [[KEY_W, true], [KEY_M, true], [KEY_LEFT, true], [KEY_SPACE, true], [KEY_ESCAPE, false],
			[KEY_BACK, false], [KEY_VOLUMEUP, false], [KEY_SHIFT, false]]:
		var e := InputEventKey.new()
		e.physical_keycode = row[0]
		e.pressed = true
		if MacMode.is_play_key(e) != row[1]:
			problems.append("mac: key %s hides the pads: wanted %s" % [OS.get_keycode_string(row[0]), row[1]])
		e.echo = true
		if MacMode.is_play_key(e):
			problems.append("mac: a repeat counted as a key press")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	var wheel := InputEventMouseButton.new()
	wheel.pressed = true
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	if not MacMode.is_touch(touch) or not MacMode.is_touch(click) or MacMode.is_touch(wheel):
		problems.append("mac: a touch or click brings the pads back, the wheel doesn't")
	print("mac: detection, Auto, x2 inside %.0f MP with MSAA 4x, overrides, keys and touches checked" % Tiers.MAC_BUDGET)


func _check_glass_mode() -> void:
	var setting: Dictionary = ProjectSettings.get_setting("shader_globals/glass_mode", {})
	if setting.get("type") != "int" or setting.get("value") != 0:
		problems.append("glass_mode must default to integer zero")
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var set_quality := main_src.get_slice("func _set_quality(", 1).get_slice("\nfunc ", 0)
	if not set_quality.contains('global_shader_parameter_set("glass_mode", Tiers.glass_mode(quality))'):
		problems.append("main.gd must write glass_mode from the resolved tier")
	var forced := GpuQuirks.forced
	var old_overrides := Tiers.overrides
	Tiers.overrides = {}
	GpuQuirks.forced = false
	var expected := [0, 1, 2, 2, 2]
	for quality in expected.size():
		var want: int = 0 if GpuQuirks.lite() else expected[quality]
		if Tiers.glass_mode(quality) != want:
			problems.append("wrong glass_mode at %s" % Tiers.NAMES[quality])
	Tiers.overrides = {"glass_mode": 2}
	if Tiers.glass_mode(Tiers.LOW) != 0:
		problems.append("an override enabled profile glass at Low")
	if not GpuQuirks.lite():
		for quality in [Tiers.HIGH, Tiers.MEDIUM, Tiers.LOW, Tiers.MEDIUM, Tiers.HIGH]:
			var want := 0 if quality == Tiers.LOW else 2
			if Tiers.glass_mode(quality) != want:
				problems.append("glass_mode did not follow a change to %s with an override" % Tiers.NAMES[quality])
	GpuQuirks.forced = true
	for quality in expected.size():
		if Tiers.glass_mode(quality) != 0:
			problems.append("lite enabled profile glass at %s" % Tiers.NAMES[quality])
	GpuQuirks.forced = forced
	Tiers.overrides = old_overrides
## Stands in for android.system.Os.
class FakeOs extends RefCounted:
	var pages: Variant
	var page: Variant

	func _init(n: Variant, size: Variant) -> void:
		pages = n
		page = size

	func sysconf(name: int) -> Variant:
		return pages if name == Tiers.SC_PHYS_PAGES else page


## The RenderingServer setters that, in Godot 4.7.2, throw away every scene shader's pipelines on
## each call, the same value or not (renderer_scene_render_rd.cpp: they end in
## `_update_shader_quality_settings`; decals, projectors and bicubic lightmaps skip equal values, the
## rest don't). Only tiers.gd may call them, through a setter that skips an unchanged value.
const CLEARING_SETTERS := ["directional_soft_shadow_filter_set_quality", "positional_soft_shadow_filter_set_quality",
		"material_set_use_debanding", "decals_set_filter", "light_projectors_set_filter", "lightmaps_set_bicubic_filter"]


## Launch time PR 1 (2026-12-20, docs/changes/2026-12-20-keep-warmed-pipelines.md): applying a
## level again, at any level, Mac or phone, with or without --gfx= overrides, never makes a
## pipeline-clearing call; a level change makes one only when the sun's filter really changes; the
## project's own filter is never set again; the 3D view gets the level's MSAA.
func _check_render_extras() -> void:
	# The built pipelines reach the disk while the game runs: a phone's app is killed, it never quits
	# (load_yield.gd `kept_bytes`; the engine's own 3 MB kept none on the A56).
	var chunk := float(ProjectSettings.get_setting_with_override("rendering/rendering_device/pipeline_cache/save_chunk_size_mb"))
	if not bool(ProjectSettings.get_setting_with_override("rendering/rendering_device/pipeline_cache/enable")) or chunk > 0.5:
		problems.append("pipelines: saved every %.2f MB (want 0.5 or less, and the cache on): each launch builds them again" % chunk)
	var view := SubViewport.new()
	var own := view.anisotropic_filtering_level
	var applied := 0
	Tiers._soft_now = -1
	var start := int(ProjectSettings.get_setting_with_override(Tiers.SOFT_SETTING))
	if Tiers.set_soft_filter(start):
		problems.append("render extras: the project's own sun filter %d was set again at start-up" % start)
	for mac: bool in [false, true]:
		Tiers.mac = mac
		for flag: String in ["", "pcf=on", "soft=2", "msaa=2,aniso=16"]:
			Tiers.overrides = Tiers.parse_overrides(flag)
			for q: int in Tiers.QUALITY.size():
				Tiers.apply_render_extras(view, q, own)
				if Tiers.apply_render_extras(view, q, own):
					problems.append("render extras: %s again (mac %s, --gfx=%s) cleared the pipelines" % [Tiers.NAMES[q], mac, flag])
				if int(view.msaa_3d) != int(Tiers.extra(q, "msaa")):
					problems.append("render extras: %s (mac %s, --gfx=%s) left MSAA %d, wanted %d" % [Tiers.NAMES[q], mac,
							flag, view.msaa_3d, int(Tiers.extra(q, "msaa"))])
				for to: int in Tiers.QUALITY.size():
					Tiers.apply_render_extras(view, q, own)
					var cleared: bool = Tiers.apply_render_extras(view, to, own)
					var change := int(Tiers.extra(q, "soft")) != int(Tiers.extra(to, "soft"))
					applied += int(cleared)
					if cleared != change:
						problems.append("render extras: %s to %s (mac %s, --gfx=%s) %s the pipelines" % [Tiers.NAMES[q],
								Tiers.NAMES[to], mac, flag, "cleared" if cleared else "did not reset the filter for"])
	Tiers.overrides = {}
	Tiers.mac = false
	view.free()
	if applied == 0:
		problems.append("render extras: no level change ever set the sun's filter (Ultra and Max are soft)")
	# One owner: no script calls those setters apart from tiers.gd, and main.gd leaves the 3D view's
	# MSAA to it.
	var scripts: Array[String] = []
	_gd_files("res://scripts", scripts)
	for path: String in scripts:
		if path.get_file() == "tiers.gd":
			continue
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			var code := line.strip_edges()
			if code.begins_with("#"):
				continue
			for setter: String in CLEARING_SETTERS:
				if code.contains(setter + "("):
					problems.append("render extras: %s calls %s apart from tiers.gd (it clears every pipeline)" % [path, setter])
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	if main_src.contains("sv.msaa_3d ="):
		problems.append("render extras: main.gd sets the 3D view's MSAA apart from Tiers.apply_render_extras")
	# main.gd's build applies the level's extras before the warm-up starts drawing.
	var build := main_src.get_slice("\nfunc _build_world()", 1).get_slice("\nfunc ", 0)
	var at := build.find("Tiers.apply_render_extras(sv, quality")
	var warm := build.find("_warm_under_title(")
	if scripts.size() < 10 or at < 0 or warm < 0 or at > warm:
		problems.append("render extras: main.gd _build_world does not apply the level's extras before the warm-up (%d scripts read)" % scripts.size())
	# The warm-up starts in the light the city will have (ADR-0028, 2026-12-21): the level and the hour are
	# on, and the camera placed, before the view is handed over; and its frames take a bounded share.
	var light := build.find("tod.warm(quality, flags)")
	var hand := build.find("LoadYield.warm_start(sv)")
	if light < 0 or hand < light or hand > build.find("_load_mark(0.26)"):
		problems.append("render extras: main.gd _build_world does not set the launch's light before it hands the view to the warm-up")
	_check_first_launch()
	if not main_src.contains('LoadYield.step("build%d" % (i + 1))') or LoadYield.LOOK_AFTER != "build%d" % (Main.LOAD_MARKS.size() - 1):
		problems.append("loading bar: the city is not drawn for real from the build's last but one step on (%s)" % LoadYield.LOOK_AFTER)
	for ms: int in [0, 5, 17, 40, 200, 5000]:
		var gap := LoadYield.gap_after(ms)
		if gap < LoadYield.GAP_MS or gap > LoadYield.GAP_MAX_MS or (ms * LoadYield.WORK_SHARE < LoadYield.GAP_MAX_MS and gap < ms * LoadYield.WORK_SHARE):
			problems.append("loading bar: %d ms of work after a frame of %d ms" % [gap, ms])
	print("render extras: no pipeline-clearing call on a level applied twice (%d levels x 4 override sets, phone and Mac), %d genuine filter changes, one owner in %d scripts, applied before the warm-up" % [
			Tiers.QUALITY.size(), applied, scripts.size()])


## The empty warm-up view (load_yield.gd `_away`, 2026-12-23) is for a launch with no saved pipelines
## only: with them kept it cost the Samsung A56 5.5 s a launch. It is gone once the city is looked at.
func _check_first_launch() -> void:
	if not LoadYield.first_launch("vulkan", false) or LoadYield.first_launch("vulkan", true) or LoadYield.first_launch("metal", false):
		problems.append("loading bar: the empty warm-up view is not for a launch without saved Vulkan pipelines alone")
	for first: bool in [true, false]:
		var hidden := SubViewport.new()
		LoadYield._first = first
		LoadYield.warm_start(hidden)
		if hidden.get_child_count() != (1 if first else 0) or LoadYield.warm_view != hidden:
			problems.append("loading bar: %s launch's warm-up has %d empty views" % ["the first" if first else "a later", hidden.get_child_count()])
		LoadYield.warm_look()
		if LoadYield._away != null:
			problems.append("loading bar: the warm-up still looks at nothing after warm_look")
		LoadYield.warm_view = null
		hidden.free()
	LoadYield._first = false
	# The view behind the car asks for its shaders as soon as nothing of the city is drawn yet (first launch), and
	# takes them only once they are compiled: `settle` stands between the build's last draw and `finish`.
	var main_text := FileAccess.get_file_as_string("res://scripts/main.gd")
	var early := main_text.find("eyes.prepare_beside(map")
	if early < main_text.find("LoadYield.warm_start(sv)") or early > main_text.find("LoadYield.tick(\"time of day\")"):
		problems.append("loading bar: a first launch does not ask for the shaders behind the car beside the build")
	var settle := main_text.find("LoadYield.settle()")
	if settle < main_text.find("eyes.prepare_cabin(cam") or settle > main_text.find("LoadYield.finish("):
		problems.append("loading bar: the build's end does not wait for the shaders it asked for before the view takes them")
	# What was asked for is collected after the build, whichever view the player keeps, and when the game goes.
	LoadYield._late_left = LoadYield.LATE.slice(0, 1)
	LoadYield.late_more()
	# A script is taken a frame after it is in, never in the same one (the engine's load token, TD-22).
	while ResourceLoader.load_threaded_get_status(LoadYield._late_coming[0]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		OS.delay_msec(5)
	LoadYield.late_more()
	if LoadYield._late_coming.is_empty():
		problems.append("loading bar: a script read beside the build is taken in the frame it comes in")
	for i in 2000:
		if LoadYield._late_coming.is_empty():
			break
		OS.delay_msec(5)
		LoadYield.after_build()
	if not LoadYield._late_coming.is_empty() or not LoadYield._late_in.is_empty():
		problems.append("loading bar: a script read beside the build is still held after it")
	LoadYield._settling = 2
	LoadYield._settle_from = Time.get_ticks_msec()
	LoadYield._settlers.append(WorkerThreadPool.add_task(LoadYield._settle_one))
	var held_back := not LoadYield.settled()
	LoadYield.let_go()
	if not held_back or not LoadYield._settlers.is_empty() or Time.get_ticks_msec() - LoadYield._settle_from > 2000:
		problems.append("loading bar: the wait for the shaders does not hold, or outlives the game")
	_shader_deadline()
	# A copy of every kind of thing is drawn before the drive: a hidden one too, a second of a kind not again.
	var things := Node3D.new()
	var plain := PlaneMesh.new()
	var arrays := plain.get_mesh_arrays()
	arrays[Mesh.ARRAY_TEX_UV] = null
	var bare := ArrayMesh.new()
	bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var full := ArrayMesh.new()
	full.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plain.get_mesh_arrays())
	var poster: Shader = load("res://shaders/poster.gdshader")
	for mesh: Mesh in [bare, full, full]:
		var one := MeshInstance3D.new()
		one.mesh = mesh
		one.material_override = ShaderMaterial.new()
		(one.material_override as ShaderMaterial).shader = poster
		one.visible = mesh == bare
		things.add_child(one)
	for coloured: bool in [false, true, true]:
		var many := MultiMeshInstance3D.new()
		many.multimesh = MultiMesh.new()
		many.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		many.multimesh.use_colors = coloured
		many.multimesh.mesh = full
		many.material_override = (things.get_child(0) as MeshInstance3D).material_override
		things.add_child(many)
	var copies := LoadYield.kinds_in(things)
	if copies.size() != 4:
		problems.append("loading bar: %d kinds of things are drawn before the drive, not the 4 there are" % copies.size())
	for copy in copies:
		if not copy.visible or copy.material_override == null:
			problems.append("loading bar: a kind's copy is hidden or has lost its material")
		copy.free()
	things.free()
	var kinds_at := main_text.find("LoadYield.draw_kinds(sv")
	if kinds_at < main_text.find("eyes.prepare_cabin(cam") or kinds_at > settle:
		problems.append("loading bar: the kinds are not drawn between the build's last step and the wait for their shaders")
	_check_late_scripts(main_text)
	# A saved pipelines file with bytes its header doesn't count is no file to the engine: it counts as none.
	# Mending puts the last whole save back; without one it cuts the file, or drops it when most is missing
	# (the A56, 2026-12-25). A whole, a half-written and a strange file stay. The note for the next start is
	# there exactly while the file is one the engine takes.
	var dir := "user://check_tiers_pipes"
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join("pipelines.cache")
	var good := path + LoadYield.GOOD_COPY
	# [mark, length told, bytes more or less than told, driver, whole save kept before (0 none), counted before, after]
	for row: Array in [[869, 100, 0, 1, 0, 148, 148], [869, 100, 37, 1, 0, 0, 148], [869, 100, 900, 1, 0, 0, 0],
			[869, 100, 900, 1, 700, 0, 748], [869, 100, 37, 1, 50, 0, 148], [869, 100, 900, 2, 700, 0, 0],
			[869, 100, -60, 1, 0, 0, 0], [7, 100, 37, 1, 0, 185, 185]]:
		DirAccess.remove_absolute(good)
		if row[4] > 0:
			_save_pipes(path, 869, row[4], 0, 1)
			LoadYield.look_over(dir)
			if FileAccess.get_size(good) != LoadYield.PIPES_HEADER + int(row[4]):
				problems.append("loading bar: a whole save of the pipelines is not copied")
		_save_pipes(path, row[0], row[1], row[2], row[3])
		var before := LoadYield.kept_bytes(dir)
		LoadYield.look_over(dir)
		var after := LoadYield.kept_bytes(dir)
		if before != row[5] or after != row[6]:
			problems.append("loading bar: a saved pipelines file %s counts %d bytes, %d once mended" % [row, before, after])
		if LoadYield.noted(dir) != (after > 0):
			problems.append("loading bar: a saved pipelines file %s leaves %s for the next start" % [row, "a note" if LoadYield.noted(dir) else "no note"])
	# A save cut short by a kill: too short for its header long after, so the whole one comes back. The copy
	# of a file that is not whole is refused, and leaves the good one as it was.
	_save_pipes(path, 869, 700, 0, 1)
	LoadYield.look_over(dir)
	_save_pipes(path, 869, 700, -300, 1)
	if LoadYield._copy(path, good) == OK or FileAccess.get_size(good) != LoadYield.PIPES_HEADER + 700:
		problems.append("loading bar: half a pipelines file replaces the whole copy")
	OS.delay_msec((LoadYield.SETTLED_S + 1) * 1000)
	LoadYield.look_over(dir)
	if LoadYield.kept_bytes(dir) != LoadYield.PIPES_HEADER + 700:
		problems.append("loading bar: a pipelines file never finished is not put right")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(good)
	LoadYield.look_over(dir)
	if LoadYield.noted(dir):
		problems.append("loading bar: the note outlives the saved pipelines")
	for f: String in DirAccess.get_files_at(dir):
		problems.append("loading bar: the look at the saved pipelines leaves %s behind" % f)
	DirAccess.remove_absolute(dir)
	if not LoadYield.turned_away(49, 900) or not LoadYield.turned_away(49, -60) or LoadYield.turned_away(49, 0) or LoadYield.turned_away(-3, 900):
		problems.append("loading bar: a pipelines file the engine turned away at this start is not told from one written since")
	if not LoadYield._save_owed:
		problems.append("loading bar: a short save of the pipelines owes no whole one")
	LoadYield._save_owed = false
	if not LoadYield.save_now(true, LoadYield.QUIET_LOOKS, 0) or LoadYield.save_now(false, 99, 0) \
			or LoadYield.save_now(true, LoadYield.QUIET_LOOKS - 1, 0) or LoadYield.save_now(true, 99, LoadYield.SAVES_MAX):
		problems.append("loading bar: the engine is asked to save its pipelines at the wrong time")
	if not ProjectSettings.has_setting(LoadYield.SAVE_SIZE):
		problems.append("loading bar: no project setting %s" % LoadYield.SAVE_SIZE)
	var src := FileAccess.get_file_as_string("res://scripts/load_yield.gd")
	# The drive's first block of graphics memory is asked for under the bar, and a piece of it stays: an empty block
	# goes back to the driver, and the drive would stop for it again. No driver here to ask.
	if not main_text.contains("LoadYield.finish(not flags.no_room)") or not src.contains("_room = held.pop_back()"):
		problems.append("loading bar: the drive's first graphics memory is not asked for, and kept, under the bar")
	if src.contains("READ_WRITE") or src.count("_keep_looking()") != 2 or not src.contains("not _looking:"):
		problems.append("loading bar: the engine's file is changed in place, or a second build starts a second chain of looks")
	if src.contains("rd.free_rid(") or not src.contains("call_on_render_thread(rd.free_rid"):
		problems.append("loading bar: the save's shader is freed off the render thread, which the engine refuses")
	if src.count("get_setting(SAVE_SIZE)") != 1 or src.find("get_setting(SAVE_SIZE)") < src.find("static func begin()"):
		problems.append("loading bar: the size the engine saves its pipelines at is read during a save, so two at once can leave it at nothing")
	if src.find("if save_now(") > src.find("elif _changed(PIPES_DIR)") or not src.contains("add_child.call_deferred(Watch.new())"):
		problems.append("loading bar: a player who leaves soon after the first launch loses its last shaders")
	if not src.contains("first_launch(driver, noted() and not away)"):
		problems.append("loading bar: a first launch is not told by the note and the turned-away file")


func _save_pipes(path: String, mark: int, told: int, more: int, driver: int) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_32(mark)
	file.store_32(told)
	file.store_64(0)
	file.store_32(driver)
	file.store_buffer(_zeros(LoadYield.PIPES_HEADER - 20 + told + more))
	file.close()


## A queued worker can outlive the deadline on a slow phone. Hold a real task there without waiting 20 seconds.
func _shader_deadline() -> void:
	var hold := Semaphore.new()
	LoadYield._settling = 1
	LoadYield._settle_from = Time.get_ticks_msec() - LoadYield.SETTLE_MOST_MS - 1
	var task := WorkerThreadPool.add_task(hold.wait)
	LoadYield._settlers.append(task)
	var pending := not LoadYield.settled()
	hold.post()
	var until := Time.get_ticks_msec() + 2000
	while not WorkerThreadPool.is_task_completed(task) and Time.get_ticks_msec() < until:
		OS.delay_msec(1)
	var ready := LoadYield.settled() and LoadYield._settlers.is_empty()
	LoadYield.let_go()
	if not pending:
		problems.append("loading bar: shader readiness opens past the deadline with a worker still pending")
	if not ready:
		problems.append("loading bar: shader readiness does not open and collect the worker after completion")
	if pending and ready:
		print("loading bar: shader readiness holds past the deadline until the last worker completes")


## Scan main.gd's load calls, including named script paths, so a new startup load needs a LATE entry
## or an explicit reason it is outside the queue.
func _check_late_scripts(main_text: String) -> void:
	var exceptions := {
		"hud": "already requested with the map files in _start_preloads",
		"dev_harness": "test flags only",
		"collider_view": "--colliders only",
		"debug_roads": "--debug-roads only",
		"club": "loaded on first entry, only entered during the build with a test flag",
		"lounge": "loaded on first entry, only entered during the build with a test flag",
	}
	# _build_places calls jarmark_rides.gd, which loads the kit; road_life.gd's setup loads the other two.
	var indirect := {"landmarks/jarmark": true, "roof_cargo": true, "kamikaze_taxi": true}
	var path_const := RegEx.create_from_string('(?m)^const ([A-Z_0-9]+)\\s*:?=\\s*"res://scripts/([\\w/]+)\\.gd"')
	var script_call := RegEx.create_from_string('#[^\\n]*|\\b(preload|load)\\s*\\(\\s*(?:"res://scripts/([\\w/]+)\\.gd"|([A-Z_0-9]+))\\s*\\)|\\b(extends)\\s+"res://scripts/([\\w/]+)\\.gd"')
	var loaded := _script_calls(main_text, path_const, script_call, true)
	var startup := {"main": true}
	var todo: Array[String] = ["main"]
	while not todo.is_empty():
		var source := FileAccess.get_file_as_string("res://scripts/%s.gd" % todo.pop_back())
		for name: String in _script_calls(source, path_const, script_call, false):
			if not startup.has(name):
				startup[name] = true
				todo.append(name)
	for name: String in loaded:
		if name not in LoadYield.LATE and not startup.has(name) and not exceptions.has(name):
			problems.append("loading bar: main.gd loads %s but it is missing from LoadYield.LATE" % name)
	for hit: RegExMatch in RegEx.create_from_string('LoadYield\\.tick\\("[^"]*", "([^"]*)"\\)').search_all(main_text):
		if hit.get_string(1) not in LoadYield.LATE:
			problems.append("loading bar: main.gd waits for %s, which is not in LoadYield.LATE, so it doesn't wait" % hit.get_string(1))
	for late: String in LoadYield.LATE:
		var path := "res://scripts/%s.gd" % late
		if startup.has(late):
			problems.append("loading bar: main.gd already reaches %s at startup, but LoadYield.LATE requests it again" % path)
		if not ResourceLoader.exists(path):
			problems.append("loading bar: %s is to be read beside the build and is not there" % path)
		elif not loaded.has(late) and not indirect.has(late):
			problems.append("loading bar: main.gd does not load %s any more" % path)


## Runtime loads are used by the build. Preloads and script bases are needed as a script is read.
func _script_calls(source: String, path_const: RegEx, script_call: RegEx, runtime: bool) -> Dictionary:
	var paths := {}
	for hit: RegExMatch in path_const.search_all(source):
		paths[hit.get_string(1)] = hit.get_string(2)
	var found := {}
	for hit: RegExMatch in script_call.search_all(source):
		if runtime != (hit.get_string(1) == "load"):
			continue
		var name := hit.get_string(2)
		if name.is_empty():
			name = hit.get_string(5) if hit.get_string(4) == "extends" else paths.get(hit.get_string(3), "")
		if not name.is_empty():
			found[name] = true
	return found


func _zeros(n: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(n)
	return out


## Blocks is Low underneath and reduces its rendering budgets. Its outline is
## a style setting, and is checked with the other view defaults above.
func _check_blocks() -> void:
	var old_platform := Tiers.blocks_platform_override
	Tiers.blocks_platform_override = "Android"
	var weak := ["Adreno (TM) 505", "Adreno (TM) 610", "Adreno (TM) 619", "Mali-T830", "Mali-G52 MC2", "PowerVR Rogue GE8320"]
	var strong := ["Adreno (TM) 620", "Adreno (TM) 642L", "Adreno (TM) 740", "Mali-G57 MC2", "Mali-G68", "Apple A13 GPU", "", "GenericDevice"]
	for gpu: String in weak + strong:
		if Tiers.wants_blocks(Tiers.AUTO, Tiers.LOW, gpu, false) != (gpu in weak):
			problems.append("blocks: Auto at Low on '%s' should%s draw blocks" % [gpu, "" if gpu in weak else " not"])
		if Tiers.wants_blocks(Tiers.LOW, Tiers.LOW, gpu, true):
			problems.append("blocks: Low picked by hand on '%s' draws blocks" % gpu)
		if not Tiers.wants_blocks(Tiers.BLOCKS, Tiers.HIGH, gpu, false):
			problems.append("blocks: picked by hand on '%s', not drawn" % gpu)
	if not Tiers.wants_blocks(Tiers.AUTO, Tiers.LOW, strong[1], true) or Tiers.wants_blocks(Tiers.AUTO, Tiers.MEDIUM, strong[1], true):
		problems.append("blocks: a phone that struggled at Low gets them at Low only")
	if Tiers.parse("blocks") != Tiers.BLOCKS or Tiers.parse("5") == Tiers.BLOCKS:
		problems.append("blocks: --quality= takes them by name only")
	var low := {}
	for k: String in Tiers.BLOCKS_ROW:
		low[k] = Tiers.value(Tiers.LOW, k)
	var people := Tiers.people(Tiers.LOW)
	Tiers.blocks = true
	for k: String in low:
		if k != "lens_outline" and low[k] != null and float(Tiers.value(Tiers.LOW, k)) > float(low[k]):
			problems.append("blocks: %s is %s, Low has %s" % [k, Tiers.value(Tiers.LOW, k), low[k]])
	if Tiers.drawn(Tiers.BLOCKS, Tiers.HIGH) != Tiers.LOW or Tiers.people(Tiers.LOW) >= people or Tiers.name_of(Tiers.LOW) != "Blocks":
		problems.append("blocks: not Low with less on it")
	Tiers.blocks = false
	var buf := PackedFloat32Array()
	buf.resize(16 * 8)
	var order := PackedInt32Array()
	for alive: Array in [[1, 4, 6], [1, 6], [1, 6, 7], [0, 1, 6, 7], [1], []]:
		for row in 8:
			for i in 16:
				buf[row * 16 + i] = row * 100.0 + i + 1.0 if row in alive else 0.0
		var before := order.duplicate()
		var sent := InstanceBuffers.living(buf, order)
		if sent.size() != buf.size() or order.size() - order.count(-1) != alive.size() or (not order.is_empty() and order[-1] < 0):
			problems.append("living rows: %d drawn of %d" % [order.size(), alive.size()])
		for at in order.size():
			var row := order[at]
			if row < 0:
				if sent.slice(at * 16, at * 16 + 16).count(0.0) != 16:
					problems.append("living rows: the hole at %d draws something" % at)
			elif row not in alive or sent.slice(at * 16, at * 16 + 16) != buf.slice(row * 16, row * 16 + 16):
				problems.append("living rows: place %d holds the wrong row" % at)
			if at < before.size() and before[at] in alive and before[at] != order[at]:
				problems.append("living rows: row %d lost its place while it lived" % before[at])
		if alive == [1, 6, 7] and order != PackedInt32Array([1, 7, 6]):
			problems.append("living rows: a new row did not fill the hole (%s)" % order)
	print("blocks: %d chips, Low underneath, only living rows drawn" % (weak.size() + strong.size()))
	Tiers.blocks_platform_override = old_platform


## The real session verdict only needs the settings and the drawn level.
class LowSession extends RefCounted:
	var settings := Main.Settings.new()
	var quality := Tiers.LOW


func _check_blocks_platforms() -> void:
	const PATH := "user://check_tiers_blocks.cfg"
	var cfg := ConfigFile.new()
	cfg.set_value("world", "quality", Tiers.LOW)
	cfg.set_value("world", "blocks", true)
	if cfg.save(PATH) != OK:
		problems.append("blocks: cannot write saved quality fixture")
		return
	var old_platform := Tiers.blocks_platform_override
	var old_mac := Tiers.mac
	Tiers.mac = false
	for platform: String in ["iOS", "Android", "Linux"]:
		Tiers.blocks_platform_override = platform
		var available := platform != "iOS"
		var choice := Tiers.BLOCKS if available else Tiers.LOW
		if Tiers.blocks_available() != available or Tiers.clamp_choice(Tiers.BLOCKS) != choice \
				or Tiers.wants_blocks(Tiers.BLOCKS, Tiers.HIGH, "", false) != available \
				or Tiers.wants_blocks(Tiers.AUTO, Tiers.LOW, "Adreno (TM) 505", false) != available \
				or Tiers.wants_blocks(Tiers.AUTO, Tiers.LOW, "", true) != available:
			problems.append("blocks: manual, weak GPU or earned choice on " + platform)
		Tiers.blocks = true
		if Tiers.drawn(Tiers.BLOCKS, Tiers.HIGH) != Tiers.LOW \
				or Tiers.drawn(Tiers.AUTO, Tiers.HIGH) != (Tiers.LOW if available else Tiers.HIGH):
			problems.append("blocks: drawn level on " + platform)
		Tiers.blocks = false
		var main := Main.new()
		main.flags.m = main
		main.flags.parse_with(PackedStringArray(["--nosave", "--quality=blocks"]))
		main._load_settings()
		if main.quality_choice != choice or main.quality != Tiers.LOW or Tiers.blocks != available or Tiers.parse("potato") != choice:
			problems.append("blocks: quality flag on " + platform)
		main.wet_streaks.free()
		main.free()
		Tiers.blocks = false
		var session := LowSession.new()
		session.settings.path = PATH
		session.settings.load_file()
		var panel := SettingsPanel.new()
		var body := Control.new()
		panel.add_child(body)
		panel._advanced_page(body)
		var buttons: Array = panel._groups["quality"]
		var slot := int(session.settings.player_defaults()["quality"])
		if session.settings.quality != choice or slot < 0 or slot >= buttons.size():
			problems.append("blocks: saved choice does not fit the settings row on " + platform)
		if (buttons.size() > Tiers.BLOCKS + 1) != available:
			problems.append("blocks: settings row on " + platform)
		panel.free()
		session.settings.persistent = false
		var keep := Main.QualityKeep.new()
		keep._auto_start_level = Tiers.LOW
		keep._auto_s = Main.QualityKeep.AUTO_TALLY
		keep._auto_heavy = keep._auto_s
		keep._auto_floor = keep._auto_s
		keep._auto_verdict(session)
		if (session.settings.auto_blocks > 0) != available:
			problems.append("blocks: a struggle at Low earned the wrong level on " + platform)
	Tiers.mac = old_mac
	Tiers.blocks_platform_override = old_platform
	DirAccess.remove_absolute(PATH)
	_check_blocks_export_filters()


func _check_blocks_export_filters() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("res://export_presets.cfg") != OK:
		problems.append("blocks: cannot read export presets")
		return
	var platforms: Array[String] = []
	for section in cfg.get_sections():
		var platform := str(cfg.get_value(section, "platform", ""))
		if platform not in ["iOS", "Android", "Linux"]:
			continue
		platforms.append(platform)
		var filters := str(cfg.get_value(section, "exclude_filter", "")).split(",", false)
		for path: String in ["map/sectors/s_-1_2/12b.res", "map/sectors/s_-1_2/12.res"]:
			var excluded := false
			for filter in filters:
				# Godot 4.8 applies matchn to the full path both with and without res://.
				var glob := filter.strip_edges()
				if path.matchn(glob) or ("res://" + path).matchn(glob):
					excluded = true
			if excluded != (platform == "iOS" and path.ends_with("b.res")):
				problems.append("blocks: %s export filter for %s" % [platform, path])
	if "iOS" not in platforms or "Android" not in platforms:
		problems.append("blocks: missing iOS or Android export preset")


## What makes a house of blocks look built (F's critique, 2026-12-25): a house along the centre's streets keeps flat walls,
## one colour a wall kind though its mesh has several shades, and no windows on the steps of a pitched
## roof; the shaders' grid is the converter's; the saved form gives the same mesh.
func _check_block_houses() -> void:
	var inc := FileAccess.get_file_as_string("res://shaders/blocks/blocks.gdshaderinc")
	var at := inc.find("const vec2 GRID = vec2(")
	var pair := inc.substr(at + 23, inc.find(")", at) - at - 23).split(",")
	if at < 0 or pair.size() != 2 or not Vector2(float(pair[0]), float(pair[1])).is_equal_approx(Vector2(cos(BlockCity.TURN), sin(BlockCity.TURN))):
		problems.append("blocks: blocks.gdshaderinc GRID is not block_city.gd TURN")
	# 24 x 12 m, eaves at 10 m, ridge at 16 m, set along the grid, its walls in four near shades
	var c: Array[Vector3] = [Vector3(0, 0, 0), Vector3(24, 0, 0), Vector3(24, 0, 12), Vector3(0, 0, 12)]
	var tris: Array[Array] = []
	for i in 4:
		var a := c[i]
		var b := c[(i + 1) % 4]
		var shade := Color(0.60 + 0.02 * i, 0.50, 0.40)
		tris.append([a, b, b + Vector3(0, 10, 0), shade])
		tris.append([a, b + Vector3(0, 10, 0), a + Vector3(0, 10, 0), shade])
	var ridge: Array[Vector3] = [Vector3(0, 16, 6), Vector3(24, 16, 6)]
	var up := Vector3(0, 10, 0)
	for t: Array in [[c[0] + up, c[1] + up, ridge[1]], [c[0] + up, ridge[1], ridge[0]], [c[3] + up, c[2] + up, ridge[1]], [c[3] + up, ridge[1], ridge[0]]]:
		tris.append(t + [Color(0.7, 0.2, 0.1)])
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	for t in tris:
		for e in 3:
			pos.append(BlockCity.grid().inverse() * (t[e] as Vector3))
			col.append(t[3])
			uv.append(Vector2.ZERO)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var built := BlockCity.build(mesh)
	if built == null:
		problems.append("blocks: a plain house makes none")
		return
	var out := built.surface_get_arrays(0)
	var o_pos: PackedVector3Array = Transform3D(BlockCity.grid(), Vector3.ZERO) * (out[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	var o_nrm: PackedVector3Array = out[Mesh.ARRAY_NORMAL]
	var o_uv: PackedVector2Array = out[Mesh.ARRAY_TEX_UV]
	var o_col: PackedColorArray = out[Mesh.ARRAY_COLOR]
	var colours := {}
	var fronts := {}
	for i in o_pos.size():
		if absf(o_nrm[i].y) > 0.5:
			continue
		var kind := roundi(BlockCity.TAG - o_uv[i].x)
		if kind == BlockCity.KIND_BLANK:
			continue
		if o_uv[i].y > 9.0:
			problems.append("blocks: windows on a step of the roof, %.0f m up" % o_uv[i].y)
			break
		colours[Color(o_col[i], 1.0).to_html()] = true
		var n := BlockCity.grid() * o_nrm[i]
		if absf(n.z) > 0.5:
			fronts[snappedf(o_pos[i].z, 0.1)] = true
	if colours.size() != 1:
		problems.append("blocks: one house's walls in %d colours" % colours.size())
	if fronts.size() != 2:
		problems.append("blocks: a house along the grid has its two long walls on %d lines" % fronts.size())
	if BlockCity.unpack(BlockCity.pack(mesh)).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] != out[Mesh.ARRAY_VERTEX]:
		problems.append("blocks: the saved form is another mesh")
	print("blocks: a pitched house on the grid, %d vertices, walls flat and of one colour" % o_pos.size())


func _gd_files(dir: String, out: Array[String]) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_gd_files(dir.path_join(d), out)


## Wild boars (dziki.gd, 2026-12-20): the family's cap by level (Low 3, Medium 4, High the
## owner's default 5, Ultra and Max 7), all inside dziki.gd's DRAW_MAX of 8.
func _check_boars() -> void:
	var want := {Tiers.LOW: 3, Tiers.MEDIUM: 4, Tiers.HIGH: 5, Tiers.ULTRA: 7, Tiers.EXPERIMENTAL: 7}
	for q: int in want:
		var got := int(Tiers.value(q, "boars", 5))
		if got != want[q] or got > 8:
			problems.append("%s: boars %d, wanted %d (at most 8, dziki.gd DRAW_MAX)" % [Tiers.NAMES[q], got, want[q]])
	print("boars: family caps by level checked")
