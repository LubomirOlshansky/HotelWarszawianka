extends Control
## Circle Back's race HUD and touch controls (floor.gd's overlay), laid out like the original's phone view
## at 844 × 390 and scaled by height: the standing card (place, lap, time), the floor plan with the room's
## name, the inbox (the document held), pause, the speed and overtime charge, and the touch pads: a steering
## strip and BACK KICK bottom left, NITRO, COAST and DRIFT bottom right with ↻ and ITEM above. Every pad
## tracks its own finger (multitouch); a finger that slides off keeps its pad until it lifts, as in the
## original. The pause sheet and the result card are drawn here too, with their buttons.

const Words := preload("res://scripts/chair3d/words.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const Track := preload("res://scripts/chair3d/track.gd")
const Race := preload("res://scripts/chair3d/race.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
## The host's words (chair_race.json `ui`): the payslip's rows arrive as [key, zł].
const Sim := preload("res://scripts/chair_sim.gd")

const INK := Color("#07392f")
const MUTED := Color("#48665b")
const PAPER := Color("#fff9e8")
const GOLD := Color("#ffd07e")
const RED := Color("#b1382d")
const MINT := Color("#a8f0dd")
const GREEN := Color("#1f7a4d")
## The ghost on the floor plan (broadcast.js `trackMap`: #75fddb).
const GHOST := Color("#3fcfae")
const SHADE := Color(0.03, 0.13, 0.11, 0.55)
## The reference layout's height (px) at which every size below is given.
const REF_H := 390.0

## people[] of the original: name and colour.
const PEOPLE := [["June Bell", "#f9b851"], ["Nina Ford", "#ee755d"], ["Omar Shah", "#91bdec"], ["Martin Hale", "#ccc0f4"],
	["Bea Costa", "#e9a1ca"], ["Elijah Brooks", "#82d3c4"], ["Priya Lane", "#b4d383"], ["Leo Vega", "#ddb987"],
	["Denis Litvinov", "#ff965c"], ["Arjun Mehta", "#62e0de"]]

## floor.gd, the owner of the race this HUD reads.
var view: CanvasLayer
var _font: Font
var _bold: Font
var _k := 1.0
var _safe := Rect2()
## Pad name → Rect2 in pixels, rebuilt every draw.
var _pads := {}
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
var _plan: PackedVector2Array = PackedVector2Array()
## A clean frame for a reel (shot_chair3d.gd `--clean`): no standing card, plan, inbox, pause, speed or
## pads; the banners, the status note, the captions, the countdown and the cards stay.
var clean := false
var _plan_box := Rect2()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = load("res://fonts/ui/IBMPlexSans-Medium.ttf")
	_bold = load("res://fonts/ui/IBMPlexSans-SemiBold.ttf")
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
	if str(e["type"]) == "lap" and float(e.get("time", 0.0)) > 0.0:
		_split = _lap_split(int(e["lap"]), float(e["time"]))
		_split_at = t
	match str(e["type"]):
		"pay":
			var chain := int(e.get("chain", 1))
			var award: String = Words.named("awards", str(e["key"]))
			_say("%s%s  ·  %d %s" % [award, " ×%d" % chain if chain > 1 else "", int(e["value"]), Words.w("pln")])
		"lap":
			_say(Words.w("lap_d_3") % int(e["lap"]))
		"stage1", "stage2":
			_say(Words.w("overtime_stage") % (1 if e["type"] == "stage1" else 2))
		"pickup":
			_say(view.pl("Nowy dokument", "New document"))
		"circle":
			var stunt: String = Words.w("full_circle")
			# The pay event precedes the stunt when it earns a bonus. Keep the amount visible.
			if _msg_t <= 0.0 or not _msg.begins_with(stunt + " "):
				_say(stunt)
		"spin":
			_say(Words.w("lost_control"))
		"warning":
			var item := int(e.get("item", -1))
			if item == 1 or item == 2:
				_say(Words.w("hazard_ahead") % Words.list("items")[item])
		"split":  # the Appeal's sector lines (floor.gd `_split`)
			_say(str(e.get("text", "")))
		"approved":
			_nitro_last = {"at": _now(), "source": "pad", "gain": int(e.get("gain", 0))}
			_say("AB  ·  %s" % Words.w("nitro_pad"))
		"nitroGain":
			_nitro_last = {"at": _now(), "source": str(e.get("source", "")), "gain": int(e.get("gain", 0))}
		"boost":
			if str(e.get("cause", "")) in ["nitro", "double"]:
				_nitro_spent = {"at": _now(), "double": str(e["cause"]) == "double"}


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
	var text := "%s %d  ·  %s" % [view.pl("Okr.", "Lap"), lap - 1, clock_text(time)]
	if not is_inf(best):
		var gap := roundi(time * 1000.0) - roundi(best * 1000.0)
		text += "  ·  %s%.3f s" % ["+" if gap > 0 else "", gap / 1000.0]
	return text


func _first_name(id: int) -> String:
	return str(PEOPLE[id][0]).get_slice(" ", 0) if id >= 0 and id < PEOPLE.size() else ""


## The original's one status note at the top (broadcast.js `status`), first match wins: the HR file
## (out of office, fired, rehired, the lock), the lap split, the tray trade, the route bonus (bypass,
## slide deck), the promotion, and who just took the player's spot.
func status_note(race: RefCounted, me: RefCounted) -> String:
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
		for r: RefCounted in race.riders:
			if r.slot == me.file_seat:
				who = str(PEOPLE[r.id][0])
				break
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
	_safe = ScreenPoints.measure(size)["safe"]
	_k = minf(_safe.size.y / REF_H, _safe.size.x / 500.0)
	if _k <= 0.0:
		return
	var race: RefCounted = view.race
	var me: RefCounted = race.player()
	var phase: int = view.phase
	if phase == view.Phase.REPLAY:
		_replay_strip()
		return
	if size.x < size.y:
		_k = _safe.size.x / 460.0  # portrait (a vertical reel): the layout scales by width (broadcast.js portraitMode)
	if phase == view.Phase.PROMO:
		_promotion(race, me)
		return
	var portrait := size.x < size.y
	var intro: bool = phase == view.Phase.COUNT and view.stage != null and not view.stage.skip_intro and not view.stage.reduced
	if not clean:
		_card_standing(race, me)
		_floor_plan(race, me)
		if not race.trial and not intro:  # broadcast.js: no inbox alone on the floor (no trays); the intro has Skip there
			_inbox(me)
		if intro:
			# broadcast.js intro: Skip in the pause's place, the floor's line, and the nearest rival's memo.
			_pad_rect("skip", Rect2(_safe.end.x - 99 * _k, _safe.position.y + 11 * _k, 88 * _k, 44 * _k), Words.w("skip") + "  ›", INK, PAPER, 16)
			var line: String = Words.w("intro_floor_line") if view.count > 2.0 else Words.w("intro_nitro_line")
			var lw := 267.0 * _k
			draw_rect(Rect2(_safe.get_center().x - lw * .5, _safe.position.y + 13 * _k, lw, 30 * _k), INK)
			_text_centre(line, Vector2(_safe.get_center().x, _safe.position.y + 33 * _k), 12, GOLD, lw - 12 * _k)
			_rival_memo(race, me)
		else:
			_pad_rect("pause", Rect2(_safe.end.x - 55 * _k, _safe.position.y + 11 * _k, 44 * _k, 44 * _k), "Ⅱ", INK, PAPER, 22)
		_speed(me)
	# Portrait: the banners go under the standing card, as wide as the screen allows.
	var top := _safe.position.y + (13.0 if not portrait else (90.0 if clean else 150.0)) * _k
	var cap_w := _safe.size.x - (40.0 if portrait else 440.0) * _k
	if _msg_t > 0.0:
		var w := minf(cap_w, _bold.get_string_size(_msg, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(17)).x + 30 * _k)
		var r := Rect2(_safe.get_center().x - w * .5, top, w, 28 * _k)
		draw_rect(r, PAPER)
		draw_rect(Rect2(r.position, Vector2(4 * _k, r.size.y)), RED)
		_text_centre(_msg, r.get_center() + Vector2(2, 6) * _k, 17, INK, w - 18 * _k)
	var note := status_note(race, me) if phase == view.Phase.RACE and me.finish <= 0.0 else ""
	if note != "":
		var nw := minf(cap_w, _bold.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(15)).x + 36 * _k)
		var nr := Rect2(_safe.get_center().x - nw * .5, top + 33 * _k, nw, 34 * _k)
		draw_rect(nr, PAPER)
		draw_rect(Rect2(nr.position, Vector2(4 * _k, nr.size.y)), RED)
		_text_centre(note, nr.get_center() + Vector2(2 * _k, 5.5 * _k), 15, INK, nw - 16 * _k)
	if _cap_t > 0.0 and _cap != "":
		var line := "%s  ·  %s" % [_cap_who, _cap]
		var cw := minf(cap_w, _bold.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(14)).x + 28 * _k)
		var cr := Rect2(_safe.get_center().x - cw * .5, _safe.end.y - 120 * _k, cw, 30 * _k)
		draw_rect(cr, Color(INK, .86))
		_text_centre(line, cr.get_center() + Vector2(0, 5 * _k), 14, PAPER, cw - 12 * _k)
	if not clean and view.device == "touch" and (phase == view.Phase.RACE or phase == view.Phase.COUNT):
		_touch_pads(me)
	if phase == view.Phase.COUNT:
		var n := ceili(view.count)
		_centre(str(n), _safe.get_center().y, 110, PAPER, INK)
	elif phase == view.Phase.RACE and race.time < 0.6:
		_centre("GO!", _safe.get_center().y, 110, GOLD, INK)
	elif phase == view.Phase.PAUSED:
		_pause_sheet()
	elif phase == view.Phase.CARD and view.standings:
		_standings(race, me)
	elif phase == view.Phase.CARD:
		_result_card(race, me)
		if not race.trial:
			# ui.js: the review's "Final standings" and "View incident" (the card itself is the reel thread's).
			var has_clip: bool = view.tape != null and view.tape.clip() != Vector2.ZERO
			var sx := _safe.get_center().x - (184 if has_clip else 90) * _k
			_pad_rect("standings", Rect2(sx, _safe.position.y + 362 * _k, 180 * _k, 24 * _k), Words.w("final_standings") + "  ›", PAPER, INK, 12)
			if has_clip:
				_pad_rect("incident", Rect2(_safe.get_center().x + 4 * _k, _safe.position.y + 362 * _k, 180 * _k, 24 * _k), "▶  " + Words.w("view_incident"), INK, GOLD, 12)


