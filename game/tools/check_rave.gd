extends SceneTree
## Sekretny rave (scripts/rave.gd, F's ask 2026-11-06): its rules headless, from the committed map
## data (map/centrum.json: the lane graph and the origin) and data/dialogue.json; seeded:
##   1. the meshes: the light cone, the booth and the club's room one surface each (one draw call apiece);
##   2. the lines: LEKTI's invites name {pw}, the rumours name MORDOR FM, Mati's tags (board,
##      board_smola, ride 10+, meet, go, go_smola, door_ok, door_out, abort), the
##      meeting point's lines name {where}, the crowd's night and day; Polish and English, bubbles
##      under 90 characters (the radio's under 200), no real brand (brand_denylist.json); the club's
##      people (club_dj, club_red, club_ziomek, club_bar, club_kolek, club_crowd, club_dance, club_patio*) 3+ each;
##   3. the clock: a rave on Friday and Saturday nights (and Thursday's), not on Sunday's, not by
##      day; the day rave on weekend afternoons only; LEKTI only on a rave night's evening;
##   4. the door: three questions, each with three different answers and the right one among them,
##      the password among them at a secret rave and never at Smoła; on a strict door all three
##      right lets you in, anything less sends you home ("Nie tym razem"); the door is easy for now
##      (DOOR_STRICT off, F 2026-11-10: any answer gets you in); the lights' pose has no NaN, the strobe dark with
##      `calm`; the club's lights stay inside the room, the dance's beat check is on the beat;
##   5. the real lane graph: every spot and Smoła found with a door on a ground road within 160 m,
##      Mati's pickup found by Smolna from 30 seeded places all over the map (F 2026-12-21), a meeting point 260-820 m from each night spot;
##      both starts on a ground road, 300 m apart, and past the start beacon's reach from the spawn;
##   6. main.gd's arrow: every quest branch of `_show_target` ends in a return, so the next branch's
##      "nothing on" can't hide the arrow and re-fire the camera's look every frame (F 2026-11-10);
##   7. the play (the nights on the activity kit, a real Rave on the real lane graph with the shared
##      stand-ins of tools/fakes.gd, a fixed seed, its own `_process` a frame at a time): LEKTI's tease
##      (on MORDOR FM and off it; none outside the hours, with the timer off or the world not free),
##      the call after `call_in`, missed, declined; the offer declined, missed, with no kerb to meet
##      at; JADĘ! and the amber dashed pickup ring, boarding by stopping, the meeting point ("???",
##      the hooded man), the reveal, the door ring in the night's colour; the three questions
##      (stacked, the password among the answers at a secret rave and never at Smoła), "out" after
##      DOOR_LIFE, "in" after three answers, the pay, the two-button card; PŁACĘ with and without
##      cash, POTEM, the card's own 45 s and 12 s; the next night spot after a result and not after
##      a ✕; the ✕ in PICKUP, MEET and DRIVE (and not at the door); meeting in person, for both
##      nights; `busy`, `busy_kind`, `idle`, `under_way`; the script's dice, draw for draw through
##      one night; the director refusing a second activity.
##   8. Smoła's door in pixels (F 2026-12-24), with a screen: the film, the bouncer's face, three right answers lead
##      through the film into the club with no card between and the pay banked first; a wrong one sends for a kebab to
##      an open stand, with and without garlic, and still gets in; who turns round can come back; leaving the club
##      shows the last film, then one result card, and nothing leads in twice.
## Prints "check_rave: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_rave.gd [-- --verbose]

