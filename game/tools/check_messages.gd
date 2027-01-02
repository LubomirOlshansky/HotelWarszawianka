extends SceneTree
## The message director (messages.gd, docs/design/hud-messages.md, F 2026-11-11: "the game starts
## to be overloaded and the user does not see the game"), with the real hud.gd, bubbles.gd and
## chatter.gd, no map and no game. Checks that:
## - the rules: each channel's lowest shown priority in free roam, a quest, a chase and a scripted
##   moment; the queue (a note waits, comes back after the settle, one every FLUSH_GAP s, the
##   highest first, at most MAX_QUEUED, gone after TTL); the calls (only in free roam, settled,
##   CALL_GAP apart, and not for CALL_QUIET s after a run ended: TD-3's quiet time, which the offers
##   that do not ask the gate read as `quiet`);
## - F's night-race screenshot replayed (a police chase in a race with the COTAM pin, a partner,
##   the radio's news, the app-taxi's GPS line, an easter egg): no radio line, one bubble (the
##   partner's), the COTAM pin shows, the egg waits and shows once the chase is over, no friend's
##   call rings until then;
## - a station the player picked still shows its caption during a chase;
## - two toasts in a row: the second waits until the first was glanced at, then shows;
## - the compact quest card: no empty English line, the hint folds away after its reading time,
##   a hint that only counts (metres, seconds) stays folded, a new hint opens it again;
## - the challenge is a call to action: taller than a chip, the racer's name on it, popping in;
## - the road ahead: no boxes when parked, three ahead of the car when driving; a bubble whose
##   speaker is straight ahead stands off the road when there is room.
##   godot --headless --path game --script res://tools/check_messages.gd

