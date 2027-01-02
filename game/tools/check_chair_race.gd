extends SceneTree
## Open Space Grand Prix (docs/design/chair-race.md section 11, as changed by the critique of 2026-11-30;
## PR 2a "the race", section 13 with critique-2 of 2026-12-03; PR 2b "items and hazards"): chair_sim.gd's rules, chair_race.json,
## chair_match.gd's view budget, zones and camera, and chair_race.gd on the activity kit with fakes.gd's
## stand-ins. Prints `chair_race: OK` and exits 0, or each problem and its count and exits 1.
##
##   C1  the same seed and inputs give the same state after every tick (3 seeds, both feels);
##   C2  both tracks: closed, their length, no radius under 3.0 m, half-width 1.5 m or more, the walls
##       never cross, the grid on the track; the tour: three bends or more under 0.9 of top speed, a
##       stretch of 25 m or more with none;
##   BT  the bend table (critique-2 item 1): per bend the centre line's radius, the steered path's least
##       radius and the planned limit at the base `use` and the ace's, the planned limit within 5 % of
##       sqrt(bend_acc x that radius); each script and each bot (every league) alone over three laps: no
##       spin, wall contacts within its budget (ceil(mistake x bends x laps); hold one a lap);
##   C4  races of six run to the end with the decent script: everyone in inside 110 s, nobody's
##       distance stands still 4 s, nobody outside the walls (0.05 m), no NaN;
##   C6  no input at all: never outside the walls, the race ends at the cap;
##   C7  10,000 chairs thrown at the walls at up to 12 m/s: none outside after a tick, a spin exactly
##       when the speed into the wall is over spin_normal, the nose within 15° of the track after it;
##   C8  the start: perfect, good, late, too early (a wheel-spin), a thumb held through the lights;
##   C9  the data: every ui pair in both languages, no brand_denylist.json entry, `bank` set and its
##       value nowhere else in game/data, every ui label in the 5x7 font (PR 3a); PR 2c: the `chair_*` lines of dialogue.json (both languages, the
##       strip's two rows of 26, the crowd's 20, a glyph for every character, no unfilled token, the tags);
##   C10 the items and hazards on synthetic states (PR 2b): each item's effect and length, the shield, six
##       patches at most, the owner's 2 s, the tray's respawn and one a lap, the draws' weights summing to
##       1 and the league's items only, Brajan's swap, the 3 s rule, Reply All's two targets and its two hits
##       a race; the hazards' phase by the leader's lap, the soft props standing again, the cake's three
##       tiers, the lift lobby one event at a time, the fog not over the trays;
##   DG  the digests: with items and hazards off a race is 2a's to the bit (2a's digests, held here), and
##       with them on the three races 2c must not move (critique-2 item 11);
##   C11 the view: at most 300 rects a frame at the grid and mid-race (items and hazards drawn; PR 2c: the
##       riders, the crowd, the words and the minimap with them), the card drawn once and then held, AGAIN
##       not started or armed under a finger still down and armed once they lift (critique-2 item 13); the zones 44 pt or more, apart (the item disc is carved out of KICK),
##       inside the safe area on a 19.5:9 and a 4:3 screen; the item disc's centre within 100 pt of the
##       KICK thumb's rest point and clear of its shadow (critique-2 item 9);
##   GP  the card's gap (PR 2c, critique-2 item 14): the race runs on after your finish until the next chair
##       is in (or `card.run_on` s); the gap shown is within 0.2 s of the race run to its end in 95 %;
##   C13 the camera: the chair and its point 1 s ahead never in a thumb shadow (both screens);
##   K   chair_race.gd on the kit: the HUD aside, the car's process off, the city's 3D off, a race played
##       by the decent script to its card, then all of it back; `parse` of the flag, PT-72's DEV start and
##       the DEV page's league ladder (gentle until a win, then STAŻ, ETAT after a podium, ZARZĄD after a
##       win);
##   C12 the pay (PR 3a, chair-race.md 13.9, critique-2 item 18): `pay_of` over the table (three paid slots a
##       day, the first slot's złoty twice whatever its place, a quit or off the podium 0, a spent day 0, a
##       league's first win +150 zł once), a perfect day at most 240 zł; the save's ladder (STAŻ open, the
##       gentle profile until the first win); the record keys carry chair_race.json's `rev` (critique-2 item 17);
##   KP     the pixel scenes round a person's first visit (`_scenes`);
##   K's visit (PR 3a): the pill at the staff door's ring (none 20 m away), the map mark, GO IN to the lobby with
##       the HUD, the car and the city aside, a locked chip that does nothing, RACE taking the coffee fund once,
##       the lift, four races (three paid slots, the fourth at 0 zł with the spent budget on its slip, REMATCH
##       free), the records under the rev's keys (another rev's never read), a new day's ✕ that uses its slot and
##       pays nothing, Zenek's goodbye and everything back, a broke visit on the firm, LEAVE before a race;
##   KS  the story's chapter (F 2026-12-10, chapter 4 of 7): the questline def, Aga's call and offer, the
##       drive to the staff door with the HUD and the ✕, the visit at the ring, a finished race banking the
##       chapter (gold for a win), the goodbye's handoff to Smoła with the city back, a DEV race never the chapter;
##   AH  after hours (PR 3b, chair-race.md 13.12, critique-2 item 17): chair_ghost.gd's pose stream round trip
##       (1/256 m, a 256th of a turn), its cap (over 450 samples nothing is kept), every script's best lap's
##       ghost under GHOST_BYTES and its base64 under GHOST_TEXT; the ghost replays the lap it recorded within
##       GHOST_ERR m; a race with the ghost recording is the race without it to the bit; the medal times by
##       the scripts alone (every hand a bronze in STAŻ, decent gold there and none in ZARZĄD, the ace gold
##       everywhere, the held thumb never gold); the keys carry the rev (another rev's ghost is never read);
##       the hours (21:00 to 6:00);
##   SK  the chairs (PR 3b): what opens each (a medal, a league's first win), a locked pick falls back to the
##       office chair, skins.png's rows and chair_art.json's `skins` match chair_race.json's order;
##   K's after hours and invite (PR 3b): at 22:00 the lobby's AFTER HOURS takes no fund and no slot, one
##       chair laps alone with no items or hazards, the best lap and its ghost kept under the rev (another
##       rev's not read), the medals paid once, the ghost loaded on the next visit, YOUR CHAIR picks an
##       opened chair and the race draws it; the invite: no mark before it, the office's pong game (or an
##       old save's pong win) starts it, a hidden HUD holds it, then the COTAM note, the mark, the QUESTS
##       row's NEW; an old save that raced keeps its mark;
##   B1-B7, B10 the bands of section 13.2, as moved by 13.6 where the measured model asked, with items and
##       hazards ON (PR 2b: every 2a band again);
##   B8  items fair (13.2 C as changed by critique-2 item 8 (a)): decent's ETAT win share moves 10 points at
##       most with items off (paired: the same seeds, the same brain streams); the leader at the end of lap 2
##       wins 55 %+ (bots alone); three item hits a chair a race at most in 95 % of chair-races; a Reply All
##       costs 0.8 s at most (mean); 10 to 16 pickups a race (median, ETAT);
##   B9  hazards fair (critique-2 item 7): every moving hazard's tell 1.2 s or more before it is on the
##       floor and before any chair meets it; hazards cost the ace 0.5 s a race at most and clumsy 2.5 s
##       (mean of the paired difference, items off); each bot's hazard hits printed (they follow the place,
##       not the chair);
##   RH  the rhythm pays on the stride (critique-2 item 3): taps every `stride` s hold at least 0.3 m/s
##       more than taps 0.09 s early (still IN TIME) and 0.11 s late (no bonus);
##   KQ  no queue at the kitchen (critique-2 item 6): the decent script's lap-1 time through the kitchen
##       (the tour's `sectors` kitchen, s 86.5 to 128 since pass 3) at most 1.5 s over its lap-2 time in 80 %
##       of ETAT races; pass 3: the desk chicane (s 56.5 to 76.5) timed on its own, lap 1 at most 1.0 s over
##       lap 2 in 80 %, and alone the ace under decent under hold there, the held thumb with no wall;
##   RB  no rubber band: each bot's median with the player parked and with the ace racing within 2 %
##       (the slipstream and the items off, the hazards ON: they follow the leader's lap, critique-2 items 7
##       and 10).
##
## Two runs (critique-2 item 10). The quick one (tools/verify.sh, the default): B1, B2, B3, B10, BT, RB,
## C10, DG, B8 and B9 and two cells of B4 (gentle decent, ETAT decent) at 40 seeds, a cell failing only 10
## points outside its band (B9's cost B9_QUICK_SLACK s over its cap). The gate, `-- --full`: the four leagues at 100 seeds, every band of 2a failing on its edge, its
## table printed for the PR; run it whenever chair_sim.gd or chair_race.json changes. `-- --seeds=N`
## sets the seeds of either. Races run on the worker threads (each its own sim and brain streams, so the
## same seed gives the same race on any thread). The run time is printed.

