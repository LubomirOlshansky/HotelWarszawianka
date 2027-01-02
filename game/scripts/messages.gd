extends RefCounted

const Pacer := preload("res://scripts/pacer.gd")
## The message director (docs/design/hud-messages.md, F 2026-11-11: "the game starts to be
## overloaded and the user does not see the game"). Every line of text the HUD can put up goes
## through one decision here: SHOW it now, DEFER it to the queue, or DROP it. The decision takes
## the line's channel, its priority and the game's context now.
##
## Contexts (hud.gd works out which one each frame):
## - FREE: driving round the city. The host may talk within the reading budget.
## - QUEST: a job, a ride, a rescue, a tour or a questline runs (the status card is up). The radio
##   host and the flavour toasts keep quiet; easter-egg notes wait in the queue.
## - CHASE: a race, a police chase or a countdown. Only the quest's own lines, one bubble at a
##   time (chatter.gd), no radio at all, info notes wait.
## - FOCUS: a scripted moment (the drag's rev counter, hud.gd `hush`). Only alerts; the rest waits.
##
## Priorities, low to high: AMBIENT (flavour toasts), RADIO (the host, the news, a new track),
## INFO (easter eggs, landmark notes, a district found), QUEST (a quest's own message: the COTAM
## pin, a partner), ALERT (a result, a warning, the player's own action: a station they picked).
##
## Incoming calls (F 2026-11-11: "also the incoming calls in this queue, with logic too"): a friend's
## call rings only in FREE, CALL_SETTLE s into a calm spell (never straight after a result or an
## escape), CALL_GAP s after the last call of anyone ended (no two friends ringing back to back;
## F 2026-11-19: "1 minute between calls is too fast", and the gap counts from the call's end, not
## its ring), DECLINE_GAP s after a call the player turned down or let ring out (DECLINE_MAX after
## two in a row: a player who keeps saying no is left alone; an answer resets it), and
## CALL_QUIET s after the last run of an activity ended (the quiet time after a finish: TD-3, F
## 2026-11-15; the director tells `finished`); the callers keep their own timers and ask `call_ok`
## before they ring (main.gd `_free_block`, trend_job.gd, and the rescue line in missions.gd, which
## waits at zero), and a call that rings tells `call_rang`. The ride app's requests and Bartek's
## calls, which do not ask `call_ok`, wait for the quiet time alone (`quiet`). A call the player
## asked for (the WĄTKI or ZADANIA list, a test flag) does not ask.
##
## Offer spacing (F 2026-11-19: "I had a few calls in 10 seconds"): any card that comes by itself
## (a call, an offer such as a ride request or a drive-past order, a guide's card) waits
## OFFER_SPACING s after the last card of any kind closed (`spaced`). `offer_ok` is the gate for an
## offer (free roam, settled, spaced, past the quiet time), `call_ok` adds the call gap to it.
##
## One message line (F 2026-12-22: "messages appear at random, wherever there is room"): the radio, a
## find, a landmark, the job's feedback and a person's words share ONE place behind the car (hud.gd
## `line_slot`), so the channels in LINE never show together, standing or moving. While the player
## moves (or flies: a helicopter hanging still over a rescue is not parked) a street bubble counts as a
## voice too. A finished job instruction that must stay up steps aside for a line and comes back after it.
##
## Requests reserve room but spend words only when the renderer confirms a visible frame.
## Renderers keep their geometry and visible time. The director owns every pending line.

const Access := preload("res://scripts/access.gd")
const Lang := preload("res://scripts/lang.gd")
const Chatter := preload("res://scripts/chatter.gd")

signal caption_displayed(item: Dictionary)
signal caption_discarded(item: Dictionary)
signal started(item: Dictionary)
signal ended(item: Dictionary)
signal attention_changed
signal unseen_changed

enum {STOPPED, FREE_DRIVE, QUEST_DRIVE, FAST, QUIET}
enum {FREE, QUEST, CHASE, FOCUS}
enum {AMBIENT, RADIO, INFO, QUEST_LINE, ALERT}
enum {SHOW, DEFER, DROP}

## Who placed a call: a friend's call by its own clock (AUTO), a story re-ring (RETRY), one the
## player asked for (PLAYER), or the 112 dispatcher's line (LINE). Only AUTO changes the refusal
## streak (`declines`): the dispatcher's calls space the next call, but an unanswered one is not the
## player turning a friend down (release gate 19 Dec: hands-off, two unanswered dispatcher calls
## grew the gap to 600 s and no friend rang in 15 minutes; tools/verify.sh `calls-soak`).
enum CallOrigin { AUTO, RETRY, PLAYER, LINE }

const CONTEXT_NAMES := ["free", "quest", "chase", "focus"]
const PRIORITY_NAMES := ["ambient", "radio", "info", "quest", "alert"]
const CHANNELS := ["ticker", "toast", "note", "find", "info", "bubble", "panel", "coach", "call"]
## The channels that share the message line behind the car.
const LINE := ["ticker", "toast", "note", "find", "info", "panel"]

## The lowest priority each channel shows at once in each context; below it a line is deferred
## (`note`) or dropped (`ticker`, `toast`: a radio line or a flavour toast is stale a minute later).
const SHOW_FROM := {
	"panel": [AMBIENT, AMBIENT, QUEST_LINE, ALERT],
	"bubble": [AMBIENT, AMBIENT, QUEST_LINE, ALERT],
	"coach": [INFO, INFO, ALERT, ALERT],
	"ticker": [AMBIENT, INFO, ALERT, ALERT],
	"toast": [AMBIENT, RADIO, INFO, ALERT],
	"note": [AMBIENT, QUEST_LINE, QUEST_LINE, ALERT],
	# A find of the player's collections (the notebook's NEW ENTRY): a toast, but one that waits
	# for the end of a race or a chase instead of covering it (Fable's critique of the race back).
	"find": [AMBIENT, AMBIENT, QUEST_LINE, ALERT],
}
## Channels whose lines wait in the queue instead of being dropped.
const DEFERS := ["note", "find"]