const Access := preload("res://scripts/access.gd")
const Radio := preload("res://scripts/radio.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Messages := preload("res://scripts/messages.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Hud := preload("res://scripts/hud.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Missions := preload("res://scripts/missions.gd")

var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_check_rules()
	_check_reading()
	_check_road_receipt()
	_check_opening_reading()
	_check_one_voice()
	_check_street_slot()
	_check_discovery_decision()
	_check_objective_decision()
	_check_history()
	_check_requests()
	_check_coach_slot()
	_check_identity()
	_check_queue()
	_check_calls()
	await _check_hud()
	if _problems == 0:
		print("check_messages: OK")
		quit(0)
	else:
		print("check_messages: %d problems" % _problems)
		quit(1)


## The same reading slot applies while stopped. A safety alert can retire it.
func _check_road_receipt() -> void:
	var m := Messages.new()
	var displayed := [0]
	var allowed := [true]
	m.caption_displayed.connect(func(_item: Dictionary): displayed[0] += 1)
	var req := {"id":"radar", "channel":"toast", "optional":true, "priority":Messages.INFO, "expires":8.0,
			"text_pl":"51 km/h · Mrugasz!", "text_en":"51 km/h · You blinked!", "availability":func(): return allowed[0]}
	m.tick(2.0, Messages.FREE, 25.0)
	_expect(m.request(req.merged({"probe":true})) == Messages.SHOW and m.queued() == 0 and displayed[0] == 0,
			"an optional road probe defaults to an open slot and never places a caption")
	m.tick(0.1, Messages.FREE, 51.0)
	_expect(m.request(req) == Messages.DEFER and m.next_ready().is_empty() and displayed[0] == 0,
			"a FAST receipt queues without exposure")
	m.tick(6.0, Messages.FREE, 51.0)
	m.set_nav_turn_busy(true)
	m.tick(0.1, Messages.FREE, 25.0)
	_expect(m.next_ready().is_empty(), "a turn holds a road receipt below FAST speed")
	m.set_nav_turn_busy(false)
	m.tick(0.1, Messages.FREE, 25.0)
	var item := m.next_ready()
	_expect(not item.is_empty() and displayed[0] == 0, "a queued receipt releases below FAST before its expiry")
	m.displayed(item)
	m.displayed(item)
	_expect(displayed[0] == 1 and m.spent > 0, "placement charges and counts a road receipt once")
	m.complete(item)
	m.tick(0.1, Messages.FREE, 25.0)
	_expect(m.request(req) == Messages.DEFER, "a road receipt observes the moving caption gap")
	allowed[0] = false
	m.tick(2.0, Messages.FREE, 25.0)
	_expect(m.next_ready().is_empty(), "competing play holds the queued receipt")
	m.withdraw("radar")
	_expect(m.queued() == 0, "losing road admission withdraws a queued receipt")
	allowed[0] = true
	m.tick(0.1, Messages.FREE, 51.0)
	m.request(req)
	m.tick(8.01, Messages.FREE, 25.0)
	_expect(m.next_ready().is_empty() and displayed[0] == 1, "the expired photograph did not appear later")


func _check_coach_slot() -> void:
	var coach := {"id": "brake", "channel": "coach", "priority": Messages.QUEST_LINE, "text_pl": "Hamuj"}
	var pickup := {"id": "pickup", "channel": "toast", "priority": Messages.QUEST_LINE, "text_pl": "Odbierz zamówienie"}
	for kmh: float in [0.0, 25.0]:
		var m := Messages.new()
		m.tick(5.0, Messages.FREE, kmh)
		_expect(m.request(pickup) == Messages.SHOW and m.request(coach) != Messages.SHOW,
				"pickup and the coach cannot be admitted together at %.0f km/h" % kmh)
		m.withdraw("pickup")
		m.tick(1.0, Messages.FREE, kmh)
		_expect(m.request(coach) == Messages.SHOW and m.request(pickup) != Messages.SHOW,
				"the active coach holds another instruction at %.0f km/h" % kmh)
		var retired: Array[String] = []
		m.ended.connect(func(q: Dictionary) -> void: retired.append(str(q.id)))
		var alert := {"channel": "toast", "priority": Messages.ALERT, "text_pl": "Uwaga"}
		_expect(m.request(alert) == Messages.SHOW and "brake" in retired, "a safety alert retires the cue")


## A stopped opening still reads one instruction, with urgent cues and decisions taking priority.
func _check_opening_reading() -> void:
	var m := Messages.new()
	var track := {"channel": "ticker", "priority": Messages.RADIO, "coalesce_key": "track", "text_en": "Music"}
	var host := {"channel": "ticker", "priority": Messages.RADIO, "host": true, "text_en": "Good evening"}
	m.driven = Messages.NEW_PLAYER_S
	_expect(m.request(track) == Messages.SHOW, "automatic track captions normally show")
	m.arm_opening()
	_expect(m._active.is_empty() and m.request(track) == Messages.DROP, "arming clears the stale broadcast before control")
	m.start_control()
	m.control_tick(19.5)
	m.tick(30.0, Messages.FREE)
	_expect(not m.ring_ok(), "a call still waits at 19.5 playable seconds")
	_expect(m.request(track) == Messages.DROP and m.request(host) == Messages.DROP, "stationary skip and paused time preserve automatic broadcast quiet")
	var own := track.duplicate()
	own.priority = Messages.ALERT
	_expect(m.request(own) == Messages.SHOW, "a deliberate station choice gets its caption")
	m.control_tick(0.5)
	_expect(not m.opening_broadcast_quiet() and m.ring_ok(), "twenty playable seconds release the opening clock")
	m.set_opening_phase("pickup")
	_expect(not m.ring_ok(), "the guided pickup holds the ring")
	var pickup := {"id": "pickup", "channel": "toast", "priority": Messages.QUEST_LINE, "text_en": "Pick up at the stand"}
	var objective := {"channel": "panel", "priority": Messages.QUEST_LINE, "text_en": "Go to the door"}
	_expect(m.request(pickup) == Messages.SHOW and m.request(objective) == Messages.DEFER and m._active.size() == 1,
			"two stopped captions share one slot")
	var coach := {"channel": "coach", "priority": Messages.QUEST_LINE, "text_en": "Brake"}
	_expect(m.request(coach) == Messages.SHOW and m._active.size() == 1 and not m.status_instruction_ok(),
			"the driving cue replaces the objective text while the counters stay available")
	m.set_opening_phase("deliver")
	_expect(m._active.is_empty() and m.next_ready().is_empty(), "the next phase withdraws visible and queued directions")
	# K17-1: the status instruction holding the slot must not close its own gate (it blanked and re-asked each frame)
	var hint := {"id": "status_hint", "channel": "toast", "priority": Messages.QUEST_LINE, "text_en": "Stop in the ring"}
	_expect(m.request(hint) == Messages.SHOW and m.status_instruction_ok(), "the status hint in the slot keeps its own gate open")
	m.withdraw("status_hint")
	m.tick(0.1, Messages.FREE, 18.0)
	_expect(m.request(objective) == Messages.SHOW and m.request(pickup) == Messages.DEFER, "the same reading slot applies while moving")
	m.set_opening_receipt(true)
	m.set_opening_phase("")
	_expect(m._active.is_empty() and m.request(track) == Messages.DROP and m.request(objective) == Messages.DROP,
			"the receipt owns attention and extends broadcast quiet after the lesson")
	var safety := {"channel": "toast", "priority": Messages.ALERT, "text_en": "Oncoming car"}
	_expect(m.request(safety) == Messages.SHOW and not m.ring_ok(), "safety may interrupt a decision and a call still waits")
	m.complete(m._active[0])
	m.set_opening_receipt(false)
	_expect(m.request(track) == Messages.SHOW, "the receipt releases automatic captions after the grace period")
	m.opening_active = true
	_expect(not m.attention_ok() and m.ring_ok(), "an active caption takes the reading slot while the ring is eligible")
	m.decision_up = func() -> bool: return true
	m.tick(0.0, Messages.FREE)
	_expect(not m.ring_ok(), "an opening decision holds the ring")
	m.driven = 0.0
	_expect(m.request(host) == Messages.DROP, "the longer existing host quiet still applies")


## Find toasts and notebook notes leave the screen while an opening decision holds attention.
func _check_discovery_decision() -> void:
	for channel: String in ["find", "note"]:
		var m := Messages.new()
		m.opening_active = true
		var decision := [false]
		m.decision_up = func() -> bool: return decision[0]
		m.tick(Messages.SETTLE, Messages.FREE)
		var discovery := {"id": "discovery", "channel": channel, "priority": Messages.INFO,
				"text_pl": "Nowy wpis", "text_en": "New entry"}
		_expect(m.request(discovery) == Messages.SHOW, "%s starts before the call" % channel)
		if m._active.is_empty():
			continue
		m.displayed(m._active[0])
		var spent := m.spent
		decision[0] = true
		m.tick(0.1, Messages.FREE)
		_expect(m._active.is_empty() and m.queued(channel) == 1 and m.next_ready().is_empty(),
				"%s leaves the screen while the decision is up" % channel)
		decision[0] = false
		m.tick(0.1, Messages.FREE)
		var resumed := m.next_ready()
		_expect(resumed.get("id") == "discovery", "%s resumes when the player closes the decision" % channel)
		m.displayed(resumed)
		_expect(m.spent == spent and m.history_size() == 1, "%s resumes without a second reading charge or history entry" % channel)


## A decision pauses the current leg's instruction until the activity withdraws it.
func _check_objective_decision() -> void:
	var m := Messages.new()
	m.opening_active = true
	var decision := [false]
	m.decision_up = func() -> bool: return decision[0]
	var palm := {"channel": "toast", "priority": Messages.QUEST_LINE, "objective_id": "tajny-palm",
			"text_en": "Take the kebab to the Palm"}
	_expect(m.request(palm) == Messages.SHOW, "the current Palm objective starts")
	decision[0] = true
	m.tick(0.1, Messages.FREE)
	_expect(m._active.is_empty() and m.queued("toast") == 1 and m.next_ready().is_empty(), "a decision parks the current objective")
	decision[0] = false
	m.tick(0.1, Messages.FREE)
	_expect(m.next_ready().get("objective_id") == "tajny-palm", "dismissal restores the current leg")
	decision[0] = true
	m.tick(0.1, Messages.FREE)
	m.withdraw("tajny-palm")
	decision[0] = false
	m.tick(0.1, Messages.FREE)
	_expect(m._active.is_empty() and m.next_ready().is_empty(), "ending the leg withdraws the suspended objective")


func _check_rules() -> void:
	var m := Messages.new()
	_expect(Messages.context_of(false, false, false) == Messages.FREE, "nothing on is not free roam")
	_expect(Messages.context_of(true, false, false) == Messages.QUEST, "a quest is not QUEST")
	_expect(Messages.context_of(true, true, false) == Messages.CHASE, "a chase in a quest is not CHASE")
	_expect(Messages.context_of(true, true, true) == Messages.FOCUS, "a scripted moment is not FOCUS")
	# [channel, priority, free, quest, chase, focus]
	var table := [
		["ticker", Messages.RADIO, Messages.SHOW, Messages.DROP, Messages.DROP, Messages.DROP],
		["ticker", Messages.ALERT, Messages.SHOW, Messages.SHOW, Messages.SHOW, Messages.SHOW],
		["toast", Messages.AMBIENT, Messages.SHOW, Messages.DROP, Messages.DROP, Messages.DROP],
		["toast", Messages.INFO, Messages.SHOW, Messages.SHOW, Messages.SHOW, Messages.DROP],
		["note", Messages.INFO, Messages.SHOW, Messages.DEFER, Messages.DEFER, Messages.DEFER],
		["note", Messages.QUEST_LINE, Messages.SHOW, Messages.SHOW, Messages.SHOW, Messages.DEFER],
		["find", Messages.INFO, Messages.SHOW, Messages.SHOW, Messages.DEFER, Messages.DEFER],
	]
	for row: Array in table:
		for c in 4:
			m.tick(0.0, c)
			var got := m.decide(row[0], row[1])
			_expect(got == int(row[2 + c]), "%s at %s in %s: %d, not %d" % [row[0], Messages.PRIORITY_NAMES[row[1]],
					Messages.CONTEXT_NAMES[c], got, row[2 + c]])


func _check_queue() -> void:
	var m := Messages.new()
	m.tick(10.0, Messages.CHASE)
	m.defer("note", Messages.INFO, ["egg 1"], "egg 1")
	m.defer("note", Messages.INFO, ["egg 1"], "egg 1")
	_expect(m.queued() == 1, "the same note queued twice")
	m.defer("note", Messages.QUEST_LINE, ["pin"], "pin")
	_expect(m.next_ready().get("args", []) == ["pin"], "a quest's note held in the queue during the chase")
	_expect(m.next_ready().is_empty(), "an info note left the queue during the chase")
	m.tick(1.0, Messages.FREE)
	_expect(m.next_ready().is_empty(), "the queue spoke before the settle")
	m.tick(Messages.SETTLE, Messages.FREE)
	_expect(m.next_ready().get("args", []) == ["egg 1"], "the waiting note didn't come once the chase was over")
	m.defer("note", Messages.INFO, ["egg 2"], "egg 2")
	_expect(m.next_ready().is_empty(), "two notes inside FLUSH_GAP")
	m.tick(Messages.FLUSH_GAP, Messages.FREE)
	_expect(not m.next_ready().is_empty(), "the second note didn't come after FLUSH_GAP")
	m.tick(0.0, Messages.QUEST)
	for i in Messages.MAX_QUEUED + 3:
		m.defer("note", Messages.INFO if i > 0 else Messages.QUEST_LINE - 1, ["n%d" % i], "n%d" % i)
	_expect(m.queued() == Messages.MAX_QUEUED, "the queue holds %d, not %d" % [m.queued(), Messages.MAX_QUEUED])
	m.tick(Messages.TTL + 1.0, Messages.QUEST)
	_expect(m.queued() == 0, "notes outlived TTL in the queue")
	m.set_nav_turn_busy(true)
	_expect(not m.hold_for_turn("ticker", Messages.RADIO, ["Caption"]) and m.queued() == 0,
			"the turn queue admitted a radio caption the quest already suppresses")


## Spend real captions across channels. Each entry ages out at its own minute boundary.
func _check_reading() -> void:
	var m := Messages.new()
	m.tick(Messages.CALL_SETTLE, Messages.FREE, 40.0)
	_expect(m.attention == Messages.FREE_DRIVE, "40 km/h should still be free driving")
	var eight := "raz dwa trzy cztery pięć sześć siedem osiem"
	var sample := {"channel": "toast", "priority": Messages.INFO, "text_pl": eight}
	_expect(m.request({"channel": "toast", "priority": Messages.AMBIENT, "text_pl": eight + " więcej"}) == Messages.DROP
			and m.queued() == 0, "a ninth moving word or blocked reaction slipped through")
	for i in 4:
		sample.channel = "toast" if i % 2 == 0 else "ticker"
		if m.request(sample) != Messages.SHOW:
			_expect(false, "free driving refused eight words at %d" % m.spent)
			return
		var item: Dictionary = m._active.back()
		_expect(m.spent == i * 8, "reservation charged words before their first visible frame")
		m.displayed(item)
		m.displayed(item)
		m.complete(item)
		m.tick(1.0, Messages.FREE, 20.0)
		if i == 1:
			m.tick(0.0, Messages.QUEST, 20.0)
			_expect(m.attention == Messages.QUEST_DRIVE and m.spent == 16 and m.request(sample) == Messages.DEFER,
					"quest driving did not inherit the last 16 words")
			m.discard_channel("ticker")
			m.tick(0.0, Messages.FREE, 20.0)
	_expect(m.spent == 32 and not m.attention_ok() and m.ring_ok() and m.request(sample) == Messages.DEFER,
			"at 32 words the caption waits and ring admission is open")
	m.tick(55.9, Messages.FREE, 20.0)
	_expect(m.spent == 32 and m.queued() == 0 and m.call_ok(),
			"the full budget survives until the minute rolls and a settled caller can ring")
	m.tick(0.2, Messages.FREE, 20.0)
	_expect(m.spent == 24 and m.attention_ok(), "the rolling minute failed to release just the oldest charge")
	m.tick(0.0, Messages.FREE, 41.0)
	_expect(m.attention == Messages.FAST and m.call_ok() and m.request(sample) != Messages.SHOW,
			"fast driving admits the call and holds the optional caption")
	_expect(m.request({"channel": "toast", "priority": Messages.QUEST_LINE, "words": 20}) == Messages.SHOW,
			"fast driving suppressed a necessary instruction")
	m.clear()
	m.tick(Messages.WINDOW, Messages.FREE, 20.0)
	m.tick(1.9, Messages.FREE, 2.0)
	var long_note := {"channel": "note", "priority": Messages.INFO, "words": 90}
	_expect(m.attention == Messages.FREE_DRIVE and m.request(long_note) == Messages.DEFER,
			"brief braking opened the stopped budget")
	m.tick(0.2, Messages.FREE, 2.0)
	var note := m.next_ready()
	_expect(m.attention == Messages.STOPPED and not note.is_empty(), "a long note did not come through after two seconds stopped")
	m.displayed(note)
	_expect(m.spent == 90 and m.request(sample) != Messages.SHOW, "stopped reading exceeded its 90 words")
	m.clear()
	m.tick(Messages.WINDOW, Messages.FREE, 3.0)
	_expect(m.spent == 0 and m.attention == Messages.FREE_DRIVE, "3 km/h remained stopped")
	for context: int in [Messages.CHASE, Messages.FOCUS]:
		m.tick(0.0, context, 0.0)
		_expect(m.attention == Messages.QUIET and m.request(sample) != Messages.SHOW, "incidental reading in quiet")
		_expect(m.request({"channel": "toast", "priority": Messages.ALERT}) == Messages.SHOW, "alert was held back")
		m.clear()


## A reservation may still disappear. Keep the full pair once, when shown or finally missed.
func _check_history() -> void:
	var m := Messages.new()
	m.tick(1.0, Messages.FREE, 60.0)
	var radio := {"channel": "ticker", "priority": Messages.RADIO, "station": "KEBAB FM",
			"short": ["Skrót", "Short"], "full_pl": "Cała audycja", "full_en": "Full broadcast"}
	_expect(m.request(radio) == Messages.DEFER and m.history_size() == 0, "counted a pending broadcast as missed")
	m.tick(Messages.EXPIRY.ticker, Messages.FREE, 60.0)
	_expect(m.history_size() == 1 and m.unseen == 1, "budget expiry lost a broadcast")
	if m.history_size() > 0:
		var entry := m.history_at(0)
		_expect(not entry.seen and entry.channel == "ticker" and entry.speaker == "KEBAB FM"
				and entry.full_pl == radio.full_pl and entry.full_en == radio.full_en, "missed broadcast lost station or full words")
	for i in Messages.MAX_QUEUED:
		m.request({"channel": "toast", "text_pl": str(i)})
	_expect(m.request(radio) == Messages.DROP and m.unseen == 2 and m.history_at(0).full_en == radio.full_en,
			"budget queue overflow lost the dropped full caption")
	m.clear()
	m.tick(1.0, Messages.FREE, 20.0)
	m.set_nav_turn_busy(true)
	m.request({"channel": "toast", "text_pl": "Jeden", "expires": 1.0})
	m.request({"channel": "toast", "text_pl": "Dwa", "id": "withdrawn"})
	m.withdraw("withdrawn")
	m.request(radio)
	m.tick(1.0, Messages.FREE, 20.0)
	m.set_nav_turn_busy(false)
	var line := m.next_ready()
	m.displayed(line)
	m.displayed(line)
	m.complete(line)
	_expect(m.history_size() == 4 and m.unseen == 3 and m.history_at(0).seen and m.history_at(0).full_pl == radio.full_pl
			and m.history_at(1).full_pl == "Jeden", "turn hold, withdrawal or repeat display counted incorrectly")
	m.tick(Messages.STOP_TIME, Messages.FREE)
	for request: Dictionary in [{"channel": "coach", "priority": Messages.QUEST_LINE, "text_pl": "Tap"},
			{"channel": "bubble", "priority": Messages.AMBIENT, "text_pl": "Hey"}]:
		_expect(m.request(request) == Messages.SHOW, "history exclusion fixture never showed")
		var item: Dictionary = m._active.back()
		m.displayed(item)
		m.complete(item)
	_expect(m.history_size() == 4, "coach or ambient reaction entered history")
	for i in 35:
		m.request({"channel": "panel", "speaker": "Mati", "priority": Messages.ALERT, "text_pl": str(i)})
		var item: Dictionary = m._active.back()
		m.displayed(item)
		m.complete(item)
	_expect(m.history_size() == 30 and m.unseen == 0 and m.history_at(0).speaker == "Mati", "history limit or unseen eviction failed")
	for i in m.history_size():
		_expect(m.history_at(i).full_pl == str(34 - i), "history out of order after wrap at %d" % i)
	m.tick(Messages.WINDOW, Messages.FREE, 20.0)
	for i in 3:
		m.request({"channel": "toast", "text_pl": str(i), "words": Messages.BURST + 1, "expires": 1.0})
	m.request({"channel": "note", "text_pl": "Only waiting for space", "occupied": true, "expires": 1.0})
	m.tick(1.0, Messages.FREE, 20.0)
	_expect(m.unseen == 3 and m.history_at(0).full_pl == "2", "burst losses out of order or placement-only expiry counted")


## The director owns one waiting list, including still-relevant tracks and objective instructions.
func _check_requests() -> void:
	var m := Messages.new()
	m.tick(Messages.CALL_SETTLE, Messages.FREE, 20.0)
	m.set_nav_turn_busy(true)
	_expect(m.attention == Messages.QUIET and not m.call_ok() and m.request({"channel": "call"}) == Messages.DEFER,
			"the turn hush let a call ring")
	var track := {"channel": "ticker", "priority": Messages.RADIO, "coalesce_key": "track", "text_pl": "First"}
	m.request(track)
	track.text_pl = "Second"
	m.request(track)
	_expect(m.queued() == 1 and m.spent == 0 and m.next_ready().is_empty(), "multiple tracks queued or a hidden one charged")
	m.set_nav_turn_busy(false)
	var newest := m.next_ready()
	_expect(newest.get("text_pl") == "Second" and m.call_ok(), "the latest track or call failed to resume")
	m.displayed(newest)
	m.complete(newest)
	var toast := {"id": "later", "channel": "toast", "priority": Messages.INFO, "text_pl": "Next"}
	_expect(m.request(toast) == Messages.DEFER, "unrelated captions had no gap")
	m.tick(Messages.CAPTION_GAP - 0.1, Messages.FREE, 20.0)
	_expect(m.next_ready().is_empty(), "caption gap was short")
	m.tick(0.2, Messages.FREE, 20.0)
	_expect(m.next_ready().get("id") == "later", "caption gap never opened")
	m.withdraw("later")
	_expect(m._active.is_empty() and m.spent == 1, "withdrawing a hidden reservation spent words")
	m.tick(0.0, Messages.FREE, 60.0)
	m.request({"channel": "ticker", "priority": Messages.RADIO, "text_pl": "Old news"})
	m.request({"id": "brief", "channel": "toast", "priority": Messages.INFO, "expires": 1.0})
	m.tick(1.0, Messages.FREE, 60.0)
	_expect(m.queued() == 1, "an explicit expiry was ignored")
	m.tick(9.0, Messages.FREE, 60.0)
	_expect(m.queued() == 0, "radio news outlived ten seconds")
	m.tick(0.0, Messages.FOCUS)
	var objective := {"channel": "note", "priority": Messages.QUEST_LINE, "objective_id": "stage", "text_pl": "Old"}
	m.request(objective)
	objective.text_pl = "New"
	m.request(objective)
	m.tick(Messages.TTL + 1.0, Messages.FOCUS)
	_expect(m.queued() == 1, "an objective expired or stacked up instead of being replaced")
	m.tick(0.0, Messages.FREE)
	_expect(m.next_ready().get("text_pl") == "New", "the obsolete instruction replayed")
	for i in 4:
		m.request({"channel": "panel", "text_pl": str(i), "objective_id": "stage", "priority": Messages.QUEST_LINE})
	_expect(m.pending_dialogue() == 2, "more than two pending lines for a speaker")
	m.withdraw("stage")
	_expect(m.queued() == 0 and m._active.is_empty(), "stage withdrawal left its instruction or dialogue behind")
	m.tick(0.0, Messages.QUEST)
	for entry: String in ["A", "B"]:
		m.request({"channel": "note", "coalesce_key": "places", "text_pl": entry})
	_expect(m.queued() == 1 and "A" in m._queue[0].text_pl and "B" in m._queue[0].text_pl,
			"coalescing lost a discovery")
	m.tick(Messages.DISCOVERY_WINDOW + 0.1, Messages.QUEST)
	m.request({"id": "last", "channel": "note", "coalesce_key": "places", "text_pl": "C"})
	_expect(m.queued() == 2, "a later discovery joined an old group")
	m.withdraw("last")
	_expect(m.queued() == 1, "withdraw failed to remove just one pending message")


## Requests are Dictionaries, which Array.has/erase compare by value: a copy with the same words (or a
## second line built from the same data) must never stand for, retire or charge the live one.
func _check_identity() -> void:
	var m := Messages.new()
	m.tick(Messages.CALL_SETTLE, Messages.FREE, 0.0)
	m.request({"id": "one", "channel": "panel", "priority": Messages.QUEST_LINE, "text_pl": "Same", "text_en": "Same"})
	_expect(m._active.size() == 1, "the stopped panel line was not shown")
	if m._active.size() != 1:
		return
	var live: Dictionary = m._active[0]
	var twin: Dictionary = live.duplicate(true)
	m.displayed(twin)
	_expect(not live.seen and m.spent == 0, "a copy of a line marked the live one seen")
	m.complete(twin)
	_expect(m._active.size() == 1 and is_same(m._active[0], live), "a copy of a line retired the live one")
	var queued := {"channel": "toast", "priority": Messages.INFO, "text_pl": "Twin", "text_en": "Twin"}
	var other := {"channel": "toast", "priority": Messages.INFO, "text_pl": "Twin", "text_en": "Twin"}
	m._queue.append(queued)
	m._queue.append(other)
	m._remove(other)
	_expect(m._queue.size() == 1 and is_same(m._queue[0], queued), "removing a line took its twin from the queue")
	m._queue.clear()
	m.complete(live)
	_expect(m._active.is_empty(), "the live line never completed")
	# Reversing: a negative speed is the same attention as its size, and the fast path must hold.
	var r := Messages.new()
	r.tick(Messages.CALL_SETTLE, Messages.FREE, 30.0)
	var state := r.attention
	r.tick(0.1, Messages.FREE, -30.0)
	_expect(r.attention == state and r._kmh == 30.0, "reversing changed the reading state")


func _check_calls() -> void:
	var m := Messages.new()
	m.tick(1.0, Messages.FREE)
	_expect(not m.call_ok(), "a call may ring in the first seconds")
	m.tick(Messages.CALL_SETTLE, Messages.FREE)
	_expect(m.call_ok(), "no call may ring in free roam")
	for c in [Messages.QUEST, Messages.CHASE, Messages.FOCUS]:
		m.tick(0.0, c)
		_expect(not m.call_ok(), "a call may ring in %s" % Messages.CONTEXT_NAMES[c])
	m.tick(0.0, Messages.FREE)
	_expect(not m.call_ok(), "a call may ring the moment a chase ended")
	m.tick(Messages.CALL_SETTLE, Messages.FREE)
	_expect(m.call_ok(), "no call after the settle")
	m.call_rang()
	m.tick(Messages.CALL_GAP - 1.0, Messages.FREE)
	_expect(not m.call_ok(), "two calls inside CALL_GAP")
	m.tick(1.0, Messages.FREE)
	_expect(m.call_ok(), "no call after CALL_GAP")
	# TD-3 (F 2026-11-15): the quiet time after a finish holds the gate, whatever else it says.
	_expect(not m.quiet(), "the quiet time is on before anything finished")
	m.finished()
	_expect(m.quiet() and not m.call_ok(), "a call may ring the moment a run ended")
	m.tick(Messages.CALL_QUIET - 1.0, Messages.FREE)
	_expect(m.quiet() and not m.call_ok(), "a call may ring inside CALL_QUIET after a finish")
	m.tick(1.0, Messages.FREE)
	_expect(not m.quiet() and m.call_ok(), "no call after the quiet time")
	# F 2026-11-19 ("a few calls in 10 seconds"; "1 minute between calls is too fast"): the gap is
	# at least two minutes and counts from the call's end; every card spaces the next offer; a no
	# makes the next call wait longer, two no's longer still, an answer resets it.
	_expect(Messages.CALL_GAP >= 120.0 and Messages.OFFER_SPACING >= 20.0, "the gap or the spacing is too short")
	_expect(Messages.DECLINE_GAP > Messages.CALL_GAP and Messages.DECLINE_MAX >= Messages.DECLINE_GAP, "a no doesn't slow the calls")
	m.call_rang()
	m.tick(60.0, Messages.FREE)
	m.call_closed(false)  # rang a minute, then turned down
	_expect(m.declines == 1 and not m.call_ok(), "a call may ring right after a no")
	_expect(m.call_far(), "a call right after a no counts as near")
	m.tick(Messages.CALL_GAP + 1.0, Messages.FREE)
	_expect(not m.call_ok() and m.offer_ok(), "after a no the next call waits only CALL_GAP (or offers wait for it)")
	m.tick(Messages.DECLINE_GAP - Messages.CALL_GAP, Messages.FREE)
	_expect(m.call_ok(), "no call DECLINE_GAP after a no")
	_expect(not m.call_far(), "a call that may ring counts as far off")
	m.call_rang()
	m.call_closed(false)
	_expect(m.declines == 2 and is_equal_approx(m.gap_now(), Messages.DECLINE_MAX), "two no's don't wait DECLINE_MAX")
	m.call_rang()
	m.call_closed(true)
	_expect(m.declines == 0 and is_equal_approx(m.gap_now(), Messages.CALL_GAP), "an answer doesn't reset the no's")
	m.tick(Messages.CALL_GAP + 1.0, Messages.FREE)
	m.card_seen()  # any card, a result or a ride request
	m.tick(Messages.OFFER_SPACING - 1.0, Messages.FREE)
	_expect(not m.offer_ok() and not m.call_ok(), "an offer or a call came inside OFFER_SPACING of a card")
	m.tick(1.0, Messages.FREE)
	_expect(m.offer_ok() and m.call_ok(), "nothing may come after the spacing")
	# The rescue pill counts from its ring and is never a no.
	m.call_rang(false)
	m.call_closed(false)
	_expect(m.declines == 0, "the rescue pill counted as a no")


func _tick(hud: CanvasLayer, b: Control, seconds: float) -> void:
	var t := 0.0
	while t < seconds - 0.001:
		if hud._dirty:
			hud._layout()  # normally deferred between frames
		hud._frame(0.1)
		b._frame(0.1)
		t += 0.1


## Waiting toasts keep their rank, but still have to qualify when space opens.
func _check_toasts(hud: Hud, b: Bubbles) -> void:
	hud.clear_all()
	hud.toast("Alert", "", Messages.ALERT)
	var hold := hud._toast_left
	hud.toast("Info")
	_tick(hud, b, Messages.TOAST_GLANCE + 0.2)
	hud.toast("Later info")
	_expect(hud._toast.text == "Alert" and hud._toast_left >= hold - Messages.TOAST_GLANCE - 0.3,
			"an INFO toast shortened an alert, before or after the glance")
	_tick(hud, b, hud._toast_left + 0.2)
	_expect(hud._toast.text == "Info" and hud._toast_box.visible, "a waiting INFO toast did not resume")
	for context: int in [Messages.CHASE, Messages.FOCUS]:
		hud.clear_all()
		hud.toast("Alert", "", Messages.ALERT)
		hud.toast("Flavour", "", Messages.AMBIENT)
		_expect(hud.messages.queued("toast") == 0, "ambient flavour queued behind an alert")
		hud.toast("News", "", Messages.RADIO)
		_expect(hud.messages.queued("toast") == 1, "an eligible toast failed to wait for an alert")
		if context == Messages.CHASE:
			hud.set_koguty(1, 1)
		hud.set_hush(context == Messages.FOCUS)
		_tick(hud, b, hold + 0.3)
		_expect(hud.messages.context == context and hud._toast.text not in ["News", "Flavour"] and hud.messages.queued("toast") == 0,
				"a queued flavour toast survived in " + Messages.CONTEXT_NAMES[context])
		hud.set_hush(false)
	hud.clear_all()
	hud.toast("Alert", "", Messages.ALERT)
	hud.toast("Stale")
	hud.messages.tick(Messages.TOAST_TTL + 0.1, Messages.FREE)
	hud.dismiss_toast("Alert")
	_tick(hud, b, 0.2)
	_expect(hud._toast.text != "Stale" and hud.messages.queued("toast") == 0, "an expired toast replayed")


## Three discoveries in a quest need three uninterrupted reading windows after the settle.
func _check_notes(hud: Hud, b: Bubbles) -> void:
	hud.clear_all()
	hud.show_status("Quest", "", "", "", 0.0, Color.WHITE)
	for title: String in ["District", "Egg", "Tape"]:
		hud.show_note(title, "Found", Color.WHITE)
	hud.hide_status()
	_tick(hud, b, Messages.SETTLE + 0.5)
	for title: String in ["District", "Egg", "Tape"]:
		_expect(hud._note_title.text == title and hud._note.visible, "missing deferred note " + title)
		_tick(hud, b, hud._note_left - 0.3)
		_expect(hud._note_title.text == title and hud._note.visible, "a waiting note overwrote " + title)
		_tick(hud, b, 0.6)
	_expect(hud.messages.queued() == 0 and not hud._note.visible, "finished notes did not drain")

	hud.show_status("Quest", "", "", "", 0.0, Color.WHITE)
	hud.show_note("Egg 1/3", "First", Color.WHITE, Messages.INFO, "Eggs", "Palm")
	_tick(hud, b, Messages.DISCOVERY_WINDOW - 0.3)
	hud.show_note("Egg 2/3", "Second", Color.WHITE, Messages.INFO, "Eggs", "Pigeons")
	_tick(hud, b, Messages.DISCOVERY_WINDOW + 0.2)
	hud.show_note("Egg 3/3", "Third", Color.WHITE, Messages.INFO, "Eggs", "Lift")
	hud.hide_status()
	_tick(hud, b, Messages.SETTLE + 0.5)
	_expect("Palm" in hud._note_body.text and "Pigeons" in hud._note_body.text and not "Lift" in hud._note_body.text,
			"a burst did not keep both discovery names or took a later find too")
	_tick(hud, b, hud._note_left + 0.4)
	_expect(hud._note_body.text == "Third" and hud.messages.queued() == 0, "a later find was lost or the burst replayed")
	hud.clear_all()
	hud.show_note("Tape", "A", Color.WHITE)
	hud.show_note("Tape", "B", Color.WHITE)
	_expect("A" in hud._note_body.text and "B" in hud._note_body.text and hud.messages.queued() == 0,
			"live discoveries of the same kind did not combine")
	hud.clear_all()
	hud.show_status("Quest", "", "", "", 0.0, Color.WHITE)
	hud.show_note("District", "Old town", Color.WHITE)
	hud.hide_status()
	_tick(hud, b, 0.2)
	hud.show_note("District", "New town", Color.WHITE)
	_expect(not hud._wants.get(hud._note, false), "a discovery bypassed its waiting group during the settle")
	_tick(hud, b, Messages.SETTLE + 0.3)
	_expect("Old town" in hud._note_body.text and "New town" in hud._note_body.text,
			"the settle split a single burst into separate notes")
	hud.clear_all()


## The search's bar empties by about 0.002 a frame: it must be drawn again as it adds up (it stood full
## for the whole search until 2026-12-23).
func _check_slow_bar(hud: Hud) -> void:
	var draws := [0]
	var count := func() -> void: draws[0] += 1
	hud.police_pill("SZUKAJĄ CIĘ", "SEARCHING", 1.0, 2)
	await process_frame
	await process_frame
	hud._police_gap.draw.connect(count)
	for k in 12:
		hud.police_pill("SZUKAJĄ CIĘ", "SEARCHING", 1.0 - 0.002 * k, 2)
		await process_frame
	hud._police_gap.draw.disconnect(count)
	_expect(draws[0] >= 3, "the police search's bar was drawn %d times while it emptied by 0.022" % draws[0])
	hud.police_pill("", "")


func _check_hud() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	vp.disable_3d = true
	root.add_child(vp)
	var hud: CanvasLayer = Hud.new()
	vp.add_child(hud)
	var b: Control = Bubbles.new()
	b.pt = hud.pt
	b.project = func(p: Vector3) -> Vector2: return Vector2(p.x, p.y)
	hud.add_speech(b)
	hud.chatter = b.chatter
	await process_frame
	await _check_slow_bar(hud)
	hud.process_mode = Node.PROCESS_MODE_DISABLED  # the check moves the clocks itself
	b.process_mode = Node.PROCESS_MODE_DISABLED
	var pt: float = hud.pt
	var mid := Vector2(vp.size) * 0.5
	_tick(hud, b, Messages.CALL_SETTLE + 1.0)
	_expect(hud.call_ok(), "hud: no call may ring in free roam")

	var main := preload("res://scripts/main.gd").new()
	var jobs := preload("res://scripts/jobs.gd").new()
	main.hud = hud
	main.jobs = jobs
	jobs.hud = hud
	main.activities.add(jobs)
	var order := {"id": "food", "at": Vector2.ONE, "order": true}
	main.quest_pin = order
	jobs.pickup_status(980, false)
	_tick(hud, b, 0.2)
	_expect(hud.messages.context == Messages.QUEST and hud._status.visible and hud._status_abort.visible, "pickup status and ✕")
	hud.press_abort()
	jobs.pickup_status(975, false)
	_expect(hud.abort_armed() and main.quest_pin == order, "metre updates preserve the first tap")
	hud.press_abort()
	_expect(not hud.abort_armed() and main.quest_pin.is_empty() and not jobs._status_up, "second tap cancels the pickup")
	main.quest_pin = order
	jobs.pickup_status(25, false)
	hud.press_abort()
	var other := preload("res://scripts/activity.gd").new()
	other.hud = hud
	main.activities.add(other)
	other.start()
	other.status("TEST", "", "", ["", ""], 0.0)
	main.quest_pin = {}
	_expect(not hud.abort_armed() and hud._status_title.text == "TEST", "another run takes status and disarms pickup")
	other.hide_status()
	other.free()
	hud.abort_pressed.disconnect(main.activities.abort)
	main.free()
	jobs.free()
	hud.clear_all()
	hud.show_status("Personal shopper", "1:00", "100 m", "", 0.0, Color.CYAN, "1/3")
	_tick(hud, b, 0.2)
	hud.find_toast("New entry")
	_tick(hud, b, Messages.TOAST_GLANCE + 0.2)
	_expect(hud.messages.context == Messages.QUEST and hud.messages.queued() == 0 and hud._toast.text == "New entry",
			"C17: the shopper's progress badge deferred a notebook find")
	hud.clear_all()

	var fresh := Messages.new()
	_expect(fresh.new_player_quiet(), "a fresh session is not in the new-player quiet")
	fresh.driven = Messages.NEW_PLAYER_S
	_expect(not fresh.new_player_quiet(), "the new-player quiet never ends")
	# Astra review v3 F14: the guided first minute drops the radio's own lines in free roam too.
	hud.hide_status()
	hud.clear_all()
	hud.messages.guided = true
	hud.ticker("87,3 KEBAB FM:  Nowy kawałek.", Color("#ff5fc8"), "")
	_expect(not hud._wants.get(hud._ticker, false), "a radio line showed in the guided first minute")
	hud.messages.guided = false
	hud.clear_all()
	# Build 20 plan v3: the first hour is all quests; the host's "what is on" line (INFO) shows in a
	# quest, his jokes (RADIO) do not.
	hud.hide_status()
	hud.clear_all()
	hud.show_status("Personal shopper", "1:00", "100 m", "", 0.0, Color.CYAN, "1/3")
	_tick(hud, b, 0.2)
	hud.ticker("87,3 KEBAB FM:  Dowcip.", Color("#ff5fc8"), "")
	_expect(not hud._wants.get(hud._ticker, false), "a host joke showed in a quest")
	hud.announcement("87,3 KEBAB FM:  Dziś kawowa rejwa na Chmielnej.", Color("#ff5fc8"), Messages.INFO)
	_expect(hud._wants.get(hud._ticker, false), "the host's what's-on line was dropped in a quest")
	hud.clear_all()

	# F's night race (IMG_7733): the race's status with its position, the police chase's pill and
	# koguty, the COTAM pin, the partner's line, the radio's news, the GPS joke and an easter egg.
	hud.show_status("PARKING POD NARODOWYM · WYŚCIG", "", "2523 m", "Bądź pierwszy", 0.0, Color("#38f6ff"), "2/9", {},
			"Be first there", true)
	_expect(hud.context_now() == Messages.CHASE, "C17: an explicitly marked race did not use chase message rules")
	hud.set_koguty(1, 1)
	hud.police_pill("UCIEKAJ", "GET AWAY", 0.3, 1)
	_tick(hud, b, 0.2)
	_expect(hud.messages.context == Messages.CHASE, "the night race with the police isn't a chase (%s)" % Messages.CONTEXT_NAMES[hud.messages.context])
	hud.ticker("87,3 KEBAB FM:  Aleje Jerozolimskie: stłuczka.", Color("#ff5fc8"), "Aleje Jerozolimskie: a fender bender.")
	_expect(not hud._wants.get(hud._ticker, false), "the radio's news showed in the chase")
	hud.announcement("87,3 KEBAB FM:  Dziś kawowa rejwa na Chmielnej.", Color("#ff5fc8"), Messages.INFO)
	_expect(not hud._wants.get(hud._ticker, false), "the host's what's-on line showed in the chase (dialogue.gd holds it)")
	hud.show_note("COTAM · WNRC", "📍 Parking pod Narodowym. Kto pierwszy, ten lepszy.", Color("#38f6ff"), Messages.QUEST_LINE)
	_expect(hud._wants.get(hud._note, false), "the COTAM pin (the quest's own message) waited in the chase")
	hud.show_note("SEKRET 2/5 · EASTER EGG", "Gołębie na placu Defilad", Color("#ff4fd8"))
	_expect(hud._note_title.text == "COTAM · WNRC", "an easter egg took the pin's place in the chase")
	_expect(hud.messages.queued() == 1, "the easter egg isn't waiting in the queue")
	hud.ambient_toast("Ładny wieczór", "Nice evening")
	_expect(not hud._wants.get(hud._toast_box, false), "a flavour toast showed in the chase")
	var partner := Vector3(mid.x + 300.0, mid.y + 200.0, 0.0)
	var taxi := Vector3(mid.x - 300.0, mid.y - 100.0, 0.0)
	b.say(partner, "Darek „Bawarka”", "Pierwszy na miejscu stawia.", "First one there buys.")
	_expect(not b.say_ambient(taxi, "Łuber", "GPS kazał tu stanąć.", "The GPS said to stop here."),
			"the app-taxi's GPS line (ambient) showed in the chase")
	_expect(not b.say_reaction(taxi, "Kierowca", "Ej!", "Hey!"), "a driver's shout showed in the chase")
	b.say(Vector3(mid.x, mid.y + 250.0, 0.0), "Policja", "Proszę się zatrzymać!", "Please stop!", 3.5, Color("#8fb0ff"), 2.6, Chatter.POLICE)
	_expect(b.count() == 1, "%d bubbles in the chase (one voice at a time)" % b.count())
	_expect(not hud.call_ok(), "a friend's call may ring in the chase")
	hud.radio_touched()
	hud.ticker("Unrelated", Color.WHITE)
	_expect(not hud._wants.get(hud._ticker, false), "a radio touch promoted an unrelated ticker")
	hud.track_caption("87,3 KEBAB FM", Color("#ff5fc8"), "")
	_expect(not hud._wants.get(hud._ticker, false) and hud.messages.queued("ticker") == 1, "a station pick cut the police's order short")
	hud.speech.forget("Policja")
	_tick(hud, b, 0.1)
	_expect(hud._wants.get(hud._ticker, false), "the station the player picked didn't show its caption in the chase")
	# The chase and the race end: the egg comes after the settle.
	hud.set_koguty(0, 0)
	hud.police_pill("", "")
	hud.hide_status()
	_tick(hud, b, 1.0)
	_expect(hud._note_title.text == "COTAM · WNRC" or not hud._note.visible, "the egg came before the settle")
	_expect(not hud.call_ok(), "a call may ring right after the chase")
	_tick(hud, b, Messages.SETTLE + 10.0)  # the lines before it on the one message line finish first
	_expect(hud._note_title.text == "SEKRET 2/5 · EASTER EGG", "the easter egg didn't come once the chase was over")
	_tick(hud, b, Messages.CALL_SETTLE)
	_expect(hud.call_ok(), "no call after the chase settled")
	hud.show_side_card("📞 IVAN DZWONI", "Kumpel.", PackedStringArray(["ODBIERZ|ANSWER", "ODRZUĆ|DECLINE"]), Color("#ffb020"))
	hud.hide_card()
	_expect(not hud.call_ok(), "a second call may ring right after one")
	# The rescue line asks the same gate (F 2026-11-11, "what logic do calls have when I cruise"):
	# its countdown runs out right after Ivan's call, so it waits CALL_GAP, then rings and counts.
	var rescue: Node = Missions.new()
	rescue.hud = hud
	rescue.places.hospitals.append({"name": "Szpital", "pos": Vector3.ZERO, "children": false})
	rescue.ring_in(0.05)
	for i in 20:
		rescue.tick(0.1, Vector3.ZERO, 0.0, false)
	_expect(rescue.state == Missions.State.CLOSED, "a rescue rang 2 s after a friend's call")
	# Ivan's card went unanswered: a no, so the next call waits DECLINE_GAP (F 2026-11-19).
	_expect(hud.messages.declines == 1 and is_equal_approx(hud.messages.gap_now(), Messages.DECLINE_GAP),
			"a call taken away unanswered didn't count as a no (gap %.0f s)" % hud.messages.gap_now())
	_tick(hud, b, hud.messages.gap_now() + 1.0)
	var before: int = hud.messages.calls
	hud.messages.set_nav_turn_busy(true)
	rescue.tick(0.1, Vector3.ZERO, 0.0, false)
	_expect(rescue.state == Missions.State.CLOSED and hud.messages.calls == before, "a due rescue started its ring timer in turn hush")
	hud.messages.set_nav_turn_busy(false)
	hud.set_speed(55)
	rescue.tick(0.1, Vector3.ZERO, 55.0 / 3.6, false)
	_expect(rescue.state == Missions.State.RINGING, "the waiting rescue rings at speed after the turn clears")
	_expect(hud.messages.calls == before + 1 and not hud.call_ok(), "a rescue call didn't count as a call")
	_expect(hud.call_showing(), "the rescue call rings in the call card (one offer slot), not on the button")
	rescue.free()
	hud.hide_card()
	hud.set_speed(0)
	# The phone view of a call (show_call, PR #650) counts as a call too.
	_tick(hud, b, hud.messages.gap_now() + 1.0)
	_expect(hud.call_ok(), "no call allowed a gap after the rescue")
	hud.show_call("Ivan", "Wpadniesz?", Color("#ffb020"), "Coming by?")
	_expect(not hud.call_ok(), "the phone view's call didn't count as a call")
	_expect(not hud.offer_ok() and hud.offers_quiet(), "an offer may come over a ringing call")
	hud._press_card(0)  # answered: the no's are forgotten
	_expect(hud.messages.declines == 0 and not hud.messages.call_open(), "an answered call still counts as open or as a no")
	hud.hide_card()
	_tick(hud, b, Messages.OFFER_SPACING + 1.0)
	_expect(hud.offer_ok() and not hud.offers_quiet() and not hud.call_ok(), "after the spacing an offer may come, a call may not")

	# Two toasts: the second waits until the first was glanced at.
	hud.clear_all()
	hud.toast("Pierwszy", "First")
	hud.toast("Drugi", "Second")
	_expect(hud._toast.text == "Pierwszy", "the second toast wiped the first at once")
	_tick(hud, b, Messages.TOAST_GLANCE + 1.0)
	_expect(hud._toast.text == "Drugi" and hud._wants.get(hud._toast_box, false), "the waiting toast never came")
	_check_toasts(hud, b)
	_check_notes(hud, b)

	# QUESTS can cover a reward just as it comes in, with another toast and a find waiting. One line at a
	# time (F 2026-12-22): a note and the radio wait behind the reward, and nobody's clock runs under QUESTS.
	hud.setup_minimap({"areas": [], "roads": [], "bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	for kind: String in ["toast", "note", "ticker"]:
		hud.clear_all()
		_tick(hud, b, 1.0)
		match kind:
			"toast": hud.toast("Paused reward")
			"note": hud.show_note("Paused note", "Body", Color.WHITE)
			"ticker": hud.ticker("Paused track", Color.WHITE)
		hud.toast("Waiting reward")
		_tick(hud, b, 0.4)
		var box: Control = {"toast": hud._toast_box, "note": hud._note, "ticker": hud._ticker}[kind]
		_expect(box.visible and hud.messages._active.size() == 1, "paused test needs the %s alone on the line" % kind)
		var clocks := func() -> Array: return [hud._toast_left, hud._toast_age, hud._note_left, hud._ticker_left]
		var before_pause: Array = clocks.call()
		hud.open_full_map(Vector2.ZERO, 0.0, PackedVector2Array())
		hud.full_map.open_screen()
		paused = true
		hud.messages.defer("find", Messages.INFO, ["Waiting find", ""])
		_tick(hud, b, Messages.TTL + 1.0)
		_expect(clocks.call() == before_pause, "C11: QUESTS consumes the %s's reading time" % kind)
		_expect(hud.messages.queued("toast") == 1 and hud.messages.queued("find") == 1,
				"C11: QUESTS drains the waiting toast or the deferred find")
		hud.full_map.close()
		paused = false
		_tick(hud, b, 0.3)
		_expect(clocks.call() != before_pause, "the %s's reading clock did not resume after QUESTS" % kind)
		_tick(hud, b, 22.0)
		_expect(hud.messages.queued() == 0, "C11: queued messages should resume after QUESTS")

	# The compact quest card.
	hud.clear_all()
	hud.show_status("KEBAB → Wspólna 47/49", "GORĄCY 92%", "410 m", "Jedź do pomarańczowego światła", 0.0, Color("#ff9a3c"),
			"", {}, "Head for the orange beacon")
	hud._layout()
	var open_rect: Rect2 = hud.status_rect()
	_expect(open_rect.has_area() and hud._hint_left > 0.0 and hud._toast_item.get("id") == "status_hint", "first quest hint")
	_expect(not hud._status_clock.text.begins_with(" "), "the clock line starts with spaces")
	_tick(hud, b, 13.0)
	hud.show_status("KEBAB → Wspólna 47/49", "GORĄCY 90%", "395 m", "Jedź do pomarańczowego światła", 0.0, Color("#ff9a3c"))
	_expect(hud._hint_left <= 0.0, "the quest card's hint never folded away")
	hud._layout()
	_expect(hud.status_rect() == open_rect, "the mission moved after hint expiry")
	hud.show_status("WYŚCIG · Seba", "0:42", "620 m", "Seba: 40 m za tobą", 0.0, Color("#b45cff"), "2/9", {}, "", true)
	_expect(hud._hint_left > 0.0, "a new hint didn't open the card")
	_tick(hud, b, 12.0)
	hud.show_status("WYŚCIG · Seba", "0:30", "500 m", "Seba: 35 m za tobą", 0.0, Color("#b45cff"), "2/9", {}, "", true)
	_expect(hud._hint_left <= 0.0, "a hint that only counted opened the card again")
	hud._layout()
	_expect(hud.status_rect() == open_rect, "the chase changed the mission rectangle")

	# The challenge as a call to action.
	hud.clear_all()
	hud.show_challenge("WYŚCIG · JANUSZ", Color("#ff6fa8"), "RACE · JANUSZ", "Mruga do ciebie! Dotknij albo L",
			"Flashing you! Tap or L to race")
	hud._layout()
	_tick(hud, b, 0.1)
	var ch: Button = hud._challenge
	_expect(ch.visible, "the challenge isn't on screen")
	_expect(ch.size.y >= hud.CTA_H * pt - 0.5, "the challenge is %.0f pt tall, not a call to action" % (ch.size.y / pt))
	_expect(String((ch.get_child(0).get_child(0) as Label).text).contains("JANUSZ"), "the challenge doesn't name the racer")
	_expect(ch.scale.x > 1.05, "the challenge didn't pop in")
	_tick(hud, b, 1.0)
	_expect(ch.scale.x < 1.05, "the challenge kept growing")

	# The road ahead.
	hud.clear_all()
	b.clear()
	hud.set_speed(0)
	_expect(hud.keep_clear_rects().is_empty(), "the road ahead is kept clear while parked")
	hud.set_speed(60)
	hud.update_minimap(Vector2.ZERO, 0.0, 0.0)
	var ahead: Array[Rect2] = hud.keep_clear_rects()
	# HUD messages PR 2: the car's own box, then the road ahead in boxes that overlap (no gap a
	# line slips into).
	_expect(ahead.size() >= 4 and ahead[0] == hud.car_zone(), "moving, the car's box isn't kept clear (%s)" % [ahead])
	for i in range(1, ahead.size()):
		_expect(ahead[i].get_center().y < mid.y, "a box on the road ahead isn't ahead of the car (%s)" % ahead[i])
		if i > 1:
			_expect(ahead[i].intersects(ahead[i - 1]), "a gap between road-ahead boxes %d and %d" % [i - 1, i])
	b.chatter.context = 0
	var ahead_at := Vector3(mid.x, mid.y - 140.0 * pt, 0.0)
	# A floating caption (a non-person: a person's line is the fixed panel's, F 2026-11-16).
	b.say(func() -> Vector3: return ahead_at, "Nawigacja", "Za mną, w lewo przy Rondzie!", "Follow me, left at the roundabout!")
	var placed: Array = b.layout()
	_expect(placed.size() == 1, "the partner's bubble found no room (%d up, %d waiting)" % [b.count(), b.overlaps])
	if placed.size() == 1:
		var rect: Rect2 = placed[0][2]
		for r in ahead:
			_expect(not rect.intersects(r), "the partner's bubble %s covers the road ahead %s" % [rect, r])
	_check_turn_quiet(hud, b, mid)
	_check_delivery(hud, b)
	print(hud.messages.summary())
	print(b.chatter.summary())
	vp.queue_free()


## A held track returns, a passing reaction does not. A live ticker keeps its reading clock.
func _check_turn_quiet(hud: CanvasLayer, b: Control, car: Vector2) -> void:
	hud.clear_all()
	b.clear()
	hud.set_speed(20)
	hud._radio_touch_ms = -100000
	hud.messages.driven = Messages.NEW_PLAYER_S
	_tick(hud, b, 6.0)
	var anchor := Vector3(car.x, car.y - 60.0 * hud.pt, 0.0)
	hud.set_target(car * 4.0, "600 m", Color.WHITE, true)
	hud.track_caption("On air", Color.WHITE)
	hud._layout()
	var reading: float = hud._ticker_left
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, 1, 0, "", 0, 0.15, false, 45.0, car, true, Vector2.ZERO)
	hud.track_caption("Next track", Color.WHITE)
	b.say_ambient(anchor, "Sąsiad", "Dzień dobry.")
	_expect(hud._ticker_label.text == "On air" and hud._ticker_left == reading and b.count() == 0,
			"an incidental line started before the turn or extended an existing caption")
	_tick(hud, b, 1.0)
	hud.set_guide(true, Vector2.RIGHT, true, 555.0, 1, 0, "", 0, 0.21, false, 0.0, car, true, Vector2.ZERO)
	_tick(hud, b, 0.5)
	_expect(hud._ticker_label.text == "On air" and hud._ticker_left < reading and b.count() == 0,
			"an incidental line started when the cue faded before the turn was cleared")
	hud.set_guide(true, Vector2.RIGHT, true, 546.0, 0, 0, "", 0, 0.1, false, -1.0, car, true)
	_tick(hud, b, 0.3)
	_expect(hud._ticker_label.text == "Next track" and not b.is_talking(anchor),
			"the held track failed to start or a stale ambient line replayed after the turn")

	hud.set_guide(true, Vector2.RIGHT, true, 500.0, -1, 0, "", 0, 0.15, false, 55.0, car, true, Vector2.ONE)
	hud.announcement("After six seconds", Color.WHITE, Messages.INFO)
	var mission_anchor := anchor + Vector3(10.0, 0.0, 0.0)
	_expect(b.say(mission_anchor, "Nawigacja", "Cel jest po lewej.") and b.is_talking(mission_anchor),
			"the navigation hold delayed an important quest line")
	_tick(hud, b, 5.9)
	_expect(hud._ticker_label.text != "After six seconds", "the timer released a caption before six seconds")
	_tick(hud, b, 0.2)
	_expect(hud._ticker_label.text == "After six seconds", "a stalled turn held the radio past six seconds")


## A real radio sends both its greeting and natural track changes through the director.
func _check_delivery(hud: Hud, b: Bubbles) -> void:
	hud.clear_all()
	hud.messages.set_nav_turn_busy(false)
	hud.set_speed(0)
	hud._messages_tick(Messages.WINDOW + 1.0)
	var radio := Radio.new()
	var host := Dialogue.new()
	hud.add_child(radio)
	hud.add_child(host)
	radio.connect_hud(hud)
	host.radio = radio
	radio.tune(radio.station_index("nocna_fm"), true)
	hud.messages.driven = 0.0
	hud.radio_touched()
	host.greet(10.0, false, 6, 2)
	_expect(hud._ticker_item.is_empty() and hud.messages.queued() == 0, "opening host bypassed new-driver quiet")
	hud.messages.driven = Messages.NEW_PLAYER_S
	host.greet(10.0, false, 6, 2)
	_expect(hud._ticker_item.get("host", false) and hud._ticker_priority == Messages.RADIO,
			"a parked host did not request a normal radio caption")
	hud.clear_all()
	hud.set_speed(50)
	radio.now_playing()
	_expect(hud._ticker_item.is_empty(), "a startup track inherited a radio touch")
	radio.next()
	_expect(hud._ticker_priority == Messages.ALERT and hud._ticker_label.text == radio.caption(),
			"a station choice lost its priority or its full label")
	hud.clear_all()
	_withdraw_stage(hud, b)
	hud.clear_all()
	_check_variants(hud, b, host, radio)
	host.free()
	radio.free()

	hud.clear_all()
	hud.set_speed(20)
	var scale := Access.text_scale
	Access.text_scale = Access.LARGE_TEXT
	hud.ticker("one two three", Color.WHITE)
	_expect(is_equal_approx(hud._ticker_left, 2.5 * Access.LARGE_TEXT + Messages.TICKER_FADE), "ticker fade stole scaled reading time")
	hud._frame(0.1)
	_expect(hud.messages.spent == 0, "a ticker without placement consumed the reading budget")
	hud._layout()
	paused = true
	hud._frame(1.0)
	paused = false
	_expect(hud.messages.spent == 0, "a covered caption spent words")
	hud._frame(0.1)
	hud._frame(0.1)
	_expect(hud.messages.spent == 3, "visible caption was missed or charged twice")
	hud.clear_all()
	var long_line := "one two three four five six seven eight nine ten eleven twelve"
	b.say(Vector3.ZERO, "Mati", long_line)
	_expect(b._cur.get("typing", -1.0) == 0.0 and is_equal_approx(b._cur.get("life", 0.0),
			(0.5 + 12.0 / 3.5) * Access.LARGE_TEXT + Messages.SPEECH_IN + Messages.SPEECH_OUT),
			"moving speech typed itself out or lost fully readable time")
	Access.text_scale = scale
	hud.clear_all()


## F 2026-12-22 (one place for messages): thousands of requests of every kind at random moments, driving,
## stopping and flying. The message line never holds two, no second voice speaks while the player moves,
## and an instruction that still holds is on the screen or waiting, never lost.
func _check_one_voice() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var m := Messages.new()
	m.driven = Messages.NEW_PLAYER_S
	m.arm_opening(Messages.OPENING_CONTROL_S)
	var kinds := ["ticker", "toast", "note", "find", "info", "panel", "bubble"]
	var shown := 0
	m.request({"channel": "toast", "priority": Messages.QUEST_LINE, "objective_id": "leg", "text_en": "Go to the ring"})
	for step in 6000:
		if step % 40 == 0:
			m.tick(0.0, [Messages.FREE, Messages.QUEST, Messages.CHASE][rng.randi() % 3], [0.0, 12.0, 30.0, 70.0][rng.randi() % 4])
			m.set_airborne(rng.randf() < 0.2)
		m.tick(0.25, m.context, m._kmh)
		if rng.randf() < 0.07:
			var kind: String = kinds[rng.randi() % kinds.size()]
			var rank: int = Messages.ALERT if kind == "info" else rng.randi_range(Messages.AMBIENT, Messages.ALERT)
			m.request({"channel": kind, "priority": rank, "text_en": "Line %d" % step, "speaker": "Mati"})
		m.next_ready()
		for q: Dictionary in m._active.duplicate():
			m.displayed(q)
			if not q.persistent and m.clock > q.visible_at + 3.0:
				m.complete(q)
				shown += 1
		var voices: Array = m._active.map(func(q: Dictionary) -> String: return q.channel)
		var on_line := voices.filter(func(c: String) -> bool: return c in Messages.LINE).size()
		if on_line > 1 or (m.attention != Messages.STOPPED and m.context != Messages.CHASE and voices.size() > 1):
			_expect(false, "two voices at once at step %d: %s" % [step, voices])
			return
		if not m._active.any(func(q: Dictionary) -> bool: return q.persistent) and not m._queue.any(func(q: Dictionary) -> bool: return q.persistent):
			_expect(false, "the standing instruction was lost at step %d" % step)
			return
	_expect(shown > 100, "the message line went quiet (%d lines in 25 minutes)" % shown)
	m.set_airborne(true)
	m.tick(Messages.STOP_TIME + 1.0, Messages.FREE, 0.0)
	_expect(m.attention != Messages.STOPPED, "a helicopter hanging still counts as parked")


## Roadside chatter owns the reading slot through both fades. A required line
## can interrupt, and the six-second turn timer never lets a new joke in.
func _check_street_slot() -> void:
	var m := Messages.new()
	var spoken := {"channel": "bubble", "priority": Messages.AMBIENT, "street": true,
			"text_pl": "Kładka? Skrót po kebab.", "text_en": "A shortcut to kebab."}
	for kmh: float in [0.0, 10.0, 40.0]:
		m.clear()
		m.tick(65.0, Messages.FREE, kmh)
		_expect(m.request(spoken) == Messages.SHOW, "street line could not take the slot")
		_expect(m.request(spoken) == Messages.DROP and m.queued() == 0, "street line overlapped or waited")
		m.tick(Messages.SPEECH_IN + 2.45, Messages.FREE, kmh)
		_expect(m.request(spoken) == Messages.DROP, "second street line overlapped the advertised reading time")
		m.tick(Messages.SPEECH_OUT, Messages.FREE, kmh)
		_expect(m.request(spoken) == Messages.DROP, "second street line overlapped a live fade")
		var required := {"channel": "panel", "priority": Messages.QUEST_LINE, "text_en": "Take the next right."}
		_expect(m.request(required) == Messages.SHOW and m._active.size() == 1 and m._active[0].channel == "panel",
				"street chatter took priority over a required line")
	m.clear()
	m.tick(65.0, Messages.FREE, 40.0)
	_expect(m.request(spoken) == Messages.SHOW, "street line before the turn was refused")
	m.set_nav_turn_busy(true)
	_expect(m._active.is_empty(), "street line stayed after the turn began")
	m.tick(Messages.NAV_TURN_MAX + 1.0, Messages.FREE, 40.0)
	_expect(not m.nav_turn_waiting() and m.request(spoken) == Messages.DROP and m.queued() == 0,
			"a long live turn replayed stale speech")
	m.set_nav_turn_busy(false)
	_expect(m.request(spoken) == Messages.SHOW, "street line refused after the live turn cleared")
	var catalogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Dialogue.PATH))
	for group: String in ["bus_stop", "traffic", "taxi_rank", "kladka", "dog_walkers", "cyclists", "runners"]:
		for line: Array in catalogue[group]:
			var cut := Dialogue.caption(line, true)
			for index in 2:
				_expect(not String(cut[index]).is_empty() and String(cut[index]).length() <= Chatter.PASS_CHARS,
						"%s: cut exceeds %d characters in %s" % [group, Chatter.PASS_CHARS, ["pl", "en"][index]])