const Sim := preload("res://scripts/chair_sim.gd")
const Match := preload("res://scripts/chair_match.gd")
const Floor38 := preload("res://scripts/chair3d/floor.gd")
const Race38 := preload("res://scripts/chair3d/race.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Fakes := preload("res://tools/fakes.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const Activities := preload("res://scripts/activities.gd")
const Hud := preload("res://scripts/hud.gd")
const Lang := preload("res://scripts/lang.gd")
const Main := preload("res://scripts/main.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Messages := preload("res://scripts/messages.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Art := preload("res://scripts/chair_art.gd")
const Kit := preload("res://scripts/pixel_kit.gd")
const Ghost := preload("res://scripts/chair_ghost.gd")
const QuestBook := preload("res://scripts/quest_book.gd")

## The held races (seed|league, the decent script on chair 0, run to the end): the md5 of digest(). OFF with
## items and hazards off, ON with them on. Re-recorded on purpose for track rev 2 (pass 3, 2026-12-03: the
## tour became Layout A, the desk chicane of Astra's track critique; every race on the tour moved with
## its path, pads, trays, hazards and bot lines; then the tour's `mistake_k` 0.7 and ETAT's and STAŻ's Aga
## `rhythm` +0.12, which move the ETAT race too). History: rev 1's were 2a's ETAT race off
## fe2a0c5aec5471781fb7e2d11da5122f and 2b's on 2f6f3d41387bb6ebf826265c843fc32c (7|etat),
## 00446b48266d6cddaa2721f390280344 (21|gentle), f966791d59c4cb0555b751607e7a38cf (404|zarzad). A view
## change must not move them; change them only with a change to the sim or its data, and say why here.
const DIGEST_2A := {"7|etat": "a61b2053b593923fa4f9c8e2c82657f1"}
const DIGEST_2B := {"7|etat": "7fb8b4ea94f745baa80ec60ce3a37fb4", "21|gentle": "3dab3161513d73456b6e1bc228a39754", "404|zarzad": "48e3e5b1bb96e7e411eba190951677a4"}
## B8 and B9 (13.2, as changed by critique-2 item 8 (a): 10 to 16 pickups, every chair a draw).
const B8_SHIFT := 10.0
const B8_LEAD2 := 55.0
const B8_HITS := 3
const B8_HITS_SHARE := 95.0
const B8_REPLY_COST := 0.8
const B8_PICKUPS := [10.0, 16.0]
const B9_TELL := 1.2
const B9_ACE := 0.5
const B9_CLUMSY := 2.5
## Pass 3: the quick run's 40 seeds fail B9's cost only this far over its cap (s a race), as B4 and B8 do:
## on rev 2 the ace's paired cost is +0.08 s over 100 seeds but +0.52 s over the first 40 (a few costly seeds),
## so the quick mean swings by about this much; `--full` keeps the cap on its edge.
const B9_QUICK_SLACK := 0.25
const SEEDS_QUICK := 40
const SEEDS_FULL := 100
const RECT_BUDGET := 300
## The quick run fails a B4 cell only this many points outside its band (critique-2 item 10).
const QUICK_SLACK := 10.0
const SCRIPTS := ["hold", "clumsy", "decent", "ace"]
## B4 (13.2 as moved in 13.6): per league and script, "win" and "pod" [lo, hi] in %, "back" the least %
## of races in fifth or sixth place.
const B4 := {
	"gentle": {"decent": {"win": [60, 85]}, "clumsy": {"win": [20, 45], "pod": [55, 100]},
			"hold": {"pod": [20, 50]}, "ace": {"win": [90, 100]}},
	"staz": {"decent": {"win": [45, 65]}, "clumsy": {"pod": [40, 65]}, "hold": {"pod": [0, 25]},
			"ace": {"win": [85, 100]}},
	"etat": {"decent": {"win": [20, 40], "pod": [55, 90]}, "clumsy": {"pod": [15, 35]}, "hold": {"back": 70},
			"ace": {"win": [85, 100]}},
	"zarzad": {"decent": {"win": [0, 10], "pod": [20, 40]}, "ace": {"win": [35, 55]}},
}
## B1 laps alone (s a lap, the 3-lap race over 3, median of B1_SEEDS) and the ace's lead over decent.
## Moved in 13.6: hold set again from its 6.4 m/s cruise (critique-2 item 4d), the rest 0.5 s later
## (critique-2 item 3's note: the bands leaned a second fast of the model).
const B1 := {"hold": [21.5, 23.5], "clumsy": [20.5, 22.5], "decent": [19.5, 21.5], "ace": [18.0, 20.0]}
const B1_ACE_LEAD := 1.2
const B1_SEEDS := 5
## B2: the ace alone with one skill taken away loses at least this (s a lap; the start: s a race).
const B2 := {"rhythm": 0.4, "centre": 0.4, "pads": 0.3, "start": 0.25, "kick_turn": 0.4}
## B3 (moved, 13.6; the slide is the brake, critique-2 item 5): the naive never-lift hand (points its nose,
## no hold on the slip) pays at least B3_CONTACTS wall contacts a lap and laps B3_ACE or more behind the
## ace; the slide-braker (never lifts, holds its slip) laps no more than B3_SLIDE s behind the lifting
## decent script; the wall-rider is sixth in 90 %. A contact is one episode since 2a's finish (chair_sim.gd
## CONTACT_GAP: a bounce off and back in one bend counts once), so the line is 1.0 a lap, not 13.2's 2.
const B3_CONTACTS := 1.0
const B3_SLIDE := 0.5
const B3_ACE := 0.3

var seeds := SEEDS_QUICK
var full := false
var only := PackedStringArray()
## `-- --leagues=a,b`: B4 runs only these leagues (a tuning aid; the gate runs all four).
var b4_leagues := PackedStringArray()
var _problems := 0
## The first problem, repeated on the last line: CI keeps only verify.sh's row, which shows that line.
var _first_problem := ""
var _warns: PackedStringArray = []
## Lap alone of each script (B1), and the table's rows for the doc.
var _solo := {}


func _fail(msg: String) -> void:
	_problems += 1
	if _first_problem.is_empty():
		_first_problem = msg
	print("chair_race: PROBLEM " + msg)


func _warn(msg: String) -> void:
	_warns.append(msg)


func _initialize() -> void:
	_go.call_deferred()


## Deferred: the root is in the tree only after _initialize (the views need a viewport).
func _go() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seeds="):
			seeds = maxi(10, int(a.get_slice("=", 1)))
		elif a == "--full":
			full = true
			seeds = SEEDS_FULL
		elif a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",")
		elif a.begins_with("--leagues="):
			b4_leagues = a.get_slice("=", 1).split(",")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seeds="):
			seeds = maxi(10, int(a.get_slice("=", 1)))
	var t0 := Time.get_ticks_msec()
	_warm()
	var times := PackedStringArray()
	for part: Array in [["C9", _c9], ["C2", _c2], ["BT", _bt], ["C1", _c1], ["C8", _c8], ["C7", _c7], ["C6", _c6],
			["C10", _c10], ["DG", _dg], ["B1", _b1], ["B2", _b2], ["B3", _b3], ["C4", _c4], ["B4", _b4], ["B8", _b8],
			["B9", _b9], ["RB", _rb], ["B6", _b6], ["C11", _c11], ["GP", _gp], ["C13", _c13], ["B10", _b10], ["RH", _rh], ["KQ", _kq],
			["K", _kit], ["C12", _c12], ["AH", _ah], ["SK", _sk], ["D11", _touch_suspend]]:
		if not only.is_empty() and not str(part[0]) in only:
			continue
		var t := Time.get_ticks_msec()
		(part[1] as Callable).call()
		times.append("%s %.1f" % [part[0], (Time.get_ticks_msec() - t) / 1000.0])
	print("chair_race: section times (s): " + ", ".join(times))
	print("chair_race: run time %.1f s (%s, %d seeds, %d worker threads)" % [(Time.get_ticks_msec() - t0) / 1000.0,
			"full" if full else "quick", seeds, OS.get_processor_count()])
	for w in _warns:
		print("chairrace: WARN " + w)
	if _problems == 0:
		print("chair_race: OK")
		quit(0)
	else:
		print("chair_race: %d problem(s), the first: %s" % [_problems, _first_problem])
		quit(1)


## The shared caches (the data, the tracks, every plan and cap a race here will ask for) built on the
## main thread before any worker reads them.
func _warm() -> void:
	Sim.table()
	for id in Sim.TRACKS:
		Sim.track(id)
	for lg in Sim.LEAGUES:
		for sc in ["hold", "clumsy", "decent", "ace", "nolift", "slider"]:
			Sim.new(1, {"league": lg, "player": Sim.script(sc)})
	Sim.new(1, {"player": _with(Sim.script("ace"), {"use": 0.0}), "chairs": 1})


## Reproduce a foreground return with the previous finger's release missing.
func _touch_suspend() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	root.add_child(viewport)
	var match_view := Match.new()
	viewport.add_child(match_view)
	match_view.sim = Sim.new(1)
	var steer: Rect2 = Match.zones(match_view._screen(), match_view.pt)["steer"]
	match_view._press(1, steer.get_center())
	if match_view._steer_finger != 1:
		_fail("D11 the first touch did not take chair steering")
	match_view.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	match_view.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	match_view._press(2, steer.get_center())
	if match_view._steer_finger != 2 or match_view._fingers.has(1):
		_fail("D11 the old finger still owned chair steering after resume without a release")
	match_view.start(1)
	for key: Key in [KEY_A, KEY_SPACE, KEY_E]:
		var down := InputEventKey.new()
		down.keycode = key
		down.pressed = true
		match_view._input(down)
	match_view._feed()
	if match_view.sim.in_steer[0] == 0.0 or not match_view.sim.in_kick[0] or not match_view.sim.in_item[0]:
		_fail("S4-6 fixture: the keys did not take steering, kick and item")
	match_view.leave()
	if match_view._key_l or match_view._key_kick or match_view._key_item:
		_fail("S4-6: closing a race kept keyboard controls held")
	match_view.start(1)
	match_view._feed()
	if match_view.sim.in_steer[0] != 0.0 or match_view.sim.in_kick[0] or match_view.sim.in_item[0]:
		_fail("S4-6: a new race inherited held controls")
	match_view.leave()
	viewport.free()


static func _with(b: Dictionary, more: Dictionary) -> Dictionary:
	var d := b.duplicate()
	d.merge(more, true)
	return d


# ---- the runner: races on the worker threads ----

## One race to the end (everyone in or the grace), with the player's place changes counted (B6).
static func _race(seed_value: int, opts: Dictionary) -> Dictionary:
	var o := opts.duplicate()
	o["to_end"] = true
	var s := Sim.new(seed_value, o)
	s.keep_events = false
	var changes := 0
	var last := -1
	var lead2 := -1
	var guard := int((s.race_cap + 20.0) * Sim.HZ)
	while s.phase != Sim.DONE and guard > 0:
		s.tick()
		guard -= 1
		if lead2 < 0:
			for i in s.n:
				if s.laps_done[i] >= 2 and not (i == 0 and s.parked):
					lead2 = i
					break
		if s.phase == Sim.RACE and not s.parked and s.finish_t[0] < 0.0 and s.ticks % 6 == 0:
			var p := s.place_of(0)
			if last > 0 and p != last:
				changes += 1
			last = p
	var r := s.result()
	r["changes"] = changes
	r["lead2"] = lead2
	r["tell_least"] = s.stats.get("tell_least", INF)
	return r


## Races of `jobs` ([seed, opts] each) on the worker threads, results in order.
func _many(jobs: Array) -> Array:
	var out: Array = []
	out.resize(jobs.size())
	var lock := Mutex.new()
	var one := func(k: int) -> void:
		var r := _race(int((jobs[k] as Array)[0]), (jobs[k] as Array)[1] as Dictionary)
		lock.lock()
		out[k] = r
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(one, jobs.size(), -1, true, "chair races")
	WorkerThreadPool.wait_for_group_task_completion(task)
	return out


## The player's finish margin to the nearest place either side (s), and the winner's lead.
static func _margins(r: Dictionary) -> Vector2:
	var fin: PackedFloat64Array = r["finish"]
	var me := fin[0]
	if me < 0.0:
		return Vector2(INF, INF)
	var near := INF
	var lead := INF
	for j in range(1, fin.size()):
		var t := fin[j] if fin[j] >= 0.0 else INF
		near = minf(near, absf(t - me))
		if t > me:
			lead = minf(lead, t - me)
	return Vector2(near, lead if int(r["place"]) == 1 else 0.0)


static func _median(x: Array) -> float:
	if x.is_empty():
		return INF
	var y := x.duplicate()
	y.sort()
	return float(y[y.size() / 2])


# ---- C9: the data ----

func _c9() -> void:
	var tab := Sim.table()
	if tab.is_empty():
		_fail("C9: chair_race.json does not load")
		return
	for k: String in (tab.get("ui", {}) as Dictionary):
		var p: Array = tab["ui"][k]
		if p.size() != 2 or str(p[0]).strip_edges() == "" or str(p[1]).strip_edges() == "":
			_fail("C9: ui '%s' is not a pair in both languages" % k)
			continue
		# PR 3a: every label draws in the 5x7 font (the lobby's, the slip's, the record's).
		for w in Sim.ui(k):
			for ch in str(w).to_upper().replace("%D", "").replace("%S", "").replace("\n", " "):
				if ch != " " and PixelFont.char_width(ch) == 0:
					_fail("C9: ui '%s' '%s': no glyph for '%s' in the 5x7 font" % [k, w, ch])
	for k in ["title", "place", "lap", "coffee", "go", "last_lap", "finish", "dev_button", "start_queued", "hint_kick",
			"hint_slide", "league_gentle", "league_staz", "league_etat", "league_zarzad"]:
		if not (tab.get("ui", {}) as Dictionary).has(k):
			_fail("C9: ui '%s' missing" % k)
	var bank: Array = tab.get("bank", [])
	if bank.size() != 2 or str(bank[0]) == "" or str(bank[1]) == "":
		_fail("C9: `bank` is not set")
		return
	var deny := _denylist()
	var words := PackedStringArray()
	_strings(tab, words)
	for w in words:
		var low := w.to_lower()
		for d in deny:
			var re := RegEx.create_from_string("(^|[^\\p{L}])" + _escape(d) + "($|[^\\p{L}])")
			if re.search(low) != null:
				_fail("C9: '%s' names '%s' (brand_denylist.json)" % [w, d])
	_c9_lines()
	var name := str(bank[1])
	for f in DirAccess.get_files_at("res://data"):
		if not f.ends_with(".json"):
			continue
		var text := FileAccess.get_file_as_string("res://data/" + f)
		var n := text.count(name)
		var allowed := 2 if f == "chair_race.json" else 0
		if n > allowed:
			_fail("C9: the bank's name is written %d time(s) in %s (only `bank` may hold it)" % [n, f])


## C9 on the words of PR 2c (chair-race.md 13.2 E, critique-2 item 21): every `chair_*` group of
## dialogue.json has both languages; the callout strip's groups (`chair_race`, `chair_grid`) two rows of
## STRIP_ROW characters at most; the crowd's and the passes' one row of 20; every character has a glyph in
## the 5x7 font (the result card's lines, wrapped, too); no token left unfilled (2c fills none); no
## brand_denylist.json entry. The tags the view asks for are there.
## C9's pixel widths (pass 3): the strip's row, a bubble, the card's text column (chair_match.gd `_draw_card`
## 270 px less its margins), a poster on a wall or a banner, a note on the core's 4 m partition, a corner name.
const STRIP_PX := 160
const BUBBLE_PX := 124
const CARD_TEXT_PX := 254.0
const POSTER_PX := 132
const NOTE_PX := 110


## Pass 3: the walls' words (chair_race.json ui `poster_*`, `sign_*`, `eotm`, `board_q4`, the corner names),
## measured in the 5x7 font in both languages: a poster's row at most POSTER_PX (4.4 m at the race's zoom),
## the two partition notes NOTE_PX (the 4 m partition beside the lift core, less its posts), a corner name
## one strip row; every key the dress names exists.
func _c9_signs() -> void:
	var ui: Dictionary = Sim.table().get("ui", {})
	var n := 0
	for key: String in ui:
		if not (key.begins_with("poster_") or key.begins_with("sign_") or key.begins_with("corner_") or key in ["eotm", "board_q4", "item_empty"]):
			continue
		for k in 2:
			for r in str((ui[key] as Array)[k]).split("\n"):
				n += 1
				var px := Kit.text_w(r)
				var most := NOTE_PX if key in ["sign_yoghurt", "sign_cake_fund"] else (STRIP_PX if key.begins_with("corner_") else POSTER_PX)
				if px + 6 > most:
					_fail("C9: ui `%s` row '%s' is %d px wide in the 5x7 font, %d at most" % [key, r, px + 6, most])
	for d: Array in (Sim.table()["tracks"]["tour"] as Dictionary).get("dress", []):
		for v in d:
			if v is String and (str(v).begins_with("poster_") or str(v).begins_with("sign_") or str(v) in ["eotm", "board_q4"] or str(v).begins_with("sala_")) and not ui.has(v):
				_fail("C9: the dress names ui `%s`, which is not there" % v)
	for c: Array in (Sim.table()["tracks"]["tour"] as Dictionary).get("corners", []):
		if not ui.has(str(c[1])):
			_fail("C9: the corner name `%s` is not in ui" % c[1])
	print("chair_race: C9 %d rows of wall words measured in the 5x7 font (posters %d px, notes %d, corner names %d)" % [n, POSTER_PX, NOTE_PX, STRIP_PX])


func _c9_lines() -> void:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	if not d is Dictionary:
		_fail("C9: dialogue.json does not load")
		return
	var deny := _denylist()
	var limits := {"chair_race": [2, Match.STRIP_ROW], "chair_grid": [2, Match.STRIP_ROW], "chair_crowd": [1, 20],
			"chair_pass": [1, 20], "chair_result": [9, 999], "chair_guard": [9, 999], "chair_pa": [2, Match.STRIP_ROW]}
	var n := 0
	for g: String in limits:
		var lines: Array = (d as Dictionary).get(g, [])
		if lines.is_empty():
			_fail("C9: dialogue.json has no `%s`" % g)
			continue
		var lim: Array = limits[g]
		for l: Array in lines:
			n += 1
			if l.size() < 2 or str(l[0]).strip_edges() == "" or str(l[1]).strip_edges() == "":
				_fail("C9: a `%s` line is not a pair in both languages: %s" % [g, l])
				continue
			for k in 2:
				var w := str(l[k])
				var rows := w.split("\n")
				if rows.size() > int(lim[0]):
					_fail("C9: `%s` '%s' has %d rows, %d at most" % [g, w, rows.size(), int(lim[0])])
				for r in rows:
					if r.length() > int(lim[1]):
						_fail("C9: `%s` row '%s' is %d characters, %d at most" % [g, r, r.length(), int(lim[1])])
				# Pass 3, measured in the 5x7 font, not guessed: a bubble and a rival's word in BUBBLE_PX, a
				# strip row in STRIP_PX, a result quip in three rows of the card.
				for r in rows:
					var px := Kit.text_w(r)
					if lim[1] == 20 and px > BUBBLE_PX:
						_fail("C9: `%s` '%s' is %d px wide, %d at most" % [g, r, px, BUBBLE_PX])
					if int(lim[1]) == Match.STRIP_ROW and px > STRIP_PX:
						_fail("C9: `%s` row '%s' is %d px wide, %d at most" % [g, r, px, STRIP_PX])
				if g == "chair_result" and Kit.wrap(w, int(CARD_TEXT_PX)).size() > 3:
					_fail("C9: the result quip '%s' wraps to %d rows on the card, 3 at most" % [w, Kit.wrap(w, int(CARD_TEXT_PX)).size()])
				if w.contains("{") or w.contains("}"):
					_fail("C9: `%s` '%s' has an unfilled token" % [g, w])
				for ch in w.to_upper().replace("\"", "”").replace("\n", " "):
					if ch != " " and PixelFont.char_width(ch) == 0:
						_fail("C9: `%s` '%s': no glyph for '%s' in the 5x7 font" % [g, w, ch])
				var low := w.to_lower()
				for dn in deny:
					var re := RegEx.create_from_string("(^|[^\\p{L}])" + _escape(dn) + "($|[^\\p{L}])")
					if re.search(low) != null:
						_fail("C9: `%s` '%s' names '%s' (brand_denylist.json)" % [g, w, dn])
	var tags := {"chair_race": ["lap2", "lap3", "cake", "lift", "paper", "reply_all", "notes", "ooo", "espresso", "soft", "wet_floor", "spin"],
			"chair_grid": ["olek", "bozena", "brajan", "aga", "marek", "false_start"], "chair_pass": ["olek", "bozena", "brajan", "aga", "marek"],
			"chair_result": ["p1", "p23", "p46", "dnf"],
			"chair_guard": ["hello", "door", "first", "broke", "spent", "league", "bye_won", "bye_lost"]}
	_c9_signs()
	for g: String in tags:
		var have := PackedStringArray()
		for l: Array in (d as Dictionary).get(g, []):
			if l.size() > 2 and l[2] is Dictionary:
				have.append(str((l[2] as Dictionary).get("only", "")))
		for t: String in tags[g]:
			if not t in have:
				_fail("C9: `%s` has no line for '%s'" % [g, t])
	print("chair_race: C9 %d chair_* lines in dialogue.json: both languages, rows, glyphs, the denylist" % n)


func _denylist() -> PackedStringArray:
	var out := PackedStringArray()
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	if d is Dictionary:
		for k in ["names", "rejected"]:
			for s: Variant in (d as Dictionary).get(k, []):
				out.append(str(s).to_lower())
	return out


func _escape(s: String) -> String:
	var out := ""
	for ch in s:
		out += ("\\" + ch) if ".^$*+?()[]{}|\\".contains(ch) else ch
	return out


func _strings(v: Variant, out: PackedStringArray) -> void:
	if v is String:
		out.append(v)
	elif v is Array:
		for x: Variant in v:
			_strings(x, out)
	elif v is Dictionary:
		for k: Variant in v:
			if str(k) != "_about":
				_strings(v[k], out)


# ---- C2: the tracks ----

func _c2() -> void:
	for id in Sim.TRACKS:
		var tr := Sim.track(id)
		if tr.is_empty():
			_fail("C2: no track %s" % id)
			continue
		var s := Sim.new(1, {"track": id})
		var len_ok: Vector2 = Vector2(125, 145) if id == "tour" else Vector2(38, 46)
		if float(tr["end_gap"]) > 0.05:
			_fail("C2: %s does not close (%.2f m)" % [id, float(tr["end_gap"])])
		if s.length < len_ok.x or s.length > len_ok.y:
			_fail("C2: %s is %.1f m long, want %.0f to %.0f" % [id, s.length, len_ok.x, len_ok.y])
		var rmin := INF
		var hwmin := INF
		for i in s.count:
			rmin = minf(rmin, s.radius_at(i))
			hwmin = minf(hwmin, s.hwx[i])
			if s.hwx[i] * absf(s.kx[i]) >= 0.95:
				_fail("C2: %s's inner wall folds at sample %d" % [id, i])
				break
		if rmin < 2.99:
			_fail("C2: %s has a radius of %.2f m" % [id, rmin])
		if hwmin < 1.5:
			_fail("C2: %s is %.2f m wide each side" % [id, hwmin])
		# The walls never cross: two parts of the track further apart along it than their widths
		# are at least their half-widths apart.
		var crossing := false
		var win := ceili(8.0 / s.ds)
		for i in range(0, s.count, 2):
			for j in range(i + win, s.count - win + i if i < win else s.count, 2):
				if s.cx[i].distance_to(s.cx[j]) < s.hwx[i] + s.hwx[j] + 0.1:
					_fail("C2: %s's walls meet near %s and %s" % [id, s.cx[i].round(), s.cx[j].round()])
					crossing = true
					break
			if crossing:
				break
		for i in s.n:
			if absf(s.lat[i]) + s.radius > s.hwx[s.idx[i]]:
				_fail("C2: %s's grid slot of chair %d is off the track" % [id, i])
		# Bends: runs of samples whose limit is under the top speed; their least radius.
		var bends: Array = []
		var tight := 0
		var in_bend := false
		var r_b := INF
		var run := 0.0
		var best_run := 0.0
		for k in s.count * 2:
			var i := k % s.count
			var lim := s.limit_speed(s.radius_at(i))
			var b := lim < s.top
			if b and not in_bend:
				in_bend = true
				r_b = INF
			if b:
				r_b = minf(r_b, s.radius_at(i))
				run = 0.0
			else:
				run += s.ds
				best_run = maxf(best_run, run)
				if in_bend:
					in_bend = false
					if k >= s.count:
						bends.append(r_b)
						if s.limit_speed(r_b) < 0.9 * s.top:
							tight += 1
			if k >= s.count * 2 - 1 and in_bend:
				bends.append(r_b)
		var radii := PackedStringArray()
		for r: float in bends:
			radii.append("%.2f" % r)
		print("chair_race: C2 %s: %.1f m, %d samples, half-width from %.2f m, least radius %.2f m (a bot's limit there %.2f of top); bends (least radius, m): %s; longest stretch with no bend %.0f m" % [
				id, s.length, s.count, hwmin, rmin, s.limit_speed(rmin) / s.top, ", ".join(radii), minf(best_run, s.length)])
		# Pass 3: the straight share (the path's straight legs over its length) and the wall envelope.
		var straight := 0.0
		for e: Array in (Sim.table()["tracks"][id] as Dictionary).get("path", []):
			if str(e[0]) == "s":
				straight += float(e[1])
		print("chair_race: C2 %s: straights %.2f m of %.2f (%.1f %%)" % [id, straight, s.length, straight * 100.0 / s.length])
		_envelope(id, s)
		if id == "tour":
			if tight < 3:
				_fail("C2: the tour has %d bends under 0.9 of top speed, want 3+" % tight)
			if best_run < 25.0:
				_fail("C2: the tour's longest stretch with no bend is %.0f m, want 25+" % best_run)


## C2's wall envelope (pass 3, Astra's track critique section 4): both walls of `id`, sampled every
## sample, stay inside the plate by ENV_PLATE m, never ENV_CORE m into the core (the core's partition may be
## the wall itself: the glass straight runs flush along it) and out of every dressed
## thing's footprint (chair_art.gd `footprint`: desks with their coworker's chair, plants, rugs, rooms,
## the kitchen) by ENV_DRESS m: the drawn room never stands in the lane a chair can ride.
const ENV_PLATE := 0.3
const ENV_CORE := 0.05
const ENV_DRESS := 0.1


func _envelope(id: String, s: Sim) -> void:
	var tr := Sim.track(id)
	var plate: PackedVector2Array = tr["plate"]
	var core: Rect2 = tr["core"]
	var dress: Array = (Sim.table()["tracks"][id] as Dictionary).get("dress", [])
	var feet: Array[Rect2] = []
	var names := PackedStringArray()
	for d: Array in dress:
		var f := Art.footprint(d)
		if f.size.x > 0.0:
			feet.append(f)
			names.append("%s at (%.1f, %.1f)" % [d[0], float(d[1]), float(d[2])])
	var bad := 0
	var least := INF
	for i in s.count:
		for side: float in [-1.0, 1.0]:
			var w := s.cx[i] + s.nx[i] * side * s.hwx[i]
			var inside := Geometry2D.is_point_in_polygon(w, plate)
			var to_edge := INF
			for k in plate.size():
				var q := Geometry2D.get_closest_point_to_segment(w, plate[k], plate[(k + 1) % plate.size()])
				to_edge = minf(to_edge, w.distance_to(q))
			if not inside or to_edge < ENV_PLATE:
				bad += 1
				if bad <= 3:
					_fail("C2: %s's wall at %s is %.2f m from the plate's edge (want %.1f inside)" % [id, w, to_edge if inside else -to_edge, ENV_PLATE])
			if core.size != Vector2.ZERO and core.grow(-ENV_CORE).has_point(w):
				bad += 1
				if bad <= 3:
					_fail("C2: %s's wall at %s runs into the core" % [id, w])
			for k in feet.size():
				var g := feet[k].grow(ENV_DRESS)
				if g.has_point(w):
					bad += 1
					if bad <= 6:
						_fail("C2: %s's wall at %s runs through the %s" % [id, w, names[k]])
				least = minf(least, _rect_dist(feet[k], w))
	print("chair_race: C2 %s: the wall envelope against the plate, the core and %d dressed things: %d samples out, the nearest thing %.2f m from a wall" % [
			id, feet.size(), bad, least])


static func _rect_dist(r: Rect2, p: Vector2) -> float:
	var dx := maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
	var dy := maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
	return sqrt(dx * dx + dy * dy)


# ---- C1: determinism ----

func _c1() -> void:
	for feel in Sim.FEELS:
		for seed_value in [3, 17, 401]:
			var a := Sim.new(seed_value, {"feel": feel})
			var b := Sim.new(seed_value, {"feel": feel})
			a.keep_events = false
			b.keep_events = false
			var t := 0
			while a.phase != Sim.DONE and t < 120 * 60:
				# A scripted thumb on chair 0: a weave and a tap every 27 ticks.
				for s: Sim in [a, b]:
					s.in_steer[0] = sin(t * 0.05)
					s.in_kick[0] = t % 27 < 3
				a.tick()
				b.tick()
				t += 1
				if hash(var_to_bytes([a.pos, a.vel, a.head, a.coffee])) != hash(var_to_bytes([b.pos, b.vel, b.head, b.coffee])):
					_fail("C1: %s seed %d parts at tick %d" % [feel, seed_value, t])
					break
			if a.digest() != b.digest():
				_fail("C1: %s seed %d ends differently" % [feel, seed_value])


# ---- C8: the start ----

func _start_case(press_at: float, release_at: float) -> Sim:
	var s := Sim.new(5, {"chairs": 1})
	while s.race_t < 1.5:
		var t := s.race_t + Sim.DT
		s.in_kick[0] = t >= press_at and t < release_at
		s.tick()
	return s


func _c8() -> void:
	var cases := [
		["perfect", -0.05, 0.3, false],
		["good", 0.15, 0.4, false],
		["late", 0.35, 0.6, false],
		["early", -1.0, -0.8, true],
		["held", -1.5, 9.0, false],
	]
	for c: Array in cases:
		var s := _start_case(float(c[1]), float(c[2]))
		if s.start_grade[0] != str(c[0]):
			_fail("C8: a press at %.2f s gave '%s', want '%s'" % [float(c[1]), s.start_grade[0], str(c[0])])
	var p := _start_case(-0.05, 0.3)
	var h := _start_case(-1.5, 9.0)
	var e := _start_case(-1.0, -0.8)
	if p.dist[0] <= h.dist[0] + 0.5:
		_fail("C8: the perfect start is not ahead of the held thumb at 1.5 s (%.2f against %.2f m)" % [p.dist[0], h.dist[0]])
	if e.dist[0] >= h.dist[0]:
		_fail("C8: TOO EARLY is not behind the held thumb at 1.5 s")


# ---- C7: walls ----

func _c7() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var bad := 0
	var wrong_spin := 0
	var spun := 0
	var hits := 0
	for feel in Sim.FEELS:
		for k in 5000:
			var s := Sim.new(k + 1, {"chairs": 1, "feel": feel, "rematch": true})
			s.keep_events = true
			while s.phase == Sim.GRID:
				s.tick()
			var i := rng.randi_range(0, s.count - 1)
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			var hw := s.hwx[i]
			s.idx[0] = i
			s.pos[0] = s.cx[i] + s.nx[i] * side * (hw - s.radius - rng.randf_range(0.0, 0.15))
			var ang := rng.randf_range(-PI, PI)
			var v := Vector2.from_angle(ang) * rng.randf_range(0.0, 12.0)
			s.vel[0] = v
			s.spd[0] = v.length()
			s.head[0] = ang
			s.events.clear()
			s.tick()
			var l := s._locate(0)
			if absf(l.x) + s.radius > l.y + 0.05:
				bad += 1
			for e: Dictionary in s.events:
				if str(e["name"]) == "wall":
					hits += 1
					var over := float(e["vn"]) > s.spin_normal
					if bool(e["spin"]) != over:
						wrong_spin += 1
					if bool(e["spin"]):
						spun += 1
						# Run the spin out: the nose within 15° of the track.
						while s.spin_t[0] > 0.0 and s.phase != Sim.DONE:
							s.tick()
						var off := absf(wrapf(s.head[0] - s.tangent(s.idx[0]).angle(), -PI, PI))
						if off > deg_to_rad(15.0):
							_fail("C7: %s: after a spin the nose is %.0f° off the track" % [feel, rad_to_deg(off)])
	if bad > 0:
		_fail("C7: %d of 10,000 chairs outside the walls after a tick" % bad)
	if wrong_spin > 0:
		_fail("C7: %d hits spun (or not) against the spin_normal rule" % wrong_spin)
	if spun == 0 or hits == spun:
		_fail("C7: %d hits, %d spins: the rule is not exercised" % [hits, spun])
	print("chair_race: C7 10,000 chairs at the walls: %d hits, %d spins, %d outside" % [hits, spun, bad])


# ---- C6: no input ----

func _c6() -> void:
	var s := Sim.new(9, {"chairs": 1})
	var out := false
	while s.phase != Sim.DONE:
		s.tick()
		var l := s._locate(0)
		if absf(l.x) + s.radius > l.y + 0.05:
			out = true
	if out:
		_fail("C6: a chair with no input left the walls")
	if s.race_t < s.race_cap - 0.01:
		_fail("C6: with no input the race ended at %.1f s, not the cap" % s.race_t)


# ---- C4: races of six to the end ----

func _c4() -> void:
	var still := 0
	var outside := 0
	var late := 0
	var nan := 0
	var n := 40
	for k in n:
		var s := Sim.new(2000 + k, {"player": Sim.script("decent"), "to_end": true})
		s.keep_events = false
		var mark := PackedFloat64Array()
		mark.resize(6)
		var mark_t := PackedFloat64Array()
		mark_t.resize(6)
		while s.phase != Sim.DONE:
			s.tick()
			if s.phase == Sim.GRID:
				continue
			for i in s.n:
				var p := s.pos[i]
				if is_nan(p.x) or is_nan(p.y):
					nan += 1
				if s.ticks % 6 == 0:
					var l := s._locate(i)
					if absf(l.x) + s.radius > l.y + 0.05:
						outside += 1
				if s.finish_t[i] < 0.0:
					if s.dist[i] > mark[i] + 0.5 or s.race_t - mark_t[i] < 0.001:
						mark[i] = s.dist[i]
						mark_t[i] = s.race_t
					elif s.race_t - mark_t[i] > 4.0:
						still += 1
						mark_t[i] = s.race_t
		for i in s.n:
			if s.finish_t[i] < 0.0 or s.finish_t[i] > 110.0:
				late += 1
	if still > 0:
		_fail("C4: a chair stood still 4 s, %d time(s)" % still)
	if outside > 0:
		_fail("C4: %d chair-ticks outside the walls" % outside)
	if late > 0:
		_fail("C4: %d chair(s) not in within 110 s" % late)
	if nan > 0:
		_fail("C4: NaN positions")


# ---- BT: the bend table, and each brain alone ----

func _bt() -> void:
	var s0 := Sim.new(1, {})
	var k := {"bend_acc": s0.bend_acc, "radius": s0.radius, "top": s0.top, "drag": s0.drag, "roll": s0.roll}
	var tr := Sim.track("tour")
	var bt: Array = tr["bends"]
	var ace_use := float(Sim.script("ace").get("use", s0.line_use))
	var plans: Array = [Sim.plan("tour", 0.0, k), Sim.plan("tour", s0.line_use, k), Sim.plan("tour", ace_use, k)]
	print("chair_race: BT the tour's %d bends (s from the line; the steered path's least radius and the planned limit: the centre line, use %.2f (the bots), use %.2f (the ace)):" % [
			bt.size(), s0.line_use, ace_use])
	for b in bt.size():
		var bb: Dictionary = bt[b]
		var row := PackedStringArray()
		for pl: Dictionary in plans:
			var st: Array = (pl["bends"] as Array)[b]
			var want := sqrt(s0.bend_acc * float(st[1]))
			if absf(float(st[2]) - want) > 0.05 * want:
				_fail("BT: bend %d's planned limit %.2f m/s is not sqrt(bend_acc x %.2f m) = %.2f" % [b, float(st[2]), float(st[1]), want])
			row.append("%.2f m %.2f m/s" % [float(st[1]), float(st[2])])
		print("chair_race:   %d  s %5.1f to %5.1f  %s%3.0f°  centre r %.2f  |  %s" % [b, fposmod(int(bb["s0"]) * s0.ds, s0.length),
				fposmod(int(bb["s1"]) * s0.ds, s0.length), "+" if float(bb["sign"]) > 0.0 else "-", float(bb["deg"]),
				float(bb["r"]), "  |  ".join(row)])
	print("chair_race: BT the plans' own laps at their caps: %.2f, %.2f, %.2f s" % [float(plans[0]["lap"]), float(plans[1]["lap"]),
			float(plans[2]["lap"])])
	# Each brain alone, three laps: no spin, the wall contacts within its mistakes.
	var rows: Array = []
	for sc in SCRIPTS:
		rows.append([sc, Sim.script(sc), "etat"])
	for lg in Sim.LEAGUES:
		for bb: Dictionary in Sim.table().get("bots", []):
			rows.append(["%s/%s" % [lg, bb["id"]], Sim._with_league(bb, (Sim.table()["leagues"] as Dictionary)[lg]), lg])
	var jobs: Array = []
	for row: Array in rows:
		for sd in 3:
			jobs.append([11 + sd, {"player": row[1], "chairs": 1, "league": row[2]}])
	var res := _many(jobs)
	var line := PackedStringArray()
	for ri in rows.size():
		var row: Array = rows[ri]
		var b: Dictionary = row[1]
		var budget := ceili(float(b.get("mistake", 0.0)) * bt.size() * 3) if not bool(b.get("hold", false)) else 3
		var contacts: Array = []
		var spins := 0
		for sd in 3:
			var r: Dictionary = res[ri * 3 + sd]
			contacts.append(int((r["touches"] as PackedInt32Array)[0]))
			spins += int((r["spins"] as PackedInt32Array)[0])
			if not bool(r["finished"]):
				_fail("BT: %s alone did not finish" % row[0])
		var med := int(_median(contacts))
		line.append("%s %d (%d)" % [row[0], med, budget])
		if spins > 0:
			_fail("BT: %s alone spun %d time(s) in 3 races" % [row[0], spins])
		if med > budget:
			_fail("BT: %s alone touches the walls %d times in 3 laps (median), its mistakes allow %d" % [row[0], med, budget])
	print("chair_race: BT alone, wall contacts in 3 laps (median of 3; budget): " + ", ".join(line))


# ---- B1: the laps alone ----

func _b1() -> void:
	var jobs: Array = []
	for sc in SCRIPTS:
		for sd in B1_SEEDS:
			jobs.append([1 + sd, {"player": Sim.script(sc), "chairs": 1}])
	for sc in ["ace", "decent", "hold"]:
		jobs.append([1, {"player": Sim.script(sc), "chairs": 1, "feel": "roll"}])
	var res := _many(jobs)
	var line := PackedStringArray()
	for si in SCRIPTS.size():
		var sc: String = SCRIPTS[si]
		var laps: Array = []
		var worst_walls := 0
		var spins := 0
		for sd in B1_SEEDS:
			var r: Dictionary = res[si * B1_SEEDS + sd]
			laps.append(float(r["time"]) / 3.0 if bool(r["finished"]) else INF)
			worst_walls = maxi(worst_walls, int((r["walls"] as PackedInt32Array)[0]))
			spins += int((r["spins"] as PackedInt32Array)[0])
		var per := _median(laps)
		_solo[sc] = per
		var band: Array = B1[sc]
		line.append("%s %.2f (%.1f to %.1f)" % [sc, per, float(band[0]), float(band[1])])
		if per < float(band[0]) or per > float(band[1]):
			_fail("B1: %s laps alone in %.2f s, band %.1f to %.1f" % [sc, per, float(band[0]), float(band[1])])
		if sc == "hold" and (worst_walls > 3 or spins > 0):
			_fail("B1: hold-only hits a wall %d times in 3 laps (one a lap at most) and spins %d" % [worst_walls, spins])
	print("chair_race: B1 laps alone, s (median of %d, the 3-lap race over 3): %s" % [B1_SEEDS, "; ".join(line)])
	var lead := float(_solo["decent"]) - float(_solo["ace"])
	if lead < B1_ACE_LEAD:
		_fail("B1: the ace laps only %.2f s under decent, want %.1f" % [lead, B1_ACE_LEAD])
	var roll := PackedStringArray()
	for k in 3:
		var r: Dictionary = res[SCRIPTS.size() * B1_SEEDS + k]
		roll.append("%s %s" % [["ace", "decent", "hold"][k], "%.2f" % (float(r["time"]) / 3.0) if bool(r["finished"]) else "no finish"])
	print("chair_race: B1 the roll feel (frozen, printed only): " + ", ".join(roll))


# ---- B2: the ace's skill budget ----

func _b2() -> void:
	var ace := Sim.script("ace")
	var cases := {
		"base": [ace, {}],
		"rhythm": [_with(ace, {"rhythm": 0.6}), {}],
		"centre": [_with(ace, {"use": 0.0}), {}],
		"pads": [ace, {"pad_boost": 0.0}],
		"start": [_with(ace, {"react": 0.3}), {}],
		"kick_turn": [_with(ace, {"kick_turn": false}), {"kick_turn": 0.0}],
	}
	var jobs: Array = []
	for key: String in cases:
		for sd in B1_SEEDS:
			jobs.append([1 + sd, {"player": (cases[key] as Array)[0], "chairs": 1, "tune": (cases[key] as Array)[1]}])
	var res := _many(jobs)
	var med := {}
	var ci := 0
	for key: String in cases:
		var t: Array = []
		for sd in B1_SEEDS:
			var r: Dictionary = res[ci * B1_SEEDS + sd]
			t.append(float(r["time"]) if bool(r["finished"]) else INF)
		med[key] = _median(t)
		ci += 1
	var line := PackedStringArray()
	for key: String in B2:
		var d := float(med[key]) - float(med["base"])
		if key != "start":
			d /= 3.0
		var unit := "s a race" if key == "start" else "s a lap"
		line.append("%s %+.2f %s (want %.2f+)" % [key, d, unit, float(B2[key])])
		if d < float(B2[key]):
			_fail("B2: the ace without '%s' loses only %.2f %s, want %.2f or more" % [key, d, unit, float(B2[key])])
	print("chair_race: B2 the ace alone, one skill taken away: " + "; ".join(line))


# ---- B3: never lifting, riding the wall ----

func _b3() -> void:
	var jobs: Array = []
	for sd in B1_SEEDS:
		jobs.append([1 + sd, {"player": Sim.script("nolift"), "chairs": 1}])
	for sd in B1_SEEDS:
		jobs.append([1 + sd, {"player": Sim.script("slider"), "chairs": 1}])
	jobs.append([1, {"player": Sim.script("wallrider"), "chairs": 1}])
	var n_r := mini(seeds, 40) if not full else seeds
	for k in n_r:
		jobs.append([600 + k, {"player": Sim.script("wallrider")}])
	var res := _many(jobs)
	var laps: Array = []
	var contacts: Array = []
	var slide: Array = []
	for sd in B1_SEEDS:
		var r: Dictionary = res[sd]
		laps.append(float(r["time"]) / 3.0 if bool(r["finished"]) else INF)
		contacts.append(int((r["touches"] as PackedInt32Array)[0]) / 3.0)
		var q: Dictionary = res[B1_SEEDS + sd]
		slide.append(float(q["time"]) / 3.0 if bool(q["finished"]) else INF)
	var nl := _median(laps)
	var nc := _median(contacts)
	var sl := _median(slide)
	var dec := float(_solo.get("decent", INF))
	var ace := float(_solo.get("ace", INF))
	print("chair_race: B3 never-lift, naive: %.2f s a lap, %.1f wall contacts a lap; the slide-braker %.2f; decent (lifts) %.2f, ace %.2f" % [
			nl, nc, sl, dec, ace])
	if nc < B3_CONTACTS:
		_fail("B3: the naive never-lift touches the walls %.1f times a lap, want %.1f or more" % [nc, B3_CONTACTS])
	if nl - ace < B3_ACE:
		_fail("B3: the naive never-lift is only %.2f s a lap slower than the ace, want %.1f or more" % [nl - ace, B3_ACE])
	if sl - dec > B3_SLIDE:
		_fail("B3: the slide-braker laps %.2f s behind the lifting decent script, want %.1f at most (critique-2 item 5)" % [sl - dec, B3_SLIDE])
	var at := 2 * B1_SEEDS
	var solo: Dictionary = res[at]
	var sixth := 0
	for k in n_r:
		if int((res[at + 1 + k] as Dictionary)["place"]) == 6:
			sixth += 1
	var hold_lap := float(_solo.get("hold", 0.0))
	print("chair_race: B3 the wall-rider alone %s, hold-only %.2f s a lap; sixth in %d of %d races" % [
			"%.2f s a lap" % (float(solo["time"]) / 3.0) if bool(solo["finished"]) else "no finish in the cap", hold_lap, sixth, n_r])
	if bool(solo["finished"]) and float(solo["time"]) / 3.0 <= hold_lap:
		_fail("B3: the wall-rider is not slower than hold-only")
	if sixth * 100 < 90 * n_r:
		_fail("B3: the wall-rider is sixth in %d of %d, want 90 %%" % [sixth, n_r])


# ---- B4 the table, B5 the bots alone, B7 close (and B6's place changes, B10's race length) ----

var _decent_etat := INF
## PR 2b: the ETAT races of B4 (items and hazards on) for B8, and decent's ETAT win share on minus off.
var _etat_races: Array = []
var _b8_shift := INF


func _b4() -> void:
	var leagues: Array = (Sim.LEAGUES if b4_leagues.is_empty() else Array(b4_leagues)) if full else ["gentle", "etat"]
	var slack := 0.0 if full else QUICK_SLACK
	print("chair_race: B4 the table, %d seeds a cell, the tour, the kick feel, items and hazards on%s" % [seeds,
			"" if full else " (quick: two cells fail %d points outside their band)" % int(QUICK_SLACK)])
	print("chair_race:   (win % off: the same seeds with the items off, the hazards on; paired, B8)")
	print("chair_race:   league  script    win %   podium %   5th-6th %   median s   place changes   margin s   win % off   podium % off")
	for lg: String in leagues:
		var scripts: Array = SCRIPTS if full else ["decent"]
		var jobs: Array = []
		for sc: String in scripts:
			for k in seeds:
				jobs.append([1000 + k, {"player": Sim.script(sc), "league": lg}])
		# The paired items-off runs: every cell in the full run, decent in ETAT in the quick one (B8).
		var off_scripts: Array = scripts if full else (["decent"] if lg == "etat" else [])
		for sc: String in off_scripts:
			for k in seeds:
				jobs.append([1000 + k, {"player": Sim.script(sc), "league": lg, "items": false}])
		var res := _many(jobs)
		var ace_med := INF
		for si in scripts.size():
			var sc: String = scripts[si]
			var wins := 0
			var pod := 0
			var back := 0
			var times: Array = []
			var changes: Array = []
			var leads: Array = []
			var close := 0
			for k in seeds:
				var r: Dictionary = res[si * seeds + k]
				var p := int(r["place"])
				wins += 1 if p == 1 else 0
				pod += 1 if p <= 3 else 0
				back += 1 if p >= 5 else 0
				if bool(r["finished"]):
					times.append(float(r["time"]))
				changes.append(int(r["changes"]))
				var mg := _margins(r)
				if p == 1 and mg.y < INF:
					leads.append(mg.y)
				if mg.x < 1.0:
					close += 1
				if lg == "etat":
					_etat_races.append(r)
			var w := wins * 100.0 / seeds
			var pd := pod * 100.0 / seeds
			var bk := back * 100.0 / seeds
			var med := _median(times)
			var off_w := "-"
			var off_p := "-"
			var oi := off_scripts.find(sc)
			if oi >= 0:
				var ow := 0
				var op := 0
				for k in seeds:
					var r: Dictionary = res[scripts.size() * seeds + oi * seeds + k]
					ow += 1 if int(r["place"]) == 1 else 0
					op += 1 if int(r["place"]) <= 3 else 0
				off_w = "%.0f" % (ow * 100.0 / seeds)
				off_p = "%.0f" % (op * 100.0 / seeds)
				if sc == "decent" and lg == "etat":
					_b8_shift = w - ow * 100.0 / seeds
			if sc == "ace":
				ace_med = med
			if sc == "decent" and lg == "etat":
				_decent_etat = med
			print("chair_race:   %-7s %-8s %5.0f %10.0f %11.0f %10.1f %15d %10s %11s %14s" % [lg, sc, w, pd, bk, med, int(_median(changes)),
					"%.2f" % _median(leads) if not leads.is_empty() else "-", off_w, off_p])
			var band: Dictionary = (B4.get(lg, {}) as Dictionary).get(sc, {})
			if band.has("win") and (w < float(band["win"][0]) - slack or w > float(band["win"][1]) + slack):
				_fail("B4: %s %s wins %.0f %%, band %d to %d" % [lg, sc, w, band["win"][0], band["win"][1]])
			if band.has("pod") and (pd < float(band["pod"][0]) - slack or pd > float(band["pod"][1]) + slack):
				_fail("B4: %s %s is on the podium %.0f %%, band %d to %d" % [lg, sc, pd, band["pod"][0], band["pod"][1]])
			if band.has("back") and bk < float(band["back"]) - slack:
				_fail("B4: %s %s is fifth or sixth %.0f %%, want %d+" % [lg, sc, bk, band["back"]])
			if not full:
				continue
			# B7 close, B6 the place changes.
			if lg == "gentle" and sc == "decent":
				var ml := _median(leads)
				# Moved in 13.6: 3.5 at most (B4 puts the gentle field at the clumsy hand's pace, 3.8 s
				# behind the decent one, so decent's wins there are by about 3 s).
				if leads.is_empty() or ml < 0.5 or ml > 3.5:
					_fail("B7: decent's median winning margin in gentle is %.2f s, want 0.5 to 3.5" % ml)
			if lg == "etat" and sc == "decent":
				if close * 100 < 40 * seeds:
					_fail("B7: %d of %d of decent's ETAT races end under 1.0 s from the next place, want 40 %%" % [close, seeds])
				if _median(changes) < 4:
					_fail("B6: decent's place changes %d times in the median ETAT race, want 4+" % int(_median(changes)))
		if full:
			_b5(lg, ace_med)


## B5: the bots alone in a league.
func _b5(lg: String, ace_med: float) -> void:
	var jobs: Array = []
	for k in seeds:
		jobs.append([3000 + k, {"parked": true, "league": lg}])
	var res := _many(jobs)
	var fin := {}
	var wins := {}
	var pods := {}
	var spins := {}
	for r: Dictionary in res:
		for i in range(1, 6):
			var id: String = r["ids"][i]
			if not fin.has(id):
				fin[id] = []
			(fin[id] as Array).append(float(r["finish"][i]) if float(r["finish"][i]) >= 0.0 else 999.0)
			wins[id] = int(wins.get(id, 0)) + (1 if int(r["places"][i]) == 1 else 0)
			pods[id] = int(pods.get(id, 0)) + (1 if int(r["places"][i]) <= 3 else 0)
			spins[id] = int(spins.get(id, 0)) + int((r["spins"] as PackedInt32Array)[i])
	var lo := INF
	var hi := -INF
	var tens := 0
	var line := PackedStringArray()
	for id: String in fin:
		var m := _median(fin[id])
		lo = minf(lo, m)
		hi = maxf(hi, m)
		var share := int(wins[id]) * 100.0 / seeds
		tens += 1 if share >= 10.0 else 0
		line.append("%s %.1f s, wins %.0f %%, podium %.0f %%" % [id, m, share, int(pods[id]) * 100.0 / seeds])
		if share > 50.0:
			_fail("B5: %s: %s wins %.0f %% of the bots' races, want 50 at most" % [lg, id, share])
	print("chair_race: B5 %s, the bots alone: %s; spread %.1f s" % [lg, "; ".join(line), hi - lo])
	if hi - lo < 5.0 or hi - lo > 9.0:
		_fail("B5: %s: the bots' medians spread %.1f s, want 5 to 9" % [lg, hi - lo])
	# Moved in 13.6: in gentle two (B4's hold podium there needs three bots at the held gear's pace).
	var want_tens := 2 if lg == "gentle" else 3
	if tens < want_tens:
		_fail("B5: %s: %d bots win 10 %% or more, want %d" % [lg, tens, want_tens])
	# Moved in 13.6: Bożena's podium share comes from the others' crashes, and the crashes come with
	# PR 2b's items and hazards; in 2a she must hold her line: never spun.
	if int(spins.get("bozena", 0)) > 0:
		_fail("B5: %s: Bożena spun %d time(s), want none" % [lg, int(spins.get("bozena", 0))])
	# Moved in 13.6: ZARZĄD is where the best bot meets the ace (B4 there wants the ace to win 35 to
	# 55 %), so the 1.5 s gap holds below it only.
	if lg != "zarzad" and lo - ace_med < 1.5:
		_fail("B5: %s: the best bot's median %.1f s is %.1f s behind the ace's %.1f, want 1.5+" % [lg, lo, lo - ace_med, ace_med])


# ---- B8: items fair ----

func _b8() -> void:
	# Bots alone in ETAT: the leader at the end of lap 2 wins; each bot's item and hazard hits.
	var jobs: Array = []
	for k in seeds:
		jobs.append([3000 + k, {"parked": true, "league": "etat"}])
	var res := _many(jobs)
	var held := 0
	var hz := {}
	var it := {}
	for r: Dictionary in res:
		var l2 := int(r["lead2"])
		if l2 > 0 and int((r["places"] as PackedInt32Array)[l2]) == 1:
			held += 1
		for i in range(1, 6):
			var id: String = r["ids"][i]
			hz[id] = int(hz.get(id, 0)) + int((r["hz_hits"] as PackedInt32Array)[i])
			it[id] = int(it.get(id, 0)) + int((r["item_hits"] as PackedInt32Array)[i])
	var lead2 := held * 100.0 / seeds
	var per := PackedStringArray()
	for id: String in hz:
		per.append("%s %.2f / %.2f" % [id, int(it[id]) / float(seeds), int(hz[id]) / float(seeds)])
	print("chair_race: B8 bots alone in ETAT (%d seeds): the leader at the end of lap 2 wins %.0f %% (want %.0f+); item hits / hazard hits a race: %s" % [
			seeds, lead2, B8_LEAD2, ", ".join(per)])
	if lead2 < B8_LEAD2:
		_fail("B8: the leader at the end of lap 2 wins %.0f %% of the bots' ETAT races, want %.0f+" % [lead2, B8_LEAD2])
	# B4's ETAT races: item hits a chair a race, pickups a race.
	var chair_races := 0
	var over := 0
	var pk: Array = []
	var most := 0
	for r: Dictionary in _etat_races:
		pk.append(int(r["pickups"]))
		for i in 6:
			var h := int((r["item_hits"] as PackedInt32Array)[i])
			chair_races += 1
			most = maxi(most, h)
			if h > B8_HITS:
				over += 1
	var within := 100.0 - over * 100.0 / maxf(chair_races, 1)
	var pmed := _median(pk)
	print("chair_race: B8 ETAT (%d races, items and hazards on): %d item hits a chair a race at most in %.1f %% of chair-races (want %.0f+, the most %d); pickups a race median %.0f (want %.0f to %.0f); decent's win share items on minus off %+.0f points (want within %.0f)" % [
			_etat_races.size(), B8_HITS, within, B8_HITS_SHARE, most, pmed, float(B8_PICKUPS[0]), float(B8_PICKUPS[1]), _b8_shift, B8_SHIFT])
	if within < B8_HITS_SHARE:
		_fail("B8: %d item hits a chair a race at most in only %.1f %% of chair-races, want %.0f" % [B8_HITS, within, B8_HITS_SHARE])
	if pmed < float(B8_PICKUPS[0]) or pmed > float(B8_PICKUPS[1]):
		_fail("B8: %.0f pickups in the median ETAT race, want %.0f to %.0f" % [pmed, float(B8_PICKUPS[0]), float(B8_PICKUPS[1])])
	# The quick run (40 seeds, a sigma of about 7 points on a paired share) fails only QUICK_SLACK further out.
	if _b8_shift == INF or absf(_b8_shift) > B8_SHIFT + (0.0 if full else QUICK_SLACK):
		_fail("B8: decent's ETAT win share moves %.0f points with the items off, want %.0f at most" % [_b8_shift, B8_SHIFT])
	# A Reply All's cost: the decent script alone, hit at ten moments of lap 2, against its race unhit.
	var base_t := _alone_with_hit(-1.0)
	var sum := 0.0
	var costs := PackedStringArray()
	for k in 10:
		var c := _alone_with_hit(24.0 + k * 1.3) - base_t
		sum += c
		costs.append("%.2f" % c)
	var mean := sum / 10.0
	print("chair_race: B8 a Reply All's cost (decent alone, ten moments of lap 2): mean %.2f s (want %.1f at most): %s" % [mean, B8_REPLY_COST, ", ".join(costs)])
	if mean > B8_REPLY_COST:
		_fail("B8: a Reply All costs %.2f s on the mean, want %.1f at most" % [mean, B8_REPLY_COST])


## The decent script alone (items and hazards off), a Reply All landing on it at `at` s (never when < 0):
## its finish time.
func _alone_with_hit(at: float) -> float:
	var s := Sim.new(1, {"player": Sim.script("decent"), "chairs": 1, "items": false, "hazards": false})
	s.keep_events = false
	var ra: Dictionary = (Sim.table()["items"] as Dictionary)["reply_all"]
	var done := false
	while s.phase != Sim.DONE:
		s.tick()
		if not done and at >= 0.0 and s.race_t >= at:
			done = true
			s._slow(0, float(ra["slow"]), float(ra["slow_s"]))
	return s.finish_t[0]


# ---- B9: hazards fair ----

func _b9() -> void:
	# The tells in the data: each moving hazard told at least B9_TELL s before it is on the floor.
	var hz: Dictionary = (Sim.table()["tracks"]["tour"] as Dictionary).get("hazards", {})
	for kind in ["paper", "lift"]:
		var tell := float((hz.get(kind, {}) as Dictionary).get("tell", 0.0))
		if tell < B9_TELL:
			_fail("B9: the %s's tell is %.1f s, want %.1f+" % [kind, tell, B9_TELL])
	# The hazards' cost, paired (items off both ways): the ace and clumsy in ETAT; and the least tell
	# before any chair met a moving hazard.
	var n := mini(seeds, 40) if not full else seeds
	var jobs: Array = []
	for sc in ["ace", "clumsy"]:
		for k in n:
			jobs.append([1000 + k, {"player": Sim.script(sc), "league": "etat", "items": false}])
			jobs.append([1000 + k, {"player": Sim.script(sc), "league": "etat", "items": false, "hazards": false}])
	var res := _many(jobs)
	var least := INF
	var line := PackedStringArray()
	for si in 2:
		var sc: String = ["ace", "clumsy"][si]
		var sum := 0.0
		var got := 0
		var hits := 0
		for k in n:
			var on: Dictionary = res[(si * n + k) * 2]
			var off: Dictionary = res[(si * n + k) * 2 + 1]
			least = minf(least, float(on["tell_least"]))
			hits += int((on["hz_hits"] as PackedInt32Array)[0])
			if bool(on["finished"]) and bool(off["finished"]):
				sum += float(on["time"]) - float(off["time"])
				got += 1
		var cost := sum / maxf(got, 1)
		var cap := B9_ACE if sc == "ace" else B9_CLUMSY
		line.append("%s %+.2f s a race (want %.1f at most), %.2f hazard hits a race" % [sc, cost, cap, hits / float(n)])
		if cost > cap + (0.0 if full else B9_QUICK_SLACK):
			_fail("B9: the hazards cost %s %.2f s a race on the mean, want %.1f at most" % [sc, cost, cap])
	print("chair_race: B9 the hazards' cost, paired, ETAT (%d seeds, items off): %s; the least tell before a chair met paper or the lift %s s (want %.1f+)" % [
			n, "; ".join(line), "%.2f" % least if least < INF else "-", B9_TELL])
	if least < B9_TELL:
		_fail("B9: a chair met a moving hazard %.2f s after its tell, want %.1f+" % [least, B9_TELL])


# ---- C10: items and hazards on synthetic states ----

## A race of `n_chairs` at `league` put on the track at GO, every chair on a straight before the trays.
func _set_at_go(league: String, n_chairs := 6) -> Sim:
	var s := Sim.new(1, {"league": league, "chairs": n_chairs, "player": Sim.script("decent")})
	s.keep_events = true
	while s.phase == Sim.GRID:
		s.tick()
	return s


func _c10() -> void:
	var tab := Sim.table()
	var it: Dictionary = tab.get("items", {})
	# The draws: each row's weights sum to 1; the league's items only.
	for row: Dictionary in it.get("draws", []):
		var sum := 0.0
		for k: String in (row["w"] as Dictionary):
			sum += float(row["w"][k])
			if not k in Sim.ITEMS:
				_fail("C10: a draw names '%s', not an item" % k)
		if absf(sum - 1.0) > 1e-6:
			_fail("C10: the draw for places %s sums to %.3f" % [row["places"], sum])
	for lg in Sim.LEAGUES:
		var s := _set_at_go(lg)
		var seen := {}
		for k in 400:
			for i in range(1, 6):
				var got := s.draw_item(i)
				seen[got] = true
				if got != "" and not s.item_open(got):
					_fail("C10: %s drew %s, not open in %s" % [s.ids[i], got, lg])
				if got == "reply_all" and s.ids[i] == "brajan":
					_fail("C10: Brajan drew Reply All")
		if lg in ["gentle", "staz"] and (seen.has("notes") or seen.has("ooo") or seen.has("reply_all")):
			_fail("C10: %s drew more than espresso" % lg)
		if lg == "zarzad" and not seen.has("reply_all"):
			_fail("C10: ZARZĄD never drew Reply All")
	# The player in front in STAŻ: its row has nothing open, so it draws the league's espresso.
	var g := _set_at_go("staz")
	g.dist[0] = 100.0
	if g.draw_item(0) != "espresso":
		_fail("C10: P1 in STAŻ drew '%s', want espresso (its row is empty there)" % g.draw_item(0))
	# Espresso: +boost at once, fading over `fade`.
	var e := _set_at_go("etat", 1)
	var row: Dictionary = it["espresso"]
	e.vel[0] = Vector2(6.0, 0.0)
	e.head[0] = 0.0
	e.item[0] = "espresso"
	e.use_item(0)
	if absf(e.boost_v[0] - float(row["boost"])) > 1e-6 or absf(e.boost_fall[0] - float(row["boost"]) / float(row["fade"])) > 1e-6:
		_fail("C10: the espresso gave %.2f m/s fading %.2f a second" % [e.boost_v[0], e.boost_fall[0]])
	# Out of Office: 4 s; a Reply All and a note do nothing in it; a shove costs nothing.
	var o := _set_at_go("zarzad", 3)
	o.item[1] = "ooo"
	o.use_item(1)
	if absf(o.shield_t[1] - float((it["ooo"] as Dictionary)["shield_s"])) > 1e-6:
		_fail("C10: Out of Office lasts %.2f s" % o.shield_t[1])
	if o._item_hit(1, "notes", 0.5, 1.0) or o.slow_t[1] > 0.0:
		_fail("C10: a note hit a chair in Out of Office")
	# The 3 s rule: a second item hit within `immune` s does nothing.
	if not o._item_hit(2, "notes", 0.5, 1.0) or o._item_hit(2, "reply_all", 0.6, 1.2):
		_fail("C10: the 3 s rule: a second hit landed (or the first did not)")
	if absf(o.slow_k[2] - 0.5) > 1e-6 or absf(o.slow_t[2] - 1.0) > 1e-6 or absf(o.item_immune[2] - float(it["immune"])) > 1e-6:
		_fail("C10: a note's slow is x%.2f for %.2f s, immune %.2f s" % [o.slow_k[2], o.slow_t[2], o.item_immune[2]])
	# Reply All: the two nearest ahead within reach, none in Out of Office, none hit twice; after the tell.
	var r := _set_at_go("zarzad")
	for i in 6:
		r.dist[i] = 10.0 + i * 3.0
		r.shield_t[i] = 0.0
	r.dist[0] = 0.0
	r.shield_t[2] = 4.0
	r.reply_hits[4] = 2
	var tg := r.reply_targets(0)
	if tg.size() != 2 or tg[0] != 1 or tg[1] != 3:
		_fail("C10: Reply All from the back picked %s, want [1, 3] (2 shielded, 4 hit twice, by distance)" % [tg])
	r.dist[1] = 25.0
	if r.reply_targets(0).has(1):
		_fail("C10: Reply All reached a chair 25 m ahead")
	# The patches: six at most, the owner's own for 2 s, the first other chair over one is slowed.
	var p := _set_at_go("etat", 2)
	for k in 8:
		p.item[0] = "notes"
		p.use_item(0)
	if p.patches.size() != int((it["notes"] as Dictionary)["max"]):
		_fail("C10: %d patches lie on the floor, want %d" % [p.patches.size(), int((it["notes"] as Dictionary)["max"])])
	p.patches.clear()
	p.patches.append({"pos": p.pos[0], "s": 0.0, "lat": 0.0, "owner": 0, "t": p.race_t})
	p._items_tick()
	if p.patches.size() != 1 or p.item_hits[0] != 0:
		_fail("C10: the owner's own patch hit it within 2 s")
	p.patches.clear()
	p.patches.append({"pos": p.pos[1], "s": 0.0, "lat": 0.0, "owner": 0, "t": p.race_t})
	p._items_tick()
	if not p.patches.is_empty() or p.item_hits[1] != 1:
		_fail("C10: a chair over another's patch was not slowed (or the patch stayed)")
	# The trays: one a lap, back after `respawn`.
	var t := _set_at_go("gentle", 2)
	t.race_t = 20.0
	t.dist[1] = 200.0
	t.dist[0] = t.tray_s
	t.lat[0] = 0.0
	t.laps_done[0] = 0
	t._items_tick()
	if t.item[0] != "espresso" or t.pickups != 1:
		_fail("C10: the chair over the trays took '%s' (P2 in gentle: espresso)" % t.item[0])
	var back := float((t.trays[1] as Array)[1])
	if absf(back - 20.0 - float(it["respawn"])) > 1e-6:
		_fail("C10: the tray is back at %.2f s, want %.2f" % [back, 20.0 + float(it["respawn"])])
	t.item[0] = ""
	t.race_t = 30.0
	t._items_tick()
	if t.item[0] != "":
		_fail("C10: a second tray in the same lap")
	# The hazards: the phase is the leader's lap; soft props stand again; the lobby one event at a time.
	var h := _set_at_go("etat")
	if not h.hazards_on or h.soft.is_empty() or h.cake_left != 3:
		_fail("C10: the tour's hazards did not load (soft %d, cake %d)" % [h.soft.size(), h.cake_left])
	else:
		(h.soft[0] as Dictionary)["down"] = true
		h.laps_done[3] = 1
		h._hazards_tick()
		if h.hz_lap != 2 or bool((h.soft[0] as Dictionary)["down"]) or h.lobby_q.size() + (0 if h.lobby_now.is_empty() else 1) != 2:
			_fail("C10: the leader's lap 2 (phase %d, the prop down %s, %d lobby events)" % [h.hz_lap, (h.soft[0] as Dictionary)["down"], h.lobby_q.size()])
		var last_off := -INF
		for q: Dictionary in h.lobby_q:
			if float(q["tell"]) < last_off:
				_fail("C10: two lift lobby events at once")
			last_off = float(q["off"])
		h.laps_done[3] = 2
		h._hazards_tick()
		if not h.fog:
			_fail("C10: no fog on the leader's lap 3")
		# The cake: three tiers, once a chair.
		var bb: Dictionary = h.bends[int((hz_of()["cake"] as Dictionary)["bend"])]
		for i in 5:
			h._cake(i, h._cake_at, float(bb["sign"]))
		h._cake(0, h._cake_at, float(bb["sign"]))
		if h.cake_left != 0 or h.hz_hits[4] != 0:
			_fail("C10: the cake: %d tiers left after five chairs, the fifth chair hit %d" % [h.cake_left, h.hz_hits[4]])
		# Pass 3: the cake's bend is the hairpin (150°+) and its apex's inner wall lies beside the cake
		# table of the dress (within the cake's reach), whatever its index in the bend table.
		var apex := (h.cx[h._cake_at] + h.nx[h._cake_at] * float(bb["sign"]) * h.hwx[h._cake_at]) as Vector2
		var table := Vector2.INF
		for d: Array in (Sim.table()["tracks"]["tour"] as Dictionary).get("dress", []):
			if str(d[0]) == "table":
				table = Vector2(float(d[1]), float(d[2]))
		var gap_m := apex.distance_to(table) - Art.footprint(["table", 0, 0]).size.x * 0.5
		print("chair_race: C10 the cake: bend %d (%+.0f°), its apex's inner wall %s, %.2f m from the table's edge" % [
				int((hz_of()["cake"] as Dictionary)["bend"]), float(bb["deg"]) * float(bb["sign"]), apex, gap_m])
		if float(bb["deg"]) < 150.0:
			_fail("C10: the cake's bend %d turns %.0f°, not the hairpin" % [int((hz_of()["cake"] as Dictionary)["bend"]), float(bb["deg"])])
		if gap_m > float((hz_of()["cake"] as Dictionary).get("reach", 2.0)):
			_fail("C10: the cake's apex is %.2f m from the cake table, over its reach" % gap_m)
	# The fog is never over the trays (critique-2 item 8).
	var fr: Array = (hz_of().get("fog", {}) as Dictionary).get("rect", [])
	var tr := Sim.track("tour")
	var k0 := posmod(roundi(float((Sim.table()["tracks"]["tour"]["trays"] as Dictionary)["s"]) / float(tr["ds"])), int(tr["count"]))
	var tray_at: Vector2 = (tr["cx"] as PackedVector2Array)[k0]
	if fr.size() == 4 and Rect2(float(fr[0]), float(fr[1]), float(fr[2]) - float(fr[0]), float(fr[3]) - float(fr[1])).grow(2.0).has_point(tray_at):
		_fail("C10: the fog lies over the tray row at %s" % tray_at)
	# The oval and the roll feel: no items, no hazards.
	var ov := Sim.new(1, {"track": "oval"})
	var rl := Sim.new(1, {"feel": "roll"})
	if ov.items_on or ov.hazards_on or rl.items_on or rl.hazards_on:
		_fail("C10: items or hazards on the oval or in the roll feel")
	print("chair_race: C10 items and hazards on synthetic states checked")


static func hz_of() -> Dictionary:
	return (Sim.table()["tracks"]["tour"] as Dictionary).get("hazards", {})


# ---- DG: the digests ----

func _dg() -> void:
	var line := PackedStringArray()
	for key: String in DIGEST_2B:
		var sd := int(key.get_slice("|", 0))
		var lg := key.get_slice("|", 1)
		for on in [false, true]:
			var s := Sim.new(sd, {"player": Sim.script("decent"), "league": lg, "to_end": true, "items": on, "hazards": on})
			s.keep_events = false
			while s.phase != Sim.DONE:
				s.tick()
			var d := s.digest().md5_text()
			if not on and DIGEST_2A.has(key):
				line.append("%s off %s" % [key, d])
				if str(DIGEST_2A[key]) != "" and d != str(DIGEST_2A[key]):
					_dg_miss("DG: %s with items and hazards off moved (%s, held %s)" % [key, d, DIGEST_2A[key]])
			if on:
				line.append("%s %s" % [key, d])
				if str(DIGEST_2B[key]) != "" and d != str(DIGEST_2B[key]):
					_dg_miss("DG: %s with items and hazards on moved (%s, held %s): the sim or its data changed" % [key, d, DIGEST_2B[key]])
	print("chair_race: DG the held races (track rev %d): %s" % [int(Sim.table().get("rev", 0)), ", ".join(line)])


## A digest is the race to the last bit of a float, so it holds only on the machine that took it: the
## CI runner's libm rounds sin and cos differently from the cloud box's (2026-12-03, #1306: all four
## digests moved on CI, every band passed). The gate (`--full`, run where the digests were taken)
## fails on a miss; the quick run in CI only warns.
func _dg_miss(msg: String) -> void:
	if full:
		_fail(msg)
	else:
		_warn(msg + " (a digest is per machine; the --full gate holds it)")


# ---- RB: no rubber band ----

func _rb() -> void:
	var n := mini(seeds, 40) if not full else seeds
	var off := {"tow_kick": 1.0, "tow_top": 0.0}
	var jobs: Array = []
	for k in n:
		jobs.append([3000 + k, {"parked": true, "tune": off, "items": false}])
		jobs.append([3000 + k, {"player": Sim.script("ace"), "tune": off, "items": false}])
	var res := _many(jobs)
	var alone := {}
	var with_ace := {}
	for k in n:
		var a: Dictionary = res[2 * k]
		var c: Dictionary = res[2 * k + 1]
		for i in range(1, 6):
			var id: String = a["ids"][i]
			if not alone.has(id):
				alone[id] = []
				with_ace[id] = []
			(alone[id] as Array).append(float(a["finish"][i]))
			(with_ace[id] as Array).append(float(c["finish"][i]))
	var line := PackedStringArray()
	for id: String in alone:
		var ma := _median(alone[id])
		var mc := _median(with_ace[id])
		line.append("%s %.1f / %.1f" % [id, ma, mc])
		if ma > 0.0 and mc > 0.0 and absf(mc - ma) / ma > 0.02:
			_fail("RB: %s's median is %.1f s alone and %.1f s with the ace racing (over 2 %%: a speed tied to the player?)" % [id, ma, mc])
	print("chair_race: RB each bot's median, the player parked / the ace racing (%d seeds, ETAT, no slipstream, no items, the hazards on): %s" % [n, ", ".join(line)])


# ---- B6: a race, not a queue ----

func _b6() -> void:
	if not full:
		return
	var passed := [0, 0]
	var n := seeds
	var lock := Mutex.new()
	var one := func(k: int) -> void:
		var s := Sim.new(4000 + k, {"player": Sim.script("decent"), "grid": ["olek", "bozena", "aga", "brajan", "marek"]})
		s.keep_events = false
		var b := s.ids.find("brajan")
		var got := [false, false]
		while s.phase != Sim.DONE and s.laps_done[0] < 2:
			s.tick()
			for lap in 2:
				if not got[lap] and s.laps_done[0] <= lap and s.dist[0] > s.dist[b]:
					got[lap] = true
		lock.lock()
		for lap in 2:
			passed[lap] += 1 if got[lap] else 0
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(one, n, -1, true, "chair pass")
	WorkerThreadPool.wait_for_group_task_completion(task)
	print("chair_race: B6 the decent script from behind Brajan passes him within a lap in %d of %d, within two in %d" % [passed[0], n, passed[1]])
	# 13.2's band, within one lap (13.6: met once a pass goes PASS_W wide and waits for a straight).
	if passed[0] * 100 < 80 * n:
		_fail("B6: the decent script passes Brajan within a lap in %d of %d, want 80 %%" % [passed[0], n])


# ---- RH: the rhythm pays on the stride ----

## Chair 0 alone, kicked straight ahead every `period` s (the kick step only: no track, no walls); its
## mean speed over the last 10 s of 20.
func _cadence(period: float) -> float:
	var s := Sim.new(1, {"chairs": 1})
	while s.phase == Sim.GRID:
		s.tick()
	s.head[0] = 0.0
	s.vel[0] = Vector2(s.roll, 0.0)
	s.spd[0] = s.roll
	s.stride_t[0] = s.stride
	var every := roundi(period * Sim.HZ)
	var sum := 0.0
	var n := 20 * Sim.HZ
	for k in n:
		s._kick_step(0, 0.0, k % every == 0, k % every == 0)
		if k >= n / 2:
			sum += s.spd[0]
	return sum / (n - n / 2)


func _rh() -> void:
	var s := Sim.new(1, {"chairs": 1})
	var on := _cadence(s.stride)
	var early := _cadence(s.stride - 0.09)
	var late := _cadence(s.stride + 0.11)
	print("chair_race: RH taps alone on a straight: on the stride %.2f m/s, 0.09 s early %.2f, 0.11 s late %.2f (on the stride 0.3+ over both)" % [
			on, early, late])
	if on - early < 0.3 or on - late < 0.3:
		_fail("RH: taps on the stride hold %.2f m/s, 0.09 s early %.2f, 0.11 s late %.2f: the stride does not pay 0.3 more" % [on, early, late])


# ---- KQ: no queue at the kitchen (and, pass 3, none at the desks) ----

## KQ's sectors (pass 3, Astra's track critique section 4): the tour's `sectors` (s from the line, m): the
## kitchen from the approach to the exit, the desk chicane timed on its own.
static func _sector(id: String) -> Vector2:
	var sc: Array = ((Sim.table()["tracks"]["tour"] as Dictionary).get("sectors", {}) as Dictionary).get(id, [0.0, 0.0])
	return Vector2(float(sc[0]), float(sc[1]))


## One chair's time through sector `sec` on laps 1 and 2 (s; INF where it never got through).
static func _sector_times(s: Sim, sec: Vector2, t_in: Array, t_out: Array) -> void:
	var lap := s.laps_done[0]
	if lap > 1:
		return
	var u := s.dist[0] - lap * s.length
	if u >= sec.x and t_in[lap] == INF:
		t_in[lap] = s.race_t
	if u >= sec.y and t_out[lap] == INF:
		t_out[lap] = s.race_t


func _kq() -> void:
	var n := mini(seeds, 40) if not full else seeds
	var kit := _sector("kitchen")
	var desks := _sector("desks")
	var tk: Array = []
	tk.resize(n)
	var td: Array = []
	td.resize(n)
	var one := func(k: int) -> void:
		var s := Sim.new(5000 + k, {"player": Sim.script("decent"), "league": "etat"})
		s.keep_events = false
		var ki := [INF, INF]
		var ko := [INF, INF]
		var di := [INF, INF]
		var do_ := [INF, INF]
		while s.phase != Sim.DONE and s.laps_done[0] < 2:
			s.tick()
			if s.phase != Sim.RACE:
				continue
			_sector_times(s, kit, ki, ko)
			_sector_times(s, desks, di, do_)
		tk[k] = (ko[0] - ki[0]) - (ko[1] - ki[1])
		td[k] = (do_[0] - di[0]) - (do_[1] - di[1])
	var task := WorkerThreadPool.add_group_task(one, n, -1, true, "chair kitchen")
	WorkerThreadPool.wait_for_group_task_completion(task)
	var ok := 0
	var ok_d := 0
	for k in n:
		ok += 1 if float(tk[k]) <= 1.5 else 0
		ok_d += 1 if float(td[k]) <= 1.0 else 0
	print("chair_race: KQ the decent script's lap-1 kitchen (s %.1f to %.1f) against lap 2 (ETAT, %d seeds): median %+.2f s, at most 1.5 s over in %d" % [
			kit.x, kit.y, n, _median(tk), ok])
	print("chair_race: KQ the desk chicane (s %.1f to %.1f), lap 1 against lap 2: median %+.2f s, at most 1.0 s over in %d" % [desks.x, desks.y, _median(td), ok_d])
	if ok * 100 < 80 * n:
		_fail("KQ: the decent script's lap-1 kitchen is 1.5 s over its lap 2 in %d of %d races, want 80 %% within" % [n - ok, n])
	if ok_d * 100 < 80 * n:
		_fail("KQ: the decent script's lap-1 desk chicane is 1.0 s over its lap 2 in %d of %d races, want 80 %% within" % [n - ok_d, n])
	# The desk sector alone, each script (lap 2, median of 5 solo races): the chicane rewards the hand
	# (ace under decent under hold), and the held thumb gets through it without a wall.
	var line := PackedStringArray()
	var at := {}
	for sc in SCRIPTS:
		var ts: Array = []
		var walls := 0
		for sd in 5:
			var s := Sim.new(1 + sd, {"player": Sim.script(sc), "chairs": 1})
			s.keep_events = false
			var di := [INF, INF]
			var do_ := [INF, INF]
			var w0 := 0
			while s.phase != Sim.DONE and s.laps_done[0] < 2:
				s.tick()
				if s.phase != Sim.RACE:
					continue
				var u := s.dist[0] - s.laps_done[0] * s.length
				if s.laps_done[0] == 1 and u >= desks.x and di[1] == INF:
					w0 = s.walls[0]
				_sector_times(s, desks, di, do_)
				if s.laps_done[0] == 1 and u >= desks.y and do_[1] != INF and w0 >= 0:
					walls += s.walls[0] - w0
					w0 = -1
			ts.append(float(do_[1]) - float(di[1]))
		at[sc] = _median(ts)
		line.append("%s %.2f s (%d walls)" % [sc, float(at[sc]), walls])
		if sc == "hold" and walls > 0:
			_fail("KQ: the held thumb hit a wall %d times in the desk chicane (5 solo laps)" % walls)
	print("chair_race: KQ the desk chicane alone, lap 2 (median of 5): " + ", ".join(line))
	if not (float(at["ace"]) < float(at["decent"]) and float(at["decent"]) < float(at["hold"])):
		_fail("KQ: the desk chicane does not reward the hand (ace %.2f, decent %.2f, hold %.2f s)" % [at["ace"], at["decent"], at["hold"]])


# ---- B10: the length ----

func _b10() -> void:
	# PR 2c: AGAIN arms ARM_S s after the card (critique-2 item 13), the soonest a thumb can start the next.
	var again := Match.RESULT_AFTER + Match.ARM_S + 3.0 * float((Sim.table()["tune"] as Dictionary).get("count_rematch", 0.5))
	print("chair_race: B10 decent's median ETAT race %.1f s (58 to 66); AGAIN to GO %.1f s (5 at most)" % [_decent_etat, again])
	if _decent_etat < 58.0 or _decent_etat > 66.0:
		_fail("B10: decent's median ETAT race is %.1f s, want 58 to 66" % _decent_etat)
	if again > 5.0:
		_fail("B10: AGAIN to GO takes %.1f s, want 5 at most" % again)


# ---- C11: the view ----

func _c11() -> void:
	for c: Array in [[Vector2(2532, 1170), 3.0], [Vector2(2048, 1536), 2.0]]:
		var size: Vector2 = c[0]
		var p := float(c[1])
		var z := Match.zones(size, p)
		var safe := _safe(size)
		var names: Array = z.keys()
		for k: String in names:
			var r: Rect2 = z[k]
			if r.size.x < 44.0 * p - 0.01 or r.size.y < 44.0 * p - 0.01:
				_fail("C11: at %s the %s zone is %.0f x %.0f pt, under 44" % [size, k, r.size.x / p, r.size.y / p])
			if not safe.grow(0.5).encloses(r):
				_fail("C11: at %s the %s zone leaves the safe area: %s" % [size, k, r])
		for i in names.size():
			for j in range(i + 1, names.size()):
				# The item disc is carved out of KICK on purpose (a press there without an item kicks).
				if [names[i], names[j]].has("item") and [names[i], names[j]].has("kick"):
					if not (z["kick"] as Rect2).encloses(z["item"]):
						_fail("C11: at %s the item disc is not inside KICK's zone" % size)
					continue
				if (z[names[i]] as Rect2).grow(-0.5).intersects((z[names[j]] as Rect2).grow(-0.5)):
					_fail("C11: at %s the %s and %s zones overlap" % [size, names[i], names[j]])
		# Critique-2 item 9: the disc on the KICK thumb's arc, clear of its shadow.
		var rest := Match.item_rest(size, p)
		var dc := (z["item"] as Rect2).get_center()
		var reach := dc.distance_to(rest) / p
		var shadow: Rect2 = Match.thumb_shadows(size, p)[1]
		print("chair_race: C11 at %s the item disc's centre is %.0f pt from the KICK thumb's rest (100 at most)" % [size, reach])
		if reach > 100.0:
			_fail("C11: at %s the item disc is %.0f pt from the KICK thumb's rest, want 100 at most" % [size, reach])
		if shadow.grow(-0.5).intersects(z["item"]):
			_fail("C11: at %s the item disc lies in the KICK thumb's shadow" % size)
	var old := root.size
	root.size = Vector2i(2532, 1170)
	# PR 2c: the words on (the strip, the crowd's bubble, the passes count in the budget).
	var talk := Dialogue.new()
	root.add_child(talk)
	# Audit #1328: the art sheets (~10 MiB decoded) load when a race starts and go when it closes, so the
	# city never holds them (chair_art.gd `sheets_in`/`sheets_out`).
	if Art.sheets_loaded():
		_fail("C11: the chair race's art sheets are loaded before any race started")
	for track in Sim.TRACKS:
		var v := Match.new()
		root.add_child(v)
		v.track = track
		v.talk = talk
		v.auto = "decent"
		var top := 0
		var top_at := ""
		var card := 0
		v.start(21)
		var got := [0]
		v.finished.connect(func(_r: Dictionary) -> void: got[0] += 1)
		v.auto = ""
		var frames := 0
		while v.inside and frames < 9000:
			# The thumbs' first seconds: the hints and no auto driver.
			if frames == 300:
				v.sim.brain[0] = Sim.script("decent")
			v._process(1.0 / 60.0)
			frames += 1
			if v.inside and v.sim.phase == Sim.DONE and v._done_t >= Match.RESULT_AFTER:
				# The card: drawn once, then the viewport holds it (no rects a frame).
				card = maxi(card, v.count_rects())
				if frames % 5 == 0 and not v.frozen:
					_fail("C11: the card is still redrawn every frame on the %s" % track)
			elif v.inside and frames % 5 == 0:
				var r := v.count_rects()
				if r > top:
					top = r
					top_at = "the grid" if v.sim.phase == Sim.GRID else "the race at %.1f s" % v.sim.race_t
			if v.sim != null and v.sim.phase == Sim.DONE and v._done_t > 1.0:
				break
		if v.sim == null or v.sim.phase != Sim.DONE or got[0] != 1:
			_fail("C11: the %s race did not reach its card (finished %d)" % [track, got[0]])
		if top > RECT_BUDGET:
			_fail("C11: %d rects in one frame on the %s (%s), the budget is %d" % [top, track, top_at, RECT_BUDGET])
		if v.W != 467 or v.WW != 844:
			_fail("C11: the canvases are %d (HUD) and %d (world) wide at 2532x1170, want 467 and 844" % [v.W, v.WW])
		print("chair_race: C11 the %s: at most %d rects a frame (%s); the card %d rects once" % [track, top, top_at, card])
		# Critique-2 item 13: AGAIN waits for every finger to lift and ARM_S s; a thumb still tapping
		# KICK at the finish does not start the next race.
		var sim_was := v.sim
		v._fingers[5] = "kick"
		var ac := v._to_screen(v._again_rect.get_center())
		v._press(6, ac)
		for f in 90:
			v._process(1.0 / 60.0)
		v._press(7, ac)
		if v.sim != sim_was or v._armed:
			_fail("C11: AGAIN started or armed under a finger still down (critique-2 item 13)")
		v._release(5)
		v._release(6)
		v._release(7)
		v._process(1.0 / 60.0)
		if not v._armed:
			_fail("C11: AGAIN did not arm once every finger lifted after %.1f s" % Match.ARM_S)
		# AGAIN from the card: a new race at the short countdown.
		v._press(8, ac)
		if v.sim == sim_was:
			_fail("C11: an armed AGAIN did not start the rematch")
		if v.sim == null or v.sim.phase != Sim.GRID or absf(v.sim.count_step - v.sim.count_rematch) > 1e-6:
			_fail("C11: AGAIN did not start a rematch")
		v.leave()
		if v.inside or v.is_processing():
			_fail("C11: the ✕ did not close the view")
		if Art.sheets_loaded() or v._layer != null or v._bake_vp != null:
			_fail("C11: the ✕ left the race's art sheets or viewports resident (audit #1328)")
		v.queue_free()
	talk.queue_free()
	root.size = old


## GP, the card's gap measured (critique-2 item 14): after the player's finish the race runs on
## (chair_match.gd `run_on`) and `card_gap` reads the next chair's real finish; within 0.2 s of the gap the
## same race run to its end gives, in 95 % of ETAT races (the decent script). Printed: the largest miss and
## how many winners' runners-up were not in after the run-on.
func _gp() -> void:
	_run_on_result()
	var n := 0
	var good := 0
	var worst := 0.0
	var late := 0
	var most := Match.card_num("run_on", 3.0)
	# The quick run: 20 races (about 12 s on four threads); the full run all the seeds.
	var count := seeds if full else mini(seeds, 20)
	var out: Array = []
	out.resize(count)
	var lock := Mutex.new()
	var one := func(k: int) -> void:
		var r := _gp_one(k + 1, most)
		lock.lock()
		out[k] = r
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(one, count, -1, true, "chair gaps")
	WorkerThreadPool.wait_for_group_task_completion(task)
	for r: Array in out:
		if r.is_empty():
			continue
		n += 1
		if not bool(r[2]):
			late += 1
		var err := absf(float(r[1]) - float(r[0]))
		worst = maxf(worst, err)
		if err <= 0.2:
			good += 1
	var share := good * 100.0 / maxf(n, 1)
	print("chair_race: GP the card's gap within 0.2 s of the race run to its end in %.0f %% of %d (95 wanted); largest miss %.2f s; %d winners' runners-up not in after %.1f s" % [share, n, worst, late, most])
	if n == 0 or share < 95.0:
		_fail("GP: the card's gap is within 0.2 s in %.0f %% of %d races, want 95" % [share, n])


## Silent run-on still delivers the terminal result when the last chair finishes or grace expires.
func _run_on_result() -> void:
	for grace in [false, true]:
		var view := Match.new()
		var results: Array[Dictionary] = []
		view.finished.connect(func(r: Dictionary) -> void: results.append(r))
		var s := Sim.new(1, {"chairs": 3, "items": false, "hazards": false, "to_end": true})
		view.sim = s
		s.phase = Sim.RACE
		s.race_t = 30.0
		s.finished_n = 2
		s.finish_t[1] = 29.0
		s.place[1] = 1
		s.finish_t[0] = s.race_t
		s.place[0] = 2
		s.end_at = s.race_t + (Sim.DT if grace else s.finish_grace)
		if not grace:
			s.idx[2] = 0
			s.pos[2] = s.cx[0]
			s.dist[2] = s.length * s.laps - s.ds * 0.5
			s.laps_done[2] = s.laps - 1
		Match.run_on(s, 3.0)
		view._drain()
		if s.phase != Sim.DONE or (s.finish_t[2] < 0.0) != grace:
			_fail("S2-6 fixture: the race did not end by %s" % ("grace expiry" if grace else "the final chair"))
		if results.size() != 1 or not bool(results[0].get("finished", false)) or int(results[0].get("place", 0)) != 2:
			_fail("S2-6: run-on missed the player's finish or delivered it twice (grace %s)" % grace)
		view.free()


## One GP race: [the true gap, the card's gap, whether the card's was measured]; [] when there is no truth
## (the player or the next chair did not finish).
static func _gp_one(sd: int, most: float) -> Array:
	var o := {"player": Sim.script("decent"), "league": "etat", "to_end": true}
	var ref := Sim.new(sd, o)
	ref.keep_events = false
	while ref.phase != Sim.DONE:
		ref.tick()
	var s := Sim.new(sd, o)
	s.keep_events = false
	while s.phase != Sim.DONE and s.finish_t[0] < 0.0:
		s.tick()
	if s.finish_t[0] < 0.0:
		return []
	Match.run_on(s, most)
	var g := Match.card_gap(s)
	var me := ref.place[0]
	for j in range(1, ref.n):
		if me > 1 and ref.place[j] == me - 1:
			return [ref.finish_t[0] - ref.finish_t[j], g[0], g[2]]
		if me == 1 and ref.place[j] == 2 and ref.finish_t[j] >= 0.0:
			return [ref.finish_t[j] - ref.finish_t[0], g[0], g[2]]
	return []


func _safe(size: Vector2) -> Rect2:
	return preload("res://scripts/screen_points.gd").measure(size)["safe"]


# ---- C13: the camera ----

func _c13() -> void:
	for c: Array in [[Vector2(2532, 1170), 3.0], [Vector2(2048, 1536), 2.0]]:
		var size: Vector2 = c[0]
		var p := float(c[1])
		var view := Match.view_m(size, Match.ZOOM_DEFAULT)
		var shadows := Match.shadows_m(size, p, Match.ZOOM_DEFAULT)
		for track in Sim.TRACKS:
			var s := Sim.new(1, {"player": Sim.script("decent"), "chairs": 1, "track": track})
			s.keep_events = false
			var box := Match.plate_box(track)
			var cam := s.pos[0]
			var ticks := 0
			var good := 0
			var under := 0
			var signed := 0
			var sign := Match.sign_m(track)
			var band := view.y * Match.BAND / Match.H
			while s.phase != Sim.DONE:
				s.tick()
				cam = Match.cam(cam, s.pos[0], s.vel[0], Sim.DT, box, view, shadows, Match.sign_m(track))
				if s.phase == Sim.GRID or s.spd[0] < 1.0:
					continue
				ticks += 1
				if Match.look_ahead(cam, s.pos[0], s.vel[0], view) >= 1.3:
					good += 1
				var tl := cam - view * 0.5
				# The sign's panel under the HUD's band (pass 2: printed; the numeral must not cover it).
				if sign.size.x > 0.0 and sign.intersects(Rect2(tl, Vector2(view.x, band))):
					signed += 1
				for q: Vector2 in [s.pos[0], s.pos[0] + s.vel[0]]:
					var at := q - tl
					for r in shadows:
						if r.has_point(at):
							under += 1
			var share := good * 100.0 / maxf(ticks, 1)
			print("chair_race: C13 %s at %s: look-ahead 1.3 s+ on %.0f %% of ticks; %d ticks with the chair or its next second under a thumb; the sign under the band on %.1f %%" % [track, size, share, under, signed * 100.0 / maxf(ticks, 1)])
			if under > 0:
				_fail("C13: on the %s at %s the chair or its point 1 s ahead sat under a thumb %d tick(s)" % [track, size, under])
			# B10: the tour's look-ahead fails under 95 %; the oval's is printed only.
			if share < 95.0 and track == "tour":
				_fail("B10/C13: on the tour at %s the look-ahead is 1.3 s+ on %.0f %% of ticks (want 95)" % [size, share])


# ---- K: the activity on the kit ----

## Play and close a race through the kit, including the real world gate and HUD cooldowns.
func _kit() -> void:
	var o := ChairRace.parse("gp:bot:seed:7:feel:roll:steer:point:track:oval:zoom:50:league:staz:items:0:hazards:0")
	if not (bool(o.get("go")) and bool(o.get("bot")) and int(o.get("seed")) == 7 and o.get("feel") == "roll"
			and o.get("steer") == "point" and o.get("track") == "oval" and float(o.get("zoom")) == Match.ZOOM_MAX and o.get("league") == "staz"
			and o.get("items") == false and o.get("hazards") == false):
		_fail("K: --chairs parse gave %s" % o)
	if not ChairRace.parse("").is_empty() or not ChairRace.parse("0").is_empty():
		_fail("K: an empty or 0 flag should start nothing")
	# The DEV page's ladder: gentle until a win, STAŻ until a podium, ETAT until a win; never down.
	for c: Array in [["gentle", 2, true, "gentle"], ["gentle", 1, true, "staz"], ["gentle", 1, false, "gentle"],
			["staz", 3, true, "etat"], ["staz", 4, true, "staz"], ["etat", 2, true, "etat"], ["etat", 1, true, "zarzad"],
			["zarzad", 6, true, "zarzad"]]:
		var got := ChairRace.next_league(str(c[0]), int(c[1]), bool(c[2]))
		if got != str(c[3]):
			_fail("K: after P%d in %s the ladder gives %s, want %s" % [int(c[1]), c[0], got, c[3]])
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var world := Node3D.new()
	vp.add_child(world)
	var hud := Hud.new()
	var wallet := Fakes.Wallet.new()
	var map := Fakes.FlatMap.new()
	var car := Main.Car.new()
	for node: Node in [hud, wallet, map, car]:
		world.add_child(node)
	var drawn := [true]
	var in_air := [false]
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "gp:bot:seed:5", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.map = map
	ctx.world = world
	ctx.city_drawn = func(on: bool) -> void: drawn[0] = on
	ctx.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, in_air[0]]
	ctx.hour = func() -> float: return 12.0
	var a := ChairRace.new()
	if not a.install(ctx):
		_fail("K: install refused a plain flag")
		return
	a._car_body = car
	world.add_child(a)
	a.setup(world)
	a.set_process(false)
	if a.race_view != null or a.lobby != null:
		_fail("K: the race or the lobby is made with the game: their code belongs to the first visit (TD-55)")
	var main := Main.new()
	main.hud = hud
	main.car = car
	main._started = true
	main.moments = Main.CameraShots.new()
	var director: Activities = main.activities
	main._wire_activity_start_gates()
	director.finished = hud.messages.finished
	director.add(a)
	# PT-72: a real blocker can expire a DEV request, and a press from the air is refused.
	main.moments.state = Main.CameraShots.OPEN
	a._ask_in()
	a._idle_tick(21.0)
	main.moments.state = Main.CameraShots.IDLE
	a._idle_tick(0.1)
	if not a.idle():
		_fail("PT-72: a stale request started after 20 seconds")
	in_air[0] = true
	main.flying = true
	if a.start_blocker.call() != "in the air or in water":
		_fail("PT-72: the shared player-start gate must refuse an airborne chair-race request")
	a._ask_in()
	in_air[0] = false
	main.flying = false
	a._idle_tick(0.1)
	if not a.idle():
		_fail("PT-72: an airborne request started after landing")
	hud.messages.tick(60.0, Messages.FREE)
	hud.show_card("Card", "", PackedStringArray(["OK"]), Color.WHITE)
	hud.visible = false
	a._ask_in()
	hud.visible = true
	a._idle_tick(0.1)
	hud._relayout()
	var words := Sim.ui("start_queued")
	if not a.idle() or a.start_blocker.call() != "a card or a rescue call is up" or not hud._toast_box.is_visible_in_tree() \
			or hud._toast.text != Lang.pick(str(words[0]), str(words[1])):
		_fail("PT-72: the blocked DEV press did not wait and show its queue toast when the HUD returned")
	hud.hide_card()
	main.moments.state = Main.CameraShots.OPEN
	hud.messages.tick(19.0, Messages.FREE)
	a._idle_tick(19.0)
	if not a.idle() or a.start_blocker.call() != "loading, camera moment or chase" or hud.messages.spaced() or director.may_start(a):
		_fail("PT-72: the queued start crossed the camera gate or the card cooldown was missing")
	main.moments.state = Main.CameraShots.IDLE
	a._idle_tick(0.1)
	if not a.inside() or hud.visible or car.process_mode != Node.PROCESS_MODE_DISABLED or drawn[0]:
		_fail("K: inside: the HUD, the car's process or the city's 3D still on")
	if a.race_view.get_parent() != hud.get_parent():
		_fail("K: the race view is not beside the HUD (the city's SubViewport stops drawing while it plays)")
	var frames := 0
	while a.phase == a.Phase.RUN and frames < 9000:
		a.race_view._process(1.0 / 60.0)
		frames += 1
	if a.phase != a.Phase.IDLE or not hud.visible or car.process_mode != Node.PROCESS_MODE_INHERIT or not drawn[0]:
		_fail("K: after the race: phase %d, HUD %s, the city %s" % [a.phase, hud.visible, drawn[0]])
	if not hud.messages.quiet() or director.may_start(a):
		_fail("PT-72: finishing did not hold the automatic offers")
	a._ask_in()
	if not a.inside():
		_fail("PT-72: the DEV press waited for the finish cooldown")
	a.finish()
	main.moments.state = Main.CameraShots.OPEN
	a._flag_start_pending = true  # the flag's timer has elapsed
	a._idle_tick(0.1)
	if not a.idle():
		_fail("PT-72: the flag started during the opening")
	main.moments.state = Main.CameraShots.IDLE
	a._idle_tick(0.1)
	if not a.inside():
		_fail("PT-72: the due flag did not start after the camera released control")
	a.finish()
	main.moments.free()
	main.free()
	ctx.flags = {"chairs_flag": "0", "chairs_log": false, "solo_site": "", "autopilot": false}
	var b := ChairRace.new()
	if b.install(ctx):
		_fail("K: --chairs=0 should keep it out")
	b.free()
	print("chair_race: PT-72 card spacing, finish quiet, DEV queue, flag camera hold, expiry and air refusal checked")
	print("chair_race: K the activity: in, a race of %d frames to its card, out" % frames)
	a.free()  # its pill listener would answer the visit's GO IN too
	_visit(world, hud, car)
	_failed_chair_charges(world)
	_fund38(world, hud, car)
	vp.queue_free()