const FLUSH_GAP := 2.0
const MAX_QUEUED := 6
const HISTORY_LIMIT := 30
const MAX_DIALOGUE := 2
const TOAST_GLANCE := 1.6
const AMBIENT_TOAST_GAP := 20.0
const AMBIENT_TOAST_KMH := 10.0
const TOAST_FADE := 0.6
const SPEECH_IN := 0.12
const SPEECH_OUT := 0.35
const NOTE_FADE := 0.25 + 0.6
const TICKER_FADE := 0.3 + 0.4
const NOTE_HOLD := 5.5
const DISCOVERY_WINDOW := 5.0
const NAV_TURN_MAX := 6.0
const STOP_KMH := 3.0
const STOP_TIME := 2.0
const WINDOW := 60.0
const CAPTION_GAP := 0.8
const RADIO_OWN_MS := 3000
const NOTHING_READY := {}
const NO_GROUP := -1
const AUTOMATIC_CALL := {"channel": "call"}
const SPEECH := ["panel", "bubble"]
static var TTL: float = Pacer.num("expiry", "note")
static var TOAST_TTL: float = Pacer.num("expiry", "toast")
static var EXPIRY := {"note": TTL, "find": TTL, "toast": TOAST_TTL,
		"info": TOAST_TTL, "ticker": Pacer.num("expiry", "ticker"), "panel": Pacer.num("expiry", "panel"),
		"bubble": Pacer.num("expiry", "bubble"), "coach": Pacer.num("expiry", "coach"),
		"call": Pacer.num("expiry", "call")}
static var BUDGET := [Pacer.num("reading", "stopped"), Pacer.num("reading", "free"),
		Pacer.num("reading", "quest"), Pacer.num("reading", "fast"), Pacer.num("reading", "quiet")]
static var BURST: float = Pacer.num("reading", "burst")
## After a quest or a chase ends, a moment of calm before the queue speaks (the result card first).
const SETTLE := 3.0
## Incoming calls: at least this long between two (s), this long into a calm spell, and this long
## after a run ended.
static var CALL_GAP: float = Pacer.num("calls", "gap")
static var CALL_SETTLE: float = Pacer.num("calls", "settle")
static var CALL_QUIET: float = Pacer.num("calls", "quiet")
## Any card that comes by itself: at least this long after the last card closed (or showed) (s).
static var OFFER_SPACING: float = Pacer.num("calls", "spacing")
## After a call turned down or rung out: the next call waits this long; after two or more in a row, DECLINE_MAX.
static var DECLINE_GAP: float = Pacer.num("calls", "decline_gap")
static var DECLINE_MAX: float = Pacer.num("calls", "decline_max")

var context := FREE
var clock := 0.0
## Only captions and their words survive here, never anchors, callbacks or renderer state.
## The session ends with this director. Clearing the live queue leaves the log alone.
var local_clock: Callable
var _history: Array[Dictionary] = []
var _write := 0
var unseen := 0
## Seconds the player has really driven this session (hud.gd feeds it while the car moves), and the
## quiet that follows from it: build 20 plan v3 ("early texts unreadable while dodging"): the host,
## the city's chatter and flavour toasts keep quiet for NEW_PLAYER_S s of driving, so the first
## steering is not read over. A quest's own lines and first10's guidance are not covered.
var driven := 0.0
const NEW_PLAYER_S := 30.0
const OPENING_CONTROL_S := 20.0
## First minute v3 (F 2026-12-14: one thing at a time): first10.gd's guided first minute runs (the
## controls card to the first receipt); the same quiet holds for its whole length.
var guided := false
## The opening reads one block at a time, including when stopped.
var opening_active := false
var decision_up: Callable
var _opening_phase := ""
var _opening_receipt := false
var _control_s := INF
var _control_started := false
var _decision_up := false
## Shown, deferred and dropped lines by channel (check_messages.gd, the bench log).
var shown: Dictionary = {}
var deferred: Dictionary = {}
var dropped: Dictionary = {}
var attention := FREE_DRIVE
var _slow_since := 0.0
var _attention_due := STOP_TIME
var _kmh := 0.0
## In the helicopter: never "stopped", even at 0 km/h (hud.gd set_flying).
var airborne := false
var _queue: Array[Dictionary] = []
var _active: Array[Dictionary] = []
var _expires_at := INF
var _retry_at := -INF
var _ambient_toast_at := -INF
var _gap_until := -INF
var _previous := NOTHING_READY
## A charge is one caption, time and word count. Only display events append to the ledger.
var _charges: Array[Dictionary] = []
var spent := 0
var _reserved := 0
var _serial := 0
var note_busy := false
var ticker_busy := false
## The road route sets this through the end of the manoeuvre. Its clock caps the quiet spell
## when the player stops before the turn or takes a long roundabout.
var nav_turn_busy := false
var _nav_turn_at := -INF
var _flushed_at := -INF
var _calm_since := 0.0
var _call_at := -INF
var _done_at := -INF
## The last card shown or closed (`spaced`).
var _card_at := -INF
## A call's card is up and not answered or turned down yet (`call_closed`).
var _call_open := false
var _call_origin := CallOrigin.AUTO
## Calls turned down or rung out in a row (`gap_now`); an answered one resets it.
var declines := 0
var calls := 0


## The original card for a single find, or a compact list of names for a burst of discoveries.
## Keep the arrival time even after release so time spent waiting cannot start a new burst.
class Note:
	var title: String
	var body: String
	var colour: Color
	var priority: int
	var at: float
	var group: String
	var entries: PackedStringArray

	func _init(head: String, words: String, tint: Color, rank: int, now: float, kind: String, entry: String) -> void:
		title = head
		body = words
		colour = tint
		priority = rank
		at = now
		group = kind if kind != "" else title
		entries = PackedStringArray([entry if entry != "" else body])

	func combine(other: Note) -> bool:
		if priority != INFO or other.priority != INFO or group != other.group or other.at - at > DISCOVERY_WINDOW:
			return false
		if not entries.has(other.entries[0]):
			entries.append(other.entries[0])
			title = group
			body = "\n".join(entries)
		return true


func _init() -> void:
	for channel: String in CHANNELS:
		shown[channel] = 0
		deferred[channel] = 0
		dropped[channel] = 0