## A real panel and toast must both leave, including the line behind the panel.
func _withdraw_stage(hud: Hud, b: Bubbles) -> void:
	hud.toast("First", "", Messages.QUEST_LINE, "run")
	hud.toast("Updated", "", Messages.QUEST_LINE, "run")
	for line: String in ["One", "Two"]:
		b.say(Vector3.ZERO, "Mati", line, "", 4.0, Color.WHITE, 2.6, Chatter.QUEST, "", false, "run")
	_tick(hud, b, 0.2)
	# One line: the person speaks over the standing instruction, which waits and comes back.
	_expect(b.panel_line() == "One" and not hud._toast_box.visible and hud.messages.queued("toast") == 1
			and hud.messages.queued("panel") == 1, "a stage's instruction or portrait line lost its identity")
	_tick(hud, b, 14.0)
	_expect(hud._toast.text == "Updated" and hud._toast_box.visible and not b.panel_busy(), "the instruction did not come back after the person")
	b.say(Vector3.ZERO, "Mati", "Three", "", 4.0, Color.WHITE, 2.6, Chatter.QUEST, "", false, "run")
	_tick(hud, b, 0.2)
	hud.withdraw("run")
	_expect(hud.messages.queued() == 0 and not b.panel_busy() and not hud._toast_box.visible, "withdraw left a stage on screen")