# ---- C12 and K's visit: the staff door (PR 3a, chair-race.md 13.9) ----

func _failed_chair_charges(world: Node3D) -> void:
	var v := ChairRace.new()
	v.phase = ChairRace.Phase.RUN
	v._visit = true
	v.clock = func() -> float: return 12.0
	v.lobby = preload("res://scripts/chair_lobby.gd").new()
	world.add_child(v.lobby)
	var shop := Fakes.ShopWrite.new("chair45", 100)
	v.wallet = shop.wallet
	v._floor_no = 45
	v.lobby.screen = v.lobby.Screen.LOBBY
	shop.block()
	v._on_race_pressed("staz")
	if not shop.failed() or shop.wallet.zl != 100 or v._fund_paid or v._fund_due != 0 or v.lobby.screen != v.lobby.Screen.LOBBY:
		_fail("failed Floor 45 coffee fund: no money, receipt or lift")
	shop.unblock()
	v._on_race_pressed("staz")
	if not v._fund_paid or v.lobby.screen != v.lobby.Screen.LIFT or not shop.committed(100 - v._fund(), -v._fund()):
		_fail("Floor 45 coffee fund retry: one debit and the lift")
	shop.close()

	shop = Fakes.ShopWrite.new("chair38", 100)
	v.wallet = shop.wallet
	v._floor_no = 38
	v._fund_paid = false
	v._fund_due = 0
	var floor := Floor38.new()
	v.floor3d = floor
	floor.mode = "cup"
	shop.block()
	v._on_started(false)
	if not shop.failed() or shop.wallet.zl != 100 or v._fund_paid or v._fund_due != 0 or v._race_open \
			or ChairRace.slots_used(shop.wallet, ChairRace.today()) != 0:
		_fail("failed Floor 38 coffee fund: no money, receipt, race or slot")
	shop.unblock()
	v._on_started(false)
	if not v._fund_paid or not v._race_open or not shop.committed(100 - v._fund(), -v._fund()) \
			or (shop.receipt.get_value("keep", "chair_paid", 0) != 1):
		_fail("Floor 38 coffee fund retry: the price and slot land in one write")
	v._race_open = false  # The first Cup has ended and left another paid slot available.
	shop.changes.clear()
	shop.block()
	v._on_started(true)
	if not shop.failed() or v._race_open or ChairRace.slots_used(shop.wallet, ChairRace.today()) != 1:
		_fail("failed Floor 38 rematch: no race or extra slot after the fund was paid")
	shop.unblock()
	v._on_started(true)
	if not v._race_open or not shop.committed(100 - v._fund(), 0, false) or shop.receipt.get_value("keep", "chair_paid", 0) != 2:
		_fail("Floor 38 rematch retry: takes only the next slot and charges no fund")
	shop.close()

	shop = Fakes.ShopWrite.new("procurement", 100)
	v.wallet = shop.wallet
	floor.prefs = {"chair3d_balance": 3000}
	shop.wallet.keep.merge(floor.prefs)
	floor.buy_chair = v._floor38_buy
	shop.block()
	floor.equip(0, 3, 0, 2500)
	if not shop.failed() or shop.wallet.keep.chair3d_balance != 3000 or shop.wallet.keep.has("chair3d_setup") \
			or floor.prefs.chair3d_balance != 3000 or floor.prefs.has("chair3d_setup") or floor.chair == 3:
		_fail("failed Procurement write: the credits, ownership and fitted chair stay put")
	shop.unblock()
	floor.equip(0, 3, 0, 2500)
	if not shop.committed(100, 0, false) or floor.chair != 3 \
			or shop.receipt.get_value("keep", "chair3d_balance", -1) != 500 \
			or not 3 in shop.receipt.get_value("keep", "chair3d_setup", {}).get("owned", []):
		_fail("Procurement retry: the credits and fitted chair land in one write")
	shop.close()
	floor.free()
	v.lobby.free()
	v.free()