## Sample the same game clock as the phone only on events. Standalone directors use play time.
func game_minute() -> int:
	if not local_clock.is_valid():
		return floori(clock / 60.0)
	var now: Dictionary = local_clock.call()
	return (int(now.get("weekday", 1)) - 1) * 1440 + floori(float(now.hour) * 60.0 + 0.000001)


## The panel reads newest first. No ordering or copying on a driving frame.
func history_size() -> int:
	return _history.size()


func history_at(index: int) -> Dictionary:
	return _history[posmod(_write - 1 - index, HISTORY_LIMIT)]


func mark_all_seen() -> void:
	if unseen == 0:
		return
	for entry in _history:
		entry.seen = true
	unseen = 0
	unseen_changed.emit()


func _record(q: Dictionary, seen: bool) -> void:
	if q.priority == AMBIENT or q.channel == "coach" or q.get("recorded", false):
		return
	var pl: String = q.get("full_pl", q.text_pl)
	var en: String = q.get("full_en", q.text_en)
	if pl.is_empty() and en.is_empty():
		return
	q.recorded = true
	var entry := {"minute": game_minute(), "channel": q.channel, "speaker": q.get("speaker", q.get("station", "")),
			"full_pl": pl, "full_en": en, "seen": seen}
	var before := unseen
	if _history.size() < HISTORY_LIMIT:
		_history.append(entry)
	else:
		if not _history[_write].seen:
			unseen -= 1
		_history[_write] = entry
	_write = (_write + 1) % HISTORY_LIMIT
	if not seen:
		unseen += 1
	if before != unseen:
		unseen_changed.emit()


## Only a final loss counts. Withdrawals, context-only filtering and placement waits are silent.
func _missed(q: Dictionary) -> void:
	if not q.seen and q.get("held_for_reading", false):
		_record(q, false)
	if not q.seen and caption_discarded.has_connections():
		caption_discarded.emit(q)


## Works out the context from what runs now: a scripted moment (`focus`), a race, a police chase
## or a countdown (`chase`), a job, a ride or a questline (`quest`).
static func context_of(quest: bool, chase: bool, focus: bool) -> int:
	if focus:
		return FOCUS
	if chase:
		return CHASE
	return QUEST if quest else FREE


## True until the player has driven NEW_PLAYER_S s this session, and while the first minute is guided.
func new_player_quiet() -> bool:
	return driven < NEW_PLAYER_S or opening_broadcast_quiet()


## Arm before title dismissal and carry forward playable time from a prior launch.
func arm_opening(elapsed := 0.0) -> void:
	_control_s = clampf(elapsed, 0.0, OPENING_CONTROL_S)
	_control_started = false
	_discard_opening_broadcasts()


func start_control() -> void:
	_control_started = true


## Main feeds playable foreground time, including stationary driving and explicit skip.
func control_tick(dt: float) -> void:
	if _control_started and _control_s < OPENING_CONTROL_S:
		_control_s = minf(_control_s + dt, OPENING_CONTROL_S)


func opening_broadcast_quiet() -> bool:
	return _control_s < OPENING_CONTROL_S or guided or _opening_receipt


## A phase change retires its captions before the next instruction is issued.
func set_opening_phase(phase: String) -> void:
	if _opening_phase == phase:
		return
	_opening_phase = phase
	guided = phase != ""
	_clear_opening_reading()
	if guided:
		_discard_opening_broadcasts()


func set_opening_receipt(open: bool) -> void:
	_opening_receipt = open
	if open:
		_clear_opening_reading()
		_discard_opening_broadcasts()
	_retry_at = -INF


func _discard_opening_broadcasts() -> void:
	for list: Array[Dictionary] in [_queue, _active]:
		for i in range(list.size() - 1, -1, -1):
			if _automatic_broadcast(list[i]):
				_remove(list[i])


static func _automatic_broadcast(q: Dictionary) -> bool:
	return q.get("host", false) or (q.channel == "ticker" and q.priority <= RADIO)


func _exclusive_opening() -> bool:
	return opening_active or guided or _opening_receipt or _control_s < OPENING_CONTROL_S


func _clear_opening_reading() -> void:
	_retry_at = -INF
	for i in range(_queue.size() - 1, -1, -1):
		var waiting := _queue[i]
		if waiting.channel not in DEFERS and not waiting.persistent and not _safety(waiting):
			_queue.remove_at(i)
	for i in range(_active.size() - 1, -1, -1):
		var live := _active[i]
		if _safety(live):
			continue
		_retire(live, false)
		if (live.persistent or live.channel in DEFERS) and clock < live.until:
			# Preserve the original expiry and credit any words already shown.
			if live.seen:
				live.credit = live.words
			live.seen = false
			live.erase("moving")
			_enqueue(live)


## A tapped landmark ranks as the player's own action, not as a warning.
static func _safety(q: Dictionary) -> bool:
	return q.priority == ALERT and q.channel not in ["ticker", "info"]


func _opening_priority(q: Dictionary) -> int:
	if _safety(q):
		return ALERT + 2
	if q.channel == "coach":
		return ALERT + 1 if guided else INFO
	if q.channel in ["ticker", "info"] and q.priority == ALERT:
		return RADIO
	return int(q.priority)


func _sync_opening_decision() -> void:
	var up := _exclusive_opening() and (_opening_receipt or (decision_up.is_valid() and bool(decision_up.call())))
	if _decision_up == up:
		return
	_decision_up = up
	_retry_at = -INF
	if up:
		_clear_opening_reading()


## The six second limit also releases the budget and the automatic call gate.
func set_nav_turn_busy(busy: bool) -> void:
	if busy == nav_turn_busy:
		return
	if busy:
		_nav_turn_at = clock
	nav_turn_busy = busy
	if busy:
		for i in range(_active.size() - 1, -1, -1):
			if _active[i].get("street", false):
				_retire(_active[i])
	_update_attention()


func nav_turn_waiting() -> bool:
	return nav_turn_busy and clock < _nav_turn_at + NAV_TURN_MAX


