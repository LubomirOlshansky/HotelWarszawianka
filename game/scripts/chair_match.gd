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
## PR 2c, the look and the words (chair-race.md 13.2 B, E, F, G; critique-2 items 9, 12, 13, 14): the static
## layer is floor 45 (chair_art.gd: Wola below the glass, the navy carpet, the lighter track between grey
## partitions, the desks, the lift core with the bank's mark, the kitchen, the cake table, the glass
## rooms, all from the track's `dress` list) and an atlas baked with it, so every mover is one stamp:
## the six riders (8 headings, a kick frame, the spin cycling the headings, castor spray over 20° of
## slip, a gold streak on a boost), the coworkers cheering (arms up 1.2 s as the leader or the player
## passes within CHEER_M m, CHEER_MAX at most) and the kitchen hanging its heads after the cake, the
## items and hazards as sprites, a crowd bubble now and then, a rival's word when it passes you or you
## pass it, the rhythm ring round your chair while you tap. The first countdown of a session opens on
## the whole floor and closes in (the mockup's picture, critique-2 item 12). The HUD gains the
## evacuation-plan minimap left of the ✕ and the callout strip bottom centre (two rows of 26 at most,
## dialogue.json `chair_race`, `chair_grid`). The words come from dialogue.json through `talk`
## (dialogue.gd `line`); the labels from chair_race.json `ui`. Sounds are existing shots and cues
## (13.2 F); the radio ducks under the race (`Sfx.DUCKS` "chairs").
##
## The card (13.2 G): your place, the gap to the next chair MEASURED (critique-2 item 14: after your
## finish the race runs on, undrawn, until that chair is in or `card.run_on` s, `run_on()`), the cost
## line in seconds (a wall, an item hit and a hazard measured here from the speed lost until it is back;
## the rhythm and the start from B2's seconds in chair_race.json `card`; the largest shows), the laps
## (the best gold), the result line, AGAIN and BACK. AGAIN arms only once every finger has lifted and
## ARM_S s have passed since the card drew, filling while it arms (critique-2 item 13).
##
## PR 3a, the visit (chair-race.md 13.9): with `visit` on, the card's buttons read REMATCH and LIFT DOWN,
## `started` tells chair_race.gd each race's GO (a paid slot is taken there), and the payslip
## (`slip`, filled by chair_race.gd from the `finished` signal before the card draws) stands beside the
## card on paper: BASE, DISCRETIONARY BONUS, the league's first win, the COFFEE FUND, TOTAL, or the spent
## budget; the record headline (REKORD −0,12 S) sits in the card's band.
##
## PR 3b, after hours (chair-race.md 13.12): with `after` on, the race is a session alone: one chair, no items,
## hazards, coworkers or PA, chair_race.json `after_hours` `laps` laps, the sim recording the ghost. The pale
## ghost of the best lap (`ghost`, from the save, replaced by a faster lap of this session at its line) rides
## the lap with you; each line says the gap to it (DUCH -0,34 S); the band shows the next medal of the
## league's `targets`; the card heads with the best lap and its slip is the medal slip. `skin` (the chair
## picked in the lobby) draws chair 0 from skins.png and pitches its kick.
##
## Cost: while it plays the city's 3D is off (GameCtx.city_drawn): one canvas of about 467 x 216 px, two
## textured rects (the floor, drawn once a race) plus at most 300 rects or stamps a frame (C11), one small
## native Control. Nothing allocated a frame but the sim's events and the words' stamps.

const Table := preload("res://scripts/chair_table.gd")
const Sim := preload("res://scripts/chair_sim.gd")
const Kit := preload("res://scripts/pixel_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Access := preload("res://scripts/access.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Art := preload("res://scripts/chair_art.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Ghost := preload("res://scripts/chair_ghost.gd")
const Gamepad := preload("res://scripts/gamepad.gd")

## The HUD's canvas (the words, the card, the touch zones: 216 rows, padel's and pong's) and the
## race's own world canvas over it (13.10 the look upgrade: WH rows, about 3 screen px a canvas px on a
## 2532 x 1170 phone; both as wide as the screen's aspect).
const H := 216
const MIN_W := 384
const WH := 390
const MIN_WW := 694
## The floor's projection (chair_art.gd): depth into the room per px across.
const DEPTH := 0.75
const MAX_TICKS := 4
## The camera: lead (s of velocity), the chair's least distance from the view's edge (m), how far the
## view may run past the plate's east and west ends (m), the smoothing rate (1/s), the thumb shadows (pt).
const LEAD := 1.0
const MARGIN := 2.5
## Pass 2: the chair kept this far below the view's top edge (m into the room).
const TOP_M := 8.0
const RUN_OFF := 8.0
const SKY_M := 7.5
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
const ZOOM_DEFAULT := Table.ZOOM_DEFAULT
## The zoom flag's range (world canvas px a metre across).
const ZOOM_MIN := Table.ZOOM_MIN
const ZOOM_MAX := Table.ZOOM_MAX
## The player's chair, the static layer's colours.
const ME := Kit.US
## Lap 3's fog (alpha from the track's data).
const FOG := Kit.GLASS_C
## PR 2c: the first countdown's whole-floor shot (s held, s to close in).
const OVERVIEW_HOLD := 0.8
const OVERVIEW_EASE := 0.8
## PR 2c, the crowd: arms up CHEER_S s as the leader or the player passes within CHEER_M m (again after
## CHEER_GAP s), CHEER_MAX at once; a bubble over a coworker in view every CROWD_EVERY s for CROWD_S s.
const CHEER_M := 8.0
const CHEER_S := 1.2
const CHEER_GAP := 2.5
const CHEER_MAX := 12
const CROWD_EVERY := 6.0
const CROWD_S := 2.5
## A rival's word as it passes you or you pass it (s on screen, s at least between two).
const PASS_S := 1.6
const PASS_GAP := 3.0
## The callout strip: two rows of STRIP_ROW characters at most (C9 checks the words).
const STRIP_ROW := 26
## Pass 3: the pack's view-only spread (a share of a rider's cell width) and its easing a second.
const SPREAD_MAX := 0.16
const SPREAD_EASE := 10.0
## Pass 3: a corner's name shows CORNER_S s on lap 1; the floor's PA speaks every PA_EVERY s from PA_FIRST
## when the strip is free.
const CORNER_S := 1.4
const PA_FIRST := 14.0
const PA_EVERY := 21.0
## Pass 2: the HUD's top band (HUD rows): the place, the lap, the clock and the minimap live in it, so
## none of them sits on the room (the sign on the north wall is drawn below it on the window straight).
const BAND := 34.0
## Critique-2 item 13: AGAIN arms ARM_S s after the card drew, once every finger is up.
const ARM_S := 0.8
## PR 3a: the payslip's width beside the card (canvas px).
const SLIP_W := 150.0
## The rhythm ring shows for this long after your last tap (a held thumb has no rhythm to show).
const TAP_SHOW := 1.5

## A race ended (its result: chair_sim.gd `result()` plus "again_after").
signal finished(result: Dictionary)
## The view handed back (BACK, the ✕).
signal closed
## PR 3a: a race begins (`again`: a rematch from the card), so chair_race.gd takes the day's slot at GO.
signal started(again: bool)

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
## PR 3a: a visit through the staff door (REMATCH / LIFT DOWN, the payslip) rather than the DEV page's race.
var visit := false
## PR 3a: a scripted race's card stays up (--chairs=...:bot:hold, the payslip's shots) instead of closing 2 s after.
var hold_card := false
## PR 3b: an after-hours session, the ghost to beat ([] none) and its lap time, the league's medal times
## [bronze, silver, gold], the player's chair and its kick's pitch.
var after := false
var ghost := PackedByteArray()
var ghost_t := INF
var targets: Array = []
var skin := "office"
var _pitch := 1.0
var _ghost_gap := ""
## PR 3a: the payslip and the record headline for the card, set by chair_race.gd on `finished`:
## {"rows": [[ui key, zł]], "spent": bool, "quit": bool, "total": int, "record": String}; {} for none.
var slip: Dictionary = {}
var sim: Sim
## (name, gain_db, pitch) -> void: a one-shot (sfx.gd play); (name) -> void: a UI cue (hud.gd cue).
var sound := Callable()
var cue := Callable()
var W := MIN_W
var WW := MIN_WW
## The camera's centre (m) and the view's size (m).
var cam_at := Vector2.ZERO
## PR 2c: the clock's hour (the sky over Wola), the talk (dialogue.gd: `line(group, tag)`; null: no words).
var hour := 12.0
var talk: Node

var _layer: CanvasLayer
var _vp: SubViewport
var _canvas: Node2D
var _tex: TextureRect
var _hvp: SubViewport
var _hud: Node2D
var _htex: TextureRect
var _pad: Control
var _pen: Kit
var _hpen: Kit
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
var _pad_kick := false
var _pad_item := false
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
## 3.5: the card's text is many rects, so it is drawn one time, not every frame; once more when AGAIN arms).
var frozen := false
## PR 2c: the floor's art and atlas, and the bake's time (ms) on this machine.
var _art := Art.new()
var bake_ms := 0.0
## The view's zoom and centre this frame (the overview eases them to `zoom` and `cam_at`).
var _vz := ZOOM_DEFAULT
var _vc := Vector2.ZERO
var _overview := false
## The crowd: when each coworker's arms come down, when it may cheer again; the kitchen after the cake.
var _cheer := PackedFloat64Array()
var _cheer_next := PackedFloat64Array()
var _slump := false
var _crowd_t := 0.0
var _bubble := ""
var _bubble_at := -1
var _bubble_t := 0.0
## A rival's word: its chair, the words, until when; the player's place last frame.
var _pass_chair := -1
var _pass_text := ""
## The HUD boxes placed this frame (pass 2: tags, words and the bubble never overlap).
var _taken: Array[Rect2] = []
var _pass_t := 0.0
var _pass_next := 0.0
var _was_place := 0
## Pass 3, the pack: each chair's view-only nudge (world canvas px) so riders that stand on one another
## on screen part a little; eased, never more than SPREAD_MAX x a rider's width.
var _spread := PackedVector2Array()
## Pass 3: the next corner name to call on lap 1 (an index of the tour's `corners`), the next PA line's time.
var _corner_i := 0
var _pa_next := 0.0
## The callout strip: its words (rows split by a newline), colour, seconds left.
var _strip := ""
var _strip_c := Kit.LINE
var _strip_t := 0.0
## Seconds since the last tap on KICK (the rhythm ring).
var _tap_t := INF
## The card: seconds since it drew, AGAIN armed (critique-2 item 13).
var _card_t := 0.0
var _armed := false
## Critique-2 item 14: the race ran on after your finish; its events are not played.
var _ran_on := false
var _quiet := false
## The cost line's measures: the speed before this tick, the open loss (its kind, the speed to get back
## to, its seconds, the seconds lost so far), the seconds lost by kind and the counts.
var _pre_v := 0.0
var _loss_kind := ""
var _loss_v0 := 0.0
var _loss_t := 0.0
var _loss_acc := 0.0
var _lost := {"walls": 0.0, "inbox": 0.0, "office": 0.0}
var _walls_n := 0
var _hits_n := 0
var _office_n := 0


func _ready() -> void:
	set_process(false)


# --- in and out ---------------------------------------------------------------------------------

## A race: `seed_value` (0: a random one), a rematch's short countdown with `again`.
func start(seed_value := 0, again := false) -> void:
	Art.sheets_in()
	if _layer == null:
		_build()
	_seed = seed_value if seed_value != 0 else randi() % 1000000 + 1
	# Critique-2 item 14: the race runs on past your finish (run_on() stops it), so the gap is measured.
	var opts := {"track": track, "feel": feel, "league": league, "rematch": again, "items": items, "hazards": hazards,
			"to_end": true}
	if auto != "":
		opts["player"] = Sim.script(auto)
	if after:
		var ah: Dictionary = Sim.table().get("after_hours", {})
		opts.merge({"chairs": 1, "items": false, "hazards": false, "laps": int(ah.get("laps", 5)), "ghost": true}, true)
	var sk: Dictionary = (Sim.table().get("skins", {}) as Dictionary).get(skin, {})
	_pitch = float(sk.get("pitch", 1.0))
	_art.skin_row = Art.skin_row_of(skin) if Art.skins_tex() != null else -1
	_ghost_gap = ""
	sim = Sim.new(_seed, opts)
	_cols.clear()
	_tags.clear()
	for i in sim.n:
		var b := Sim.bot(sim.ids[i])
		_cols.append(ME if i == 0 else Color(str(b.get("colour", "#e2e6ea"))))
		_tags.append(str(b.get("tag", "")))
	_overview = not again and _races == 0 and not after
	_cheer = PackedFloat64Array()
	_cheer_next = PackedFloat64Array()
	_slump = false
	_crowd_t = CROWD_EVERY * 0.5
	_bubble_t = 0.0
	_pass_t = 0.0
	_pass_next = 0.0
	_was_place = 0
	_strip_t = 0.0
	_spread = PackedVector2Array()
	_spread.resize(sim.n)
	_corner_i = 0
	_pa_next = PA_FIRST
	_tap_t = INF
	_card_t = 0.0
	_armed = false
	_ran_on = false
	_quiet = false
	_loss_t = -1.0
	_lost = {"walls": 0.0, "inbox": 0.0, "office": 0.0}
	_walls_n = 0
	_hits_n = 0
	_office_n = 0
	if not inside:
		Sfx.duck("chairs")
	_acc = 0.0
	_t = 0.0
	_done_t = -1.0
	_result = {}
	slip = {}
	_call = ""
	_release_controls()
	frozen = false
	_vp_mode(SubViewport.UPDATE_ALWAYS)
	inside = true
	_layer.visible = true
	_resize()
	_bake_track()
	if after:
		_art.crowd.clear()  # PR 3b: after 21:00 the floor is empty
	_cheer.resize(_art.crowd.size())
	_cheer.fill(-1.0)
	_cheer_next.resize(_art.crowd.size())
	_cheer_next.fill(0.0)
	cam_at = sim.pos[0]
	var view := _view_m()
	for i in 30:
		cam_at = cam(cam_at, sim.pos[0], Vector2.ZERO, 0.1, _plate_box(), view, _shadows_m(), sign_m(track))
	_vz = zoom
	_vc = cam_at
	_races += 1
	if _races == 1 and not again and not after:
		# The grid's line, under the first countdown only (13.2 E): one rival's.
		var who := sim.ids[1 + randi() % (sim.n - 1)] if sim.n > 1 else ""
		_strip_line("chair_grid", who, _cols[maxi(0, sim.ids.find(who))], 2.4)
	set_process(true)
	started.emit(again)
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
	elif _done_t >= 0.0:
		_log_race("back")
	_close()


func _close() -> void:
	Sfx.release("chairs")
	inside = false
	set_process(false)
	_release_controls()
	sim = null
	_teardown()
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

## The player left the floor: the view's viewports, the baked room and the art sheets go, so nothing of
## the race stays resident in the city (the next start() builds and bakes again, ~10-15 ms).
func _teardown() -> void:
	if _layer == null:
		return
	var vp := get_viewport()
	if vp != null and vp.size_changed.is_connected(_resize):
		vp.size_changed.disconnect(_resize)
	for n: Node in [_layer, _vp, _hvp, _bake_vp]:
		if n != null:
			n.queue_free()
	_layer = null
	_vp = null
	_canvas = null
	_tex = null
	_hvp = null
	_hud = null
	_htex = null
	_pad = null
	_pen = null
	_hpen = null
	_bake_vp = null
	_bake = null
	_baked_for = ""
	_art = Art.new()
	Art.sheets_out()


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
	_hvp = SubViewport.new()
	_hvp.size = Vector2i(MIN_W, H)
	_hvp.disable_3d = true
	_hvp.transparent_bg = true
	_hvp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_hvp.snap_2d_transforms_to_pixel = true
	_hvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_hvp)
	_hud = Node2D.new()
	_hud.draw.connect(_draw_hud_layer)
	_hvp.add_child(_hud)
	_hpen = Kit.new(_hud)
	_bake_vp = SubViewport.new()
	_bake_vp.disable_3d = true
	_bake_vp.transparent_bg = true
	_bake_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_bake_vp)
	_bake = Node2D.new()
	_bake.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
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
	_htex = TextureRect.new()
	_htex.texture = _hvp.get_texture()
	_htex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_htex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_htex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_htex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_htex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_htex)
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
	WW = world_w(_screen())
	_vp.size = Vector2i(WW, WH)
	_hvp.size = Vector2i(W, H)


