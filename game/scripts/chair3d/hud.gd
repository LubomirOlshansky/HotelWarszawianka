extends Control
## Floor 38's race readouts, ticker, captions and sheets. Each driving pad owns its initiating
## finger until release or interruption. The layout supplies the painted and interactive bounds.

const Words := preload("res://scripts/chair3d/words.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const Track := preload("res://scripts/chair3d/track.gd")
const Race := preload("res://scripts/chair3d/race.gd")
## The host's words (chair_race.json `ui`): the payslip's rows arrive as [key, zł].
const Sim := preload("res://scripts/chair_sim.gd")

const UiKit := preload("res://scripts/ui_kit.gd")
const Motion := preload("res://scripts/chair3d/motion.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")
const Lang := preload("res://scripts/lang.gd")
const Ticker := preload("res://scripts/messages.gd").RaceTicker

## floor.gd, the owner of the race this HUD reads.
var view: CanvasLayer
var layout := Layout.new()
var _pads: Dictionary[String, Rect2] = {}
var _painted_phase := -1
var motion := Motion.new()
var focused := ""
var _scroll := 0
var _scroll_max := 0
var _scroll_body := Rect2()
var _scroll_at := Vector2.INF
var _scroll_source := ""
var _sheet_alpha := 1.0
## Finger index → pad name (-1 the mouse).
var _fingers := {}
var _steer := 0.0
var _steer_finger := -99
var _downs := {}
var _ticker := Ticker.new()
var captions := true
var _cap := ""
var _cap_who := ""
var _cap_t := 0.0
var _nitro_double := false
## Incoming item cue, dated in the current race so pauses and race changes are handled by the HUD.
var _warning: Dictionary = {}
var _plan: PackedVector2Array = PackedVector2Array()
## The clean reel keeps the ticker, captions, countdown and review cards.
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
	_pads.clear()
	_ticker = Ticker.new()
	_warning.clear()
	_cap = ""
	_cap_t = 0.0
	_nitro_double = false
	release()

func release(forget_pointers := false) -> void:
	if forget_pointers:
		_downs.clear()
	_fingers.clear()
	_steer = 0.0
	_steer_finger = -99


## The held touch controls, read by floor.gd every frame.
func held() -> Dictionary:
	var out := {"steer": _steer}
	for pad: String in _fingers.values():
		out[pad] = true
	return out


## Transient notices share the race ticker and take their time from the originating tick.
func event(e: Dictionary) -> void:
	var race: RefCounted = view.race
	var at := int(e.get("tick", race.tick)) * Race.TICK
	var type := str(e["type"])
	var slot := int(e.get("slot", -1))
	if type == "pass" and slot > 0 and int(e.get("seat", -1)) == 0:
		_ticker.offer(Words.w("note_took_spot") % _first_name(race.riders[slot].id), Ticker.PASS, at, 1.4)
	if slot != 0:
		return
	match type:
		"pay":
			var chain := int(e.get("chain", 1))
			var award: String = Words.named("awards", str(e["key"]))
			_ticker.offer("%s%s  ·  %d %s" % [award, " ×%d" % chain if chain > 1 else "", int(e["value"]), Words.w("pln")], Ticker.AWARD, at)
		"lap":
			_ticker.offer(_lap_split(int(e["lap"]), float(e["time"])), Ticker.RESULT, at, 2.0)
		"finish":
			_ticker.offer("%s  ·  %s" % [Words.w("finish_line"), clock_text(race.player().finish)], Ticker.RESULT, at, 2.0)
		"split":
			_ticker.offer(str(e["text"]), Ticker.RESULT, at, 2.0)
		"warning":
			_warn_item(e)
		"spin":
			_ticker.offer(Words.w("spinout"), Ticker.ALERT, at)
		"circle":
			_ticker.offer(Words.w("full_circle"), Ticker.AWARD, at)
		"pass":
			_ticker.offer(Words.w("note_passed") % _first_name(int(e["other"])), Ticker.PASS, at, 1.4)
		"stage1", "stage2":
			_ticker.offer("AB  ·  +%.2f %s" % [float(e["charge"]), Words.w("charge")], Ticker.CHARGE, at)
		"approved", "nitroGain":
			var source := Words.w("nitro_" + str(e.get("source", "pad")))
			var gain := int(e["gain"])
			var value := "+%d%%" % gain if gain > 0 else (Words.w("nitro_full") if race.player().nitro >= 2.0 else "<1%")
			_ticker.offer("%s · %s · %s" % [Words.w("nitro"), source, value], Ticker.CHARGE, at, 1.35)
		"boost":
			if str(e["cause"]) in ["nitro", "double"]:
				_nitro_double = e["cause"] == "double"
		"clock":
			_ticker.offer(Words.w("good_start"), Ticker.AWARD, at)
		"pickup":
			_ticker.offer(Words.w("new_document"), Ticker.FLAVOUR, at)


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
	_warning = {"until": int(e["tick"]) * Race.TICK + .55, "item": item,
			"text": "%s %s  %s · %s" % [icon, symbol, name, Words.w("warning_" + direction)]}


func _warning_active(race: RefCounted) -> bool:
	return race.time < float(_warning.get("until", 0.0))


static func nitro_cells(amount: float) -> Vector2:
	return Vector2(clampf(amount, 0.0, 1.0), clampf(amount - 1.0, 0.0, 1.0))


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
		text += "  ·  " + Words.signed_ms(gap)
	return text


func _first_name(id: int) -> String:
	return str(Words.employee(id)["name"]).get_slice(" ", 0) if id >= 0 else ""


## Persistent alerts take their lifetime from the simulation.
func _alert(race: RefCounted, me: RefCounted) -> String:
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
	return ""


func status_note(race: RefCounted, me: RefCounted) -> String:
	if _warning_active(race):
		return _ticker.current(race.time, str(_warning["text"]), Ticker.HAZARD)
	var alert := _alert(race, me)
	if not alert.is_empty():
		return _ticker.current(race.time, alert, Ticker.ALERT)
	if me.grade_time > 0.0:
		return _ticker.current(race.time, Words.w("note_promoted") % Words.list("grades")[clampi(me.grade, 0, 4)], Ticker.AWARD)
	var flavour := ""
	var s: float = race.track.wrap_s(me.s)
	if me.traded > 0.0:
		flavour = Words.w("note_traded")
	elif me.escaped > 0 and s > 313.0 and s < 329.0:
		flavour = Words.w("note_bypass")
	elif me.deck > 0 and s > 84.0 and s < 102.0:
		flavour = Words.w("note_deck")
	if _drift_tip(race, me):
		flavour = Words.w("tip_drift")
	var line: String = _ticker.current(race.time)
	return flavour if line.is_empty() else line


## How far ahead (m) a corner brings up the drift line, and how sharp a corner counts (1/m; bot_driver.gd
## drifts from .034).
const TIP_AHEAD := 14.0
const TIP_BEND := .034

## A newcomer who never drifts finishes last, and nothing on the floor explained the button (review
## 2026-12-22). In a Cup, until this save has a Cup lap on its board, each corner says so until the player's
## first drift boost of the race.
func _drift_tip(race: RefCounted, me: RefCounted) -> bool:
	if view.get("new_to_cups") != true or race.time <= 0.0 or me.finish > 0.0 or int(me.stats["driftBoosts"]) > 0:
		return false
	return maxf(absf(race.track.bend(me.s)), absf(race.track.bend(me.s + TIP_AHEAD))) > TIP_BEND


func _process(dt: float) -> void:
	if view != null and view.phase != view.Phase.PAUSED:
		_cap_t = maxf(0.0, _cap_t - dt)
	if view != null and view.inside and not _driving() and view.phase != view.Phase.MENU:
		var action := motion.step(dt, view.motion_reduced())
		if not action.is_empty() and not view.sheet_open():
			view.press(action)


func cancel_page_input() -> void:
	motion.clear()
	focused = ""
	_scroll_source = ""
	_scroll_at = Vector2.INF


func page_changed() -> void:
	cancel_page_input()
	_painted_phase = -1
	_scroll = 0
	_scroll_max = 0
	_scroll_body = Rect2()
	motion.enter()
	queue_redraw()


func page_hits() -> Dictionary[String, Rect2]:
	if _painted_phase == view.phase:
		return _pads
	return {}


func activate(action: String) -> void:
	match action:
		"scroll_up", "scroll_down":
			scroll_results(-1 if action == "scroll_up" else 1)
		_:
			if action in ["station", "promo"] or view.motion_reduced():
				view.press(action)
			else:
				motion.exit(action)
	queue_redraw()


func scroll_results(by: int) -> void:
	_scroll = clampi(_scroll + by, 0, _scroll_max)
	queue_redraw()

# --- drawing -----------------------------------------------------------------------------------------

func _draw() -> void:
	_pads = {}
	_sheet_alpha = 1.0
	if view == null or view.race == null:
		return
	layout.update(size)
	_painted_phase = view.phase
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


func _count_intro() -> bool:
	return view.phase == view.Phase.COUNT and view.stage != null and not view.stage.skip_intro \
		and not view.motion_reduced() and view.stage.intro_t < view.stage.INTRO_S


func _driving() -> bool:
	return view.phase in [view.Phase.RACE, view.Phase.COUNT]


func _race_actions(me: Race.Rider, touch: bool) -> Dictionary[String, Rect2]:
	var hits := layout.race_hits
	var actions: Dictionary[String, Rect2] = {}
	if clean or not _driving():
		return actions
	actions["pause"] = hits["pause"]
	if _count_intro():
		actions["skip"] = hits["skip"]
	if touch:
		for name in ["stick", "back", "nitro", "drift", "brake"]:
			actions[name] = hits[name]
		if not view.race.trial:
			actions["item"] = hits["item"]
		actions["recover"] = hits["recover_wide" if me.spin > 0.0 or me.snag > 0.0 else "recover"]
	return actions


func _racing(race: RefCounted, me: Race.Rider) -> void:
	var pt := layout.pt
	var hits := layout.race_hits
	var touch: bool = view.device == "touch"
	if not clean:
		_pads = _race_actions(me, touch)
		_card_standing(race, me)
		_floor_plan(race, me)
		_speed(me)
		_nitro_meter(me)
		if not race.trial:
			_use_panel(me, view.device == "keyboard")
		if _pads.has("pause"):
			_pad_rect("pause", hits["pause"], "Ⅱ")
		if _pads.has("skip"):
			_pad_rect("skip", hits["skip"], Words.w("skip") + " ›")
		if _pads.has("stick"):
			_touch_pads(me)

	var note := Words.w("intro_floor_line" if view.count > 2.0 else "intro_nitro_line") if _count_intro() else status_note(race, me)
	if not note.is_empty():
		var r := hits["ticker"]
		layout.panel(self, r)
		var ink := UiKit.GOLD if _warning_active(race) else UiKit.INK
		layout.label(self, layout.inset(r, 5), note, UiKit.T_META, ink, HORIZONTAL_ALIGNMENT_CENTER)
	if captions and _cap_t > 0.0 and not _cap.is_empty():
		var w := minf(460.0, layout.points.x - 24.0)
		var y := layout.points.y - 110.0
		if touch:
			y = layout.points.y - 226.0
			w = minf(w, layout.points.x - 296.0)
		var h := 50.0
		if _cue_window(race):
			# The count/GO plate owns the screen centre; the spoken line sits just under the ticker.
			y = (hits["ticker"].end.y - layout.safe.position.y) / layout.pt + 6.0
			h = 44.0
		var cap := layout.rect((layout.points.x - w) * .5, y, w, h)
		layout.panel(self, cap)
		layout.label(self, layout.inset(cap, 5), "%s · %s" % [_cap_who, _cap], UiKit.T_META,
			UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER, 2, 500)
	var counting: bool = view.phase == view.Phase.COUNT
	if _cue_window(race):
		var age: float = ceili(view.count) - view.count if counting else race.time
		var pose := Motion.cue_pose(age, counting, view.motion_reduced())
		if pose.y > 0.0:
			var cue := str(ceili(view.count)) if counting else Words.w("go_signal")
			var plate := Vector2(150 if counting else 190, 129) * pt * pose.x
			var bg := Layout.snap(Rect2(layout.safe.get_center() - plate * .5, plate))
			layout.panel(self, bg, Color(UiKit.CARD, .76 * pose.y), UiKit.R_SHEET, Color(UiKit.EDGE, pose.y))
			layout.label(self, layout.safe, cue, 94, Color(UiKit.INK if counting else UiKit.GOLD, pose.y),
				HORIZONTAL_ALIGNMENT_CENTER, 1, 600, false, UiKit.px(4, pt))

			if not race.trial:
				var label := Words.cup_label(race.cup_config)
				var max_w := minf(360.0 * pt, layout.safe.size.x - 16 * pt)
				var text := layout.text(label, UiKit.T_META, max_w - 16 * pt, 1)
				var badge_w: float = text["widths"][0] + 16 * pt
				var badge := Layout.snap(Rect2(bg.get_center().x - badge_w * .5, bg.end.y - 12 * pt,
					badge_w, 26 * pt))
				layout.panel(self, badge, Color(UiKit.CARD_SOLID, pose.y))
				layout.label(self, badge, label, UiKit.T_META,
					Color(UiKit.GOLD, pose.y), HORIZONTAL_ALIGNMENT_CENTER, 1, 600, false, 0, true)


## True while the countdown numerals or the GO cue hold the screen centre.
func _cue_window(race: RefCounted) -> bool:
	return view.phase == view.Phase.COUNT \
		or (view.phase == view.Phase.RACE and race.time < Motion.GO_IN + Motion.GO_HOLD + Motion.GO_OUT)


func _card_standing(race: RefCounted, me: Race.Rider) -> void:
	var r := layout.race_hits["standing"]
	var rank := Words.w("trial_short") if race.trial else "%d/%d" % [me.rank, race.riders.size()]
	var laps := 1 if race.appeal else 3
	layout.panel(self, r)
	_line(r, 8, 0, 24, "%s · %d/%d" % [rank, mini(me.lap, laps), laps], UiKit.T_META, UiKit.GOLD)
	_line(r, 8, 24, 25, clock_text(race.time if me.finish <= 0.0 else me.finish), UiKit.T_META)


func _floor_plan(race: RefCounted, me: Race.Rider) -> void:
	var r := layout.race_hits["map"]
	var inner := layout.inset(r, 7)
	layout.panel(self, r, UiKit.CARD, UiKit.R_SMALL)
	var sc := minf(inner.size.x / _plan_box.size.x, inner.size.y / _plan_box.size.y)
	var off := inner.position + (inner.size - _plan_box.size * sc) * .5
	var pts := PackedVector2Array()
	for p in _plan:
		pts.append(off + (p - _plan_box.position) * sc)
	pts.append(pts[0])
	draw_polyline(pts, UiKit.SUB, 2 * layout.pt, true)
	for rider: RefCounted in race.riders:
		var at: Array = race.track.at(rider.s, rider.x)
		var q := off + (Vector2(float(at[0]), float(at[1])) - _plan_box.position) * sc
		if rider == me:
			draw_rect(Layout.snap(Rect2(q - Vector2.ONE * 3 * layout.pt, Vector2.ONE * 6 * layout.pt)), UiKit.GOLD)
		else:
			draw_circle(q, 2.4 * layout.pt, Color(Words.employee(rider.id)["colour"]))
	var g: RefCounted = view.get("_ghost_r")
	if g != null:
		var at: Array = race.track.at(g.s, g.x)
		var q := off + (Vector2(float(at[0]), float(at[1])) - _plan_box.position) * sc
		draw_arc(q, 3 * layout.pt, 0, TAU, 12, UiKit.OFFICE, layout.pt, true)


func _use_panel(me: Race.Rider, keyboard: bool) -> void:
	var r := layout.race_hits["item"]
	var has := me.item >= 0
	layout.panel(self, r, UiKit.RAISED if _fingers.values().has("item") else UiKit.PEDAL)
	var title := Words.w("e_use" if keyboard else "item")
	_line(r, 6, 0, 20, title, UiKit.T_FINE, UiKit.GOLD)
	var item := "%s ×%d" % [Words.list("items")[me.item], me.charges] if has else Words.w("inbox_empty")
	_line(r, 6, 20, 34, item, UiKit.T_META, UiKit.INK, 2)


func _speed(me: Race.Rider) -> void:
	var r := layout.race_hits["speed"]
	layout.panel(self, r)
	layout.label(self, layout.inset(r, 4), "%d %s" % [roundi(me.v * 3.6), Words.w("speed_unit")],
		UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)


func _nitro_meter(me: Race.Rider) -> void:
	var r := layout.race_hits["nitro"]
	var pt := layout.pt
	var cells := nitro_cells(me.nitro)
	layout.panel(self, r, UiKit.PEDAL, UiKit.R_CARD, UiKit.PEDAL_EDGE)
	var title := Words.w("nitro")
	if me.nitro_time > 0.0:
		title += " ×%d" % (2 if _nitro_double else 1)
	layout.label(self, Rect2(r.position, Vector2(r.size.x, 24 * pt)), title, UiKit.T_FINE, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 2:
		var y := 27 + 17 * i
		var cell := Layout.snap(Rect2(r.position + Vector2(8, y) * pt, Vector2(r.size.x - 16 * pt, 12 * pt)))
		layout.panel(self, cell, UiKit.RAISED, UiKit.R_SMALL)
		var fill := Layout.snap(Rect2(cell.position, Vector2(cell.size.x * cells[i], cell.size.y)))
		if fill.has_area():
			draw_rect(fill, UiKit.OFFICE)
	var cue := Words.w("nitro_hold" if cells.y >= 1.0 else "nitro_tap") if cells.x >= 1.0 else "%d%%" % _pct(cells.x)
	layout.label(self, Rect2(r.position + Vector2(0, 58) * pt, Vector2(r.size.x, 23 * pt)), cue,
		UiKit.T_FINE, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)


func _touch_pads(me: Race.Rider) -> void:
	var stick := layout.race_hits["stick_face"]
	var pt := layout.pt
	layout.panel(self, stick, UiKit.PEDAL, UiKit.R_CARD, UiKit.PEDAL_EDGE)
	var thumb_w := 46 * pt
	var cx := stick.get_center().x + _steer * stick.size.x * .34 * .85
	layout.panel(self, Layout.snap(Rect2(cx - thumb_w * .5, stick.position.y + 6 * pt,
		thumb_w, stick.size.y - 12 * pt)), UiKit.RAISED_HI, UiKit.R_SMALL)
	for i in 2:
		var r := Rect2(stick.position + Vector2((stick.size.x - 28 * pt) * i, 0), Vector2(28 * pt, stick.size.y))
		layout.label(self, r, "‹" if i == 0 else "›", UiKit.T_SCREEN, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	var back_lit := me.ready_spin
	_pad_rect("back", _pads["back"], Words.w("release_360" if back_lit else ("kick_hold" if me.kick else "back_kick")), back_lit)
	_pad_rect("brake", _pads["brake"], Words.w("coast"))
	_pad_rect("drift", _pads["drift"], Words.w("release" if me.stage > 0 else "drift"), true)
	var recovering := me.spin > 0.0 or me.snag > 0.0
	_pad_rect("recover", _pads["recover"], Words.w("recover") if recovering else "↻", recovering)


## The guide replaces the pause actions and reads the same charge table as the sim.
func _pause_sheet() -> void:
	var guide: bool = view.nitro_guide
	var g := layout.pause(guide)
	var r := g["sheet"]
	_sheet(r)
	if not guide:
		_line(r, 12, 6, 35, Words.w("paused"), UiKit.T_SCREEN)
		_pad_rect("resume", g["resume"], Words.w("resume"), true)
		_pad_rect("restart", g["restart"], Words.w("restart"))
		var stations := Words.list("stations")
		_pad_rect("station", g["station"], Words.w("station") + " · " + stations[clampi(int(view.sound_fx.radio), 0, 2)])
		_pad_rect("guide", g["guide"], Words.w("nitro_guide"))
		_pad_rect("leave", g["leave"], Words.w("floor_exit"))
		return
	_line(r, 12, 6, 35, Words.w("how_to_charge_nitro"), UiKit.T_SCREEN)
	var rows := [["guide_pad", "pad"], ["guide_drift", "drift"], ["guide_perfect", "perfect"],
		["guide_spin", "spin"], ["guide_gap", "gap"], ["guide_pass", "pass"]]
	var pt := layout.pt
	var cw := (r.size.x - (2 * Layout.PAD + Layout.PAD_SEPARATION) * pt) * .5
	var stacked := cw < 200 * pt
	for i in rows.size():
		var column := 0 if stacked else i / 3
		var line := i if stacked else i % 3
		var cx := r.position.x + (Layout.PAD * pt) + column * (cw + Layout.PAD_SEPARATION * pt)
		var cell := Rect2(cx, r.position.y + (43 + line * (23 if stacked else 40)) * pt,
			r.size.x - 2 * Layout.PAD * pt if stacked else cw, (23 if stacked else 36) * pt)
		var caption_text := Rect2(cell.position, Vector2(cell.size.x - 50 * pt, cell.size.y))
		layout.label(self, caption_text, Words.w(rows[i][0]), UiKit.T_FINE, UiKit.SUB,
			HORIZONTAL_ALIGNMENT_LEFT, 2 if not stacked else 1, 600, false, 0, true)
		layout.label(self, cell, "+%d%%" % roundi(100.0 * float(Race.CHARGE[rows[i][1]])),
			UiKit.T_META, UiKit.OFFICE, HORIZONTAL_ALIGNMENT_RIGHT)
	_line(r, 12, 184, 74, Words.w("nitro_rule") + " " + Words.w("nitro_rule_2"), UiKit.T_FINE, UiKit.SUB, 5, 500, true)
	_pad_rect("guide_back", g["guide_back"], Words.w("back"), true)


func _result_card(race: RefCounted, me: RefCounted) -> void:
	var has_clip: bool = not race.trial and view.tape != null and view.tape.clip() != Vector2.ZERO
	var g := layout.review(race.trial, race.appeal, has_clip)
	var body: Array = []
	var title: String
	var stamp: String
	if race.trial:
		title = Words.w("promotion_appeal" if race.appeal else "time_trial_report")
		stamp = _trial_card(body, race, me)
	else:
		title = Words.w("annual_review")
		stamp = _cup_card(body, race, me)
	_sheet(g["sheet"])
	var header := g["header"]
	if not race.trial:
		var chip := Rect2(header.position, Vector2(header.size.x, 21 * layout.pt))
		layout.label(self, chip, Words.cup_label(race.cup_config), UiKit.T_META,
			Color(UiKit.GOLD, _sheet_alpha), HORIZONTAL_ALIGNMENT_LEFT, 1, 600, false, 0, true)
		header.position.y += chip.size.y
		header.size.y -= chip.size.y
	layout.label(self, header, title, UiKit.T_SCREEN, Color(UiKit.INK, _sheet_alpha),
		HORIZONTAL_ALIGNMENT_LEFT, 2, 600, false, 0, true)
	_stamp(stamp, g["stamp"], 1.0, _sheet_alpha)
	_pad_rect("again", g["again"], Words.w("race_again"), true)
	_pad_rect("menu", g["menu"], Words.w("to_lobby"))
	if not race.trial:
		_pad_rect("standings", g["standings"], Words.w("final_standings"))
		if has_clip:
			_pad_rect("incident", g["incident"], Words.w("view_incident"))
	if race.appeal:
		_pad_rect("copy", g["copy"], Words.w("send_challenge"))
	_results_body(g["body"], body)


func _cup_card(body: Array, race: RefCounted, me: RefCounted) -> String:
	if view.result.get("try_director", false):
		body.append([[Words.w("cup_try_director"), ""]])
	body.append([[Words.w(verdict_key(me.rank, race.riders.size())), ""]])
	var values: Array = []
	_value(values, "result_time", clock_text(me.finish))
	var best := INF
	for t: float in me.laps:
		best = minf(best, t)
	_value(values, "result_best_lap", clock_text(best))
	if view.result.has("pb_delta_ms"):
		_value(values, "result_pb_delta", Words.signed_ms(int(view.result["pb_delta_ms"])))
	_value(values, "result_bonus", _money(int(me.stats.get("bonus", 0))))
	_earnings(values)
	if layout.points.x >= 530:
		for i in range(0, values.size(), 2):
			body.append(values[i] + values[i + 1] if i + 1 < values.size() else values[i])
	else:
		body.append_array(values)
	body.append([["#%d · %s" % [me.rank, Words.employee(me.id)["name"]], ""]])
	_value(body, "result_manager", str(Words.employee(view.manager_id())["name"]))
	_payout_rows(body)
	_award_rows(body, me)
	return Words.w("stamp_cup_winner" if me.rank <= 1 else "stamp_review_filed")


func _trial_card(body: Array, race: RefCounted, me: RefCounted) -> String:
	var goal: Dictionary = view.result.get("goal", {})
	var was := float(view.result.get("ghost_was", INF))
	var ms := roundi(me.finish * 1000.0)
	var previous := int(goal.get("ms", 0)) if race.appeal else (roundi(was * 1000.0) if is_finite(was) else 0)
	var approved: bool = ms > 0 and (ms < previous or (previous == 0 and not race.appeal))
	_value(body, "result_time", clock_text(me.finish))
	if previous > 0 and ms > 0:
		_value(body, "result_goal_delta" if race.appeal else "result_trial_delta", Words.signed_ms(ms - previous))
	var record := str(view.slip.get("record", ""))
	if race.appeal:
		body.append([[Appeal.verdict(ms, goal), ""]])
		if goal.is_empty():
			body.append([[Words.w("first_benchmark"), ""]])
		else:
			body.append([[str(goal.get("name", "")), Words.clock_ms(previous)]])
		for i in mini(me.splits.size(), 3):
			body.append([[Words.w("split_at_d_m") % [132, 270, 316][i], clock_text(me.splits[i])]])
	else:
		body.append([[record if not record.is_empty() else Words.w("trial_new" if approved else "trial_kept"), ""]])
		for i in me.laps.size():
			body.append([[Words.w("lap_number") % (i + 1), clock_text(me.laps[i])]])
	_earnings(body)
	_payout_rows(body, race.appeal)
	if race.appeal:
		return Words.w(Appeal.stamp_key(ms, goal))
	return Words.w("stamp_new_record" if approved else "stamp_on_file")


static func _money(amount: int) -> String:
	return "%d %s" % [amount, Words.w("pln")]


func _value(body: Array, key: String, value: String) -> void:
	body.append([[Words.w(key), value]])


func _earnings(body: Array) -> void:
	if view.slip.get("practice", false):
		body.append([[Words.w("after_hours_practice_unpaid"), ""]])
	elif view.slip.has("total"):
		_value(body, "result_city", _money(int(view.slip["total"])))
	if view.prefs.has("chair3d_balance"):
		_value(body, "result_balance", _money(int(view.prefs["chair3d_balance"])))


func _payout_rows(body: Array, extra_record := true) -> void:
	for row: Array in view.slip.get("rows", []):
		var words: Array = Sim.ui(str(row[0]))
		var name := Lang.pick(str(words[0]), str(words[1])) if words.size() >= 2 else str(row[0])
		body.append([[name, "%+d %s" % [int(row[row.size() - 1]), Words.w("pln")]]])
	if bool(view.slip.get("spent", false)):
		var spent: Array = Sim.ui("slip_spent")
		body.append([[Lang.pick(str(spent[0]), str(spent[1])), ""]])
	var record := str(view.slip.get("record", ""))
	if extra_record and not record.is_empty():
		body.append([[record, ""]])


func _award_rows(body: Array, me: RefCounted) -> void:
	var awards: Dictionary = me.stats.get("awards", {})
	for feat: String in awards:
		body.append([[Words.named("awards", feat), "%+d %s" % [int(awards[feat]), Words.w("pln")]]])


## Scroll whole rows so the next item never paints through the fixed actions.
const RESULT_ROW := 34.0
const STAMP_TILT := -0.16


func _results_body(area: Rect2, rows: Array) -> void:
	var pt := layout.pt
	var row_px := RESULT_ROW * pt
	var visible_rows := maxi(1, floori((area.size.y + .5) / row_px))
	_scroll_max = maxi(0, rows.size() - visible_rows)
	_scroll = clampi(_scroll, 0, _scroll_max)
	_scroll_body = area
	var content_w := area.size.x
	if _scroll_max > 0:
		var rail := area.end.x - Layout.SECONDARY * pt
		content_w = rail - area.position.x - 6 * pt
		_pad_rect("scroll_up", Layout.snap(Rect2(rail, area.position.y, Layout.SECONDARY * pt, Layout.SECONDARY * pt)), "↑",
			false, _scroll > 0)
		_pad_rect("scroll_down", Layout.snap(Rect2(rail, area.end.y - Layout.SECONDARY * pt, Layout.SECONDARY * pt, Layout.SECONDARY * pt)), "↓",
			false, _scroll < _scroll_max)
		var track := Layout.snap(Rect2(rail + 23 * pt, area.position.y + 51 * pt, 2 * pt, area.size.y - 102 * pt))
		if track.has_area():
			draw_rect(track, UiKit.EDGE)
			var thumb := track
			thumb.size.y *= float(visible_rows) / rows.size()
			thumb.position.y += (track.size.y - thumb.size.y) * _scroll / _scroll_max
			draw_rect(Layout.snap(thumb), UiKit.GOLD)
	for i in range(_scroll, mini(rows.size(), _scroll + visible_rows)):
		var items: Array = rows[i]
		var width := content_w / items.size()
		for col in items.size():
			var r := Layout.snap(Rect2(area.position + Vector2(col * width, (i - _scroll) * row_px),
				Vector2(width - (4 * pt if col < items.size() - 1 else 0.0), row_px - 2 * pt)))
			var fields: Array = items[col]
			_result_row(r, str(fields[0]), str(fields[1]), fields.size() > 2 and bool(fields[2]))


func _result_row(r: Rect2, title: String, value: String, selected: bool) -> void:
	var fill := UiKit.GOLD_TINT if selected else UiKit.RAISED
	layout.panel(self, r, Color(fill, _sheet_alpha), UiKit.R_SMALL, Color(UiKit.EDGE, _sheet_alpha))
	var content := layout.inset(r, 5)
	content.position.y = r.position.y
	content.size.y = r.size.y
	var value_w := 0.0
	if not value.is_empty():
		var m := layout.text(value, UiKit.T_FINE, content.size.x * .52, 2)
		var widths: PackedFloat32Array = m["widths"]
		value_w = minf(content.size.x * .52, ceilf(widths[widths.size() - 1]) + 1.0)
		for w in widths:
			value_w = maxf(value_w, ceilf(w) + 1.0)
		var box := Rect2(Vector2(content.end.x - value_w, content.position.y), Vector2(value_w, content.size.y))
		layout.label(self, box, value, UiKit.T_FINE, Color(UiKit.GOLD, _sheet_alpha),
			HORIZONTAL_ALIGNMENT_RIGHT, 2, 600, false, 0, true)
		content.size.x -= value_w + 6 * layout.pt
	layout.label(self, content, title, UiKit.T_FINE, Color(UiKit.INK, _sheet_alpha),
		HORIZONTAL_ALIGNMENT_LEFT, 2, 500, false, 0, true)


## The verdict line by place.
static func verdict_key(rank: int, riders: int) -> String:
	if rank <= 1:
		return "verdict_1"
	if rank == 2:
		return "verdict_2"
	if rank >= riders:
		return "verdict_last"
	return "verdict_mid"


## Measure the ink and its rotated envelope before drawing inside the reserved slot.
func stamp_box(word: String, slot: Rect2, drop: float) -> Dictionary:
	var pt := layout.pt
	var role := UiKit.T_NAME
	var max_width := maxf(12.0 * pt, slot.size.x - 16 * pt)
	var ink := layout.text(word, role, max_width, 2)
	while ink["shortened"] and role > UiKit.T_FINE:
		role -= 1.0
		ink = layout.text(word, role, max_width, 2)
	var widths: PackedFloat32Array = ink["widths"]
	var w := float(Array(widths).max()) + 16 * pt
	var actual: Vector2 = ink["actual"]
	var h := maxf(27 * pt, ceilf(actual.y - actual.x) + 10 * pt)
	var c := cos(STAMP_TILT)
	var sn := absf(sin(STAMP_TILT))
	var envelope := Vector2(c * w + sn * h, sn * w + c * h)
	var fit := minf((slot.size.x - 3 * pt) / envelope.x, (slot.size.y - 3 * pt) / envelope.y)
	var sc := minf(lerpf(2.2, 1.0, drop), fit)
	return {"face": Rect2(Vector2(-w, -h) * .5, Vector2(w, h)), "scale": sc,
		"bounds": Rect2(slot.get_center().round() - envelope * sc * .5, envelope * sc), "role": role}


func _stamp(word: String, slot: Rect2, drop: float, alpha: float) -> void:
	var m := stamp_box(word, slot, drop)
	var r: Rect2 = m["face"]
	var pt := layout.pt
	draw_set_transform(slot.get_center().round(), STAMP_TILT, Vector2.ONE * float(m["scale"]))
	var ink := Color(Layout.STAMP, alpha)
	draw_rect(r, ink, false, 2.0 * pt)
	draw_rect(r.grow(-3 * pt), ink, false, pt)
	layout.label(self, r, word, m["role"], ink, HORIZONTAL_ALIGNMENT_CENTER, 2, 600, false, 0, true)
	draw_set_transform(Vector2.ZERO)


func _promotion(me: RefCounted) -> void:
	var t: float = view.promo_t
	var won: bool = me.rank <= 1
	var reduced: bool = view.motion_reduced() or "anim" in view.off
	var shown := 1.0 if reduced else clampf(t / .3, 0.0, 1.0)
	var card := layout.promotion()
	layout.panel(self, card, Color(UiKit.CARD, UiKit.CARD.a * shown), UiKit.R_SHEET, Color(UiKit.EDGE, UiKit.EDGE.a * shown))
	if shown < 1.0:
		return
	_line(card, 16, 6, 20, Words.w("promo_header"), UiKit.T_FINE, UiKit.SUB)
	_line(card, 16, 27, 47, Words.w("promo_won" if won else "promo_review"), UiKit.T_SCREEN, UiKit.INK, 2, 600, true)
	_line(card, 16, 75, 21, "#%d  ·  %s  ·  %s" % [me.rank, Words.employee(me.id)["name"], clock_text(me.finish)],
		UiKit.T_META, UiKit.INK, 1, 600, true)
	_line(card, 16, 96, 19, Words.list("grades")[clampi(me.grade, 0, 4)], UiKit.T_FINE, UiKit.SUB)
	var pt := layout.pt
	var file := Layout.snap(Rect2(card.position + Vector2(16, 116) * pt, Vector2(card.size.x - 32 * pt, 56 * pt)))
	layout.panel(self, file, UiKit.RAISED)
	var boss: int = view.manager_id()
	var employee := Words.employee(boss)
	var face := _portrait(boss)
	var height := 46 * pt
	var aspect := float(face.get_width()) / face.get_height() if face != null else 184.0 / 220.0
	var fr := Layout.snap(Rect2(file.position + Vector2(7, 5) * pt, Vector2(height * aspect, height)))
	if face != null:
		draw_texture_rect(face, fr, false)
	else:
		draw_rect(fr, Color(employee["colour"]))
		layout.label(self, fr, str(employee["initials"]), UiKit.T_SCREEN, UiKit.ON_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_line(file, 56, 3, 26, str(employee["name"]), UiKit.T_NAME)
	_line(file, 56, 29, 23, Words.w("promo_your_manager"), UiKit.T_FINE, UiKit.SUB, 1, 600, true)
	var land := 1.0 if reduced or not won else clampf(t / 1.2, 0.0, 1.0)
	var slot := Rect2(card.position + Vector2(16, 173) * pt, Vector2(card.size.x - 32 * pt, 52 * pt))
	_stamp(Words.w("stamp_promoted"), slot, Motion.out_cubic(land), clampf(land * 3.0, 0.0, 1.0))
	if not won or reduced or t >= 1.85:
		var place := Words.w("promo_place_%d" % clampi(me.rank, 1, 8))
		var punch := Words.w("promo_punch_won") if won else Words.w("promo_punch_d") % place
		_line(card, 16, 225, 42, punch, UiKit.T_META, Layout.STAMP, 2, 600, true)
	_line(card, 16, 267, 34, Words.w("promo_earnings_d") % int(me.stats.get("bonus", 0)), UiKit.T_FINE, UiKit.INK, 2, 600, true)
	_line(card, 16, 302, 17, Words.w("promo_tap"), UiKit.T_FINE, UiKit.SUB)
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
	var pose := motion.card_pose(view.motion_reduced())
	_sheet_alpha = pose.y
	var plate := layout.rect(8, 8, w, 36)
	var background := Layout.snap(Rect2(plate.position + Vector2(0, pose.x * layout.pt), plate.size))
	layout.panel(self, background, Color(UiKit.CARD, UiKit.CARD.a * pose.y), UiKit.R_CARD, Color(UiKit.EDGE, UiKit.EDGE.a * pose.y))
	layout.label(self, layout.inset(plate, 6), Words.w("replay_plate"), UiKit.T_FINE, Color(UiKit.INK, pose.y))
	var title := Words.w(str(tape.best.get("key", "")))
	if title.contains("%s"):
		title = title % _first_name(int(tape.best.get("who", -1)))
	elif title.contains("%d"):
		title = title % int(tape.best.get("kmh", 0))
	if view.replay_t - clip.x < 2.1:
		var a := clampf((2.1 - (view.replay_t - clip.x)) * 4.0, 0.0, 1.0) * pose.y
		var band := layout.rect(8, 49, w, 82)
		layout.panel(self, band, Color(UiKit.CARD, a))
		layout.label(self, layout.inset(band, 6), title, UiKit.T_SCREEN, Color(UiKit.INK, a),
			HORIZONTAL_ALIGNMENT_LEFT, 3, 600, false, 0, true)
	_pad_rect("incident", layout.rect(layout.points.x - 104, 8, 96, Layout.SECONDARY), Words.w("close"))
	var bar := layout.rect(8, layout.points.y - 12, layout.points.x - 16, 4)
	draw_rect(bar, UiKit.DIM)
	draw_rect(Layout.snap(Rect2(bar.position, Vector2(bar.size.x * clampf((view.replay_t - clip.x) /
		maxf(.01, clip.y - clip.x), 0, 1), bar.size.y))), UiKit.GOLD)


func _standings(race: RefCounted, me: RefCounted) -> void:
	var g := layout.review(false, false, false, true)
	_sheet(g["sheet"])
	layout.label(self, g["header"], Words.w("final_standings"), UiKit.T_SCREEN, Color(UiKit.INK, _sheet_alpha))
	var rows: Array = race.order if not race.order.is_empty() else race.riders
	var leader: RefCounted = rows[0]
	var two_columns: bool = g["body"].size.x >= 510 * layout.pt
	var body: Array = []
	for i in rows.size():
		var rider: RefCounted = rows[i]
		var name := "%d. %s" % [i + 1, Words.employee(rider.id)["name"]]
		var fields := [name, standing_time(rider, leader, race.appeal), rider == me]
		if two_columns and i % 2 == 1:
			body.back().append(fields)
		else:
			body.append([fields])
	var laps := " · ".join(Array(me.laps).map(func(t: float) -> String: return clock_text(t)))
	if not laps.is_empty():
		body.append([[Words.w("lap_short") + " · " + laps, ""]])
	_award_rows(body, me)
	_pad_rect("standings", g["standings"], Words.w("return_to_review"), true)
	_results_body(g["body"], body)


static func standing_time(rider: RefCounted, leader: RefCounted, appeal: bool) -> String:
	if rider.finish <= 0.0:
		var laps := 1 if appeal else 3
		return Words.w("result_lap") % [clampi(rider.lap, 1, laps), laps]
	if rider == leader or leader.finish <= 0.0:
		return clock_text(rider.finish)
	return Words.signed_ms(roundi(rider.finish * 1000.0) - roundi(leader.finish * 1000.0))


func _sheet(r: Rect2) -> void:
	var pose := motion.card_pose(view.motion_reduced())
	_sheet_alpha = pose.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(UiKit.SCRIM, UiKit.SCRIM.a * pose.y))
	if pose.y > 0.0:
		var bg := Layout.snap(Rect2(r.position + Vector2(0, pose.x * layout.pt), r.size))
		layout.panel(self, bg, Color(UiKit.CARD, UiKit.CARD.a * pose.y), UiKit.R_SHEET,
			Color(UiKit.EDGE, pose.y), pose.y == 1.0)


func _line(r: Rect2, pad: float, y: float, h: float, title: String, role: float,
		ink := UiKit.INK, lines := 1, weight := 600, fit_required := false) -> void:
	var pt := layout.pt
	layout.label(self, Rect2(r.position + Vector2(pad, y) * pt, Vector2(r.size.x - 2 * pad * pt, h * pt)),
		title, role, Color(ink, ink.a * _sheet_alpha), HORIZONTAL_ALIGNMENT_LEFT, lines, weight, false, 0, fit_required)


func _pad_rect(pad: String, r: Rect2, title: String, primary := false, enabled := true) -> void:
	if enabled:
		_pads[pad] = r
	var selected := focused == pad or _fingers.values().has(pad)
	layout.button(self, r, title, primary, enabled, selected, motion.inset(pad, view.motion_reduced()), "", "", _sheet_alpha)


static func clock_text(t: float) -> String:
	return Words.clock(t)


# --- touch -------------------------------------------------------------------------------------------

func _input(ev: InputEvent) -> void:
	if view == null or not view.inside:
		return
	if not _driving():
		_page_pointer(ev)
		# Also let a driving finger retire if it was held through Pause or the finish.
		if ev.is_pressed() and not ev.is_canceled():
			return
	if ev.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var idx := -1
	var pos := Vector2.ZERO
	var down := false
	var moved := false
	var real_touch := ev is InputEventScreenTouch
	if ev is InputEventScreenTouch:
		idx = ev.index
		pos = ev.position
		down = ev.pressed and not ev.canceled
	elif ev is InputEventScreenDrag:
		idx = ev.index
		pos = ev.position
		moved = true
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
		down = ev.pressed
	elif ev is InputEventMouseMotion and _fingers.has(-1):
		pos = ev.position
		moved = true
	else:
		return
	if not moved and not down:
		_downs.erase(idx)
		_fingers.erase(idx)
		if idx == _steer_finger:
			_steer_finger = -99
			_steer = 0.0
		return
	if down and _downs.has(idx):
		get_viewport().set_input_as_handled()
		return
	if real_touch and down:
		view.touch_input()
	if view.phase == view.Phase.MENU or view.sheet_open():
		return
	pos = get_global_transform_with_canvas().affine_inverse() * pos
	if moved:
		if idx == _steer_finger:
			_steer_at(pos)
		return
	_downs[idx] = true
	var actions := _pads
	if _driving():
		layout.update(size)
		actions = _race_actions(view.race.player(), view.device == "touch")
	elif _painted_phase != view.phase:
		return
	for pad: String in actions:
		if actions[pad].has_point(pos):
			get_viewport().set_input_as_handled()
			_finger_down(idx, pad, pos)
			return


func _page_pointer(ev: InputEvent) -> void:
	if view.phase == view.Phase.MENU or view.sheet_open() or _painted_phase != view.phase:
		return
	if not (ev is InputEventMouseButton or ev is InputEventScreenTouch):
		return
	var local := make_input_local(ev)
	var at: Vector2 = local.position
	if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if _scroll_body.has_point(at):
			scroll_results(-1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
			get_viewport().set_input_as_handled()
		return
	var primary: bool = (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT) \
		or (ev is InputEventScreenTouch and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true))
	if not primary:
		return
	var source := "mouse" if ev is InputEventMouseButton else "touch%d" % ev.index
	if not _scroll_source.is_empty() and _scroll_source != source:
		return
	var was := motion.source
	var action := motion.pointer(local, _pads)
	if not action.is_empty():
		activate(action)
	elif _scroll_max > 0 and ev.is_pressed() and _scroll_body.has_point(at) and motion.source.is_empty():
		_scroll_at = at
		_scroll_source = source
		get_viewport().set_input_as_handled()
	elif not ev.is_pressed() and _scroll_at != Vector2.INF:
		var distance := (_scroll_at.y - at.y) / layout.pt
		_scroll_at = Vector2.INF
		_scroll_source = ""
		if not ev.is_canceled() and absf(distance) > 15.0:
			scroll_results(signi(roundi(distance)) * maxi(1, roundi(absf(distance) / RESULT_ROW)))
			get_viewport().set_input_as_handled()
	if not was.is_empty() or not motion.source.is_empty():
		get_viewport().set_input_as_handled()
		queue_redraw()


func _finger_down(idx: int, pad: String, pos: Vector2) -> void:
	if _fingers.values().has(pad):
		return
	_fingers[idx] = pad
	if pad == "stick":
		_steer_finger = idx
		_steer_at(pos)
	else:
		view.press(pad)


func _steer_at(pos: Vector2) -> void:
	var r: Rect2 = layout.race_hits["stick"]
	var d := clampf((pos.x - r.get_center().x) / (r.size.x * .34), -1.0, 1.0)
	_steer = 0.0 if absf(d) < .09 else d