## A frame only advances scalars. Visit the queue on expiry or an actual change of eligibility.
func tick(dt: float, now_context: int, speed_kmh := 0.0) -> void:
	clock += dt
	_sync_opening_decision()
	# Reversing passes a negative speed; `_kmh` keeps its size, so compare sizes or every frame in reverse
	# takes the full path.
	var speed := absf(speed_kmh)
	if speed == _kmh and now_context == context and clock < _attention_due and clock < _expires_at:
		return
	if clock >= _expires_at:
		_expire()
	if speed >= STOP_KMH:
		_slow_since = INF
	elif _kmh >= STOP_KMH:
		_slow_since = clock - dt
	_kmh = speed
	if now_context != context:
		context = now_context
		_retry_at = -INF
		if context == FREE:
			_calm_since = clock
		for i in range(_queue.size() - 1, -1, -1):
			var q := _queue[i]
			if q.channel not in DEFERS and not q.persistent and not admits(q.channel, q.priority):
				_missed(q)
				_queue.remove_at(i)
	_update_attention()


## Taking off ends a stop at once; landing starts counting one.
func set_airborne(on: bool) -> void:
	if on == airborne:
		return
	airborne = on
	if not on and _kmh < STOP_KMH:
		_slow_since = clock
	_update_attention()


## A long stop inside a junction never overrides its live navigation hold.
func _update_attention() -> void:
	var state := QUEST_DRIVE if context == QUEST else FREE_DRIVE
	_attention_due = INF
	if context >= CHASE:
		state = QUIET
	elif nav_turn_waiting():
		state = QUIET
		_attention_due = _nav_turn_at + NAV_TURN_MAX
	elif _kmh > Chatter.MUTE_KMH:
		state = FAST
	elif airborne:
		pass
	elif clock >= _slow_since + STOP_TIME:
		state = STOPPED
	else:
		_attention_due = _slow_since + STOP_TIME
	if state == attention:
		return
	var parked := attention == STOPPED
	attention = state
	attention_changed.emit()
	_retry_at = -INF
	# Leave an already readable ticker its time through a turn. An unplaced optional line
	# must qualify again before it can first appear, including when pulling away from a stop.
	for i in range(_active.size() - 1, -1, -1):
		var q := _active[i]
		# A ticker can have a slot but still be waiting for layout. Return
		# its reservation before pricing the other version, even for a report.
		var reselect: bool = not q.seen and q.channel == "ticker" and q.has("compact") and q.compact != (state != STOPPED)
		var over_budget := not _fits(q, 0)
		if not q.seen and over_budget:
			q.held_for_reading = true
		if not reselect and (not q.optional or (q.channel == "ticker" and nav_turn_waiting() and context < CHASE)):
			continue
		if reselect or over_budget:
			_retire(q, false)
			if not q.seen and q.priority > AMBIENT and admits(q.channel, q.priority):
				q.erase("moving")
				_enqueue(q)
			else:
				_missed(q)
	if parked:
		_one_voice()


## True when `a` and `b` can't be on screen together: they share the message line, or the player moves
## and must hear one voice.
func contends(a: Dictionary, b: Dictionary) -> bool:
	if a.channel in LINE and b.channel in LINE:
		return true
	if a.get("street", false) or b.get("street", false):
		return (a.channel in LINE or a.channel in ["bubble", "coach"]) \
				and (b.channel in LINE or b.channel in ["bubble", "coach"])
	return attention != STOPPED and (a.channel in LINE or a.channel == "bubble") and (b.channel in LINE or b.channel == "bubble") \
			and not (a.channel == "bubble" and b.channel == "bubble" and context == CHASE)


## Pulling away from a stop: a bubble and a line that stood together become one voice, the more
## important one (the newer of two equals).
func _one_voice() -> void:
	var best := NOTHING_READY
	for q in _active:
		if (q.channel in LINE or q.channel == "bubble") and (best.is_empty() or q.priority >= best.priority):
			best = q
	if best.is_empty():
		return
	for i in range(_active.size() - 1, -1, -1):
		var q := _active[i]
		if not is_same(q, best) and contends(q, best):
			_step_aside(q, best)


## `live` gives its place to `q`: an instruction that still holds, a person's words cut by a warning, and
## a find nobody had time to read wait for their turn again; anything else is over.
func _step_aside(live: Dictionary, q: Dictionary) -> void:
	_retire(live, false)
	var unread: bool = live.channel in DEFERS and clock < live.until and (not live.seen or clock < live.visible_at + TOAST_GLANCE)
	if live.persistent or unread or (live.channel == "panel" and live.priority == QUEST_LINE and context != CHASE and q.priority == ALERT):
		if unread and live.seen:
			live.credit = live.words
		live.erase("moving")
		live.seen = false
		_enqueue(live)
	else:
		_missed(live)


## Reading admission combines the opening's single slot with the current caption budget. `quest_word`: words the
## quest can't do without need a calm moment, not room in the last minute's reading (QUEST_LINE costs none).
func attention_ok(quest_word := false) -> bool:
	if _exclusive_opening() and (_decision_up or not _active.is_empty()):
		return false
	var room := int(BUDGET[attention])
	return attention == STOPPED or (room > 0 if quest_word else spent + _reserved < room)


## A ringing card waits for free play outside the opening holds and live turns. Callers own
## their pacing and ground rules, and the caption budget stays available for reading decisions.
## `over_order`: the only quest on is a taken food order on its way (the caller knows), which may be rung over.
func ring_ok(over_order := false) -> bool:
	return (context == FREE or (over_order and context == QUEST)) and not nav_turn_waiting() and not _decision_up \
			and not _opening_receipt and not guided and _control_s >= OPENING_CONTROL_S


## Status meters and navigation stay visible. A competing caption takes the explanatory line.
func status_instruction_ok() -> bool:
	if not _exclusive_opening():
		return true
	if _decision_up:
		return false
	for q: Dictionary in _active:
		if str(q.get("id", "")) != "status_hint":  # the instruction itself holding the slot is not a competitor
			return false
	return true


## Occupancy changes wake a sleeping queue, including the end of a tapped landmark card.
func set_busy(note: bool, ticker: bool) -> void:
	if note_busy != note or ticker_busy != ticker:
		note_busy = note
		ticker_busy = ticker
		_retry_at = -INF