## The countdown's rival memo (broadcast.js): the nearest rival and what to watch for, while count > 1.1.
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
	var r := Rect2(_safe.get_center().x - 140 * _k, _safe.position.y + 52 * _k, 280 * _k, 58 * _k)
	draw_rect(r, PAPER)
	draw_rect(Rect2(r.position, Vector2(4 * _k, r.size.y)), RED)
	_text(str(PEOPLE[rival.id][0]), r.position + Vector2(16, 24) * _k, 16, INK, _bold)
	_text(Words.w(key), r.position + Vector2(16, 44) * _k, 12, MUTED, _font)


func _card_standing(race: RefCounted, me: RefCounted) -> void:
	var r := Rect2(_safe.position + Vector2(13, 13) * _k, Vector2(195, 65) * _k)
	draw_rect(r, PAPER)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3 * _k)), INK)
	var face := Rect2(r.position + Vector2(6 * _k, 8 * _k), Vector2(48 * _k, 50 * _k))
	draw_rect(face, Color(str(PEOPLE[me.id][1])))
	_text(_initials(str(PEOPLE[me.id][0])), face.position + Vector2(8 * _k, 33 * _k), 20, INK, _bold)
	if race.trial:  # broadcast.js: "TT" in place of the rank, alone on the floor
		_text("TT", r.position + Vector2(60 * _k, 50 * _k), 30, INK, _bold)
	else:
		_text(str(me.rank), r.position + Vector2(62 * _k, 52 * _k), 40, INK, _bold)
		_text("/%d" % race.riders.size(), r.position + Vector2(87 * _k, 52 * _k), 16, INK, _bold)
	draw_line(r.position + Vector2(115 * _k, 12 * _k), r.position + Vector2(115 * _k, 55 * _k), Color(INK, .3), 1.0)
	var laps := 1 if race.appeal else 3
	_text(view.pl("OKR %d / %d", "LAP %d / %d") % [mini(me.lap, laps), laps], r.position + Vector2(123 * _k, 28 * _k), 12, INK, _bold)
	_text(clock_text(race.time if me.finish <= 0.0 else me.finish), r.position + Vector2(123 * _k, 50 * _k), 14, INK, _bold)


