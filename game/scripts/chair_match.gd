extends Node
## Open Space Grand Prix's view, thumbs and sounds (docs/design/chair-race.md, PR 1 the grey box, as
## changed by the critique of 2026-11-30). The rules are chair_sim.gd, ticked here at a fixed 60 Hz from
## an accumulator (at most 4 ticks a frame, so a pause never catches up seconds of race).
##
## The look: flat and untextured, padel's and pong's 216-row canvas in a SubViewport over the whole
## screen (pong_match.gd's structure), the pens of pixel_kit.gd. The static layer (the floor plate, the
## track between its walls, the core, the line, the chevron pads, the grid) is drawn once a race into a
## texture of its own (critique item 12) and shown as one textured rect; the pen draws only what moves:
## six chairs (the player orange with a white outline and a chevron, each rival a two-letter tag), the
## HUD (place, lap, clock, COFFEE in the roll feel, the printer's three LEDs, the start's grade, IN TIME!)
## and the card. `count_rects()` counts them on a dry pen (check_chair_race.gd C11: at most 300).
##
## The camera (`cam`, static and pure, critique item 5): a lead of LEAD s of the chair's velocity, the
## chair kept MARGIN m from every edge, the view let run RUN_OFF m past the plate's east and west ends,
## and the chair and the point 1 s ahead of it kept out of both thumb shadows (THUMB_PT in the lower
## corners of the safe area). `zoom` canvas px a metre (--chairs=gp:zoom:N, 12 to 20).
##
## Thumbs (`zones()`, a finger keeps the zone it pressed in): the left 45 % of the safe area steers, the
## right 40 % is KICK (held: the kick feel kicks by itself, taps in time kick harder; the roll feel kicks
## on its COFFEE), the ✕ a native disc top right (leaves at once, not finished). Two steering schemes
## (critique item 4), the same `steer` -1..1 into the sim: `slide` (the car's sliding pad: where the thumb
## lands is the middle, 44 pt to a side is full lock, 6 pt dead) and `point` (the thumb's offset from where
## it landed is the screen direction the seat turns to face: 10 pt dead, the anchor follows past 60 pt).
## Keys: A / D or the arrows steer, Space kicks, Esc the ✕, Enter AGAIN on the card.
##
## PR 2b, items and hazards as plain markers in the grey look (the dress is 2c): the in-tray row (white
## when ready), sticky-note patches, the soft props (the wet-floor sign, the ficuses), the cake's tiers on
## the omega's inner wall, the lift lobby's paper (sheets flying in the tell, on the outer half when down)
## and the person out of the lift (a gold arrow at the view's edge while told off screen), lap 3's fog under
## everything that moves; over a chair an envelope while a Reply All is on its way to it, a ring in Out
## of Office, a red dot while slowed. The item disc (`zones()` "item", critique-2 item 9) sits on the KICK
## thumb's arc, ITEM_UP pt above its rest point and outside its shadow: a press there with an item held
## uses it, without one it is a kick. Key E uses it too.
##
## The card comes at the player's own finish (the rest placed by distance): the gap first ("P2 · 0.4 S
## BEHIND OLEK"), the lap times with the best in gold, AGAIN under the right thumb (the countdown at
## 0.5 s a light) and BACK. Sounds are shots that exist (sfx.gd): thump_soft on a kick (higher in time),
## pong_rim on a wall, cafe_bell on the last lap; the `tick` cue on a kick in time, `start`, `win` and
## `fail` cues; Access.buzz light in time, medium on a wall.
##
## Cost: while it plays the city's 3D is off (GameCtx.city_drawn): one canvas of about 467 x 216 px, one
## textured rect and at most 300 untextured rects a frame, one small native Control. Nothing allocated a
## frame but the sim's events.

