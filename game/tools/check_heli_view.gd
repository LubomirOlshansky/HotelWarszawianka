extends SceneTree
## The helicopter high up (GAMEPLAY_PLAN 3.1, 2026-11-03): F's playtest saw the helicopter at the
## screen's top edge, flat blue past the city and towers standing on nothing from ~240 m up. This
## checks the three rules that fixed it, from the scripts alone (no map, no window):
##
##  1. Framing: at every height from the ground to Heli.MAX_HEIGHT the helicopter sits in the
##     upper-middle of the view (between FRAME_TOP and FRAME_BOTTOM of the height, from the top):
##     the camera aims `follow_camera.gd heli_aim_share` of the height down from it, the view is
##     its own zoom (follow_camera.gd HELI_START) + `heli_widen`, and at the camera's 30° pitch a height h shows as
##     h · cos 30° on screen.
##  2. The view's widening never passes main.gd HELI_WIDEN_MAX, and the aim's share only falls
##     with height (no jump).
##  3. The height cap (heli.gd `ceiling_at`): OPEN_CEILING over low roofs, the tallest roof
##     near plus ROOF_CLEAR by a tower, never over MAX_HEIGHT.
##
## Prints `check_heli_view: OK` and exits 0, else the problems and 1. Under a second.
##   godot --headless --path game --script res://tools/check_heli_view.gd

const Main := preload("res://scripts/main.gd")
const Heli := preload("res://scripts/heli.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const PITCH := 30.0
const FRAME_TOP := 0.3
const FRAME_BOTTOM := 0.5


func _init() -> void:
	var problems: Array[String] = []
	var game := Main.new()
	game.flying = true
	game.fcam.request(FollowCamera.VIEW_HIGH, false, "")
	if game.eyes.owner(game, Vector3.ZERO, Vector4.ZERO, -30.0, -30.0, 0.0, 0.016) != "vehicle":
		problems.append("takeoff during a view change must grant the helicopter the picture")
	game.free()
	var base: float = FollowCamera.HELI_START
	# Build 20 (B20-13 with Astra's warning): the helicopter's view is its own, not the car's zoom ×
	# 1.79, so the 40 m car start doesn't fly a 71 m view; its zoom steps are its own too.
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	if not main_src.contains("fcam.heli_view + heli_widen") or main_src.contains("base_size * HELI"):
		problems.append("main.gd's helicopter view still follows the car's zoom")
	if not FollowCamera.HELI_VIEWS.has(FollowCamera.HELI_START):
		problems.append("HELI_START is not one of HELI_VIEWS")
	for v: float in FollowCamera.HELI_VIEWS:
		if v < 1.3 * FollowCamera.DEFAULT_SIZE * 0.85:
			problems.append("a %.0f m helicopter view shows less city than the old closest" % v)
	var last_share := 1.0
	var h := 0.0
	# Every zoom step (F 2026-12-20: the − / + buttons fly too), not only the start.
	for view: float in FollowCamera.HELI_VIEWS:
		var hv := 0.0
		while hv <= Heli.MAX_HEIGHT:
			var ft := 0.5 - FollowCamera.heli_aim_share(hv) * hv * cos(deg_to_rad(PITCH)) / (view + Main.heli_widen(hv))
			if ft < FRAME_TOP or ft > FRAME_BOTTOM:
				problems.append("at %.0f m in the %.0f m view the helicopter sits %.0f %% from the top" % [hv, view, ft * 100.0])
			hv += 5.0
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	if hud_src.contains("zb.visible = not flying"):
		problems.append("hud.gd hides the zoom buttons in flight (F 2026-12-20: a pinch alone was the only zoom)")
	while h <= Heli.MAX_HEIGHT:
		var share: float = FollowCamera.heli_aim_share(h)
		var widen: float = Main.heli_widen(h)
		if share > last_share + 1e-6:
			problems.append("aim share rises at %.0f m (%.3f after %.3f)" % [h, share, last_share])
		last_share = share
		if widen > Main.HELI_WIDEN_MAX + 1e-3:
			problems.append("view widens %.0f m at %.0f m (cap %.0f)" % [widen, h, Main.HELI_WIDEN_MAX])
		var size := base + widen
		var from_top := 0.5 - share * h * cos(deg_to_rad(PITCH)) / size
		if from_top < FRAME_TOP or from_top > FRAME_BOTTOM:
			problems.append("at %.0f m the helicopter sits %.0f %% from the top" % [h, from_top * 100.0])
		h += 5.0

	var heli = Heli.new()
	var cases := [
		[30.0, Heli.OPEN_CEILING],        # low roofs: the open cap
		[225.0, 225.0 + Heli.ROOF_CLEAR],  # the Palace's spire
		[320.0, Heli.MAX_HEIGHT],          # past MAX_HEIGHT - ROOF_CLEAR: MAX_HEIGHT
	]
	for c: Array in cases:
		var roof: float = c[0]
		heli.tallest_near = func(_x: float, _z: float, _r: float) -> float: return 10.0 + roof
		var got: float = heli.ceiling_at(0.0, 0.0, 10.0)
		if absf(got - float(c[1])) > 1e-3:
			problems.append("ceiling by a %.0f m roof is %.0f m, want %.0f" % [roof, got, c[1]])
	heli.free()

	if problems.is_empty():
		print("check_heli_view: OK")
		quit(0)
	else:
		for p in problems:
			print("check_heli_view: ", p)
		print("check_heli_view: %d problems" % problems.size())
		quit(1)