func _floor_plan(race: RefCounted, me: RefCounted) -> void:
	var r := Rect2(_safe.position + Vector2(13, 86) * _k, Vector2(90, 91) * _k)
	draw_rect(r, PAPER)
	var inner := Rect2(r.position + Vector2(8, 6) * _k, Vector2(74, 62) * _k)
	var sc := minf(inner.size.x / _plan_box.size.x, inner.size.y / _plan_box.size.y)
	var off := inner.position + (inner.size - _plan_box.size * sc) * .5
	var pts := PackedVector2Array()
	for p in _plan:
		pts.append(off + (p - _plan_box.position) * sc)
	pts.append(pts[0])
	draw_polyline(pts, INK, 2.4 * _k, true)
	for a: RefCounted in race.riders:
		var at: Array = race.track.at(a.s, a.x)
		var q := off + (Vector2(float(at[0]), float(at[1])) - _plan_box.position) * sc
		draw_circle(q, (3.6 if a.slot == 0 else 2.4) * _k, RED if a.slot == 0 else Color(str(PEOPLE[a.id][1])))
	var g: RefCounted = view.get("_ghost_r")
	if g != null:  # broadcast.js `trackMap`: the ghost in mint
		var ga: Array = race.track.at(g.s, g.x)
		draw_circle(off + (Vector2(float(ga[0]), float(ga[1])) - _plan_box.position) * sc, 2.8 * _k, GHOST)
	var band := Rect2(r.position.x, r.end.y - 20 * _k, r.size.x, 20 * _k)
	draw_rect(band, INK)
	var room := zone(race.track.wrap_s(me.s))
	var room_name: String = Words.list("rooms")[room].to_upper()
	_text_centre(room_name, band.get_center() + Vector2(0, 4 * _k), 9, PAPER, band.size.x - 6 * _k)


func _inbox(me: RefCounted) -> void:
	var r := Rect2(_safe.end.x - 219 * _k, _safe.position.y + 13 * _k, 160 * _k, 46 * _k)
	draw_rect(r, PAPER)
	draw_rect(Rect2(r.position, Vector2(3 * _k, r.size.y)), INK)
	var has: bool = me.item >= 0
	var item: String = ""
	if has:
		item = Words.list("items")[me.item]
		if me.charges > 1:
			item += " ×%d" % me.charges
	_text(view.pl("Skrzynka", "Inbox") if not has else item, r.position + Vector2(14 * _k, 20 * _k), 14 if has else 16, INK, _bold, r.size.x - 20 * _k)
	_text(view.pl("PUSTA", "EMPTY") if not has else Words.w("e_use"), r.position + Vector2(14 * _k, 38 * _k), 10, MUTED, _bold)
	_pads["item_card"] = r


func _speed(me: RefCounted) -> void:
	var r := Rect2(_safe.end.x - 202 * _k, _safe.position.y + 190 * _k, 189 * _k, 63 * _k)
	var num := Rect2(r.position, Vector2(66 * _k, r.size.y))
	draw_rect(num, INK)
	draw_rect(Rect2(num.end.x, r.position.y, r.size.x - num.size.x, r.size.y), PAPER)
	_text_centre(str(roundi(me.v * 3.6)), num.position + Vector2(num.size.x * .5, 34 * _k), 28, PAPER, num.size.x)
	_text_centre("KM/H", num.position + Vector2(num.size.x * .5, 52 * _k), 9, GOLD, num.size.x)
	var release: String = Words.w("overtime_release") if me.perfect else view.pl("NADGODZINY", "OVERTIME")
	_text_centre(release, Vector2(num.end.x + 61.5 * _k, r.position.y + 20 * _k), 12, INK, 111 * _k)
	for i in 2:
		var cell := Rect2(num.end.x + (9 + i * 56) * _k, r.position.y + 29 * _k, 50 * _k, 22 * _k)
		var full := drift_fill(me, i)
		if full > 0.0:
			draw_rect(Rect2(cell.position, Vector2(cell.size.x * full, cell.size.y)), GOLD)
		var ready: bool = i == 1 and me.perfect
		draw_rect(cell, GREEN if ready else INK, false, 2.5 * _k if ready else 1.2)


## Fraction of the indexed Overtime cell to draw.
static func drift_fill(me: Race.Rider, cell: int) -> float:
	if not me.drifting:
		return 0.0
	return clampf(me.charge / .36 if cell == 0 else (me.charge - .36) / .39, 0.0, 1.0)