static func word_count(text: String) -> int:
	var total := 0
	var inside := false
	for i in text.length():
		var code := text.unicode_at(i)
		if code <= 32:
			inside = false
		elif not inside:
			# The frequency is a word, its standalone middle dot is punctuation.
			if code != 0xB7 or (i + 1 < text.length() and text.unicode_at(i + 1) > 32):
				total += 1
			inside = true
	return total


## Fades and the parked typewriter are added by the renderer outside this reading interval.
static func moving_time(words: int) -> float:
	return maxf(2.5, 0.5 + words / 3.5) * Access.text_scale


## Objectives normally stay up until their owner retires them. A timed objective keeps its
## renderer's remaining display time if a higher-priority caption interrupts it.
static func hold(q: Dictionary, parked: float, fades: float) -> float:
	if q.has("reading_left"):
		return float(q.reading_left)
	if q.persistent and not q.get("resume_reading", false):
		return INF
	return moving_time(q.words) + fades if q.moving else parked


func admits(channel: String, priority: int) -> bool:
	return not SHOW_FROM.has(channel) or priority >= int(SHOW_FROM[channel][context])


## Legacy query and explicit enqueue. A query never creates a phantom on-screen caption.
func decide(channel: String, priority: int, occupied := false) -> int:
	if channel == "hint":
		channel = "coach"
	return request({"channel": channel, "priority": priority, "probe": true, "occupied": occupied,
			"optional": channel != "toast" or priority != INFO})


func defer(channel: String, priority: int, args: Array, key := "") -> void:
	request({"channel": channel, "priority": priority, "args": args, "id": key, "occupied": true,
			"text_pl": str(args[0]) if not args.is_empty() else "", "text_en": str(args[1]) if args.size() > 1 else "", "legacy": true})


func hold_for_turn(channel: String, priority: int, args: Array, report := false) -> bool:
	if not nav_turn_waiting() or not admits(channel, priority) or priority >= QUEST_LINE:
		return false
	if channel != "ticker" or args.is_empty():
		return false
	return request({"channel": channel, "priority": priority, "args": args, "legacy": true,
			"text_pl": args[0], "colour": args[1] if args.size() > 1 else Color.WHITE,
			"text_en": args[2] if args.size() > 2 else "", "on_shown": args[3] if args.size() > 3 else Callable(),
			"report": report, "coalesce_key": "" if report else "track"}) == DEFER


## An id names one message. An objective names its persistent instruction and any number of
## spoken lines. The latter share its withdrawal, never its replacement or infinite lifetime.
func request(req: Dictionary) -> int:
	_sync_opening_decision()
	var channel: String = req.get("channel", "")
	if channel == "call":
		return SHOW if ring_ok() and offer_ok() and clock - _call_at >= gap_now() else DEFER
	if not EXPIRY.has(channel):
		push_warning("messages.gd: unknown caption channel " + channel)
		return DROP
	var rank: int = req.get("priority", INFO)
	var q := req.duplicate()
	_serial += 1
	q.id = "caption-%d" % _serial if req.get("id", "") == "" else req.id
	q.priority = rank
	q.objective_id = req.get("objective_id", "")
	q.persistent = rank == QUEST_LINE and q.objective_id != "" and channel not in SPEECH
	q.optional = rank < QUEST_LINE and bool(req.get("optional", true))
	q.coalesce_key = req.get("coalesce_key", "")
	q.at = clock
	q.until = INF if q.persistent else clock + float(req.get("expires", EXPIRY[channel]))
	q.text_pl = req.get("text_pl", "")
	q.text_en = req.get("text_en", "")
	q.slot = "toast" if channel == "find" else channel
	q.seen = false
	q.report = req.get("report", false)
	_words(q)
	if req.get("probe", false):
		var rule := _rule(q)
		if rule == SHOW and req.get("occupied", false):
			rule = DEFER
		return DROP if rule == DEFER and rank == AMBIENT else rule
	var result := _submit(q)
	if result == DEFER:
		deferred[channel] += 1
	elif result == DROP:
		dropped[channel] += 1
	return result


func _words(q: Dictionary) -> void:
	if q.has("short") and not q.short.is_empty():
		q.compact = attention != STOPPED
		q.text_pl = q.short[0] if q.compact else q.full_pl
		q.text_en = q.short[1] if q.compact else q.full_en
	if not q.has("words") or q.has("language"):
		q.words = word_count(Lang.pick(q.text_pl, q.text_en))
		q.language = Lang.code
	else:
		q.words = maxi(0, int(q.words))


## Resolve identities before testing occupancy. Replacement and coalescing can free the slot.
func _submit(q: Dictionary) -> int:
	if q.until <= clock or (opening_broadcast_quiet() and _automatic_broadcast(q)):
		return DROP
	if q.coalesce_key == "track":
		# A tune can emit both a report and a track before the first frame is drawn.
		for i in range(_queue.size() - 1, -1, -1):
			if _queue[i].coalesce_key == "track":
				_missed(_queue[i])
				_queue.remove_at(i)
			elif _queue[i].report:
				return DROP
	for list: Array[Dictionary] in [_queue, _active]:
		for old: Dictionary in list:
			if q.channel == "panel" and old.channel == "panel" and q.get("speaker") == old.get("speaker") \
					and q.text_pl != "" and old.get("full_pl", old.text_pl) == q.get("full_pl", q.text_pl) \
					and old.objective_id == q.objective_id:
				return DROP
			if q.persistent and old.persistent and q.objective_id == old.objective_id:
				_remove(old)
				break
			var merged := _combine(old, q)
			if merged != NO_GROUP:
				return merged
			if q.id == old.id:
				if q.slot == "toast" and q.priority == old.priority and q.text_pl == old.text_pl and q.text_en == old.text_en:
					return SHOW if old.has("moving") else DEFER
				if old.priority > q.priority:
					return DROP
				_remove(old)
				break
	var result := _rule(q)
	if result == SHOW and (q.get("occupied", false) or _outranked(q)):
		result = DEFER
	if result == SHOW:
		_start(q)
	elif result == DEFER:
		if q.priority == AMBIENT or q.channel == "coach":
			return DROP
		return _enqueue(q)
	return result