const Sim := preload("res://scripts/chair_sim.gd")
const Kit := preload("res://scripts/pixel_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Access := preload("res://scripts/access.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")

const H := 216
const MIN_W := 384
const MAX_TICKS := 4
## The camera: lead (s of velocity), the chair's least distance from the view's edge (m), how far the
## view may run past the plate's east and west ends (m), the smoothing rate (1/s), the thumb shadows (pt).
const LEAD := 1.0
const MARGIN := 2.5
const RUN_OFF := 8.0
const CAM_RATE := 6.0
const THUMB_PT := Vector2(120.0, 110.0)
## The item disc (PR 2b, critique-2 item 9): its size and its centre from the KICK thumb's rest point
## (the right shadow's centre), up and a little left, so it sits on the thumb's arc and above the shadow.
const ITEM_PT := 56.0
const ITEM_UP := Vector2(-20.0, -85.0)
## Steering: the slide pad's full lock and dead zone, the point scheme's dead zone, anchor leash and
## the angle that is full lock (pt, pt, pt, degrees).
const SLIDE_FULL := 44.0
const SLIDE_DEAD := 6.0
const POINT_DEAD := 10.0
const POINT_LEASH := 60.0
const POINT_FULL := 30.0
const HINT_S := 4.0
const RESULT_AFTER := 0.6
const ZOOM_DEFAULT := 16.0
## The player's chair, the static layer's colours.
const ME := Color("#ff7a2a")
const FLOOR := Color("#5b6068")
const FLOOR_EDGE := Color("#c9d2d8")
const DESKS := Color("#2a2e33")
const CORE := Color("#3c4148")
const PAD := Color("#ffd23a")
## PR 2b's markers.
const NOTE := Color("#f6e04a")
const FICUS := Color("#3f9a4a")
const CAKE := Color("#f0a2c8")
const FOG := Color(0.85, 0.9, 0.95, 0.3)
const ITEM_COL := {"espresso": Color("#7a5232"), "notes": Color("#f6e04a"), "ooo": Color("#5fd38a"), "reply_all": Color("#f2f2ea")}

## A race ended (its result: chair_sim.gd `result()` plus "again_after").
signal finished(result: Dictionary)
## The view handed back (BACK, the ✕).
signal closed

var pt := 1.0
var log_on := false
## Chair 0's brain for test runs (a chair_sim.gd script id: "decent", "ace"; "" the thumbs).
var auto := ""
var track := "tour"
var feel := "kick"
var steer_mode := "slide"
var league := "etat"
## PR 2b: items and hazards (both on; `--chairs=gp:items:0`, `:hazards:0` turn one off).
var items := true
var hazards := true
var zoom := ZOOM_DEFAULT
var inside := false
var sim: Sim
## (name, gain_db, pitch) -> void: a one-shot (sfx.gd play); (name) -> void: a UI cue (hud.gd cue).
var sound := Callable()
var cue := Callable()
var W := MIN_W
## The camera's centre (m) and the view's size (m).
var cam_at := Vector2.ZERO

var _layer: CanvasLayer
var _vp: SubViewport
var _canvas: Node2D
var _tex: TextureRect
var _pad: Control
var _pen: Kit
var _bake_vp: SubViewport
var _bake: Node2D
var _bake_origin := Vector2.ZERO
var _baked_for := ""
var _acc := 0.0
var _t := 0.0
var _done_t := -1.0
var _races := 0
var _seed := 0
var _paused := false
var _again_rect := Rect2()
var _back_rect := Rect2()
# the thumbs: index -> zone; the steer finger's landing point and now; the kick finger; keys
var _fingers: Dictionary = {}
var _steer_at := Vector2.ZERO
var _steer_now := Vector2.ZERO
var _steer_finger := -1
var _kick_finger := -1
var _item_finger := -1
var _key_item := false
var _key_l := false
var _key_r := false
var _key_kick := false
# callouts
var _call := ""
var _call_t := 0.0
var _call_c := Kit.GOLD
var _flash_t := 0.0
## PR 2a (critique-2 item 5): the second hint, once a session, after the player's first wall.
var _hinted_slide := false
var _result: Dictionary = {}
var _cols: Array[Color] = []
var _tags: PackedStringArray = []
## The card is up and drawn once: the canvas's viewport stops rendering until the next race (critique
## 3.5: the card's text is many rects, so it is drawn one time, not every frame).
var frozen := false


func _ready() -> void:
	set_process(false)


# --- in and out ---------------------------------------------------------------------------------

## A race: `seed_value` (0: a random one), a rematch's short countdown with `again`.
func start(seed_value := 0, again := false) -> void:
	if _layer == null:
		_build()
	_seed = seed_value if seed_value != 0 else randi() % 1000000 + 1
	var opts := {"track": track, "feel": feel, "league": league, "rematch": again, "items": items, "hazards": hazards}
	if auto != "":
		opts["player"] = Sim.script(auto)
	sim = Sim.new(_seed, opts)
	_cols.clear()
	_tags.clear()
	for i in sim.n:
		var b := Sim.bot(sim.ids[i])
		_cols.append(ME if i == 0 else Color(str(b.get("colour", "#e2e6ea"))))
		_tags.append(str(b.get("tag", "")))
	_acc = 0.0
	_t = 0.0
	_done_t = -1.0
	_result = {}
	_call = ""
	_fingers.clear()
	_steer_finger = -1
	_kick_finger = -1
	_item_finger = -1
	frozen = false
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	inside = true
	_layer.visible = true
	_resize()
	_bake_track()
	cam_at = sim.pos[0]
	var view := _view_m()
	for i in 30:
		cam_at = cam(cam_at, sim.pos[0], Vector2.ZERO, 0.1, _plate_box(), view, _shadows_m())
	_races += 1
	set_process(true)
	_log("start track=%s feel=%s steer=%s league=%s items=%s hazards=%s seed=%d%s" % [track, feel, steer_mode, league,
			sim.items_on, sim.hazards_on, _seed, " (again)" if again else ""])


## The ✕: the race ends at once, not finished.
func leave() -> void:
	if not inside:
		return
	if sim != null and sim.phase != Sim.DONE:
		sim.abort()
		_drain()
		_log_race("quit")
		finished.emit(_result_now(-1.0))
	elif _done_t >= 0.0:
		_log_race("back")
	_close()


func _close() -> void:
	inside = false
	_layer.visible = false
	set_process(false)
	sim = null
	_log("closed")
	closed.emit()


func _snd(n: String, gain := 0.0, pitch := 1.0) -> void:
	if sound.is_valid():
		sound.call(n, gain, pitch)


func _cue(n: String) -> void:
	if cue.is_valid():
		cue.call(n)


func _log(text: String) -> void:
	if log_on:
		print("chairs: " + text)


func _w(key: String) -> String:
	var p := Sim.ui(key)
	return Lang.pick(str(p[0]), str(p[1]))


# --- building -----------------------------------------------------------------------------------

func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	_vp = SubViewport.new()
	_vp.size = Vector2i(MIN_W, H)
	_vp.disable_3d = true
	_vp.transparent_bg = false
	_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_vp.snap_2d_transforms_to_pixel = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_scene)
	_vp.add_child(_canvas)
	_pen = Kit.new(_canvas)
	_bake_vp = SubViewport.new()
	_bake_vp.disable_3d = true
	_bake_vp.transparent_bg = true
	_bake_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_bake_vp)
	_bake = Node2D.new()
	_bake.draw.connect(_draw_static)
	_bake_vp.add_child(_bake)
	_tex = TextureRect.new()
	_tex.texture = _vp.get_texture()
	_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_tex)
	_pad = Control.new()
	_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_draw_pad)
	_layer.add_child(_pad)
	_layer.visible = false
	get_viewport().size_changed.connect(_resize)


func _screen() -> Vector2:
	return get_viewport().get_visible_rect().size


func _resize() -> void:
	if _vp == null:
		return
	W = canvas_w(_screen())
	_vp.size = Vector2i(W, H)