func _touch_pads(me: RefCounted) -> void:
	var stick := Rect2(_safe.position.x + 14 * _k, _safe.end.y - 74 * _k, 186 * _k, 67 * _k)
	_pads["stick"] = stick
	draw_rect(stick, INK)
	var thumb_w := 46 * _k
	var cx := stick.get_center().x + _steer * stick.size.x * .34 * .85
	draw_rect(Rect2(cx - thumb_w * .5, stick.position.y + 6 * _k, thumb_w, stick.size.y - 12 * _k), Color("#b8bd94"))
	_text("‹", stick.position + Vector2(10 * _k, 42 * _k), 22, PAPER, _bold)
	_text("›", Vector2(stick.end.x - 22 * _k, stick.position.y + 42 * _k), 22, PAPER, _bold)
	var back_lit: bool = me.ready_spin
	_pad_rect("back", Rect2(_safe.position.x + 14 * _k, _safe.end.y - 134 * _k, 186 * _k, 46 * _k),
			Words.w("release_360") if back_lit else (view.pl("Trzymaj…", "Hold…") if me.kick else Words.w("back_kick")),
			PAPER, GOLD if back_lit else INK, 15)
	var nitro_r := Rect2(_safe.end.x - 243 * _k, _safe.end.y - 75 * _k, 72 * _k, 68 * _k)
	_pads["nitro"] = nitro_r
	draw_rect(nitro_r, INK)
	var n := nitro_info(me, view.race.time)
	# Two cells inside the button, one a full bar each (6f1aa06: one full bar is one boost).
	var half := nitro_r.size.y * .5
	for i in 2:
		var f: float = n["second"] if i == 0 else n["first"]
		var cell := Rect2(nitro_r.position + Vector2(0, half * i), Vector2(nitro_r.size.x, half - (1.0 if i == 0 else 0.0) * _k))
		if f > 0.0:
			draw_rect(Rect2(cell.position, Vector2(cell.size.x * f, cell.size.y)), MINT if f >= 1.0 else Color("#51c9ac"))
	var nt: String = "GO!" if n["active"] else (view.pl("Trzymaj ×2", "Hold ×2") if n["ready"] == 2 else (view.pl("Tap · 1/2", "Tap · 1/2") if n["ready"] == 1 else "%d%%" % _pct(n["first"])))
	# The source strip above the pads (broadcast.js `nitroPanel` on touch): where the last charge came from.
	# Left of the nitro pad on the bottom row, clear of the steering strip (ends at 200 reference px).
	var sx := maxf(_safe.position.x + 208.0 * _k, _safe.end.x - 451.0 * _k)
	var strip := Rect2(sx, _safe.end.y - 29 * _k, _safe.end.x - 251.0 * _k - sx, 22 * _k)
	draw_rect(strip, MINT if n["gain"] else Color("#032b26"))
	var type_c: Color = INK if n["gain"] else PAPER
	_text("NITRO  ·  " + str(n["source"]), strip.position + Vector2(8, 14) * _k, 10, type_c, _bold)
	if str(n["value"]) != "":
		var vw := _bold.get_string_size(str(n["value"]), HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(11)).x
		_text(str(n["value"]), Vector2(strip.end.x - 8 * _k - vw, strip.position.y + 14 * _k), 11, type_c if n["gain"] else MINT, _bold)
	var fs := _font_size(13)
	var at := nitro_r.get_center() + Vector2(-nitro_r.size.x * .5, 6 * _k)
	draw_string_outline(_bold, at, nt, HORIZONTAL_ALIGNMENT_CENTER, nitro_r.size.x, fs, _font_size(5), INK)
	draw_string(_bold, at, nt, HORIZONTAL_ALIGNMENT_CENTER, nitro_r.size.x, fs, PAPER)
	_pad_rect("brake", Rect2(_safe.end.x - 164 * _k, _safe.end.y - 75 * _k, 72 * _k, 68 * _k), view.pl("Luz", "Coast"), PAPER, INK, 15)
	_pad_rect("drift", Rect2(_safe.end.x - 86 * _k, _safe.end.y - 75 * _k, 72 * _k, 68 * _k),
			Words.w("release") if me.stage > 0 else view.pl("Drift", "Drift"), INK, GOLD, 16)
	_pad_rect("item", Rect2(_safe.end.x - 86 * _k, _safe.end.y - 127 * _k, 72 * _k, 46 * _k), Words.w("item"),
			PAPER, INK if me.item >= 0 else Color(MUTED, .8), 15)
	_pad_rect("recover", Rect2(_safe.end.x - 164 * _k, _safe.end.y - 127 * _k, 72 * _k, 46 * _k), "↻", PAPER, INK, 20)


func _pause_sheet() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), SHADE)
	_centre(view.pl("PAUZA", "PAUSED"), _safe.position.y + 62 * _k, 40, PAPER, INK)
	var w := 170 * _k
	var top := _safe.position.y + 96 * _k
	# ui.js pause: Restart, and the floor's own preference, the station (volumes, subtitles, reduced motion
	# and controls are the game's settings, not a copy here).
	_pad_rect("restart", Rect2(_safe.get_center().x - w - 8 * _k, top, w, 32 * _k), Words.w("restart"), PAPER, INK, 14)
	var station: String = Words.list("stations")[clampi(int(view.sound_fx.radio), 0, 2)] if view.sound_fx != null else ""
	_pad_rect("station", Rect2(_safe.get_center().x + 8 * _k, top, w, 32 * _k), "♪  " + station + "  ›", PAPER, INK, 14)
	top += 40 * _k
	_pad_rect("resume", Rect2(_safe.get_center().x - w - 8 * _k, top, w, 46 * _k), Words.w("resume"), INK, GOLD, 18)
	_pad_rect("leave", Rect2(_safe.get_center().x + 8 * _k, top, w, 46 * _k), Words.w("lift_down"), PAPER, INK, 18)
	_nitro_guide(Rect2(_safe.get_center().x - w - 8 * _k, top + 58 * _k, 2 * w + 16 * _k, 122 * _k))