## Both viewports' update mode (the card holds the picture still).
func _vp_mode(m: SubViewport.UpdateMode) -> void:
	_vp.render_target_update_mode = m
	_hvp.render_target_update_mode = m


## The HUD canvas's width for a screen of `s` px (216 rows, at least MIN_W wide).
static func canvas_w(s: Vector2) -> int:
	return maxi(MIN_W, int(round(H * s.x / maxf(s.y, 1.0))))


## The world canvas's width for a screen of `s` px (WH rows, at least MIN_WW wide).
static func world_w(s: Vector2) -> int:
	return maxi(MIN_WW, int(round(WH * s.x / maxf(s.y, 1.0))))


## Screen px `p` as world canvas px (KEEP_ASPECT_COVERED).
static func to_world(s: Vector2, p: Vector2) -> Vector2:
	var w := world_w(s)
	var k := maxf(s.y / float(WH), s.x / float(w))
	return Vector2((p.x - (s.x - w * k) * 0.5) / k, (p.y - (s.y - WH * k) * 0.5) / k)


## The view's size in metres (across and into the room) on a screen of `s` px at `zoom_px`.
static func view_m(s: Vector2, zoom_px: float) -> Vector2:
	return Vector2(world_w(s) / zoom_px, WH / (zoom_px * DEPTH))


## Screen px `p` on a screen of `s` px as canvas px (KEEP_ASPECT_COVERED).
static func to_canvas(s: Vector2, p: Vector2) -> Vector2:
	var w := canvas_w(s)
	var k := maxf(s.y / float(H), s.x / float(w))
	return Vector2((p.x - (s.x - w * k) * 0.5) / k, (p.y - (s.y - H * k) * 0.5) / k)


## The thumb shadows in view metres from the view's top left, on a screen of `s` px at `zoom_px`.
static func shadows_m(s: Vector2, pt_px: float, zoom_px: float) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r: Rect2 in thumb_shadows(s, pt_px):
		var a := to_world(s, r.position) / Vector2(zoom_px, zoom_px * DEPTH)
		var b := to_world(s, r.end) / Vector2(zoom_px, zoom_px * DEPTH)
		out.append(Rect2(a, b - a))
	return out


func _to_canvas(p: Vector2) -> Vector2:
	return to_canvas(_screen(), p)


func _view_m() -> Vector2:
	return Vector2(WW / zoom, WH / (zoom * DEPTH))


func _plate_box() -> Rect2:
	return plate_box(track)


## Track `id`'s bank sign in the camera's metres (Art.sign_box), which the camera keeps out of the band.
static func sign_m(id: String) -> Rect2:
	return Art.sign_box(Sim.track(id)["plate"])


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
## widened RUN_OFF m east and west and SKY_M m north (centred where the box is narrower than the view); and the chair and
## its point 1 s ahead moved up out of the thumb `shadows` (rects in view metres from its top left).
static func cam(prev: Vector2, pos: Vector2, vel: Vector2, dt: float, plate: Rect2, view: Vector2, shadows: Array[Rect2],
		sign: Rect2 = Rect2()) -> Vector2:
	var half := view * 0.5
	var aim := pos + vel * LEAD
	# Pass 2: the bank's sign never sits in the HUD's band (under the place numeral): while it is in
	# view across, the aim moves to the nearer of "the sign just under the band" and "the sign just over
	# the view's top"; the lerp eases the change and the chair's margins below still win.
	if sign.size.x > 0.0 and absf(aim.x - sign.get_center().x) < half.x + sign.size.x * 0.5 + 1.0:
		var band := view.y * (BAND + 2.0) / H
		var under := sign.position.y + half.y - band
		var over := sign.end.y + half.y
		# Only an exit the chair's own margins (below) allow: on the window straight that is "under".
		var hi := pos.y + half.y - minf(TOP_M, half.y * 1.2)
		var lo := pos.y - half.y + minf(MARGIN, half.y * 0.5)
		var ok_u := under >= lo and under <= hi
		var ok_o := over >= lo and over <= hi
		if aim.y > under and aim.y < over and (ok_u or ok_o):
			aim.y = under if ok_u and (not ok_o or aim.y - under < over - aim.y) else over
	var c := prev.lerp(aim, 1.0 - exp(-CAM_RATE * dt))
	# PR 2c (critique-2 item 12): SKY_M m past the plate's north edge too, so Wola is the window
	# straight's backdrop and the HUD sits over the city, not over the track.
	var lo := plate.position - Vector2(RUN_OFF, SKY_M)
	var hi := plate.end + Vector2(RUN_OFF, 0.0)
	for k in 2:
		if hi[k] - lo[k] <= view[k]:
			c[k] = (lo[k] + hi[k]) * 0.5
		else:
			c[k] = clampf(c[k], lo[k] + half[k], hi[k] - half[k])
	# The chair inside the margin wins over the plate.
	for k in 2:
		var m := minf(MARGIN, half[k] * 0.5)
		# Pass 2: TOP_M m clear above the chair (its rider stands 4.6 m of floor tall on screen, the HUD's
		# band covers the view's top, and on the window straight the wall's sign shows under the band).
		var top_m := minf(TOP_M, half[k] * 1.2) if k == 1 else m
		c[k] = clampf(c[k], pos[k] - half[k] + m, pos[k] + half[k] - top_m)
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

## Floor 45 and the movers' atlas drawn once into a texture (critique item 12; chair_art.gd), again only
## when the track, the zoom, the sky or the chairs change. A dry pass first lays out the crowd and the
## atlas now (the texture itself renders on the next frame).
func _bake_track() -> void:
	var key := "%s@%.1f@%s@%s@%s" % [track, zoom, _sky(), ",".join(sim.ids), Lang.is_en()]
	if _baked_for == key:
		return
	_baked_for = key
	_art.layout(track, zoom)
	_art.bake(null, track, hour, _w, sim.ids, _cols)
	_bake_origin = _art.box.position
	_bake_vp.size = _art.size_px
	_bake.queue_redraw()
	_bake_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


## The sky's kind by the clock: the bake is drawn again when it changes.
func _sky() -> String:
	if hour < 5.5 or hour >= 20.5:
		return "night"
	return "dusk" if hour < 7.5 or hour >= 17.5 else "day"


func _draw_static() -> void:
	if sim == null:
		return
	var t0 := Time.get_ticks_usec()
	_art.bake(_bake, track, hour, _w, sim.ids, _cols)
	if after:
		_art.crowd.clear()  # the bake records the crowd again: after hours it stays empty
	bake_ms = (Time.get_ticks_usec() - t0) / 1000.0
	_log("bake %s %dx%d px: %.1f ms" % [track, _art.size_px.x, _art.size_px.y, bake_ms])


