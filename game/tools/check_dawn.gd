extends SceneTree
## Do świtu, the vampire game in Smoła (docs/design/smola-dawn.md): the rules, the track, the look, the
## words, the view and the club round it. No map (CI too).
##
## Usage: godot --headless --path game --script res://tools/check_dawn.gd [-- --tune=60]
##   1 the track: as long as the last drop, its loudness gap where the crank is; the bars' letters
##   2 the same seed and taps give the same night; the bots (two of them never look) land where the design wants them
##   3 the rules one by one: the nearest falls first, a whiff, the leaper's other side, the big one, a
##     bite and its safe moment, the free bites of the first bars, the crank and its share of the crowd;
##     two thumbs at once, the stumble, the blow at the last moment, the bonus lamps, the gentle first round
##   4 every tag the view and the club ask for, in both languages, in the pixel font, no brand, no drugs
##   5 the flags; the touch halves at a phone and a tablet
##   6 a whole night drawn (no missing sprite, the draw budget, the sheets dropped after it), the taps by
##     finger, key and pad, the ✕, the app going away; the first night's card, the three places, the
##     result told once and at once
##   7 the club: the game starts by itself on the way in, pays once a visit, the ✕ gives the room back,
##     again and leave, `left` once
## `--tune=N` prints the bots' table instead.