## How to charge nitro (ui.js pause `nitroGuide`, 6f1aa06): every source and its share of a bar, one row each
## so the Polish lines fit a phone.
func _nitro_guide(g: Rect2) -> void:
	draw_rect(g, Color(PAPER, .94))
	_text(Words.w("how_to_charge_nitro"), g.position + Vector2(10, 16) * _k, 11, INK, _bold)
	var rows := [["guide_pad", "pad"], ["guide_drift", "drift"], ["guide_perfect", "perfect"], ["guide_spin", "spin"], ["guide_gap", "gap"], ["guide_pass", "pass"]]
	var lw := g.size.x - 64 * _k
	for i in rows.size():
		var at := g.position + Vector2(10 * _k, (31 + 12 * i) * _k)
		draw_string(_font, at, Words.w(rows[i][0]), HORIZONTAL_ALIGNMENT_LEFT, lw, _font_size(9), INK)
		var v := "+%d%%" % roundi(100.0 * float(Race.CHARGE[rows[i][1]]))
		var vw := _bold.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(9)).x
		_text(v, Vector2(g.end.x - 10 * _k - vw, at.y), 9, INK, _bold)
	var rw := g.size.x - 20 * _k
	draw_string(_font, g.position + Vector2(10, 105) * _k, Words.w("nitro_rule"), HORIZONTAL_ALIGNMENT_LEFT, rw, _font_size(7.5), MUTED)
	draw_string(_font, g.position + Vector2(10, 116) * _k, Words.w("nitro_rule_2"), HORIZONTAL_ALIGNMENT_LEFT, rw, _font_size(7.5), MUTED)


func _result_card(race: RefCounted, me: RefCounted) -> void:
	if race.trial:
		_trial_card(race, me)
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(SHADE, .35))
	var r := Rect2(_safe.get_center().x - 230 * _k, _safe.position.y + 40 * _k, 460 * _k, 318 * _k)
	draw_rect(r, PAPER)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 5 * _k)), INK)
	var x := r.position.x + 22 * _k
	var y := r.position.y + 36 * _k
	_text(view.pl("Roczna ocena pracownicza", "Annual Performance Review"), Vector2(x, y), 18, INK, _bold)
	y += 46 * _k
	_text("#%d" % me.rank, Vector2(x, y), 40, RED if me.rank > 1 else INK, _bold)
	_text("%s  ·  %s" % [str(PEOPLE[me.id][0]), clock_text(me.finish)], Vector2(x + 86 * _k, y - 10 * _k), 16, INK, _bold)
	var best := INF
	for t: float in me.laps:
		best = minf(best, t)
	_text(Words.w("best_lap_s_bonus_d_pln") % [clock_text(best), int(me.stats.get("bonus", 0))],
			Vector2(x + 86 * _k, y + 10 * _k), 12, MUTED, _font)
	y += 28 * _k
	# The original's verdict line by place (broadcast.js `verdictLine`) and its stamp (CUP WINNER / REVIEW FILED), top right beside the heading, clear of the best-lap line.
	_text(Words.w(verdict_key(me.rank, race.riders.size())), Vector2(x, y), 14, INK if me.rank <= 1 else RED, _bold)
	_stamp(Words.w("stamp_cup_winner" if me.rank <= 1 else "stamp_review_filed"),
			Vector2(r.end.x - 92 * _k, r.position.y + 30 * _k), 1.0, 1.0)
	y += 26 * _k
	var rows: Array = view.slip.get("rows", [])
	if bool(view.slip.get("practice", false)):
		_text(Words.w("after_hours_practice_unpaid"), Vector2(x, y), 13, MUTED, _font)
		y += 20 * _k
	for row: Array in rows:
		var words: Array = Sim.ui(str(row[0]))
		_text(view.pl(str(words[0]), str(words[1])) if words.size() >= 2 else str(row[0]), Vector2(x, y), 13, INK, _font)
		_text_right("%+d " % int(row[row.size() - 1]) + Words.w("zl"), Vector2(r.end.x - 22 * _k, y), 13, INK)
		y += 20 * _k
	if view.slip.has("total") and not bool(view.slip.get("practice", false)):
		draw_line(Vector2(x, y - 12 * _k), Vector2(r.end.x - 22 * _k, y - 12 * _k), Color(INK, .4), 1.0)
		_text(view.pl("Razem", "Total"), Vector2(x, y + 4 * _k), 14, INK, _bold)
		_text_right("%d " % int(view.slip["total"]) + Words.w("zl"), Vector2(r.end.x - 22 * _k, y + 4 * _k), 14, INK)
	if str(view.slip.get("record", "")) != "":
		_text(str(view.slip["record"]), Vector2(x, r.end.y - 72 * _k), 13, RED, _bold)
	var bw := 200 * _k
	_pad_rect("again", Rect2(r.position.x + 22 * _k, r.end.y - 58 * _k, bw, 44 * _k), view.pl("Jeszcze raz", "Race again"), INK, GOLD, 17)
	_pad_rect("menu", Rect2(r.end.x - 22 * _k - bw, r.end.y - 58 * _k, bw, 44 * _k), view.pl("Do lobby", "To the lobby"), PAPER, INK, 17)