# --- the frame ----------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not inside or sim == null:
		return
	_t += dt
	_tap_t += dt
	if sim.phase != Sim.DONE and not _paused:
		_acc += dt
		var n := 0
		while _acc >= Sim.DT and n < MAX_TICKS:
			_acc -= Sim.DT
			n += 1
			_feed()
			_pre_v = sim.spd[0]
			sim.tick()
			_drain()
			_measure()
			if sim.phase == Sim.DONE:
				break
			if sim.finish_t[0] >= 0.0 and not _ran_on:
				# Critique-2 item 14: on, undrawn, until the next chair is in; then the card.
				_ran_on = true
				_quiet = true
				run_on(sim, card_num("run_on", 3.0))
				_drain()
				_quiet = false
				break
		if n >= MAX_TICKS:
			_acc = 0.0
	elif sim.phase == Sim.DONE:
		_done_t += dt
		if auto != "" and _done_t > 2.0 and not hold_card:
			_log_race("back")
			_close()
			return
		if frozen:
			# The card holds still; only AGAIN's arming moves (on the native layer), then one redraw.
			_card_t += dt
			if not _armed and _card_t >= ARM_S and _fingers.is_empty() and not _key_kick and not _pad_kick:
				_armed = true
				_canvas.queue_redraw()
				_hud.queue_redraw()
				_vp_mode(SubViewport.UPDATE_ONCE)
			_pad.queue_redraw()
			return
		if _done_t >= RESULT_AFTER:
			# The card's one frame, then the picture holds still.
			frozen = true
			_card_t = 0.0
			_snd("stamp", -4.0, 1.0)
			_canvas.queue_redraw()
			_hud.queue_redraw()
			_pad.queue_redraw()
			_vp_mode(SubViewport.UPDATE_ONCE)
			return
	cam_at = cam(cam_at, sim.pos[0], sim.vel[0], dt, _plate_box(), _view_m(), _shadows_m(), sign_m(track))
	_view()
	_people(dt)
	_part(dt)
	_call_t -= dt
	_flash_t -= dt
	_strip_t -= dt
	_floor_talk()
	_canvas.queue_redraw()
	_hud.queue_redraw()
	_pad.queue_redraw()


## Critique-2 item 14, pure: after chair 0's finish, `s` runs on (no events kept) until the chair placed
## next behind it is in, or `most` s; then it ends at once (the rest placed by distance).
static func run_on(s: Sim, most: float) -> void:
	if s.phase == Sim.DONE or s.finish_t[0] < 0.0:
		return
	var t0 := s.race_t
	var want := mini(s.place[0] + 1, s.n)
	var keep := s.keep_events
	s.keep_events = false
	while s.phase != Sim.DONE and s.finished_n < want and s.race_t - t0 < most:
		s.tick()
	s.keep_events = keep
	if s.phase != Sim.DONE:
		s.end_at = s.race_t
		s.tick()
	elif keep:
		# The silent ticks can end the race themselves. Deliver the result as a normal tick would.
		s.events.append({"name": "over", "place": s.place[0], "time": s.finish_t[0]})


## The card's gap, measured (critique-2 item 14): [seconds, the other chair, true when that chair was in]
## to the chair just ahead (2nd and down) or just behind (the winner); for a winner whose runner-up was
## not in after the run-on, the run-on's seconds plus its distance short over its speed. [0, -1, false]
## when there is none.
static func card_gap(s: Sim) -> Array:
	var me := s.place[0]
	if me <= 0 or s.finish_t[0] < 0.0:
		return [0.0, -1, false]
	for j in range(1, s.n):
		if me > 1 and s.place[j] == me - 1:
			return [maxf(0.0, s.finish_t[0] - s.finish_t[j]), j, true]
		if me == 1 and s.place[j] == 2:
			if s.finish_t[j] >= 0.0:
				return [s.finish_t[j] - s.finish_t[0], j, true]
			var short := float(s.laps) * s.length - s.dist[j]
			return [(s.race_t - s.finish_t[0]) + maxf(0.0, short) / maxf(s.spd[j], 1.0), j, false]
	return [0.0, -1, false]


## The cost line's measure of a loss (critique-2 item 14): from a wall, an item hit or a hazard, the
## seconds the chair is short of its speed before it (the share of that speed missing, summed a tick)
## until it is back or `card.loss_cap` s of loss.
func _measure() -> void:
	if _loss_t < 0.0:
		return
	var v := sim.spd[0]
	_loss_t += Sim.DT
	_loss_acc += maxf(0.0, 1.0 - v / maxf(_loss_v0, 0.5)) * Sim.DT
	var cap := card_num("loss_cap", 1.5)
	if v >= _loss_v0 * 0.98 or _loss_acc >= cap or _loss_t > 4.0 or sim.finish_t[0] >= 0.0:
		_lost[_loss_kind] = float(_lost.get(_loss_kind, 0.0)) + minf(_loss_acc, cap)
		_loss_t = -1.0


func _loss(kind: String) -> void:
	if kind == "walls":
		_walls_n += 1
	elif kind == "inbox":
		_hits_n += 1
	elif kind == "office":
		_office_n += 1
	if _loss_t >= 0.0:
		return
	_loss_kind = kind
	_loss_v0 = _pre_v
	_loss_t = 0.0
	_loss_acc = 0.0


## A number of chair_race.json `card` (`def` when missing).
static func card_num(key: String, def: float) -> float:
	var c: Dictionary = Sim.table().get("card", {})
	return float(c.get(key, def))


## The view's zoom and centre: the race camera, or on the first countdown the whole floor closing in.
func _view() -> void:
	_vz = zoom
	_vc = cam_at
	if not _overview or sim.phase != Sim.GRID:
		_overview = _overview and sim.phase == Sim.GRID
		return
	var box := _plate_box()
	var fit := minf(WW / (box.size.x + 2.0), WH / ((box.size.y + SKY_M) * DEPTH))
	var el := sim.race_t + 3.0 * sim.count_step
	var f := smoothstep(OVERVIEW_HOLD, OVERVIEW_HOLD + OVERVIEW_EASE, el)
	_vz = exp(lerpf(log(fit), log(zoom), f))
	_vc = (box.get_center() - Vector2(0, SKY_M * 0.5)).lerp(cam_at, f)


## The crowd's arms, its bubble and the rivals' words, once a frame.
func _people(dt: float) -> void:
	if sim.phase != Sim.RACE:
		return
	var leader := 0
	for i in sim.n:
		if not (i == 0 and sim.parked) and sim.place_of(i) == 1:
			leader = i
			break
	var up := 0
	for c in _cheer.size():
		if _cheer[c] > _t:
			up += 1
	for c in mini(_art.crowd.size(), _cheer.size()):
		if up >= CHEER_MAX:
			break
		if _cheer[c] > _t or _cheer_next[c] > _t:
			continue
		if _slump and str(_art.crowd[c]["band"]) == "kitchen":
			continue
		var at: Vector2 = _art.crowd[c]["at"]
		for who: int in [0, leader]:
			if who == 0 and sim.parked:
				continue
			if sim.pos[who].distance_squared_to(at) < CHEER_M * CHEER_M:
				_cheer[c] = _t + CHEER_S
				_cheer_next[c] = _t + CHEER_S + CHEER_GAP
				up += 1
				break
	# A bubble over a coworker in view (a cheering one first).
	_bubble_t -= dt
	_crowd_t -= dt
	if _crowd_t <= 0.0:
		_crowd_t = CROWD_EVERY
		var pick := -1
		for c in mini(_art.crowd.size(), _cheer.size()):
			var q := _px(_crowd_m(c))
			if q.x < 70 or q.x > WW - 70 or q.y < 70 or q.y > WH - 55:
				continue
			pick = c
			if _cheer[c] > _t:
				break
		if pick >= 0:
			var w := _line("chair_crowd", "")
			if w != "":
				_bubble = w
				_bubble_at = pick
				_bubble_t = CROWD_S
	# A rival's word: it passed you, or you passed it.
	_pass_t -= dt
	var me := sim.place_of(0)
	if _was_place > 0 and me != _was_place and not sim.parked and sim.finish_t[0] < 0.0:
		if me == 1 and _was_place > 1:
			_snd("crowd_cheer", -10.0, 1.0)
			_say(_w("lead"), Kit.GOLD, 1.0)
		if _t >= _pass_next:
			var other := me + 1 if me < _was_place else me - 1
			for j in range(1, sim.n):
				if sim.place_of(j) == other:
					var w := _line("chair_pass", sim.ids[j])
					if w != "" and _on_view(_px(sim.pos[j]), 0.0):
						_pass_chair = j
						_pass_text = w
						_pass_t = PASS_S
						_pass_next = _t + PASS_GAP
					break
	_was_place = me


## A chair's spot on the world canvas with the pack's nudge (view only).
func _cpx(i: int) -> Vector2:
	return _px(sim.pos[i]) + (_spread[i] if i < _spread.size() else Vector2.ZERO)


## Pass 3, the pack's readability (view only, the sim never sees it): two riders whose cells overlap on
## screen by more than half are eased apart along the screen's x, each by half the overlap, at most
## SPREAD_MAX of a cell; the nearer one (lower on screen) moves least, so the order still reads.
func _part(dt: float) -> void:
	if _spread.size() != sim.n:
		_spread.resize(sim.n)
	var k := _k()
	var cw := Art.RW * 0.5 * k
	var chh := Art.RH * 0.35 * k
	var cap := Art.RW * SPREAD_MAX * k
	var want := PackedVector2Array()
	want.resize(sim.n)
	for a in sim.n:
		for b in range(a + 1, sim.n):
			if (a == 0 or b == 0) and sim.parked:
				continue
			var pa := _px(sim.pos[a])
			var pb := _px(sim.pos[b])
			var dx := pb.x - pa.x
			if absf(pb.y - pa.y) > chh or absf(dx) >= cw:
				continue
			var push := (cw - absf(dx)) * 0.5
			var sg := signf(dx) if absf(dx) > 0.5 else (1.0 if b > a else -1.0)
			# The one further up the screen (behind) gives more room.
			var back_a := pa.y < pb.y
			want[a] = want[a] - Vector2(sg * push * (0.65 if back_a else 0.35), 0.0)
			want[b] = want[b] + Vector2(sg * push * (0.35 if back_a else 0.65), 0.0)
	var e := clampf(dt * SPREAD_EASE, 0.0, 1.0)
	for i in sim.n:
		var w := Vector2(clampf(want[i].x, -cap, cap), 0.0)
		_spread[i] = _spread[i].lerp(w, e)


## Pass 3: the floor's words on the callout strip when it is free: on lap 1 each corner's name as you
## reach it (the tour's `corners`, ui keys), and the PA's lines (dialogue.json `chair_pa`) every PA_EVERY s.
func _floor_talk() -> void:
	if sim.phase != Sim.RACE or _quiet or sim.parked or sim.finish_t[0] >= 0.0:
		return
	var corners: Array = (Sim.table()["tracks"][track] as Dictionary).get("corners", [])
	if sim.laps_done[0] == 0 and _corner_i < corners.size():
		var c: Array = corners[_corner_i]
		var u := sim.dist[0]
		if u >= float(c[0]):
			_corner_i += 1
			if _strip_t <= 0.2 and u < float(c[0]) + 6.0:
				_strip = _w(str(c[1]))
				_strip_c = Kit.GOLD
				_strip_t = CORNER_S
	if sim.race_t >= _pa_next and _strip_t <= 0.0 and not after:
		_pa_next = sim.race_t + PA_EVERY
		var w := _line("chair_pa", "")
		if w != "":
			_strip = w
			_strip_c = Kit.CHALK_D
			_strip_t = 3.2
			_snd("lift_ding", -16.0, 1.4)


