extends Control
## The Szprotka's speed streaks and the rank tag (the arcade pass, 2026-11-26; main.gd
## `_boat_fx` sets them every frame of a race): LINES white lines rush in from the screen's
## edges towards its middle once the boat runs past 80 % of its top speed (alpha up to MAX_A at
## 120 %, NITRO_A while the nitro burns), drawn in one `_draw` of this one Control under the
## HUD's panels; and one outlined Label over the boat just ahead ("2/4", Lang.place_badge), placed from the camera.
## V2 also projects the next gate here, with an edge arrow and distance when covered or off-screen.
## Hidden while there is nothing to draw: no cost off the water. View only.

const LINES := 14
const MAX_A := 0.35
const NITRO_A := 0.6
## A streak's run inwards (share of the half-diagonal per second) and its length (share).
const RUSH := 1.6
const LONG := 0.16

## 0..1: how strong the streaks are now (main.gd eases it).
var amount := 0.0
## The HUD's point (hud.gd `pt`): line widths and the tag's size.
var pt := 1.0
var _t := 0.0
var _angle := PackedFloat32Array()
var _phase := PackedFloat32Array()
var _tag: Label
var _guide: Array[Dictionary] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 1406
	for i in LINES:
		_angle.append(TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / LINES)
		_phase.append(rng.randf())
	_tag = Label.new()
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.add_theme_color_override("font_color", Color.WHITE)
	_tag.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
	_tag.visible = false
	add_child(_tag)
	visible = false


## In the HUD: the whole screen, and the tag's size by the HUD's point (set before the add).
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_tag.add_theme_font_size_override("font_size", maxi(10, roundi(15.0 * pt)))
	_tag.add_theme_constant_override("outline_size", maxi(2, roundi(3.0 * pt)))


## Streaks at `share` of the boat's top speed (`nitro`: burning), eased; call every frame.
func set_speed(share: float, nitro: bool, dt: float) -> void:
	var want := clampf((share - 0.8) / 0.4, 0.0, 1.0) * MAX_A
	if nitro:
		want = maxf(want, NITRO_A)
	amount = lerpf(amount, want, 1.0 - exp(-6.0 * dt))
	if amount < 0.01 and want == 0.0:
		amount = 0.0
	_t += dt
	visible = amount > 0.0 or _tag.visible or not _guide.is_empty()
	if amount > 0.0:
		queue_redraw()


## The rank tag over the boat ahead: `text` ("" hides it) at screen point `at` (its foot).
func set_tag(text: String, at: Vector2, colour := Color.WHITE) -> void:
	_tag.visible = text != ""
	if text == "":
		visible = amount > 0.0 or not _guide.is_empty()
		return
	if _tag.text != text:
		_tag.text = text
		_tag.reset_size()
	_tag.add_theme_color_override("font_color", colour)
	_tag.position = (at - Vector2(_tag.size.x * 0.5, _tag.size.y)).round()
	visible = true


## Everything off (the race is over).
func off() -> void:
	amount = 0.0
	_tag.visible = false
	_guide.clear()
	visible = false