## The trial card's slip rows (medals, the after-hours lines): their baselines from `top` down, one 13 pt
## line plus air apart at scale `k`, so no two rows share a line.
static func slip_row_ys(n: int, top: float, k: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in n:
		out.append(top + i * SLIP_ROW * k)
	return out


## The trial card's slip rows' spacing (pt): a 13 pt line and its air.
const SLIP_ROW := 19.0
## The trial card's stamp: its tilt (rad) and its box around the anchor (pt).
const STAMP_TILT := -0.16
const STAMP_BOX := Rect2(-6, -24, 142, 34)


## The stamp's anchor height: `rest` unless the slip rows reach down to it; then low enough that the tilted
## box's highest corner clears the last row's line (review R19-G6, the audit's max-rows case).
static func stamp_y(rows: int, top: float, rest: float, k: float) -> float:
	if rows <= 0:
		return rest
	var last: float = slip_row_ys(rows, top, k)[rows - 1]
	return maxf(rest, last + 6.0 * k - stamp_top(k))


## The tilted stamp box's highest point relative to its anchor (negative: above it).
static func stamp_top(k: float) -> float:
	var hi := INF
	for c: Vector2 in [STAMP_BOX.position, Vector2(STAMP_BOX.end.x, STAMP_BOX.position.y)]:
		hi = minf(hi, (c * k).rotated(STAMP_TILT).y)
	return hi


## The Time Trial's and the Appeal's report (broadcast.js `review` for `race.trial`): the time against the
## ghost or the colleague's benchmark, the laps or the splits, the stamp, and the host's slip lines.
func _trial_card(race: RefCounted, me: RefCounted) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(SHADE, .35))
	var r := Rect2(_safe.get_center().x - 230 * _k, _safe.position.y + 40 * _k, 460 * _k, 318 * _k)
	draw_rect(r, PAPER)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 5 * _k)), INK)
	var x := r.position.x + 22 * _k
	var y := r.position.y + 36 * _k
	var res: Dictionary = view.result
	_text(Words.w("promotion_appeal" if race.appeal else "time_trial_report"), Vector2(x, y), 18, INK, _bold)
	y += 46 * _k
	_text(clock_text(me.finish), Vector2(x, y), 34, INK, _bold)
	var goal: Dictionary = res.get("goal", {})
	var was := float(res.get("ghost_was", INF)) if not race.appeal else (float(goal.get("ms", 0)) / 1000.0 if not goal.is_empty() else INF)
	var approved: bool = me.finish > 0.0 and (is_inf(was) or me.finish < was) if not race.appeal else (not goal.is_empty() and me.finish < was)
	if not is_inf(was):
		var d: float = me.finish - was
		_text(("%+.3f s" % d).replace("+", "+" if d > 0.0 else ""), Vector2(x + 190 * _k, y - 4 * _k), 18, RED if d > 0.0 else GREEN, _bold)
	y += 30 * _k
	if race.appeal:
		var target := Words.w("first_benchmark") if goal.is_empty() else "%s  ·  %s" % [str(goal.get("name", "")), clock_text(float(goal.get("ms", 0)) / 1000.0)]
		_text(Words.w("target") + "   " + target, Vector2(x, y), 13, INK, _font)
		y += 20 * _k
		for i in mini(me.splits.size(), 3):
			_text(Words.w("split_at_d_m") % [[132, 270, 316][i]] + "   " + clock_text(me.splits[i]), Vector2(x, y), 13, INK, _font)
			y += 20 * _k
	else:
		for i in me.laps.size():
			_text(view.pl("Okrążenie %d", "Lap %d") % (i + 1) + "   " + clock_text(me.laps[i]), Vector2(x, y), 13, INK, _font)
			y += 20 * _k
	var line := str(view.slip.get("record", ""))
	if line == "":
		line = Appeal.verdict(roundi(me.finish * 1000.0), goal) if race.appeal else Words.w("trial_new" if approved else "trial_kept")
	_text(line, Vector2(x, r.end.y - 72 * _k), 13, RED, _bold)
	var slip: Array = view.slip.get("rows", [])
	var ys := slip_row_ys(slip.size(), r.position.y + 36 * _k, _k)
	for i in slip.size():  # the after-hours medal rows, one under another (review R19-G6)
		var row: Array = slip[i]
		var words: Array = Sim.ui(str(row[0]))
		_text_right((view.pl(str(words[0]), str(words[1])) if words.size() >= 2 else str(row[0])) + "  %+d " % int(row[row.size() - 1]) + Words.w("zl"),
				Vector2(r.end.x - 22 * _k, ys[i]), 13, INK)
	var stamp := Words.w(("stamp_approved" if approved else ("stamp_retry" if not goal.is_empty() else "stamp_filed")) if race.appeal
			else ("stamp_new_record" if approved else "stamp_on_file"))
	var sp := Vector2(r.end.x - 150 * _k, stamp_y(slip.size(), r.position.y + 36 * _k, r.position.y + 120 * _k, _k))
	draw_set_transform(sp, STAMP_TILT, Vector2.ONE)
	draw_rect(Rect2(Vector2(-6, -24) * _k, Vector2(142, 34) * _k), Color(RED, .12))
	draw_rect(Rect2(Vector2(-6, -24) * _k, Vector2(142, 34) * _k), RED, false, 2.0 * _k)
	_text(stamp, Vector2(2, 0) * _k, 18, RED, _bold)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var bw := 140 * _k
	_pad_rect("again", Rect2(r.position.x + 22 * _k, r.end.y - 58 * _k, bw, 44 * _k), view.pl("Jeszcze raz", "Race again"), INK, GOLD, 15)
	if race.appeal:
		_pad_rect("copy", Rect2(r.get_center().x - bw * .5, r.end.y - 58 * _k, bw, 44 * _k), Words.w("send_challenge"), INK, PAPER, 15)
	_pad_rect("menu", Rect2(r.end.x - 22 * _k - bw, r.end.y - 58 * _k, bw, 44 * _k), view.pl("Do lobby", "To the lobby"), PAPER, INK, 15)


## The verdict line's key by place: 1st, 2nd, last, the rest (broadcast.js `verdictLine`).
static func verdict_key(rank: int, riders: int) -> String:
	if rank <= 1:
		return "verdict_1"
	if rank == 2:
		return "verdict_2"
	if rank >= riders:
		return "verdict_last"
	return "verdict_mid"


