extends SceneTree
## The chatter budget (chatter.gd, docs/GAMEPLAY_PLAN.md 0.2 and test D5), with the real bubbles.gd,
## dialogue.gd and the ride's drive toasts (rides.gd), no map and no game. Checks that:
## - 60 s pinned against a wall with traffic and people near (a bump and a held-up driver every
##   second, near misses, horns, crowds and dog walkers talking): at most 2 bubbles and 1 toast,
##   and no ambient or reaction line at all while it struggles; a quest line (the tow offer) still
##   shows; the quiet lasts QUIET_AFTER s after it frees itself, then the city talks again;
## - free driving at walking pace with the same spam: never more than 2 bubbles on screen, at least
##   gap() s between two new ones, one reaction in REACTION_WINDOW s, a near miss once a minute, a
##   driver's shout at a bump only for a hit of BUMP_MIN_KMH or more;
## - above STREET_KMH: no bubble but quest and police; a quest line jumps the cap and makes room by
##   dropping an ambient bubble, never going over 2 on screen;
## - a card up: ambient waits, quest shows;
## - a reaction at a fixed world point is laid out at that point alongside a moving speaker;
## - the setting: Mało, Średnio, Dużo give 8, 4 and 2.5 s between bubbles;
## - the ride's star toasts: ten bumps a quarter-second apart give one "−… ★ · stłuczki" toast, 3 s
##   after the last, and none when the ride ends first.
##   godot --headless --path game --script res://tools/check_chatter.gd