## Floor 38's coffee fund (review R19-G3): the lift to 38 takes nothing; a Time Trial, an Appeal or a test
## drive starts unpaid; the visit's first Cup pays the fund once, a second Cup nothing more.
func _fund38(world: Node3D, hud: Node, car: Node3D) -> void:
	var wallet := SettlementWallet.new()
	wallet.zl = 100
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "lobby:seed:11", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.world = world
	ctx.dialogue = Dialogue.new()
	world.add_child(ctx.dialogue)
	ctx.city_drawn = func(_on: bool) -> void: pass
	ctx.vehicle = func() -> Array: return [Vector3(ChairRace.RING.x + 3.0, 0.0, ChairRace.RING.y), 0.0, false]
	ctx.hour = func() -> float: return 12.0
	var v := ChairRace.new()
	if not v.install(ctx):
		_fail("R19-G3: install refused --chairs=lobby")
		return
	v._car_body = car
	world.add_child(v)
	v.setup(world)
	v.set_process(false)
	v._door_tick(1.0)
	hud.context_pressed.emit(ChairRace.PILL)
	# The floor itself, unbuilt and out of the tree (its art never warms: the fund is the host's alone).
	v.floor3d = Floor38.new()
	v._three_d = true
	v._on_floor_pressed(38, "staz")
	for mode: String in ["trial", "appeal", "test"]:
		v.floor3d.mode = mode
		v._on_started(false)
	if wallet.zl != 100 or ChairRace.slots_used(wallet, ChairRace.today()) != 0:
		_fail("Floor 38 charged for the lift or a solo mode")
	_cup_settlement(v, wallet)
	v.floor3d.free()
	v.free()
	wallet.free()
	ctx.dialogue.queue_free()