## A rubber stamp: gold double border on the card's paper, tilted (style.css `#gold`); `drop` 0..1 brings
## it down from twice its size (the `moveStamp` animation), `alpha` fades it in.
func _stamp(word: String, at: Vector2, drop: float, alpha: float) -> void:
	var ink := Color("#90631a", alpha)
	var px := 17
	var w := _bold.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(px)).x + 20 * _k
	var sc := lerpf(2.2, 1.0, drop)
	draw_set_transform(at, -0.105, Vector2(sc, sc))
	var box := Rect2(Vector2(-w * .5, -18 * _k), Vector2(w, 30 * _k))
	draw_rect(box, Color("#b1842e", alpha), false, 2.0 * _k)
	draw_rect(box.grow(-3.5 * _k), Color("#b1842e", alpha), false, 1.0 * _k)
	_text_centre(word, Vector2(0, 3.5 * _k), px, ink, w)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The promotion (ui.js `promote`, index.html #promotion): the lobby behind with the manager in the front
## chair, and on the left the decision card: PERSONNEL, "Fantastic work." (or "Performance review"), the
## player's place, name and best lap, the PROMOTED stamp landing, the manager's file, then the punch line in
## red ("We've promoted your manager."), the bonus and the grade. A tap anywhere goes on to the review.
func _promotion(race: RefCounted, me: RefCounted) -> void:
	var t: float = view.promo_t
	var won: bool = me.rank <= 1
	var reduced: bool = "anim" in view.off
	var shown := 1.0 if reduced else clampf(t / .3, 0.0, 1.0)  # the card fades in (`deliver`, .36 s)
	var card := Rect2(_safe.position + Vector2(20, 22) * _k, Vector2(300, 344) * _k)
	if size.x < size.y:  # portrait: the card fills the width, low, with the manager above it
		_k = _safe.size.x / 360.0
		card = Rect2(_safe.position.x + 30 * _k, _safe.end.y - 372 * _k, 300 * _k, 344 * _k)
	draw_rect(Rect2(card.position + Vector2(6, 6) * _k, card.size), Color("#bdc5b0", shown))
	draw_rect(card, Color(PAPER, shown))
	if shown < 1.0:
		return
	var x := card.position.x + 20 * _k
	var right := card.end.x - 20 * _k
	var y := card.position.y + 28 * _k
	_text(Words.w("promo_header"), Vector2(x, y), 9, INK, _bold)
	y += 40 * _k
	var title: String = Words.w("promo_won" if won else "promo_review")
	var title_px := 28  # shrinks until the title fits inside the card (EN "Performance review" ran past it)
	while title_px > 16 and _serif().get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(title_px)).x > right - x:
		title_px -= 1
	_text(title, Vector2(x, y), title_px, INK, _serif())
	y += 30 * _k
	var best := INF
	for lap: float in me.laps:
		best = minf(best, lap)
	_text("#%d   %s   ·   %s" % [me.rank, str(PEOPLE[me.id][0]), clock_text(best)], Vector2(x, y), 12, INK, _bold, right - x)
	# The manager's file.
	var file := Rect2(x, y + 30 * _k, right - x, 66 * _k)
	draw_rect(file, Color("#dfe6d7"))
	var boss: int = view.manager_id()
	var face: Texture2D = _portrait(boss)
	var fr := Rect2(file.position + Vector2(9, 8) * _k, Vector2(50 * _k * 184.0 / 220.0, 50 * _k))
	if face != null:
		draw_texture_rect(face, fr, false)
	else:
		draw_rect(fr, Color(str(PEOPLE[boss][1])))
	_text(str(PEOPLE[boss][0]), Vector2(fr.end.x + 14 * _k, file.position.y + 32 * _k), 17, INK, _serif())
	_text(Words.w("promo_your_manager"), Vector2(fr.end.x + 14 * _k, file.position.y + 50 * _k), 9, INK, _bold)
	# The stamp lands on the file's top right (2.45 s ease-out when won; at once otherwise).
	var land := 1.0 if reduced or not won else clampf(t / 1.2, 0.0, 1.0)
	var drop := 1.0 - pow(1.0 - land, 3.0)
	_stamp(Words.w("stamp_promoted"), Vector2(right - 52 * _k, file.position.y - 2 * _k), drop, clampf(land * 3.0, 0.0, 1.0))
	y = file.end.y + 34 * _k
	# The punch line appears once the stamp is down (revealHR at 1.85 s).
	if not won or reduced or t >= 1.85:
		var punch := Words.w("promo_punch_won") if won else Words.w("promo_punch_d") % _ordinal(me.rank)
		draw_multiline_string(_serif(), Vector2(x, y), punch, HORIZONTAL_ALIGNMENT_LEFT, right - x, _font_size(17), 2, RED)
	y += 50 * _k
	_text(Words.w("promo_earnings_d") % int(me.stats.get("bonus", 0)), Vector2(x, y), 8, INK, _bold, right - x)
	y += 16 * _k
	_text(Words.list("grades")[clampi(me.grade, 0, 4)], Vector2(x, y), 8, INK, _bold, right - x)
	_text(Words.w("promo_tap"), Vector2(x, card.end.y - 16 * _k), 10, MUTED, _font, right - x)
	_pads["promo"] = _safe


func _ordinal(n: int) -> String:
	if view.pl("pl", "en") == "pl":
		return str(n)
	return "%d%s" % [n, ["th", "st", "nd", "rd"][n] if n < 4 else "th"]


var _serif_font: SystemFont
var _faces := {}


func _serif() -> Font:
	if _serif_font == null:
		_serif_font = SystemFont.new()
		_serif_font.font_names = PackedStringArray(["Georgia", "Noto Serif", "Times New Roman", "serif"])
		_serif_font.font_weight = 700
	return _serif_font


## The original's rider headshots (ui-portraits.js), loaded when a card first needs one.
func _portrait(id: int) -> Texture2D:
	if not _faces.has(id):
		var path := "res://art/chair3d/portraits/p%d.jpg" % id
		_faces[id] = load(path) if ResourceLoader.exists(path) else null
	return _faces[id]