## Each target is a projected opening centre, in HUD points, with its world distance.
func set_guide(targets: Array[Dictionary], safe: Rect2, panels: Array[Rect2]) -> void:
	var had_guide := not _guide.is_empty()
	_guide.clear()
	var inside := safe.grow(-18.0 * pt)
	if not targets.is_empty() and inside.has_area():
		for target: Dictionary in targets:
			var at: Vector2 = target["at"]
			var marker := at - Vector2(0.0, 12.0 * pt)
			var box := Rect2(marker - Vector2(11.0, 8.0) * pt, Vector2(22.0, 16.0) * pt)
			if target["in_front"] and _guide_fits(box.expand(at), inside, panels):
				_guide.append({"at": marker, "dir": Vector2.DOWN, "ink": target["ink"], "metres": ""})
		if _guide.is_empty():
			var target := targets[0]
			var metres := "%d m" % roundi(float(target["distance"]))
			var font := ThemeDB.fallback_font
			var fs := _guide_font_size()
			var width := font.get_string_size(metres, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var half := Vector2(maxf(13.0 * pt, width * 0.5 + 3.0 * pt), 13.0 * pt + font.get_height(fs) * 0.5)
			var at := edge_guide(target["at"], inside, panels, half)
			var dir: Vector2 = (target["at"] - inside.get_center()).normalized()
			if dir.is_zero_approx():
				dir = Vector2.UP
			_guide.append({"at": at, "dir": dir, "ink": target["ink"], "metres": metres})
	visible = amount > 0.0 or _tag.visible or not _guide.is_empty()
	if had_guide or not _guide.is_empty():
		queue_redraw()


## Try the edge the ray hits, then its neighbours. The whole outlined marker
## and distance fit in the inset, including on a narrow viewport.
static func edge_guide(aim: Vector2, inside: Rect2, panels: Array[Rect2], half: Vector2) -> Vector2:
	var limits := Rect2(inside.position + half, (inside.size - half * 2.0).max(Vector2.ZERO))
	var centre := limits.get_center()
	var d := (aim - centre).normalized()
	if d.is_zero_approx():
		d = Vector2.UP
	var t := minf(limits.size.x * 0.5 / maxf(absf(d.x), 0.001), limits.size.y * 0.5 / maxf(absf(d.y), 0.001))
	var desired := centre + d * t
	if _guide_fits(Rect2(desired - half, half * 2.0), inside, panels):
		return desired
	var best := desired
	var nearest := INF
	for x: float in [limits.position.x, limits.end.x]:
		var edge := Rect2(Vector2(x, limits.position.y), Vector2(0.0, limits.size.y))
		var p := _edge_clear(desired, edge, inside, panels, half, Vector2.DOWN)
		if p.distance_squared_to(desired) < nearest:
			best = p
			nearest = p.distance_squared_to(desired)
	for y: float in [limits.position.y, limits.end.y]:
		var edge := Rect2(Vector2(limits.position.x, y), Vector2(limits.size.x, 0.0))
		var p := _edge_clear(desired, edge, inside, panels, half, Vector2.RIGHT)
		if p.distance_squared_to(desired) < nearest:
			best = p
			nearest = p.distance_squared_to(desired)
	if nearest == INF:
		# Large-text panels can occupy all four edges. Find the closest clear row inside.
		for panel: Rect2 in panels:
			for y: float in [panel.position.y - half.y - 1.0, panel.end.y + half.y + 1.0]:
				if y < limits.position.y or y > limits.end.y:
					continue
				var row := Rect2(Vector2(limits.position.x, y), Vector2(limits.size.x, 0.0))
				var p := _edge_clear(desired, row, inside, panels, half, Vector2.RIGHT)
				if p.distance_squared_to(desired) < nearest:
					best = p
					nearest = p.distance_squared_to(desired)
	return best


static func _edge_clear(desired: Vector2, edge: Rect2, inside: Rect2, panels: Array[Rect2],
		half: Vector2, along: Vector2) -> Vector2:
	var nearest := Vector2.INF
	var candidates := PackedVector2Array([desired.clamp(edge.position, edge.end)])
	# A clear span can start just beyond any panel, even when it is shorter than a fixed scan step.
	for panel: Rect2 in panels:
		var shadow := panel.grow_individual(half.x + 1.0, half.y + 1.0, half.x + 1.0, half.y + 1.0)
		for end: Vector2 in [shadow.position, shadow.end]:
			var p := edge.position + along * (end - edge.position).dot(along)
			candidates.append(p.clamp(edge.position, edge.end))
	for p: Vector2 in candidates:
		if p.distance_squared_to(desired) < nearest.distance_squared_to(desired) \
				and _guide_fits(Rect2(p - half, half * 2.0), inside, panels):
			nearest = p
	return nearest


static func _guide_fits(box: Rect2, inside: Rect2, panels: Array[Rect2]) -> bool:
	return inside.grow(0.01).encloses(box) and not panels.any(func(panel: Rect2) -> bool: return panel.intersects(box))


func _guide_font_size() -> int:
	return maxi(10, roundi(15.0 * pt))


func _draw() -> void:
	if not _guide.is_empty():
		_draw_guide()
	if amount <= 0.0:
		return
	var s := size
	var c := s * 0.5
	var half := c.length()
	var w := maxf(1.0, 1.6 * pt)
	for i in LINES:
		var f := fposmod(_phase[i] + _t * RUSH, 1.0)
		var dir := Vector2.from_angle(_angle[i])
		# From the edge (1.0 of the half-diagonal) inwards to 0.55: never over the boat.
		var r0 := half * lerpf(1.05, 0.62, f)
		var r1 := r0 - half * LONG
		var a := amount * sin(PI * f)
		draw_line(c + dir * r0, c + dir * r1, Color(1.0, 1.0, 1.0, a), w)


func _draw_guide() -> void:
	var font := ThemeDB.fallback_font
	var fs := _guide_font_size()
	var outline := Color(0.05, 0.06, 0.08)
	for guide: Dictionary in _guide:
		var at: Vector2 = guide["at"]
		var dir: Vector2 = guide["dir"]
		var metres: String = guide["metres"]
		var icon := at if metres.is_empty() else at - Vector2(0.0, 2.0 * pt + font.get_height(fs) * 0.5)
		var side := dir.orthogonal() * 7.0 * pt
		var back := icon - dir * 4.0 * pt
		var points := PackedVector2Array([back + side, icon + dir * 4.0 * pt, back - side])
		draw_polyline(points, outline, 5.0 * pt, true)
		draw_polyline(points, guide["ink"], 2.5 * pt, true)
		if not metres.is_empty():
			var width := font.get_string_size(metres, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var baseline := at + Vector2(-width * 0.5, 10.0 * pt + font.get_height(fs) * 0.5 - font.get_descent(fs))
			draw_string_outline(font, baseline, metres, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(2, roundi(3.0 * pt)), outline)
			draw_string(font, baseline, metres, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