## A coworker's spot (m).
func _crowd_m(c: int) -> Vector2:
	return _art.crowd[c]["at"]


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
	var pad_steer := Gamepad.stick().x
	if pad_steer != 0.0:
		steer = pad_steer
	sim.in_steer[0] = steer
	sim.in_kick[0] = _kick_finger >= 0 or _key_kick or _pad_kick
	sim.in_item[0] = _item_finger >= 0 or _key_item or _pad_item


func _drain() -> void:
	for e: Dictionary in sim.events:
		_on_event(str(e["name"]), e)
	sim.events.clear()


## The sim's events into sounds (13.2 F: existing shots and cues only), buzzes, the big call, the
## callout strip's words and the cost line's losses.
func _on_event(n: String, e: Dictionary) -> void:
	if _quiet and n != "over":
		return
	var me := int(e.get("chair", e.get("a", -1))) == 0 or int(e.get("b", -1)) == 0
	match n:
		"count":
			_cue("count")
		"go":
			_say(_w("go"), Kit.GO, 0.8)
			_cue("go")
			Access.buzz(40, 0.5)
		"start":
			if me:
				match str(e.get("grade", "")):
					"perfect":
						_say(_w("perfect"), Kit.GOLD, 1.0)
						Access.buzz(30, 0.4)
					"early":
						_say(_w("too_early"), Kit.ALERT, 1.0)
						_strip_line("chair_grid", "false_start", Kit.ALERT, 2.0)
				_log("start %s" % str(e.get("grade", "")))
		"kick":
			if me:
				_snd("thump_soft", -10.0, _pitch)
		"rhythm":
			if me:
				_cue("tick")
				_snd("thump_soft", -8.0, 1.15 * _pitch)
				_flash_t = 0.25
				Access.buzz(12, 0.3)
		"wall":
			if me:
				_loss("walls")
				_snd("pong_rim", -4.0, 0.8)
				Access.buzz(25, 0.6)
				if not _hinted_slide and auto == "":
					_hinted_slide = true
					_say(_w("hint_slide"), Kit.LINE, 2.0)
		"spin":
			if me:
				_snd("scooter_clatter", -4.0, 1.0)
				Access.buzz(40, 1.0)
				_strip_line("chair_race", "spin", Kit.LINE, 2.0)
		"pad":
			if me:
				_snd("nitro_whoosh", -6.0, 1.0)
		"lap":
			if me and after:
				_ghost_lap(float(e["time"]))
			if me:
				_log("lap %d %.2f s P%d" % [int(e["lap"]), float(e["time"]), int(e["place"])])
				if int(e["lap"]) < sim.laps:
					_cue("checkpoint")
				if int(e["lap"]) == 1:
					# Lap two: Brajan's line only with Brajan just ahead of you.
					var ahead := sim.place_of(0) - 1
					for j in range(1, sim.n):
						if sim.ids[j] == "brajan" and sim.place_of(j) == ahead:
							_strip_line("chair_race", "lap2", _cols[j], 2.0)
		"last_lap":
			_say(_w("last_lap"), Kit.GOLD, 1.2)
			_snd("cafe_bell")
		"finish":
			if me:
				_say(_w("finish"), Kit.GOLD, 1.2)
				_log("finish P%d %.2f s" % [int(e["place"]), float(e["time"])])
				Access.buzz(20, 0.5)
				if is_inside_tree():
					get_tree().create_timer(0.15).timeout.connect(func() -> void: Access.buzz(20, 0.5))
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
						_strip_line("chair_race", "espresso", Kit.AMBER, 1.8)
					"notes":
						_snd("scribble", -4.0, 1.0)
					"ooo":
						_snd("watch_beep", 0.0, 1.0)
						_strip_line("chair_race", "ooo", Kit.GO, 1.8)
		"ping":
			if me or 0 in (e.get("targets", []) as Array):
				_cue("ping")
				_strip_line("chair_race", "reply_all", Kit.ALERT, 1.8)
		"hit":
			if me:
				_loss("inbox")
				_say(_w("item_" + str(e["by"])), Kit.ALERT, 1.0)
				if str(e["by"]) == "notes":
					_snd("pong_bounce", -4.0, 0.7)
					_strip_line("chair_race", "notes", Kit.FRIES, 1.8)
				else:
					_snd("stamp", -2.0, 1.0)
				Access.buzz(25, 0.6)
		"shielded":
			if me:
				_say(_w("shielded"), Kit.GO, 0.8)
		"soft":
			if me:
				_loss("office")
				_snd("pong_bounce", -4.0, 0.7)
				_strip_line("chair_race", "wet_floor" if str(e.get("id", "")) == "wet_floor" else "soft", Kit.LINE, 1.8)
		"cake":
			if me or _on_view(_px(sim.pos[int(e["chair"])]), 0.0):
				_say(_w("hz_cake"), Kit.SAUCE_P, 1.2)
				_strip_line("chair_race", "cake", Kit.SAUCE_P, 2.2)
				_snd("thump_hard", -6.0, 1.0)
				_snd("crowd_eee", -8.0, 1.0)
			_slump = true
			if me:
				_loss("office")
				Access.buzz(40, 1.0)
		"lobby_tell":
			_snd("lift_ding" if str(e["kind"]) == "lift" else "scribble", 0.0 if str(e["kind"]) == "lift" else -6.0, 1.0 if str(e["kind"]) == "lift" else 0.8)
		"lobby_on":
			if str(e["kind"]) == "lift":
				_snd("door_swish", -6.0, 1.0)
		"paper":
			if me:
				_loss("office")
				_strip_line("chair_race", "paper", Kit.LINE, 1.8)
		"lift":
			if me:
				_loss("office")
				_strip_line("chair_race", "lift", Kit.ALERT, 1.8)
				Access.buzz(25, 0.6)
		"fog":
			_say(_w("hz_fog"), Kit.CHALK_D, 1.5)
			_strip_line("chair_race", "lap3", Kit.GLASS_C, 2.4)
		"over":
			_done_t = 0.0
			var r := _result_now(-1.0)
			var won := int(r["place"]) == 1 and bool(r["finished"])
			_cue("win" if won else "fail")
			if won:
				_snd("crowd_cheer", -6.0, 1.0)
			_log("over: P%d of %d, %s" % [int(r["place"]), sim.n, "%.2f s" % float(r["time"]) if bool(r["finished"]) else "no finish"])
			finished.emit(r)


## PR 3b: a lap of the session at its line: the gap to the ghost said (green ahead, red behind), the
## next medal passed, and a faster lap becomes the ghost of the laps after it.
func _ghost_lap(lt: float) -> void:
	if ghost_t < INF:
		var d := snappedf(lt, 0.01) - snappedf(ghost_t, 0.01)
		_ghost_gap = ("%+.2f" % d).replace(".", "," if not Lang.is_en() else ".")
		_say(_w("ghost_gap") % _ghost_gap, Kit.GO if d < 0.0 else Kit.ALERT, 1.4)
	for m in range(targets.size() - 1, -1, -1):
		if snappedf(lt, 0.01) <= float(targets[m]) and (ghost_t == INF or snappedf(ghost_t, 0.01) > float(targets[m])):
			_strip = _w("medal_%d" % (m + 1)) + "!"
			_strip_c = Kit.GOLD
			_strip_t = 1.8
			_cue("win")
			break
	if sim.ghost_t < ghost_t:
		ghost = sim.ghost_best
		ghost_t = sim.ghost_t
	_log("after hours lap %.2f s, ghost %s, best %.2f s" % [lt, _ghost_gap, ghost_t])


## PR 3b: the next medal of `targets` over `best` (s): [index 0..2, its time], or [-1, 0] when all are won.
static func next_medal(t: Array, best: float) -> Array:
	for m in t.size():
		if best == INF or snappedf(best, 0.01) > float(t[m]):
			return [m, float(t[m])]
	return [-1, 0.0]


func _say(text: String, c: Color, life: float) -> void:
	_call = text
	_call_c = c
	_call_t = life


## A line of dialogue.json `group` (tag `tag`) in the player's language ("" with no talk or no line).
func _line(group: String, tag: String) -> String:
	if talk == null or not talk.has_method("line"):
		return ""
	var l: Array = talk.call("line", group, tag, tag != "")
	if l.size() < 2:
		return ""
	return Lang.pick(str(l[0]), str(l[1]))


## A line into the callout strip (bottom centre, two rows of STRIP_ROW at most).
func _strip_line(group: String, tag: String, c: Color, life: float) -> void:
	var w := _line(group, tag)
	if w == "":
		return
	_strip = w
	_strip_c = c
	_strip_t = life


func _result_now(again_after: float) -> Dictionary:
	if sim == null:
		return _result
	_result = sim.result()
	# The measured gap (critique-2 item 14) over the sim's instant one.
	_result["gap"] = card_gap(sim)
	_result["again_after"] = again_after
	_result["steer"] = steer_mode
	return _result


## The per-race line for F's phone session (critique section 3.4).
func _log_race(how: String) -> void:
	if not log_on or _result.is_empty():
		return
	var again := "%.1f" % _done_t if how == "again" else "-"
	var cost := cost_of()
	print("chairs: race track=%s feel=%s steer=%s league=%s seed=%d place=%d time=%s best=%s walls=%d spins=%d kicks=%d in_rhythm=%d tow_s=%.1f items=%d/%d hazards=%d start=%s gap=%s cost=%s:%.2f again_after=%s" % [
			track, feel, steer_mode, str(_result.get("league", league)), int(_result.get("seed", 0)), int(_result.get("place", 0)),
			"%.2f" % float(_result["time"]) if bool(_result.get("finished", false)) else "-",
			"%.2f" % float(_result["best_lap"]) if float(_result.get("best_lap", INF)) < INF else "-",
			int((_result["walls"] as PackedInt32Array)[0]), int((_result["spins"] as PackedInt32Array)[0]),
			int(_result.get("kicks", 0)), int(_result.get("in_rhythm", 0)), float(_result.get("tow_s", 0.0)),
			int((_result.get("items_used", PackedInt32Array([0])) as PackedInt32Array)[0]),
			int((_result.get("item_hits", PackedInt32Array([0])) as PackedInt32Array)[0]),
			int((_result.get("hz_hits", PackedInt32Array([0])) as PackedInt32Array)[0]), str(_result.get("start", "")),
			"%.2f%s" % [float((_result.get("gap", [0.0]) as Array)[0]), "" if bool((_result.get("gap", [0, 0, true]) as Array)[2]) else "+"],
			str(cost[0]), float(cost[1]), again])


func _again() -> void:
	_log_race("again")
	start(_seed + 1, true)


func _notification(what: int) -> void:
	# Astra bug hunt 2026-12-07 D11: the app switch may swallow a touch release.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_release_controls()
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_paused = true
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_paused = false
		_acc = 0.0


# --- thumbs -------------------------------------------------------------------------------------

## A released control cannot carry into a new match or survive a lost focus.
func _release_controls() -> void:
	_fingers.clear()
	_steer_finger = -1
	_kick_finger = -1
	_item_finger = -1
	_key_l = false
	_key_r = false
	_key_kick = false
	_key_item = false
	_pad_kick = false
	_pad_item = false