## The canvas's width for a screen of `s` px (216 rows, at least MIN_W wide).
static func canvas_w(s: Vector2) -> int:
	return maxi(MIN_W, int(round(H * s.x / maxf(s.y, 1.0))))


## Screen px `p` on a screen of `s` px as canvas px (KEEP_ASPECT_COVERED).
static func to_canvas(s: Vector2, p: Vector2) -> Vector2:
	var w := canvas_w(s)
	var k := maxf(s.y / float(H), s.x / float(w))
	return Vector2((p.x - (s.x - w * k) * 0.5) / k, (p.y - (s.y - H * k) * 0.5) / k)


## The thumb shadows in view metres from the view's top left, on a screen of `s` px at `zoom_px`.
static func shadows_m(s: Vector2, pt_px: float, zoom_px: float) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r: Rect2 in thumb_shadows(s, pt_px):
		var a := to_canvas(s, r.position) / zoom_px
		var b := to_canvas(s, r.end) / zoom_px
		out.append(Rect2(a, b - a))
	return out


func _to_canvas(p: Vector2) -> Vector2:
	return to_canvas(_screen(), p)


func _view_m() -> Vector2:
	return Vector2(W, H) / zoom


func _plate_box() -> Rect2:
	return plate_box(track)


## Track `id`'s floor plate's bounding box (m).
static func plate_box(id: String) -> Rect2:
	var plate: PackedVector2Array = Sim.track(id)["plate"]
	var r := Rect2(plate[0], Vector2.ZERO)
	for p in plate:
		r = r.expand(p)
	return r


## The thumb shadows in view metres from the view's top left (critique item 5).
func _shadows_m() -> Array[Rect2]:
	return shadows_m(_screen(), pt, zoom)


## The two thumb shadows on the screen (px): THUMB_PT in each lower corner of the safe area.
static func thumb_shadows(size_px: Vector2, pt_px: float) -> Array[Rect2]:
	var safe: Rect2 = ScreenPoints.measure(size_px)["safe"]
	var sh := THUMB_PT * pt_px
	return [Rect2(Vector2(safe.position.x, safe.end.y - sh.y), sh), Rect2(Vector2(safe.end.x - sh.x, safe.end.y - sh.y), sh)]


## The touch zones (screen px): the steer pad (left 45 % of the safe area), KICK (right 40 %), the ✕
## (a disc's square top right, above KICK).
static func zones(size_px: Vector2, pt_px: float) -> Dictionary:
	var safe: Rect2 = ScreenPoints.measure(size_px)["safe"]
	var sx := safe.position.x
	var sw := safe.size.x
	var half := 26.0 * pt_px
	var qc := Vector2(safe.end.x - half - 4.0 * pt_px, safe.position.y + half + 4.0 * pt_px)
	var quit := Rect2(qc - Vector2(half, half), Vector2(half, half) * 2.0)
	var steer := Rect2(sx, safe.position.y, 0.45 * sw, safe.size.y)
	var kick_y := quit.end.y + 2.0 * pt_px
	var kick := Rect2(sx + 0.60 * sw, kick_y, 0.40 * sw, safe.end.y - kick_y)
	var ic := item_rest(size_px, pt_px) + ITEM_UP * pt_px
	var item := Rect2(ic - Vector2(ITEM_PT, ITEM_PT) * 0.5 * pt_px, Vector2(ITEM_PT, ITEM_PT) * pt_px)
	return {"steer": steer, "kick": kick, "quit": quit, "item": item}


## The KICK thumb's rest point (screen px): the centre of the right thumb shadow.
static func item_rest(size_px: Vector2, pt_px: float) -> Vector2:
	var safe: Rect2 = ScreenPoints.measure(size_px)["safe"]
	return safe.end - THUMB_PT * 0.5 * pt_px


## The camera's next centre (m), pure (critique item 5): the chair's position led by LEAD s of its
## velocity, eased at CAM_RATE; the chair kept MARGIN m inside the view; the view on the plate's box
## widened RUN_OFF m east and west (centred where the box is narrower than the view); and the chair and
## its point 1 s ahead moved up out of the thumb `shadows` (rects in view metres from its top left).
static func cam(prev: Vector2, pos: Vector2, vel: Vector2, dt: float, plate: Rect2, view: Vector2, shadows: Array[Rect2]) -> Vector2:
	var half := view * 0.5
	var c := prev.lerp(pos + vel * LEAD, 1.0 - exp(-CAM_RATE * dt))
	var lo := plate.position - Vector2(RUN_OFF, 0.0)
	var hi := plate.end + Vector2(RUN_OFF, 0.0)
	for k in 2:
		if hi[k] - lo[k] <= view[k]:
			c[k] = (lo[k] + hi[k]) * 0.5
		else:
			c[k] = clampf(c[k], lo[k] + half[k], hi[k] - half[k])
	# The chair inside the margin wins over the plate.
	for k in 2:
		var m := minf(MARGIN, half[k] * 0.5)
		c[k] = clampf(c[k], pos[k] - half[k] + m, pos[k] + half[k] - m)
	# Out of the thumbs' way: shift the view down until both points sit above a shadow they are over.
	var push := 0.0
	for p: Vector2 in [pos, pos + vel]:
		var at := p - (c - half)
		for r in shadows:
			if at.x >= r.position.x and at.x <= r.end.x and at.y > r.position.y - 0.3:
				push = maxf(push, at.y - (r.position.y - 0.3))
	c.y += push
	return c


## Seconds of track in view ahead of the chair: the distance to the view's edge along its velocity over
## its speed (INF standing still).
static func look_ahead(c: Vector2, pos: Vector2, vel: Vector2, view: Vector2) -> float:
	var s := vel.length()
	if s < 0.5:
		return INF
	var d := vel / s
	var half := view * 0.5
	var at := pos - c
	var t := INF
	for k in 2:
		if absf(d[k]) > 1e-6:
			var edge := half[k] if d[k] > 0.0 else -half[k]
			t = minf(t, (edge - at[k]) / d[k])
	return maxf(0.0, t) / s