## Arrival between frames cannot jump an eligible earlier line of equal or higher priority.
func _outranked(q: Dictionary) -> bool:
	var exclusive := _exclusive_opening()
	if _safety(q) or (not exclusive and (q.priority == ALERT or q.report)) or clock < _retry_at:
		return false
	for old in _queue:
		if _reading_priority(old) < _reading_priority(q) or (not exclusive and attention == STOPPED and old.slot != q.slot):
			continue
		if _due(old) <= clock and _rule(old) == SHOW:
			return true
	return false


func _due(q: Dictionary) -> float:
	if q.channel not in DEFERS or q.priority >= QUEST_LINE:
		return -INF
	var due := _flushed_at + FLUSH_GAP
	return maxf(due, _calm_since + SETTLE) if context == FREE else due


## Keep the original arrival time. Live updates spend only the additional words.
func _combine(old: Dictionary, q: Dictionary) -> int:
	if q.coalesce_key == "" or q.coalesce_key == "track" or old.coalesce_key != q.coalesce_key \
			or old.channel != q.channel or q.priority != INFO or old.priority != INFO or clock - old.at > DISCOVERY_WINDOW:
		return NO_GROUP
	var combined := old.duplicate()
	combined.erase("recorded")
	if q.has("note") and old.has("note"):
		var n: Note = old.note
		var copy := Note.new(n.title, n.body, n.colour, n.priority, n.at, n.group, n.body)
		copy.entries = n.entries.duplicate()
		copy.combine(q.note)
		combined.note = copy
		combined.text_pl = copy.title + "\n" + copy.body
	elif old.text_pl != q.text_pl or old.text_en != q.text_en:
		if old.text_en != "" or q.text_en != "":
			combined.text_en = (old.text_en if old.text_en != "" else old.text_pl) + "\n" + (q.text_en if q.text_en != "" else q.text_pl)
		combined.text_pl += "\n" + q.text_pl
	else:
		return SHOW if old.has("moving") else DEFER
	combined.words = word_count(Lang.pick(combined.text_pl, combined.text_en))
	combined.language = Lang.code
	if old.has("moving"):
		combined.credit = old.words if old.seen else old.get("credit", 0)
		combined.seen = false
		_retire(old, false)
		combined.erase("moving")
		# A combined discovery can outgrow the moving burst. Keep one group until it fits.
		if _rule(combined) == SHOW:
			_start(combined)
			return SHOW
		return _enqueue(combined)
	old.merge(combined, true)
	_retry_at = -INF
	return DEFER


func _cost(q: Dictionary) -> int:
	return maxi(0, int(q.words) - int(q.get("credit", 0))) if q.optional else 0


func _fits(q: Dictionary, words: int) -> bool:
	if not q.optional:
		return true
	var limit := int(BUDGET[attention])
	return limit > 0 and (attention == STOPPED or q.words <= BURST) and spent + _reserved + words <= limit


## Roadside speech has one chance to start, including at a stop. Leave the
## slot alone until the current caption's fade ends or a required line takes it.
func street_slot_open() -> bool:
	return not street_interrupted() and _active.is_empty()


func street_interrupted() -> bool:
	return nav_turn_busy or airborne or _decision_up or (decision_up.is_valid() and bool(decision_up.call()))


## One moving caption. At a stop the independent rectangles may be used together. A protected
## broadcast keeps its whole reading window even when tune emits a synchronous station label.
func _rule(q: Dictionary) -> int:
	if q.get("street", false) and not street_slot_open():
		return DROP
	if q.has("availability") and not q.availability.call():
		return DROP
	# A queued caption may cross a stop or a language switch. Reprice it
	# only on those changes, before testing the burst and minute limits.
	if q.get("language", Lang.code) != Lang.code or (q.has("compact") and q.compact != (attention != STOPPED)):
		_words(q)
	if not admits(q.channel, q.priority):
		return DEFER if q.channel in DEFERS or q.persistent else DROP
	if q.get("flavour", false) and _kmh > AMBIENT_TOAST_KMH and clock - _ambient_toast_at < AMBIENT_TOAST_GAP:
		return DROP
	if (q.get("host", false) or q.get("flavour", false)) and new_player_quiet():
		return DROP
	if opening_broadcast_quiet() and _automatic_broadcast(q):
		return DROP
	# Astra review v3 F14: in the guided first minute the radio's own captions and ambient lines wait too;
	# a find waits for its end. The player's own radio touch (ALERT) and the lesson's lines still show.
	if guided and q.channel == "find":
		return DEFER  # a notebook find (INFO) waits for the lesson's end too (round 2 R20)
	if guided and q.priority <= RADIO and q.channel in ["ticker", "toast"]:
		return DROP
	var exclusive := _exclusive_opening()
	if exclusive and _decision_up and not _safety(q):
		return DEFER if q.persistent or q.channel in DEFERS else DROP
	if q.channel == "ticker" and q.priority < QUEST_LINE and ticker_busy:
		return DROP
	if not _fits(q, _cost(q)):
		q.held_for_reading = true
		return DEFER
	if q.channel == "note" and note_busy and q.priority < QUEST_LINE:
		return DEFER
	for live in _active:
		if exclusive:
			if _opening_priority(q) <= _opening_priority(live):
				return DEFER
			continue
		if live.report and q.channel == "ticker" and q.coalesce_key == "track":
			return DROP
		if q.priority == ALERT:
			# A warning goes first. Two of them on the one line: the first is seen before the next takes it,
			# and the player's own radio or landmark tap never cuts one.
			if live.priority == ALERT and live.slot != q.slot and contends(q, live) and not _safety(q) and _safety(live):
				return DEFER
			if live.priority == ALERT and live.slot != q.slot and contends(q, live) and _safety(live):
				var glance: float = (live.visible_at if live.seen else live.at) + TOAST_GLANCE
				if clock < glance:
					_retry_at = minf(_retry_at, glance)
					return DEFER
			continue
		if q.channel == "coach" or live.channel == "coach":
			return DEFER
		if q.channel == "bubble" and live.channel == "panel":
			return DROP
		if q.channel == "panel" and live.channel == "bubble":
			continue
		if live.slot == q.slot:
			if q.channel == "bubble" and (attention == STOPPED or context == CHASE) and not live.get("street", false):
				continue
			if q.channel == "panel" and context == CHASE:
				continue
			if q.channel == "ticker" and (q.report or q.priority == QUEST_LINE or (q.coalesce_key == "track" and live.coalesce_key == "track")):
				continue
			if q.slot == "toast" and attention == STOPPED and live.seen and q.priority == live.priority and not live.persistent:
				if clock >= live.visible_at + TOAST_GLANCE:
					continue
				_retry_at = minf(_retry_at, live.visible_at + TOAST_GLANCE)
			if live.persistent and not q.persistent and (q.priority == QUEST_LINE or _read(live)):
				continue
			if q.priority <= live.priority or live.priority == ALERT:
				return DEFER
		elif contends(q, live):
			if live.persistent and not q.persistent and (q.priority == QUEST_LINE or _read(live)):
				continue  # a line speaks over a standing instruction, which comes back after it
			if q.priority < QUEST_LINE or live.priority >= QUEST_LINE:
				return DEFER
	if attention != STOPPED and clock < _gap_until and q.priority != ALERT and not q.report and not _related(q, _previous):
		_retry_at = minf(_retry_at, _gap_until)
		return DEFER
	return SHOW


