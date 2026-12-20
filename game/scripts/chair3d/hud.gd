extends Control
## Circle Back's race HUD and touch controls (floor.gd's overlay): the standing card (place, lap, time), the floor plan with the room's
## name, the inbox (the document held), pause, the speed and overtime charge, and the touch pads: a steering
## strip and BACK KICK bottom left, NITRO, COAST and DRIFT bottom right with ↻ and ITEM above. Every pad
## tracks its own finger (multitouch); a finger that slides off keeps its pad until it lifts, as in the
## original. The pause sheet and the result card are drawn here too, with their buttons.

const Words := preload("res://scripts/chair3d/words.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const Track := preload("res://scripts/chair3d/track.gd")
const Race := preload("res://scripts/chair3d/race.gd")
## The host's words (chair_race.json `ui`): the payslip's rows arrive as [key, zł].
const Sim := preload("res://scripts/chair_sim.gd")

const UiKit := preload("res://scripts/ui_kit.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")
const Lang := preload("res://scripts/lang.gd")

## floor.gd, the owner of the race this HUD reads.
var view: CanvasLayer
var layout := Layout.new()
var _pads: Dictionary[String, Rect2] = {}
## Finger index → pad name (-1 the mouse).
var _fingers := {}
var _steer := 0.0
var _steer_finger := -99
var _msg := ""
var _msg_t := 0.0
var _cap := ""
var _cap_who := ""
var _cap_t := 0.0
## Where the last nitro came from and when it was spent (ui.js `nitroFeedback`, 6f1aa06), in race time.
var _nitro_last := {}
var _nitro_spent := {}
## The original's status note (broadcast.js `status`): the last lap's split and who just passed the
## player, with the race time they happened at.
var _split := ""
var _split_at := -99.0
var _outpaced := ""
var _outpaced_at := -99.0
## Incoming item cue, dated in the current race so pauses and race changes are handled by the HUD.
var _warning: Dictionary = {}
var _plan: PackedVector2Array = PackedVector2Array()
## A clean frame for a reel (shot_chair3d.gd `--clean`): no standing card, plan, inbox, pause, speed or
## pads; the banners, the status note, the captions, the countdown and the cards stay.
var clean := false
var _plan_box := Rect2()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.warm_fonts(self, [500, 600])
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	resized.connect(queue_redraw)
	var track: RefCounted = Track.get_shared()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var s := 0.0
	while s < track.length:
		var a: Array = track.at(s, 0.0)
		var p := Vector2(float(a[0]), float(a[1]))
		_plan.append(p)
		lo = lo.min(p)
		hi = hi.max(p)
		s += 3.0
	_plan_box = Rect2(lo, hi - lo)


func reset() -> void:
	_msg = ""
	_msg_t = 0.0
	_split = ""
	_split_at = -99.0
	_outpaced = ""
	_outpaced_at = -99.0
	release()


func release() -> void:
	_fingers.clear()
	_steer = 0.0
	_steer_finger = -99


## The held touch controls, read by floor.gd every frame.
func held() -> Dictionary:
	var out := {"steer": _steer}
	for f: int in _fingers:
		out[_fingers[f]] = true
	return out


## A race event worth a line at the top (the original's AB banner and pay stamps).
func event(e: Dictionary) -> void:
	var t: float = view.race.time if view != null and view.race != null else 0.0
	if str(e["type"]) == "pass" and int(e.get("slot", -1)) != 0 and int(e.get("seat", -1)) == 0:
		for r: RefCounted in view.race.riders:  # main.js: a colleague passed the player
			if r.slot == int(e["slot"]):
				_outpaced = _first_name(r.id)
				_outpaced_at = t
	if int(e.get("slot", -1)) != 0:
		return
	var type := str(e["type"])
	if type == "lap" and float(e.get("time", 0.0)) > 0.0:
		_split = _lap_split(int(e["lap"]), float(e["time"]))
		_split_at = t
	if type == "warning":
		_warn_item(e)
		return
	if type in ["pay", "lap", "stage1", "stage2", "pickup"] and view != null and view.race != null:
		if _warning_active(view.race) or view.race.player().lock_alert > 0.0:
			return
	match type:
		"pay":
			var chain := int(e.get("chain", 1))
			var award: String = Words.named("awards", str(e["key"]))
			_say("%s%s  ·  %d %s" % [award, " ×%d" % chain if chain > 1 else "", int(e["value"]), Words.w("pln")])
		"lap":
			_say(Words.w("lap_d_3") % int(e["lap"]))
		"stage1", "stage2":
			_say("AB  ·  +%.2f %s" % [float(e.get("charge", 0.0)), Words.w("charge")])
		"pickup":
			_say(Words.w("new_document"))
		"spin":
			_say(Words.w("spinout"))
		"circle":
			_say(Words.w("full_circle"))
		"split":  # the Appeal's sector lines (floor.gd `_split`)
			_say(str(e.get("text", "")))
		"approved":
			_nitro_last = {"at": _now(), "source": "pad", "gain": int(e.get("gain", 0))}
		"nitroGain":
			_nitro_last = {"at": _now(), "source": str(e.get("source", "")), "gain": int(e.get("gain", 0))}
		"boost":
			if str(e.get("cause", "")) in ["nitro", "double"]:
				_nitro_spent = {"at": _now(), "double": str(e["cause"]) == "double"}


## Side of the sender for HR, or of the nearest matching document already seen by this rider.
func _warn_item(e: Dictionary) -> void:
	var race: RefCounted = view.race
	var me: Race.Rider = race.player()
	var item := int(e["item"])
	var source := int(e["source"])
	var side := 0.0
	if item == 4:
		if _warning_active(race) and int(_warning["item"]) != 4:
			return
		if me.filer >= 0 and me.filer < race.riders.size():
			var filer: Race.Rider = race.riders[me.filer]
			if filer.id == source:
				side = filer.x - me.x
	else:
		var nearest := 11.0
		for p: Race.Hazard in race.hazards:
			if p.owner != source or p.mail != (item == 1) or (p.seen & (1 << me.id)) == 0:
				continue
			var distance: float = race.track.diff(p.s, me.s)
			var dx := p.x - me.x
			if distance > 0.0 and distance < nearest and absf(dx) < 2.1:
				nearest = distance
				side = dx
	var direction := "left" if side < -.18 else ("right" if side > .18 else ("behind" if item == 4 else "ahead"))
	var symbol: String = {"left": "←", "right": "→", "behind": "↓", "ahead": "↑"}[direction]
	var name := Words.w("warning_hr") if item == 4 else Words.list("items")[item]
	var icon := "▣" if item == 4 else ("✉" if item == 1 else "▲")
	_warning = {"race": race.get_instance_id(), "until": int(e["tick"]) * Race.TICK + .55, "item": item,
			"text": "%s · %s" % [name, Words.w("warning_" + direction)], "symbol": icon + " " + symbol}
	if not draw.is_connected(_draw_warning_icon):
		draw.connect(_draw_warning_icon)
	_msg_t = 0.0


func _warning_active(race: RefCounted) -> bool:
	return int(_warning.get("race", 0)) == race.get_instance_id() and race.time < float(_warning["until"])


## Draw over the race view, independently of the layout of the status and subtitle strips.
func _draw_warning_icon() -> void:
	if view.race == null or view.phase != view.Phase.RACE or not _warning_active(view.race) or view.race.player().finish > 0.0:
		return
	var scale_factor := maxf(1.0, _k)
	var center := size * Vector2(.5, .39)
	var badge := Rect2(center - Vector2(35.0, 17.0) * scale_factor, Vector2(70.0, 34.0) * scale_factor)
	draw_rect(badge, INK)
	draw_string(_bold, badge.position + Vector2(0.0, 26.0) * scale_factor, _warning["symbol"],
			HORIZONTAL_ALIGNMENT_CENTER, badge.size.x, roundi(28.0 * scale_factor), GOLD)


func _now() -> float:
	return float(view.race.time) if view != null and view.race != null else 0.0


## Clears the nitro feedback at a new race (ui.js: on menu and count).
func new_race() -> void:
	_nitro_last = {}
	_nitro_spent = {}


## What the nitro meter says now (nitro.js `nitroInfo`): {ready, active, source, value, gain, first, second}.
func nitro_info(me: RefCounted, t: float) -> Dictionary:
	var amount: float = me.nitro
	var ready := floori(amount)
	var active: bool = me.nitro_time > 0.0
	var spent_at := float(_nitro_spent.get("at", -10.0))
	var gain := not _nitro_last.is_empty() and t >= float(_nitro_last["at"]) - .1 and t - float(_nitro_last["at"]) < 1.35 \
			and float(_nitro_last["at"]) >= float(_nitro_spent.get("at", -1.0))
	var source := ""
	var value := ""
	if gain:
		source = Words.w("nitro_" + str(_nitro_last["source"]))
		var g := int(_nitro_last["gain"])
		value = "+%d%%" % g if g > 0 else (Words.w("nitro_full") if ready == 2 else "<1%")
	elif active:
		var dbl := bool(_nitro_spent.get("double", false))
		source = Words.w("nitro_double" if dbl else "nitro_active")
		value = "×2" if dbl else "×1"
	elif ready == 2:
		source = Words.w("nitro_double_ready")
	elif me.nitro_time <= 0.0 and me.wall <= 0.0 and me.impact <= 0.0 and me.spin <= 0.0 and me.v > 5.0:
		source = Words.w("nitro_clean")
		value = "+%s%%/s" % str(snappedf((.133 if me.kit == 3 else .11) * 100.0, .1)).trim_suffix(".0")
	else:
		source = Words.w("nitro_paused") if (me.wall > 0.0 or me.spin > 0.0 or me.impact > 0.0) else Words.w("nitro_drive_18")
	return {"ready": ready, "active": active, "source": source, "value": value, "gain": gain,
			"first": clampf(amount, 0.0, 1.0), "second": clampf(amount - 1.0, 0.0, 1.0)}


static func _pct(x: float) -> int:
	return 100 if x >= 1.0 else mini(99, floori(100.0 * x + 1e-8))


## A spoken line's caption (sound.gd): who and what, low in the middle, for `t` s.
func caption(text: String, who: String, t: float) -> void:
	_cap = text
	_cap_who = who
	_cap_t = t


## main.js `event('lap')`: "Lap 1 · 0:21.034 · -0.412 s" against the player's best earlier lap.
func _lap_split(lap: int, time: float) -> String:
	var me: RefCounted = view.race.player()
	var best := INF
	for i in maxi(0, me.laps.size() - 1):
		best = minf(best, float(me.laps[i]))
	var text := "%s %d  ·  %s" % [Words.w("lap_short"), lap - 1, clock_text(time)]
	if not is_inf(best):
		var gap := roundi(time * 1000.0) - roundi(best * 1000.0)
		text += "  ·  %s%.3f s" % ["+" if gap > 0 else "", gap / 1000.0]
	return text


func _first_name(id: int) -> String:
	return str(Words.employee(id)["name"]).get_slice(" ", 0) if id >= 0 else ""


## The original's one status note at the top (broadcast.js `status`), first match wins: the HR file
## (out of office, fired, rehired, the lock), the lap split, the tray trade, the route bonus (bypass,
## slide deck), the promotion, and who just took the player's spot.
func status_note(race: RefCounted, me: RefCounted) -> String:
	if _warning_active(race):
		return str(_warning["text"])
	if me.defense > 0.0:
		return Words.w("note_out_of_office")
	if me.filed > 0.0:
		return Words.w("note_fired_approved")
	if me.terminated > 0.0:
		return Words.w("note_fired")
	if me.rehired > 1.0:
		return Words.w("note_rehired")
	if me.lock_alert > 0.0:
		return Words.w("note_lock_alert")
	if me.lock > 0.0:
		var who := ""
		var slot: int = me.file_seat
		if slot >= 0 and slot < race.riders.size():
			var target: Race.Rider = race.riders[slot]
			if target.id == me.target and target.id >= 0:
				who = str(Words.employee(target.id)["name"])
		return Words.w("note_hr_file") % (who if who != "" else Words.w("note_pending"))
	if _split != "" and race.time - _split_at < 2.0:
		return _split
	if me.traded > 0.0:
		return Words.w("note_traded")
	var s: float = Track.get_shared().wrap_s(me.s)
	if me.escaped > 0 and s > 313.0 and s < 329.0:
		return Words.w("note_bypass")
	if me.deck > 0 and s > 84.0 and s < 102.0:
		return Words.w("note_deck")
	if me.grade_time > 0.0:
		return Words.w("note_promoted") % Words.list("grades")[clampi(me.grade, 0, 4)]
	if _outpaced != "" and race.time - _outpaced_at < 1.4:
		return Words.w("note_took_spot") % _outpaced
	return ""


func _say(t: String) -> void:
	_msg = t
	_msg_t = 1.6


func _process(dt: float) -> void:
	_msg_t = maxf(0.0, _msg_t - dt)
	_cap_t = maxf(0.0, _cap_t - dt)


# --- drawing -----------------------------------------------------------------------------------------

func _draw() -> void:
	_pads.clear()
	if view == null or view.race == null:
		return
	layout.update(size)
	var race: RefCounted = view.race
	var me: RefCounted = race.player()
	match view.phase:
		view.Phase.REPLAY:
			_replay_strip()
		view.Phase.PROMO:
			_promotion(me)
		view.Phase.PAUSED:
			_pause_sheet()
		view.Phase.CARD:
			if view.standings:
				_standings(race, me)
			else:
				_result_card(race, me)
		_:
			_racing(race, me)


func _racing(race: RefCounted, me: RefCounted) -> void:
	var intro: bool = view.phase == view.Phase.COUNT and view.stage != null and not view.stage.skip_intro and not view.stage.reduced
	var portrait := size.x < size.y
	var pt := layout.pt
	var hits := layout.race_hits
	if not clean:
		_card_standing(race, me)
		_floor_plan(race, me)
		if not race.trial and not intro:
			_inbox(me)
		if intro:
			_pad_rect("skip", hits["skip"], Words.w("skip") + " ›")
			var line := Words.w("intro_floor_line" if view.count > 2.0 else "intro_nitro_line")
			_banner(line, 12 if not portrait else 150, UiKit.GOLD, portrait)
			_rival_memo(race, me)
		else:
			_pad_rect("pause", hits["pause"], "Ⅱ")
		_speed(me)

	var top := 12.0 if not portrait else (90.0 if clean else 150.0)
	if _msg_t > 0.0:
		_banner(_msg, top, UiKit.INK, portrait)
	var note := status_note(race, me) if view.phase == view.Phase.RACE and me.finish <= 0.0 else ""
	if not note.is_empty():
		_banner(note, top + 38, UiKit.SUB, portrait)
	if _cap_t > 0.0 and not _cap.is_empty():
		var w := minf(460.0, layout.points.x - 24.0)
		var cap := layout.rect((layout.points.x - w) * .5, layout.points.y - 130, w, 54)
		layout.panel(self, cap)
		layout.label(self, layout.inset(cap, 6), "%s · %s" % [_cap_who, _cap], UiKit.T_META,
			UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER, 2, 500)
	if not clean and view.device == "touch" and view.phase in [view.Phase.RACE, view.Phase.COUNT]:
		_touch_pads(me)
	if view.phase == view.Phase.COUNT or (view.phase == view.Phase.RACE and race.time < 0.6):
		var counting: bool = view.phase == view.Phase.COUNT
		var cue := str(ceili(view.count)) if counting else Words.w("go_signal")
		layout.label(self, layout.safe, cue, 110, UiKit.INK if counting else UiKit.GOLD,
			HORIZONTAL_ALIGNMENT_CENTER, 1, 600, false, UiKit.px(5, pt))


func _banner(t: String, y: float, ink: Color, portrait: bool) -> void:
	var w := minf(440.0, layout.points.x - (24.0 if portrait else 418.0))
	var r := layout.rect((layout.points.x - w) * .5, y, w, 35)
	layout.panel(self, r)
	layout.label(self, layout.inset(r, 4), t, UiKit.T_NAME, ink, HORIZONTAL_ALIGNMENT_CENTER)


## The nearest rival's memo during the opening fly-by.
func _rival_memo(race: RefCounted, me: RefCounted) -> void:
	if view.count <= 1.1 or race.riders.size() < 2:
		return
	var rival: RefCounted = null
	var best := INF
	for k: RefCounted in race.riders:
		if k == me:
			continue
		var d := Vector2(k.x - me.x, k.s - me.s).length()
		if d < best:
			best = d
			rival = k
	var key := "memo_default"
	var cands: Array = race.candidates
	if rival.slot in cands:
		key = "memo_nitro"
	elif rival.id == 3:
		key = "memo_line"
	elif rival.id == 6:
		key = "memo_slip"
	elif rival.id == 0:
		key = "memo_quick"
	elif rival.id == 8:
		key = "memo_drift"
	var y := 190.0 if size.x < size.y else 52.0
	var r := layout.rect(layout.points.x * .5 - 140, y, 280, 78)
	layout.panel(self, r)
	_line(r, 10, 4, 24, str(Words.employee(rival.id)["name"]), UiKit.T_NAME)
	_line(r, 10, 30, 45, Words.w(key), UiKit.T_META, UiKit.SUB, 2, 500)


func _card_standing(race: RefCounted, me: RefCounted) -> void:
	var r := layout.rect(8, 8, 199, 65)
	var face := layout.rect(14, 15, 48, 51)
	var employee := Words.employee(me.id)
	layout.panel(self, r)
	layout.panel(self, face, Color(employee["colour"]), UiKit.R_SMALL)
	layout.label(self, face, str(employee["initials"]), UiKit.T_SCREEN, UiKit.ON_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var rank := Words.w("trial_short") if race.trial else "%d/%d" % [me.rank, race.riders.size()]
	layout.label(self, layout.rect(65, 15, 53, 51), rank, UiKit.T_NAME, UiKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var laps := 1 if race.appeal else 3
	layout.label(self, layout.rect(122, 13, 82, 24), Words.w("lap_count") % [mini(me.lap, laps), laps], UiKit.T_LABEL, UiKit.SUB)
	layout.label(self, layout.rect(122, 37, 82, 29), clock_text(race.time if me.finish <= 0.0 else me.finish), UiKit.T_META)


func _floor_plan(race: RefCounted, me: RefCounted) -> void:
	var r := layout.rect(8, 81, 104, 96)
	var inner := layout.rect(16, 87, 88, 61)
	layout.panel(self, r)
	var sc := minf(inner.size.x / _plan_box.size.x, inner.size.y / _plan_box.size.y)
	var off := inner.position + (inner.size - _plan_box.size * sc) * .5
	var pts := PackedVector2Array()
	for p in _plan:
		pts.append(off + (p - _plan_box.position) * sc)
	pts.append(pts[0])
	draw_polyline(pts, UiKit.SUB, 2.4 * layout.pt, true)
	for rider: RefCounted in race.riders:
		var at: Array = race.track.at(rider.s, rider.x)
		var q := off + (Vector2(float(at[0]), float(at[1])) - _plan_box.position) * sc
		if rider.slot == 0:
			draw_rect(Layout.snap(Rect2(q - Vector2.ONE * 3 * layout.pt, Vector2.ONE * 6 * layout.pt)), UiKit.GOLD)
		else:
			draw_circle(q, 2.4 * layout.pt, Color(Words.employee(rider.id)["colour"]))
	var g: RefCounted = view.get("_ghost_r")
	if g != null:
		var at: Array = race.track.at(g.s, g.x)
		var q := off + (Vector2(float(at[0]), float(at[1])) - _plan_box.position) * sc
		draw_arc(q, 3 * layout.pt, 0, TAU, 12, UiKit.OFFICE, layout.pt, true)
	var room := zone(race.track.wrap_s(me.s))
	layout.label(self, layout.rect(11, 148, 98, 26), Words.list("rooms")[room].to_upper(),
		UiKit.T_LABEL, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER, 2)


func _inbox(me: RefCounted) -> void:
	var r := layout.race_hits["item_card"]
	layout.panel(self, r)
	var has: bool = me.item >= 0
	var t := Words.list("items")[me.item] if has else Words.w("inbox")
	if has and me.charges > 1:
		t += " ×%d" % me.charges
	var half := r.size.y * .5 / layout.pt
	_line(r, 8, 0, half, t, UiKit.T_META)
	_line(r, 8, half - 2, half, Words.w("e_use" if has else "inbox_empty"), UiKit.T_LABEL, UiKit.SUB)
	_pads["item_card"] = r


func _speed(me: RefCounted) -> void:
	var x := layout.points.x - 197
	var r := layout.rect(x, 185, 189, 65)
	layout.panel(self, r)
	layout.label(self, layout.rect(x + 4, 186, 66, 42), str(roundi(me.v * 3.6)), UiKit.T_SPEED,
		UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	layout.label(self, layout.rect(x + 4, 228, 66, 18), Words.w("speed_unit"), UiKit.T_LABEL,
		UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)
	layout.label(self, layout.rect(x + 76, 189, 107, 26), Words.w("overtime"), UiKit.T_LABEL, UiKit.SUB)
	for i in 2:
		var cell := layout.rect(x + 76 + i * 54, 220, 48, 20)
		var full := clampf(me.charge - i, 0.0, 1.0) if me.stage > i or me.drifting else 0.0
		layout.panel(self, cell, UiKit.RAISED, UiKit.R_SMALL)
		if full > 0.0:
			draw_rect(Layout.snap(Rect2(cell.position, Vector2(cell.size.x * full, cell.size.y))), UiKit.OFFICE)


func _touch_pads(me: RefCounted) -> void:
	var hits := layout.race_hits
	var stick := hits["stick"]
	_pads["stick"] = stick
	layout.panel(self, stick, UiKit.PEDAL, UiKit.R_CARD, UiKit.PEDAL_EDGE)
	var k := layout.race_scale
	var thumb_w := 46 * k
	var cx := stick.get_center().x + _steer * stick.size.x * .34 * .85
	layout.panel(self, Layout.snap(Rect2(cx - thumb_w * .5, stick.position.y + 6 * k,
		thumb_w, stick.size.y - 12 * k)), UiKit.RAISED_HI, UiKit.R_SMALL)
	for i in 2:
		var r := Rect2(stick.position + Vector2((stick.size.x - 28 * k) * i, 0), Vector2(28 * k, stick.size.y))
		layout.label(self, r, "‹" if i == 0 else "›", UiKit.T_SCREEN, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	var back_lit: bool = me.ready_spin
	_pad_rect("back", hits["back"], Words.w("release_360" if back_lit else ("kick_hold" if me.kick else "back_kick")), back_lit)
	var nitro := hits["nitro"]
	_pads["nitro"] = nitro
	layout.panel(self, nitro, UiKit.PEDAL, UiKit.R_CARD, UiKit.PEDAL_EDGE)
	var n := nitro_info(me, view.race.time)
	var half := nitro.size.y * .5
	for i in 2:
		var fraction: float = n["second"] if i == 0 else n["first"]
		if fraction > 0.0:
			var cell := Rect2(nitro.position + Vector2(2 * k, half * i + k),
				Vector2((nitro.size.x - 4 * k) * fraction, half - 2 * k))
			layout.panel(self, Layout.snap(cell), UiKit.OFFICE, UiKit.R_SMALL)
	var nt := Words.w("go_signal") if n["active"] else (Words.w("nitro_hold") if n["ready"] == 2
		else (Words.w("nitro_tap") if n["ready"] == 1 else "%d%%" % _pct(n["first"])))
	layout.label(self, layout.inset(nitro, 2), nt, UiKit.T_META, UiKit.INK,
		HORIZONTAL_ALIGNMENT_CENTER, 2, 600, false, UiKit.px(2, layout.pt))
	var sx := maxf(208 * k, size.x - 451 * k)
	var strip := Layout.snap(Rect2(sx, size.y - 36 * k, size.x - 251 * k - sx, 29 * k))
	if strip.size.x < 90 * layout.pt:
		strip = layout.rect(layout.points.x * .5 - 110, layout.points.y - 202, 220, 29)
	layout.panel(self, strip, UiKit.OFFICE if n["gain"] else UiKit.CARD, UiKit.R_SMALL)
	layout.label(self, layout.inset(strip, 2), " · ".join([Words.w("nitro"), str(n["source"]), str(n["value"])]).trim_suffix(" · "),
		UiKit.T_LABEL, UiKit.ON_GOLD if n["gain"] else UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_pad_rect("brake", hits["brake"], Words.w("coast"))
	_pad_rect("drift", hits["drift"], Words.w("release" if me.stage > 0 else "drift"), true)
	_pad_rect("item", hits["item"], Words.w("item"))
	_pad_rect("recover", hits["recover"], "↻")


## Pause, review and standings use safe-area sheets and native point sizes.
func _pause_sheet() -> void:
	var g := layout.pause()
	var r := g["sheet"]
	_sheet(r)
	_line(r, 12, 6, 35, Words.w("paused"), UiKit.T_SCREEN)
	_pad_rect("restart", g["restart"], Words.w("restart"))
	var station: String = Words.list("stations")[clampi(int(view.sound_fx.radio), 0, 2)] if view.sound_fx != null else ""
	_pad_rect("station", g["station"], "♪ " + station)
	_pad_rect("resume", g["resume"], Words.w("resume"), true)
	_pad_rect("leave", g["leave"], Words.w("lift_down"))
	_line(r, 12, 160, 26, Words.w("how_to_charge_nitro"), UiKit.T_NAME)
	var rows := [["guide_pad", "pad"], ["guide_drift", "drift"], ["guide_perfect", "perfect"],
		["guide_spin", "spin"], ["guide_gap", "gap"], ["guide_pass", "pass"]]
	var pt := layout.pt
	var cw := (r.size.x - (2 * Layout.PAD + Layout.PAD_SEPARATION) * pt) * .5
	for i in rows.size():
		var cx := r.position.x + 12 * pt + (i / 3) * (cw + Layout.PAD_SEPARATION * pt)
		var cell := Rect2(cx, r.position.y + (188 + (i % 3) * 21) * pt, cw, 21 * pt)
		var caption_text := Rect2(cell.position, Vector2(cell.size.x - 58 * pt, cell.size.y))
		layout.label(self, caption_text, Words.w(rows[i][0]), UiKit.T_META, UiKit.SUB)
		layout.label(self, cell, "+%d%%" % roundi(100.0 * float(Race.CHARGE[rows[i][1]])),
			UiKit.T_META, UiKit.OFFICE, HORIZONTAL_ALIGNMENT_RIGHT)
	_line(r, 12, 252, 62, Words.w("nitro_rule") + " " + Words.w("nitro_rule_2"), UiKit.T_META, UiKit.SUB, 3, 500)


func _result_card(race: RefCounted, me: RefCounted) -> void:
	var has_clip: bool = not race.trial and view.tape != null and view.tape.clip() != Vector2.ZERO
	var g := layout.review(race.trial, race.appeal, has_clip)
	var r := g["sheet"]
	_sheet(r)
	if race.trial:
		_trial_card(r, race, me)
	else:
		_cup_card(r, race, me)
		_pad_rect("standings", g["standings"], Words.w("final_standings"))
		if has_clip:
			_pad_rect("incident", g["incident"], Words.w("view_incident"))
	_pad_rect("again", g["again"], Words.w("race_again"), true)
	if race.appeal:
		_pad_rect("copy", g["copy"], Words.w("send_challenge"))
	_pad_rect("menu", g["menu"], Words.w("to_lobby"))


func _cup_card(r: Rect2, race: RefCounted, me: RefCounted) -> void:
	var pt := layout.pt
	var won: bool = me.rank <= 1
	_line(r, 12, 10, 36, Words.w("annual_review"), UiKit.T_SCREEN)
	var best := INF
	for t: float in me.laps:
		best = minf(best, t)
	_line(r, 12, 49, 25, "#%d  ·  %s  ·  %s" % [me.rank, Words.employee(me.id)["name"], clock_text(me.finish)],
		UiKit.T_NAME)
	_line(r, 12, 75, 22, Words.w("best_lap_s_bonus_d_pln") % [clock_text(best), int(me.stats.get("bonus", 0))],
		UiKit.T_META, UiKit.SUB, 1, 500)
	_line(r, 12, 98, 26, Words.w(verdict_key(me.rank, race.riders.size())), UiKit.T_META, UiKit.INK)
	_stamp(Words.w("stamp_cup_winner" if won else "stamp_review_filed"),
		Vector2(r.end.x - 108 * pt, r.position.y + 75 * pt), 1.0, 1.0)
	var rows: Array = view.slip.get("rows", [])
	var practice: bool = view.slip.get("practice", false)
	var y := 132.0
	if practice:
		_line(r, 12, y, 22, Words.w("after_hours_practice_unpaid"), UiKit.T_META, UiKit.SUB)
		y += 22
	for row: Array in rows:
		_pay_row(r, y, row)
		y += 21
	if view.slip.has("total") and not practice:
		_pay_line(r, y, Words.w("total"), "%d %s" % [int(view.slip["total"]), Words.w("zl")])
		y += 22
	_line(r, 12, y, 23, str(view.slip.get("record", "")), UiKit.T_META, UiKit.GOLD)


## Slip rows use the same vertical interval regardless of payout source.
const SLIP_ROW := 22.0
const STAMP_TILT := -0.16
const STAMP_BOX := Rect2(-6, -24, 142, 34)


static func slip_row_ys(n: int, top: float, k: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in n:
		out.append(top + i * SLIP_ROW * k)
	return out


static func stamp_y(rows: int, top: float, rest: float, k: float) -> float:
	if rows <= 0:
		return rest
	var last := slip_row_ys(rows, top, k)[rows - 1]
	return maxf(rest, last + 6.0 * k - stamp_top(k))


static func stamp_top(k: float) -> float:
	var hi := INF
	for c: Vector2 in [STAMP_BOX.position, Vector2(STAMP_BOX.end.x, STAMP_BOX.position.y)]:
		hi = minf(hi, (c * k).rotated(STAMP_TILT).y)
	return hi


func _trial_card(r: Rect2, race: RefCounted, me: RefCounted) -> void:
	var pt := layout.pt
	var res: Dictionary = view.result
	_line(r, 12, 10, 36, Words.w("promotion_appeal" if race.appeal else "time_trial_report"), UiKit.T_SCREEN)
	var goal: Dictionary = res.get("goal", {})
	var was := float(res.get("ghost_was", INF)) if not race.appeal else (float(goal.get("ms", 0)) / 1000.0 if not goal.is_empty() else INF)
	var approved: bool = me.finish > 0.0 and (is_inf(was) or me.finish < was) if not race.appeal else (not goal.is_empty() and me.finish < was)
	var half := (r.size.x - 36 * pt) * .5
	var left := Rect2(r.position + Vector2(12, 49) * pt, Vector2(half, 185 * pt))
	var right := Rect2(Vector2(r.end.x - 12 * pt - half, left.position.y), left.size)
	_line(left, 0, 0, 35, clock_text(me.finish), UiKit.T_SPEED)
	if not is_inf(was):
		var d: float = me.finish - was
		_line(left, 0, 38, 23, "%+.3f s" % d, UiKit.T_META, UiKit.ALERT_TEXT if d > 0.0 else UiKit.GO)
	var y := 62.0
	if race.appeal:
		var target := Words.w("first_benchmark") if goal.is_empty() else "%s · %s" % [str(goal.get("name", "")), clock_text(float(goal.get("ms", 0)) / 1000.0)]
		_line(left, 0, y, 40, Words.w("target") + "  " + target, UiKit.T_META, UiKit.SUB, 2)
		y += 40
		for i in mini(me.splits.size(), 3):
			_line(left, 0, y, 22, Words.w("split_at_d_m") % [132, 270, 316][i] + "  " + clock_text(me.splits[i]), UiKit.T_META)
			y += 22
	else:
		for i in me.laps.size():
			_line(left, 0, y, 22, Words.w("lap_number") % (i + 1) + "  " + clock_text(me.laps[i]), UiKit.T_META)
			y += 22
	var line := str(view.slip.get("record", ""))
	if line.is_empty():
		line = Appeal.verdict(roundi(me.finish * 1000.0), goal) if race.appeal else Words.w("trial_new" if approved else "trial_kept")
	_line(r, 12, 223, 32, line, UiKit.T_META, UiKit.GOLD)
	var slip: Array = view.slip.get("rows", [])
	var ys := slip_row_ys(slip.size(), 0, 1)
	for i in slip.size():
		_pay_row(right, ys[i], slip[i], 0)
	var stamp := Words.w(("stamp_approved" if approved else ("stamp_retry" if not goal.is_empty() else "stamp_filed")) if race.appeal
		else ("stamp_new_record" if approved else "stamp_on_file"))
	var sy := stamp_y(slip.size(), right.position.y + 18 * pt, right.position.y + 56 * pt, pt)
	_stamp(stamp, Vector2(right.get_center().x, sy), 1.0, 1.0)


func _pay_row(r: Rect2, y: float, row: Array, pad := 12.0) -> void:
	var words: Array = Sim.ui(str(row[0]))
	var name := Lang.pick(str(words[0]), str(words[1])) if words.size() >= 2 else str(row[0])
	_pay_line(r, y, name, "%+d %s" % [int(row[row.size() - 1]), Words.w("zl")], pad)


func _pay_line(r: Rect2, y: float, name: String, value: String, pad := 12.0) -> void:
	var pt := layout.pt
	var line := Rect2(r.position + Vector2(pad, y) * pt, Vector2(r.size.x - 2 * pad * pt, 21 * pt))
	layout.label(self, Rect2(line.position, Vector2(line.size.x - 82 * pt, line.size.y)),
		name, UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_LEFT, 1, 500)
	layout.label(self, line, value, UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)


## The verdict line by place.
static func verdict_key(rank: int, riders: int) -> String:
	if rank <= 1:
		return "verdict_1"
	if rank == 2:
		return "verdict_2"
	if rank >= riders:
		return "verdict_last"
	return "verdict_mid"


## The existing rubber stamp drop and reveal use the original timing.
func _stamp(word: String, at: Vector2, drop: float, alpha: float) -> void:
	var pt := layout.pt
	var m := layout.text(word, UiKit.T_NAME, 240 * pt)
	var widths: PackedFloat32Array = m["widths"]
	var w := minf(240 * pt, widths[0] + 17 * pt)
	var sc := lerpf(2.2, 1.0, drop)
	draw_set_transform(at.round(), STAMP_TILT, Vector2(sc, sc))
	var r := Layout.snap(Rect2(-w * .5, -17 * pt, w, 34 * pt))
	var ink := Color(Layout.STAMP, alpha)
	draw_rect(r, ink, false, 2.0 * pt)
	draw_rect(Layout.snap(r.grow(-3 * pt)), ink, false, pt)
	layout.label(self, r, word, UiKit.T_NAME, ink, HORIZONTAL_ALIGNMENT_CENTER)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _promotion(me: RefCounted) -> void:
	var t: float = view.promo_t
	var won: bool = me.rank <= 1
	var reduced: bool = "anim" in view.off
	var shown := 1.0 if reduced else clampf(t / .3, 0.0, 1.0)
	var card := layout.promotion()
	layout.panel(self, card, Color(UiKit.CARD, UiKit.CARD.a * shown), UiKit.R_SHEET, Color(UiKit.EDGE, UiKit.EDGE.a * shown))
	if shown < 1.0:
		return
	_line(card, 16, 9, 22, Words.w("promo_header"), UiKit.T_LABEL, UiKit.SUB)
	_line(card, 16, 33, 59, Words.w("promo_won" if won else "promo_review"), UiKit.T_SCREEN, UiKit.INK, 2, 600, true)
	var best := INF
	for lap: float in me.laps:
		best = minf(best, lap)
	_line(card, 16, 94, 24, "#%d  ·  %s  ·  %s" % [me.rank, Words.employee(me.id)["name"], clock_text(best)], UiKit.T_META)
	_line(card, 16, 119, 22, Words.list("grades")[clampi(me.grade, 0, 4)], UiKit.T_LABEL, UiKit.SUB)
	var pt := layout.pt
	var file := Layout.snap(Rect2(card.position + Vector2(16, 143) * pt, Vector2(card.size.x - 32 * pt, 68 * pt)))
	layout.panel(self, file, UiKit.RAISED)
	var boss: int = view.manager_id()
	var employee := Words.employee(boss)
	var face := _portrait(boss)
	var height := 56 * pt
	var aspect := float(face.get_width()) / face.get_height() if face != null else 184.0 / 220.0
	var fr := Layout.snap(Rect2(file.position + Vector2(8, 6) * pt, Vector2(height * aspect, height)))
	if face != null:
		draw_texture_rect(face, fr, false)
	else:
		draw_rect(fr, Color(employee["colour"]))
		layout.label(self, fr, str(employee["initials"]), UiKit.T_SCREEN, UiKit.ON_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_line(file, 64, 11, 24, str(employee["name"]), UiKit.T_NAME)
	_line(file, 64, 35, 24, Words.w("promo_your_manager"), UiKit.T_LABEL, UiKit.SUB)
	var land := 1.0 if reduced or not won else clampf(t / 1.2, 0.0, 1.0)
	var drop := 1.0 - pow(1.0 - land, 3.0)
	_stamp(Words.w("stamp_promoted"), Vector2(file.end.x - 72 * pt, file.position.y - 4 * pt), drop, clampf(land * 3.0, 0.0, 1.0))
	if not won or reduced or t >= 1.85:
		var place := Words.w("promo_place_%d" % clampi(me.rank, 1, 8))
		var punch := Words.w("promo_punch_won") if won else Words.w("promo_punch_d") % place
		_line(card, 16, 211, 49, punch, UiKit.T_NAME, Layout.STAMP, 2)
	_line(card, 16, 260, 34, Words.w("promo_earnings_d") % int(me.stats.get("bonus", 0)), UiKit.T_LABEL, UiKit.INK, 2)
	_line(card, 16, 297, 21, Words.w("promo_tap"), UiKit.T_LABEL, UiKit.SUB)
	_pads["promo"] = Layout.snap(layout.safe)


var _faces: Dictionary[int, Texture2D] = {}


## The 184×220 original headshots are loaded only when the manager file is shown.
func _portrait(id: int) -> Texture2D:
	if not _faces.has(id):
		var path := "res://art/chair3d/portraits/p%d.jpg" % id
		_faces[id] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _faces[id]


func _replay_strip() -> void:
	var tape: RefCounted = view.tape
	var clip: Vector2 = tape.clip()
	var w := minf(420.0, layout.points.x - 125.0)
	var plate := layout.rect(8, 8, w, 36)
	layout.panel(self, plate)
	layout.label(self, layout.inset(plate, 6), Words.w("replay_plate"), UiKit.T_LABEL)
	var title := Words.w(str(tape.best.get("key", "")))
	if title.contains("%s"):
		title = title % _first_name(int(tape.best.get("who", -1)))
	elif title.contains("%d"):
		title = title % int(tape.best.get("kmh", 0))
	if view.replay_t - clip.x < 2.1:
		var a := clampf((2.1 - (view.replay_t - clip.x)) * 4.0, 0.0, 1.0)
		var band := layout.rect(8, 48, w, 53)
		layout.panel(self, band, Color(UiKit.CARD, a))
		layout.label(self, layout.inset(band, 6), title, UiKit.T_SCREEN, Color(UiKit.INK, a),
			HORIZONTAL_ALIGNMENT_LEFT, 2)
	_pad_rect("incident", layout.rect(layout.points.x - 104, 8, 96, Layout.SECONDARY), Words.w("close"))
	var bar := layout.rect(8, layout.points.y - 12, layout.points.x - 16, 4)
	draw_rect(bar, UiKit.DIM)
	draw_rect(Layout.snap(Rect2(bar.position, Vector2(bar.size.x * clampf((view.replay_t - clip.x) /
		maxf(.01, clip.y - clip.x), 0, 1), bar.size.y))), UiKit.GOLD)


func _standings(race: RefCounted, me: RefCounted) -> void:
	var g := layout.standings()
	var r := g["sheet"]
	_sheet(r)
	_line(r, 12, 8, 34, Words.w("final_standings"), UiKit.T_SCREEN)
	_line(r, 12, 43, 24, " · ".join(Array(me.laps).map(func(t: float) -> String: return clock_text(t))),
		UiKit.T_META, UiKit.SUB, 1, 500)
	var rows: Array = race.order if not race.order.is_empty() else race.riders
	var pt := layout.pt
	var cw := (r.size.x - 32 * pt) * .5
	for i in rows.size():
		var rider: RefCounted = rows[i]
		var cx := r.position.x + 12 * pt + (i / 4) * (cw + 8 * pt)
		var row := Layout.snap(Rect2(cx, r.position.y + (72 + (i % 4) * 36) * pt, cw, 34 * pt))
		layout.panel(self, row, UiKit.GOLD_TINT if rider == me else UiKit.RAISED, UiKit.R_SMALL)
		var inside := layout.inset(row, 4)
		var name := Rect2(inside.position, Vector2(inside.size.x - 88 * pt, inside.size.y))
		layout.label(self, name, "%d. %s" % [i + 1, Words.employee(rider.id)["name"]], UiKit.T_META)
		layout.label(self, inside, clock_text(rider.finish) if rider.finish > 0.0 else "—",
			UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)
		if rider != me:
			draw_circle(Vector2(name.end.x - 4 * pt, name.get_center().y), 2.0 * pt, UiKit.SUB)
	_line(r, 12, 213, 20, "• " + Words.w("external_consultant"), UiKit.T_LABEL, UiKit.SUB)
	var feats: Array[String] = []
	var awards: Dictionary = me.stats.get("awards", {})
	for feat: String in awards:
		feats.append("%s +%d %s" % [Words.named("awards", feat), int(awards[feat]), Words.w("pln")])
	var bonus := Words.w("annual_bonus") + " · " + (" · ".join(feats) if not feats.is_empty() else "—")
	_line(r, 12, 234, 28, bonus, UiKit.T_LABEL, UiKit.INK, 2, 500)
	_pad_rect("standings", g["standings"], Words.w("return_to_review"), true)


func _sheet(r: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.SCRIM)
	layout.panel(self, r, UiKit.CARD, UiKit.R_SHEET, UiKit.EDGE, true)


func _line(r: Rect2, pad: float, y: float, h: float, title: String, role: float,
		ink := UiKit.INK, lines := 1, weight := 600, fit_required := false) -> void:
	var pt := layout.pt
	layout.label(self, Rect2(r.position + Vector2(pad, y) * pt, Vector2(r.size.x - 2 * pad * pt, h * pt)),
		title, role, ink, HORIZONTAL_ALIGNMENT_LEFT, lines, weight, false, 0, fit_required)


func _pad_rect(pad: String, r: Rect2, title: String, primary := false) -> void:
	_pads[pad] = r
	layout.button(self, r, title, primary, true, _fingers.values().has(pad))


## The original's room by track position (data.js `zone`).
static func zone(s: float) -> int:
	if s < 55.0 or s >= 365.0:
		return 0
	if s < 132.0:
		return 1
	if s < 182.0:
		return 2
	if s < 218.0:
		return 3
	if s < 270.0:
		return 4
	return 5


## Race time as the original prints it: 0:02.217.
static func clock_text(t: float) -> String:
	if t >= INF or t <= 0.0:
		return "–:––.–––"
	var m := floori(t / 60.0)
	return "%d:%06.3f" % [m, t - m * 60.0]


# --- touch -------------------------------------------------------------------------------------------

func _input(ev: InputEvent) -> void:
	if view == null or not view.inside or view.phase == view.Phase.MENU or view.sheet.visible:
		return
	var idx := -2
	var pos := Vector2.ZERO
	var down := false
	var moved := false
	if ev is InputEventScreenTouch:
		idx = (ev as InputEventScreenTouch).index
		pos = (ev as InputEventScreenTouch).position
		down = (ev as InputEventScreenTouch).pressed
	elif ev is InputEventScreenDrag:
		idx = (ev as InputEventScreenDrag).index
		pos = (ev as InputEventScreenDrag).position
		moved = true
	elif ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		idx = -1
		pos = (ev as InputEventMouseButton).position
		down = (ev as InputEventMouseButton).pressed
	elif ev is InputEventMouseMotion and _fingers.has(-1):
		idx = -1
		pos = (ev as InputEventMouseMotion).position
		moved = true
	else:
		return
	pos = get_global_transform_with_canvas().affine_inverse() * pos
	if moved:
		if idx == _steer_finger:
			_steer_at(pos)
		return
	if down:
		for pad: String in _pads:
			if (_pads[pad] as Rect2).has_point(pos):
				get_viewport().set_input_as_handled()
				_finger_down(idx, pad, pos)
				return
	else:
		if idx == _steer_finger:
			_steer_finger = -99
			_steer = 0.0
		_fingers.erase(idx)


func _finger_down(idx: int, pad: String, pos: Vector2) -> void:
	if pad == "item_card":
		pad = "item"
	view.device = "touch"
	if pad == "stick":
		if _steer_finger == -99:
			_steer_finger = idx
			_steer_at(pos)
		return
	if _fingers.values().has(pad):
		return
	if pad in ["back", "drift", "brake", "nitro"]:
		_fingers[idx] = pad
	view.press(pad)


func _steer_at(pos: Vector2) -> void:
	var r: Rect2 = _pads.get("stick", Rect2())
	if r.size.x <= 0.0:
		return
	var d := clampf((pos.x - r.position.x - r.size.x * .5) / (r.size.x * .34), -1.0, 1.0)
	_steer = 0.0 if absf(d) < .09 else d