func _cup_settlement(visit: ChairRace, wallet: SettlementWallet) -> void:
	var floor: Floor38 = visit.floor3d
	floor.mode = "cup"
	var archive := [{"name": "Colleague", "lap": 19000, "chair": 1}]
	wallet.keep["chair3d_laps"] = archive
	wallet.best["chair_gp_lap_floor38_r2"] = 19.0
	wallet.best["chair_gp_floor38_r2"] = 59.0
	floor.prefs = Floor38.clean_prefs(wallet.keep)
	floor.finished.connect(visit._on_finished)
	visit.run_story = ChairRace.STORY_ID
	var chapter := "qdone_" + ChairRace.STORY_ID
	visit.story_finished = func(id: String) -> void:
		wallet.intro["qdone_" + id] = 1
		wallet.save()
	var levels := ["specialist", "intern", "director", "intern", "specialist", "director", "specialist", "specialist"]
	var paid := [250, 60, 60, 0, 0, 0, 0, 0]
	for i in levels.size():
		var level: String = levels[i]
		var duel := i in [3, 4, 5]
		var board_key := Floor38.cup_board_key(level, duel)
		var keys := Floor38.cup_record_keys(board_key)
		var before := wallet.zl
		var respect := wallet.respect
		visit._on_started(i > 0)
		wallet.writes.clear()
		var race := Race38.new({"rules": "v2", "level": level, "duel": duel,
			"chair": 1 if i == 6 else 2, "kit": 1})
		floor.race = race
		floor.phase = Floor38.Phase.RACE
		var me := race.player()
		me.rank = 1
		me.laps.assign([20.000 if i != 7 else 19.999, 21.0, 22.0])
		me.finish = me.laps[0] + 43.0
		me.stats["bonus"] = 15
		floor._finished()
		visit._on_finished(floor.result)  # a duplicate must not book another settlement or write
		var slip := floor.slip
		var keep := wallet.keep
		var rows: Array = keep.get("chair3d_laps_v2", {}).get(board_key, [])
		if wallet.writes.size() != 1 or wallet.zl - before != paid[i] or slip.get("total") != paid[i] \
				or wallet.respect - respect != (50 if i == 0 else (10 if i < 3 else 0)) \
				or slip.get("spent") != (i >= 3) or int(keep.get("chair3d_balance", 0)) != (i + 1) * 15 \
				or floor.prefs.get("chair3d_balance") != keep.get("chair3d_balance") \
				or ChairRace.slots_used(wallet, ChairRace.today()) != mini(i + 1, 3):
			_fail("Cup %d %s: settlement diverged between wallet, booked slot and slip %s" % [i, board_key, slip])
		if rows.size() != 1 or rows[0].chair != 2 or rows[0].lap != roundi(me.laps[0] * 1000.0) \
				or roundi(wallet.best_time(keys[0]) * 1000.0) != roundi(me.laps[0] * 1000.0) \
				or roundi(wallet.best_time(keys[1]) * 1000.0) != roundi(me.finish * 1000.0) \
				or floor.result.get("try_director") != (i == 0):
			_fail("Cup %s: wrong board row, record, or first Specialist hint" % board_key)
		if wallet.writes.size() == 1:
			var snap := wallet.writes[0]
			if snap.get_value("keep", "chair3d_laps_v2", {}) != keep.get("chair3d_laps_v2") \
					or snap.get_value("keep", "chair3d_wins_v2", {}) != keep.get("chair3d_wins_v2") \
					or snap.get_value("keep", "chair3d_balance", 0) != (i + 1) * 15 \
					or snap.get_value("intro", chapter, 0) != 1 \
					or snap.get_value("wallet", "zl", 0) != wallet.zl \
					or snap.get_value("wallet", "respect", 0) != wallet.respect \
					or snap.get_value("best", keys[0], 0.0) != wallet.best_time(keys[0]):
				_fail("Cup %s: one snapshot must contain the pay, chapter, board and records" % board_key)
		if i == 6 and slip.get("record", "") != "":
			_fail("equal Cup times produced a record")
		if i == 7 and not str(slip.get("record", "")).replace(",", ".").contains("0.001"):
			_fail("the slip omitted the 1 ms Cup improvement")
	if wallet.keep.get("chair3d_wins_v2") != {"intern": 2, "specialist": 4, "director": 2} \
			or wallet.keep.get("chair3d_laps") != archive or wallet.best_time("chair_gp_lap_floor38_r2") != 19.0 \
			or wallet.best_time("chair_gp_floor38_r2") != 59.0:
		_fail("Cup settlement changed the archive or counted the wrong wins")
	var before := wallet.zl
	visit._floor_no = 45
	visit._on_started(false)
	visit._on_finished({"finished": true, "place": 1, "time": 60.0, "best_lap": 19.0, "track": "tour"})
	if wallet.zl != before or not visit.race_view.slip.get("spent", false) \
			or wallet.best_time(ChairRace.record_keys("tour")[0]) != 19.0:
		_fail("a 2D race after the 3D visit did not share the spent day and keep its own records")
	print("chair_race: Floor 38 settled all six Cup boards, then Floor 45 shared the spent day")