func _input(event: InputEvent) -> void:
	if not inside or sim == null:
		return
	if event is InputEventJoypadButton:
		var command := Gamepad.command(event)
		get_viewport().set_input_as_handled()
		if Gamepad.closes(event):
			leave()
		elif command == "primary" and sim.phase == Sim.DONE and _armed:
			_again()
		elif event.button_index == JOY_BUTTON_A:
			_pad_item = command == "primary" and sim.phase != Sim.DONE
		elif event.button_index == JOY_BUTTON_X:
			_pad_kick = command == "secondary"
			if _pad_kick:
				_tap_t = 0.0
	elif event is InputEventJoypadMotion:
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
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
				if k.pressed:
					_tap_t = 0.0
			KEY_E:
				_key_item = k.pressed
			KEY_ESCAPE:
				if k.pressed:
					leave()
			KEY_ENTER:
				if k.pressed and sim.phase == Sim.DONE and _armed:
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
		# Critique-2 item 13: the card's buttons wait until AGAIN is armed (every finger up, ARM_S s);
		# a finger that lands before that holds the arming until it lifts.
		if _armed:
			var c := _to_canvas(p)
			if _again_rect.has_point(c):
				_again()
			elif _back_rect.has_point(c):
				_log_race("back")
				_close()
		else:
			_fingers[index] = "card"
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
		_tap_t = 0.0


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
	if _pad == null:
		return
	var qc := _quit_c()
	_pad.draw_circle(qc, 20.0 * pt, Color(0, 0, 0, 0.45))
	var r := 7.0 * pt
	_pad.draw_line(qc - Vector2(r, r), qc + Vector2(r, r), Color(1, 1, 1, 0.95), 2.5 * pt)
	_pad.draw_line(qc + Vector2(-r, r), qc + Vector2(r, -r), Color(1, 1, 1, 0.95), 2.5 * pt)
	# Critique-2 item 13: AGAIN fills while it arms (the card itself holds still).
	if frozen and not _armed and _again_rect.size != Vector2.ZERO:
		var a := _to_screen(_again_rect.position)
		var b := _to_screen(_again_rect.end)
		var f := clampf(_card_t / ARM_S, 0.0, 1.0)
		_pad.draw_rect(Rect2(a, Vector2((b.x - a.x) * f, b.y - a.y)), Color(Kit.GOLD, 0.45))


## Canvas px `c` as screen px (KEEP_ASPECT_COVERED, to_canvas's inverse).
func _to_screen(c: Vector2) -> Vector2:
	var s := _screen()
	var k := maxf(s.y / float(H), s.x / float(W))
	return c * k + (s - Vector2(W, H) * k) * 0.5


# --- drawing --------------------------------------------------------------------------------------

## Rects and stamps this frame would draw on both canvases (the dry pens): the budget's measure.
func count_rects() -> int:
	var keep := _pen.ci
	var hkeep := _hpen.ci
	_pen.ci = null
	_hpen.ci = null
	_pen.rects = 0
	_hpen.rects = 0
	_draw_scene()
	_draw_hud_layer()
	var n := _pen.rects + _hpen.rects
	_pen.ci = keep
	_hpen.ci = hkeep
	return n


## Metres to world canvas px (13.10: `_vz` px a metre across, DEPTH of that into the room).
func _px(p: Vector2) -> Vector2:
	return Vector2((p.x - _vc.x) * _vz, (p.y - _vc.y) * _vz * DEPTH) + Vector2(WW, WH) * 0.5


## World canvas px as HUD canvas px (the tags and bubbles ride on the HUD's 216 rows).
func _hud_at(q: Vector2) -> Vector2:
	return Vector2(q.x * W / float(WW), q.y * H / float(WH))


## The sprites' scale: 1 at the race zoom of the sheets (Art.BASE_Z); smaller in the opening's whole-floor
## shot.
func _k() -> float:
	return _vz / Art.BASE_Z


## Pass 1's px offsets (drawn at Art.OLD_Z) as px now.
func _q() -> float:
	return _vz / Art.OLD_Z


## Px of height a metre on the world canvas now.
func _hz() -> float:
	return Art.hz(_vz)


func _atlas_tex() -> Texture2D:
	return _bake_vp.get_texture() if _bake_vp != null else null


## A sprite [region, pivot] of `tex` with its pivot at world px `at`, `lift` px up.
func _spr(tex: Texture2D, spr: Array, at: Vector2, lift := 0.0, mod := Color.WHITE, flip := false) -> void:
	var k := _k()
	var r: Rect2 = spr[0]
	var pv: Vector2 = spr[1]
	_pen.sprite(tex, r, at.x - pv.x * k, at.y - pv.y * k - lift, k, mod, flip)


## The world canvas: the baked floor, the things on it, the crowd, the chairs by their feet.
func _draw_scene() -> void:
	if _pen == null:
		return  # a redraw queued in the frame the view was torn down (_teardown)
	var p := _pen
	p.rects = 0
	p.rect(0, 0, WW, WH, Kit.VOID)
	if sim == null:
		return
	if p.ci != null and _bake_vp != null:
		var at := _px(_art.box.position).round()
		var sc := _vz / zoom
		p.ci.draw_texture_rect_region(_atlas_tex(), Rect2(at, Vector2(_art.floor_px) * sc), Rect2(Vector2.ZERO, Vector2(_art.floor_px)))
	else:
		p.rects += 1
	_draw_floor_things()
	_draw_crowd()
	_draw_chairs()
	_draw_chair_marks()


## The HUD canvas (transparent): the tags and words over the chairs, the HUD or the card.
func _draw_hud_layer() -> void:
	if _hpen == null:
		return
	var p := _hpen
	p.rects = 0
	if p.ci != null:
		p.ci.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0))
	if sim == null:
		return
	if sim.phase == Sim.DONE and _done_t >= RESULT_AFTER:
		_draw_card()
		return
	_taken.clear()
	_taken.append(Rect2(0, 0, W, BAND + 1))
	_taken.append(_item_box())
	_draw_tags()
	_draw_bubble()
	_draw_hud()


## The chair's pose cell from its stride (13.10): just kicked (pull), the leg coming back (tuck), seated
## (rest), reaching for the next plant (reach).
func _pose(i: int) -> int:
	if sim.phase != Sim.RACE or sim.spd[i] < 0.5:
		return 0
	var f := sim.stride_t[i] / maxf(sim.stride, 0.05)
	if f < 0.18:
		return 2
	if f < 0.42:
		return 3
	if f < 0.8:
		return 0
	return 1


func _draw_chairs() -> void:
	var p := _pen
	var k := _k()
	var q1 := _q()
	# The rhythm ring round your chair while you tap (critique-2 item 12 (d)): it closes as the leg comes
	# back and turns gold in the window.
	if sim.feel == "kick" and sim.phase == Sim.RACE and _tap_t < TAP_SHOW and sim.finish_t[0] < 0.0 and not sim.parked:
		var c0 := _cpx(0)
		var st := sim.stride_t[0]
		var f := clampf(st / sim.stride, 0.0, 1.0)
		var now := absf(st - sim.stride) <= sim.rhythm_window
		if st <= sim.stride + sim.rhythm_window:
			var rr := lerpf(26.0, 14.0, f) * q1
			var col := Kit.GOLD if now else Color(Kit.CHALK_D, 0.7)
			for j in 10:
				var a := TAU * j / 10.0
				p.rect(c0.x + cos(a) * rr - 1, c0.y + sin(a) * rr * DEPTH - 1, 3, 2, col)
	# 13.10: every chair by its feet (the one nearer the camera on top), not the player last.
	var order: Array[int] = []
	for i in sim.n:
		if i == 0 and sim.parked:
			continue
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool: return sim.pos[a].y < sim.pos[b].y)
	var shadow := _art.fx("shadow")
	var ring := _art.fx("ring")
	# Two passes so each sheet is one run of draws (Godot batches a texture's draws in a row): what lies on
	# the floor (shadows, dust, streaks) for every chair, then the riders.
	for i in order:
		var c := _cpx(i)
		if not _on_view(c, Art.RH * k):
			continue
		var v := sim.vel[i]
		var nose := Vector2.from_angle(sim.head[i])
		var sp := v.length()
		_spr(Art.FX, shadow, c + Vector2(2, 2) * q1)
		# Pass 3: the chair's colour ring under its base (whose base is whose in a pack).
		_spr(Art.FX, ring, c + Vector2(0, 1) * q1, 0.0, Color(_cols[i], 0.9))
		if sp > 0.5 and sim.phase == Sim.RACE:
			var back := Vector2(-v.x, -v.y * DEPTH).normalized()
			if sim.boost_v[i] > 0.3:
				# Long gold streaks along the travel, from both sides of the base.
				var side := back.orthogonal()
				for s: float in [-1.0, 1.0]:
					for j in 7:
						var q := c + back * (10.0 + j * 5.0) * q1 + side * s * 7.0 * q1
						var col := Kit.PEARL if j < 2 else (Kit.GOLD if j < 5 else Kit.AMBER)
						p.rect(q.x - 2, q.y - 1, 4 - j * 0.4, 2, Color(col, 1.0 - j * 0.12))
			else:
				# The caster spray (pass 2, F's target): from 10° of slip at 2 m/s, thickest at 26°, white
				# crescents flung out behind the base on the outside, a smaller fan on the inside when hard.
				var slip_a := absf(v.angle_to(nose))
				if slip_a > PI * 0.5:
					slip_a = PI - slip_a
				if sp > 2.0 and slip_a > deg_to_rad(10.0):
					var dens := clampf((rad_to_deg(slip_a) - 10.0) / 16.0, 0.25, 1.0)
					var outer := back.orthogonal() * signf(v.cross(nose))
					var puffs := 2 + int(dens * 3.0)
					for j in puffs:
						var ph := fposmod(_t * 7.0 + j * 0.37 + i * 0.13, 1.0)
						var q := c + (back * (3.0 + (j + ph) * 6.0) + outer * (7.0 + j * 2.5)) * q1
						_spr(Art.FX, _art.fx("dust%d" % clampi(j + int(ph * 2.0), 0, 3)), q)
					if dens > 0.6:
						var ph2 := fposmod(_t * 6.0 + i * 0.31, 1.0)
						_spr(Art.FX, _art.fx("dust%d" % clampi(1 + int(ph2 * 3.0), 1, 3)), c + (back * (4.0 + ph2 * 6.0) - outer * 7.0) * q1)
	var me_at := Vector2(-1e9, 0)
	var me_h := 0
	var me_hidden := false
	for i in order:
		var c := _cpx(i)
		if not _on_view(c, Art.RH * k):
			continue
		var h := Art.heading_of(sim.head[i])
		if sim.spin_t[i] > 0.0:
			h = posmod(h + int(_t * 16.0), Art.HEADINGS)
		_spr(_art.tex(i), [_art.rider(i, h, _pose(i)), Art.R_PIVOT], c, 0.0, Color.WHITE, Art.rider_flip(h))
		if i == 0:
			me_at = c
			me_h = h
		elif me_at.x > -1e8 and absf(c.x - me_at.x) < Art.RW * 0.55 * k and c.y > me_at.y and c.y - me_at.y < Art.RH * 0.7 * k:
			me_hidden = true
	# Pass 2: your rider shows through one in front of it (a ghost at 45 %), never lost behind a rival.
	if me_hidden:
		_spr(_art.tex(0), [_art.rider(0, me_h, _pose(0)), Art.R_PIVOT], me_at, 0.0, Color(1, 1, 1, 0.45), Art.rider_flip(me_h))
	_draw_ghost()