## The replay's frame (main.js replay, the 9:16 export's plate): the floor's line, the incident's title for
## its first two seconds, the progress bar and Close.
func _replay_strip() -> void:
	var tape: RefCounted = view.tape
	var clip: Vector2 = tape.clip()
	draw_rect(Rect2(_safe.position + Vector2(13, 13) * _k, Vector2(300, 30) * _k), PAPER)
	_text(Words.w("replay_plate"), _safe.position + Vector2(26, 33) * _k, 12, INK, _bold)
	var key := str(tape.best.get("key", ""))
	var title := Words.w(key)
	if title.contains("%s"):
		var who := int(tape.best.get("who", -1))
		title = title % (str(PEOPLE[who][0]).split(" ")[0] if who >= 0 and who < PEOPLE.size() else "")
	elif title.contains("%d"):
		title = title % int(tape.best.get("kmh", 0))
	if view.replay_t - clip.x < 2.1:
		var a := clampf((2.1 - (view.replay_t - clip.x)) * 4.0, 0.0, 1.0)
		draw_rect(Rect2(_safe.position + Vector2(13, 43) * _k, Vector2(420, 40) * _k), Color(INK, a))
		_text(title, _safe.position + Vector2(26, 70) * _k, 20, Color(PAPER, a), _bold)
	_pad_rect("incident", Rect2(_safe.end.x - 99 * _k, _safe.position.y + 11 * _k, 88 * _k, 44 * _k), Words.w("close"), INK, PAPER, 16)
	var bar := Rect2(_safe.position.x + 13 * _k, _safe.end.y - 10 * _k, _safe.size.x - 26 * _k, 4 * _k)
	draw_rect(bar, Color(PAPER, .35))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf((view.replay_t - clip.x) / maxf(.01, clip.y - clip.x), 0.0, 1.0), bar.size.y)), GOLD)


## Final standings (ui.js `standings`): your laps, every finisher in order with their time, the external
## consultants marked, and the annual bonus by feat.
func _standings(race: RefCounted, me: RefCounted) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(SHADE, .5))
	var r := Rect2(_safe.get_center().x - 230 * _k, _safe.position.y + 22 * _k, 460 * _k, 346 * _k)
	draw_rect(r, PAPER)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 5 * _k)), INK)
	var x := r.position.x + 22 * _k
	var y := r.position.y + 34 * _k
	_text(Words.w("final_standings"), Vector2(x, y), 18, INK, _bold)
	y += 22 * _k
	_text("  ·  ".join(Array(me.laps).map(func(t: float) -> String: return clock_text(t))), Vector2(x, y), 12, MUTED, _font)
	y += 22 * _k
	var rows: Array = race.order if not race.order.is_empty() else race.riders
	for i in rows.size():
		var k: RefCounted = rows[i]
		if k == me:
			draw_rect(Rect2(x - 8 * _k, y - 15 * _k, r.size.x - 28 * _k, 20 * _k), Color(GOLD, .45))
		_text("%d.  %s" % [i + 1, str(PEOPLE[k.id][0])], Vector2(x, y), 13, INK, _bold)
		if k != me:
			_text(Words.w("external_consultant"), Vector2(x + 170 * _k, y), 10, MUTED, _font)
		_text_right(clock_text(k.finish) if k.finish > 0.0 else "—", Vector2(r.end.x - 22 * _k, y), 13, INK)
		y += 20 * _k
	y += 8 * _k
	_text(Words.w("annual_bonus"), Vector2(x, y), 13, INK, _bold)
	y += 18 * _k
	var feats: Array = []
	var awards: Dictionary = me.stats.get("awards", {})
	for feat: String in awards:
		feats.append("%s +%d %s" % [Words.named("awards", feat), int(awards[feat]), Words.w("pln")])
	draw_multiline_string(_font, Vector2(x, y), "  ·  ".join(feats) if not feats.is_empty() else "—", HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 44 * _k, _font_size(11), 2, INK)
	var bw := 200 * _k
	_pad_rect("standings", Rect2(r.get_center().x - bw * .5, r.end.y - 52 * _k, bw, 40 * _k), Words.w("return_to_review"), INK, GOLD, 15)


func _pad_rect(pad: String, r: Rect2, label: String, fg: Color, bg: Color, px: int) -> void:
	_pads[pad] = r
	var pressed := _fingers.values().has(pad)
	draw_rect(r, bg.darkened(0.2) if pressed else bg)
	_text_centre(label, r.get_center() + Vector2(0, px * .36 * _k), px, fg, r.size.x - 6 * _k)


func _font_size(px: float) -> int:
	return maxi(1, int(px * _k))


func _text(t: String, at: Vector2, px: int, c: Color, f: Font = null, width := -1.0) -> void:
	draw_string(f if f != null else _bold, at, t, HORIZONTAL_ALIGNMENT_LEFT, width, _font_size(px), c)


func _text_right(t: String, at: Vector2, px: int, c: Color) -> void:
	var w := _bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(px)).x
	draw_string(_bold, at - Vector2(w, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(px), c)


func _text_centre(t: String, at: Vector2, px: int, c: Color, width: float) -> void:
	var fs := _font_size(px)
	while fs > 8 and _bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width:
		fs -= 1
	draw_string(_bold, at - Vector2(width * .5, 0), t, HORIZONTAL_ALIGNMENT_CENTER, width, fs, c)


func _centre(t: String, y: float, px: int, fg: Color, outline: Color) -> void:
	var fs := _font_size(px)
	draw_string_outline(_bold, Vector2(_safe.position.x, y + fs * .35), t, HORIZONTAL_ALIGNMENT_CENTER, _safe.size.x, fs, _font_size(10), outline)
	draw_string(_bold, Vector2(_safe.position.x, y + fs * .35), t, HORIZONTAL_ALIGNMENT_CENTER, _safe.size.x, fs, fg)


static func _initials(n: String) -> String:
	var parts := n.split(" ")
	return (parts[0].left(1) + (parts[1].left(1) if parts.size() > 1 else "")).to_upper()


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
	if view == null or not view.inside:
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