## C12, the pay table (critique-2 item 18): the day's three paid slots, the first slot's double whatever
## its place, a quit or a finish off the podium 0, a spent day 0, a league's first win once.
func _c12() -> void:
	var t: Dictionary = Sim.table().get("pay", {})
	var cases := [
		# place, finished, slot, league first -> base, bonus, league, respect
		[1, true, 0, false, 60, 60, 0, 10], [2, true, 0, false, 30, 30, 0, 5], [3, true, 0, false, 10, 10, 0, 0],
		[1, true, 1, false, 60, 0, 0, 10], [2, true, 2, false, 30, 0, 0, 5], [4, true, 0, false, 0, 0, 0, 0],
		[6, true, 1, false, 0, 0, 0, 0], [1, false, 0, false, 0, 0, 0, 0], [1, true, -1, false, 0, 0, 0, 0],
		[1, true, 3, false, 0, 0, 0, 0], [1, true, -1, true, 0, 0, 150, 40], [1, true, 0, true, 60, 60, 150, 50],
		[2, true, 0, true, 30, 30, 0, 5], [1, false, 1, true, 0, 0, 0, 0]]
	for c: Array in cases:
		var got := ChairRace.pay_of(int(c[0]), bool(c[1]), int(c[2]), bool(c[3]))
		var want := {"base": int(c[4]), "bonus": int(c[5]), "league": int(c[6]), "respect": int(c[7])}
		if got != want:
			_fail("C12: P%d %s slot %d league first %s pays %s, want %s" % [int(c[0]), "finished" if c[1] else "quit", int(c[2]), c[3], got, want])
	var best_day := 0
	for slot in int(t.get("slots", 3)):
		var p := ChairRace.pay_of(1, true, slot, false)
		best_day += int(p["base"]) + int(p["bonus"])
	best_day -= int(t.get("fund", 20))
	print("chair_race: C12 the pay: a perfect day %d zł after the coffee fund (pong pays 80 to 150 zł a win), a league's first win +%d zł" % [
			best_day, int(t.get("league_first_zl", 0))])
	if best_day > 240:
		_fail("C12: a perfect day pays %d zł, more than 240" % best_day)
	# The ladder of the save: STAŻ open at first, the gentle profile until the first win.
	var w := Fakes.Wallet.new()
	if ChairRace.top_league(w) != "staz" or ChairRace.open_leagues(w) != PackedStringArray(["staz"]) or ChairRace.race_league("staz", w) != "gentle":
		_fail("C12: a new save's leagues: %s, %s" % [ChairRace.open_leagues(w), ChairRace.race_league("staz", w)])
	w.keep["chair_wins"] = 1
	w.keep["chair_league"] = "etat"
	if ChairRace.open_leagues(w) != PackedStringArray(["staz", "etat"]) or ChairRace.race_league("staz", w) != "staz":
		_fail("C12: after a win and ETAT: %s, %s" % [ChairRace.open_leagues(w), ChairRace.race_league("staz", w)])
	var keys := ChairRace.record_keys("tour")
	var rev := int(Sim.table().get("rev", 0))
	if rev < 1 or keys != ["chair_gp_lap_tour_r%d" % rev, "chair_gp_tour_r%d" % rev]:
		_fail("C12: the record keys %s do not carry the tune's rev %d" % [keys, rev])
	w.free()


