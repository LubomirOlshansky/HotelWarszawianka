extends RefCounted
## Resolve the picture from the camera that drew it, so a saved view and the overhead zoom
## cannot leak into the lens during a flight, tunnel cut or borrowed camera.

const Tiers := preload("res://scripts/tiers.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Weather := preload("res://scripts/weather.gd")
const LoadYield := preload("res://scripts/load_yield.gd")

enum View { CLASSIC, BEHIND, INSIDE }
enum Filter { NEAREST, LINEAR, SHARP_BILINEAR }
enum Fine { BY_ZOOM, SHOW }

const VIEWS := {
	View.CLASSIC: false,
	View.BEHIND: true,
	View.INSIDE: true,
}


class Profile:
	var view := View.CLASSIC
	var scale := 1
	var upscale := Filter.NEAREST
	var outline := 0.0
	var lens_weather := false
	var benches := 0.0
	var trees := -1.0
	var fine_visibility := Fine.BY_ZOOM
	var enhanced := false


var _profile := Profile.new()
var _projection := -1
var _resize_pending := false
var _classic_scale := 1
var _quality_line := ""
var _sharp: ShaderMaterial
var _vhs: ShaderMaterial
var _vhs_on := false
var _weather: Weather
var _closed_course := false


## Behind and Inside have distinct keys even when their tier values agree.
static func effective(mode: int) -> View:
	match mode:
		FollowCamera.VIEW_HIGH: return View.BEHIND
		FollowCamera.VIEW_CABIN: return View.INSIDE
	return View.CLASSIC


static func resolve(level: int, blocks: bool, strong: bool, mode: View, projection: int,
		screen: Vector2, lines: float, outline: float, lines_override := 0,
		choice := Tiers.AUTO, fallen_back := false) -> Profile:
	var profile := Profile.new()
	var perspective := projection == Camera3D.PROJECTION_PERSPECTIVE
	var street := perspective and bool(VIEWS[mode])
	profile.view = mode if street else View.CLASSIC
	profile.enhanced = not fallen_back and Tiers.enhanced_street(level, choice, strong, blocks)
	profile.scale = maxi(1, floori(screen.y / lines_override)) if lines_override > 0 			else Tiers.image_scale(screen, lines, level, street, profile.enhanced, blocks)
	profile.outline = outline
	profile.fine_visibility = Fine.SHOW if perspective else Fine.BY_ZOOM
	if street:
		profile.upscale = clampi(int(Tiers.value(level, "lens_upscale", 0, blocks)), Filter.NEAREST, Filter.SHARP_BILINEAR) as Filter
		profile.outline *= float(Tiers.value(level, "lens_outline", 1.0, blocks))
		profile.lens_weather = bool(Tiers.value(level, "lens_weather", false, blocks))
		profile.benches = float(Tiers.value(level, "lens_benches", 0.0, blocks))
		profile.trees = float(Tiers.value(level, "lens_trees", -1.0, blocks))
		if Tiers.android:
			profile.trees = minf(profile.trees, -1.0)  # the rich crowns cost its phones 1.5 ms and more
		if profile.trees > 0.0 and mode == View.INSIDE:
			profile.trees += 5.0
	return profile


## Perspective zoom is in the lens's field of view. Camera3D.size belongs to the return pose.
static func overhead_size(camera: Camera3D) -> float:
	return 0.0 if camera.projection == Camera3D.PROJECTION_PERSPECTIVE else camera.size


static func wide_view(zoom: float, flying: bool, was_wide: bool, limit: float) -> bool:
	return flying or zoom > (limit * 0.9 if was_wide else limit)


## Resolve against the displayed camera. The photo camera can be current in the same viewport.
func sync(m: Object, viewport: SubViewport, city: Camera3D, mode: int, switching: bool) -> void:
	_weather = m.weather
	_closed_course = m._view_lent
	if _projection < 0:
		return  # the early loading pose precedes the first style application
	var camera := viewport.get_camera_3d()
	var shown := _shown_view(camera, city, mode)
	var projection := int(camera.projection) if camera != null else Camera3D.PROJECTION_ORTHOGONAL
	if shown != _profile.view or projection != _projection or (_resize_pending and not switching):
		m._apply_style()


static func _shown_view(camera: Camera3D, city: Camera3D, mode: int) -> View:
	return effective(mode) if camera != null and camera == city \
			and camera.projection == Camera3D.PROJECTION_PERSPECTIVE else View.CLASSIC


## Reapply on a quality or image change. During a flight use its original image size even
## when the projection-sensitive parts of the profile have already switched.
func apply(m: Object, style: Dictionary) -> void:
	var camera: Camera3D = m.sv.get_camera_3d()
	_projection = int(camera.projection) if camera != null else Camera3D.PROJECTION_ORTHOGONAL
	var size: Vector2 = m.get_viewport().get_visible_rect().size
	var screen := Vector2(maxf(size.x, size.y), minf(size.x, size.y))
	var lines_override: int = m.flags.lines_override
	var mode := _shown_view(camera, m.cam, m.eyes.effective(m.fcam))
	var fallback: String = m._keep.street_fallback
	_profile = resolve(m.quality, Tiers.blocks, m._keep.strong, mode, _projection, screen, style["lines"], style["outline"],
			lines_override, m.quality_choice, not fallback.is_empty())
	_classic_scale = _profile.scale
	if mode != View.CLASSIC and lines_override <= 0:
		_classic_scale = Tiers.image_scale(screen, style["lines"], m.quality)
	var view: SubViewportContainer = m.view
	_resize_pending = view.stretch_shrink != _profile.scale and m.fcam.switching
	if not _resize_pending and view.stretch_shrink != _profile.scale:
		view.stretch_shrink = _profile.scale
		if m._stats != null:
			m._stats.discard_load_frame()
	_filter(view)
	if m.car != null:
		m.car.real_lamp = bool(Tiers.value(m.quality, "car_lamp", true))
	RenderingServer.global_shader_parameter_set("street_tone", clampf(float(Tiers.value(m.quality, "street_tone", 1.0)), 0.0, 1.0))
	if m.traffic != null:
		m.traffic.street_view = mode != View.CLASSIC
	var post: ShaderMaterial = m.post_mat
	post.set_shader_parameter("lens_weather", _profile.lens_weather)
	post.set_shader_parameter("outline_strength", _profile.outline)
	post.set_shader_parameter("levels", style["levels"])
	post.set_shader_parameter("saturation", style["saturation"])

	var line := Tiers.describe(m.quality_choice, m.quality, m.model_name, view.stretch_shrink)
	line += " · image %dx%d" % [int(screen.x) / view.stretch_shrink, int(screen.y) / view.stretch_shrink]
	if _profile.enhanced and _profile.view != View.CLASSIC:
		line += " · enhanced street"
	elif not fallback.is_empty() and Tiers.enhanced_street(m.quality, m.quality_choice, m._keep.strong, Tiers.blocks):
		line += " · ordinary street (%s)" % fallback
	if line != _quality_line:
		_quality_line = line
		print("quality: " + line)


## The settled overhead pose must snap to its own image grid even on the frame
## that the lens releases the camera and the container commits the resize.
func overhead_lines(view: SubViewportContainer, viewport: SubViewport) -> int:
	if view != null and _projection >= 0 and view.stretch_shrink != _classic_scale:
		return maxi(1, int(view.size.y) / _classic_scale)
	return maxi(1, viewport.size.y)


## Both builders use the same existing fine-group and bench registration. The map
## owns overhead hysteresis and the governor's street-prop cuts.
func update_city(map: Node3D, camera: Camera3D) -> void:
	if map == null:
		return
	map.lens_benches(camera.global_position, _profile.benches)
	var street := _profile.view != View.CLASSIC and not _closed_course
	var fall := _weather.trees_now.y if _weather != null else Weather.AUTUMN_TREES.y
	map.lens_trees(camera.global_position, _profile.trees if street else -1.0, fall)
	map.update_fine(0.0 if _profile.fine_visibility == Fine.SHOW else overhead_size(camera))


func set_vhs(view: SubViewportContainer, on: bool, height: float) -> void:
	_vhs_on = on
	if on:
		if _vhs == null:
			_vhs = ShaderMaterial.new()
			_vhs.shader = load("res://shaders/vhs.gdshader")
		_vhs.set_shader_parameter("line_px", maxf(2.0, roundf(height / 360.0)))
	_filter(view)


## VHS samples the original nearest image, including when it borrows a street view.
func _filter(view: SubViewportContainer) -> void:
	var upscale := _profile.upscale if not _vhs_on and view.stretch_shrink > 1 else Filter.NEAREST
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if upscale == Filter.NEAREST else CanvasItem.TEXTURE_FILTER_LINEAR
	view.material = _vhs if _vhs_on else _sharp_material() if upscale == Filter.SHARP_BILINEAR else null


func _sharp_material() -> ShaderMaterial:
	if _sharp == null:
		_sharp = ShaderMaterial.new()
		_sharp.shader = load("res://shaders/upscale.gdshader")  # not a preload: each one leaves an engine token at exit (TD-22)
	return _sharp


## Draw on the actual container while the loading cover is still over it. Warming
## the city's hidden 3D viewport alone never draws this canvas pipeline.
func warm(view: SubViewportContainer) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var was_visible := view.visible
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view.material = _sharp_material()
	view.visible = true
	await LoadYield.step("street upscale")
	view.visible = was_visible
	_filter(view)