const Chatter := preload("res://scripts/chatter.gd")
const Access := preload("res://scripts/access.gd")
const Messages := preload("res://scripts/messages.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Rides := preload("res://scripts/rides.gd")
const Fakes := preload("res://tools/fakes.gd")
const Traffic := preload("res://scripts/traffic.gd")
const DT := 0.1
## Under Chatter.STREET_KMH: slow enough for the street to talk.
const SLOW_KMH := 10.0

var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


## A traffic car for dialogue.gd's shouts (traffic.gd Driver's fields it reads).
class FakeDriver extends Traffic.Driver:
	func _init() -> void:
		active = true
		slot = 3
		pos = Vector3(4, 0, 0)


var bubbles: Control
var dialogue: Node
var stuck := false
var speed := 0.0
var card := false
## The most bubbles seen on screen at once, and every new bubble's clock time and class.
var peak := 0
var news: Array = []
var _seen := 0


func _initialize() -> void:
	bubbles = Bubbles.new()
	bubbles.struggle = func() -> bool: return stuck
	bubbles.kmh = func() -> float: return speed
	bubbles.cards_up = func() -> bool: return card
	# Give layout a fixed screen size even when the headless window is tiny.
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	root.add_child(viewport)
	viewport.add_child(bubbles)
	dialogue = Dialogue.new()
	dialogue.bubbles = bubbles
	root.add_child(dialogue)
	await process_frame
	bubbles.set_process(false)
	dialogue.set_process(false)

	_pinned()
	_free_slow()
	_fast()
	_knock_then_struggle()
	_cards()
	_new_player()
	_levels()
	_ride_toasts()
	_fixed_reaction()
	_reading_time()
	print(bubbles.chatter.summary())
	print("check_chatter: %s" % ("OK" if _problems == 0 else "%d problems" % _problems))
	quit(0 if _problems == 0 else 1)


func _reset(level := Chatter.DEFAULT_LEVEL) -> void:
	bubbles.clear()
	bubbles.chatter = Chatter.new()
	bubbles.chatter.level = level
	stuck = false
	speed = 0.0
	card = false
	peak = 0
	news.clear()
	_seen = 0


## A street shout supplies its own height. Check the drawable layout and mixed anchor lookup.
func _fixed_reaction() -> void:
	_reset()
	var at := Vector3(320.0, 4.0, 0.0)
	var moving := func() -> Vector3: return Vector3(120.0, 4.0, 0.0)
	bubbles.project = func(p: Vector3) -> Vector2: return Vector2(p.x, 300.0 - 10.0 * p.y)
	dialogue.say_reaction(at, "", "walker_dive", "", 3.5, Color.WHITE, 2.0)
	bubbles.say(moving, "", "Halo!", "Hey!")
	var layout: Array = bubbles.layout()
	_expect(bubbles.is_talking(at) and bubbles.is_talking(moving) and not bubbles.is_talking(Vector3.ZERO),
			"fixed and moving speakers are looked up by their own anchors")
	_expect(layout.size() == 2 and layout[0][1] == Vector2(320.0, 260.0) and (layout[0][2] as Rect2).has_area(),
			"walker reaction lays out at the fixed point without adding height")
	bubbles.hush(at)
	_expect(not bubbles.is_talking(at) and bubbles.is_talking(moving), "hush removes only the fixed speaker")
	bubbles.project = Callable()


## Everything that wants to talk round a player who keeps hitting things: a shout at each bump,
## one at a held-up driver, a near miss, a dog walker at the horn, a crowd and a bus stop.
func _spam(i: int, anchors: Array) -> void:
	var c: Chatter = bubbles.chatter
	var d := FakeDriver.new()
	d.slot = i
	c.hit(22.0 if i % 2 == 0 else 8.0)
	dialogue.on_driver_bumped(d)
	dialogue.on_driver_blocked(d)
	dialogue._shout_wait = 0.0  # dialogue.gd's own 9 s gap off: the budget alone is under test
	dialogue.say_reaction(anchors[0], "Pędzik", "pedzik", "", 4.0, Color.WHITE, 2.2, false, "near_miss")
	dialogue.say_reaction(anchors[1], "", "dog_walkers", "horn", 4.0, Color.WHITE, 2.2, true)
	dialogue.say_ambient(anchors[2], "", "bus_stop", "", 4.0, Color.WHITE, 2.2)
	bubbles.say_ambient(anchors[3], "", "Ale korek!", "What a jam!", 4.0)


func _anchors() -> Array:
	var out := []
	for k in 4:
		var at := Vector3(k * 3.0, 2.0, 0.0)
		out.append(func() -> Vector3: return at)
	return out


## Runs `seconds` of frames, spamming every `every` s; records what came up.
func _run(seconds: float, every: float, spam := true) -> void:
	var anchors := _anchors()
	var steps := roundi(seconds / DT)
	var next := 0.0
	for s in steps:
		var c: Chatter = bubbles.chatter
		if spam and c.clock >= next:
			next += every
			_spam(s, anchors)
		bubbles._frame(DT)
		_note()


func _note() -> void:
	var c: Chatter = bubbles.chatter
	peak = maxi(peak, bubbles.count())
	var total := 0
	for k in 4:
		total += c.shown[k]
	while _seen < total:
		_seen += 1
		news.append([c.clock, bubbles.count()])


func _pinned() -> void:
	_reset()
	stuck = true
	speed = 3.0
	_run(60.0, 1.0)
	var c: Chatter = bubbles.chatter
	_expect(c.shown[Chatter.REACTION] == 0 and c.shown[Chatter.AMBIENT] == 0,
			"pinned 60 s: %d reaction and %d ambient lines showed (want none)" % [c.shown[Chatter.REACTION], c.shown[Chatter.AMBIENT]])
	_expect(peak <= 2, "pinned 60 s: %d bubbles at once (at most 2)" % peak)
	_expect(c.dropped[Chatter.REACTION] > 50, "pinned: the shouts and near misses were not even tried (%d dropped)" % c.dropped[Chatter.REACTION])
	# The stuck offer is a quest line: it shows.
	var tow := func() -> Vector3: return Vector3(0, 2, 0)
	_expect(bubbles.say(tow, "Pomoc drogowa", "Utknąłeś?", "Stuck?"), "pinned: a quest line (the tow) was dropped")
	_expect(not bubbles.chatter.toast_ok(), "pinned: a flavour toast may show")
	# Freed: still quiet for QUIET_AFTER s, then the city may talk.
	stuck = false
	bubbles.clear()
	_run(Chatter.QUIET_AFTER - 0.5, 1.0)
	_expect(c.shown[Chatter.REACTION] + c.shown[Chatter.AMBIENT] == 0, "freed: a line came within QUIET_AFTER s")
	_run(2.0, 0.5)
	_expect(c.shown[Chatter.REACTION] + c.shown[Chatter.AMBIENT] > 0, "freed: still silent %.1f s after" % (Chatter.QUIET_AFTER + 1.5))
	_expect(c.toast_ok(), "freed: flavour toasts still blocked")
	print("pinned 60 s: 0 city lines (%d dropped), the tow line shows, quiet %.0f s after" % [c.dropped[Chatter.REACTION] + c.dropped[Chatter.AMBIENT], Chatter.QUIET_AFTER])


func _free_slow() -> void:
	_reset()
	speed = SLOW_KMH
	_run(120.0, 0.5)
	var c: Chatter = bubbles.chatter
	_expect(peak <= Chatter.MAX_ON_SCREEN, "slow, free: %d bubbles at once" % peak)
	for i in range(1, news.size()):
		var gap: float = float(news[i][0]) - float(news[i - 1][0])
		_expect(gap >= c.gap() - DT * 0.5, "slow, free: two bubbles %.1f s apart (gap %.1f)" % [gap, c.gap()])
	var reactions: int = c.shown[Chatter.REACTION]
	_expect(reactions <= ceili(120.0 / Chatter.REACTION_WINDOW), "slow, free: %d reactions in 120 s (one in %.0f s)" % [reactions, Chatter.REACTION_WINDOW])
	_expect(reactions >= 3, "slow, free: only %d reactions in 120 s" % reactions)
	_expect(c.shown[Chatter.AMBIENT] > 0, "slow, free: no ambient line at all")
	print("free at %d km/h, 120 s: %d bubbles (%d reactions), peak %d on screen" % [SLOW_KMH, news.size(), reactions, peak])
	# The keys: near misses once a minute; a soft hit draws no shout.
	_reset()
	var c2: Chatter = bubbles.chatter
	var a := func() -> Vector3: return Vector3.ZERO
	_expect(bubbles.say_reaction(a, "", "Uważaj!", "", 4.0, Color.WHITE, 2.0, "near_miss"), "the first near miss was dropped")
	for s in roundi(30.0 / DT):
		bubbles._frame(DT)
	bubbles.clear()
	_expect(not bubbles.say_reaction(a, "", "Uważaj!", "", 4.0, Color.WHITE, 2.0, "near_miss"), "a second near miss 30 s later showed")
	for s in roundi(31.0 / DT):
		bubbles._frame(DT)
	c2.hit(10.0)
	_expect(not bubbles.allows(Chatter.REACTION, "bump"), "a 10 km/h bump may draw a shout")
	c2.hit(30.0)
	_expect(bubbles.allows(Chatter.REACTION, "bump"), "a 30 km/h bump may not draw a shout")
	_expect(bubbles.say_reaction(a, "", "Uważaj!", "", 4.0, Color.WHITE, 2.0, "near_miss"), "a near miss 61 s later was dropped")


func _fast() -> void:
	_reset()
	speed = 60.0
	_run(30.0, 0.5)
	var c: Chatter = bubbles.chatter
	# Build 20 plan v3: a bump's shout is the answer to a hit, so it speaks at speed (never muted
	# above STREET_KMH), at most one per LOUD_GAP s; every other city line is still muted.
	_expect(c.shown[Chatter.AMBIENT] == 0, "60 km/h: %d ambient lines" % c.shown[Chatter.AMBIENT])
	_expect(c.shown[Chatter.REACTION] >= 1, "60 km/h: a hard bump drew no shout (it was muted)")
	_expect(c.shown[Chatter.REACTION] <= int(30.0 / Chatter.LOUD_GAP) + 1, "60 km/h: %d shouts in 30 s (max one per %d s)" % [c.shown[Chatter.REACTION], int(Chatter.LOUD_GAP)])
	_expect(not bubbles.allows(Chatter.REACTION, "near_miss"), "60 km/h: a near miss spoke")
	# A quest speaker without a face (the navigation): over the road only at walking pace, on the message line at speed.
	for slow: bool in [true, false]:
		_reset()
		speed = SLOW_KMH if slow else 60.0
		_expect(bubbles.say(Vector3(300.0, 300.0, 0.0), "Nawigacja", "Skręć w rzekę.", "Turn into the river."), "a quest line was refused")
		_expect(bubbles.panel_busy() != slow, "a faceless quest speaker at %d km/h stood in the wrong place" % int(speed))
	# In a chase or a race the same bump still gets its shout, a near miss does not.
	_reset()
	speed = 90.0
	bubbles.chatter.context = Messages.CHASE
	bubbles.chatter.clock = 100.0
	bubbles.chatter.hit(50.0)
	_expect(bubbles.allows(Chatter.REACTION, "bump"), "a race: a 50 km/h bump drew no shout")
	_expect(not bubbles.allows(Chatter.REACTION, "near_miss"), "a race: a near miss spoke")
	_expect(not bubbles.allows(Chatter.AMBIENT), "a race: an ambient line spoke")
	var at := Vector3(320.0, 300.0, 0.0)
	bubbles.project = func(p: Vector3) -> Vector2: return Vector2(p.x, p.y)
	var line := "Hej!"
	_expect(bubbles.say_reaction(at, "", line, "", 0.0, Color.WHITE, 2.0, "bump"), "a race: the shout was not taken")
	var exposure: Dictionary = bubbles.exposure_line(at, func() -> float: return bubbles.chatter.clock)
	bubbles.chatter.hit(50.0)
	_expect(not bubbles.allows(Chatter.REACTION, "bump"), "two shouts inside LOUD_GAP")
	for i in floori(Chatter.read_time(line) / DT):
		bubbles._frame(DT)
		if not bubbles.is_talking(at) or bubbles.layout().is_empty():
			_expect(false, "a race: the accepted shout disappeared after %.1f s" % ((i + 1) * DT))
			break
	bubbles._frame(line.length() / Bubbles.TYPE_RATE + DT)
	_expect(not bubbles.is_talking(at), "a race: the shout never expired")
	_expect(exposure.get("ended", false) and not exposure["spans"].is_empty(), "a race: the shout had no readable exposure")
	bubbles.project = Callable()
	bubbles.chatter.clock += Chatter.LOUD_GAP + 1.0
	bubbles.chatter.hit(50.0)
	_expect(bubbles.allows(Chatter.REACTION, "bump"), "no shout after LOUD_GAP")
	bubbles.chatter.hit(5.0)
	bubbles.chatter._hit_kmh = 5.0
	_expect(not bubbles.allows(Chatter.REACTION, "bump"), "a 5 km/h scrape drew a shout")
	_reset()
	speed = 60.0
	# A quest line and a police line show at speed; a third makes room, never 3 on screen.
	speed = SLOW_KMH
	for s in roundi(10.0 / DT):
		bubbles._frame(DT)
	var amb := func() -> Vector3: return Vector3(9, 2, 0)
	_expect(bubbles.say_ambient(amb, "", "Hej", "Hey"), "crawling: an ambient line was dropped")
	speed = 60.0
	var q1 := func() -> Vector3: return Vector3(1, 2, 0)
	var q2 := func() -> Vector3: return Vector3(2, 2, 0)
	_expect(bubbles.say(q1, "Seba", "Ej!", "Hey!"), "60 km/h: a quest line was dropped")
	_expect(bubbles.say(q2, "Policja", "Stój!", "Stop!", 3.5, Color.WHITE, 2.6, Chatter.POLICE), "60 km/h: a police line was dropped")
	_expect(bubbles.count() == 2, "quest + police with an ambient up: %d on screen (want 2)" % bubbles.count())
	_expect(not bubbles.is_talking(amb), "the ambient bubble did not make room for the quest line")
	print("60 km/h, 30 s: 0 city lines; quest and police show and make room (2 on screen)")
	var street := Chatter.new()
	street.street_view = true
	var director := Messages.new()
	for kmh: float in [15.0, 15.01, 40.0, 40.01]:
		street.sense(false, kmh, false)
		director.tick(60.0, Messages.FREE, kmh)
		var verdict := director.request({"channel": "bubble", "street": true, "priority": Messages.AMBIENT,
				"text_pl": "Jeszcze kebab!", "text_en": "One more kebab!"})
		_expect(street.allows(Chatter.AMBIENT) == (verdict == Messages.SHOW), "street policy and budget disagree at %.2f" % kmh)
		_expect((verdict == Messages.SHOW) == (kmh <= 40.0), "wrong street limit at %.2f" % kmh)
		director.clear()
	_expect(is_equal_approx(Chatter.pass_lead(40.0 / 3.6, Messages.SPEECH_IN + Messages.SPEECH_OUT), 38.0), "40 km/h needs 38 m ahead")
	_expect(Chatter.pass_lead(80.0 / 3.6, Messages.SPEECH_IN + Messages.SPEECH_OUT) > Chatter.PASS_RANGE,
			"an oncoming speaker cannot use the stationary closing distance")


## Build 20 plan v3: no reaction or ambient line in a new player's first driving seconds, a quest's
## line still shows; a bump's shout comes once they are past it.
func _new_player() -> void:
	_reset()
	speed = 10.0
	bubbles.chatter.new_player = true
	var a := func() -> Vector3: return Vector3.ZERO
	_expect(not bubbles.say_ambient(a, "", "Hej", "Hey"), "new player: an ambient line showed")
	bubbles.chatter.hit(30.0)
	_expect(not bubbles.allows(Chatter.REACTION, "bump"), "new player: a bump drew a shout")
	_expect(bubbles.say(a, "Klient", "Jedziemy?", "Shall we?"), "new player: a quest line was dropped")
	bubbles.chatter.new_player = false
	bubbles.chatter.clock += 30.0
	bubbles.chatter.hit(30.0)
	_expect(bubbles.allows(Chatter.REACTION, "bump"), "past the new-player quiet: no shout")


## A knock ends slow, touching and on the gas: that is "struggling", and it used to silence the very driver
## who was hit. The first knock is answered and read to its end; pushing on is not.
func _knock_then_struggle() -> void:
	var c := Chatter.new()
	c.street_view = true
	c.clock = 100.0
	c.hit(30.0)
	c.sense(true, 3.0, false)
	_expect(c.allows(Chatter.REACTION, 0, "bump"), "street view: a knock that left the car pressing drew no answer")
	c.admitted(Chatter.REACTION, "bump")
	c.clock += 2.5
	c.sense(true, 0.0, false)
	_expect(c.street_open(Chatter.REACTION, "bump", true), "street view: struggling cut an answer short")
	_expect(not c.street_open(Chatter.AMBIENT, "", true), "street view: an ambient line spoke on over a struggling car")
	c.clock += 60.0
	c.sense(true, 0.0, false)
	c.hit(30.0)
	_expect(not c.allows(Chatter.REACTION, 0, "bump"), "street view: pushing on from a struggle drew a shout")


func _cards() -> void:
	_reset()
	card = true
	speed = 10.0
	var a := func() -> Vector3: return Vector3.ZERO
	_expect(not bubbles.say_ambient(a, "", "Hej", "Hey"), "a card up: an ambient line showed")
	_expect(bubbles.say(a, "Klient", "Jedziemy?", "Shall we?"), "a card up: a quest line was dropped")
	var c: Chatter = bubbles.chatter
	var before: Array = c.shown.duplicate()
	c.tick(c.gap())
	_expect(bubbles.panel_busy() and not bubbles.say(a, "Klient", "Jedziemy?", "Shall we?"),
			"the portrait panel admitted a duplicate")
	_expect(not bubbles.say_reaction(a, "", "Ej!") and c.shown == before,
			"a duplicate or a shout rejected by the portrait panel counted as shown")
	bubbles.clear()
	_expect(bubbles.say_reaction(a, "", "Ej!"), "a rejected line spent the reaction budget")


func _levels() -> void:
	var want := [8.0, 4.0, 2.5]
	for level in 3:
		_reset(level)
		speed = SLOW_KMH
		_run(60.0, 0.25)
		var shortest := INF
		for i in range(1, news.size()):
			shortest = minf(shortest, float(news[i][0]) - float(news[i - 1][0]))
		_expect(absf(bubbles.chatter.gap() - want[level]) < 0.01, "level %d: gap %.1f (want %.1f)" % [level, bubbles.chatter.gap(), want[level]])
		_expect(shortest >= want[level] - DT * 0.5, "level %d: two bubbles %.1f s apart (want ≥ %.1f)" % [level, shortest, want[level]])
		print("level %s: %d bubbles in 60 s, shortest gap %.1f s" % [Chatter.LEVEL_NAMES[level], news.size(), shortest])
	var street := Chatter.new()
	street.street_view = true
	for kmh: float in [15.0, 15.01, 40.0]:
		street.clock += 30.0
		street.sense(false, kmh, false)
		var gap := 5.0 if kmh <= 15.0 else 15.0
		_expect(street.allows(Chatter.AMBIENT), "street voice unavailable at %.2f km/h" % kmh)
		street.admitted(Chatter.AMBIENT, "")
		street.clock += gap - 0.01
		_expect(not street.allows(Chatter.AMBIENT), "street gap is too short at %.2f km/h" % kmh)
		street.clock += 0.02
		_expect(street.allows(Chatter.AMBIENT) and not street.allows(Chatter.AMBIENT, 1),
				"street gap did not reopen with an empty screen")


## F 2026-11-05: a line stays up as long as it takes to read, so longer text lives longer.
func _reading_time() -> void:
	var short := Chatter.read_time("Hej!")
	var long := Chatter.read_time("Przepraszam, czy mógłby Pan podrzucić mnie pod Pałac Kultury, bo spieszę się na pociąg do Gdańska?")
	_expect(short >= Chatter.READ_MIN, "reading time: a short line %.1f s (want ≥ %.1f)" % [short, Chatter.READ_MIN])
	_expect(long > short + 3.0, "reading time: a long line %.1f s is not clearly longer than a short one %.1f s" % [long, short])
	_expect(Chatter.read_time("x".repeat(2000)) <= Chatter.READ_MAX * 1.26, "reading time: no cap")
	var scale_ := Access.text_scale
	_expect(is_equal_approx(Chatter.street_read("Hej", false), 3.0 * scale_), "parked paper reading floor")
	_expect(is_equal_approx(Chatter.street_read("a".repeat(100), false), 4.5 * scale_), "parked paper reading cap")
	_expect(is_equal_approx(Chatter.street_read("Hej", true), 2.5 * scale_), "passing paper reading time")


func _ride_toasts() -> void:
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var rides := Rides.new()
	rides.hud = hud
	rides.phase = Rides.Phase.RUN
	rides.stage = Rides.Stage.RIDE
	for i in 10:
		rides._drive_note("bump", ["stłuczka", "stłuczki", "bump", "bumps"])
		for s in 2:
			rides._drive_tick(0.125)
	_expect(hud.toasts.is_empty(), "ride: a toast came while still bumping: %s" % [hud.toasts])
	for s in roundi(3.2 / DT):
		rides._drive_tick(DT)
	_expect(hud.toasts.size() == 1, "ride: ten bumps gave %d toasts (want 1): %s" % [hud.toasts.size(), hud.toasts])
	if hud.toasts.size() == 1:
		_expect(hud.toasts[0].contains("stłuczki") and hud.toasts[0].begins_with("−5"), "ride: the merged toast reads \"%s\"" % hud.toasts[0])
		print("ride: ten bumps, one toast: %s" % hud.toasts[0])
	# A penalty, then the ride ends before the merge: no toast.
	hud.toasts.clear()
	hud.toasts_en.clear()
	rides._drive_note("corner", ["zakręt", "zakręty", "fast corner", "fast corners"])
	rides.stage = Rides.Stage.RESULT
	for s in roundi(4.0 / DT):
		rides._drive_tick(DT)
	_expect(hud.toasts.is_empty(), "ride: a drive toast after the ride ended")
	rides.free()
	hud.queue_free()