# --- the static layer ---------------------------------------------------------------------------

## The floor, walls, core, line, pads and grid drawn once into a texture (critique item 12).
func _bake_track() -> void:
	var key := "%s@%.1f" % [track, zoom]
	if _baked_for == key:
		return
	_baked_for = key
	var box := _plate_box()
	_bake_origin = box.position
	_bake_vp.size = Vector2i(ceili(box.size.x * zoom) + 2, ceili(box.size.y * zoom) + 2)
	_bake.queue_redraw()
	_bake_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


func _bpx(p: Vector2) -> Vector2:
	return (p - _bake_origin) * zoom


func _draw_static() -> void:
	if sim == null:
		return
	var tr := Sim.track(track)
	var plate: PackedVector2Array = tr["plate"]
	var pp := PackedVector2Array()
	for p in plate:
		pp.append(_bpx(p))
	_bake.draw_colored_polygon(pp, DESKS)
	var core: Rect2 = tr["core"]
	if core.size != Vector2.ZERO:
		_bake.draw_rect(Rect2(_bpx(core.position), core.size * zoom), CORE)
	var c: PackedVector2Array = tr["cx"]
	var nn: PackedVector2Array = tr["nx"]
	var hw: PackedFloat64Array = tr["hwx"]
	var cnt := int(tr["count"])
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for i in cnt + 1:
		var k := i % cnt
		inner.append(_bpx(c[k] + nn[k] * hw[k]))
		outer.append(_bpx(c[k] - nn[k] * hw[k]))
	for i in cnt:
		_bake.draw_colored_polygon(PackedVector2Array([inner[i], inner[i + 1], outer[i + 1], outer[i]]), FLOOR)
	_bake.draw_polyline(inner, FLOOR_EDGE, 1.0)
	_bake.draw_polyline(outer, FLOOR_EDGE, 1.0)
	# The start line: a chequer across the track at sample 0.
	var t0 := Vector2(nn[0].y, -nn[0].x)
	var cells := maxi(2, roundi(hw[0] * 2.0 / 0.5))
	for j in cells:
		for r in 2:
			var a := c[0] - nn[0] * hw[0] + nn[0] * (hw[0] * 2.0 / cells) * j + t0 * (0.25 * r - 0.25)
			var col := Kit.LINE if (j + r) % 2 == 0 else Kit.INK
			_draw_quad(a, t0 * 0.25, nn[0] * (hw[0] * 2.0 / cells), col)
	# The pads: gold chevrons pointing the way.
	for pd: Array in tr["pads"]:
		var s0 := float(pd[0])
		var s1 := float(pd[1])
		var k := int(roundi((s0 + s1) * 0.5 / float(tr["ds"]))) % cnt
		var mid := c[k] + nn[k] * float(pd[2])
		var tg := Vector2(nn[k].y, -nn[k].x)
		var w := float(pd[3])
		for m in 3:
			var o := mid + tg * ((s1 - s0) * (m / 3.0 - 0.33))
			var tip := _bpx(o + tg * 0.35)
			_bake.draw_colored_polygon(PackedVector2Array([_bpx(o + nn[k] * w), tip, _bpx(o - nn[k] * w),
					_bpx(o - nn[k] * w + tg * 0.18), _bpx(o + tg * 0.53), _bpx(o + nn[k] * w + tg * 0.18)]), PAD)


func _draw_quad(a: Vector2, u: Vector2, v: Vector2, col: Color) -> void:
	_bake.draw_colored_polygon(PackedVector2Array([_bpx(a), _bpx(a + u), _bpx(a + u + v), _bpx(a + v)]), col)


# --- the frame ----------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not inside or sim == null:
		return
	_t += dt
	if sim.phase != Sim.DONE and not _paused:
		_acc += dt
		var n := 0
		while _acc >= Sim.DT and n < MAX_TICKS:
			_acc -= Sim.DT
			n += 1
			_feed()
			sim.tick()
			_drain()
			if sim.phase == Sim.DONE:
				break
		if n >= MAX_TICKS:
			_acc = 0.0
	elif sim.phase == Sim.DONE:
		_done_t += dt
		if auto != "" and _done_t > 2.0:
			_log_race("back")
			_close()
			return
		if frozen:
			return
		if _done_t >= RESULT_AFTER:
			# The card's one frame, then the picture holds still.
			frozen = true
			_canvas.queue_redraw()
			_pad.queue_redraw()
			_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			return
	cam_at = cam(cam_at, sim.pos[0], sim.vel[0], dt, _plate_box(), _view_m(), _shadows_m())
	_call_t -= dt
	_flash_t -= dt
	_canvas.queue_redraw()
	_pad.queue_redraw()


## The thumbs and keys into the sim's input for chair 0.
func _feed() -> void:
	var steer := 0.0
	if _steer_finger >= 0:
		var d := (_steer_now - _steer_at) / maxf(pt, 0.1)
		if steer_mode == "point":
			if d.length() > POINT_DEAD:
				var want := d.angle()
				steer = clampf(wrapf(want - sim.head[0], -PI, PI) / deg_to_rad(POINT_FULL), -1.0, 1.0)
		else:
			var a := absf(d.x)
			steer = signf(d.x) * clampf((a - SLIDE_DEAD) / (SLIDE_FULL - SLIDE_DEAD), 0.0, 1.0)
	if _key_l != _key_r:
		steer = -1.0 if _key_l else 1.0
	sim.in_steer[0] = steer
	sim.in_kick[0] = _kick_finger >= 0 or _key_kick
	sim.in_item[0] = _item_finger >= 0 or _key_item


func _drain() -> void:
	for e: Dictionary in sim.events:
		_on_event(str(e["name"]), e)
	sim.events.clear()