## PR 3b: the ghost of the best after-hours lap, pale and cool, at its pose this far into the lap (none on
## the grid, after the finish or past its last sample).
func _draw_ghost() -> void:
	if not after or ghost.is_empty() or sim.phase != Sim.RACE or sim.finish_t[0] >= 0.0:
		return
	var g := Ghost.pose_at(ghost, sim.race_t - sim.lap_start[0])
	if g.is_empty():
		return
	var c := _px(g[0])
	if not _on_view(c, Art.RH * _k()):
		return
	var h := Art.heading_of(float(g[1]))
	_spr(_art.tex(0), [_art.rider(0, h, 0), Art.R_PIVOT], c, 0.0, Color(0.7, 0.9, 1.0, 0.4), Art.rider_flip(h))


## The coworkers, live from fans.png at their seats (13.10): idle, or cheering (CHEER_S s as a chair passes,
## the pose by the seat: cheer, clap or point, with a hop), the kitchen's heads down after the cake.
func _draw_crowd() -> void:
	if _art.crowd.is_empty() or _cheer.size() != _art.crowd.size():
		return
	var hz := _hz()
	for c in _art.crowd.size():
		var cr: Dictionary = _art.crowd[c]
		var q := _px(cr["at"])
		if not _on_view(q, 40.0):
			continue
		var cheer := _cheer[c] > _t
		var down := _slump and str(cr["band"]) == "kitchen"
		var pose := "idle"
		var hop := 0.0
		if cheer:
			pose = ["cheer", "clap", "point"][c % 3]
			hop = 2.0 if int(_t * 6.0) % 2 == 0 else 0.0
		elif down:
			pose = "slump"
		_spr(Art.FANS, [_art.fan(int(cr["look"]), pose, str(cr["face"])), Art.F_PIVOT], q, float(cr["lift"]) * hz + hop * _q())


## The tags over the chairs on the HUD canvas (pass 2, F's target): your small orange YOU / TY tab and,
## over each rival's head, its place as a small badge (2ND, 3RD .. in its colour); a rival's word when
## it passes you or you pass it. Nothing lands on anything else: each box is placed against `_taken` (the
## top band, the boxes already drawn), lifted one row if it would cover one, else left out (your tag and
## the nearest rival's always show).
func _draw_tags() -> void:
	if _overview and sim.phase == Sim.GRID and _k() < 0.7:
		return
	var p := _hpen
	var near := -1
	var nd := INF
	for j in range(1, sim.n):
		var d := sim.pos[j].distance_squared_to(sim.pos[0])
		if d < nd:
			nd = d
			near = j
	var order: Array[int] = [0]
	if near > 0:
		order.append(near)
	for j in range(1, sim.n):
		if j != near:
			order.append(j)
	var ords := _w("ord").split(" ")
	var words: Array = []
	for i in order:
		if i == 0 and sim.parked:
			continue
		var c := _cpx(i)
		if not _on_view(c, 0.0):
			continue
		var top := _hud_at(c - Vector2(0, (Art.R_PIVOT.y - 8) * _k()))
		if i == 0:
			var w := _w("you_tag")
			var tw := Kit.text_w(w) + 4.0
			var r := _place(Rect2(roundf(top.x - tw * 0.5), roundf(top.y - 10), tw, 9), true)
			p.rect(r.position.x, r.position.y, r.size.x, r.size.y, ME)
			p.rect(r.position.x, r.end.y, r.size.x, 1, Kit.US_D)
			p.stamp(w, r.get_center().x, r.position.y + 1, Kit.LINE, 1, true)
		elif _t > HINT_S or sim.phase == Sim.DONE:
			var pl := sim.place_of(i)
			var t := str(pl) + (ords[clampi(pl - 1, 0, ords.size() - 1)] if ords.size() > 0 else "")
			var tw := Kit.text_w(t) + 4.0
			var r := _place(Rect2(roundf(top.x - tw * 0.5), roundf(top.y - 9), tw, 8), i == near)
			if r.size == Vector2.ZERO:
				continue
			p.rect(r.position.x, r.position.y, r.size.x, r.size.y, Color(Kit.INK, 0.8))
			p.rect(r.position.x, r.end.y - 1, r.size.x, 1, _cols[i])
			p.stamp(t, r.get_center().x, r.position.y, _cols[i].lightened(0.35), 1, true)
		if i == _pass_chair and _pass_t > 0.0:
			words.append([i, top])
	# The rivals' words after every tag, above their tags.
	for wd: Array in words:
		var top: Vector2 = wd[1]
		var tw := Kit.text_w(_pass_text) + 6.0
		var r := _place(Rect2(clampf(top.x - tw * 0.5, 2.0, W - tw - 2.0), top.y - 22, tw, 11), false)
		if r.size == Vector2.ZERO:
			continue
		p.rect(r.position.x, r.position.y, r.size.x, r.size.y, Color(Kit.INK, 0.9))
		p.rect(r.position.x, r.position.y, r.size.x, 1, _cols[int(wd[0])])
		p.stamp(_pass_text, r.position.x + 3, r.position.y + 1, Kit.LINE)


## A box `r` (HUD px) placed against `_taken`: as asked, else one or two rows up, beside, or a row down,
## else (unless `must`) Rect2() for "leave it out". The placed box joins `_taken`.
func _place(r: Rect2, must: bool) -> Rect2:
	var dy := r.size.y + 2.0
	var dx := r.size.x * 0.5 + 6.0
	for off: Vector2 in [Vector2.ZERO, Vector2(0, -dy), Vector2(0, -dy * 2.0), Vector2(-dx, 0), Vector2(dx, 0),
			Vector2(-dx, -dy), Vector2(dx, -dy), Vector2(0, dy)]:
		var q := Rect2(r.position + off, r.size)
		var hit := false
		for o in _taken:
			if o.intersects(q):
				hit = true
				break
		if not hit:
			_taken.append(q.grow(1.0))
			return q
	if must:
		_taken.append(r.grow(1.0))
		return r
	return Rect2()


## The crowd's bubble over a coworker (HUD canvas): one at a time, the lowest priority of the words over
## the floor, so it is placed last and left out where it would cover a tag or a rival's word.
func _draw_bubble() -> void:
	if _bubble_t <= 0.0 or _bubble_at < 0 or _bubble_at >= _art.crowd.size():
		return
	var p := _hpen
	var cr: Dictionary = _art.crowd[_bubble_at]
	var q := _hud_at(_px(cr["at"]) - Vector2(0, (float(cr["lift"]) * _hz() + 70.0 * _k())))
	var tw := Kit.text_w(_bubble) + 8.0
	var bx := clampf(q.x - tw * 0.5, 4.0, W - tw - 4.0)
	var by := clampf(q.y - 14.0, BAND + 2.0, H - 40.0)
	var r := _place(Rect2(bx, by, tw, 12), false)
	if r.size == Vector2.ZERO:
		return
	p.card(r.position.x, r.position.y, tw, 12, Color(Kit.PEARL, 0.95), Kit.INK)
	if absf(r.position.y - by) < 0.5:
		p.rect(q.x - 1, r.position.y + 12, 3, 2, Color(Kit.PEARL, 0.95))
	p.stamp(_bubble, r.position.x + 4, r.position.y + 1, Kit.INK)


## PR 2b's things on the floor, from props.png in 13.10: lap 3's fog first (under the trays and notes too,
## critique-2 item 8), the pads' tips pulsing at 2 Hz, the trays, the patches, the soft props (the coffee
## spill with its tipped mug, the ficuses), the cake, the paper and the person.
func _draw_floor_things() -> void:
	var p := _pen
	var z := _vz
	if sim.hazards_on and sim.fog:
		var fr: Array = (sim._hz.get("fog", {}) as Dictionary).get("rect", [])
		if fr.size() == 4:
			var a := _px(Vector2(float(fr[0]), float(fr[1])))
			var b := _px(Vector2(float(fr[2]), float(fr[3])))
			var al := minf(0.35, float((sim._hz["fog"] as Dictionary).get("alpha", 0.3)))
			# A feathered edge: the core at full alpha, two rims at less.
			p.rect(a.x - 8, a.y - 6, b.x - a.x + 16, b.y - a.y + 12, Color(FOG, al * 0.35))
			p.rect(a.x - 4, a.y - 3, b.x - a.x + 8, b.y - a.y + 6, Color(FOG, al * 0.45))
			p.rect(a.x, a.y, b.x - a.x, b.y - a.y, Color(FOG, al * 0.6))
	# The chevron pads' tips glow at 2 Hz.
	var glow := 0.5 + 0.5 * sin(_t * TAU * 2.0)
	for pd: Array in sim.pads:
		var kk := posmod(roundi((float(pd[0]) + float(pd[1])) * 0.5 / sim.ds), sim.count)
		var tg := Vector2(sim.nx[kk].y, -sim.nx[kk].x)
		var mid := sim.cx[kk] + sim.nx[kk] * float(pd[2])
		for m in 3:
			var o := _px(mid + tg * ((float(pd[1]) - float(pd[0])) * (m / 3.0 - 0.33) + 0.3))
			var e := Vector2(absf(sim.nx[kk].x), absf(sim.nx[kk].y) * DEPTH) * float(pd[3]) * z
			p.rect(o.x - maxf(2.0, e.x) * 0.6, o.y - maxf(2.0, e.y) * 0.6, maxf(2.0, e.x) * 1.2, maxf(2.0, e.y) * 1.2, Color(Kit.PEARL, 0.35 * glow))
	if sim.items_on:
		var kt := posmod(roundi(sim.tray_s / sim.ds), sim.count)
		for t: Array in sim.trays:
			var c := _px(sim.cx[kt] + sim.nx[kt] * float(t[0]))
			var ready := float(t[1]) <= sim.race_t
			_spr(Art.PROPS, _art.prop("tray" if ready else "tray_empty"), c)
		var nr := _art.prop("notes")
		for q: Dictionary in sim.patches:
			var c := _px(q["pos"])
			if _on_view(c, 24.0):
				_spr(Art.PROPS, nr, c)
	if not sim.hazards_on:
		return
	for q: Dictionary in sim.soft:
		var c := _px(q["pos"])
		if not _on_view(c, 30.0):
			continue
		var down := bool(q["down"])
		if str(q["id"]) == "wet_floor":
			# 13.10: the wet-floor prop is a coffee spill (the same hazard): the puddle on its trigger, the
			# tipped mug at its edge; dull and smeared once it is down.
			_spr(Art.PROPS, _art.prop("spill_dull" if down else "spill"), c)
			if not down:
				_spr(Art.PROPS, _art.prop("mug_tipped"), c + Vector2(9, -3) * _q())
		else:
			_spr(Art.PROPS, _art.prop("ficus_down" if down else "ficus_standing"), c)
	if sim._cake_at >= 0 and sim.cake_left > 0:
		var bb: Dictionary = sim.bends[int((sim._hz.get("cake", {}) as Dictionary).get("bend", 0))]
		var kc := sim._cake_at
		var c := _px(sim.cx[kc] + sim.nx[kc] * float(bb["sign"]) * (sim.hwx[kc] + 0.35))
		_spr(Art.PROPS, _art.prop("cake%d" % clampi(sim.cake_left, 1, 3)), c)
	if sim.lobby_now.is_empty():
		return
	var lb: Dictionary = sim._hz.get("lobby", {})
	var on := sim.race_t >= float(sim.lobby_now["on"])
	if str(sim.lobby_now["kind"]) == "paper":
		var s0 := float(lb.get("s0", 0.0))
		var s1 := float(lb.get("s1", 0.0))
		var pp: Dictionary = sim._hz.get("paper", {})
		var lat1 := float(pp.get("lat1", 0.0))
		var sr := _art.prop("sheet")
		for j in 6:
			var f := (j + 0.5) / 6.0
			var kp := posmod(roundi(lerpf(s0, s1, f) / sim.ds), sim.count)
			var hw := sim.hwx[kp]
			var latj := lerpf(-hw + 0.3, lat1 - 0.2, fposmod(f * 3.7, 1.0))
			var c := _px(sim.cx[kp] + sim.nx[kp] * latj)
			var lift := 0.0
			if not on:
				# The tell: the sheets in the air, coming down from the printer on the inner side.
				var left := (float(sim.lobby_now["on"]) - sim.race_t) / maxf(float(pp.get("tell", 1.5)), 0.1)
				c = c.lerp(_px(sim.cx[kp] + sim.nx[kp] * (hw + 1.0)), clampf(left, 0.0, 1.0))
				lift = sin(clampf(left, 0.0, 1.0) * PI) * 1.2 * _hz()
			_spr(Art.PROPS, sr, c, lift, Color.WHITE, j % 2 == 1)
	else:
		var c := _px(sim.lift_at())
		var ar := _art.prop("arrow")
		if on:
			_spr(Art.PROPS, _art.prop("person"), c)
		elif not _on_view(c, 0.0):
			# The tell off screen: a gold arrow at the view's edge, towards the lift.
			var e := Vector2(clampf(c.x, 10.0, WW - 10.0), clampf(c.y, 10.0, WH - 10.0))
			_spr(Art.PROPS, ar, e)
		else:
			_spr(Art.PROPS, ar, c, 2.4 * _hz() + (2.0 if int(_t * 6.0) % 2 == 0 else 0.0))


