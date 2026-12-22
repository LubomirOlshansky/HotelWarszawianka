extends RefCounted
## Floor 38's pixel geometry and measured text. One instance is shared by the full-viewport
## controls. Sheets and driving controls are laid out in safe-local points.

const UiKit := preload("res://scripts/ui_kit.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Access := preload("res://scripts/access.gd")
const Lang := preload("res://scripts/lang.gd")

const CupRules := preload("res://scripts/chair3d/cup_rules.gd")

const MARGIN := UiKit.GAP
const PAD := UiKit.PAD
const SECONDARY := UiKit.BUTTON_H
const PRIMARY := UiKit.PRIMARY_H
const PAD_SEPARATION := 12.0
## Ink for the rubber stamp, independent of alert and outcome colours.
const STAMP := Color("#ff7967")

var viewport := Vector2.ZERO
var safe := Rect2()
var points := Vector2.ZERO
var pt := 1.0
var text_scale := 1.0
var _left_handed := false
var race_hits: Dictionary[String, Rect2] = {}

## When set by the headless flow check, collect bounds violations from actual draw calls.
var text_audit: Array[String] = []
var audit_text := false
var sheet_audit: Dictionary[CanvasItem, Color] = {}

var _language := ""
var _text_cache: Dictionary = {}
var _boxes: Dictionary = {}
var _geometry: Dictionary = {}
var _fonts: Dictionary[int, Font] = {}
var _ink_metrics: Dictionary = {}


## Called by the controls before use. An optional measured geometry lets the flow check
## exercise a device's insets and density without a DisplayServer or a render target.
func update(size: Vector2, measured: Dictionary = {}) -> bool:
	var resized := viewport != size or not measured.is_empty()
	var scaled := text_scale != Access.text_scale
	var mirrored := _left_handed != Access.left_handed
	if not resized and not scaled and not mirrored and _language == Lang.code:
		return false
	if resized:
		var geometry := ScreenPoints.measure(size) if measured.is_empty() else measured
		viewport = size
		pt = float(geometry["pt"])
		safe = geometry["safe"]
		points = safe.size / pt
		_boxes.clear()
		_geometry.clear()
		_ink_metrics.clear()
	if resized or mirrored:
		_left_handed = Access.left_handed
		_place_race_hits()
	text_scale = Access.text_scale
	_language = Lang.code
	_text_cache.clear()
	return true


## Snap both final edges so adjacent rectangles share their pixel boundary.
static func snap(rect: Rect2) -> Rect2:
	return Rect2(rect.position.round(), rect.end.round() - rect.position.round())


## Safe-local point rectangle to full viewport pixels.
func rect(x: float, y: float, w: float, h: float) -> Rect2:
	return snap(Rect2(safe.position + Vector2(x, y) * pt, Vector2(w, h) * pt))


## Inset of a pixel rectangle expressed in points.
func inset(r: Rect2, n: float = PAD) -> Rect2:
	return snap(r.grow(-n * pt))


func _place_race_hits() -> void:
	var w := points.x
	var h := points.y
	var compact := h < 356.0
	var ticker_w := minf(320.0, w - 432.0)
	var geometry: Dictionary[String, Rect2] = {
		"pause": Rect2(8, 8, 48, 48),
		"standing": Rect2(64, 8, 144, 52),
		"map": Rect2(8, 64, 64, 64) if compact else Rect2(8, 68, 88, 88),
		"ticker": Rect2((w - ticker_w) * .5, 8, ticker_w, 48),
		"back": Rect2(12, h - (184.0 if compact else 192.0), 128, 52),
		"stick": Rect2(8, h - (120.0 if compact else 128.0), 236, 120),
		"stick_face": Rect2(20, h - 64, 212, 48),
		"item": Rect2(w - 104, h - 268, 96, 56),
		"nitro": Rect2(w - 96, h - 200, 88, 84),
		"drift": Rect2(w - 96, h - 104, 88, 96),
		"brake": Rect2(w - 196, h - 80, 88, 72),
		"recover": Rect2(w - 196, h - 140, 48, 48),
		"recover_wide": Rect2(w - 196, h - 140, 88, 48),
		"speed": Rect2((w - 104) * .5, h - 52, 104, 44),
		"skip": Rect2(w - 96, 8, 88, 48),
	}
	for key: String in geometry:
		var r := geometry[key]
		if _left_handed and key in ["map", "stick", "stick_face", "back", "item", "nitro", "drift", "brake", "recover", "recover_wide"]:
			r.position.x = w - r.end.x
		race_hits[key] = rect(r.position.x, r.position.y, r.size.x, r.size.y)


## The employee has the right of the lobby, or the upper part of the portrait reel.
func menu(after_hours := false) -> Dictionary[String, Rect2]:
	var key := ["menu", after_hours]
	if _geometry.has(key):
		return _geometry[key]
	var portrait := viewport.x < viewport.y
	var w := minf(clampf(points.x * .42, 296.0, 352.0), points.x - 2.0 * MARGIN)
	var h := minf(378.0, points.y - 2.0 * MARGIN)
	var x := MARGIN
	var picker_w := minf(264.0, points.x - 2.0 * MARGIN)
	var picker_y := points.y - MARGIN - 56.0
	var y := picker_y - MARGIN - h if portrait else MARGIN
	var employee_x := (viewport.x * (.5 if portrait else .68) - safe.position.x) / pt
	var picker_left := MARGIN if portrait else x + w + MARGIN
	var picker_x := clampf(employee_x - .5 * picker_w, picker_left, points.x - MARGIN - picker_w)
	var cell := (w - 2.0 * PAD - MARGIN) * .5
	var sx := x + PAD
	var row := y + (h - 218.0 if after_hours else minf(136.0, h - 202.0))
	var g: Dictionary[String, Rect2] = {
		"card": rect(x, y, w, h),
		"race": rect(sx, row, w - 2.0 * PAD, PRIMARY),
		"trial": rect(sx, row + 56, cell, SECONDARY),
		"appeal": rect(sx + cell + MARGIN, row + 56, cell, SECONDARY),
		"garage": rect(sx, row + 108, cell, SECONDARY),
		"board": rect(sx + cell + MARGIN, row + 108, cell, SECONDARY),
		"picker": rect(picker_x, picker_y, picker_w, 56),
		"prev": rect(picker_x + 4, picker_y + 4, SECONDARY, SECONDARY),
		"next": rect(picker_x + picker_w - 4 - SECONDARY, picker_y + 4, SECONDARY, SECONDARY),
		"leave": rect(sx, row + (160 if after_hours else 156), w - 2.0 * PAD, 48 if after_hours else 44),
	}
	if after_hours:
		g.erase("trial")
		g["appeal"] = rect(sx, row + 56, cell, SECONDARY)
		g["garage"] = rect(sx + cell + MARGIN, row + 56, cell, SECONDARY)
		g["board"] = rect(sx, row + 108, w - 2.0 * PAD, SECONDARY)
	else:
		var track_w := w - 2.0 * PAD
		# Room under the wordmark when the card is tall enough; compact cards keep the tight stack.
		var dy := 58.0 if h - 202.0 >= 136.0 else 50.0
		g["difficulty"] = rect(sx, y + dy, track_w, 48)
		g["description"] = rect(sx, y + dy + 48, track_w, 21)
		for i in CupRules.LEVELS.size():
			g[CupRules.LEVELS[i]] = rect(sx + track_w * i / 3.0, y + dy, track_w / 3.0, 48)
	_geometry[key] = g
	return g


## Procurement keeps the full employee rack available with 48 pt cells.
func garage(count: int, driver: bool) -> Dictionary[String, Rect2]:
	var key := ["garage", count, driver]
	if _geometry.has(key):
		return _geometry[key]
	var w := minf(592.0 if driver else 520.0, points.x - 2.0 * MARGIN)
	var x := MARGIN
	var y := MARGIN
	var left := x + PAD
	var right := x + w - PAD
	var inner := right - left
	var tab := (inner - 2.0 * MARGIN) / 3.0
	var cell := (inner - (count - 1) * 4.0) / count
	var action := (inner - MARGIN) * .5
	var out: Dictionary[String, Rect2] = {
		"sheet": rect(x, y, w, 323),
		"close": rect(right - SECONDARY, y + 8, SECONDARY, SECONDARY),
		"prev": rect(right - 2.0 * SECONDARY - MARGIN, y + 112, SECONDARY, SECONDARY),
		"next": rect(right - SECONDARY, y + 112, SECONDARY, SECONDARY),
		"test": rect(left, y + 259, action, SECONDARY),
		"equip": rect(right - action, y + 259, action, PRIMARY),
	}
	if driver:
		out["people"] = rect(right - SECONDARY - MARGIN - 168, y + 8, 168, SECONDARY)
	for i in 3:
		out["tab%d" % i] = rect(left + i * (tab + MARGIN), y + 60, tab, SECONDARY)
	for i in count:
		out["cell%d" % i] = rect(left + i * (cell + 4.0), y + 164, cell, SECONDARY)
	_geometry[key] = out
	return out


## Promotion List shows as many complete rows per page as the safe height allows.
func board() -> Dictionary[String, Rect2]:
	var key := "board"
	if _geometry.has(key):
		return _geometry[key]
	var w := minf(696.0, points.x - 2.0 * MARGIN)
	var h := minf(538.0, points.y - 2.0 * MARGIN)
	var x := (points.x - w) * .5
	var y := (points.y - h) * .5
	var left := x + PAD
	var inner := w - 2.0 * PAD
	var action_y := y + h - PAD - SECONDARY
	var modifier_w := minf(190.0, inner * .46)
	var g: Dictionary[String, Rect2] = {
		"sheet": rect(x, y, w, h),
		"heading": rect(left, y + 6, inner - modifier_w - 8, 44),
		"modifier": rect(left + inner - modifier_w, y + 6, modifier_w, 44),
		"summary": rect(left, y + 102, inner, 24),
		"rows": rect(left, y + 128, inner, action_y - y - 132),
		"prev": rect(left, action_y, SECONDARY, SECONDARY),
		"next": rect(left + SECONDARY + 4, action_y, SECONDARY, SECONDARY),
		"range": rect(left + 2 * SECONDARY + 8, action_y, inner - 2 * SECONDARY - 8 - 108, SECONDARY),
		"close": rect(left + inner - 104, action_y, 104, SECONDARY),
	}
	var filter_x := left
	var cell := (inner - 12) / 4.0
	for filter: String in CupRules.LEVELS + ["previous"]:
		g[filter] = rect(filter_x, y + 54, cell, 44)
		filter_x += cell + 4
	_geometry[key] = g
	return g


## Form 38A uses a reading column and a keyboard column even at the compact height.
func appeal(review: bool) -> Dictionary[String, Rect2]:
	var key := ["appeal", review]
	if _geometry.has(key):
		return _geometry[key]
	var w := minf(640.0, points.x - 2.0 * MARGIN)
	var h := 322.0
	var x := (points.x - w) * .5
	var y := (points.y - h) * .5
	var inner := w - 2.0 * PAD
	var column := (inner - 2.0 * PAD) * .45
	var summary_w := inner - 2.0 * PAD - column
	var right := x + w - PAD
	var edit := right - column
	var out: Dictionary[String, Rect2] = {
		"sheet": rect(x, y, w, h),
		"summary": rect(x + PAD, y + 63, summary_w, 193),
		"close": rect(right - SECONDARY, y + 8, SECONDARY, SECONDARY),
		"code": rect(edit, y + (92 if review else 160), column, SECONDARY),
		"notice": rect(edit, y + (148 if review else 213), column, 42),
		"go": rect(edit, y + 258, column, PRIMARY),
	}
	if review:
		out["copy"] = rect(x + PAD, y + 258, summary_w, SECONDARY)
	else:
		out["name"] = rect(edit, y + 82, column, SECONDARY)
		out["duel"] = rect(x + PAD, y + 258, summary_w, SECONDARY)
	_geometry[key] = out
	return out


func font(weight: int = 600, wordmark := false) -> Font:
	var key := 700 if wordmark else weight
	if not _fonts.has(key):
		_fonts[key] = UiKit.font_for(weight, wordmark)
	return _fonts[key]


## Text is wrapped at measured word boundaries. Dynamic content can be shortened explicitly.
## Each line carries its measured width in pixels, at the exact size used by draw_string.
func text(t: String, role: float, width: float, lines := 1, weight := 600, wordmark := false) -> Dictionary:
	var key := [_language, t, role, width, text_scale, lines, weight, wordmark]
	if _text_cache.has(key):
		return _text_cache[key]
	var f := font(weight, wordmark)
	var scale := pt * text_scale
	var pixels := UiKit.px(role, scale)

	var rows := PackedStringArray()
	var shortened := false
	if _width(t, role, scale, f) <= width and not t.contains("\n"):
		rows.append(t)
	else:
		for paragraph: String in t.split("\n"):
			var current := ""
			for word: String in paragraph.split(" ", false):
				var candidate := word if current.is_empty() else current + " " + word
				if not current.is_empty() and _width(candidate, role, scale, f) > width:
					rows.append(current)
					current = word
				else:
					current = candidate
			rows.append(current)
		shortened = rows.size() > lines
		rows.resize(mini(rows.size(), lines))
		for i in rows.size():
			var ellipsis := shortened and i == rows.size() - 1
			var line := rows[i]
			if _width(line, role, scale, f) > width or ellipsis:
				shortened = true
				while not line.is_empty() and _width(line + "…", role, scale, f) > width:
					line = line.left(-1)
				rows[i] = line.strip_edges() + "…" if _width("…", role, scale, f) <= width else ""
	var widths := PackedFloat32Array()
	for line: String in rows:
		widths.append(_width(line, role, scale, f))
	var metric_key := [f, pixels]
	if not _ink_metrics.has(metric_key):
		## One common baseline for labels of a given role, including changing numbers.
		_ink_metrics[metric_key] = _ink_bounds("HgjŁĄź", f, pixels)
	var ink: Vector2 = _ink_metrics[metric_key]
	var advance := ceilf(maxf(float(pixels), ink.y - ink.x) + pt * 1.5)
	var actual := Vector2(INF, -INF)
	for i in rows.size():
		var bounds := _ink_bounds(rows[i], f, pixels) + Vector2.ONE * advance * i
		actual.x = minf(actual.x, bounds.x)
		actual.y = maxf(actual.y, bounds.y)
	var result := {"font": f, "size": pixels, "lines": rows, "widths": widths,
		"ink": ink, "actual": actual, "advance": advance, "shortened": shortened}
	if _text_cache.size() >= 512:
		_text_cache.clear()
	_text_cache[key] = result
	return result


static func _width(t: String, role: float, scale: float, f: Font) -> float:
	return UiKit.measure_text(t, role, scale, f).x


## The ink above and below the baseline, including glyph offsets and fallback faces.
static func _ink_bounds(t: String, f: Font, pixels: int) -> Vector2:
	var server := TextServerManager.get_primary_interface()
	var line := TextLine.new()
	line.add_string(t, f, pixels)
	var bounds := Vector2.ZERO
	for glyph: Dictionary in server.shaped_text_get_glyphs(line.get_rid()):
		var face: RID = glyph["font_rid"]
		if not face.is_valid():
			continue
		var index: int = glyph["index"]
		var key := Vector2i(int(glyph["font_size"]), 0)
		var offset := server.font_get_glyph_offset(face, key, index).y + float(glyph["offset"].y)
		var h := server.font_get_glyph_size(face, key, index).y
		if h > 0.0:
			bounds.x = minf(bounds.x, offset)
			bounds.y = maxf(bounds.y, offset + h)
	return bounds


## Paint the measured lines within their final pixel bounds. Use ink metrics so that the
## font's built-in leading does not push tight one-line labels off their shared baseline.
func label(ci: CanvasItem, r: Rect2, t: String, role: float, ink := UiKit.INK,
		align := HORIZONTAL_ALIGNMENT_LEFT, lines := 1, weight := 600, wordmark := false,
		outline := 0, fit_required := false) -> void:
	if t.is_empty():
		return
	if not r.has_area():
		if audit_text:
			text_audit.append("%s: %s has empty text bounds %s" % [ci.get_script().resource_path.get_file(), t, r])
		return
	var m := text(t, role, maxf(0.0, floorf(r.size.x)), lines, weight, wordmark)
	if audit_text and fit_required and m["shortened"]:
		var issue := "%s: %s is shortened in %s" % [ci.get_script().resource_path.get_file(), t, r]
		if issue not in text_audit:
			text_audit.append(issue)
	var rows: PackedStringArray = m["lines"]
	var widths: PackedFloat32Array = m["widths"]
	var f: Font = m["font"]
	var pixels: int = m["size"]
	var span: Vector2 = m["ink"]
	var advance: float = m["advance"]
	var block := span.y - span.x + advance * (rows.size() - 1)
	var y := r.position.y + (r.size.y - block) * .5 - span.x
	var actual: Vector2 = m["actual"]
	var top := ceilf(r.position.y - actual.x)
	var bottom := floorf(r.end.y - actual.y)
	if top <= bottom:
		y = clampf(roundf(y), top, bottom)
	if audit_text and (roundf(y) + actual.x < r.position.y - 1 or roundf(y) + actual.y > r.end.y + 1):
		var issue := "%s: %s at %s exceeds %s (%s)" % [ci.get_script().resource_path.get_file(), t, y, r, actual]
		if issue not in text_audit:
			text_audit.append(issue)
	for i in rows.size():
		var x := r.position.x
		if align == HORIZONTAL_ALIGNMENT_CENTER:
			x += (r.size.x - widths[i]) * .5
		elif align == HORIZONTAL_ALIGNMENT_RIGHT:
			x += r.size.x - widths[i]
		var at := Vector2(x, y).round()

		if outline > 0:
			ci.draw_string_outline(f, at, rows[i], HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, outline, UiKit.OUTLINE)
		ci.draw_string(f, at, rows[i], HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, ink)
		y += advance


func panel(ci: CanvasItem, r: Rect2, fill := UiKit.CARD, radius := UiKit.R_CARD,
		edge := UiKit.EDGE, rail := false) -> void:
	var key := [fill, radius, edge]
	if not _boxes.has(key):
		if _boxes.size() >= 256:
			_boxes.clear()
		_boxes[key] = UiKit.box(fill, edge, pt, radius)
	ci.draw_style_box(_boxes[key], r)
	if rail:
		var rail_r := UiKit.rail_rect(r.size, pt, radius)
		rail_r.position += r.position
		UiKit.draw_rail(ci, snap(rail_r))


func menu_sheet(ci: Control, r: Rect2) -> void:
	ci.draw_rect(Rect2(Vector2.ZERO, ci.size), Color(0, 0, 0, .55))
	panel(ci, r, UiKit.CARD_SOLID, UiKit.R_SHEET, UiKit.EDGE, true)
	if audit_text:
		sheet_audit[ci] = _boxes[[UiKit.CARD_SOLID, UiKit.R_SHEET, UiKit.EDGE]].bg_color


func button(ci: CanvasItem, r: Rect2, title: String, primary := false,
		enabled := true, selected := false, press_inset := 0.0, icon := "", caption := "",
		alpha := 1.0, quiet := false, role := UiKit.T_BODY) -> void:
	var fill := UiKit.GOLD if primary and enabled else (UiKit.GOLD_TINT if selected else UiKit.RAISED)
	var face := inset(r, press_inset)
	var ink := UiKit.ON_GOLD if primary and enabled else (UiKit.INK if enabled else UiKit.FAINT)
	if not quiet or selected or press_inset > 0.0:
		var edge := UiKit.GOLD if selected else UiKit.EDGE
		panel(ci, face, Color(fill, fill.a * alpha), UiKit.R_CARD, Color(edge, edge.a * alpha))
	var title_box := Rect2(r.position + Vector2(4 * pt, 0), r.size - Vector2(8 * pt, 0))
	if not icon.is_empty():
		var at := Vector2(r.get_center().x if title.is_empty() else r.position.x + 15 * pt, r.get_center().y).round()
		var sc := 1.0 - .02 * press_inset
		ci.draw_set_transform(at, 0.0, Vector2.ONE * sc)
		label(ci, Rect2(-8 * pt, -12 * pt, 16 * pt, 24 * pt), icon, UiKit.T_BODY,
			Color(ink, alpha), HORIZONTAL_ALIGNMENT_CENTER)
		ci.draw_set_transform(Vector2.ZERO)
		title_box = Rect2(title_box.position + Vector2(22 * pt, 0), title_box.size - Vector2(22 * pt, 0))
	if not caption.is_empty():
		var sub := Rect2(title_box.position + Vector2(0, r.size.y - 18 * pt), Vector2(title_box.size.x, 15 * pt))
		label(ci, sub, caption, UiKit.T_LABEL, Color(ink if primary else UiKit.SUB, alpha),
			HORIZONTAL_ALIGNMENT_CENTER, 1, 500, false, 0, true)
		title_box.size.y -= 16 * pt
	label(ci, snap(title_box), title, role, Color(UiKit.SUB if quiet and not selected else ink, alpha),
		HORIZONTAL_ALIGNMENT_CENTER, 2, 600, false, 0, true)


func pause(guide := false) -> Dictionary[String, Rect2]:
	var key := ["pause", guide]
	if _geometry.has(key):
		return _geometry[key]
	var w := minf(620.0, points.x - 2.0 * MARGIN)
	var h := 319.0 if guide else 220.0
	var x := (points.x - w) * .5
	var y := (points.y - h) * .5
	var cw := (w - 2.0 * PAD - MARGIN) * .5
	var g: Dictionary[String, Rect2] = {"sheet": rect(x, y, w, h)}
	if guide:
		g["guide_back"] = rect(x + PAD, y + h - 56, w - 2 * PAD, SECONDARY)
	else:
		g["resume"] = rect(x + PAD, y + 48, w - 2 * PAD, SECONDARY)
		g["restart"] = rect(x + PAD, y + 103, cw, SECONDARY)
		g["station"] = rect(x + PAD + cw + MARGIN, y + 103, cw, SECONDARY)
		g["guide"] = rect(x + PAD, y + 158, cw, SECONDARY)
		g["leave"] = rect(x + PAD + cw + MARGIN, y + 158, cw, SECONDARY)
	_geometry[key] = g
	return g


## The heading and stamp share the header, and the footer stays fixed while the body scrolls.
func review(trial: bool, is_appeal: bool, incident: bool, standings_open := false) -> Dictionary[String, Rect2]:
	var key := ["review", trial, is_appeal, incident, standings_open]
	if _geometry.has(key):
		return _geometry[key]
	var w := minf(646.0, points.x - 2 * MARGIN)
	var h := minf(490.0, points.y - 2 * MARGIN)
	var x := (points.x - w) * .5
	var y := (points.y - h) * .5
	var left := x + PAD
	var inner := w - 2 * PAD
	var header := 47.0 if standings_open else 64.0
	var stamp_w := minf(205.0, inner * .43)
	var keys: Array[String] = ["again", "menu"]
	if standings_open:
		keys = ["standings"]
	elif is_appeal:
		keys.append("copy")
	elif not trial:
		keys.append("standings")
		if incident:
			keys.append("incident")
	var rows := ceili(keys.size() / 2.0)
	var footer := y + h - PAD - (SECONDARY + 6) * rows + 6
	var g: Dictionary[String, Rect2] = {
		"sheet": rect(x, y, w, h),
		"header": rect(left, y + 5, inner if standings_open else inner - stamp_w - 8, header - 10),
		"stamp": rect(x + w - PAD - stamp_w, y + 5, stamp_w, header - 10),
		"body": rect(left, y + header, inner, footer - y - header - 8),
	}
	var cw := (inner - MARGIN) * .5
	for i in keys.size():
		var wide := i == keys.size() - 1 and i % 2 == 0
		g[keys[i]] = rect(left + (i % 2) * (cw + MARGIN), footer + (i / 2) * (SECONDARY + 6),
			inner if wide else cw, SECONDARY)
	_geometry[key] = g
	return g


## The portrait reel leaves the manager above the file.
func promotion() -> Rect2:
	var w := minf(344, points.x - 2 * MARGIN)
	var x := (points.x - w) * .5 if viewport.x < viewport.y else MARGIN
	var y := points.y - 323 - MARGIN if viewport.x < viewport.y else (points.y - 323) * .5
	return rect(x, y, w, 323)