## Plays the visit's race to its card (the decent script drives).
func _to_card(v: Node) -> int:
	var m: Match = v.get("race_view")
	var frames := 0
	while frames < 9000 and m.inside and not (m.sim != null and m.sim.phase == Sim.DONE and m.frozen):
		m._process(1.0 / 60.0)
		frames += 1
	return frames


## K's visit: the door's pill, the lobby, the coffee fund once, the lift, a paid race to its slip,
## three rematches (the fourth at 0 zł, the budget spent), a ✕ that uses a slot and pays nothing, the
## records under the tune's rev, the goodbye and everything back; a broke visit on the firm.
func _visit(world: Node3D, hud: Node, car: Node3D) -> void:
	var wallet := Fakes.Wallet.new()
	world.add_child(wallet)
	wallet.money = 100
	wallet.best["chair_gp_tour_r0"] = 1.0  # another rev's record: never read
	var drawn := [true]
	var at := [Vector3(ChairRace.RING.x, 0.0, ChairRace.RING.y)]
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "lobby:bot:seed:11", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.world = world
	ctx.dialogue = Dialogue.new()
	world.add_child(ctx.dialogue)
	ctx.city_drawn = func(on: bool) -> void: drawn[0] = on
	ctx.vehicle = func() -> Array: return [at[0], 0.0, false]
	ctx.hour = func() -> float: return 12.0  # PR 3b: by day (after 21:00 the floor is empty: `_after_visit`)
	var v := ChairRace.new()
	if not v.install(ctx):
		_fail("K visit: install refused --chairs=lobby")
		return
	v._car_body = car
	world.add_child(v)
	v.setup(world)
	v.set_process(false)
	v.start_blocker = func() -> String: return ""
	hud.visible = true
	# The door: driven into, its card; after a no, the pill at the ring, stopped; nothing 20 m away.
	at[0] = Vector3(ChairRace.RING.x + 20.0, 0.0, ChairRace.RING.y)
	v._door_tick(1.0)
	if hud.pill_shown(ChairRace.PILL):
		_fail("K visit: the pill shows 20 m from the ring")
	at[0] = Vector3(ChairRace.RING.x + 3.0, 0.0, ChairRace.RING.y)
	v._door_tick(1.0)
	if v.phase != v.Phase.OFFER or v._invite_id() != "":
		_fail("K visit: the ring driven into should bring the door's own card, not the chapter's (phase %d)" % v.phase)
	v.card_pressed(1)
	v._door_tick(1.0)
	if not hud.pill_shown(ChairRace.PILL):
		_fail("K visit: no pill 3 m from the ring, stopped, after a no")
	# PR 3b: no map mark before the invite (the door still works); GO IN marks the save invited.
	if hud.get("markers") != null and hud.markers.has("chairs:door"):
		_fail("K visit: the staff door's map mark shows before the invite")
	hud.context_pressed.emit(ChairRace.PILL)
	if hud.get("markers") != null and not hud.markers.has("chairs:door"):
		_fail("K visit: GO IN without the invite did not put the staff door's mark up")
	var lobby: Node = v.get("lobby")
	if not v.phase == v.Phase.RUN or lobby.screen != lobby.Screen.LOBBY or hud.visible or drawn[0] or car.process_mode != Node.PROCESS_MODE_DISABLED:
		_fail("K visit: GO IN did not open the lobby with the HUD, the car and the city aside")
	if not v.inside() or v.race_view.inside:
		_fail("S3-42: the lobby did not count as inside before the race")
	var guard := str(lobby.state.get("line", ""))
	if guard == "" or not str(lobby.state.get("race", "")).contains("20"):
		_fail("K visit: the lobby's guard line '%s' or RACE · 20 zł '%s'" % [guard, lobby.state.get("race", "")])
	if (lobby.state.get("open", PackedStringArray()) as PackedStringArray) != PackedStringArray(["staz"]):
		_fail("K visit: a new save's chips %s" % lobby.state.get("open"))
	lobby.layout()
	if lobby.chip_at("staz") == Vector2.INF:
		_fail("K visit: no STAŻ chip in the layout")
	# A locked chip does nothing.
	lobby.tap(lobby.chip_at("zarzad"))
	if str(lobby.state.get("league")) != "staz":
		_fail("K visit: a locked chip was picked")
	lobby.tap(lobby.race_at())
	if wallet.money != 80 or lobby.screen != lobby.Screen.LIFT:
		_fail("K visit: RACE took %d zł (want 20) or no lift" % (100 - wallet.money))
	lobby._process(1.3)
	var m: Match = v.race_view
	if not m.inside or not m.visit or m.league != "gentle":
		_fail("K visit: the lift did not start the visit's race in the gentle league (%s)" % m.league)
	var day := ChairRace.today()
	if int(wallet.keep.get("chair_paid", 0)) != 1 or int(wallet.keep.get("chair_day", 0)) != day:
		_fail("K visit: GO did not take the day's first slot: %s" % wallet.keep)
	var paid := 0
	var places := PackedInt32Array()
	for race in 4:
		var before := wallet.money
		var pays := wallet.payments.size()
		_to_card(v)
		var place := int(m._result.get("place", 0))
		places.append(place)
		var want := ChairRace.pay_of(place, true, race if race < 3 else -1, false)
		var slip: Dictionary = m.slip
		if slip.is_empty():
			_fail("K visit: race %d has no payslip" % (race + 1))
		var zl := wallet.money - before
		var league_zl := 0
		if wallet.payments.size() > pays:
			league_zl = int((wallet.payments[-1] as Array)[0]) - int(want["base"]) - int(want["bonus"])
			if str((wallet.payments[-1] as Array)[2]) != "chair_gp":
				_fail("K visit: the pay's kind is %s" % (wallet.payments[-1] as Array)[2])
		if zl != int(want["base"]) + int(want["bonus"]) + league_zl or (league_zl != 0 and league_zl != 150):
			_fail("K visit: race %d P%d paid %d zł, want %s (+150 a league's first win)" % [race + 1, place, zl, want])
		if race == 0 and int(slip.get("total", 0)) != zl - 20:
			_fail("K visit: the first slip's total %d is not the pay less the coffee fund" % int(slip.get("total", 0)))
		if race == 3 and (zl != 0 or not bool(slip.get("spent", false))):
			_fail("K visit: the fourth race paid %d zł or its slip does not say the budget is spent" % zl)
		if race == 0 and str(slip.get("record", "")) == "":
			_fail("K visit: the first finished race wrote no record headline (another rev's record was read?)")
		paid += zl
		if race < 3:
			m._again()
			if wallet.money != before + zl:
				_fail("K visit: REMATCH cost money")
	var lg := str(wallet.keep.get("chair_league", "staz"))
	print("chair_race: K visit: four races P%s, paid %d zł, the league open now %s, the records %s" % [
			",".join(Array(places).map(func(x: int) -> String: return str(x))), paid, lg, wallet.best.keys()])
	if wallet.best_time(ChairRace.record_keys("tour")[0]) < 0.0 or wallet.best_time(ChairRace.record_keys("tour")[1]) < 0.0:
		_fail("K visit: the lap or race record was not kept under the rev's key: %s" % wallet.best)
	# A fifth: the ✕ mid-race on a fresh day uses the slot and pays nothing.
	wallet.keep["chair_day"] = day - 1
	m._again()
	if int(wallet.keep.get("chair_paid", 0)) != 1:
		_fail("K visit: a new day's GO did not take slot 1: %s" % wallet.keep)
	for i in 400:
		m._process(1.0 / 60.0)
	var before_quit := wallet.money
	m.leave()
	if wallet.money != before_quit or not bool(m.slip.get("quit", false)) or int(wallet.keep.get("chair_paid", 0)) != 1:
		_fail("K visit: the ✕ paid %d zł or did not use its slot (%s)" % [wallet.money - before_quit, wallet.keep])
	if lobby.screen != lobby.Screen.BYE or str(lobby.state.get("line", "")) == "":
		_fail("K visit: the ✕ did not bring Zenek's goodbye")
	lobby._t = 1.0
	lobby.tap(Vector2.ZERO)
	if v.phase != v.Phase.IDLE or not hud.visible or not drawn[0] or car.process_mode != Node.PROCESS_MODE_INHERIT:
		_fail("K visit: after the goodbye: phase %d, HUD %s, the city %s" % [v.phase, hud.visible, drawn[0]])
	if int(wallet.keep.get("chair_races", 0)) != 5:
		_fail("K visit: chair_races is %d after five races" % int(wallet.keep.get("chair_races", 0)))
	# A broke visit: RACE on the firm, nothing taken.
	wallet.money = 5
	v.enter()
	if not str(lobby.state.get("race", "")).contains(Lang.pick(str(Sim.ui("race_free")[0]), str(Sim.ui("race_free")[1]))):
		_fail("K visit: broke, RACE reads '%s'" % lobby.state.get("race", ""))
	lobby.press_race()
	if not v.inside():
		_fail("S3-42: the lift did not count as inside")
	if wallet.money != 5:
		_fail("K visit: broke, the fund took %d zł" % (5 - wallet.money))
	lobby._process(1.3)
	m.leave()
	lobby._t = 1.0
	lobby.tap(Vector2.ZERO)
	# LEAVE before any race: straight back to the car.
	v.enter()
	lobby.press_leave()
	if v.phase != v.Phase.IDLE or not hud.visible:
		_fail("K visit: LEAVE before a race did not return to the car")
	print("chair_race: K visit: the pill, the lobby, the fund once, three paid slots and a fourth at 0, the ✕ on a slot, the goodbye, broke on the firm")
	v.free()
	wallet.queue_free()
	ctx.dialogue.queue_free()
	_after_visit(world, hud, car)
	_invite(world, hud)
	_story(world, hud, car)
	_scenes(world, hud, car)


## KP, the pixel scenes (F 2026-12-24): a person's first visit by day opens with the meeting from the lift, Kasia asks,
## every answer and the way out lead to the race, the invitation comes after it and before Zenek's goodbye; the next
## visit, after hours and a replay show none of it.
func _scenes(world: Node3D, hud: Node, car: Node3D) -> void:
	var wallet := Fakes.Wallet.new()
	world.add_child(wallet)
	wallet.money = 1000
	var hour := [12.0]
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.world = world
	ctx.dialogue = Dialogue.new()
	world.add_child(ctx.dialogue)
	ctx.pause = PauseReasons.new(self)
	ctx.vehicle = func() -> Array: return [Vector3(ChairRace.RING.x, 0.0, ChairRace.RING.y), 0.0, false]
	ctx.hour = func() -> float: return hour[0]
	var v := ChairRace.new()
	if not v.install(ctx):
		_fail("KP: install refused")
		return
	v._car_body = car
	world.add_child(v)
	v.setup(world)
	v.set_process(false)
	v._scene_up = ctx.scene_up
	hud.visible = true
	# Each answer in turn, then -1: she is left without one. A save without a race each time.
	for answer: int in [0, 1, 2, PixelTalk.LEFT]:
		wallet.keep.erase("chair_races")
		_up(v)
		if not _film(v, "chairs_out") or v.race_view.inside:
			_fail("KP: the lift did not open on the meeting before the race")
		if v.talk == null or v.pixel_scenes != v.talk or v.talk.buttons.size() != 3 or not paused:
			_fail("KP: after the meeting Kasia does not ask with three answers")
			return
		v.talk._age = 1.0
		if answer == PixelTalk.LEFT:
			v.talk.skip()
		else:
			var asked: Array = v.talk.question
			_answer(v, answer)
			if v.talk == null or v.talk.question == asked or v.talk.buttons.size() != 1:
				_fail("KP: answer %d got no reply with one button" % answer)
				return
			_answer(v, 0)
		if v.talk != null or v.pixel_scenes != null or paused or not v.race_view.inside or hud.visible:
			_fail("KP: after answer %d the race did not start (paused %s, HUD %s)" % [answer, paused, hud.visible])
		v.race_view.leave()
		if v.lobby.screen == v.lobby.Screen.BYE or not _film(v, "chairs_back"):
			_fail("KP: after the race Kasia's invitation did not come before the goodbye")
		if v.lobby.screen != v.lobby.Screen.BYE or paused:
			_fail("KP: after the invitation Zenek did not say goodbye")
		_down(v)
	# Raced before; the floor by night; the chapter played again.
	_up(v)
	_bare(v, "a second visit")
	hour[0] = 23.0
	wallet.keep.erase("chair_races")
	_up(v)
	_bare(v, "after hours")
	hour[0] = 12.0
	v.enter()
	v.replay_run = true
	v.lobby.press_race()
	v.lobby._process(1.3)
	_bare(v, "a replay")
	print("chair_race: KP the scenes: the meeting, Kasia's question with three answers and none, the invitation, never twice, by night or in a replay")
	v.free()
	wallet.queue_free()
	ctx.dialogue.queue_free()


## Up to the floor: GO IN, RACE, the lift.
func _up(v: ChairRace) -> void:
	v.enter()
	v.lobby.press_race()
	v.lobby._process(1.3)


## The goodbye tapped away.
func _down(v: ChairRace) -> void:
	v.lobby._t = 1.0
	v.lobby.tap(Vector2.ZERO)
	if v.phase != v.Phase.IDLE:
		_fail("KP: the visit did not end at the car (phase %d)" % v.phase)


## The film on the screen is `id`; tapped away.
func _film(v: ChairRace, id: String) -> bool:
	var s: PixelScene = v.pixel_scenes
	if s == null or s.id != id or not paused:
		return false
	s._age = 1.0
	s.skip()
	return true


## An answer to Kasia, her reaction watched to its end.
func _answer(v: ChairRace, i: int) -> void:
	var t := v.talk
	t._age = 1.0
	t.pick(i)
	for k in 60:
		if t._over or t._taken == PixelTalk.LEFT:
			break
		t._process(0.1)


## A visit without the scenes: the race at once, the goodbye at once.
func _bare(v: ChairRace, what: String) -> void:
	if v.pixel_scenes != null or not v.race_view.inside:
		_fail("KP: %s: a scene, or no race" % what)
		return
	v.race_view.leave()
	if v.pixel_scenes != null or v.lobby.screen != v.lobby.Screen.BYE:
		_fail("KP: %s: no goodbye right after the race" % what)
	_down(v)


## KS, the story's chapter (F 2026-12-10: the chair race after padel, chapter 4 of 7): its questline def,
## Aga from IT's call and offer, the drive to the staff door (the HUD up, the kit's target, the ✕ takes
## it), the visit at the ring as the chapter's run, a finished race banking the chapter (gold for a win)
## with its pay, Zenek's goodbye bringing the city back with the handoff to Smoła (GRAJ 5/7), GRAJ
## asking for Smoła now; a DEV race is never the chapter.
func _story(world: Node3D, hud: Node, car: Node3D) -> void:
	var wallet := Fakes.Wallet.new()
	world.add_child(wallet)
	wallet.money = 100
	wallet.intro["tajny"] = 3
	wallet.intro["qdone_tesla"] = 1
	wallet.intro["qdone_padel"] = 1
	var drawn := [true]
	var at := [Vector3(ChairRace.RING.x + 500.0, 0.0, ChairRace.RING.y)]
	var kmh := [40.0]
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "lobby:bot:seed:11", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.world = world
	ctx.dialogue = Dialogue.new()
	world.add_child(ctx.dialogue)
	ctx.city_drawn = func(on: bool) -> void: drawn[0] = on
	ctx.vehicle = func() -> Array: return [at[0], kmh[0], false]
	ctx.hour = func() -> float: return 18.0
	var v := ChairRace.new()
	if not v.install(ctx):
		_fail("KS: install refused")
		return
	v._car_body = car
	world.add_child(v)
	v.setup(world)
	v.set_process(false)
	hud.visible = true
	var finished: Array = []
	var gold: Array = []
	var asked: Array = []
	v.invites[ChairRace.STORY_ID] = ["Wyścig krzeseł", "The chair race"]
	v.story_finished = func(id: String) -> void:
		finished.append(id)
		wallet.intro["qdone_" + id] = 1
	v.story_gold = func(id: String) -> void: gold.append(id)
	v.handoff_to = func(id: String, now: bool) -> void: asked.append([id, now])
	v.handoff_sync = true
	v.start_blocker = func() -> String: return ""
	var d := v.story_def()
	if d.get("id") != ChairRace.STORY_ID or d.get("at") != ChairRace.RING or str((d.get("who", ["", ""]) as Array)[0]) == "" \
			or str((d.get("hello", ["", ""]) as Array)[0]) == "" or str((d.get("blurb", ["", ""]) as Array)[0]) == "":
		_fail("KS: the questline def %s" % [d])
	if QuestBook.StoryArc.number(ChairRace.STORY_ID) != 4:
		_fail("KS: the chair race is chapter %d of the story, want 4" % QuestBook.StoryArc.number(ChairRace.STORY_ID))
	# The invite, the drive.
	if not v.ring() or v.phase != v.Phase.RING:
		_fail("KS: Aga's call did not ring")
	v.card_pressed(0)
	if v.phase != v.Phase.RUN or not v._drive or v.run_story != ChairRace.STORY_ID or not hud.visible or not drawn[0] \
			or not v.has_target() or not v.takes_abort():
		_fail("KS: the offer taken: phase %d, drive %s, story '%s', HUD %s, target %s, ✕ %s" % [v.phase, v._drive, v.run_story,
				hud.visible, v.has_target(), v.takes_abort()])
	if not ChairRace.invited(wallet):
		_fail("KS: the story's call did not mark the save invited (the door's mark)")
	v._run_tick(0.1)
	at[0] = Vector3(ChairRace.RING.x + 3.0, 0.0, ChairRace.RING.y)
	v._run_tick(0.1)
	var lobby: Node = v.get("lobby")
	if v._drive or lobby.screen != lobby.Screen.LOBBY or hud.visible or drawn[0] or v.has_target():
		_fail("KS: at the door at %.0f km/h, no lobby (drive %s, screen %d, HUD %s)" % [kmh[0], v._drive, lobby.screen, hud.visible])
	# A race to its card: the chapter banked with the pay, gold for a win.
	lobby.tap(lobby.race_at())
	lobby._process(1.3)
	_to_card(v)
	var m: Match = v.race_view
	var place := int(m._result.get("place", 0))
	if finished != [ChairRace.STORY_ID] or (place == 1) != (gold == [ChairRace.STORY_ID]):
		_fail("KS: a finished race at P%d: finished %s, gold %s" % [place, finished, gold])
	# The goodbye: the city back and the handoff to Smoła.
	m.leave()
	lobby._t = 1.0
	lobby.tap(Vector2.ZERO)
	var card: Array = v._card_args
	if v.phase != v.Phase.RUN or v._handoff != "smola" or not hud.visible or not drawn[0] or car.process_mode != Node.PROCESS_MODE_INHERIT \
			or card.size() < 3 or (card[2] as PackedStringArray) != ChairRace.handoff_buttons("smola") or not str(card[1][0]).contains("5/7"):
		_fail("KS: after the goodbye: phase %d, handoff '%s', HUD %s, the city %s, card %s" % [v.phase, v._handoff, hud.visible, drawn[0], card])
	v.card_pressed(0)
	if v.phase != v.Phase.IDLE or asked != [["smola", true]] or v.ended_story != ChairRace.STORY_ID:
		_fail("KS: GRAJ: phase %d, asked %s, ended '%s'" % [v.phase, asked, v.ended_story])
	# A DEV race is never the chapter.
	wallet.intro.erase("qdone_chairs")
	finished.clear()
	v._ask_in()
	if v.phase != v.Phase.RUN or v.run_story != "" or v._drive:
		_fail("KS: a DEV race: phase %d, story '%s', drive %s" % [v.phase, v.run_story, v._drive])
	_to_card(v)
	v.race_view.leave()
	if not finished.is_empty() or v.phase != v.Phase.IDLE:
		_fail("KS: a DEV race finished the chapter (%s) or did not end (phase %d)" % [finished, v.phase])
	print("chair_race: KS story: Aga's call, the drive, the door, P%d banked (%s), the goodbye's handoff to Smoła 5/7, DEV race apart" % [
			place, "gold" if not gold.is_empty() else "silver"])
	v.free()
	wallet.queue_free()
	ctx.dialogue.queue_free()