## Exercise both renderers, the actual tune signal and a change of attention
## before admission. Voice lookup still receives the catalogue entry itself.
func _check_variants(hud: Hud, b: Bubbles, host: Dialogue, radio: Radio) -> void:
	var lang := Messages.Lang.code
	var line := ["Pełna wiadomość z {street}.", "Full report from {street}.",
			{"short": ["Uwaga, {street}!", "Watch {street}!"]}]
	var fields := {"{street}": ["Hoża", "Hoża"]}
	host.bubbles = b
	host.lines["fixture"] = [["Długa pełna wypowiedź", "Long spoken line", {"short": ["Teraz", "Now"]}]]
	radio.tune(radio.station_index("nocna_fm"), true)
	hud.set_speed(20)
	hud._messages_tick(Messages.WINDOW + 1.0)
	Messages.Lang.code = "en"
	host.broadcast(radio, line, fields)
	var item := hud._ticker_item
	_expect(hud._ticker_label.text == "Watch Hoża!" and item.get("words") == 2
			and item.get("full_pl") == "87,3 KEBAB FM:  Pełna wiadomość z Hoża."
			and item.get("full_en") == "87,3 KEBAB FM:  Full report from Hoża."
			and item.get("colour") == radio.stations[radio.station].colour,
			"moving broadcast grew a station head or lost its colour, word count or full translations")
	hud.clear_all()
	radio.now_playing()
	_expect(hud._ticker_label.text == radio.current_track().title and hud._ticker_item.get("full_pl") == radio.caption(),
			"automatic track did not show only the title and keep the full caption")
	hud.clear_all()
	hud.radio_touched()
	radio.next_track()
	_expect(hud._ticker_priority == Messages.ALERT and hud._ticker_label.text == radio.current_track().title,
			"a moving skip lost the touch priority or showed the artist")
	hud.clear_all()
	radio.announce("Bez skrótu", "No short")
	_expect(hud._ticker_label.text == "No short", "radio lost a line without a short")
	hud.clear_all()
	hud.set_speed(60)
	var spoken := host.say(Vector3.ZERO, "Mati", "fixture")
	_expect(is_same(spoken, host.lines.fixture[0]) and b.panel_line() == "Now"
			and b._cur.item.full_pl == spoken[0] and b._cur.item.full_en == spoken[1],
			"fast portrait text lost its short or changed the spoken line")
	hud.clear_all()
	host.broadcast(radio, line, fields)
	_expect(hud.messages.queued("ticker") == 1, "fast optional radio did not wait")
	Messages.Lang.code = "pl"
	hud.set_speed(0)
	hud._messages_tick(Messages.STOP_TIME)
	_expect(hud._ticker_label.text == "87,3 KEBAB FM:  Pełna wiadomość z Hoża."
			and hud._ticker_item.get("words") == 7, "a broadcast released at a stop kept its moving words or language")
	# The line is admitted but layout has yet to place it. Pull away now.
	hud.set_speed(20)
	hud._messages_tick(0.1)
	_expect(hud._ticker_label.text == "Uwaga, Hoża!" and hud._ticker_item.get("words") == 2,
			"unplaced ticker kept a parked reservation after pulling away")
	hud.clear_all()
	hud.set_speed(0)
	hud._messages_tick(Messages.STOP_TIME)
	host.say(Vector3.ZERO, "Mati", "fixture")
	_expect(b.panel_line() == "Długa pełna wypowiedź", "parked panel showed a short")
	hud.clear_all()
	hud.set_speed(20)
	host.say(Vector3.ZERO, "Nawigacja", "fixture")
	_expect(b._bubbles.size() == 1 and b._bubbles[0].line == "Teraz"
			and b._bubbles[0].item.full_en == "Long spoken line", "moving bubble lost its short or history")
	hud.clear_all()
	Messages.Lang.code = lang