const GameTime := preload("res://scripts/game_time.gd")
const Rave := preload("res://scripts/rave.gd")
const Hud := preload("res://scripts/hud.gd")
const Radio := preload("res://scripts/radio.gd")
const Messages := preload("res://scripts/messages.gd")
const Club := preload("res://scripts/club.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Activity := preload("res://scripts/activity.gd")
const Beacon := preload("res://scripts/beacon.gd")
const Activities := preload("res://scripts/activities.gd")
const Fakes := preload("res://tools/fakes.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Story := preload("res://scripts/story_quests.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const BUBBLE := 90
const DT := 1.0 / 60.0


## dialogue.gd's `line` over the real data: the first line of a group, or of its tag.
class Talk extends Fakes.Dialogue:
	var lines := {}
	func line(group: String, wanted := "", _prefer := false) -> Array:
		var rows: Array = lines.get(group, [])
		for row: Array in rows:
			if wanted != "" and row.size() > 2 and str((row[2] as Dictionary).get("only", "")) == wanted:
				return row
		return rows[0] if not rows.is_empty() else []


var problems: Array[String] = []
var verbose := false
## The play's stand-ins and inputs.
var _rv: Rave
var _hud: Fakes.Hud
var _bubbles: Fakes.Bubbles
var _wallet: Fakes.Wallet
var _calls: Fakes.Calls
var _talk: Talk
var _radio: Fakes.Radio
var _sounds: Fakes.CitySounds
var _director: Activities
var _other: Activity
var _pos := Vector3.ZERO
var _kmh := 0.0
var _hour := 23.0
var _weekday := 5
var _focus := Vector3(1.0e6, 0.0, 1.0e6)
var _world_free := true
var _entered: Array = []
var _plays := 0
var _nights := 0


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	_check_meshes(digest)
	_check_lines(digest)
	await _check_voice_pause()
	_check_clock(digest)
	_check_door(digest)
	_check_failed_tickets()
	_check_targets(digest)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var sp: Dictionary = data.get("spawn", {})
	_check_map(g, map, data.get("origin", [52.234, 21.024]), digest, Vector2(float(sp.get("x", 0.0)), float(sp.get("z", 0.0))))
	_play(g, data.get("origin", [52.234, 21.024]), digest)
	if problems.is_empty():
		print("check_rave: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("FAIL: " + p)
		print("check_rave: %d problems" % problems.size())
		quit(1)


func _check_failed_tickets() -> void:
	for film: bool in [false, true]:
		var label := "Smoła film" if film else "Rave result"
		var shop := Fakes.ShopWrite.new(label.replace(" ", "_"), Rave.ENTRY + 10)
		var rave := Rave.new()
		var hud := Fakes.Hud.new()
		var entries: Array = []
		var dialogue := Fakes.Dialogue.new()
		dialogue.line_words = ["Kurs: %d zł, %d", "Ride: %d zł, %d"]
		rave.hud = hud
		rave.dialogue = dialogue
		rave.phase = Rave.Phase.RUN
		rave.wallet = shop.wallet
		rave._hood = Node3D.new()
		rave.add_child(rave._hood)
		rave.enter_club = func(pl: String, _en: String) -> void: entries.append(pl)
		var buy := func() -> void:
			rave.stage = Rave.Stage.RESULT
			rave.kind = "smola" if film else "rave"
			rave.last_pay = {"zl": 10, "respect": 1, "result": "in"}
			if film:
				rave._into_club()
			else:
				rave._card_pressed(0)
		shop.block()
		buy.call()
		_ok(shop.failed() and shop.wallet.zl == Rave.ENTRY + 10 and entries.is_empty()
				and not rave._in_club and not rave._been_in, label + ": failed ticket leaves the player outside")
		shop.unblock()
		rave._card_pressed(0)  # take the ticket from the reopened card
		_ok(shop.committed(10, -Rave.ENTRY) and entries.size() == 1 and rave._in_club == film,
				label + ": retry takes one ticket and preserves the club exit path")
		rave.free()
		hud.free()
		dialogue.free()
		shop.close()


## A lost teaser still needs a boarding caption. Drive the real radio and HUD through placement.
func _check_muted_password() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	root.add_child(vp)
	var screen := Hud.new()
	var station := Radio.new()
	vp.add_child(screen)
	vp.add_child(station)
	station.connect_hud(screen)
	_rv.radio = station
	_rv._mordor = station.station_index("mordor_fm")
	station.tune(_rv._mordor, true)
	var muted := AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, true)
	screen.set_hush(true)
	_ok(_rv.tease() and not _rv.heard, "a suppressed teaser was counted as heard")
	station.tune(-1, true)  # boarding has to switch stations as well
	screen.set_hush(false)
	screen.show_status("MATI", "", "100 m", "", 0.0, Rave.COLOUR)
	_ok(screen.context_now() == Messages.QUEST and _rv.meet_in_person("rave"), "muted boarding in a quest")
	_ok(not _rv.heard, "password marked heard before its first visible frame")
	screen._layout()
	paused = true
	screen._frame(DT)
	_ok(not _rv.heard, "a covered password counted as heard")
	paused = false
	screen._frame(0.5)
	_ok(screen._ticker_label.is_visible_in_tree() and screen._ticker.modulate.a > 0.0
			and _rv.password.to_lower() in screen._ticker_label.text.to_lower() and _rv.heard,
			"muted boarding did not display and confirm this night's password")
	var item := screen._ticker_item
	_ok(item.moving and item.text_pl == item.short[0] and item.text_en == item.short[1]
			and not item.text_pl.begins_with("108,8") and item.full_pl.begins_with("108,8 MORDOR FM")
			and _rv.password in item.full_pl and _rv.password in item.full_en
			and _rv.password in item.text_en and not "{pw}" in str(item.short),
			"boarding lost LEKTI's short, the full invite or the password")
	_hud.abort_pressed.emit()
	screen.set_hush(true)
	_ok(_rv.meet_in_person("rave") and not _rv.heard, "a blocked boarding line marked a fresh word heard")
	_rv._door()
	for question: Array in _rv.quiz:
		_ok(not "Password?" in question[0], "the door asked for a word never shown")
	_answer_all(true)
	_hud.press(1)
	AudioServer.set_bus_mute(0, muted)
	_rv.radio = _radio
	_rv._mordor = _radio.station_index("mordor_fm")
	vp.free()


func _check_meshes(digest: PackedStringArray) -> void:
	var tris := 0
	for row: Array in [["cone", Rave.cone_mesh()], ["booth", Rave.booth_mesh()], ["club room", Club.room_mesh()], ["patio", Club.patio_mesh()]]:
		var m: ArrayMesh = row[1]
		if m.get_surface_count() != 1:
			problems.append("%s: %d surfaces (want 1)" % [row[0], m.get_surface_count()])
		tris += (m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	var cone := Rave.cone_mesh().get_aabb()
	if absf(cone.size.y - 1.0) > 0.01 or cone.position.y < -0.01:
		problems.append("cone mesh not unit length from the origin: %s" % cone)
	digest.append("4 meshes, %d triangles" % tris)


## Use silent playback in headless to check that the second clip waits through a pause.
func _check_voice_pause() -> void:
	var rave := Rave.new()
	root.add_child(rave)
	rave.set_process(false)
	rave._voice = AudioStreamPlayer.new()
	rave.add_child(rave._voice)
	var intro := AudioStreamWAV.new()
	var password := AudioStreamWAV.new()
	rave._voice_queue.assign([intro, password])
	rave._next_voice()
	paused = true
	await create_timer(Rave.VOICE_GAP + 0.15).timeout
	if rave._voice.stream != intro:
		problems.append("D18 LEKTI advanced to the password while the tree was paused")
	paused = false
	await create_timer(Rave.VOICE_GAP + 0.15).timeout
	if rave._voice.stream != password:
		problems.append("D18 LEKTI did not advance to the password after resuming")
	rave._voice.stop()
	rave.free()


func _check_lines(digest: PackedStringArray) -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var banned: Array = []
	for k in ["names", "rejected"]:
		banned.append_array(deny.get(k, []))
	var n := 0
	for l: Array in all.get("rave_lekti", []):
		n += 1
		_line_ok("rave_lekti", l, banned, 200)
		if not String(l[0]).contains("{pw}") or not String(l[1]).contains("{pw}"):
			problems.append("rave_lekti without {pw}: %s" % l[0])
	# LEKTI's voice: a clip for every line and every password, in the order rave.gd plays them.
	var lekti: Array = all.get("rave_lekti", [])
	for i in lekti.size():
		for pw: String in Rave.PASSWORDS:
			for f in Rave.voice_files(i, pw):
				if not ResourceLoader.exists(f) and not problems.has("voice clip missing: %s" % f):
					problems.append("voice clip missing: %s" % f)
	digest.append("%d voice clips" % (lekti.size() + Rave.PASSWORDS.size()))
	if all.get("rave_lekti", []).size() < 4:
		problems.append("rave_lekti: %d lines (want 4+)" % all.get("rave_lekti", []).size())
	for l: Array in all.get("rave_rumour", []):
		n += 1
		_line_ok("rave_rumour", l, banned, 200)
		if not String(l[0]).contains("MORDOR") and not String(l[0]).contains("Mordor"):
			problems.append("rave_rumour doesn't send you to MORDOR FM: %s" % l[0])
	var by_tag := _tags(all, "rave_ziomek", banned)
	for tag: String in ["board", "board_smola", "ride", "meet", "go", "go_smola", "lap", "back", "door_ok", "door_out", "abort"]:
		var want := 10 if tag == "ride" else 1
		if int(by_tag.get(tag, 0)) < want:
			problems.append("rave_ziomek: %d lines tagged %s (want %d+)" % [int(by_tag.get(tag, 0)), tag, want])
	for l: Array in all.get("rave_meet", []):
		n += 1
		_line_ok("rave_meet", l, banned)
		if not String(l[0]).contains("{where}") or not String(l[1]).contains("{where}"):
			problems.append("rave_meet without {where}: %s" % l[0])
	var crowd := _tags(all, "rave_crowd", banned)
	for tag: String in ["night", "day"]:
		if int(crowd.get(tag, 0)) < 5:
			problems.append("rave_crowd: %d %s lines (want 5+)" % [int(crowd.get(tag, 0)), tag])
	for group: String in ["club_dj", "club_red", "club_ziomek", "club_bar", "club_kolek", "club_crowd", "club_dance", "club_patio", "club_patio_bar", "club_patio_dj"]:
		var rows: Array = all.get(group, [])
		if rows.size() < 3:
			problems.append("%s: %d lines (want 3+)" % [group, rows.size()])
		for l: Array in rows:
			n += 1
			_line_ok(group, l, banned)
	for s: Dictionary in Rave.SPOTS:
		for w: String in s["where"]:
			_line_ok("where", [w, w], banned)
	for q: Dictionary in Rave.QUESTIONS:
		for row: Array in [q["q"], q["right"], q["wrong"][0], q["wrong"][1]]:
			_line_ok("door", row, banned, 42)
	var door := _tags(all, Rave.DOOR_WORDS, banned)
	for tag: String in ["refused", "refused_ok", "slip", "slip_ok", "passed_just", "passed_just_ok", "passed", "passed_ok", "come_back", "status", "lap", "back", "paid", "ticket"]:
		if int(door.get(tag, 0)) != 1:
			problems.append("%s: %d lines tagged %s (want 1)" % [Rave.DOOR_WORDS, int(door.get(tag, 0)), tag])
	for p: String in Rave.PASSWORDS:
		_line_ok("password", [p, p], banned, 14)
	for k in by_tag:
		n += int(by_tag[k])
	for k in crowd:
		n += int(crowd[k])
	digest.append("%d lines" % n)


func _tags(all: Dictionary, group: String, banned: Array) -> Dictionary:
	var by_tag := {}
	for l: Array in all.get(group, []):
		var only: String = (l[2] as Dictionary).get("only", "") if l.size() > 2 else ""
		by_tag[only] = int(by_tag.get(only, 0)) + 1
		_line_ok(group, l, banned)
	if by_tag.has(""):
		problems.append("%s: %d lines without a tag" % [group, by_tag[""]])
	return by_tag


func _line_ok(group: String, l: Array, banned: Array, most := BUBBLE) -> void:
	if l.size() < 2 or String(l[0]).strip_edges() == "" or String(l[1]).strip_edges() == "":
		problems.append("%s: a line without both languages: %s" % [group, l])
		return
	for k in 2:
		var t := String(l[k]).replace("{pw}", "TRAMWAJ ZERO").replace("{where}", "w starej zajezdni za torami na Pradze")
		if t.length() > most and group not in ["rave_meet"]:
			problems.append("%s: %d characters (max %d): %s" % [group, t.length(), most, t])
		var low := t.to_lower()
		for b in banned:
			var w := String(b).to_lower()
			if w.length() >= 3 and (" " + low + " ").contains(" " + w) and low.contains(w):
				problems.append("%s: brand '%s' in %s" % [group, b, t])


func _check_clock(digest: PackedStringArray) -> void:
	# [hour, weekday (1 Monday), night rave, day rave, LEKTI]
	var cases := [
		[23.0, 5, true, false, true], [1.5, 6, true, false, true], [3.0, 7, true, false, true],
		[23.0, 4, true, false, true], [1.0, 1, false, false, false], [23.0, 7, false, false, false],
		[14.0, 5, false, true, false], [14.0, 7, false, true, false], [14.0, 2, false, false, false],
		[19.5, 5, false, true, true], [5.0, 6, true, false, false], [7.0, 6, false, false, false],
	]
	for c: Array in cases:
		var got := [Rave.night_on(c[0], c[1]), Rave.day_on(c[0], c[1]), Rave.tease_on(c[0], c[1])]
		if got != [c[2], c[3], c[4]]:
			problems.append("clock %.1f h day %d: night/day/LEKTI %s (want %s)" % [c[0], c[1], got, [c[2], c[3], c[4]]])
	digest.append("%d clock cases" % cases.size())


func _check_door(digest: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	for seed in 40:
		rng.seed = seed
		for pw: String in ["", Rave.PASSWORDS[seed % Rave.PASSWORDS.size()]]:
			var quiz := Rave.door_quiz(pw, rng)
			if quiz.size() != 3:
				problems.append("door_quiz gave %d questions" % quiz.size())
				continue
			var has_pw := false
			for q: Array in quiz:
				var answers: Array = q[1]
				var right: int = q[2]
				if answers.size() != 3 or right < 0 or right > 2:
					problems.append("door question %s: %d answers, right %d" % [q[0][0], answers.size(), right])
					continue
				if answers[0] == answers[1] or answers[1] == answers[2] or answers[0] == answers[2]:
					problems.append("door question %s: repeated answers" % q[0][0])
				if q[0][0] == "Hasło?":
					has_pw = true
					if answers[right][0] != pw:
						problems.append("the password question's right answer is %s, not %s" % [answers[right][0], pw])
			if has_pw != (pw != ""):
				problems.append("password asked %s with pw '%s'" % [has_pw, pw])
	for row: Array in [[3, "in"], [2, "out"], [1, "out"], [0, "out"]]:
		if Rave.door_result(row[0], true) != row[1]:
			problems.append("strict door_result(%d) = %s (want %s)" % [row[0], Rave.door_result(row[0], true), row[1]])
	# F 2026-11-10: for now every answer gets you in (DOOR_STRICT off).
	for right: int in [0, 1, 2, 3]:
		if Rave.door_result(right, false) != "in" or Rave.wrong_ends(false):
			problems.append("an easy door turns the player away with %d right" % right)
	for t: float in [0.0, 1.3, 7.7, 100.25]:
		for calm: bool in [false, true]:
			var pose := Rave.light_pose(t, calm)
			if pose.size() != Rave.BEAMS + Rave.LASERS + 1:
				problems.append("light_pose: %d instances" % pose.size())
			for p: Array in pose:
				var tr: Transform3D = p[0]
				if not tr.origin.is_finite() or not tr.basis.x.is_finite() or not tr.basis.y.is_finite():
					problems.append("light_pose: not finite at t %.2f" % t)
			if calm and (pose[pose.size() - 1][1] as Color).v > 0.0:
				problems.append("the strobe flashes with calm on")
	for t: float in [0.0, 3.3, 61.7]:
		for red: bool in [false, true]:
			var lights := Club.room_lights(t, false, red)
			if lights.size() != Rave.BEAMS + Rave.LASERS + 1:
				problems.append("room_lights: %d instances" % lights.size())
			for p: Array in lights:
				var tr: Transform3D = p[0]
				var tip := tr * Vector3(0, 1, 0)
				if not tip.is_finite() or absf(tip.x) > Club.ROOM.x or absf(tip.z) > Club.ROOM.y or tip.y < -0.5:
					problems.append("a room light reaches out of the room: %s" % tip)
	for t: float in [0.0, 4.1, 77.0]:
		var pl := Club.patio_lights(t)
		if pl.size() != Rave.BEAMS + Rave.LASERS + 1:
			problems.append("patio_lights: %d instances" % pl.size())
		for p: Array in pl:
			var tip: Vector3 = (p[0] as Transform3D) * Vector3(0, 1, 0)
			if not tip.is_finite() or absf(tip.x) > Club.PATIO.x * 0.5 or absf(tip.z) > Club.PATIO.y * 0.5 or tip.y < -0.5:
				problems.append("a patio light reaches out of the yard: %s" % tip)
	for l: String in Rave.entry_note():
		if l.length() > 110 or not l.contains(str(Rave.ENTRY)):
			problems.append("entry note: %s" % l)
	if Club.beat_offset(60.0 / Club.BPM * 7.0) > 0.001 or Club.beat_offset(60.0 / Club.BPM * 7.5) < 0.2:
		problems.append("beat_offset off the beat")
	if Club.beat_offset(60.0 / Club.PATIO_BPM * 5.0, Club.PATIO_BPM) > 0.001 or Club.beat_offset(60.0 / Club.PATIO_BPM * 5.5, Club.PATIO_BPM) < 0.2:
		problems.append("beat_offset off the patio's beat")
	var dancer := Club.new()
	var purse := Fakes.Wallet.new()
	dancer.wallet = purse
	dancer.people = [["DJ", "", Vector3.ZERO], ["Mati", "club_dance", Vector3.ZERO]]
	var period := 60.0 / Club.BPM
	var paid_early := false
	for i in Club.STREAK:
		dancer._clock = float(i) * period
		dancer._on_dance()
		dancer._on_dance()
		paid_early = paid_early or (i < Club.STREAK - 1 and dancer.danced != 0)
	if paid_early:
		problems.append("E18: repeated taps on one beat pay before eight distinct beats")
	if dancer.danced != 1 or purse.respect != Club.DANCE_PAY:
		problems.append("E18: eight distinct beats should pay exactly once")
	dancer._clock += 2.0 * period
	dancer._on_dance()
	dancer._clock += 2.0 * period
	dancer._on_dance()
	if dancer.streak != 1:
		problems.append("E18: skipping a beat leaves the dance streak intact")
	dancer.free()
	purse.free()
	for f: String in [Club.MUSIC_SALA, Club.MUSIC_PATIO]:
		if not ResourceLoader.exists(f):
			problems.append("no club music " + f)
	digest.append("door 80 quizzes, room and patio lights inside")


## F 2026-12-18: the secret rave is parked in the real game. A second Rave built without the dev flag
## finds no secret spots, so no entry point (LEKTI's teaser, Mati's call, meeting him at his block,
## the rig and its crowd sound) can start it, while Smoła (the main line) is still found and rings.
func _check_parked(live: Rave, g: LaneGraph, origin: Array) -> void:
	_ok(Rave.secret_parked(false) and not Rave.secret_parked(true), "the secret rave is parked unless --secret-rave")
	var p := Rave.new()
	for field: String in ["hud", "dialogue", "wallet", "invites", "map", "graph", "radio", "origin"]:
		p.set(field, live.get(field))
	p.vehicle = live.vehicle
	p.focus = live.focus
	p.calendar = live.calendar
	var pw := Node3D.new()
	root.add_child(pw)
	pw.add_child(p)
	p.city_sounds = Fakes.CitySounds.new()
	pw.add_child(p.city_sounds)  # in the tree, so pw.free() frees it (no leaked instance)
	p.setup(pw, 7)
	p.set_process(false)
	_ok(p.spots.is_empty() and not p.smola.is_empty(), "parked: no secret spots, Smoła still found")
	_ok(p.city_sounds.crowds.is_empty(), "parked: no secret rave crowd sound")
	_ok(not p.tease() and not p.waiting, "parked: LEKTI never teases (no MORDOR FM invite, no rumour)")
	_ok(not p.ring() and not p.ring_again(""), "parked: Mati's secret-rave call never rings (nor a missed one called back)")
	_ok(not p.meet_in_person("rave"), "parked: Mati at his block starts nothing")
	_ok(p.active < 0 and p.next_kind != "", "parked: no rig")
	_ok(p._free() == (p.free_now.is_valid() and bool(p.free_now.call())), "parked: Smoła keeps the director's free test")
	pw.free()


func _check_map(g: LaneGraph, map: Node3D, origin: Array, digest: PackedStringArray, spawn: Vector2) -> void:
	var spots := Rave.find_spots(g, map, origin)
	if spots.size() != Rave.SPOTS.size():
		var found := spots.map(func(s: Dictionary) -> String: return s["id"])
		problems.append("spots found %s of %d" % [found, Rave.SPOTS.size()])
	var club := Rave.find_club(g, map, origin)
	if club.is_empty():
		problems.append("Smoła has no door on a ground road")
	# The two questlines' starts in person (F 2026-11-09): Mati's block and Jerozolimskie, each on a
	# ground road, far enough apart to be two badges on the map.
	var starts: Array[Vector2] = []
	for ll: Array in [Rave.HOME_LL, Rave.SMOLA_START_LL]:
		var k := Rave.kerb_near(g, Notebook.project(origin, float(ll[0]), float(ll[1])), 120.0)
		if k.is_empty():
			problems.append("no ground road within 120 m of the start %s" % [ll])
		else:
			starts.append(Vector2(k["at"].x, k["at"].z))
	# No start in the game's first view (F 2026-11-11): past the start beacon's reach from the spawn.
	for s: Vector2 in starts:
		if s.distance_to(spawn) <= Story.BEACON_R + 20.0:
			problems.append("a start %.0f m from the spawn (want over %.0f m)" % [s.distance_to(spawn), Story.BEACON_R + 20.0])
	if starts.size() == 2 and starts[0].distance_to(starts[1]) < 300.0:
		problems.append("the rave's and Smoła's starts are %.0f m apart" % starts[0].distance_to(starts[1]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var far := 0.0
	for s: Dictionary in spots:
		var at: Vector3 = s["at"]
		var d: Vector3 = s["door"]["at"]
		var dd := Vector2(at.x, at.z).distance_to(Vector2(d.x, d.z))
		far = maxf(far, dd)
		if not bool(s["night"]):
			continue
		var meet := Rave.kerb_ring(g, Vector2(at.x, at.z), Rave.MEET_FROM, Rave.MEET_TO, Vector2.ZERO, rng)
		if meet.is_empty():
			problems.append("%s: no meeting point" % s["id"])
		else:
			var md := Vector2(meet["at"].x, meet["at"].z).distance_to(Vector2(at.x, at.z))
			if md < 260.0 or md > 820.0:
				problems.append("%s: meeting point %.0f m away" % [s["id"], md])
		if verbose:
			print("  %s at %d,%d, door %.0f m on %s" % [s["id"], roundi(at.x), roundi(at.z), dd, s["door"]["street"]])
	# Mati's pickup after his call (F 2026-12-21: it was at the very edge of the map; "closer to
	# Smolna"): from anywhere on the map, a kerb by Smolna, never further than PICK_TO (and its 25 %
	# slack) from Smoła, whichever side the player comes from.
	var found := 0
	var anchor := Notebook.project(origin, float(Rave.PICK_LL[0]), float(Rave.PICK_LL[1]))
	if not club.is_empty() and Vector2(club["at"].x, club["at"].z).distance_to(anchor) > 60.0:
		problems.append("Mati's pickup anchor is %.0f m from Smoła" % Vector2(club["at"].x, club["at"].z).distance_to(anchor))
	for k in 30:
		var from := Vector2(rng.randf_range(-3000.0, 2100.0), rng.randf_range(-2700.0, 1700.0))
		var kerb := Rave.pickup_kerb(g, anchor, from, rng)
		if kerb.is_empty():
			continue
		found += 1
		var d := Vector2(kerb["at"].x, kerb["at"].z).distance_to(anchor)
		if d > Rave.PICK_TO * 1.25:
			problems.append("Mati's pickup %.0f m from Smolna (from %d,%d)" % [d, roundi(from.x), roundi(from.y)])
	if found < 30:
		problems.append("Mati's pickup found from %d of 30 places" % found)
	digest.append("%d spots + Smoła, doors within %.0f m, pickups %d/30" % [spots.size(), far, found])


## Every `_new_target(` in main.gd's `_show_target` is followed by a `return` before the next
## branch: a missing one (the rave's, 78d05081 until 2026-11-10) fell through to "nothing on".
func _check_targets(digest: PackedStringArray) -> void:
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var a := src.find("\nfunc _show_target(")
	var b := src.find("\nfunc ", a + 10)
	if a < 0 or b < 0:
		problems.append("main.gd: _show_target not found")
		return
	var lines := src.substr(a, b - a).split("\n")
	var n := 0
	for i in lines.size():
		if not lines[i].strip_edges().begins_with("_new_target("):
			continue
		n += 1
		var ok := true  # the function's last branch ends with it
		for k in range(i + 1, lines.size()):
			var l := lines[k].strip_edges()
			if l == "" or l.begins_with("#"):
				continue
			if not lines[k].begins_with("\t"):
				break  # past the function's end
			ok = l == "return"
			break
		if not ok:
			problems.append("main.gd _show_target: no return after line %d's _new_target" % i)
	digest.append("%d target branches return" % n)


# --- the play ---------------------------------------------------------------------------------

func _ok(cond: bool, what: String) -> void:
	_plays += 1
	if not cond:
		problems.append("the play: " + what)


func _make(g: LaneGraph, origin: Array) -> void:
	var world := Node3D.new()
	root.add_child(world)
	_hud = Fakes.Hud.new()
	_bubbles = Fakes.Bubbles.new()
	_wallet = Fakes.Wallet.new()
	_calls = Fakes.Calls.new()
	_talk = Talk.new()
	_talk.bubbles = _bubbles
	_talk.lines = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	_radio = Fakes.Radio.new()
	_radio.station = 0
	_radio.stations = {"mordor_fm": 3}
	_sounds = Fakes.CitySounds.new()
	var map := Fakes.FlatMap.new()
	for node: Node in [_hud, _bubbles, _wallet, _calls, _talk, _radio, _sounds, map]:
		world.add_child(node)
	_rv = Rave.new()
	_rv.hud = _hud
	_rv.dialogue = _talk
	_rv.wallet = _wallet
	_rv.invites = {"smola": ["Smoła", "Smoła"], "rave": ["Sekretny rave", "Secret rave"]}
	_rv.map = map
	_rv.graph = g
	_rv.radio = _radio
	_rv.city_sounds = _sounds
	_rv.origin = origin
	_rv.vehicle = func() -> Array: return [_pos, _kmh, false]
	_rv.focus = func() -> Vector3: return _focus
	_rv.calendar = func() -> Dictionary: return {"hour": _hour, "weekday": _weekday}
	_rv.enter_club = func(pl: String, en: String) -> void: _entered.append([pl, en])
	world.add_child(_rv)
	_rv.secret_on = true  # the secret rave is parked in the game (`Rave.secret_parked`); this check plays it
	_rv.setup(world, 7)
	_rv.set_process(false)
	_director = Activities.new()
	_director.wallet = _wallet
	_director.world_free = func() -> bool: return _world_free
	_director.add(_rv)
	_other = Activity.new()
	_director.add(_other)
	_director.add(_calls)


func _frames(seconds: float) -> void:
	for i in roundi(seconds / DT):
		_rv._process(DT)


func _park() -> void:
	_pos = _rv.target_position()
	_kmh = 0.0


func _is(stage: int) -> bool:
	return _rv.phase == Activity.Phase.RUN and _rv.stage == stage


func _toast(text: String) -> bool:
	for t in _hud.toasts:
		if text in t:
			return true
	return false


## The player says JADĘ! to Mati's call at the middle of the map: the pickup stage.
func _to_pickup() -> void:
	_pos = Vector3.ZERO
	_kmh = 0.0
	_hud.toasts.clear()
	_rv.ring()
	_hud.press(0)
	_hud.press(0)
	_nights += 1


## ... and on, by stopping at each target, to `stage`.
func _reach(stage: int) -> void:
	_to_pickup()
	for st: int in [Rave.Stage.PICKUP, Rave.Stage.MEET, Rave.Stage.DRIVE]:
		if st == stage:
			return
		_park()
		_frames(1.2)


## Answers the door's questions: `right` the right answers, else the first button each time.
func _answer_all(right: bool) -> void:
	for k in 3:
		_hud.press(int(_rv.quiz[_rv.quiz_i][2]) if right else 0)


func _play(g: LaneGraph, origin: Array, digest: PackedStringArray) -> void:
	_make(g, origin)
	var c := _rv
	var b: Node3D = c._beacon
	var passwords := PackedStringArray(Rave.PASSWORDS)
	_check_parked(c, g, origin)

	# At rest: the real map gives the places; nothing is on.
	_ok(c.spots.size() == Rave.SPOTS.size() and not c.smola.is_empty() and not c.home.is_empty(), "the real graph gives the spots, Smoła and Mati's block")
	_ok(_sounds.crowds.size() == c.spots.size(), "one crowd of thump per spot")
	_ok(c.tease_in >= Rave.FIRST_TEASE.x and c.tease_in <= Rave.FIRST_TEASE.y, "LEKTI's first line is 2.5 to 5 minutes of free play away (%.0f s)" % c.tease_in)
	_ok(c.idle() and not c.busy() and not c.under_way() and not c.has_target() and c.target_position() == Vector3.INF and c.stop_spot() == Vector3.INF, "at rest: idle, not busy, no target")
	_ok(_director.list.has(c) and c.free_now.is_valid(), "the director has it")

	# The rig's toast on a rave night, near the spot; then far, the rig is off.
	_focus = c.spots[c.night_spot]["at"] + Vector3(100.0, 0.0, 0.0)
	_frames(0.5)
	_ok(_toast("Ktoś tu robi imprezę") and c.active == c.night_spot and c.active_mode == "night" and c._rig.visible, "near the night spot on a rave night: the rig is on and the toast says so")
	_focus = Vector3(1.0e6, 0.0, 1.0e6)
	_frames(0.3)
	_ok(not c._rig.visible, "far from it the rig is off")

	# LEKTI's timer: only on a rave night's evening, with the timer on and the world free.
	_hour = 12.0
	var t0: float = c.tease_in
	_frames(2.0)
	_ok(c.tease_in < t0 - 1.5, "with time.by_day LEKTI's timer does not count by day (F 2026-11-19)")
	GameTime.BY_DAY = 0.0  # the hours rule alone, to the end of this block
	t0 = c.tease_in
	_frames(2.0)
	_ok(c.tease_in == t0, "no tease outside the hours")
	_hour = 23.0
	_world_free = false
	_frames(2.0)
	_ok(c.tease_in == t0, "no tease while something else is on")
	_world_free = true
	c.auto = false
	_frames(2.0)
	_ok(c.tease_in == t0, "no tease with the timer off (a test run)")
	c.auto = true
	_frames(2.0)
	_ok(c.tease_in < t0 - 1.5 and c.tease_in > t0 - 2.5, "on a rave night with the world free the timer counts (%.2f of %.2f)" % [c.tease_in, t0])
	GameTime.BY_DAY = 1.0  # pacing.json's (check_game_time)

	# Once its turn arrives in the story, Mati rings about Smoła ahead of the optional night.
	_ok(not c.automatic_story("smola"), "Smoła cannot ring during earlier chapters")
	for id: String in StoryArc.ids():
		if id == "smola":
			break
		_wallet.intro[StoryArc.DONE_KEY + id] = 1
	c.tease_in = 0.3
	_frames(0.6)
	_ok(c.phase == Activity.Phase.RING and c.kind == "smola" and c.next_kind == "rave" and "nie wpuszczają" in _hud.card and _hud.card_is(c), "the first night is Smoła's: Mati rings at once (%s)" % _hud.card)
	_ok(not c.busy() and not _director.busy() and not c.idle(), "a ringing phone is not busy, and not idle either")
	_ok(not c.ring() and not c.tease() and not c.meet_in_person("smola"), "no second call, tease or meeting while it rings")
	_frames(Rave.RING_LIFE + 0.5)
	var missed := _director.inbox()
	_ok(c.idle() and _hud.card == "" and missed.size() == 1 and missed[0].story == "smola",
			"an unanswered Smoła call creates a chapter miss")
	_ok(StoryArc.presented(_wallet.intro, "smola") and not c.automatic_story("smola") and not _toast("Nieodebrane: Mati"),
			"Smoła keeps the SMS and does not use the optional rave toast or ring again")
	_ok(c.tease_in >= Rave.NEXT_TEASE.x and c.tease_in <= Rave.NEXT_TEASE.y and c.kind == "" and c.password == "" and c.quest_spot == -1, "and LEKTI is 15 to 25 minutes away again, the night forgotten (%.0f s)" % c.tease_in)

	# A deferred Smoła leaves the secret rave free to call. The timer can still select Smoła first.
	_radio.station = 3
	c.next_kind = "smola"
	c.tease_in = 0.3
	_frames(0.6)
	var pw: String = c.password
	_ok(c.waiting and c.heard and pw in passwords and c.kind == "rave" and c.next_kind == "smola" and c.quest_spot == c.night_spot, "LEKTI speaks on MORDOR FM: heard, a password, the night's spot")
	_ok(_radio.said.size() == 1 and pw in _radio.said[0] and not "{pw}" in _radio.said[0], "his line names the password (%s)" % [_radio.said])
	_ok(c.call_in >= Rave.CALL_AFTER.x and c.call_in <= Rave.CALL_AFTER.y and c.idle() and not c.busy(), "Mati rings 30 to 75 s later; meanwhile the kit's phase is idle")
	_ok(not c.tease(), "no second tease while Mati is to ring")
	_world_free = false
	var left: float = c.call_in
	_frames(2.0)
	_ok(c.call_in == left, "Mati's clock stands while something else is on")
	_world_free = true
	c.call_in = 0.3
	_frames(0.6)
	_ok(c.phase == Activity.Phase.RING and not c.waiting and c.kind == "rave" and c.password == pw and _hud.card == "📞 MATI DZWONI", "Mati rings when his clock is out, the password kept (%s)" % _hud.card)
	_hud.press(1)
	_ok(c.idle() and not c.waiting and _hud.card == "" and _toast("Odrzucono. Mati pójdzie sam"), "a call declined: idle, with its words")
	_ok(c.tease_in >= Rave.NEXT_TEASE.x and c.tease_in <= Rave.NEXT_TEASE.y, "and LEKTI is far off again")

	# The rumour on another station, and nothing on the radio off.
	_radio.station = 0
	_ok(c.tease() and not c.heard and c.waiting and "mordor" in _radio.said.back().to_lower(), "on another station the host only passes the rumour (not heard)")
	c.ring()
	_hud.press(0)
	_ok(c.phase == Activity.Phase.OFFER and "Hasło? Trzeba było słuchać MORDOR FM" in _hud.body, "the offer after a rumour says the password was missed (%s)" % _hud.body.left(40))
	_hud.press(1)
	_ok(c.idle(), "declined")
	_radio.station = -1
	var said: int = _radio.said.size()
	_ok(not c.tease() and c.waiting and not c.heard and _radio.said.size() == said, "radio off: nothing on air, Mati still rings later")
	c.ring()
	_hud.press(1)
	_ok(c.idle() and not c.waiting, "and a declined call ends the wait")

	# The offer (LEKTI heard): the card, busy, not yet the rescue calls held.
	_radio.station = 3
	c.tease()
	pw = c.password
	c.ring()
	_hud.press(0)
	_ok(c.phase == Activity.Phase.OFFER and _hud.card == "📞 MATI" and _hud.buttons == 2 and _hud.card_is(c) and "Słyszałeś Lektiego" in _hud.body and not c.pickup.is_empty(),
			"answered: Mati's offer, two buttons, his own card, a kerb found (%s)" % _hud.card)
	_ok(c.busy() and _director.busy() and _director.busy_tag() == "rave" and _director.current() == c and not c.under_way(), "from the offer card on the night is busy, but not yet under way")
	_ok(not _calls._held() and not _director.may_start(_other), "the rescue calls are not held yet; the director refuses a second activity")
	_hud.toasts.clear()
	_hud.press(1)
	_ok(c.idle() and _toast("w poniedziałek") and not _toast("Odrzucono") and _hud.card == "" and c.pickup.is_empty(), "the offer declined: idle, with his words")
	c.ring()
	_hud.press(0)
	_hud.toasts.clear()
	_frames(Rave.RING_LIFE + 0.5)
	_ok(c.idle() and _hud.card == "" and _hud.toasts.is_empty() and _director.inbox() == missed,
			"an expired rave offer closes quietly and keeps only the unrelated Smoła miss")
	c.ring()
	_frames(Rave.RING_LIFE + 0.5)
	var both := _director.inbox()
	_ok(_toast("Nieodebrane: Mati") and both.size() == 2 and both[0].story == "smola" and both[1].story == "rave",
			"an unanswered rave ring has its own miss alongside Smoła")
	_ok(_director.take_from_inbox(c.tag, "smola") and c.kind == "smola", "calling back Smoła selects its invitation")
	_hud.press(1)
	var remaining := _director.inbox()
	_ok(remaining.size() == 1 and remaining[0].story == "rave", "a Smoła callback leaves the optional rave miss intact")
	# Mati's kerb is drawn round Smolna (PICK_LL), not round the player: an origin that puts Smolna
	# off the map leaves no kerb to meet at.
	var real_origin: Array = c.origin
	c.origin = [0.0, 0.0]
	c.ring()
	_hud.press(0)
	_ok(c.idle() and _hud.card == "" and c.pickup.is_empty() and not c.busy(), "no kerb to meet at: the call ends where the offer would be")
	c.origin = real_origin
	_pos = Vector3.ZERO

	# JADĘ!: Mati at his block.
	_radio.station = 0
	_to_pickup()
	b = c._beacon
	_ok(_is(Rave.Stage.PICKUP) and _calls._held() and _toast("Jedź po Matiego"), "JADĘ!: on the way to Mati, the rescue calls held")
	_ok(c.under_way() and c.busy() and c.has_target() and c.target_position() == c.pickup["at"] and c.target_colour() == Rave.PICK_COLOUR, "the target is Mati's kerb, in the pickup's amber")
	_ok(_director.targeted() == c and c.stop_spot() == Vector3.INF and c.target_label(50) == "50 m", "the director points at the night; no stop assist; the arrow says metres")
	_ok(b.visible and b.position == c.pickup["side"] and b.pattern == Beacon.Pattern.DASHED and is_equal_approx(b._ring_radius, Rave.PICK_R) and b._person.visible
			and b._colour == Rave.PICK_COLOUR, "the dashed amber ring on the pavement beside the kerb, Mati in it")
	_ok(not c._hood.visible, "no hooded man yet")
	# F 2026-12-21: no helicopter on Mati's night (the teleport was refused, the take-off was not);
	# a call taken in the air shows Mati's ring from above, to land by him.
	_ok(not _director.grounded().is_empty() and _director.grounded() == c.grounded() and "helikopter" in str(c.grounded()[0]),
			"on the way to Mati: the director refuses the helicopter")
	_ok(c.flies_to_target() and _director.targeted(true) == c, "on the way to Mati: his ring shows from the air, to land by him")
	var t: Vector3 = c.target_position()
	_pos = Vector3(t.x - 200.0, t.y, t.z + 80.0)
	_kmh = 40.0
	_frames(1.0)
	_ok(_hud.status_title == "MATI · pod blokiem" and _hud.tint == Rave.PICK_COLOUR and "Zatrzymaj się przy Matim" in _hud.status, "the status names Mati, in amber (%s)" % _hud.status_title)
	_park()
	_kmh = 12.0
	_frames(1.6)
	_ok(_is(Rave.Stage.PICKUP), "rolling through the ring is not stopping")
	_kmh = 0.0
	_pos = t + Vector3(Rave.PICK_R + 1.0, 0.0, 0.0)
	_frames(1.6)
	_ok(_is(Rave.Stage.PICKUP), "stopped a metre outside the ring is not at Mati's")
	_park()
	_frames(Rave.TICK)
	_ok(c._hold_t > 0.0, "stopping in the ring starts the hold before take-off")
	c.vehicle = func() -> Array: return [_pos + Vector3(0.0, 4.0, 0.0), 0.0, true]
	_frames(Rave.HOLD * 2.0)
	_ok(_is(Rave.Stage.PICKUP) and is_zero_approx(c._hold_t), "hovering over Mati resets the stop hold and leaves him at the kerb")
	c.vehicle = func() -> Array: return [_pos, _kmh, false]
	_frames(1.2)
	_ok(_is(Rave.Stage.MEET) and _radio.station == 3 and _calls._held(), "stopped in the ring: Mati is in, the radio on MORDOR FM, the calls still held")

	# The meeting point.
	var m: Dictionary = c.meeting
	_ok(not m.is_empty() and c.target_position() == m["at"] and c.target_label(50) == "???", "the arrow leads to the meeting point and says ???")
	_ok(b.visible and b.position == m["side"] and b.pattern == Beacon.Pattern.SOLID and not b._person.visible and b._colour == Rave.COLOUR and is_equal_approx(b._ring_radius, Rave.MEET_R),
			"the kit's ring at the meeting point, in the night's violet, nobody in it")
	_ok(c._hood.visible and c._hood._person.visible and not c._hood._ring.visible and c._hood.position == m["side"], "the hooded man stands beside it, no circle")
	_far_status()
	_ok(_hud.status_title == "??? · punkt zborny" and _hud.tint == Rave.COLOUR, "the status says ??? too (%s)" % _hud.status_title)
	_bubbles.said.clear()
	_hud.toasts.clear()
	_park()
	_frames(1.2)
	var spot: Dictionary = c.spots[c.quest_spot]
	_ok(_is(Rave.Stage.DRIVE) and _toast("Lokalizacja: " + String(spot["where"][0])) and c._hood.visible and c._hood.position != m["side"], "the reveal: the toast names the place, the hooded man leaves the meeting point for the door (the bouncer)")
	_ok(_bubbles.said.size() >= 1 and String(spot["where"][0]) in _bubbles.said[0], "and the hooded man says it (%s)" % [_bubbles.said])

	# The door ring, in the night's colour, with the bouncer in it.
	var door: Dictionary = spot["door"]
	_ok(c.target_position() == door["at"] and c.target_colour() == Rave.COLOUR and c.target_label(50) == "50 m", "the arrow leads to the door's kerb")
	_ok(b.visible and b.position == door["side"] and b.pattern == Beacon.Pattern.SOLID and b._person.visible and b._colour == Rave.COLOUR
			and is_equal_approx(b._ring_radius, Rave.DOOR_R * 0.75), "the door ring beside the kerb, solid violet, the bouncer in it")
	_far_status()
	_ok(_hud.status_title == "%s · sekretny rave" % String(spot["name"]).to_upper() and "Zatrzymaj się przy bramce" in _hud.status, "the status names the spot (%s)" % _hud.status_title)
	# The rig stays on for the quest's spot from the reveal on.
	_focus = spot["at"] + Vector3(100.0, 0.0, 0.0)
	_frames(0.3)
	_ok(c.active == c.quest_spot and c.active_mode == "night", "the quest's spot is on while the door is the goal")
	_focus = Vector3(1.0e6, 0.0, 1.0e6)

	# The ✕ is the player's until the door.
	_park()
	_frames(1.2)
	var money: int = _wallet.money
	pw = c.password
	_ok(_is(Rave.Stage.DOOR) and _hud.card == "BRAMKARZ · SELEKCJA 1/3" and _hud.stacked and _hud.buttons == 3 and _hud.card_is(c), "at the door: the first question, a stacked card with three answers (%s)" % _hud.card)
	_ok(not c.has_target() and not b.visible and _hud.status == "" and c.busy(), "no target, no ring, no status line at the door")
	_ok(c.quiz.size() == 3 and c.quiz.any(func(q: Array) -> bool: return q[0][0] == "Hasło?" and (q[1] as Array).any(func(a: Array) -> bool: return a[0] == pw)), "a secret rave asks the password and offers it among the answers")
	_hud.abort_pressed.emit()
	_ok(_is(Rave.Stage.DOOR) and _hud.card != "", "the ✕ does nothing while a door card is up")

	# A question nobody answers: out.
	_frames(Rave.DOOR_LIFE - 1.0)
	_ok(_is(Rave.Stage.DOOR) and _hud.card == "BRAMKARZ · SELEKCJA 1/3", "the question waits for its life")
	var spot0: int = c.night_spot
	_frames(2.0)
	_ok(_is(Rave.Stage.RESULT) and c.last_pay.get("result", "") == "out" and _hud.card == "NIE DZIŚ" and _hud.buttons == 1 and c.rejected == 1,
			"no answer in %.0f s: out, the NOT TONIGHT card with OK" % Rave.DOOR_LIFE)
	_ok(_wallet.money - money == Rave.PAY / 2 and _wallet.respect == 0, "half the fare and no respect")
	_ok(c.busy() and _hud.card_is(c), "busy until the card closes")
	_hud.abort_pressed.emit()
	_ok(_is(Rave.Stage.RESULT), "the ✕ does nothing on the result card")
	_frames(Rave.RESULT_LIFE - 3.0)
	_ok(_hud.card == "NIE DZIŚ", "the out card waits its 12 s")
	_frames(4.0)
	_ok(c.idle() and _hud.card == "" and not _director.busy() and not _calls._held(), "then closes by itself: idle, the calls back as they were")
	_ok(c.night_spot == c.night_spots()[(c.night_spots().find(spot0) + 1) % c.night_spots().size()], "the next night spot after a secret rave's result")

	# A full night: three right answers, in; the cash for the club.
	_entered.clear()
	_reach(Rave.Stage.DOOR)
	_park()
	_frames(1.2)
	pw = c.password
	_ok(_is(Rave.Stage.DOOR), "the second night: at the door")
	_hud.press(int(c.quiz[0][2]))
	_ok(_hud.card == "BRAMKARZ · SELEKCJA 2/3" and _hud.stacked, "a right answer: the second question")
	_hud.press(int(c.quiz[1][2]))
	_hud.toasts.clear()
	money = _wallet.money
	var respect: int = _wallet.respect
	spot0 = c.night_spot
	_hud.press(int(c.quiz[2][2]))
	_ok(_is(Rave.Stage.RESULT) and c.last_pay.get("result", "") == "in" and c.raves == 1 and c.last_pay.get("right", 0) == 3, "three right: in")
	_ok(_wallet.money - money == Rave.PAY and _wallet.respect - respect == Rave.RESPECT and _wallet.kinds.back() == "rave", "paid the fare and the respect")
	_ok(_hud.card == "SEKRETNY RAVE" and _hud.buttons == 2 and _hud.card_is(c) and not _hud.stacked and ("Bilet: %d zł" % Rave.ENTRY) in _hud.body and "3 na 3" in _hud.body,
			"the verdict card has PŁACĘ and POTEM, and the ticket's price (%s)" % _hud.card)
	_ok(c.busy() and c.under_way() and not c.has_target(), "still busy on the result card")
	_frames(Rave.RESULT_LIFE + 1.0)
	_ok(_hud.card == "SEKRETNY RAVE", "the two-button card outlives the plain one's 12 s")
	money = _wallet.money
	_hud.press(0)
	_ok(c.idle() and _hud.card == "" and _entered == [["SEKRETNY RAVE", "SECRET RAVE"]] and _wallet.money == money - Rave.ENTRY, "PŁACĘ with cash: the club opens once, the ticket is taken")
	_ok(not _toast("Brakuje na bilet"), "no short-of-money toast")
	_ok(c.night_spot == c.night_spots()[(c.night_spots().find(spot0) + 1) % c.night_spots().size()], "the next night spot after a secret rave's result")
	_ok(not _calls._held(), "the calls are back")

	# PŁACĘ without cash, POTEM, and the card's own 45 s.
	_entered.clear()
	_reach(Rave.Stage.DOOR)
	_park()
	_frames(1.2)
	_answer_all(true)
	_wallet.money = 0
	_hud.toasts.clear()
	_hud.press(0)
	_ok(c.idle() and _entered.is_empty() and _toast("Brakuje na bilet") and _wallet.money == 0, "PŁACĘ without cash: the toast, no club, nothing taken")
	_reach(Rave.Stage.DOOR)
	_park()
	_frames(1.2)
	_answer_all(true)
	money = _wallet.money
	_hud.press(1)
	_ok(c.idle() and _entered.is_empty() and _wallet.money == money and _hud.card == "", "POTEM: no club, no cash taken")
	_reach(Rave.Stage.DOOR)
	_park()
	_frames(1.2)
	_answer_all(true)
	_wallet.money = 500
	_frames(Rave.PAY_LIFE - 1.0)
	_ok(_hud.card == "SEKRETNY RAVE" and _is(Rave.Stage.RESULT), "the pay card waits its %.0f s" % Rave.PAY_LIFE)
	_frames(2.0)
	_ok(c.idle() and _entered.is_empty() and _wallet.money == 500 and _hud.card == "", "and then closes with no club and no cash taken")

	# Without a club to enter, the plain card with OK and the 12 s.
	var club: Callable = c.enter_club
	c.enter_club = Callable()
	_reach(Rave.Stage.DOOR)
	_park()
	_frames(1.2)
	_answer_all(true)
	_ok(_hud.card == "SEKRETNY RAVE" and _hud.buttons == 1 and not ("Bilet" in _hud.body), "no club to enter: OK only, no ticket line")
	_frames(Rave.RESULT_LIFE + 1.0)
	_ok(c.idle() and _hud.card == "", "closes after 12 s")
	c.enter_club = club

	# The ✕ in each stage: the night bus, Mati's goodbye, the calls given back as they were.
	for row: Array in [[Rave.Stage.PICKUP, false], [Rave.Stage.MEET, true], [Rave.Stage.DRIVE, false]]:
		if bool(row[1]):
			_director.hold_calls("bench", Activity.RescueCalls.HOLD)  # main.gd's own hold, through the director
		_radio.station = 0
		_reach(int(row[0]))
		_ok(_is(int(row[0])) and _calls._held(), "the ✕ night at stage %d is on" % int(row[0]))
		_ok(not _director.grounded().is_empty() and (int(row[0]) == Rave.Stage.PICKUP or (not c.flies_to_target() and "dowieź" in str(c.grounded()[0]))),
				"stage %d: no take-off, and with Mati aboard no arrow in the air" % int(row[0]))
		var kept: int = c.night_spot
		var boarded: bool = c._station_before != -2
		money = _wallet.money
		_hud.toasts.clear()
		_talk.said.clear()
		_bubbles.forgotten.clear()
		_hud.abort_pressed.emit()
		_ok(c.idle() and _hud.status == "" and not b.visible and not c._hood.visible and not c.has_target() and not _director.busy(), "the ✕ at stage %d ends the night: idle, nothing up" % int(row[0]))
		_ok(_director.grounded().is_empty() and c.grounded().is_empty(), "the ✕ at stage %d: the helicopter is free again" % int(row[0]))
		# B20-31/32 (F 2026-12-08): Mati's "abort" line queued with no run and played later in free roam.
		_ok(_toast("Mati łapie nocny autobus") and not "rave_ziomek:abort" in _talk.said and _bubbles.forgotten == ["Mati"] and _wallet.money == money,
				"the night-bus toast only: no Mati line queued, his unsaid lines dropped (%s, %s), nothing paid" % [_talk.said, _bubbles.forgotten])
		_ok(not boarded or _radio.station == 0, "dropped after boarding: the radio is back from MORDOR FM (station %d)" % _radio.station)
		_ok(_calls._held() == bool(row[1]) and c.night_spot == kept, "the calls as they were (%s) and the night spot kept" % [row[1]])
		_ok(c.tease_in >= Rave.NEXT_TEASE.x and c.tease_in <= Rave.NEXT_TEASE.y, "LEKTI far off again")
		_director.release_calls("bench")

	# Met in person: no pickup stage, no call.
	c.tease_in = 1.0e6
	_pos = Vector3.ZERO
	_hud.toasts.clear()
	var shown: int = _hud.shown
	var aired := _radio.said.size()
	_ok(c.meet_in_person("rave") and _is(Rave.Stage.MEET) and _calls._held() and c.kind == "rave" and not c.password.is_empty(), "met at his block: Mati is in, on to the meeting point, a password drawn")
	# Build 20 hunt A20: the walk-up's fresh password never aired, yet the door asks it. Boarding
	# (MORDOR FM on) airs LEKTI's invite once with that password.
	_ok(c.heard and _radio.said.size() == aired + 1 and c.password.to_lower() in _radio.said.back().to_lower(),
			"the walk-up's password goes on air at boarding (heard %s, %s)" % [c.heard, _radio.said.slice(aired)])
	_nights += 1
	_ok(not _toast("Jedź po Matiego") and _hud.shown == shown and c.quest_spot == c.night_spot and c._hood.visible, "no call, no offer and no pickup")
	_ok(not c.meet_in_person("rave") and not c.ring() and not c.tease() and c.busy_kind("rave") and not c.busy_kind("smola"), "no second meeting or call during the night; busy for the rave only")
	_hud.abort_pressed.emit()
	_radio.station = 3
	c.tease()
	pw = c.password
	_ok(c.meet_in_person("rave") and c.password == pw and c.heard and _is(Rave.Stage.MEET), "met after LEKTI spoke: the password and 'heard' are kept")
	_nights += 1
	_hud.abort_pressed.emit()
	_ok(c.idle() and not c.waiting, "and the ✕ ends it")
	_ok(c.meet_in_person("smola") and _is(Rave.Stage.DRIVE) and c.kind == "smola" and c.password == "" and c.meeting.is_empty(), "met at the Smoła start: straight to the club, no password, no meeting point")
	_nights += 1
	_ok(c.busy_kind("smola") and not c.busy_kind("rave") and c.target_colour() == Rave.SMOLA_COLOUR and b._colour == Rave.SMOLA_COLOUR and b.visible and c._hood.visible,
			"Smoła's night is busy for Smoła only, its ring and arrow in the gate's red")
	_ok(c.target_position() == c.smola["door"]["at"], "the arrow leads to Smoła's door")
	var kept_spot: int = c.night_spot
	_park()
	_frames(1.2)
	_ok(_is(Rave.Stage.DOOR) and c.quiz.size() == 3 and not c.quiz.any(func(q: Array) -> bool: return q[0][0] == "Hasło?"), "Smoła's door never asks the password")
	_answer_all(true)
	_ok(_hud.card == "SMOŁA" and _hud.buttons == 2, "Smoła's verdict card is Smoła's")
	_hud.press(0)
	_ok(c.idle() and _entered == [["SMOŁA", "SMOŁA"]] and c.night_spot == kept_spot, "paid, in; Smoła's night does not move the rave")
	_entered.clear()

	_play_pixels()

	# A call for Smoła by the story's button: pickup in amber, the gate's red once aboard.
	_pos = Vector3.ZERO
	_ok(c.ring("smola") and c.kind == "smola", "ring(smola) rings for Smoła")
	_ok("bramce" in _hud.body and _hud.buttons == 2, "the invite is about Smoła's door: %s" % _hud.body)
	_hud.press(0)
	_nights += 1
	_ok(_is(Rave.Stage.PICKUP) and c.target_colour() == Rave.PICK_COLOUR and b._colour == Rave.PICK_COLOUR, "JADĘ!: Mati waits in amber")
	_park()
	_frames(1.2)
	_ok(_is(Rave.Stage.DRIVE) and c.target_colour() == Rave.SMOLA_COLOUR and b._colour == Rave.SMOLA_COLOUR and b.pattern == Beacon.Pattern.SOLID and _radio.station == 3,
			"aboard: straight to the door, the gate's red, the radio on MORDOR FM")
	_hud.abort_pressed.emit()
	_ok(c.idle() and not _director.busy(), "the ✕ ends it")
	# Called back from the phone's inbox after the ring ended and cleared `kind` (Codex review of the one
	# offer PR 5): Mati rings for Smoła again, not for the rave.
	_ok(c.kind == "" and c.ring_again("smola") and c.kind == "smola", "a missed Smoła call called back rings for Smoła")
	_hud.press(1)
	_ok(c.idle(), "turned down again: back to free play")

	# The script's dice, draw for draw through one night (the kerbs and the door's questions come
	# from the same dice, so a draw added, dropped or moved would change every night after it).
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	c._rng.seed = 11
	_radio.station = 3
	_pos = Vector3.ZERO
	c.tease()
	var word: String = Rave.PASSWORDS[dice.randi() % Rave.PASSWORDS.size()]
	var due: float = dice.randf_range(Rave.CALL_AFTER.x, Rave.CALL_AFTER.y)
	_ok(c.password == word and c.call_in == due and c._rng.state == dice.state, "the dice: LEKTI draws the password, then Mati's call")
	c.ring()
	_hud.press(0)
	var kerb: Dictionary = Rave.pickup_kerb(g, Notebook.project(origin, float(Rave.PICK_LL[0]), float(Rave.PICK_LL[1])), Vector2.ZERO, dice)
	_ok(not kerb.is_empty() and c.pickup.get("at") == kerb.get("at") and c._rng.state == dice.state, "the dice: the offer draws Mati's kerb")
	_hud.press(0)
	_nights += 1
	_park()
	_frames(1.2)
	var rave_at: Vector3 = c.spots[c.quest_spot]["at"]
	var from := Vector2(rave_at.x, rave_at.z)
	var kerb_at: Vector3 = kerb.get("at", Vector3.ZERO)
	var point: Dictionary = Rave.kerb_ring(g, from, Rave.MEET_FROM, Rave.MEET_TO, (Vector2(kerb_at.x, kerb_at.z) - from).normalized(), dice)
	_ok(_is(Rave.Stage.MEET) and not point.is_empty() and c.meeting.get("at") == point.get("at") and c._rng.state == dice.state, "the dice: getting in draws the meeting point and nothing else")
	_park()
	_frames(1.2)
	_ok(_is(Rave.Stage.DRIVE) and c._rng.state == dice.state, "the dice: the reveal draws nothing")
	_park()
	_frames(1.2)
	var asked: Array = Rave.door_quiz(c.password, dice)
	_ok(_is(Rave.Stage.DOOR) and c.quiz == asked and c._rng.state == dice.state, "the dice: the door draws its three questions")
	_answer_all(true)
	_hud.press(1)
	var again: float = dice.randf_range(Rave.NEXT_TEASE.x, Rave.NEXT_TEASE.y)
	_ok(c.idle() and c.tease_in == again and c._rng.state == dice.state, "the dice: the end draws LEKTI's next line, and that is all")

	# The director and the kit's one meaning of busy.
	_ok(_director.may_start(_other), "idle: the director lets another activity start")
	_reach(Rave.Stage.PICKUP)
	_ok(not _director.may_start(_other) and not _other.free_now.call(), "under way: no other activity may start")
	_hud.abort_pressed.emit()
	_check_muted_password()
	_other.free()
	digest.append("the play: %d nights, %d checks" % [_nights, _plays])


## Smoła's night up to its door.
func _to_smola() -> void:
	_hud.toasts.clear()
	_ok(_rv.meet_in_person("smola"), "met at the Smoła start")
	_nights += 1
	_park()
	_frames(1.2)


## The films on the screen, tapped away; how many there were.
func _skip_films() -> int:
	var n := 0
	while _rv.pixel_scenes != null and not _rv.pixel_scenes is PixelTalk and n < 9:
		n += 1
		_rv.pixel_scenes._age = 1.0
		_rv.pixel_scenes.skip()
	return n


## An answer to the bouncer, his reaction watched to its end.
func _tell(i: int) -> void:
	var t := _rv.talk
	t._age = 1.0
	t.pick(i)
	for k in 60:
		if t._taken == PixelTalk.LEFT:
			break
		t._process(0.1)


## A wrong answer to the question on the screen.
func _wrong() -> void:
	_tell((int(_rv.quiz[_rv.quiz_i][2]) + 1) % 3)


func _play_pixels() -> void:
	var c := _rv
	var pause := PauseReasons.new(self)
	var ctx := GameCtx.new()
	ctx.pause = pause
	c.set("_scene_up", ctx.scene_up)
	var door: Vector3 = c.smola["door"]["at"]
	c.palm = {"at": door + Vector3(300, 0, 0)}
	_entered.clear()

	# All right: the film, three questions, in.
	_to_smola()
	_ok(c.pixel_scenes != null and c.pixel_scenes.id == "smola_door" and paused and _hud.card == "", "the pixel door opens with its film, not with a card")
	_ok(_skip_films() == 1 and c.talk != null and c.talk.buttons.size() == 3 and paused, "then the bouncer asks, three answers on the screen")
	c.talk.pick(0)
	_ok(c.quiz_i == 0 and c.talk._taken == PixelTalk.LEFT, "a finger still down from the film answers nothing")
	var had: int = _wallet.zl
	for k in 3:
		_ok(c.talk.question == c.quiz[k][0], "question %d is the quiz's own" % (k + 1))
		_tell(int(c.quiz[k][2]))
	_ok(c.talk.buttons.size() == 1 and c.quiz_right == 3, "three right: one last word")
	_tell(0)
	_ok(c.pixel_scenes != null and c.pixel_scenes.id == "smola_in" and c.result == Activity.Result.GOLD and _wallet.zl == had + Rave.PAY, "paid before the film, gold")
	_ok(_entered.is_empty() and _skip_films() == 1 and _entered == [["SMOŁA", "SMOŁA"]] and _hud.card == "" and not paused, "the film ends in the club, no card between")
	_ok(_wallet.zl == had + Rave.PAY - Rave.ENTRY and c.busy(), "the ticket is paid; the night goes on while the player is inside")
	_frames(2.0)
	_ok(_hud.card == "" and _is(Rave.Stage.RESULT), "nothing happens outside meanwhile")
	c.club_left()
	_ok(c.pixel_scenes != null and c.pixel_scenes.id == "smola_out" and _skip_films() == 1, "outside again: the photo")
	_ok(_hud.card == "SMOŁA" and _hud.buttons == 1, "one result card with one button")
	c.club_left()
	_ok(c.pixel_scenes == null, "the club's end counts once")
	_hud.press(0)
	_ok(c.idle() and _entered.size() == 1 and not paused, "OK ends the night and never leads in again")

	# Wrong: "Nie dzisiaj.", once round the Palm, and he doesn't know you.
	_entered.clear()
	_to_smola()
	_skip_films()
	_wrong()
	_ok(c.talk.question == c._words("slip"), "one wrong answer: he didn't hear it")
	_tell(0)
	_ok(c.talk.question == c.quiz[1][0] and c.quiz_right == 0, "and the next question comes")
	_wrong()
	_ok(c.talk.question == c._words("refused") and c.quiz_wrong == 2, "the second one: not tonight")
	_tell(0)
	_ok(_is(Rave.Stage.LAP) and c.target_position().is_equal_approx(c.palm["at"]) and c.has_target() and not paused and _hud.visible, "the arrow leads to the Palm")
	_ok(not c.grounded().is_empty() and c.takes_abort(), "no flying on the way, the ✕ works")
	_pos = door + Vector3(150, 0, 0)
	_kmh = 50.0
	_frames(1.0)
	_ok(_is(Rave.Stage.LAP), "half way is not round it")
	_pos = door + Vector3(280, 0, 0)
	_frames(0.6)
	_ok(_is(Rave.Stage.BACK) and c.target_position() == door, "round it at speed: back to the door")
	_park()
	_frames(1.2)
	_ok(c.pixel_scenes != null and c.pixel_scenes.id == "smola_again", "he asks whether it is your first time")
	_ok(_skip_films() == 1 and _entered.is_empty() and c.talk != null and c.quiz_i == 0 and c.quiz_wrong == 0, "and the door starts again, nobody is in yet")
	_wrong()
	_tell(0)
	_wrong()
	_tell(0)
	_ok(_is(Rave.Stage.LAP) and _entered.is_empty(), "it can be failed again, and the night goes on")
	_pos = c.palm["at"]
	_frames(0.6)
	_park()
	_frames(1.2)
	_skip_films()
	for k in 2:
		_tell(int(c.quiz[k][2]))
	_wrong()
	_ok(c.talk.question == c._words("passed_just"), "a mistake on the last question is forgiven too")
	_tell(0)
	_ok(_skip_films() == 1 and _entered.size() == 1 and c.result == Activity.Result.SILVER, "two out of three: in, silver")
	c.club_left()
	_skip_films()
	_hud.press(0)
	_ok(c.idle(), "and the night ends")

	# Turned round at the door: it asks again only after the car has left and come back, without the film.
	_to_smola()
	_skip_films()
	c.talk._age = 1.0
	c.talk.skip()
	_ok(_is(Rave.Stage.DRIVE) and c.pixel_scenes == null and not paused and _hud.visible, "walked away: outside, the drive goes on")
	_frames(3.0)
	_ok(c.pixel_scenes == null, "standing still in the ring opens nothing by itself")
	_ok(_hud.status == c._words("come_back")[0], "and the status says to drive off and come back")
	_pos = door + Vector3(60, 0, 0)
	_frames(0.6)
	_park()
	_frames(1.2)
	_ok(c.talk != null and c.pixel_scenes == c.talk, "back at the door: the bouncer at once, his film was seen")
	# A map without the roundabout: drive off and come back.
	c.palm = {}
	_entered.clear()
	_wrong()
	_tell(0)
	_wrong()
	_tell(0)
	_ok(_is(Rave.Stage.DRIVE) and _hud.visible and not paused, "no Palm on the map: refused, back in the car")
	_pos = door + Vector3(60, 0, 0)
	_frames(0.6)
	_park()
	_frames(1.2)
	for k in 3:
		_tell(int(c.quiz[k][2]))
	_tell(0)
	_ok(_skip_films() == 1 and _entered.size() == 1, "and in at the next try")
	c.club_left()
	_skip_films()
	_hud.press(0)
	_ok(c.idle() and not paused, "the last pixel night ends")
	_entered.clear()
	_replay_smola()
	c.set("_scene_up", Callable())


## The map's replay starts at Mati, and three correct answers upgrade an already banked silver.
func _replay_smola() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var wrapped := RegEx.create_from_string('"meet":\\s*func[^\n]*rave\\.meet_in_person')
	_ok(wrapped.search(src) == null, "Mati's registered walk-ups bind the activity directly")
	var c := _rv
	var stories := Story.new()
	stories.hud = _hud
	stories.wallet = _wallet
	for id: String in ["rave", "smola"]:
		var i := stories.add({"id": id, "call": c.ring.bind(id), "meet": c.meet_in_person.bind(id)})
		_ok(stories._meet_owner(stories.defs[i]) == c, "Mati owns the %s walk-up" % id)
	c.QuestBook.mark_result(_wallet.intro, "smola", false)
	var gold: Array[String] = []
	c.story_gold = func(id: String) -> void: gold.append(id)
	c.story_skip = func(_id: String) -> bool: return false
	stories._greet(1, true)
	stories._on_card(0)
	_ok(c.replay_run and c.run_story == "smola", "starting Smoła from Mati's replay greeting keeps the chapter")
	_park()
	_frames(1.2)
	_skip_films()
	for k in 3:
		_tell(int(c.quiz[k][2]))
	_tell(0)
	_ok(gold == ["smola"], "the replay banks gold for Smoła once")
	_skip_films()
	c.club_left()
	_skip_films()
	_hud.press(0)
	c.story_gold = Callable()
	c.story_skip = Callable()
	_wallet.intro.erase("qdone_smola")
	_entered.clear()
	stories.free()


## Parks the car far from the target and lets one status line be written.
func _far_status() -> void:
	var t: Vector3 = _rv.target_position()
	_pos = Vector3(t.x - 200.0, t.y, t.z + 80.0)
	_kmh = 40.0
	_frames(1.0)