## Requests are Dictionaries, and Array.has/erase/find compare them by value: two lines with the same
## words under different ids would match each other. Every lookup by a request goes through these two.
static func _index_same(list: Array, q: Dictionary) -> int:
	for i in list.size():
		if is_same(list[i], q):
			return i
	return -1


static func _erase_same(list: Array, q: Dictionary) -> void:
	var i := _index_same(list, q)
	if i >= 0:
		list.remove_at(i)


## A standing instruction the player has had time to read: any line that may show now can borrow its place.
func _read(q: Dictionary) -> bool:
	var due: float = q.visible_at + moving_time(q.words) if q.seen else INF
	if clock < due:
		_retry_at = minf(_retry_at, due)
	return clock >= due


static func _related(a: Dictionary, b: Dictionary) -> bool:
	return (a.objective_id != "" and a.objective_id == b.get("objective_id")) \
			or (a.coalesce_key != "" and a.coalesce_key == b.get("coalesce_key")) \
			or (a.has("speaker") and a.speaker != "" and a.speaker == b.get("speaker"))


func _enqueue(q: Dictionary) -> int:
	_queue.append(q)
	_retry_at = -INF
	_expires_at = minf(_expires_at, q.until)
	if q.channel in SPEECH and pending_dialogue() > MAX_DIALOGUE:
		for old in _queue:
			if old.channel in SPEECH:
				_missed(old)
				_erase_same(_queue, old)
				break
	if _queue.size() > MAX_QUEUED:
		var low := -1
		for i in _queue.size():
			if not _queue[i].persistent and (low < 0 or _queue[i].priority < _queue[low].priority):
				low = i
		if low >= 0:
			var removed := _queue[low]
			_missed(removed)
			_queue.remove_at(low)
			if is_same(removed, q):
				return DROP
	return DEFER


func pending_dialogue() -> int:
	var total := 0
	for q in _queue:
		if q.channel in SPEECH:
			total += 1
	return total


## The next deadline covers both waiting captions and the first charge to leave the minute.
func _expire() -> void:
	while not _charges.is_empty() and clock >= _charges[0].until:
		spent -= int(_charges.pop_front().words)
		_retry_at = -INF
	_expires_at = INF if _charges.is_empty() else _charges[0].until
	# Expire a batch in arrival order so the latest line is newest in history too.
	var pending := 0
	while pending < _queue.size():
		if clock >= _queue[pending].until:
			_missed(_queue[pending])
			_queue.remove_at(pending)
		else:
			_expires_at = minf(_expires_at, _queue[pending].until)
			pending += 1
	for i in range(_active.size() - 1, -1, -1):
		var q := _active[i]
		if not q.seen:
			if clock >= q.until:
				_missed(q)
				_retire(q)
			else:
				_expires_at = minf(_expires_at, q.until)


## Highest eligible priority, oldest first. Sleep until a deadline, placement, state or budget
## changes. No sorting, temporary collections or request reconstruction on a waiting frame.
func next_ready(busy := false) -> Dictionary:
	if _queue.is_empty() or clock < _retry_at:
		return NOTHING_READY
	_retry_at = INF
	var best := -1
	for i in _queue.size():
		var q := _queue[i]
		var due := _due(q)
		if clock < due:
			_retry_at = minf(_retry_at, due)
			continue
		if busy and q.channel == "note":
			_retry_at = -INF
			continue
		if _rule(q) == SHOW and (best < 0 or _reading_priority(q) > _reading_priority(_queue[best])):
			best = i
	if best < 0:
		return NOTHING_READY
	var out := _queue[best]
	_queue.remove_at(best)
	_retry_at = -INF
	if out.channel in DEFERS:
		_flushed_at = clock
	if not out.get("legacy", false) or started.has_connections():
		_start(out)
	return out


func _reading_priority(q: Dictionary) -> int:
	return _opening_priority(q) if _exclusive_opening() else int(q.priority)


func _start(q: Dictionary) -> void:
	if q.channel == "panel" and context == CHASE:
		discard_channel("panel")
	for i in range(_active.size() - 1, -1, -1):
		var live := _active[i]
		if _exclusive_opening() or (live.slot == q.slot and q.slot != "bubble") or (q.slot == "panel" and live.slot == "bubble") \
				or (live.channel == "coach" and q.priority == ALERT) or contends(q, live) \
				or (attention != STOPPED and live.optional and not q.optional):
			_step_aside(live, q)
	q.moving = attention != STOPPED
	if q.get("flavour", false):
		_ambient_toast_at = clock
	q.cost = _cost(q)
	_reserved += int(q.cost)
	_active.append(q)
	_expires_at = minf(_expires_at, q.until)
	shown[q.channel] += 1
	started.emit(q)


## Called on the first placed, uncovered, non-transparent frame, never on admission.
func displayed(q: Dictionary) -> void:
	if q.is_empty() or q.seen or _index_same(_active, q) < 0:
		return
	if q.has("availability") and not q.availability.call():
		return
	q.seen = true
	_record(q, true)
	q.visible_at = clock
	_retry_at = -INF
	if q.cost > 0:
		_reserved -= int(q.cost)
		spent += int(q.cost)
		_charges.append({"until": clock + WINDOW, "words": q.cost})
		_expires_at = minf(_expires_at, clock + WINDOW)

	if caption_displayed.has_connections():
		caption_displayed.emit(q)