func _on_event(n: String, e: Dictionary) -> void:
	var me := int(e.get("chair", e.get("a", -1))) == 0 or int(e.get("b", -1)) == 0
	match n:
		"count":
			_snd("thump_soft", -6.0, 0.8 + 0.1 * int(e.get("step", 1)))
		"go":
			_say(_w("go"), Kit.GO, 0.8)
			_cue("start")
			Access.buzz(40, 0.5)
		"start":
			if me:
				match str(e.get("grade", "")):
					"perfect":
						_say(_w("perfect"), Kit.GOLD, 1.0)
						Access.buzz(30, 0.4)
					"early":
						_say(_w("too_early"), Kit.ALERT, 1.0)
				_log("start %s" % str(e.get("grade", "")))
		"kick":
			if me:
				_snd("thump_soft", -10.0, 1.0)
		"rhythm":
			if me:
				_cue("tick")
				_snd("thump_soft", -8.0, 1.25)
				_flash_t = 0.25
				Access.buzz(15, 0.25)
		"wall":
			if me:
				_snd("pong_rim", -4.0, 0.8)
				Access.buzz(35, 0.6)
				if not _hinted_slide and auto == "":
					_hinted_slide = true
					_say(_w("hint_slide"), Kit.LINE, 2.0)
		"spin":
			if me:
				Access.buzz(60, 0.8)
		"pad":
			if me:
				_snd("thump_soft", -6.0, 1.6)
		"lap":
			if me:
				_log("lap %d %.2f s P%d" % [int(e["lap"]), float(e["time"]), int(e["place"])])
		"last_lap":
			_say(_w("last_lap"), Kit.GOLD, 1.2)
			_snd("cafe_bell")
		"finish":
			if me:
				_say(_w("finish"), Kit.GOLD, 1.2)
				_log("finish P%d %.2f s" % [int(e["place"]), float(e["time"])])
		"tray":
			if me:
				_say(_w("item_" + str(e["item"])), Kit.GOLD, 1.0)
				_snd("pong_cup", -6.0, 1.0)
				Access.buzz(12, 0.3)
		"item":
			if me:
				match str(e["item"]):
					"espresso":
						_snd("nitro_whoosh", -4.0, 1.3)
					"notes":
						_snd("scribble", -4.0, 1.0)
					"ooo":
						_snd("watch_beep", 0.0, 1.0)
		"ping":
			if me or 0 in (e.get("targets", []) as Array):
				_cue("ping")
		"hit":
			if me:
				_say(_w("item_" + str(e["by"])), Kit.ALERT, 1.0)
				_snd("stamp", -2.0, 1.0)
				Access.buzz(25, 0.6)
		"shielded":
			if me:
				_say(_w("shielded"), Kit.GO, 0.8)
		"soft":
			if me:
				_say(_w("hz_soft"), Kit.CHALK_D, 1.0)
				_snd("pong_bounce", -4.0, 0.7)
		"cake":
			if me or _on_view(_px(sim.pos[int(e["chair"])]), 0.0):
				_say(_w("hz_cake"), CAKE, 1.2)
				_snd("thump_hard", -6.0, 1.0)
			if me:
				Access.buzz(40, 1.0)
		"lobby_tell":
			_snd("lift_ding" if str(e["kind"]) == "lift" else "scribble", 0.0 if str(e["kind"]) == "lift" else -6.0, 1.0)
		"lobby_on":
			if str(e["kind"]) == "lift":
				_snd("door_swish", -6.0, 1.0)
		"paper":
			if me:
				_say(_w("hz_paper"), Kit.LINE, 1.0)
		"lift":
			if me:
				_say(_w("hz_lift"), Kit.ALERT, 1.0)
				Access.buzz(25, 0.6)
		"fog":
			_say(_w("hz_fog"), Kit.CHALK_D, 1.5)
		"over":
			_done_t = 0.0
			var r := _result_now(-1.0)
			_cue("win" if int(r["place"]) == 1 else "fail")
			_log("over: P%d of %d, %s" % [int(r["place"]), sim.n, "%.2f s" % float(r["time"]) if bool(r["finished"]) else "no finish"])
			finished.emit(r)


func _say(text: String, c: Color, life: float) -> void:
	_call = text
	_call_c = c
	_call_t = life


func _result_now(again_after: float) -> Dictionary:
	if sim == null:
		return _result
	_result = sim.result()
	_result["again_after"] = again_after
	_result["steer"] = steer_mode
	return _result


## The per-race line for F's phone session (critique section 3.4).
func _log_race(how: String) -> void:
	if not log_on or _result.is_empty():
		return
	var again := "%.1f" % _done_t if how == "again" else "-"
	print("chairs: race track=%s feel=%s steer=%s league=%s seed=%d place=%d time=%s best=%s walls=%d spins=%d kicks=%d in_rhythm=%d tow_s=%.1f items=%d/%d hazards=%d start=%s again_after=%s" % [
			track, feel, steer_mode, str(_result.get("league", league)), int(_result.get("seed", 0)), int(_result.get("place", 0)),
			"%.2f" % float(_result["time"]) if bool(_result.get("finished", false)) else "-",
			"%.2f" % float(_result["best_lap"]) if float(_result.get("best_lap", INF)) < INF else "-",
			int((_result["walls"] as PackedInt32Array)[0]), int((_result["spins"] as PackedInt32Array)[0]),
			int(_result.get("kicks", 0)), int(_result.get("in_rhythm", 0)), float(_result.get("tow_s", 0.0)),
			int((_result.get("items_used", PackedInt32Array([0])) as PackedInt32Array)[0]),
			int((_result.get("item_hits", PackedInt32Array([0])) as PackedInt32Array)[0]),
			int((_result.get("hz_hits", PackedInt32Array([0])) as PackedInt32Array)[0]), str(_result.get("start", "")), again])