func _on_view(c: Vector2, r: float) -> bool:
	return c.x >= -r and c.x <= WW + r and c.y >= -r and c.y <= WH + r + 40.0


## PR 2b: over the chairs: an envelope while a Reply All is on its way, a ring in Out of Office, a red
## dot while slowed.
func _draw_chair_marks() -> void:
	if not sim.items_on and not sim.hazards_on:
		return
	var p := _pen
	var k := _k()
	var env := _art.prop("env")
	for i in sim.n:
		if i == 0 and sim.parked:
			continue
		var c := _cpx(i)
		if not _on_view(c, 30.0):
			continue
		var top := c.y - (Art.R_PIVOT.y - 6) * k
		if sim.ping_t[i] > 0.0:
			_spr(Art.PROPS, env, Vector2(c.x, top - 12 - (1.0 if int(_t * 8.0) % 2 == 0 else 0.0)))
		if sim.shield_t[i] > 0.0:
			p.frame(c.x - 34 * k, top - 2, 68 * k, (Art.R_PIVOT.y + 4) * k, Kit.GO)
		if sim.slow_t[i] > 0.0 or sim.grip_t[i] > 0.0:
			p.rect(c.x + 26 * k, top + 8, 6, 6, Kit.ALERT)
			p.rect(c.x + 26 * k + 2, top + 10, 2, 2, Kit.CUP_L)


## The item card's box on the HUD canvas (empty when items are off).
func _item_box() -> Rect2:
	if not sim.items_on:
		return Rect2()
	var r: Rect2 = zones(_screen(), pt)["item"]
	var c := (_to_canvas(r.position) + _to_canvas(r.end)) * 0.5
	return Rect2(roundf(c.x - 23.0), roundf(c.y - 22.0) - 10.0, 46.0, 54.0)


## PR 2b, 13.10: the item card on the KICK thumb's arc (critique-2 item 9; the hit zone unchanged, the card
## centred on it): the held item's 32 px art, its name over it; empty, a faint outline.
func _draw_item_disc() -> void:
	if not sim.items_on:
		return
	var p := _hpen
	var r: Rect2 = zones(_screen(), pt)["item"]
	var c := (_to_canvas(r.position) + _to_canvas(r.end)) * 0.5
	var it := sim.item[0]
	var cw := 46.0
	var ch := 44.0
	var x := roundf(c.x - cw * 0.5)
	var y := roundf(c.y - ch * 0.5)
	if it == "":
		# Pass 3: the empty card stays readable (F's target always shows it): a dim card, an empty
		# in-tray, INBOX: 0 over it. A press there still kicks.
		p.card(x, y, cw, ch, Color(Kit.INK, 0.3), Color(Kit.CHALK_D, 0.5))
		var tr: Rect2 = (_art.prop("tray_empty") as Array)[0]
		p.sprite(Art.PROPS, tr, c.x - tr.size.x * 0.5, y + ch * 0.5 - tr.size.y * 0.5, 1.0, Color(1, 1, 1, 0.6))
		var nm0 := _w("item_empty")
		p.rect(c.x - Kit.text_w(nm0) * 0.5 - 3, y - 10, Kit.text_w(nm0) + 6, 10, Color(Kit.INK, 0.6))
		p.stamp(nm0, c.x, y - 9.0, Kit.CHALK_D, 1, true)
		return
	p.card(x, y, cw, ch, Color(Kit.INK, 0.88), Kit.GOLD)
	p.rect(x + 2, y + 2, cw - 4, 1, Color(Kit.GOLD, 0.4))
	var ic := _art.prop("i_" + it)
	p.sprite(Art.PROPS, ic[0], c.x - 16, y + 7, 1.0)
	var nm := _w("item_" + it)
	p.rect(c.x - Kit.text_w(nm) * 0.5 - 3, y - 10, Kit.text_w(nm) + 6, 10, Color(Kit.INK, 0.88))
	p.stamp(nm, c.x, y - 9.0, Kit.GOLD, 1, true)


## 13.10, the HUD to F's target: the place badge (a big numeral with its suffix, outlined), LAP n/3 under it,
## a small fixed clock, the minimap (72 x 54, plan view, a checkered line, your orange diamond and the
## rivals' dots), the item card on the KICK thumb's arc.
func _draw_hud() -> void:
	var p := _hpen
	var safe := _safe_canvas()
	var x := safe.x + 6.0
	var place := sim.place_of(0)
	var ords := _w("ord").split(" ")
	var num := str(place)
	var suf := ords[clampi(place - 1, 0, ords.size() - 1)] if ords.size() > 0 else ""
	var col := Kit.GOLD if place == 1 else Kit.LINE
	if after:
		num = ""
		suf = ""
	# Pass 2: the top band, a dark strip with a gold rule, holds the place, the lap, the clock and the
	# minimap (F's "safe top band": the place numeral never sits on the room's sign).
	p.rect(0, 0, W, BAND, Color(Kit.INK, 0.55))
	p.rect(0, BAND, W, 1, Color(Kit.GOLD, 0.45))
	p.rect(0, BAND + 1, W, 1, Color(Kit.INK, 0.35))
	_outlined(num, x, 5, col, 3)
	var nx := x + Kit.text_w(num, 3) + 3
	_outlined(suf, nx, 5, col, 2)
	var lap_words := _w("lap") % [mini(sim.lap_of(0), sim.laps), sim.laps]
	_outlined(lap_words, nx, 21, Kit.LINE, 1)
	if after:
		# PR 3b: the next medal of the league over the best lap so far (the ghost's), gold.
		var nm := next_medal(targets, minf(ghost_t, sim.ghost_t))
		var tt := _w("medal_all") if int(nm[0]) < 0 else _w("medal_target") % [_w("medal_%d" % (int(nm[0]) + 1)), secs(float(nm[1]))]
		_outlined(tt, nx, 6, Kit.GOLD, 1)
	var clock := maxf(0.0, sim.race_t)
	var cw := 36.0
	p.rect(W * 0.5 - cw * 0.5, 3, cw, 11, Color(Kit.INK, 0.7))
	p.stamp("%d:%04.1f" % [int(clock) / 60, fmod(clock, 60.0)], W * 0.5, 5, Kit.CHALK_D, 1, true)
	if sim.feel == "roll":
		var bx := nx + Kit.text_w(lap_words) + 10.0
		p.stamp(_w("coffee"), bx, 8, Kit.CHALK_D, 1)
		var bw := 40.0
		p.rect(bx, 19, bw, 3, Kit.SLATE_D)
		p.rect(bx, 19, bw * sim.coffee[0], 3, Kit.ALERT if sim.dry[0] else Kit.AMBER)
	# The minimap in the band left of the ✕: five rival dots, your diamond on top.
	var qc := _to_canvas(_quit_c())
	var mr := _art.mini_src()
	var mx := roundf(qc.x - 16.0 - mr.size.x)
	var my := roundf((BAND - mr.size.y) * 0.5)
	p.sprite(_atlas_tex(), mr, mx, my)
	for kk in sim.n:
		var i := (kk + 1) % sim.n
		if i == 0 and sim.parked:
			continue
		var d := _art.mini_at(sim.pos[i])
		if i == 0:
			p.rect(mx + d.x - 1, my + d.y - 3, 3, 7, Kit.LINE)
			p.rect(mx + d.x - 3, my + d.y - 1, 7, 3, Kit.LINE)
			p.rect(mx + d.x - 1, my + d.y - 2, 3, 5, ME)
			p.rect(mx + d.x - 2, my + d.y - 1, 5, 3, ME)
		else:
			p.rect(mx + d.x - 1, my + d.y - 1, 3, 3, Kit.INK)
			p.rect(mx + d.x - 1, my + d.y - 1, 2, 2, _cols[i])
	if sim.phase == Sim.GRID:
		var lit := sim.leds()
		p.rect(W * 0.5 - 20, 15, 40, 8, Color(Kit.INK, 0.8))
		for kk in 3:
			p.rect(W * 0.5 - 16 + kk * 12, 16, 8, 5, Kit.ALERT if kk < lit else Kit.SLATE_L)
		# The league on the grid (the DEV page's ladder, PR 2a), in the band.
		p.stamp(_w("league_" + sim.league), W * 0.5, 24, Kit.CHALK_D, 1, true)
	_draw_item_disc()
	if _flash_t > 0.0:
		p.stamp(_w("in_time"), W - safe.y - 4, H - 46, Kit.GOLD, 1, true)
	if _call_t > 0.0 and _call != "":
		var cw2 := Kit.text_w(_call, 2) + 10.0
		p.rect(W * 0.5 - cw2 * 0.5, BAND + 6, cw2, 20, Color(Kit.INK, 0.7))
		p.stamp(_call, W * 0.5, BAND + 6, _call_c, 2, true)
	_draw_strip()
	if _t < HINT_S and auto == "":
		var z := zones(_screen(), pt)
		var sc := _to_canvas((z["steer"] as Rect2).get_center())
		var kc := _to_canvas((z["kick"] as Rect2).get_center())
		p.stamp(_w("hint_steer"), sc.x, H - 40, Kit.CHALK_D, 1, true)
		p.stamp(_w("hint_kick" if sim.feel == "kick" else "hint_coffee"), minf(kc.x, W - 70), H - 40, Kit.CHALK_D, 1, true)


## Words with a dark outline (four stamps under, one over): the badge's.
func _outlined(t: String, x: float, y: float, c: Color, scale: int) -> void:
	if t == "":
		return
	var p := _hpen
	for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(1, 1)]:
		p.stamp(t, x + o.x, y + o.y, Kit.INK, scale)
	p.stamp(t, x, y, c, scale)

## The callout strip: bottom centre between the thumbs, two rows at most on a dark band.
func _draw_strip() -> void:
	if _strip_t <= 0.0 or _strip == "":
		return
	var p := _hpen
	var rows := _strip.split("\n")
	var w := 0.0
	for r in rows:
		w = maxf(w, Kit.text_w(r))
	var h := rows.size() * 10.0 + 3.0
	var y := H - 8.0 - h
	p.rect(W * 0.5 - w * 0.5 - 5, y, w + 10, h, Color(Kit.INK, 0.8))
	p.rect(W * 0.5 - w * 0.5 - 5, y, w + 10, 1, _strip_c)
	for i in rows.size():
		p.stamp(rows[i], W * 0.5, y + 1 + i * 10, Kit.LINE if i > 0 else _strip_c, 1, true)