const Sim := preload("res://scripts/dawn_sim.gd")
const Match := preload("res://scripts/dawn_match.gd")
const Art := preload("res://scripts/dawn_art.gd")
const Club := preload("res://scripts/club.gd")
const Sfx := preload("res://scripts/sfx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Fakes := preload("res://tools/fakes.gd")
const DT := 1.0 / 60.0
const SEEDS := 40
## At most this many pixels of sheets while a night is on (4 bytes each).
const ART_PIXELS_MAX := 1_600_000
const UI_TAGS := ["title", "tap", "bite", "bite_free", "crank", "crank_how", "sun", "half_sun", "weak_sun", "dawn", "round2", "round3",
		"fallen", "tier0", "tier1", "tier2", "tier3", "r_best", "r_record", "r_slain", "r_combo", "r_tip", "r_respect",
		"r_paid", "b_again", "b_floor", "close", "stumble", "how_title", "how1", "how2", "how3", "how_go", "resume", "more"]
const WANT := {"club_dawn_ui": UI_TAGS, "club_dawn_kolek": ["start", "crank", "soup", "dawn", "last", "streak", "weak"],
		"club_dawn_mati": ["early", "t0", "t1", "t2", "t3"]}
const DRUG_WORDS := ["narkot", "kokain", "koks", "mdma", "ecstasy", "extasy", "dragi", "pigu", "cocaine", "drug", "amfetam", "molly"]

var _bad := 0


func _fail(text: String) -> void:
	_bad += 1
	printerr("check_dawn: " + text)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--tune="):
			for skill: String in Sim.BOTS:
				print(skill, " ", _bot(skill, int(a.trim_prefix("--tune="))))
			quit(0)
			return
	_track()
	_bots()
	_rules()
	await process_frame
	_words()
	_flags()
	_zones()
	_view()
	_club()
	if not Art.misses.is_empty():
		_fail("the view asked for sprites the sheets do not have: %s" % [Art.misses.keys()])
	if _bad == 0:
		print("check_dawn: OK")
	quit(1 if _bad > 0 else 0)


# ---- 1: the track and the bars ----

func _track() -> void:
	var s: AudioStream = load(Match.TRACK)
	var last := float(Sim.ROUNDS[-1][3]) * 60.0 / Sim.BPM
	if s == null or s.get_length() < last + 5.0:
		_fail("the track is %.1f s, the last drop comes at %.1f" % [s.get_length() if s != null else 0.0, last])
	var end := 0
	for i in Sim.ROUNDS.size():
		var r: Array = Sim.ROUNDS[i]
		if int(r[0]) < end or not (int(r[0]) < int(r[1]) and int(r[1]) < int(r[2]) and int(r[2]) < int(r[3])) or int(r[3]) % 16 != 0:
			_fail("round %d's beats %s do not follow on, or the drop is off the track's four-bar phrase" % [i + 1, r])
		end = int(r[3]) + int(Sim.SUN_BEATS)
	var waves: Array = Sim.table()["waves"]
	if waves.size() != Sim.ROUNDS.size():
		_fail("%d waves for %d rounds" % [waves.size(), Sim.ROUNDS.size()])
	for w: Array in waves:
		for bar: String in w:
			if bar.length() != 8 or bar.lstrip("abjfg.") != "":
				_fail("a bar that is not eight half beats of a b j f g . : '%s'" % bar)


# ---- 2: the bots ----

func _night(skill: String, sd: int) -> Sim:
	var m := Sim.new(sd)
	m.bot_setup(skill, sd * 7 + 1)
	var n := 0
	while not m.over and n < 9000:
		m.bot_input()
		m.tick()
		m.events.clear()
		n += 1
	return m


func _bot(skill: String, seeds: int) -> Dictionary:
	var scores: Array = []
	var tiers := [0, 0, 0, 0]
	var bitten := 0
	var beats := 0.0
	for i in seeds:
		var m := _night(skill, i + 1)
		scores.append(m.score)
		tiers[m.tier()] += 1
		bitten += int(m.bitten_out)
		beats += m.beat / seeds
	scores.sort()
	return {"median": scores[seeds / 2], "tiers": tiers, "bitten": bitten / float(seeds), "beats": snappedf(beats, 0.1)}


func _bots() -> void:
	if _night("mid", 5).digest() != _night("mid", 5).digest():
		_fail("the same seed gave two different nights")
	var perfect := _bot("perfect", SEEDS)
	var mid := _bot("mid", SEEDS)
	var poor := _bot("poor", SEEDS)
	var none := _bot("none", 5)
	var mash := _bot("mash", SEEDS / 2)
	var both := _bot("both", SEEDS / 2)
	print("check_dawn: mash %s\ncheck_dawn: both %s" % [mash, both])
	# Drumming without looking is no way to play: neither thumb trick comes near someone who looks.
	for blind: Dictionary in [mash, both]:
		if int(blind["median"]) * 2 > int(mid["median"]) or blind["tiers"][3] > 0:
			_fail("drumming blind pays: %s" % blind)
	print("check_dawn: perfect %s\ncheck_dawn: mid %s\ncheck_dawn: poor %s" % [perfect, mid, poor])
	if perfect["tiers"][3] != SEEDS or perfect["bitten"] > 0.0:
		_fail("a hand that never errs does not always reach the dawn at the top tier: %s" % perfect)
	# F, 2026-12-24: "fun, not difficult". A relaxed thumb sees the dawn most nights.
	if mid["bitten"] > 0.3 or mid["tiers"][0] + mid["tiers"][1] > SEEDS * 0.15:
		_fail("a relaxed thumb falls too often: %s" % mid)
	# A clumsy one still meets most of the first fight before it is over.
	if poor["beats"] < 60.0:
		_fail("a clumsy thumb is out after %.0f beats" % poor["beats"])
	if none["bitten"] < 1.0 or int(none["median"]) != 0:
		_fail("a night nobody plays: %s" % none)


# ---- 3: the rules ----

## A night with nobody on the way, its clock at `beat`.
func _empty(beat := 40.0) -> Sim:
	var m := Sim.new(1)
	m._plan.clear()
	m.beat = beat
	return m


func _count(m: Sim, event: String) -> int:
	return m.events.filter(func(e: Dictionary) -> bool: return e["name"] == event).size()


func _rules() -> void:
	var m := _empty()
	var far := m._send(Sim.WALKER, 1, 0.0)
	var near := m._send(Sim.WALKER, 1, 0.0)
	far.d = 60.0
	near.d = 40.0
	m.tap(1)
	if m.vamps != [far] or m.score != m.point:
		_fail("a tap did not take the nearest one on its side")
	m.tap(-1)
	if _count(m, "whiff") != 1 or m.combo != 0:
		_fail("a tap on an empty side is not a whiff")
	m.tick()
	m.tap(1)
	if m.vamps.is_empty():
		_fail("a whiff does not hold the next tap back")
	for i in 20:
		m.tick()
	m.tap(1)
	if not m.vamps.is_empty():
		_fail("the hand never came back after a whiff")
	# The leaper goes over to the other side and falls there; the big one takes his blows.
	m = _empty()
	var j := m._send(Sim.LEAPER, -1, 0.0)
	j.d = 50.0
	m.tap(-1)
	if j.side != 1 or j.state != Sim.LEAP or m.slain != 0:
		_fail("a leaper hit once is not on his way over")
	for i in 30:
		m.tick()
	m.tap(1)
	if m.slain != 1:
		_fail("a leaper does not fall on his other side")
	var g := m._send(Sim.BIG, 1, 0.0)
	g.d = 50.0
	for i in m.big_hp:
		if m.slain != 1:
			_fail("the big one fell after %d blows, not %d" % [i, m.big_hp])
		m.tap(1)
	if m.slain != 2:
		_fail("the big one stands after %d blows" % m.big_hp)
	# A bite costs a clove and the streak, knocks back and gives a safe moment; free in the first bars.
	for early: bool in [true, false]:
		m = _empty(4.0 if early else 40.0)
		m.combo = 25
		m._send(Sim.WALKER, 1, 100.0).d = 30.0
		var n := 0
		while _count(m, "bite") == 0 and n < 120:
			m.tick()
			n += 1
		if n < 20 or n >= 120 or m.combo != 0 or m.garlic != m.cloves - (0 if early else 1) or m.safe < 1.0 or m.vamps[0].d < 40.0:
			_fail("a bite (%s bars) after %d ticks: cloves %d, combo %d, safe %.1f, he is at %.0f" % ["first" if early else "later", n, m.garlic, m.combo, m.safe, m.vamps[0].d])
	# The crank: half the turns burn half the crowd, all of them everybody and one clove back.
	for share: float in [0.0, 0.5, 1.0]:
		m = _empty(float(Sim.ROUNDS[0][2]) - 0.01)
		m.garlic = 1
		m.tick()
		var there := m.vamps.size()
		for i in int(m.pulls[0] * share):
			m.tap(1 if i % 2 == 0 else -1)
		m.beat = float(Sim.ROUNDS[0][3]) - 0.01
		m.tick()
		if there != int(m.crowd[0]) or absi(m.slain - int(ceil(there * share))) > 0 or m.garlic != (2 if share >= 0.5 else 1):
			_fail("the crank at %.1f: %d of %d burned, cloves %d" % [share, m.slain, there, m.garlic])
	_rules_more()


func _rules_more() -> void:
	# Two thumbs in one tick are one moment: whoever stands there falls, whichever thumb was first.
	for order: int in [-1, 1]:
		var m := _empty()
		m._send(Sim.WALKER, 1, 0.0).d = 40.0
		m.tap(order)
		m.tap(-order)
		if m.slain != 1 or _count(m, "whiff") != 1:
			_fail("two thumbs at once, %d first: %d fell, %d whiffs" % [order, m.slain, _count(m, "whiff")])
	var worth: Array = []
	for order: int in [-1, 1]:
		var m := _empty()
		m.combo = m.mult_every - 1
		m._send(Sim.WALKER, 1, 0.0).d = 40.0
		m.tap(order)
		m.tap(-order)
		worth.append([m.score, m.combo])
	if worth[0] != worth[1]:
		_fail("two thumbs at once are worth %s, by which was first" % [worth])
	# After the drop nobody can be struck before the next round, and nothing is marked.
	var d := _empty(float(Sim.ROUNDS[0][3]) + 1.0)
	d.phase = Sim.SUN
	d._send(Sim.WALKER, 1, 0.0).d = 40.0
	d.tap(1)
	d.tap(-1)
	if d.slain != 0 or d.ready() or _count(d, "whiff") != 0:
		_fail("the dance after the drop: %d struck, %d whiffs" % [d.slain, _count(d, "whiff")])
	# Swinging at nobody again and again ends in a stumble, longer than a whiff.
	var w := _empty()
	for i in w.misses:
		w.tap(1)
		if i < w.misses - 1:
			for k in int(w.whiff_s * 60.0) + 2:
				w.tick()
	if w.ready():
		_fail("the marks say tap while a stumble holds the hand")
	w.lock = Sim.HELD_S * 0.5
	w._send(Sim.WALKER, 1, 0.0).d = 40.0
	w._send(Sim.WALKER, -1, 0.0).d = 40.0
	w.tap(1)
	w.tap(-1)
	var stumble_s := w.lock
	for i in 10:
		w.tick()
	if w.slain != 2:
		_fail("two thumbs held through a whiff's last moment struck %d" % w.slain)
	w.lock = stumble_s
	w.lock = w.stumble_s
	if not bool(w.events.filter(func(e: Dictionary) -> bool: return e["name"] == "whiff").back()["stumble"]) or w.lock <= w.whiff_s:
		_fail("%d swings at nobody are no stumble (lock %.2f)" % [w.misses, w.lock])
	# A blow while he is about to bite is worth more.
	var c := _empty()
	var v := c._send(Sim.WALKER, 1, 0.0)
	v.d = 22.0
	c.tick()
	c.tap(1)
	if _count(c, "close") != 1 or c.score != c.point + c.close:
		_fail("a blow at the last moment gave %d" % c.score)
	# Past a full crank the lamps light one by one, four at most; the next wave keeps its beats.
	var s := _empty(float(Sim.ROUNDS[0][2]) - 0.01)
	s.tick()
	for i in int(s.pulls[0]) + 40:
		s.tap(1)
	if s.lamps() != 4 or _count(s, "pull") != int(s.pulls[0]) + 40:
		_fail("after a crank and forty turns %d lamps" % s.lamps())
	s.events.clear()
	while s.phase != Sim.FIGHT:
		s.tick()
	var burned: Array = s.events.filter(func(e: Dictionary) -> bool: return e["name"] == "burned")
	if burned.size() != 1 or int(burned[0]["points"]) != s.score:
		_fail("the drop told %s, the score is %d" % [burned, s.score])
	if s.beat < float(Sim.ROUNDS[0][3]) or s.vamps.is_empty():
		_fail("nobody of round 2 is on his way when it starts")
	# The save's first night: the last clove stays until the first sun.
	for gentle: bool in [true, false]:
		var g := _empty()
		g.gentle = gentle
		g.garlic = 1
		g._send(Sim.WALKER, 1, 100.0).d = 24.0
		for i in 60:
			g.tick()
		if g.over == gentle:
			_fail("the last clove in a %s first round: over %s" % ["gentle" if gentle else "common", g.over])


# ---- 4: the words ----

func _words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var deny: Array = []
	var brands: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	for k: String in brands:
		if brands[k] is Array:
			for b: Variant in brands[k]:
				if b is String and (b as String).length() >= 4:
					deny.append((b as String).to_lower())
	for g: String in WANT:
		var has := {}
		for l: Array in d.get(g, []):
			has[str((l[2] as Dictionary).get("only", "")) if l.size() > 2 else ""] = true
			for t: String in [str(l[0]), str(l[1])]:
				var low := t.to_lower()
				if t.strip_edges() == "" or t.length() > 90:
					_fail("words: %s: empty or over 90 characters: '%s'" % [g, t])
				for b: String in deny + DRUG_WORDS:
					if low.contains(b):
						_fail("words: %s: '%s' in '%s'" % [g, b, t])
				for ch in t.replace("…", "...").to_upper():
					if ch != " " and PixelFont.char_width(ch) == 0:
						_fail("words: the pixel font has no '%s': %s" % [ch, t])
		for tag: String in WANT[g]:
			if not has.has(tag):
				_fail("words: %s has no line for '%s'" % [g, tag])


# ---- 5: flags and zones ----

func _flags() -> void:
	var game: Node = load("res://scripts/main.gd").new()
	var f := DevFlags.new()
	f.m = game
	f.parse_with(PackedStringArray(["--dawn", "--dawn-bot=mid", "--dawn-log"]))
	if f.rave_flag != "club" or f.dawn_bot != "mid" or not f.dawn_log or f.wants_harness():
		_fail("flags: --dawn gave rave_flag '%s', bot '%s', log %s" % [f.rave_flag, f.dawn_bot, f.dawn_log])
	game.free()


func _zones() -> void:
	for c: Array in [[Vector2(2532, 1170), 3.0], [Vector2(2048, 1536), 2.0]]:
		var z := Match.zones(c[0], c[1])
		var q: Rect2 = z["quit"]
		if q.size.x < 44.0 * c[1] or not Rect2(Vector2.ZERO, c[0]).encloses(q):
			_fail("at %s the ✕ is %s" % [c[0], q])
		if not is_equal_approx((z["left"] as Rect2).size.x + (z["right"] as Rect2).size.x, c[0].x):
			_fail("at %s the two halves do not fill the screen" % c[0])


# ---- 6: the view ----

func _touch(v: Match, at: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = true
	v._input(e)


func _view() -> void:
	var old := root.size
	root.size = Vector2i(2532, 1170)
	if Art.loaded():
		_fail("the sheets are loaded before any night")
	var v := Match.new()
	root.add_child(v)
	var got: Array = []
	var shut := [0]
	v.finished.connect(func(r: Dictionary) -> void: got.append(r))
	v.closed.connect(func() -> void: shut[0] += 1)
	for skill: String in ["perfect", "none"]:
		got.clear()
		shut[0] = 0
		v.auto_skill = skill
		v.start(11, true)
		if Art.pixels() > ART_PIXELS_MAX:
			_fail("the sheets hold %d pixels, the cap is %d" % [Art.pixels(), ART_PIXELS_MAX])
		var top := 0
		var n := 0
		var places := {}
		while v.inside and n < 12000:
			v._process(DT)
			n += 1
			places[v._place] = true
			if v.sim != null and v.sim.over != (got.size() == 1):
				_fail("the result of a %s night was not told the moment it was over" % skill)
				break
			if v.inside and n % 5 == 0:
				top = maxi(top, v.count_rects())
		print("check_dawn: the view's %s night: %d frames, at most %d draws, %s" % [skill, n, top, got])
		if got.size() != 1 or shut[0] != 1 or Art.loaded() or v.sim != null:
			_fail("a %s night finished %d and closed %d times, the sheets %s" % [skill, got.size(), shut[0], "stay" if Art.loaded() else "gone"])
		if skill == "perfect" and places.size() != Match.PLACES.size():
			_fail("a whole night showed the places %s" % [places.keys()])
		if top > Match.RECT_BUDGET:
			_fail("%d draws in one frame, the budget is %d" % [top, Match.RECT_BUDGET])
	# The first night waits behind its card; one tap starts it and does nothing else.
	v.auto_skill = ""
	v.start(12, true)
	for i in 90:
		v._process(DT)
	if v.sim.beat != 0.0 or not v._how or v.count_rects() < 100:
		_fail("the first night does not wait behind the card (beat %.1f)" % v.sim.beat)
	_touch(v, Vector2(600, 700))
	v._process(DT * 2.0)
	if v._how or v.sim.beat <= 0.0 or v.sim.lock > 0.0:
		_fail("a tap on the card does not simply start the night")
	v._again()
	if v._how or not v.first:
		_fail("again after an unlearned night: card %s, marks %s" % [v._how, v.first])
	# A player's own taps: a finger on each half, two keys, a pad's shoulder.
	got.clear()
	v.auto_skill = ""
	v.start(12)
	v.sim._plan.clear()
	for how in 5:
		var side := -1 if how % 2 == 0 else 1
		v.sim.lock = 0.0
		v.sim._send(Sim.WALKER, side, 0.0).d = 40.0
		var was := v.sim.slain
		if how < 2:
			_touch(v, Vector2(2532 * (0.25 if side < 0 else 0.75), 700))
		elif how < 4:
			var k := InputEventKey.new()
			k.keycode = KEY_LEFT if side < 0 else KEY_D
			k.pressed = true
			v._input(k)
		else:
			var b := InputEventJoypadButton.new()
			b.button_index = JOY_BUTTON_LEFT_SHOULDER
			b.pressed = true
			v._input(b)
		if v.sim.slain != was + 1:
			_fail("tap %d (side %d) did not strike" % [how, side])
	# Away (a call, the shade): it stands still, also back again, until a tap that only goes on.
	for gone: Array in [[Node.NOTIFICATION_APPLICATION_PAUSED, Node.NOTIFICATION_APPLICATION_RESUMED],
			[Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_APPLICATION_FOCUS_IN]]:
		var beat := v.sim.beat
		v.sim.lock = 0.0
		v.notification(gone[0])
		for i in 30:
			v._process(DT)
		v.notification(gone[1])
		for i in 30:
			v._process(DT)
		if v.sim.beat != beat:
			_fail("the night runs on without a tap after the app was away")
		_touch(v, Vector2(600, 700))
		if v.sim.lock > 0.0:
			_fail("the tap that goes on struck too")
		v._process(DT * 2.0)
		if v.sim.beat <= beat:
			_fail("the night does not go on after the app is back")
	shut[0] = 0
	_touch(v, (Match.zones(Vector2(2532, 1170), v.pt)["quit"] as Rect2).get_center())
	if shut[0] != 1 or not got.is_empty() or v.inside or Art.loaded():
		_fail("the ✕ in a night: closed %d, finished %d" % [shut[0], got.size()])
	v.queue_free()
	root.size = old


# ---- 7: the club round it ----

func _play(club: Club, again := false) -> void:
	var n := 0
	var did := not again
	while club._night_on and n < 24000:
		club._process(DT)
		club._night._process(DT)
		n += 1
		if club._night_on and not Sfx.ducked("club"):
			_fail("club: the radio came back during the night")
			return
		if not did and club._night._shown:
			did = true
			club._night._again()


func _club() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var cam := Camera3D.new()
	world.add_child(cam)
	var hud := Fakes.Hud.new()
	var talk := Fakes.Dialogue.new()
	var wallet := Fakes.Wallet.new()
	for n: Node in [hud, talk, wallet]:
		root.add_child(n)
	var drawn: Array = []
	var out := [0]
	var club := Club.new()
	club.hud = hud
	club.dialogue = talk
	club.wallet = wallet
	club.cam = cam
	club.city_drawn = func(on: bool) -> void: drawn.append(on)
	club.dawn_bot = "perfect"
	club.left.connect(func() -> void: out[0] += 1)
	root.add_child(club)
	club.enter(world, "SMOŁA", "SMOŁA", -1)
	# F, 2026-12-24: the game starts by itself on the way in.
	if not club._night_on or club._ui.visible or drawn != [false] or not club._night.first:
		_fail("club: walking in did not start the first night (on %s, drawn %s)" % [club._night_on, drawn])
	_play(club, true)
	if drawn != [false, true] or not club._ui.visible:
		_fail("club: the room did not come back (%s)" % [drawn])
	if wallet.payments != [[120, 50, "club_dawn"]]:
		_fail("club: two nights in one visit paid %s, want once [120, 50, club_dawn]" % [wallet.payments])
	if int(wallet.keep.get("dawn_nights", 0)) != 2 or int(wallet.keep.get("dawn_best", 0)) <= 0:
		_fail("club: saved %s" % [wallet.keep])
	if talk.count("club_dawn_mati", "t3") != 1:
		_fail("club: Mati says nothing after a night till dawn")
	# Again from the room, out by the ✕: nothing counted, still in the club; then out of the club, once.
	club.start_night()
	for i in 200:
		club._night._process(DT)
	club._night.leave()
	if club._night_on or not club.inside or out[0] != 0 or int(wallet.keep["dawn_nights"]) != 2 or drawn.back() != true:
		_fail("club: the ✕ left night %s, inside %s, left %d" % [club._night_on, club.inside, out[0]])
	club.go_patio()
	club.start_night()
	if club.area != "sala" or not club._night_on:
		_fail("club: DO ŚWITU on the patio does not play in the room")
	club.leave()
	if club.inside or club._night_on or out[0] != 1 or drawn.back() != true:
		_fail("club: leaving in the middle: inside %s, night %s, left %d times" % [club.inside, club._night_on, out[0]])
	# A new visit pays again, but a night nobody plays earns nothing.
	club.dawn_bot = "none"
	club.enter(world, "SMOŁA", "SMOŁA", -1)
	_play(club)
	if wallet.payments.size() != 1 or club._night_paid or talk.count("club_dawn_mati", "early") != 1:
		_fail("club: a night nobody played paid %s" % [wallet.payments])
	club.leave()
	for n: Node in [club, world, hud, talk, wallet]:
		n.queue_free()