func _again() -> void:
	_log_race("again")
	start(_seed + 1, true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_paused = true
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_paused = false
		_acc = 0.0


# --- thumbs -------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not inside or sim == null:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			_press(e.index, e.position)
		else:
			_release(e.index)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _steer_finger:
			_steer_now = d.position
			var off := _steer_now - _steer_at
			if steer_mode == "point" and off.length() > POINT_LEASH * pt:
				_steer_at = _steer_now - off.normalized() * POINT_LEASH * pt
		get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.echo:
			return
		match k.keycode:
			KEY_A, KEY_LEFT:
				_key_l = k.pressed
			KEY_D, KEY_RIGHT:
				_key_r = k.pressed
			KEY_SPACE:
				_key_kick = k.pressed
			KEY_E:
				_key_item = k.pressed
			KEY_ESCAPE:
				if k.pressed:
					leave()
			KEY_ENTER:
				if k.pressed and sim.phase == Sim.DONE and _done_t >= RESULT_AFTER:
					_again()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton or event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()


## A finger down at screen `p`: the ✕, the card's buttons, or a zone it keeps until it lifts.
func _press(index: int, p: Vector2) -> void:
	var z := zones(_screen(), pt)
	if (z["quit"] as Rect2).has_point(p):
		leave()
		return
	if sim.phase == Sim.DONE:
		if _done_t >= RESULT_AFTER:
			var c := _to_canvas(p)
			if _again_rect.has_point(c):
				_again()
			elif _back_rect.has_point(c):
				_log_race("back")
				_close()
		return
	# The item disc, carved out of KICK: only with an item held (else the press is a kick).
	if (z["item"] as Rect2).has_point(p) and _item_finger < 0 and sim.items_on and sim.item[0] != "":
		_fingers[index] = "item"
		_item_finger = index
		return
	if (z["steer"] as Rect2).has_point(p) and _steer_finger < 0:
		_fingers[index] = "steer"
		_steer_finger = index
		_steer_at = p
		_steer_now = p
	elif (z["kick"] as Rect2).has_point(p) and _kick_finger < 0:
		_fingers[index] = "kick"
		_kick_finger = index


func _release(index: int) -> void:
	match str(_fingers.get(index, "")):
		"steer":
			_steer_finger = -1
		"kick":
			_kick_finger = -1
		"item":
			_item_finger = -1
	_fingers.erase(index)


func _quit_c() -> Vector2:
	return (zones(_screen(), pt)["quit"] as Rect2).get_center()


func _draw_pad() -> void:
	var qc := _quit_c()
	_pad.draw_circle(qc, 20.0 * pt, Color(0, 0, 0, 0.45))
	var r := 7.0 * pt
	_pad.draw_line(qc - Vector2(r, r), qc + Vector2(r, r), Color(1, 1, 1, 0.95), 2.5 * pt)
	_pad.draw_line(qc + Vector2(-r, r), qc + Vector2(r, -r), Color(1, 1, 1, 0.95), 2.5 * pt)


# --- drawing --------------------------------------------------------------------------------------

## Rects this frame would draw (the dry pen): the budget's measure.
func count_rects() -> int:
	var keep := _pen.ci
	_pen.ci = null
	_pen.rects = 0
	_draw_scene()
	var n := _pen.rects
	_pen.ci = keep
	return n


func _px(p: Vector2) -> Vector2:
	return (p - cam_at) * zoom + Vector2(W, H) * 0.5


func _draw_scene() -> void:
	var p := _pen
	p.rects = 0
	p.rect(0, 0, W, H, Kit.VOID)
	if sim == null:
		return
	if p.ci != null and _bake_vp != null:
		p.ci.draw_texture(_bake_vp.get_texture(), _px(_bake_origin).round())
	_draw_floor_things()
	_draw_chairs()
	_draw_chair_marks()
	if sim.phase == Sim.DONE and _done_t >= RESULT_AFTER:
		_draw_card()
		return
	_draw_hud()


func _draw_chairs() -> void:
	var p := _pen
	var size := maxf(6.0, sim.radius * 2.0 * zoom)
	var half := size * 0.5
	# Rivals first, the player's chair on top.
	for k in sim.n:
		var i := (k + 1) % sim.n
		var c := _px(sim.pos[i])
		if c.x < -size or c.x > W + size or c.y < -size or c.y > H + size:
			continue
		var nose := Vector2.from_angle(sim.head[i]) * half * 0.9
		if i == 0:
			p.rect(c.x - half - 1, c.y - half - 1, size + 2, size + 2, Kit.LINE)
		p.rect(c.x - half, c.y - half, size, size, _cols[i])
		p.rect(c.x + nose.x - 1.5, c.y + nose.y - 1.5, 3, 3, Kit.INK)
		if i == 0:
			# The chevron over the player's chair.
			p.rect(c.x - 1, c.y - half - 6, 2, 2, Kit.LINE)
			p.rect(c.x - 3, c.y - half - 8, 2, 2, Kit.LINE)
			p.rect(c.x + 1, c.y - half - 8, 2, 2, Kit.LINE)
		elif _t > HINT_S or sim.phase == Sim.DONE:
			p.stamp(_tags[i], c.x, c.y - half - 9, _cols[i], 1, true)


## PR 2b: what lies on the floor, under the chairs: lap 3's fog first (under the trays and notes too,
## critique-2 item 8), the trays, the patches, the soft props, the cake, the paper and the person.
func _draw_floor_things() -> void:
	var p := _pen
	var z := zoom
	if sim.hazards_on and sim.fog:
		var fr: Array = (sim._hz.get("fog", {}) as Dictionary).get("rect", [])
		if fr.size() == 4:
			var a := _px(Vector2(float(fr[0]), float(fr[1])))
			var b := _px(Vector2(float(fr[2]), float(fr[3])))
			p.rect(a.x, a.y, b.x - a.x, b.y - a.y, Color(FOG, minf(0.35, float((sim._hz["fog"] as Dictionary).get("alpha", 0.3)))))
	if sim.items_on:
		var k := posmod(roundi(sim.tray_s / sim.ds), sim.count)
		for t: Array in sim.trays:
			var c := _px(sim.cx[k] + sim.nx[k] * float(t[0]))
			var ready := float(t[1]) <= sim.race_t
			p.rect(c.x - 0.25 * z, c.y - 0.25 * z, 0.5 * z, 0.5 * z, Kit.LINE if ready else Kit.SLATE_L)
			if ready:
				p.rect(c.x - 0.15 * z, c.y - 0.1 * z, 0.3 * z, 0.08 * z, Kit.CHALK_D)
		var pr := float((sim._it.get("notes", {}) as Dictionary).get("patch_r", 0.6))
		for q: Dictionary in sim.patches:
			var c := _px(q["pos"])
			if _on_view(c, pr * z):
				p.rect(c.x - pr * z * 0.8, c.y - pr * z * 0.8, pr * z * 1.6, pr * z * 1.6, NOTE)
	if not sim.hazards_on:
		return
	for q: Dictionary in sim.soft:
		var c := _px(q["pos"])
		var r := float(q["r"]) * z
		if not _on_view(c, r):
			continue
		var col := NOTE if str(q["id"]) == "wet_floor" else FICUS
		if bool(q["down"]):
			p.rect(c.x - r, c.y - r * 0.3, r * 2.0, r * 0.6, col.darkened(0.4))
		else:
			p.rect(c.x - r, c.y - r, r * 2.0, r * 2.0, col)
			p.rect(c.x - r * 0.3, c.y - r * 1.6, r * 0.6, r * 0.6, col.lightened(0.3))
	if sim._cake_at >= 0:
		var bb: Dictionary = sim.bends[int((sim._hz.get("cake", {}) as Dictionary).get("bend", 0))]
		var k := sim._cake_at
		var c := _px(sim.cx[k] + sim.nx[k] * float(bb["sign"]) * (sim.hwx[k] + 0.35))
		for t in sim.cake_left:
			var w := (0.9 - 0.2 * t) * z
			p.rect(c.x - w * 0.5, c.y - (t + 1) * 0.22 * z, w, 0.22 * z, CAKE if t % 2 == 0 else Kit.LINE)
	if sim.lobby_now.is_empty():
		return
	var lb: Dictionary = sim._hz.get("lobby", {})
	var on := sim.race_t >= float(sim.lobby_now["on"])
	if str(sim.lobby_now["kind"]) == "paper":
		var s0 := float(lb.get("s0", 0.0))
		var s1 := float(lb.get("s1", 0.0))
		var pp: Dictionary = sim._hz.get("paper", {})
		var lat1 := float(pp.get("lat1", 0.0))
		for j in 6:
			var f := (j + 0.5) / 6.0
			var k := posmod(roundi(lerpf(s0, s1, f) / sim.ds), sim.count)
			var hw := sim.hwx[k]
			var latj := lerpf(-hw + 0.3, lat1 - 0.2, fposmod(f * 3.7, 1.0))
			var c := _px(sim.cx[k] + sim.nx[k] * latj)
			if not on:
				# The tell: the sheets in the air, coming down from the printer on the inner side.
				var left := (float(sim.lobby_now["on"]) - sim.race_t) / maxf(float(pp.get("tell", 1.5)), 0.1)
				c = c.lerp(_px(sim.cx[k] + sim.nx[k] * (hw + 1.0)), clampf(left, 0.0, 1.0))
			p.rect(c.x - 0.2 * z, c.y - 0.14 * z, 0.4 * z, 0.28 * z, Kit.LINE)
	else:
		var c := _px(sim.lift_at())
		if on:
			p.rect(c.x - 0.25 * z, c.y - 0.25 * z, 0.5 * z, 0.5 * z, Kit.COBALT_L)
			p.rect(c.x - 0.15 * z, c.y - 0.45 * z, 0.3 * z, 0.25 * z, Kit.PEARL)
		elif not _on_view(c, 0.0):
			# The tell off screen: a gold arrow at the view's edge, towards the lift.
			var e := Vector2(clampf(c.x, 6.0, W - 6.0), clampf(c.y, 6.0, H - 6.0))
			var d := (c - e).normalized()
			p.rect(e.x - 2, e.y - 2, 4, 4, Kit.GOLD)
			p.rect(e.x + d.x * 3 - 1, e.y + d.y * 3 - 1, 2, 2, Kit.GOLD)
		else:
			p.rect(c.x - 0.2 * z, c.y - 0.2 * z, 0.4 * z, 0.4 * z, Kit.GOLD)


func _on_view(c: Vector2, r: float) -> bool:
	return c.x >= -r and c.x <= W + r and c.y >= -r and c.y <= H + r


## PR 2b: over the chairs: an envelope while a Reply All is on its way, a ring in Out of Office, a red
## dot while slowed.
func _draw_chair_marks() -> void:
	if not sim.items_on and not sim.hazards_on:
		return
	var p := _pen
	var size := maxf(6.0, sim.radius * 2.0 * zoom)
	var half := size * 0.5
	for i in sim.n:
		if i == 0 and sim.parked:
			continue
		var c := _px(sim.pos[i])
		if not _on_view(c, size):
			continue
		if sim.ping_t[i] > 0.0:
			p.rect(c.x - 4, c.y - half - 16, 8, 5, Kit.LINE)
			p.rect(c.x - 3, c.y - half - 15, 6, 1, Kit.INK)
		if sim.shield_t[i] > 0.0:
			p.frame(c.x - half - 3, c.y - half - 3, size + 6, size + 6, Kit.GO)
		if sim.slow_t[i] > 0.0 or sim.grip_t[i] > 0.0:
			p.rect(c.x + half, c.y - half - 2, 3, 3, Kit.ALERT)


## PR 2b: the item disc on the KICK thumb's arc (critique-2 item 9): the held item's name in it.
func _draw_item_disc() -> void:
	if not sim.items_on:
		return
	var p := _pen
	var r: Rect2 = zones(_screen(), pt)["item"]
	var a := _to_canvas(r.position)
	var b := _to_canvas(r.end)
	var it := sim.item[0]
	p.card(a.x, a.y, b.x - a.x, b.y - a.y, Color(Kit.INK, 0.7), Kit.GOLD if it != "" else Kit.SLATE_L)
	if it != "":
		# The item's mark in the disc, its name over it (the name is wider than the disc).
		var c := (a + b) * 0.5
		var w := (b.x - a.x) * 0.4
		p.rect(c.x - w * 0.5, c.y - w * 0.5, w, w, ITEM_COL.get(it, Kit.LINE))
		p.stamp(_w("item_" + it), c.x, a.y - 9.0, Kit.GOLD, 1, true)


func _draw_hud() -> void:
	var p := _pen
	var safe := _safe_canvas()
	var x := safe.x + 4.0
	p.stamp(_w("place") % sim.place_of(0), x, 2, Kit.LINE, 2)
	var lap_words := _w("lap") % [sim.lap_of(0), sim.laps]
	p.stamp(lap_words, x, 21, Kit.CHALK_D, 1)
	var clock := maxf(0.0, sim.race_t)
	p.stamp("%d:%04.1f" % [int(clock) / 60, fmod(clock, 60.0)], W * 0.5, 4, Kit.LINE, 1, true)
	if sim.feel == "roll":
		var bx := x
		p.stamp(_w("coffee"), bx, 31, Kit.CHALK_D, 1)
		var bw := 40.0
		p.rect(bx, 41, bw, 3, Kit.SLATE_D)
		p.rect(bx, 41, bw * sim.coffee[0], 3, Kit.ALERT if sim.dry[0] else Kit.AMBER)
	if sim.phase == Sim.GRID:
		var lit := sim.leds()
		for k in 3:
			p.rect(W * 0.5 - 16 + k * 12, 16, 8, 5, Kit.ALERT if k < lit else Kit.SLATE_L)
		# The league on the grid (the DEV page's ladder, PR 2a).
		p.stamp(_w("league_" + sim.league), W * 0.5, 24, Kit.CHALK_D, 1, true)
	_draw_item_disc()
	if _flash_t > 0.0:
		p.stamp(_w("in_time"), W - safe.y - 4, H - 46, Kit.GOLD, 1, true)
	if _call_t > 0.0 and _call != "":
		p.stamp(_call, W * 0.5, 30, _call_c, 2, true)
	if _t < HINT_S and auto == "":
		var z := zones(_screen(), pt)
		var sc := _to_canvas((z["steer"] as Rect2).get_center())
		var kc := _to_canvas((z["kick"] as Rect2).get_center())
		p.stamp(_w("hint_steer"), sc.x, H - 40, Kit.CHALK_D, 1, true)
		p.stamp(_w("hint_kick" if sim.feel == "kick" else "hint_coffee"), minf(kc.x, W - 70), H - 40, Kit.CHALK_D, 1, true)


## The safe area's left and right insets on the canvas.
func _safe_canvas() -> Vector2:
	var s := _screen()
	var safe: Rect2 = ScreenPoints.measure(s)["safe"]
	var a := _to_canvas(safe.position)
	var b := _to_canvas(safe.end)
	return Vector2(maxf(0.0, a.x), maxf(0.0, W - b.x))


## The card at the finish: the gap first, the laps (the best gold), AGAIN under the right thumb, BACK.
func _draw_card() -> void:
	var p := _pen
	var r := _result
	var cw := 240.0
	var ch := 98.0
	var x0 := (W - cw) * 0.5
	var y0 := 34.0
	p.card(x0, y0, cw, ch, Color(Kit.INK, 0.94), Kit.CHALK_D)
	var head := _w("no_finish")
	if bool(r.get("finished", false)):
		var g: Array = r.get("gap", [0.0, -1])
		var who := ""
		if int(g[1]) > 0:
			var b := Sim.bot(sim.ids[int(g[1])])
			var nm: Array = b.get("short", b.get("name", ["", ""]))
			who = Lang.pick(str(nm[0]), str(nm[1])) if nm.size() == 2 else ""
		var secs := "%.1f" % float(g[0])
		if int(r["place"]) == 1:
			head = _w("gap_ahead") % [secs, who]
		else:
			head = _w("gap_behind") % [int(r["place"]), secs, who]
	p.text(head, W * 0.5, y0 + 6, Kit.GOLD if int(r.get("place", 0)) == 1 else Kit.LINE, 1, true)
	var laps: PackedFloat64Array = r.get("laps", PackedFloat64Array())
	var best := INF
	for t in laps:
		best = minf(best, t)
	var y := y0 + 22.0
	if laps.size() <= 3:
		for li in laps.size():
			var t := laps[li]
			p.text("%d  %.2f" % [li + 1, t], W * 0.5, y, Kit.GOLD if t == best else Kit.CHALK_D, 1, true)
			y += 10.0
	else:
		# The oval's seven: the best in gold, the last beside it.
		p.text("%d  %.2f" % [laps.find(best) + 1, best], W * 0.5 - 30, y, Kit.GOLD, 1, true)
		p.text("%d  %.2f" % [laps.size(), laps[laps.size() - 1]], W * 0.5 + 30, y, Kit.CHALK_D, 1, true)
	var z := zones(_screen(), pt)
	var kc := _to_canvas((z["kick"] as Rect2).get_center())
	var sc := _to_canvas((z["steer"] as Rect2).get_center())
	var bw := 74.0
	_again_rect = Rect2(clampf(kc.x - bw * 0.5, 0, W - bw), H - 58, bw, 30)
	_back_rect = Rect2(clampf(sc.x - bw * 0.5, 0, W - bw), H - 58, bw, 30)
	p.button(_again_rect.position.x, _again_rect.position.y, bw, _w("again"), true, 30)
	p.button(_back_rect.position.x, _back_rect.position.y, bw, _w("back"), false, 30)