## The safe area's left and right insets on the canvas.
func _safe_canvas() -> Vector2:
	var s := _screen()
	var safe: Rect2 = ScreenPoints.measure(s)["safe"]
	var a := _to_canvas(safe.position)
	var b := _to_canvas(safe.end)
	return Vector2(maxf(0.0, a.x), maxf(0.0, W - b.x))


## The cost line (critique-2 item 14), what cost most in seconds: [kind, seconds, count or %]. Kinds:
## "walls" and "inbox" measured from the speed lost; "start" by the grade and "rhythm" by the share of
## kicks out of time, both from B2's seconds in chair_race.json `card`; "clean" when none reaches
## `card.clean` s.
func cost_of() -> Array:
	if sim == null:
		return ["clean", 0.0, 0]
	var c: Dictionary = Sim.table().get("card", {})
	var st: Dictionary = c.get("start", {})
	# 13.10 (Astra's critique): the office's hazards are measured too and can be what cost most.
	var rows: Array = [["walls", float(_lost["walls"]), _walls_n], ["inbox", float(_lost["inbox"]), _hits_n],
			["office", float(_lost["office"]), _office_n]]
	rows.append(["start", float(st.get(sim.start_grade[0], 0.0)), 0])
	if sim.feel == "kick" and sim.kicks[0] >= 10:
		var off := 1.0 - float(sim.in_rhythm[0]) / float(sim.kicks[0])
		var laps := float(sim.lap_times.size())
		rows.append(["rhythm", laps * float(c.get("rhythm_lap", 0.97)) * off / maxf(float(c.get("rhythm_off", 0.4)), 0.05), roundi(off * 100.0)])
	var best: Array = ["clean", 0.0, 0]
	for r: Array in rows:
		if float(r[1]) > float(best[1]):
			best = r
	if float(best[1]) < float(c.get("clean", 0.15)):
		return ["clean", float(best[1]), 0]
	return best


## PR 3b: seconds to the hundredth as the language writes them (a lap against the ghost).
static func secs2(t: float) -> String:
	var s := "%.2f" % t
	return s.replace(".", ",") if not Lang.is_en() else s


## Seconds as the language writes them (a comma in Polish).
static func secs(t: float) -> String:
	var s := "%.1f" % t
	return s.replace(".", ",") if not Lang.is_en() else s


## The card at your finish (13.2 G, critique-2 items 13 and 14): your place, the measured gap, what cost
## most in seconds, the laps (the best gold), the result line, AGAIN under the right thumb (armed once
## every finger is up and ARM_S s have passed), BACK.
func _draw_card() -> void:
	var p := _hpen
	var r := _result
	var cw := 270.0
	var ch := 112.0
	var x0 := (W - cw) * 0.5
	var y0 := 22.0
	# PR 3a: the payslip beside the card (the pair centred; the card narrows on a 4:3 screen).
	var has_slip := not slip.is_empty()
	# 13.10: clear of the ✕ (its native disc sat over the payslip's corner).
	var qb := _to_canvas((zones(_screen(), pt)["quit"] as Rect2).end)
	y0 = maxf(y0, minf(qb.y + 3.0, H - 64.0 - ch))
	if has_slip:
		cw = minf(270.0, W - SLIP_W - 18.0)
		x0 = (W - cw - SLIP_W - 6.0) * 0.5
		_draw_slip(x0 + cw + 6.0, y0)
	var place := int(r.get("place", 0))
	var done := bool(r.get("finished", false))
	p.card(x0, y0, cw, ch, Color(Kit.INK, 0.94), Kit.GOLD if place == 1 and done else Kit.CHALK_D)
	p.rect(x0 + 1, y0 + 1, cw - 2, 22, Color(Kit.SLATE_D, 0.9))
	var head := _w("no_finish")
	if after:
		# PR 3b: the session's best lap and the ghost's news (the slip is the medal slip).
		var bl := float(r.get("best_lap", INF))
		p.text(_w("ah_best") % (secs2(bl) if bl < INF else "-"), x0 + 8, y0 + 3, Kit.GOLD, 2)
		var rec0 := str(slip.get("record", ""))
		if rec0 != "":
			p.text(rec0, x0 + cw - 8 - Kit.text_w(rec0), y0 + 8, Kit.GOLD)
	elif done:
		p.text(_w("place_big") % place, x0 + 8, y0 + 3, Kit.GOLD if place == 1 else Kit.LINE, 2)
		var g: Array = r.get("gap", [0.0, -1, true])
		var who := ""
		if int(g[1]) > 0:
			var b := Sim.bot(sim.ids[int(g[1])])
			var nm: Array = b.get("short", b.get("name", ["", ""]))
			who = Lang.pick(str(nm[0]), str(nm[1])) if nm.size() == 2 else ""
		var t := secs(float(g[0])) + ("" if bool(g[2]) else "+")
		head = _w("gap_ahead") % [t, who] if place == 1 else _w("gap_behind") % [t, who]
		var rec := str(slip.get("record", ""))
		if rec != "":
			p.text(rec, x0 + cw - 8 - Kit.text_w(rec), y0 + 2, Kit.GOLD)
		if int(g[1]) > 0:
			p.text(head, x0 + cw - 8 - Kit.text_w(head), y0 + (12 if rec != "" else 8), Kit.GOLD if place == 1 else Kit.LINE)
	else:
		p.text(head, x0 + 8, y0 + 3, Kit.ALERT, 2)
	# What cost most, in seconds.
	var y := y0 + 28.0
	var cost := cost_of()
	p.text(_w("cost_head"), x0 + 8, y, Kit.CHALK_D)
	var cl := _w("cost_clean")
	var cc := Kit.GO
	match str(cost[0]):
		"walls":
			cl = _w("cost_walls") % [int(cost[2]), secs(float(cost[1]))]
			cc = Kit.ALERT
		"inbox":
			cl = _w("cost_inbox") % [int(cost[2]), secs(float(cost[1]))]
			cc = Kit.ALERT
		"office":
			cl = _w("cost_office") % [int(cost[2]), secs(float(cost[1]))]
			cc = Kit.ALERT
		"start":
			cl = _w("cost_start") % secs(float(cost[1]))
			cc = Kit.AMBER
		"rhythm":
			cl = _w("cost_rhythm") % [int(cost[2]), secs(float(cost[1]))]
			cc = Kit.AMBER
	p.text(cl, x0 + 8, y + 10, cc)
	# The laps, the best gold.
	var laps: PackedFloat64Array = r.get("laps", PackedFloat64Array())
	var best := INF
	for t in laps:
		best = minf(best, t)
	y += 26.0
	p.rect(x0 + 6, y - 3, cw - 12, 1, Kit.SLATE_L)
	var shown := mini(laps.size(), 3)
	var first := laps.size() - shown
	if laps.size() > 3 and laps.find(best) < first:
		first = laps.find(best)
	for li in shown:
		var at := first + li
		var t := laps[at]
		var lx := x0 + 8 + li * (cw - 16) / 3.0
		p.text(_w("lap_n") % (at + 1), lx, y, Kit.CHALK_D)
		p.text(secs(t) if t < 60.0 else "%d:%04.1f" % [int(t) / 60, fmod(t, 60.0)], lx + 38, y, Kit.GOLD if t == best else Kit.LINE)
	# The result's line, wrapped to two rows.
	y += 14.0
	var tag := "dnf" if not done else ("p1" if place == 1 else ("p23" if place <= 3 else "p46"))
	# Pass 3: the line is drawn once a result (the card redraws while AGAIN arms; a new roll each redraw
	# made it change under the reader's eyes).
	if not r.has("words"):
		r["words"] = _line("chair_result", tag) if not after else ""
	var words := str(r["words"])
	if words != "":
		var rows := Kit.wrap(words, int(cw - 16))
		for i in mini(rows.size(), 3):
			p.text(rows[i], x0 + 8, y + i * 10, Kit.CHALK_D)
	var z := zones(_screen(), pt)
	var kc := _to_canvas((z["kick"] as Rect2).get_center())
	var sc := _to_canvas((z["steer"] as Rect2).get_center())
	var bw := 74.0
	_again_rect = Rect2(clampf(kc.x - bw * 0.5, 0, W - bw), H - 58, bw, 30)
	_back_rect = Rect2(clampf(sc.x - bw * 0.5, 0, W - bw), H - 58, bw, 30)
	if visit:
		bw = 96.0
		_again_rect = Rect2(clampf(kc.x - bw * 0.5, 0, W - bw), H - 58, bw, 30)
		_back_rect = Rect2(clampf(sc.x - bw * 0.5, 0, W - bw), H - 58, bw, 30)
	p.button(_again_rect.position.x, _again_rect.position.y, bw, _w("rematch" if visit and not after else "again"), _armed, 30)
	p.button(_back_rect.position.x, _back_rect.position.y, bw, _w("lift_down" if visit else "back"), false, 30)


## PR 3a: the payslip on paper beside the card (chair-race.md 13.9): its rows from `slip` (ui key, zł),
## TOTAL, or the spent budget / the walk-out in place of the pay.
func _draw_slip(x: float, y: float) -> void:
	var p := _hpen
	var rows: Array = slip.get("rows", [])
	var h := 112.0
	p.card(x, y, SLIP_W, h, Kit.FOAM, Kit.PAPER_D)
	for k in range(0, int(SLIP_W), 6):
		p.rect(x + k + 1, y + h, 3, 2, Kit.FOAM)
	p.text(_w(str(slip.get("title", "slip_title"))), x + SLIP_W * 0.5, y + 4, Kit.INK, 1, true)
	p.rect(x + 6, y + 14, SLIP_W - 12, 1, Kit.PAPER_D)
	var ry := y + 19.0
	for row: Array in rows:
		var zl := int(row[1])
		var amount := ("-%d ZŁ" % -zl) if zl < 0 else "%d ZŁ" % zl
		p.text(_w(str(row[0])), x + 6, ry, Kit.SLATE_D)
		p.text(amount, x + SLIP_W - 6 - Kit.text_w(amount), ry + (10 if Kit.text_w(_w(str(row[0]))) + Kit.text_w(amount) > SLIP_W - 16 else 0),
				Kit.ALERT if zl < 0 else Kit.INK)
		ry += 10.0 if Kit.text_w(_w(str(row[0]))) + Kit.text_w(amount) <= SLIP_W - 16 else 20.0
	for note in ["spent", "quit"]:
		if bool(slip.get(note, false)):
			for line in Kit.wrap(_w("slip_" + note), int(SLIP_W - 12)):
				p.text(line, x + 6, ry, Kit.CUP_D)
				ry += 10.0
	# PR 3b: the slip's own lines (respect, a medal kept, a new chair), in the player's language already.
	for note: String in slip.get("lines", []):
		for line in Kit.wrap(note, int(SLIP_W - 12)):
			if ry < y + h - 32:
				p.text(line, x + 6, ry, Kit.BOTTLE)
				ry += 10.0
	p.rect(x + 6, y + h - 22, SLIP_W - 12, 1, Kit.INK)
	var total := int(slip.get("total", 0))
	var tt := ("-%d ZŁ" % -total) if total < 0 else "%d ZŁ" % total
	p.text(_w("slip_total"), x + 6, y + h - 17, Kit.INK)
	p.text(tt, x + SLIP_W - 6 - Kit.text_w(tt, 1), y + h - 17, Kit.CUP_D if total < 0 else Kit.BOTTLE)