# ---- AH, SK and K's after hours and invite (PR 3b, chair-race.md 13.12) ----

## A ghost's raw bytes and base64 at most (critique-2 item 17: about 1 kB, the check's line 1.5 kB).
const GHOST_BYTES := 1500
const GHOST_TEXT := 2048
const GHOST_ERR := 0.05


## AH: the pose stream, the ghost's size and replay, the sim unchanged by it, the medals, the keys, the hours.
func _ah() -> void:
	var poses := PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(59.996, 43.5, 3.1), Vector3(12.34, 7.89, -1.2)])
	var b := Ghost.encode(poses)
	if Ghost.samples(b) != 3 or b.size() != 1 + 3 * Ghost.SAMPLE:
		_fail("AH: three poses packed into %d bytes, %d samples" % [b.size(), Ghost.samples(b)])
	for i in poses.size():
		var q := Ghost.sample(b, i)
		if Vector2(q.x, q.y).distance_to(Vector2(poses[i].x, poses[i].y)) > 1.0 / Ghost.SCALE or absf(angle_difference(q.z, poses[i].z)) > TAU / 256.0:
			_fail("AH: pose %d came back as %s from %s" % [i, q, poses[i]])
	if Ghost.from_text(Ghost.to_text(b)) != b or not Ghost.from_text("not a ghost").is_empty():
		_fail("AH: the base64 round trip or a foreign text")
	var big := PackedVector3Array()
	big.resize(Ghost.MAX + 1)
	if not Ghost.encode(big).is_empty():
		_fail("AH: a lap over %d samples was packed" % Ghost.MAX)
	# Every script alone after hours: the ghost's size, its replay, the medals.
	var ah: Dictionary = Sim.table().get("after_hours", {})
	var med := {}
	for sc: String in SCRIPTS:
		var laps := PackedFloat64Array()
		for seed in range(1, 11):
			var o := {"player": Sim.script(sc), "chairs": 1, "items": false, "hazards": false, "laps": int(ah.get("laps", 5)), "ghost": true}
			var sim := Sim.new(seed, o)
			sim.keep_events = false
			var track_at: Dictionary = {}
			var lap_i := 0
			var lap_t0 := 0.0
			while sim.phase != Sim.DONE:
				sim.tick()
				if sim.phase == Sim.RACE and sim.finish_t[0] < 0.0:
					if sim.laps_done[0] != lap_i:
						lap_i = sim.laps_done[0]
						lap_t0 = sim.race_t
					track_at[[lap_i, snappedf(sim.race_t - lap_t0, 1.0 / 60.0)]] = sim.pos[0]
			var r := sim.result()
			var g: PackedByteArray = r["ghost"]
			laps.append(float(r["best_lap"]))
			if g.size() > GHOST_BYTES or Ghost.to_text(g).length() > GHOST_TEXT or Ghost.samples(g) < 100:
				_fail("AH: %s seed %d's ghost is %d bytes (%d of base64, %d samples)" % [sc, seed, g.size(), Ghost.to_text(g).length(), Ghost.samples(g)])
			if seed == 1:
				# The ghost is the best lap: find which and replay it against what the chair did.
				var best_i := (r["laps"] as PackedFloat64Array).find(float(r["best_lap"]))
				var worst := 0.0
				for k in range(0, Ghost.samples(g) - 1, 7):
					var pa := Ghost.pose_at(g, k * 0.1 + 0.05)
					var key := [best_i, snappedf(k * 0.1 + 0.05, 1.0 / 60.0)]
					if track_at.has(key) and not pa.is_empty():
						worst = maxf(worst, (pa[0] as Vector2).distance_to(track_at[key]))
				if worst > GHOST_ERR + 0.3:
					_fail("AH: %s's ghost replays its lap %.2f m off (%.2f at most, between samples)" % [sc, worst, GHOST_ERR + 0.3])
				print("chair_race: AH %s alone: ghost %d bytes, %d of base64, replayed within %.3f m" % [sc, g.size(), Ghost.to_text(g).length(), worst])
		laps.sort()
		var mid := laps[laps.size() / 2]
		med[sc] = {}
		for lg: String in ChairRace.RUNGS:
			(med[sc] as Dictionary)[lg] = ChairRace.medal_of(lg, mid)
		print("chair_race: AH %s best lap median %.2f s: medals STAŻ %d, ETAT %d, ZARZĄD %d" % [sc, mid, med[sc]["staz"], med[sc]["etat"], med[sc]["zarzad"]])
	for want: Array in [["hold", "staz", 1, 1], ["clumsy", "staz", 1, 2], ["decent", "staz", 3, 3], ["decent", "zarzad", 0, 1],
			["ace", "staz", 3, 3], ["ace", "etat", 3, 3], ["ace", "zarzad", 3, 3], ["decent", "etat", 1, 2], ["hold", "etat", 0, 0]]:
		var got := int(med[want[0]][want[1]])
		if got < int(want[2]) or got > int(want[3]):
			_fail("AH: %s's median lap wins medal %d in %s, want %d to %d" % [want[0], got, want[1], int(want[2]), int(want[3])])
	# The ghost never moves the race: six chairs, items and hazards on, with and without it.
	var d0 := Sim.new(7, {"league": "etat", "player": Sim.script("decent")})
	var d1 := Sim.new(7, {"league": "etat", "player": Sim.script("decent"), "ghost": true})
	for i in 7200:
		d0.tick()
		d1.tick()
	if d0.digest() != d1.digest():
		_fail("AH: recording the ghost changed the race")
	# The keys carry the rev; another rev's ghost is never read.
	var rev := int(Sim.table().get("rev", 0))
	if ChairRace.ah_key("tour") != "chair_ah_lap_tour_r%d" % rev or ChairRace.ghost_key("tour") != "chair_ghost_tour_r%d" % rev:
		_fail("AH: the after-hours keys %s, %s do not carry rev %d" % [ChairRace.ah_key("tour"), ChairRace.ghost_key("tour"), rev])
	var w := Fakes.Wallet.new()
	w.keep["chair_ghost_tour_r%d" % (rev - 1)] = Ghost.to_text(b)
	if not ChairRace.ghost_of(w, "tour").is_empty():
		_fail("AH: another rev's ghost was read")
	w.keep[ChairRace.ghost_key("tour")] = Ghost.to_text(b)
	if ChairRace.ghost_of(w, "tour") != b:
		_fail("AH: this rev's ghost did not come back")
	w.free()
	for h: Array in [[21.0, true], [23.5, true], [5.9, true], [6.0, false], [12.0, false], [20.99, false]]:
		if ChairRace.is_night(float(h[0])) != bool(h[1]):
			_fail("AH: %.2f o'clock after hours: %s" % [float(h[0]), ChairRace.is_night(float(h[0]))])
	if Match.next_medal([22.0, 21.0, 20.0], 21.5) != [1, 21.0] or Match.next_medal([22.0, 21.0, 20.0], 19.9) != [-1, 0.0]:
		_fail("AH: next_medal")


## SK: what opens each chair, a locked pick, the sheets.
func _sk() -> void:
	var w := Fakes.Wallet.new()
	if ChairRace.skins_open(w) != PackedStringArray(["office"]) or ChairRace.skin_of(w) != "office":
		_fail("SK: a new save's chairs %s" % ChairRace.skins_open(w))
	w.keep["chair_skin"] = "exec"
	if ChairRace.skin_of(w) != "office":
		_fail("SK: a locked chair was kept as the pick")
	w.keep["chair_medal_etat"] = 1
	if ChairRace.skins_open(w) != PackedStringArray(["office", "stool"]):
		_fail("SK: a bronze opens %s" % ChairRace.skins_open(w))
	w.keep["chair_first_etat"] = 20261204
	w.keep["chair_medal_staz"] = 3
	w.keep["chair_first_zarzad"] = 20261204
	if ChairRace.skins_open(w).size() != 5 or ChairRace.skin_of(w) != "exec":
		_fail("SK: every chair open: %s, the pick %s" % [ChairRace.skins_open(w), ChairRace.skin_of(w)])
	var rows := ChairRace.skin_rows(w)
	for r: Array in rows:
		if str(r[2]) == "" or (str(r[0]) != "office" and str(r[3]) == ""):
			_fail("SK: chair %s has no name or no words for what opens it" % r[0])
	w.free()
	var order: Array = (Sim.table().get("skins", {}) as Dictionary).get("order", [])
	var meta: Dictionary = Art.meta().get("skins", {})
	var tex := Art.skins_tex()
	if tex == null or tex.get_height() != Art.RH * (order.size() - 1) or tex.get_width() != Art.RW * Art.DRAWN.size() * Art.POSES:
		_fail("SK: skins.png is %s, want %d rows of riders.png's layout" % [str(tex.get_size()) if tex != null else "missing", order.size() - 1])
	if (meta.get("rows", []) as Array) != order.slice(1):
		_fail("SK: chair_art.json skins rows %s, chair_race.json order %s" % [meta.get("rows", []), order])
	for i in order.size():
		if Art.skin_row_of(str(order[i])) != i - 1 or Art.sheet(str(order[i])) == null:
			_fail("SK: chair %s's row or sheet" % order[i])
	print("chair_race: SK %d chairs: the office chair, then %s by medals and league wins; skins.png %s" % [order.size(), order.slice(1), str(tex.get_size()) if tex != null else "-"])


## K's after hours: the night lobby, a session alone to its medal slip, the ghost kept and loaded, YOUR CHAIR.
func _after_visit(world: Node3D, hud: Node, car: Node3D) -> void:
	var wallet := Fakes.Wallet.new()
	world.add_child(wallet)
	wallet.money = 100
	var rev := int(Sim.table().get("rev", 1))
	wallet.keep["chair_ghost_tour_r%d" % (rev - 1)] = Ghost.to_text(Ghost.encode(PackedVector3Array([Vector3.ONE, Vector3.ONE])))
	wallet.best["chair_ah_lap_tour_r%d" % (rev - 1)] = 1.0
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "lobby:bot:seed:3", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.world = world
	ctx.dialogue = Dialogue.new()
	world.add_child(ctx.dialogue)
	var drawn := [true]
	ctx.city_drawn = func(on: bool) -> void: drawn[0] = on
	ctx.vehicle = func() -> Array: return [Vector3(ChairRace.RING.x, 0.0, ChairRace.RING.y), 0.0, false]
	ctx.hour = func() -> float: return 22.5
	var v := ChairRace.new()
	v.install(ctx)
	v._car_body = car
	world.add_child(v)
	v.setup(world)
	v.set_process(false)
	hud.visible = true
	v.enter()
	var lobby: Node = v.get("lobby")
	var m: Match = v.race_view
	if not bool(lobby.state.get("night", false)) or str(lobby.state.get("race", "")) != Lang.pick(str(Sim.ui("after_hours")[0]), str(Sim.ui("after_hours")[1])):
		_fail("K after hours: at 22:30 the lobby's RACE reads '%s'" % lobby.state.get("race", ""))
	lobby.press_race()
	lobby._process(1.3)
	if wallet.money != 100 or int(wallet.keep.get("chair_paid", 0)) != 0:
		_fail("K after hours: the fund or a slot was taken (%d zł, %s)" % [wallet.money, wallet.keep])
	if not m.inside or not m.after or m.sim.n != 1 or m.sim.items_on or m.sim.hazards_on or not m.ghost.is_empty():
		_fail("K after hours: the session is not one chair alone with no items or hazards, or another rev's ghost was read")
	_to_card(v)
	var slip: Dictionary = m.slip
	var lap := float(m._result.get("best_lap", INF))
	var medal := ChairRace.medal_of("staz", lap)
	if str(slip.get("title", "")) != "ah_slip" or int(wallet.keep.get("chair_medal_staz", 0)) != medal:
		_fail("K after hours: the slip %s or the medal kept %s (lap %.2f, medal %d)" % [slip, wallet.keep.get("chair_medal_staz"), lap, medal])
	var paid := 0
	for mm in medal:
		paid += int(((Sim.table()["after_hours"] as Dictionary)["medal_pay"] as Array)[mm][0])
	if wallet.money != 100 + paid:
		_fail("K after hours: medals %d paid %d zł, want %d" % [medal, wallet.money - 100, paid])
	if ChairRace.ghost_of(wallet, "tour").is_empty() or not is_equal_approx(wallet.best_time(ChairRace.ah_key("tour")), snappedf(lap, 0.01)):
		_fail("K after hours: the ghost or the best lap %.2f was not kept under the rev" % lap)
	if int(wallet.keep.get("chair_races", 0)) != 0:
		_fail("K after hours: a session counted as a race")
	# Again: the ghost rides along; no medal paid twice.
	var before := wallet.money
	m._again()
	if m.ghost.is_empty() or not is_equal_approx(snappedf(m.ghost_t, 0.01), wallet.best_time(ChairRace.ah_key("tour"))):
		_fail("K after hours: AGAIN rode without the kept ghost")
	_to_card(v)
	if wallet.money != before and int(wallet.keep.get("chair_medal_staz", 0)) == medal:
		_fail("K after hours: the same medal was paid twice")
	m.leave()
	lobby._t = 1.0
	lobby.tap(Vector2.ZERO)
	# YOUR CHAIR: a gold opened the stool and the gaming chair; pick one and the race draws it.
	v.enter()
	lobby.layout()
	lobby.tap(lobby.chair_at())
	if lobby.screen != lobby.Screen.SKINS:
		_fail("K after hours: CHAIR did not open YOUR CHAIR")
	lobby.layout()
	lobby.tap(lobby.skin_at("exec"))
	if str(wallet.keep.get("chair_skin", "office")) != "office":
		_fail("K after hours: a locked chair was picked")
	if medal >= 3:
		lobby.tap(lobby.skin_at("gaming"))
		if str(wallet.keep.get("chair_skin", "")) != "gaming":
			_fail("K after hours: the gaming chair was not kept after a gold (%s)" % wallet.keep.get("chair_skin"))
	lobby.show_skins(false)
	lobby.press_race()
	lobby._process(1.3)
	if medal >= 3 and (m.skin != "gaming" or m._art.skin_row != Art.skin_row_of("gaming")):
		_fail("K after hours: the race draws chair %s (row %d)" % [m.skin, m._art.skin_row])
	m.leave()
	if str(lobby.state.get("line", "")) == "":
		_fail("K after hours: no goodbye")
	lobby._t = 1.0
	lobby.tap(Vector2.ZERO)
	print("chair_race: K after hours: lap %.2f s, medal %d in STAŻ paid %d zł, the ghost %d bytes kept, loaded again, the chair %s" % [
			lap, medal, paid, ChairRace.ghost_of(wallet, "tour").size(), m.skin])
	_after_settlement(v)
	v.free()
	wallet.queue_free()
	ctx.dialogue.queue_free()


class SettlementWallet extends Wallet:
	var writes: Array[ConfigFile] = []

	func _write_config(cfg: ConfigFile) -> void:
		writes.append(cfg)


## A quick lap on quit can earn a medal, but only a finish completes the chapter.
## Each new medal and its payout appear together at the wallet's write boundary.
func _after_settlement(visit: ChairRace) -> void:
	var wallet := SettlementWallet.new()
	visit.wallet = wallet
	visit._picked = "staz"
	visit.run_story = ChairRace.STORY_ID
	var chapter_key := "qdone_" + ChairRace.STORY_ID
	visit.story_finished = func(id: String) -> void:
		wallet.intro["qdone_" + id] = 1
		wallet.save()
	var times := ChairRace.medal_times(visit._picked)
	var medal_key := "chair_medal_" + visit._picked
	var pays: Array = Sim.table()["after_hours"]["medal_pay"]
	for finished: bool in [false, true]:
		wallet.writes.clear()
		var lap := float(times[2 if finished else 0])
		var medal := ChairRace.medal_of(visit._picked, lap)
		var zl := wallet.zl
		var respect := wallet.respect
		for i in range(int(wallet.keep.get(medal_key, 0)), medal):
			zl += int(pays[i][0])
			respect += int(pays[i][1])
		visit._after_finished({"finished": finished, "best_lap": lap})
		if wallet.intro.has(chapter_key) != finished:
			_fail("S2-7: the chapter's completion did not follow the race's finish flag")
		if wallet.writes.size() != 1:
			_fail("S3-3: settling a new medal took %d wallet writes" % wallet.writes.size())
			continue
		var written := wallet.writes[0]
		if int(written.get_value("keep", medal_key, 0)) != medal \
				or int(written.get_value("wallet", "zl", 0)) != zl \
				or int(written.get_value("wallet", "respect", 0)) != respect \
				or written.has_section_key("intro", chapter_key) != finished:
			_fail("S3-3: the write must include the new medal, payout and any chapter credit")
	wallet.free()


## K's invite: the mark hidden before it, the office's pong game starts it, a hidden HUD holds it, the COTAM
## note, the mark and QUESTS' NEW row; an old save's pong win and an old save that raced.
func _invite(world: Node3D, hud: Node) -> void:
	var wallet := Fakes.Wallet.new()
	world.add_child(wallet)
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.world = world
	ctx.dialogue = Dialogue.new()
	world.add_child(ctx.dialogue)
	ctx.city_drawn = func(_on: bool) -> void: pass
	ctx.vehicle = func() -> Array: return [Vector3(500.0, 0.0, 500.0), 30.0, false]
	ctx.hour = func() -> float: return 12.0
	var v := ChairRace.new()
	v.install(ctx)
	world.add_child(v)
	v.setup(world)
	v.set_process(false)
	hud.visible = true
	var marks: bool = hud.get("markers") != null
	if marks and hud.markers.has("chairs:door"):
		_fail("K invite: the mark shows before the invite")
	if not v.quest_entries().is_empty() or not v.book_facts().is_empty():
		_fail("K invite: a QUESTS row before the invite")
	for i in 200:
		v._invite_tick(0.5)
	if ChairRace.invited(wallet):
		_fail("K invite: invited with no pong game")
	wallet.keep["tapczan_office_played"] = 1
	hud.messages.tick(120.0, Messages.FREE)  # past the quiet after K's finishes (the kit's `_hushed`)
	hud.visible = false
	for i in 200:
		v._invite_tick(0.5)
	if ChairRace.invited(wallet):
		_fail("K invite: the invite came with the HUD hidden")
	hud.visible = true
	var ticks := 0
	while not ChairRace.invited(wallet) and ticks < 200:
		v._invite_tick(0.5)
		ticks += 1
	var wait := ticks * 0.5
	if not ChairRace.invited(wallet) or wait < ChairRace.INVITE_AFTER.x - 1.0 or wait > ChairRace.INVITE_AFTER.y + 1.0:
		_fail("K invite: the note after %.1f s of free driving, want %s" % [wait, ChairRace.INVITE_AFTER])
	if marks and not hud.markers.has("chairs:door"):
		_fail("K invite: no map mark with the invite")
	if not str(hud._note_title.text).begins_with("COTAM"):
		_fail("K invite: the note's title '%s'" % hud._note_title.text)
	var facts := v.book_facts()
	if v.quest_entries().size() != 1 or not bool(facts.get("new", false)):
		_fail("K invite: QUESTS row %s, facts %s" % [v.quest_entries(), facts])
	var tabs := QuestBook.tabs({"entries": v.quest_entries(), "chairs": facts})
	var at := QuestBook.find(tabs, "job_chairs")
	if str(at[0]) != "rivals" or QuestBook.new_count({"chairs": facts}) != 1:
		_fail("K invite: the row in QUESTS %s, NEW %d" % [at, QuestBook.new_count({"chairs": facts})])
	print("chair_race: K invite: the COTAM note after %.1f s of free driving, the mark and the NEW row" % wait)
	v.free()
	# An old save with a pong win is ready; one that raced is invited and keeps its mark.
	var old := Fakes.Wallet.new()
	old.jobs["pong"] = 2
	if not ChairRace.invite_ready(old):
		_fail("K invite: an old save's pong win does not start the invite")
	old.keep["chair_races"] = 4
	if ChairRace.invite_ready(old) or not ChairRace.invited(old):
		_fail("K invite: an old save that raced is not invited")
	ctx.wallet = old
	world.add_child(old)
	var o := ChairRace.new()
	o.install(ctx)
	world.add_child(o)
	o.setup(world)
	if marks and not hud.markers.has("chairs:door"):
		_fail("K invite: an old save that raced lost its mark")
	o.free()
	old.queue_free()
	wallet.queue_free()
	ctx.dialogue.queue_free()