func _retire(q: Dictionary, gap := true) -> void:
	_erase_same(_active, q)
	_retry_at = -INF
	if not q.seen:
		_reserved -= int(q.cost)
	elif gap:
		_gap_until = clock + CAPTION_GAP
		_previous = q
	ended.emit(q)


## Renderers report completion after their own visible time, including fades.
func complete(q: Dictionary) -> void:
	if not q.is_empty() and _index_same(_active, q) >= 0:
		_missed(q)
		_retire(q)


func _remove(q: Dictionary) -> void:
	if q.has("moving"):
		_retire(q, false)
	else:
		_erase_same(_queue, q)


## End an individual line or a whole stage, including dialogue already in the portrait panel.
func withdraw(id: String) -> void:
	if id == "":
		return
	for list: Array[Dictionary] in [_queue, _active]:
		for i in range(list.size() - 1, -1, -1):
			var q: Dictionary = list[i]
			if q.id == id or q.objective_id == id:
				_remove(q)


## PT-73 lets either language retire a direction even after a language switch.
func dismiss_toast(text: String, gloss: String) -> void:
	for list: Array[Dictionary] in [_queue, _active]:
		for i in range(list.size() - 1, -1, -1):
			var q: Dictionary = list[i]
			if q.slot == "toast" and ((text != "" and text in [q.text_pl, q.text_en]) or (gloss != "" and gloss in [q.text_pl, q.text_en])):
				_remove(q)


func discard_channel(channel: String, active := false, speaker := "") -> void:
	for list: Array[Dictionary] in [_queue, _active]:
		if not active and is_same(list, _active):
			break
		for i in range(list.size() - 1, -1, -1):
			var q: Dictionary = list[i]
			if q.channel == channel and (speaker == "" or q.get("speaker") == speaker):
				_remove(q)


## A friend's call may ring now (see the top: an offer may come, and the call gap since the last
## call ended has passed).
func call_ok() -> bool:
	return request(AUTOMATIC_CALL) == SHOW


## An offer that comes by itself may show now: FREE, settled, spaced from the last card, past the
## quiet time.
func offer_ok() -> bool:
	return context == FREE and clock - _calm_since >= CALL_SETTLE and spaced() and not quiet()


## OFFER_SPACING s since the last card showed or closed.
func spaced() -> bool:
	return clock - _card_at >= OFFER_SPACING


## The call gap now: CALL_GAP, or longer after calls the player turned down (DECLINE_GAP, then
## DECLINE_MAX after two in a row).
func gap_now() -> float:
	if declines <= 0:
		return CALL_GAP
	return maxf(CALL_GAP, minf(DECLINE_MAX, DECLINE_GAP * float(declines)))


## After a no the next call is still further off than a card's life and the spacing round it: a call that is due holds no
## other offer then. Without this a player who lets calls ring out got no ride either for the five to ten minutes of the gap.
func call_far() -> bool:
	return declines > 0 and not _call_open and clock - _call_at < gap_now() - 2.0 * OFFER_SPACING


## A call rang just now. Its origin remains attached until the card closes.
## The rescue line's pill (card false) counts from its ring.
func call_rang(card := true, origin := CallOrigin.AUTO) -> void:
	_call_origin = origin
	_call_at = clock
	_card_at = clock
	_call_open = card
	calls += 1


## Closing a call starts the gap. Only an ordinary automatic call changes the refusal streak.
func call_closed(answered: bool) -> void:
	if not _call_open:
		return
	_call_open = false
	_call_at = clock
	_card_at = clock
	if _call_origin == CallOrigin.AUTO:
		declines = 0 if answered else declines + 1


## Displacement still observes card spacing, without recording a decline.
func call_interrupted() -> void:
	if _call_open:
		_call_open = false
		_call_at = clock
		_card_at = clock


## A call's card is up, not answered yet.
func call_open() -> bool:
	return _call_open


## A card showed or closed now (hud.gd): the next offer waits OFFER_SPACING.
func card_seen() -> void:
	_card_at = clock


## A run of an activity ended just now (the director, activities.gd): the quiet time starts.
func finished() -> void:
	_done_at = clock


## The quiet time after a finish is on: no offer comes by itself for CALL_QUIET s after a run ended.
func quiet() -> bool:
	return clock - _done_at < CALL_QUIET


## A line can still be waiting for placement or finishing its visible reading time.
func has_request(id: String) -> bool:
	for list: Array[Dictionary] in [_active, _queue]:
		for q: Dictionary in list:
			if q.id == id:
				return true
	return false


func queued(channel := "") -> int:
	if channel == "":
		return _queue.size()
	var n := 0
	for q in _queue:
		if q.channel == channel:
			n += 1
	return n


func clear() -> void:
	_queue.clear()
	while not _active.is_empty():
		_retire(_active.back())
	_gap_until = -INF
	_previous = NOTHING_READY


func summary() -> String:
	var parts := PackedStringArray()
	for c: String in CHANNELS:
		parts.append("%s %d/%d/%d" % [c, shown[c], deferred[c], dropped[c]])
	return "messages %s: shown/deferred/dropped %s, %d waiting, %d calls (%d turned down in a row)" % [CONTEXT_NAMES[context], ", ".join(parts), _queue.size(), calls, declines]


## Floor 38's single live ticker. Race time supplies expiry, and lower-priority arrivals drop.
class RaceTicker:
	enum {FLAVOUR, CHARGE, PASS, AWARD, RESULT, ALERT, HAZARD}

	var text := ""
	var priority := FLAVOUR
	var until := 0.0

	func offer(line: String, rank: int, at: float, duration := 1.6) -> void:
		if line.is_empty() or (at < until and rank < priority):
			return
		text = line
		priority = rank
		until = at + duration

	func current(now: float, status := "", status_priority := FLAVOUR) -> String:
		if not status.is_empty() and (now >= until or status_priority >= priority):
			return status
		return text if now < until else ""
