extends RefCounted
## Circle Back's race (docs/design/chair3d-spec.md §3–9): eight office chairs on floor 38, three laps, one
## fixed 120 Hz tick. Written natively from the spec, not from the original's code. The race owns its
## own clock and random streams; it never reads frame time, never moves a rider to a trace, and gives the
## bots only the inputs a person has. `step(h, cmd)` advances one tick and appends what happened to
## `events` (drained by the view, the sound and the HUD; the order is part of the rules' contract).
##
## Riders keep their start slot for the whole race; `order` is the ranking. A finished rider rolls out
## and stops interacting. The v2 controllers reuse their commands and perception records.

const Track := preload("res://scripts/chair3d/track.gd")
const Furniture := preload("res://scripts/chair3d/furniture.gd")
const CupRules := preload("res://scripts/chair3d/cup_rules.gd")
const BotDriver := preload("res://scripts/chair3d/bot_driver.gd")
const Body := Furniture.Body
const Contact := Furniture.Contact

const HZ := 120
const TICK := 1.0 / 120.0
const TOP := 30.25
const CHECKS := [0.0, 55.0, 132.0, 165.0, 182.0, 218.0, 250.0, 270.0, 316.0, 365.0, -1.0]
## mass, top speed, thrust, steering, lateral grip
const CHAIRS := [[80, 16.45, 10.05, 1.07, 1.08], [111, 16.77, 9.23, .99, 1.23], [74, 17.1, 9.81, 1, .92],
	[72, 16.0, 12.14, 1.14, 1.04], [119, 16.88, 8.52, .94, 1.34], [68, 17.23, 9.2, 1.03, .82]]
## bot chair, preferred lane, kick probability, drift probability, risk
const PROFILES := [[0, -.8, 1, .39, .61], [2, .29, .65, .64, .98], [1, -1.7, .67, .40, .22], [1, .4, .55, .31, .52],
	[0, -.1, .54, .5, .28], [0, -1.15, .70, .53, .73], [2, .48, .57, .60, .86], [1, .91, .74, .43, .75],
	[2, .62, .86, .78, .91], [0, -.34, .57, .53, .63]]
const TRAY_S := CupRules.TRAY_S
const PANEL_LEN := CupRules.PANEL_LEN
const PANEL_W := CupRules.PANEL_W
const PANEL_PAIR_W := CupRules.PANEL_PAIR_W
const PANELS := CupRules.PANELS
const SECTORS := [132.0, 270.0, 316.0]
const ITEMS := ["espresso", "reply_all", "wet_floor", "out_of_office", "takeover", "triple_shot", "priority", "airline", "handshake"]


## One tick's controls, the same for a person, a bot and a recorded tape. `back` is -1 when the
## controller has no separate kick button (the bots' single swivel button).
class Cmd:
	extends RefCounted
	var steer := 0.0
	var gas := false
	var brake := false
	var drift := false
	var back := -1
	var item := false
	var recover := false
	var nitro := false
	var sustain := false


class Tray:
	extends RefCounted
	var s := 0.0
	var x := 0.0
	var item := 0
	var active := true
	var respawn := 0.0
	var stream_index := 0


class Hazard:
	extends RefCounted
	var s := 0.0
	var x := 0.0
	var mail := true
	var life := 0.0
	var wing := 0
	var owner := 0
	var seen := 0


class Rider:
	extends RefCounted
	var id := 0
	var chair := 0
	var slot := 0
	var kit := 0
	var delay := 0.0
	var human := false
	var name := ""
	var rank := 1
	var lap := 1
	var finish := 0.0
	var reported := false
	var cp := 0
	var s := 0.0
	var x := 0.0
	var y := 0.0
	var v := 0.0
	var vx := 0.0
	var vy := 0.0
	var surface := "stone"
	var phase := 0.0
	var lean := 0.0
	var yaw := 0.0
	var angular := 0.0
	var seat := 0.0
	var swivel := 0.0
	var spin_dir := 1.0
	var turns := 0
	var suspension := 0.0
	var spring := 0.0
	var glance := 0.0
	var stage := 0
	var perfect := false
	var slip_angle := 0.0
	var snag_dir := 0.0
	var charge := 0.0
	var recover_window := 0.0
	var lock := 0.0
	var target := -1
	var item := -1
	var charges := 0
	var reverse := 0.0
	var plan := 0
	var noise := 0.0
	var was_straight := -1
	var drift_held := false
	var drift_held_prev := false
	var kick := false
	var kick_age := 0.0
	var busy := false
	var brake := false
	var drifting := false
	var gas := false
	var last_drift := false
	var ramp := false
	var meeting := false
	var inspected := false
	var coasted := false
	var deflect := false
	var airborne := false
	var launched := false
	var in_coffee := false
	var lock_armed := false
	var lock_lane := 0.0
	var file_seat := -1
	var file_side := false
	var brief := 0.0
	var pad_id := -1
	var pad_gain := 0
	var grade := 0
	var nitro := 1.0
	var nitro_hold := 0.0
	var last_pad := -20.0
	var warning_after := 0.0
	var chain := 0
	var feat := ""
	var trait_id := 0
	var lane_side := 0.0
	var last_side := 99.0
	var apex := 0.0
	var stamp_at := {}
	var refund_cap := 0.0
	var refuel_at := -200.0
	var handshake := -1
	var tail := -1
	var to_pass := -1
	var drift_side := 0.0
	var ready_spin := false
	var used_clock := false
	var left_early := false
	var copied := false
	var spilt := false
	var presenting := false
	var denied := false
	var caught_at := 0
	var training := false
	var escaped := 0
	var checked_out := false
	var leader_photo := false
	var stolen := false
	var deck := 0
	var boost_seq := 0
	var punch := 0.0
	var filer := -1
	var laps: Array[float] = []
	var lap_start := 0.0
	var splits: Array[float] = []
	var stats := {"cleanPass": 0, "bonus": 0, "chain": 0, "awards": {}, "flips": 0, "damage": 0, "overtime": 0.0,
		"passes": 0, "kicks": 0, "drifts": 0, "boosts": 0, "spins": 0, "clean": 0, "items": 0, "top": 0.0,
		"shortcuts": 0, "backwards": 0.0, "hits": 0, "driftBoosts": 0, "recoveries": 0}
	# clocks (spec §9), seconds
	var boost := 0.0
	var shield := 0.0
	var spin := 0.0
	var wet := 0.0
	var slip := 0.0
	var protection := 0.0
	var drag := 0.0
	var impact := 0.0
	var wall := 0.0
	var glancing := 0.0
	var shock := 0.0
	var cool := 0.0
	var draft := 0.0
	var item_wait := 0.0
	var ai_error := 0.0
	var decision := 0.0
	var near_wait := 0.0
	var brace := 0.0
	var surge := 0.0
	var lockout := 0.0
	var stage_hold := 0.0
	var chain_time := 0.0
	var draft_cue := 0.0
	var draft_lock := 0.0
	var paper_lock := 0.0
	var refund := 0.0
	var landing := 0.0
	var transfer := 0.0
	var pass_window := 0.0
	var shot := 0.0
	var stamp := 0.0
	var nitro_time := 0.0
	var pad_time := 0.0
	var link_time := 0.0
	var kick_lock := 0.0
	var slingshot := 0.0
	var after_spin := 0.0
	var loading := 0.0
	var nitro_gate := 0.0
	var stunt := 0.0
	var studio := 0.0
	var joke_time := 0.0
	var check_lead := 0.0
	var traded := 0.0
	var pad_guard := 0.0
	var notice_time := 0.0
	var rehired := 0.0
	var terminated := 0.0
	var grade_time := 0.0
	var defense := 0.0
	var lock_alert := 0.0
	var filed := 0.0
	var recover_launch := 0.0
	var snag := 0.0

	func tick_clocks(h: float) -> void:
		boost = maxf(0.0, boost - h) if boost > 0.0 else boost
		shield = maxf(0.0, shield - h) if shield > 0.0 else shield
		spin = maxf(0.0, spin - h) if spin > 0.0 else spin
		wet = maxf(0.0, wet - h) if wet > 0.0 else wet
		slip = maxf(0.0, slip - h) if slip > 0.0 else slip
		protection = maxf(0.0, protection - h) if protection > 0.0 else protection
		drag = maxf(0.0, drag - h) if drag > 0.0 else drag
		impact = maxf(0.0, impact - h) if impact > 0.0 else impact
		wall = maxf(0.0, wall - h) if wall > 0.0 else wall
		glancing = maxf(0.0, glancing - h) if glancing > 0.0 else glancing
		shock = maxf(0.0, shock - h) if shock > 0.0 else shock
		cool = maxf(0.0, cool - h) if cool > 0.0 else cool
		draft = maxf(0.0, draft - h) if draft > 0.0 else draft
		item_wait = maxf(0.0, item_wait - h) if item_wait > 0.0 else item_wait
		ai_error = maxf(0.0, ai_error - h) if ai_error > 0.0 else ai_error
		decision = maxf(0.0, decision - h) if decision > 0.0 else decision
		near_wait = maxf(0.0, near_wait - h) if near_wait > 0.0 else near_wait
		brace = maxf(0.0, brace - h) if brace > 0.0 else brace
		surge = maxf(0.0, surge - h) if surge > 0.0 else surge
		lockout = maxf(0.0, lockout - h) if lockout > 0.0 else lockout
		stage_hold = maxf(0.0, stage_hold - h) if stage_hold > 0.0 else stage_hold
		chain_time = maxf(0.0, chain_time - h) if chain_time > 0.0 else chain_time
		draft_cue = maxf(0.0, draft_cue - h) if draft_cue > 0.0 else draft_cue
		draft_lock = maxf(0.0, draft_lock - h) if draft_lock > 0.0 else draft_lock
		paper_lock = maxf(0.0, paper_lock - h) if paper_lock > 0.0 else paper_lock
		refund = maxf(0.0, refund - h) if refund > 0.0 else refund
		landing = maxf(0.0, landing - h) if landing > 0.0 else landing
		transfer = maxf(0.0, transfer - h) if transfer > 0.0 else transfer
		pass_window = maxf(0.0, pass_window - h) if pass_window > 0.0 else pass_window
		shot = maxf(0.0, shot - h) if shot > 0.0 else shot
		stamp = maxf(0.0, stamp - h) if stamp > 0.0 else stamp
		nitro_time = maxf(0.0, nitro_time - h) if nitro_time > 0.0 else nitro_time
		pad_time = maxf(0.0, pad_time - h) if pad_time > 0.0 else pad_time
		link_time = maxf(0.0, link_time - h) if link_time > 0.0 else link_time
		kick_lock = maxf(0.0, kick_lock - h) if kick_lock > 0.0 else kick_lock
		slingshot = maxf(0.0, slingshot - h) if slingshot > 0.0 else slingshot
		after_spin = maxf(0.0, after_spin - h) if after_spin > 0.0 else after_spin
		loading = maxf(0.0, loading - h) if loading > 0.0 else loading
		nitro_gate = maxf(0.0, nitro_gate - h) if nitro_gate > 0.0 else nitro_gate
		stunt = maxf(0.0, stunt - h) if stunt > 0.0 else stunt
		studio = maxf(0.0, studio - h) if studio > 0.0 else studio
		joke_time = maxf(0.0, joke_time - h) if joke_time > 0.0 else joke_time
		check_lead = maxf(0.0, check_lead - h) if check_lead > 0.0 else check_lead
		traded = maxf(0.0, traded - h) if traded > 0.0 else traded
		pad_guard = maxf(0.0, pad_guard - h) if pad_guard > 0.0 else pad_guard
		notice_time = maxf(0.0, notice_time - h) if notice_time > 0.0 else notice_time
		rehired = maxf(0.0, rehired - h) if rehired > 0.0 else rehired
		terminated = maxf(0.0, terminated - h) if terminated > 0.0 else terminated
		grade_time = maxf(0.0, grade_time - h) if grade_time > 0.0 else grade_time
		defense = maxf(0.0, defense - h) if defense > 0.0 else defense
		lock_alert = maxf(0.0, lock_alert - h) if lock_alert > 0.0 else lock_alert
		filed = maxf(0.0, filed - h) if filed > 0.0 else filed
		recover_launch = maxf(0.0, recover_launch - h) if recover_launch > 0.0 else recover_launch


var track: RefCounted
var L := 0.0
var time := 0.0
var tick := 0
var seed := 0
var trial := false
var appeal := false
var duel := false
var equalized := false
var done := false
var complete := false
var riders: Array = []
var order: Array = []
var trays: Array = []
var hazards: Array = []
var props: Array = []
var candidates: Array = []
var badge_until := 0.0
var events: Array = []
var impact_seq := 0
var file_no := 0
var _rng := 0
var _streams := PackedInt64Array()
var _bot_view: BotDriver.Snapshot
var _bots: Array[BotDriver] = []
var _cup_config := {}
var cup_config: Dictionary:
	get: return _cup_config
var _empty := Cmd.new()


func _init(opts: Dictionary = {}) -> void:
	track = Track.get_shared()
	L = track.length
	trial = bool(opts.get("trial", false))
	appeal = bool(opts.get("appeal", false))
	if not trial:
		_cup_config = opts["cup_config"] if opts.has("cup_config") else CupRules.capture(opts)
		opts = _cup_config
	else:
		_cup_config.make_read_only()
	seed = int(opts.get("seed", 2008)) & CupRules.UINT32_MASK
	duel = bool(opts.get("duel", false))
	equalized = trial and not bool(opts.get("cupHandling", false))
	if duel:
		candidates = [1 + seed % 7, 1 + (seed + 3) % 7]
	props = Furniture.create()
	_rng = seed
	var me := _spawn(int(opts.get("id", 0)), int(opts.get("chair", 0)), 0)
	me.kit = int(opts.get("kit", 0))
	riders.append(me)
	if not trial:
		var field: Array = []
		for i in PROFILES.size():
			if i != me.id:
				field.append(i)
		while not field.is_empty() and riders.size() < 8:
			var pick := int(floor(random() * field.size()))
			var other: int = field[pick]
			field.remove_at(pick)
			var r := _spawn(other, int(PROFILES[other][0]), riders.size())
			r.delay = .08 + random() * .42
			riders.append(r)
		var index := 0
		for s in TRAY_S:
			for x in [-3.0, 0.0, 3.0]:
				var t := Tray.new()
				t.s = float(s)
				t.x = x
				if index < 3:
					t.item = [5, 0, 3][index]
				elif index % 6 == 4:
					t.item = 5
				else:
					t.item = (index + seed) % 9
				t.stream_index = CupRules.FIRST_TRAY_STREAM + index
				trays.append(t)
				index += 1
		if _cup_config["rules"] == CupRules.V2:
			_streams.resize(CupRules.LAST_STREAM + 1)
			for i in range(1, _streams.size()):
				_streams[i] = CupRules.stream_state(seed, i)
			_bot_view = BotDriver.Snapshot.new()
			_bots.resize(riders.size())
			var level: Dictionary = CupRules.DIFFICULTY.get(_cup_config.level, CupRules.DIFFICULTY[CupRules.DEFAULT_LEVEL])
			for slot in range(1, riders.size()):
				var delay: Array = level.delay
				riders[slot].delay = lerpf(delay[0], delay[1], _stream_random(slot))
				_bots[slot] = BotDriver.new(slot, self, Cmd.new(), _stream_random.bind(slot), level)
	order = riders.duplicate()


func _spawn(id: int, chair: int, slot: int) -> Rider:
	var r := Rider.new()
	r.id = id
	r.chair = chair
	r.slot = slot
	r.human = slot == 0
	r.rank = slot + 1
	r.s = -.65 - 2.2 * (slot >> 1)
	r.x = 1.05 if slot % 2 == 1 else -1.05
	return r


## The race's own stream (spec §3): an LCG on 32 bits.
func random() -> float:
	_rng = CupRules.advance(_rng)
	return float(_rng) / CupRules.UINT32_SIZE


func _stream_random(index: int) -> float:
	if _streams.is_empty():
		return random()
	var state := CupRules.advance(_streams[index])
	_streams[index] = state
	return float(state) / CupRules.UINT32_SIZE


func player() -> Rider:
	return riders[0]


## Nitro charge by source, one unit a full bar (nitro.js `charge`, 6f1aa06: the same values as 41370c6).
const CHARGE := {"pad": .24, "drift": .22, "perfect": .45, "spin": .27, "gap": .29, "pass": .39}


func _emit(type: String, r: Rider, detail := {}) -> void:
	var e := detail.duplicate()
	e["type"] = type
	e["slot"] = r.slot
	e["tick"] = tick
	events.append(e)


# --- one tick ---------------------------------------------------------------------------------------

func _prepare_bots(by_slot: Array) -> void:
	_bot_view.capture(self)
	for slot in range(1, riders.size()):
		if riders[slot].finish <= 0.0 and (slot >= by_slot.size() or by_slot[slot] == null):
			_bots[slot].drive(_bot_view, self)


## Advance one tick of h seconds. `cmd` drives slot 0; non-null `by_slot` controls override by slot.
func step(h: float, cmd: Cmd = null, by_slot: Array = []) -> void:
	if complete or h <= 0.0:
		return
	tick += 1
	time += h
	if not trial:
		_documents(h)
	_step_furniture(h)
	if _bot_view != null:
		_prepare_bots(by_slot)
	for r: Rider in riders:
		var c: Cmd
		if r.slot < by_slot.size() and (by_slot[r.slot] != null or _bot_view == null):
			c = by_slot[r.slot]
		elif r.slot == 0:
			c = cmd if cmd != null else _empty
		else:
			c = null
		if c == null:
			if trial or r.finish > 0.0:
				c = _empty
			elif _bot_view == null:
				c = _bot_reference(r)
			else:
				c = _bots[r.slot].command
		_move(r, h, c)
	for i in riders.size():
		for j in range(i + 1, riders.size()):
			_contact(riders[i], riders[j])
	_rank()
	for r: Rider in riders:
		var b: int = r.stats["bonus"]
		var tier := int(b >= 300) + int(b >= 1200) + int(b >= 2800) + int(b >= 5300)
		if tier > r.grade:
			r.grade = tier
			r.grade_time = 1.28
			_emit("career", r, {"tier": tier})


func _boost(r: Rider, t: float, cause: String) -> void:
	var was := r.v
	r.boost = maxf(r.boost, t)
	r.surge = .34
	r.v = minf(TOP, r.v + (3.3 if cause == "drift" else 2.9 if cause == "shot" else 2.25))
	r.stats["boosts"] += 1
	r.boost_seq += 1
	r.punch = clampf((r.v - was) / 3.0 + .12, 0.0, 1.0)
	if cause == "nitro" or cause == "drift" or cause == "spin":
		r.punch = clampf(r.punch + .18, 0.0, 1.0)
	_emit("boost", r, {"cause": cause, "seq": r.boost_seq})


func _award(r: Rider, key: String, points := 75) -> void:
	if r.finish > 0.0 or r.spin > 0.0 or r.wall > 0.0 or r.v < 5.0 or r.s < float(r.stamp_at.get(key, -100.0)) + 18.0:
		return
	r.stamp_at[key] = r.s
	r.chain = mini(3, r.chain + 1) if r.chain_time > 0.0 else 1
	r.chain_time = 3.0
	r.stamp = 1.1
	r.feat = key
	r.stats["chain"] = maxi(r.stats["chain"], r.chain)
	var value := points * r.chain
	r.stats["bonus"] += value
	r.stats["awards"][key] = int(r.stats["awards"].get(key, 0)) + value
	_emit("pay", r, {"key": key, "value": value, "chain": r.chain})


func _refill(r: Rider, source: String) -> void:
	if r.wall > 0.0 or r.spin > 0.0 or r.impact > 0.0 or r.s < r.refuel_at + 13.0:
		return
	var before := r.nitro
	r.nitro = minf(2.0, before + float(CHARGE[source]))
	r.refuel_at = r.s
	if r.human and r.nitro > before:  # the HUD's source label (6f1aa06): no effect on the race
		_emit("nitroGain", r, {"source": source, "gain": int(round((r.nitro - before) * 100.0))})


func _skills(r: Rider, h: float, turn: float, press: bool, release: bool, k: float) -> void:
	if r.v < 10.0 or r.wall > 0.0 or r.spin > 0.0 or r.impact > 0.0:
		r.draft = 0.0
		r.draft_cue = 0.0
		r.chain_time = 0.0
		return
	if absf(k) > .034 and absf(r.x) < 2.7 and r.s > r.apex + 24.0 and r.brace <= 0.0 and r.s > 0.0:
		_award(r, "Apex")
		r.apex = r.s
	if r.drifting and r.stage > 0 and k * turn > .007:
		if r.last_side == -signf(k) and r.link_time > 0.0:
			r.charge = minf(1.0, r.charge + .29)
			_award(r, "Transfer")
		r.drift_side = signf(k)
		r.last_side = signf(k)
		r.transfer = .65
		r.link_time = .954 if r.trait_id == 8 else .9
	if release and r.airborne and r.vy < 0.0 and r.y < .56:
		r.landing = .17
	if press and r.refund > 0.0:
		r.v = maxf(r.v, minf(r.refund_cap, r.v + 1.6))
		r.refund = 0.0
		_award(r, "Refund")
	if trial:
		return
	var left := INF
	var right := INF
	for b: Rider in riders:
		if b == r or b.finish > 0.0 or b.v < 4.0:
			continue
		var d := b.s - r.s
		var dx := b.x - r.x
		if d > 1.0 and d < (6.572 if r.trait_id == 9 else 6.2) and absf(dx) < .76 and r.draft_lock <= 0.0:
			if r.tail != b.slot:
				r.draft = 0.0
			r.tail = b.slot
			r.draft += h * 2.0
			if r.draft > .54:
				r.draft_cue = .589 if r.trait_id == 1 else .62
				r.draft_lock = 1.25
				r.draft = 0.0
				_emit("tow", r)
		if r.lock <= 0.0 and r.draft_cue > 0.0 and b.slot == r.tail and absf(dx) > 1.21 and d > 0.0 and d < 7.0 and absf(turn) > .1:
			r.draft_cue = 0.0
			r.slingshot = 1.6
			r.to_pass = b.slot
			_boost(r, .689 if r.trait_id == 6 else .65, "tow")
			_award(r, "Fast Track")
		if absf(d) < .48:
			if dx < 0.0:
				left = minf(left, -dx)
			else:
				right = minf(right, dx)
	if r.paper_lock <= 0.0 and minf(left, right) > 1.02 and left + right < 3.12:
		r.paper_lock = 2.0
		_boost(r, .46, "gap")
		_award(r, "Paper Cut", 150)
		_refill(r, "gap")
	if r.pass_window > 0.0 and r.handshake >= 0:
		var other := _by_slot(r.handshake)
		if other != null and r.s - other.s > 1.3:
			r.handshake = -1
			r.pass_window = 0.0
			_boost(r, 2.1, "deal")
			_award(r, "Handshake", 150)


func _by_slot(slot: int) -> Rider:
	for b: Rider in riders:
		if b.slot == slot:
			return b
	return null


func _spin(r: Rider, direction: float) -> void:
	if r.protection > 0.0 or r.spin > 0.0:
		return
	r.spin = .68
	var sg := signf(direction)
	r.spin_dir = sg if sg != 0.0 else 1.0
	r.protection = 1.55
	r.charge = 0.0
	r.boost = 0.0
	r.v *= .76
	r.stats["spins"] += 1
	_emit("spin", r)


func _threat(r: Rider, item: int, source: int) -> bool:
	if r.shield > 0.0:
		r.shield = 0.0
		r.protection = 1.0
		_emit("block", r, {"item": item, "source": source})
		return false
	if r.protection > 0.0:
		return false
	r.protection = 1.7
	r.stats["hits"] += 1
	_emit("hit", r, {"item": item, "source": source})
	return true


## The nearest rider 0.1 to 26 m ahead within 4.4 m across who can be filed on (Hostile Takeover).
func opponent(r: Rider) -> Rider:
	var best: Rider = null
	for b: Rider in riders:
		if b == r or b.finish > 0.0 or b.rehired > 0.0 or b.terminated > 0.0:
			continue
		var d := b.s - r.s
		if d > .1 and d < 26.0 and absf(b.x - r.x) < 4.4 and (best == null or b.s < best.s):
			best = b
	return best


func _use(r: Rider) -> void:
	var item := r.item
	if item < 0 or r.cool > 0.0:
		return
	var target: Rider = null
	if item == 4:
		target = opponent(r)
		if target == null:
			_emit("miss", r, {"item": item})
			r.cool = .35
			return
	if item == 7 and (r.airborne or r.ramp):
		return
	if item != 5:
		r.item = -1
		r.charges = 0
	else:
		r.charges -= 1
		if r.charges <= 0:
			r.item = -1
			r.charges = 0
	r.cool = .26 if item == 5 else .42
	if item == 5:
		_boost(r, .62, "shot")
		r.shot = .55
	if item == 6:
		badge_until = time + 3.0
	if item == 7:
		r.airborne = true
		r.launched = true
		r.vy = 3.45
		r.spring = -.62
		_emit("jump", r)
	if item == 8:
		r.pass_window = 4.0
		r.handshake = -1
	r.stats["items"] += 1
	_emit("use", r, {"item": item})
	if item == 0:
		_boost(r, 2.15, "espresso")
	if item == 1 or item == 2:
		for wing in ([-1, 0, 1] if item == 1 else [0]):
			var hz := Hazard.new()
			hz.s = track.wrap_s(r.s - 1.25)
			hz.x = r.x + wing * .44
			hz.mail = item == 1
			hz.life = 1.65 if item == 1 else 5.25
			hz.wing = wing
			hz.owner = r.id
			hazards.append(hz)
	if item == 3:
		r.shield = 6.0
	if item == 4:
		r.target = target.id
		r.file_seat = target.slot
		r.file_side = false
		r.brief = 0.0
		r.lock = 3.15
		target.lock_alert = 2.25
		target.filer = r.slot
		r.lock_lane = r.x
		r.lock_armed = false
		_emit("lock", r, {"target": target.id, "seat": target.slot})
		_emit("warning", target, {"item": item, "source": r.id})
		if target.shield > 0.0:
			_threat(target, item, r.id)
			target.defense = 1.5
			target.lock_alert = 0.0
			r.lock = 0.0
			r.target = -1
			_emit("miss", r, {"item": item})


func _drop_lock(r: Rider, target: Rider) -> void:
	r.target = -1
	r.lock = 0.0
	r.lock_armed = false
	if target != null and target.filer == r.slot:
		target.lock_alert = 0.0


func _trays(r: Rider, h: float) -> void:
	if trial:
		return
	var exchange := r.item == 4 and opponent(r) == null
	if (r.item == -1 or exchange) and r.cool <= 0.0 and r.lock <= 0.0:
		for p: Tray in trays:
			if p.active and (not exchange or p.item != 4) and absf(track.diff(r.s, p.s)) < .8 and absf(p.x - r.x) < 1.07:
				p.active = false
				p.respawn = 1.25
				r.item = p.item
				r.charges = 3 if r.item == 5 else 1
				r.item_wait = .55 + _stream_random(CupRules.FIRST_PICKUP_WAIT_STREAM + r.slot) * .68
				if exchange:
					r.traded = 1.3
				_emit("pickup", r, {"item": p.item, "exchange": exchange})
				break
	if r.lock <= 0.0:
		return
	var target := _by_slot(r.file_seat)
	var delta: float = target.s - r.s if target != null else 99.0
	var side: float = absf(target.x - r.x) if target != null else 99.0
	r.lock = maxf(0.0, r.lock - h)
	var blocked := target != null and target.shield > 0.0
	if blocked:
		_threat(target, 4, r.id)
		target.defense = 1.65
	if r.lock <= 0.0 or target == null or blocked or target.finish > 0.0 or target.terminated > 0.0 or target.rehired > 0.0 \
			or r.spin > 0.0 or r.impact > 0.0 or r.wall > 0.0 or delta < -1.5 or delta > 26.0 or side > 3.7 or (not r.lock_armed and delta < 0.0):
		_drop_lock(r, target)
		_emit("miss", r, {"item": 4})
		return
	if not r.lock_armed and delta > 0.0 and delta < 7.0 and side < 1.15:
		r.brief += h
		if r.brief >= .12:
			r.lock_armed = true
			r.lock_lane = r.x
	if r.lock_armed and delta > 0.0 and delta < 8.0 and absf(r.x - r.lock_lane) > .78 and side > 1.0:
		r.file_side = true
	if r.file_side and delta < -.12 and side >= 1.0 and target.impact <= 0.0 and target.spin <= 0.0:
		_drop_lock(r, target)
		r.filed = 1.35
		target.terminated = 1.18
		target.rehired = 3.5
		target.protection = maxf(target.protection, 2.1)
		_boost(r, 1.85, "takeover")
		file_no += 1
		_emit("fired", r, {"seat": target.slot, "source": r.slot, "serial": file_no})


func _documents(h: float) -> void:
	for tray: Tray in trays:
		if not tray.active:
			tray.respawn -= h
			if tray.respawn <= 0.0:
				tray.active = true
				tray.item = int(floor(_stream_random(tray.stream_index) * 9))
	var i := hazards.size() - 1
	while i >= 0:
		var p: Hazard = hazards[i]
		var item := 1 if p.mail else 2
		if p.mail:
			p.s = track.wrap_s(p.s - 7.0 * h)
			p.x += p.wing * 3.35 * h
		p.life -= h
		if p.life <= 0.0 or absf(p.x) > Track.EDGE + .3:
			hazards.remove_at(i)
			i -= 1
			continue
		for r: Rider in riders:
			if r.id == p.owner or r.finish > 0.0:
				continue
			var distance: float = track.diff(p.s, r.s)
			var dx := absf(p.x - r.x)
			if distance > 0.0 and distance < 11.0 and dx < 2.1 and (p.seen & (1 << r.id)) == 0:
				p.seen |= 1 << r.id
				if time >= r.warning_after:
					_emit("warning", r, {"item": item, "source": p.owner})
					r.warning_after = time + .38
			if absf(distance) > (.66 if p.mail else 1.04) or dx > (.60 if p.mail else 1.27) or r.y > .4:
				continue
			if not p.mail and (p.seen & (1 << (r.id + 10))) != 0:
				continue
			p.seen |= 1 << (r.id + 10)
			if _threat(r, item, p.owner):
				if p.mail:
					r.drag = 1.1
				else:
					r.wet = 2.0
					r.slip = .4 if r.drifting else 1.0
					r.vx += -1.6 if p.x > r.x else 1.6
			if p.mail:
				hazards.remove_at(i)
				break
		i -= 1


func _bend(s: float) -> float:
	return track.bend(s)


## The bots (spec §8): only a person's inputs.
func _bot_reference(r: Rider) -> Cmd:
	var c := Cmd.new()
	if time < r.delay:
		return c
	var prof: Array = PROFILES[r.id]
	var base: float = prof[1]
	var kicking: float = prof[2]
	var slide: float = prof[3]
	var risk: float = prof[4]
	var s: float = track.wrap_s(r.s)
	var k := _bend(s + 4.0)
	var abs_k := absf(k)
	var straight := (s > 367.0 or s < 34.0) or (s > 111.0 and s < 135.0) or (s > 291.0 and s < 334.0)
	if r.decision <= 0.0 or int(straight) != r.was_straight:
		r.was_straight = int(straight)
		r.decision = .86 + _stream_random(r.slot) * .94
		if straight:
			r.plan = 1 if _stream_random(r.slot) < kicking * .83 else 0
		else:
			r.plan = 2 if (abs_k > .025 and _stream_random(r.slot) < slide * .54) else 0
		if _stream_random(r.slot) < .072 + .035 * risk:
			r.ai_error = .42 + .65 * _stream_random(r.slot)
		r.noise = (_stream_random(r.slot) - .5) * .8
	var lane := base + r.noise
	if r.s < 5.0:
		lane = (1.0 if r.slot % 2 == 1 else -1.0) * (.65 + .88 * (r.slot >> 1))
	elif r.id == 2:
		lane = -signf(k) * minf(abs_k * 60.0, 2.2)
	elif abs_k > .025:
		lane += signf(k) * risk * .52
	if s > 27.0 and s < 52.0:
		lane = -1.52
	if s > 329.0 and s < 348.0:
		lane = -1.89
	if s > 55.0 and s < 121.0 and (r.id == 5 or r.id == 2 or r.id == 4 or r.id == 1):
		lane = -3.53
	if s > 130.0 and s < 159.0:
		if r.id == 7 or (r.id == 6 and r.lap == 2):
			lane = 3.22
		else:
			lane = -3.0 if (r.id == 2 and r.lap == 1) else 1.53
	if s > 181.0 and s < 202.0:
		lane = 3.75 if r.id == 6 else -2.48
	if s > 209.0 and s < 246.0:
		var open := door_open(time + maxf(0.0, 226.0 - s) / maxf(r.v, 6.0))
		lane = 2.4 if (r.meeting or (open and risk > .34)) else -1.93
	var inspection := r.lap > 1 and s > 281.0 and s < 314.0
	var avoidance := inspection and (r.id == 4 or r.id == 2 or r.id == 5)
	if avoidance:
		lane = -3.5
	elif inspection:
		lane = 1.0 + .56 * base
	if r.item == -1 and s > 3.0 and not inspection:
		for p: Tray in trays:
			var d: float = track.diff(p.s, s)
			if p.active and d > 0.0 and d < 10.0 and absf(p.x - lane) < 1.53:
				lane = p.x
				break
	for hz: Hazard in hazards:
		var d: float = track.diff(hz.s, s)
		if hz.owner != r.id and d < 10.0 and d > 0.0 and absf(hz.x - lane) < 1.35:
			lane = hz.x + (-1.72 if hz.x > 0.0 else 1.72)
	var behind := false
	var ahead := false
	for rival: Rider in riders:
		if rival == r or rival.finish > 0.0:
			continue
		var d: float = track.diff(rival.s, s)
		if d < 0.0 and d > -18.0:
			behind = true
		if d > 0.0 and d < 22.0:
			ahead = true
		if d < .05 or d > 6.0 or absf(rival.x - lane) > 1.04:
			continue
		var side: float
		if absf(rival.x) > 2.85:
			side = -signf(rival.x)
		else:
			side = signf(r.x - rival.x)
			if side == 0.0:
				side = 1.0
		lane = rival.x + side * (1.55 - .42 * risk)
	if r.lock_armed and r.lock > 0.0:
		lane = r.lock_lane + (1.85 if r.lock_lane < 0.0 else -1.85)
	if r.ai_error > 0.0:
		lane = -signf(k) * 2.6
	if r.s > 0.0 and r.ai_error <= 0.0:
		lane = _plan_lane(r, s, lane, risk)
	if not inspection and risk > .69 and s > 54.0 and s < 68.0 and r.ai_error <= 0.0:
		lane = -.76 + .18 * sin(float(seed + r.slot))
	lane = clampf(lane, -3.93, 3.93)
	var coast := inspection and not avoidance and s > 301.0 and s < 313.6 and r.ai_error <= 0.0
	var steer := clampf((lane - r.x - r.vx * .26) * .55 + k * 4.1, -1.0, 1.0)
	if r.snag > 0.0:
		steer = -r.snag_dir * .62
	var drift := false
	if not coast and r.ai_error <= 0.0:
		if straight and r.plan == 1 and not r.drifting:
			if not r.kick:
				steer = 0.0
			drift = true
		elif not straight and r.plan == 2 and not r.kick and r.v > 7.0 and (r.drifting or absf(steer) > .15) and r.charge < .94:
			drift = true
	var use := false
	if r.item_wait <= 0.0 and r.item >= 0:
		match r.item:
			0: use = abs_k < .036
			1, 2: use = behind
			3: use = true
			4, 8: use = ahead
			5: use = straight
			6: use = s > 189.0 and s < 225.0
			7: use = s > 134.0 and s < 148.0
	var caution := maxf(abs_k, absf(_bend(s + 8.0)))
	var blind := caution > .034
	var target_speed := (15.5 if r.plan == 2 else 13.6) + risk * .55 - minf(1.05, caution * 9.0)
	var gas := not coast and (r.ai_error <= 0.0 or r.v < 7.6) and (not blind or r.v < target_speed or (r.boost > 0.0 and r.plan == 2))
	var nitro := false
	if r.slot in candidates and extra_charge(r, s, gas):
		nitro = true
	elif straight and r.v > 10.0 and s < 24.0 and r.nitro >= 1.0 and absf(steer) < .25 and risk > .5:
		nitro = true
	c.steer = steer
	c.gas = gas
	c.drift = drift
	c.item = use
	c.nitro = nitro
	return c


## Two challengers (the duel): spend a held charge at 65–87 m or 245–266 m.
static func extra_charge(r: Rider, s: float, gas: bool) -> bool:
	return gas and r.v > 9.0 and r.nitro >= 1.0 and r.spin <= 0.0 and r.wall <= 0.0 and r.nitro_time <= 0.0 \
		and ((s >= 65.0 and s <= 87.0) or (s >= 245.0 and s <= 266.0))


## The boardroom door: open five seconds of every eight.
static func door_open(t: float) -> bool:
	return CupRules.door_open(t)


func _pose(r: Rider, h: float) -> void:
	var slide: float = clampf(-r.lean * .94 - r.slip_angle * 1.6, -1.23, 1.23) if r.drifting else -.085 * r.lean
	r.swivel = _ease(r.swivel, PI if r.kick else slide, 14.0 if r.after_spin > 0.0 else 10.7, h)
	var t := clampf(1.0 - r.spin / .68, 0.0, 1.0)
	r.seat = r.swivel + TAU * (r.turns + (r.spin_dir * t * t * (3.0 - 2.0 * t) if r.spin > 0.0 else 0.0))
	r.spring += (-r.suspension * 206.0 - r.spring * 19.0) * h
	r.suspension = clampf(r.suspension + h * r.spring, -.044, .04)
	if r.glancing <= 0.0:
		r.glance = 0.0


static func _ease(a: float, b: float, k: float, h: float) -> float:
	return a + (b - a) * (1.0 - exp(-k * h))


func _move(r: Rider, h: float, input: Cmd) -> void:
	var old_x := r.x
	var tr := -1 if equalized else r.id
	r.trait_id = tr
	var ch: Array = CHAIRS[r.chair]
	var mass := float(ch[0])
	var speed := float(ch[1]) * 1.037 + (.58 if r.kit == 1 else -.23 if r.kit == 2 else 0.0)
	var tf := 1.0
	if tr == 8:
		tf = .97
	elif tr == 0 and (r.v < 10.0 or r.recover_launch > 0.0):
		tf = 1.05
	elif tr == 5 and r.v < 10.0:
		tf = .96
	var thrust := float(ch[2]) * 1.082 * tf + (1.18 if r.kit == 1 else -.43 if r.kit == 3 else 0.0)
	var grip := float(ch[4]) * (1.05 if tr == 2 and r.v > 16.0 else 1.0) * (1.18 if r.kit == 2 else .91 if r.kit == 1 else 1.0)
	var steering := float(ch[3])
	var s: float = track.wrap_s(r.s)
	var k := _bend(s)
	var curv := absf(k)
	var p := r.s
	var had_spin := r.spin > 0.0
	r.tick_clocks(h)
	if tr == 4 and r.spin > 0.0:
		r.spin = maxf(0.0, r.spin - h * .06)
	if tr == 5 and r.slip > 0.0:
		r.slip = maxf(0.0, r.slip - h * .06)
	if tr == 7 and r.snag > 0.0:
		r.snag = maxf(0.0, r.snag - h * .06)
	if had_spin and r.spin <= 0.0:
		r.turns += int(r.spin_dir)
		if absf(r.x) < 4.1:
			_emit("save", r)
	if r.finish > 0.0:
		r.kick = false
		r.drifting = false
		r.gas = false
		r.busy = false
		r.v = maxf(0.0, r.v - h * 6.0)
		r.s += r.v * h
		r.lean = _ease(r.lean, 0.0, 7.0, h)
		r.yaw = _ease(r.yaw, 0.0, 7.0, h)
		_pose(r, h)
		return
	if input.recover:
		r.pad_guard = .68
		r.v = clampf(r.v, 0.0, 5.0)
		r.vx = 0.0; r.y = 0.0; r.vy = 0.0; r.yaw = 0.0; r.angular = 0.0; r.charge = 0.0; r.slip = 0.0; r.spin = 0.0; r.wet = 0.0
		r.boost = 0.0; r.shield = 0.0; r.drag = 0.0; r.lock = 0.0; r.snag = 0.0; r.recover_window = 0.0; r.brace = 0.0
		r.stage = 0; r.stage_hold = 0.0
		r.perfect = false
		r.target = -1
		r.x = -1.2 if (s > 217.0 and s < 248.0) else 0.0
		r.protection = 1.15
		r.ramp = false; r.meeting = false; r.deflect = false; r.airborne = false; r.launched = false
		r.stats["recoveries"] += 1
		_emit("recover", r)
	if input.item and not trial:
		_use(r)
	if r.nitro_time <= 0.0 and r.wall <= 0.0 and r.impact <= 0.0 and r.spin <= 0.0 and r.v > 5.0:
		r.nitro = minf(2.0, r.nitro + h * (.133 if r.kit == 3 else .11))
	if input.nitro and r.nitro >= 1.0 and r.spin <= 0.0 and r.wall <= 0.0 and not input.brake and r.nitro_time <= 0.0:
		r.nitro -= 1.0
		r.nitro_time = (1.4 if r.kit == 3 else 1.04) * (.95 if tr == 9 else 1.0)
		r.nitro_gate = r.nitro_time
		r.nitro_hold = 0.0
		_boost(r, r.nitro_time, "nitro")
		r.v = minf(TOP, r.v + 2.35)
		if not r.left_early:
			r.left_early = true
			_emit("five", r)
	if not input.sustain:
		r.nitro_gate = 0.0
	if r.nitro_gate > 0.0:
		r.nitro_hold += h
		if r.nitro_hold > .34 and r.nitro >= 1.0 and r.wall <= 0.0 and r.spin <= 0.0 and not input.brake:
			r.nitro -= 1.0
			r.nitro_gate = 0.0
			r.nitro_time += (1.27 if r.kit == 3 else .94) * (.95 if tr == 9 else 1.0)
			_boost(r, r.nitro_time, "double")
	var turn := clampf(input.steer, -1.0, 1.0)
	var back := input.back == 1
	if input.drift and not r.last_drift and not back:
		r.loading = .15
	r.last_drift = input.drift
	if input.brake or back or r.drifting:
		r.loading = 0.0
	var held := (input.drift or back or (r.loading > 0.0 and absf(turn) > .08)) and not input.brake
	var released := not held and r.drift_held and r.drifting
	if held and not r.drift_held:
		r.kick = absf(turn) < .14 if input.back < 0 else back
		r.drifting = not r.kick
		r.kick_age = 0.0
		r.loading = 0.0
		r.charge = 0.0
		r.transfer = 0.0
		r.drift_side = 0.0
		if r.kick:
			r.stats["kicks"] += 1
		else:
			r.stats["drifts"] += 1
		_emit("kick" if r.kick else "drift", r)
	if r.kick and held:
		r.kick_age += h
	r.ready_spin = r.kick and r.kick_age >= .42 and r.kick_age <= 1.12 and r.v > 7.0 and r.spin <= 0.0 \
		and r.wall <= 0.0 and r.impact <= 0.0 and r.kick_lock <= 0.0
	if not held and r.drift_held:
		if r.ready_spin and not input.brake:
			r.swivel -= TAU
			r.turns += 1
			r.after_spin = .38
			r.stunt = 1.05
			r.kick_lock = 2.2
			r.spring = .39
			_boost(r, .64, "spin")
			_refill(r, "spin")
			_award(r, "Full Circle", 150)
			_emit("circle", r)
		r.ready_spin = false
		if r.drifting and r.charge >= .36 and r.spin <= 0.0 and r.wall <= 0.0 and not input.brake and absf(r.vx) < 5.4:
			var perfect := r.perfect
			_boost(r, .26 + .74 * r.charge + (.49 if perfect else 0.0), "drift")
			r.stats["driftBoosts"] += 1
			_refill(r, "perfect" if perfect else "drift")
			if perfect:
				r.v = minf(TOP, r.v + 1.32)
				_award(r, "Overtime", 150)
				r.vx *= .72
				_emit("perfect", r, {"id": r.id, "charge": r.charge})
		elif r.drifting:
			r.v *= .96
		r.kick = false
		r.drifting = false
		r.perfect = false
		r.charge = 0.0
		r.stage = 0
		r.stage_hold = 0.0
	r.drift_held = held
	r.brake = input.brake
	var press := not r.gas and input.gas and not r.brake
	if press and tr == 0 and r.v > 1.0:
		r.recover_launch = .56
	if press and time > .015 and time < .21 and r.s < 0.0 and not r.used_clock:
		r.used_clock = true
		r.v += 3.4
		r.surge = .28
		_emit("clock", r)
	r.gas = (input.gas or r.kick) and not r.brake
	var stride := r.phase
	if r.gas and r.y < .3:
		var rate := (1.03 + absf(r.v) * .075) * (1.21 if r.kick else 1.0) * (1.18 if r.boost > 0.0 else 1.0)
		r.phase += h * TAU * rate
		if floor(stride / PI) != floor(r.phase / PI):
			var impulse := (.17 if r.kick else .135) * 80.0 / mass
			r.v += impulse
			r.spring -= .118
			_emit("step", r, {"foot": int(floor(r.phase / PI)) % 2})
	var wood := s >= CupRules.WOOD_START and s < CupRules.WOOD_END and r.x < CupRules.WOOD_EDGE
	var carpet := s >= 55.0 and s < 132.0 and not wood
	r.surface = "carpet" if carpet else "wood" if wood else "stone"
	var high := clampf(r.v / 8.0, 0.0, 1.0)
	var traction := grip * (1.19 if carpet else 1.0) * (.36 if r.slip > 0.0 else 1.0) * ((.79 if tr == 6 else .823) if r.drifting else 1.0)
	var scrub := k * r.v * r.v * (.29 if r.kick else .141 if r.drifting else .095) / traction
	var corner := clampf(curv * 14.0, 0.0, 1.0)
	var corner_loss := corner * (10.3 if r.kick else 1.18 if r.drifting else 2.18)
	var ideal := speed + ((3.895 if tr == 4 else 4.1) if r.kick else 0.0) + (13.5 if r.nitro_time > 0.0 else 6.5 if r.boost > 0.0 else 0.0) \
		+ (3.5 if r.lock > 0.0 else 0.0) + (1.1 if wood else 0.0) + (1.35 if r.meeting else 0.0) - (.95 if carpet else 0.0) - corner_loss \
		- absf(turn) * (1.82 if r.kick else .27 if r.drifting else .65) - (4.0 if r.drag > 0.0 else 0.0) - (4.7 if r.shock > 0.0 else 0.0)
	var roll := (.42 + .0054 * r.v * r.v) * (1.52 if carpet else 1.0) * 86.0 / mass
	var acceleration := -signf(r.v) * roll
	if r.brake:
		r.reverse += h
		if r.v > 0.0:
			acceleration = -(19.38 if tr == 3 else 20.4)
		elif r.reverse > .24:
			acceleration = maxf(-6.0, (-3.5 - r.v) * 4.0)
		else:
			acceleration = 0.0
		if r.v > 0.0 and r.v + h * acceleration < 0.0:
			acceleration = -r.v / h
	else:
		r.reverse = 0.0
		if r.gas:
			acceleration += clampf((ideal - r.v) * 2.65 + roll - .55, -8.4,
				thrust + (1.2 if r.kick else 0.0) + (9.0 if r.nitro_time > 0.0 else 4.8 if r.boost > 0.0 else 0.0) + (2.0 if r.lock > 0.0 else 0.0)) \
				* (.35 if r.y > .38 else 1.0)
	if absf(r.v) < .05 and not r.gas and not r.brake:
		r.v = 0.0
		acceleration = 0.0
	r.v = clampf(r.v + h * acceleration, -3.5, TOP)
	if r.boost > 0.0 and absf(turn) > .82 and not r.drifting:
		r.boost = maxf(0.0, r.boost - h * absf(turn) * .34)
	if r.drag > 0.0:
		r.v *= 1.0 - h * .16
	var authority := steering * (.96 if tr == 7 else 1.0) * (.925 if r.v > 23.0 else 1.0) * (.84 if r.shot > 0.0 else 1.0) \
		* (.58 if r.kick else 1.11 if r.drifting else 1.0) * (.63 if r.spin > 0.0 else 1.0)
	var target := -turn * authority * (.38 + .104 * (1.0 - high)) + k * .92 * high
	var omega := (18.9 if tr == 1 else 18.0) * maxf(.54, traction)
	r.angular += h * ((target - r.yaw) * omega * omega - r.angular * omega * 1.84)
	r.yaw = clampf(r.yaw + r.angular * h, -.85, .85)
	var rail := signf(r.x) * clampf((absf(r.x) - 3.0) / 1.6, 0.0, 1.0) * (1.0 - absf(turn)) * high
	var wanted := -sin(r.yaw) * r.v - clampf(scrub, -5.65, 5.65) - rail * 1.5
	r.vx = _ease(r.vx, wanted, 8.5 * traction * (.21 if r.y > .41 else 1.0), h)
	if r.deflect:
		r.vx = minf(r.vx, -7.8)
		r.yaw = .43
		if r.x <= .46 or r.v < 0.0:
			r.deflect = false
	r.x += h * r.vx
	r.lean = _ease(r.lean, clampf(turn * .78 + k * 4.2 * high, -1.0, 1.0), 9.0, h)
	if absf(r.x) > Track.EDGE:
		var edge := signf(r.x)
		var force := absf(r.vx)
		r.x = edge * Track.EDGE
		if r.wall <= 0.0:
			if force > 5.1 and r.v > 8.0:
				_spin(r, -edge)
			else:
				r.v *= .81
			r.spring += .29
			r.wall = .94
			r.charge = 0.0
			_emit("bump", r, {"other": -1})
		r.vx = -edge * maxf(2.85, force * .73)
		r.yaw = edge * .33
		r.angular = 0.0
	var path := clampf(1.0 - k * r.x * .81, .70, 1.29)
	var ds := h * r.v * (1.0 - (1.0 - cos(r.yaw)) * (.35 if r.drifting else .78)) / path
	r.s += ds
	r.stats["top"] = maxf(r.stats["top"], r.v)
	if r.kick:
		r.stats["backwards"] += maxf(ds, 0.0)
	var snag_before := r.snag
	var prior := r.v
	_office_contact(r, p, old_x, h, turn, released)
	if snag_before <= 0.0 and r.snag > 0.0:
		r.refund_cap = prior
	if snag_before > 0.0 and r.snag <= 0.0 and turn * r.snag_dir < -.24:
		r.refund = .21
	_skills(r, h, turn, press, not held and r.drift_held_prev, k)
	r.drift_held_prev = held
	if r.recover_window > 0.0:
		r.recover_window = maxf(0.0, r.recover_window - h)
		if r.recover_window <= 0.0 and absf(r.x) < 4.18 and r.v > 5.0 and r.spin <= 0.0 and r.wall <= 0.0:
			_emit("save", r, {"id": r.id, "desk": true})
	r.slip_angle = atan2(r.vx, maxf(.55, absf(r.v))) + r.yaw
	if r.drifting:
		var sl := clampf((absf(r.slip_angle) - .018) * 7.4, 0.0, 1.0)
		var clean := r.v > 5.5 and r.spin <= 0.0 and r.wall <= 0.0 and absf(r.x) < 4.43
		var cornering := clampf((curv - .007) * 25.0, 0.0, 1.0)
		var aligned := maxf(0.0, turn * signf(k))
		var intensity := cornering * maxf(sl, .45 * aligned) * clampf((r.v - 5.5) * .25, 0.0, 1.0)
		if clean and intensity > .012:
			r.stats["overtime"] += h
			r.charge = clampf(r.charge + h * (.26 + intensity * (1.72 + 1.02 * aligned)), 0.0, 1.0)
		else:
			r.charge = maxf(0.0, r.charge - h * (.081 if clean else 1.55))
		var stg := 2 if r.charge >= .75 else 1 if r.charge >= .36 else 0
		if stg > r.stage:
			r.stage_hold = .75 if tr == 2 else .79
			_emit("stage2" if stg == 2 else "stage1", r, {"id": r.id, "charge": r.charge})
		r.stage = stg
		r.perfect = clean and stg == 2 and r.stage_hold > .03 and absf(r.vx) < 3.15 and absf(r.yaw) < .36
	_course(r, h, p, old_x)
	_trays(r, h)
	_pose(r, h)


## The AB panel crossed by a rider moving from p to its s this tick, or -1 (spec §5.7).
func panel_crossed(r: Rider, from: float, old_x: float) -> int:
	if r.v <= 3.0 or from >= r.s or r.s <= r.last_pad + 5.0 or r.spin > 0.0 or r.wall > 0.0 or r.airborne or r.pad_guard > 0.0:
		return -1
	var origin := (r.lap - 1) * L
	for i in PANELS.size():
		var ps: float = PANELS[i][0]
		var px: float = PANELS[i][1]
		var half := (PANEL_PAIR_W if ps == 12.0 else PANEL_W) * 0.5
		var depth := PANEL_LEN * 0.5
		var ds := ps + origin - from
		var travel := r.s - from
		if ds + depth < 0.0 or ds - depth > travel or ps + origin <= r.last_pad + 5.0:
			continue
		if ps == CupRules.RAMP_PANEL:
			if not r.ramp and r.x <= 2.5:
				continue
		elif r.y > .12:
			continue
		var dx := r.x - old_x
		var lo := maxf(0.0, (ds - depth) / travel)
		var hi := minf(1.0, (ds + depth) / travel)
		var a := old_x + dx * lo
		var b := old_x + dx * hi
		if maxf(a, b) >= px - half - 1e-8 and minf(a, b) <= px + half + 1e-8:
			return i
	return -1


func _crossed(prev: float, s: float, line: float, r: Rider, p: float) -> bool:
	return prev < line and s >= line and r.s > p


func _course(r: Rider, h: float, p: float, old_x: float) -> void:
	var s: float = track.wrap_s(r.s)
	var prev: float = track.wrap_s(p)
	var candidate := r.s >= 0.0 and int(floor(r.s / L)) == r.lap - 1
	if candidate:
		var pad := panel_crossed(r, p, old_x)
		if pad >= 0:
			r.last_pad = r.s
			r.pad_time = .98
			r.pad_id = pad
			var old := r.nitro
			r.nitro = minf(2.0, old + float(CHARGE["pad"]))
			r.pad_gain = int(round((r.nitro - old) * 100.0))
			_boost(r, .76, "pad")
			_emit("approved", r, {"panel": pad, "gain": r.pad_gain})
			if pad == 8 and not r.checked_out:
				r.checked_out = true
				_emit("checkout", r)
		if _crossed(prev, s, 55.0, r, p) or _crossed(prev, s, 132.0, r, p) or _crossed(prev, s, 270.0, r, p):
			r.spring += .11
		if _crossed(prev, s, CupRules.COPIER_FIRST, r, p) or (r.lap > 1 and _crossed(prev, s, CupRules.COPIER_SECOND, r, p)):
			var center := CupRules.COPIER_FIRST_X if s < 150.0 else CupRules.COPIER_SECOND_X
			if absf(center - r.x) < 1.1 and r.y < .24:
				r.copied = true
				_emit("paper", r)
				if r.protection <= 0.0:
					if r.v > 18.6:
						_spin(r, r.x - center)
					else:
						r.v *= .76
						r.vx += 2.0 if r.x > center else -2.0
						r.protection = .89
			elif absf(r.x - center) < 1.55 and r.near_wait <= 0.0:
				r.near_wait = 2.0
				_emit("near", r)
		if s >= CupRules.RAMP_START and s < CupRules.RAMP_END and r.x > 2.5 and not r.airborne:
			r.ramp = true
			r.y = .38 * (s - CupRules.RAMP_START) / 5.0
		elif r.ramp:
			r.ramp = false
			r.airborne = true
			r.vy = 2.4 + maxf(0.0, r.v) * .09 if _crossed(prev, s, CupRules.RAMP_END, r, p) else 0.0
			r.launched = r.vy > 0.0
			if r.launched:
				_emit("jump", r)
		var coffee := (s - CupRules.PANTRY_S) ** 2 + (r.x - CupRules.PANTRY_X) ** 2 < 2.25 ** 2
		if coffee and not r.in_coffee and r.y < .23:
			r.wet = 2.35
			r.slip = .52 if r.drifting else 1.04
			r.vx += 1.38 if r.x > CupRules.PANTRY_X else -1.38
			r.spilt = true
			_emit("coffee", r)
		r.in_coffee = coffee
		if r.deflect and s >= 225.92:
			r.s -= s - 225.92
			return
		if _crossed(prev, s, CupRules.BOARD_DOOR, r, p) and r.x > .8:
			if door_open(time) or time < badge_until:
				r.meeting = true
				r.stats["shortcuts"] += 1
				r.presenting = true
				r.denied = false
				_emit("shortcut", r)
			else:
				r.deflect = true
				r.s -= s - 225.92
				r.vx = -7.8
				r.presenting = false
				r.denied = true
				_emit("door", r)
				if r.protection <= 0.0:
					_spin(r, 1.0)
				return
		if s >= CupRules.BOARD_DOOR and s < CupRules.BOARD_END:
			if r.meeting and r.x < 1.17:
				r.x = 1.17
				r.vx = maxf(0.0, r.vx)
			if not r.meeting and r.x > .43:
				r.x = .43
				r.vx = minf(0.0, r.vx)
		elif r.meeting:
			r.meeting = false
			if _crossed(prev, s, CupRules.BOARD_END, r, p):
				_boost(r, .88, "shortcut")
		if r.lap > 1 or appeal:
			if _crossed(prev, s, 282.0, r, p):
				_emit("inspect", r)
			r.busy = s >= 282.0 and prev <= 313.0 and not r.gas and not r.drift_held and not r.brake
			if s >= 305.0 and s <= 313.0 and r.x > -2.3 and not r.inspected:
				if not r.busy:
					r.caught_at = int(round(r.v * 3.6))
					r.inspected = true
					r.boost = 0.0
					r.v *= .70
					r.shock = 1.12
					r.training = true
					_emit("caught", r, {"kmh": r.caught_at})
				else:
					r.coasted = true
			if _crossed(prev, s, 313.0, r, p) and not r.inspected:
				r.inspected = true
				if not r.coasted and r.x <= -2.3:
					r.escaped += 1
					_emit("outside", r)
				if r.coasted and r.busy:
					r.stats["clean"] += 1
					_emit("busy", r)
					_boost(r, 1.58, "busy")
			if s > 313.0:
				r.busy = false
	if r.airborne:
		r.vy -= h * 10.4
		r.y += h * r.vy
		if r.y <= 0.0:
			r.airborne = false
			r.spring = -.65
			r.y = 0.0
			r.vy = 0.0
			_emit("land", r)
			if r.launched and absf(r.x) < 4.17 and absf(r.vx) < 4.1 and r.v > 5.0:
				_boost(r, 1.36 if r.landing > 0.0 else .73, "ramp")
				if r.landing > 0.0:
					_award(r, "Landing", 150)
			else:
				r.v *= .89
	var line: float = CHECKS[r.cp] if r.cp < CHECKS.size() - 1 else L
	var gate := (r.lap - 1) * L + line
	if p < gate and r.s >= gate:
		r.cp += 1
		if r.cp == CHECKS.size():
			var t := time - h * (r.s - gate) / (r.s - p)
			var lap_time := t - r.lap_start
			r.laps.append(lap_time)
			r.lap_start = t
			if r.lap == 3 or appeal:
				r.finish = t
			else:
				r.lap += 1
				r.cp = 1
				r.inspected = false
				r.coasted = false
				r.busy = false
				_emit("lap", r, {"lap": r.lap, "time": lap_time})


func _contact(a: Rider, b: Rider) -> void:
	if a.finish > 0.0 or b.finish > 0.0 or absf(a.y - b.y) > .47:
		return
	var dz: float = track.diff(b.s, a.s)
	var dx := b.x - a.x
	if absf(dz) > 1.05 or absf(dx) > 1.02:
		return
	var range := sqrt(dz * dz + dx * dx)
	if range > .99:
		return
	if a.meeting != b.meeting and minf(track.wrap_s(a.s), track.wrap_s(b.s)) >= 226.0 and maxf(track.wrap_s(a.s), track.wrap_s(b.s)) < 247.0:
		return
	var nx := dx / range if range != 0.0 else 1.0
	var nz := dz / range if range != 0.0 else 0.0
	var closing := (a.vx - b.vx) * nx + (a.v - b.v) * nz
	var ma := float(CHAIRS[a.chair][0]) * _stability(a)
	var mb := float(CHAIRS[b.chair][0]) * _stability(b)
	var push_a := a.vx * nx + a.v * nz
	var push_b := -b.vx * nx - b.v * nz
	var hit := -1 if absf(push_a - push_b) < .55 else (b.slot if push_a > push_b else a.slot)
	impact_seq += 1
	var seq := impact_seq
	var separation := (.99 - range) * .52
	var side := signf(float(a.slot - b.slot)) if absf(nx) < .06 else signf(nx)
	a.x = clampf(a.x - side * separation, -Track.EDGE, Track.EDGE)
	b.x = clampf(b.x + side * separation, -Track.EDGE, Track.EDGE)
	if closing <= .08:
		return
	var impulse := minf(7.0, closing * 1.04)
	a.vx -= impulse * nx * mb / (ma + mb)
	b.vx += impulse * nx * ma / (ma + mb)
	a.v = clampf(a.v - impulse * nz * mb / (ma + mb), -3.5, TOP)
	b.v = clampf(b.v + impulse * nz * ma / (ma + mb), -3.5, TOP)
	for rider: Rider in [a, b]:
		if rider.impact > 0.0:
			continue
		var rival: Rider = b if rider == a else a
		if closing > 5.6 and rider.v > 6.0:
			_spin(rider, rider.x - rival.x)
		rider.impact = .38
		rider.spring = .25
		rider.glance = signf(rival.x - rider.x)
		rider.glancing = .65
		_emit("bump", rider, {"other": rival.id, "seat": rival.slot, "hit": hit, "seq": seq, "closing": closing})


func _stability(r: Rider) -> float:
	return 1.06 if r.trait_id == 3 else .95 if r.trait_id == 0 else 1.0


## Ranking comparator (spec §5.10): negative when a goes first.
func _cmp(a: Rider, b: Rider) -> float:
	if a.finish > 0.0 or b.finish > 0.0:
		var fa: float = a.finish if a.finish > 0.0 else INF
		var fb: float = b.finish if b.finish > 0.0 else INF
		if fa == fb:
			return 0.0
		return fa - fb
	var d := b.s - a.s
	return d if d != 0.0 else float(a.slot - b.slot)


func _rank() -> void:
	# A stable insertion sort (eight riders), as the order of equals is part of the rules.
	for i in range(1, order.size()):
		var cur: Rider = order[i]
		var j := i - 1
		while j >= 0 and _cmp(order[j], cur) > 0.0:
			order[j + 1] = order[j]
			j -= 1
		order[j + 1] = cur
	for i in order.size():
		var r: Rider = order[i]
		if r.finish > 0.0:
			r.rank = i + 1
			if not r.reported:
				r.reported = true
				if r.human:
					done = true
				_emit("finish", r, {"kick": r.kick})
			continue
		var previous := r.rank
		r.rank = i + 1
		if r.check_lead > 0.0 and i > 0:
			r.check_lead = 0.0
		elif i == 0 and r.check_lead > 0.0 and r.check_lead < .31:
			r.check_lead = 0.0
			r.leader_photo = true
			_emit("employee", r)
		if previous > i + 1 and time > 1.0 and r.v > 4.0:
			var other: Rider = order[i + 1]
			var wide := 0
			for b: Rider in riders:
				if b.finish <= 0.0 and absf(b.s - r.s) < 1.6:
					wide += 1
			r.glance = signf(other.x - r.x)
			r.glancing = .52
			r.stats["passes"] += previous - r.rank
			if r.spin <= 0.0 and r.impact <= 0.0 and r.wall <= 0.0:
				r.stats["cleanPass"] += previous - r.rank
			if r.pass_window > 0.0 and r.impact <= 0.0:
				r.handshake = other.slot
			if r.kick and r.impact <= 0.0:
				_award(r, "Back Pay", 150)
			var credit := r.slingshot > 0.0 and r.to_pass == other.slot and r.impact <= 0.0
			if credit:
				r.slingshot = 0.0
				_refill(r, "pass")
				r.stolen = true
			if i == 0 and r.lap == 3:
				r.check_lead = .7
			_emit("pass", r, {"other": other.id, "seat": other.slot, "kick": r.kick, "wide": wide >= 3, "credit": credit})
			if absf(r.x - other.x) < 1.36 and r.impact <= 0.0 and r.near_wait <= 0.0:
				r.near_wait = 1.9
				_emit("near", r)
	var all := true
	for r: Rider in order:
		if r.finish <= 0.0:
			all = false
			break
	complete = all


# --- furniture (spec §7) ----------------------------------------------------------------------------

func _strike(r: Rider, p: Body, c: Contact, chain := 0, source: Body = null) -> void:
	var mass: float = source.mass if chain else Furniture.RIDER_MASS[r.chair]
	var vs: float = (source.vs if chain else r.v) - p.vs
	var vx: float = (source.vx if chain else r.vx) - p.vx
	var closing := -(vs * c.along + vx * c.across)
	if closing <= .3:
		return
	if p.impact > 0.0 and time - p.impact < .47:
		return
	var reduced := mass if p.fixed else mass * p.mass / (mass + p.mass)
	var impulse := reduced * closing * 1.14
	var leverage := clampf(absf(c.sz * 2.0 / p.d if c.side else c.sx * 2.0 / p.w), 0.0, 1.0)
	var power := clampf(impulse / (1550.0 if p.fixed else 300.0), .04, 1.0)
	var mobile := not p.fixed
	var was_flipped := p.flip
	var can_tip := mobile and not p.flip and p.type != "chair" and p.type != "trolley"
	var pivot_arm := p.w * .5 if c.side else p.d * .5
	var torque := impulse * (.46 + .33 * leverage) * p.h
	var threshold := p.mass * sqrt(9.81 * (.5 * p.h + pivot_arm)) * (.55 + pivot_arm * .44)
	var flip := can_tip and closing > 8.5 and leverage > .22 and torque > threshold
	if mobile:
		var push := minf(13.5, impulse / p.mass)
		p.vs -= c.along * push
		p.vx -= c.across * push
		var twist := c.sx * c.nz - c.sz * c.nx
		p.spin = clampf(p.spin + twist * impulse * 2.0 / (p.mass * (p.w * p.w + p.d * p.d)), -5.0, 5.0)
		p.sleep = false
		p.owner = r.slot
		p.chain = chain
		if flip:
			p.flip = true
			p.side = c.side
			p.dir = c.nx if c.side else -c.nz
			p.tumble = 0.0
			p.duration = clampf(.59 - power * .23, .34, .57)
			p.travel = 0.0
			p.spin *= .56
	if not chain:
		var loss := minf(.38, impulse / (mass * maxf(1.0, absf(r.v))))
		var deck := p.id == 9 and not was_flipped and flip and leverage > .55
		if deck:
			r.deck += 1
		if not p.fixed:
			r.v *= 1.0 - loss * (.11 if deck else .44 if was_flipped else .82)
		r.vx += c.across * minf(4.5, impulse / mass)
		r.angular += clampf((r.x - p.x) * power * 5.0, -3.3, 3.3)
		r.spring += .21 * power
		r.brace = .14 + power * .33
		if flip:
			r.stats["flips"] += 1
			r.recover_window = .83
	else:
		source.vs += impulse * c.along / mass
		source.vx += impulse * c.across / mass
	var shed := power >= .28 and p.power < .28
	p.power = maxf(p.power, power)
	p.impact = time
	p.seed = (((int(round(time * 120.0)) + p.id) * 2246822519) & 0xFFFFFFFF) ^ (seed & 0xFFFFFFFF)
	var amount := 2640 if flip else 16 if was_flipped else int(round((94.0 if p.fixed else 430.0) * power))
	r.stats["damage"] += amount
	_emit("flip" if flip else "shove", r, {"id": p.id, "kind": p.type, "s": p.s, "x": p.x, "yaw": p.yaw, "time": p.impact,
		"seed": p.seed, "power": power, "vs": p.vs, "vx": p.vx, "shed": shed, "amount": amount, "chain": chain})


func _tick_body(p: Body, dt: float) -> void:
	if p.sleep or p.fixed:
		return
	var was_tumbling := p.flip and p.tumble < 1.6
	if was_tumbling:
		p.tumble += dt
		var u := minf(p.tumble / p.duration, 1.0)
		var t := maxf(0.0, p.tumble - p.duration)
		var angle := PI * (u * .87 + .13 * u * u) - .24 * sin(t * 24.0) * exp(-5.0 * t)
		var span := p.w if p.side else p.d
		var a := minf(PI / 2.0, angle)
		var b := maxf(0.0, angle - PI / 2.0)
		var travel := .5 * (p.h * sin(a) + span * (1.0 - cos(a)) + span * sin(b) + p.h * (1.0 - cos(b)))
		var moved := (travel - p.travel) * p.dir
		p.travel = travel
		p.s += moved * (-sin(p.yaw) if p.side else -cos(p.yaw))
		p.x += moved * (-cos(p.yaw) if p.side else sin(p.yaw))
		var y := .5 * (absf(sin(angle)) * span + absf(cos(angle)) * p.h - p.h)
		p.vy = (y - p.y) / dt
		p.y = y
		if p.side:
			p.roll = angle * p.dir
		else:
			p.pitch = angle * p.dir
		if p.tumble >= 1.6:
			p.y = 0.0
			p.vy = 0.0
			if p.side:
				p.roll = PI * p.dir
			else:
				p.pitch = PI * p.dir
	p.s += dt * p.vs
	p.x += dt * p.vx
	p.yaw += dt * p.spin
	var drag := 1.04 if p.type == "chair" else (.99 if was_tumbling and p.tumble < p.duration else 4.42)
	p.vs *= 1.0 - dt * drag
	p.vx *= 1.0 - dt * drag
	p.spin *= 1.0 - dt * drag * .84
	var limit := 5.0 - (absf(cos(p.yaw)) * p.w + absf(sin(p.yaw)) * p.d) * .5
	if absf(p.x) > limit:
		p.x = signf(p.x) * limit
		p.vx *= -.28
	if not was_tumbling and absf(p.vs) + absf(p.vx) + absf(p.spin) < .096:
		p.vs = 0.0
		p.vx = 0.0
		p.spin = 0.0
		p.sleep = true


func _step_furniture(dt: float) -> void:
	for p: Body in props:
		if p.sleep or p.fixed:
			continue
		var s := p.s
		var x := p.x
		_tick_body(p, dt)
		if p.chain or p.vs * p.vs + p.vx * p.vx < .58:
			continue
		for other: Body in props:
			if other == p or other.type == "cable" or absf(other.s - p.s) > 4.8 or absf(other.x - p.x) > 2.5:
				continue
			if not other.fixed and not other.sleep:
				continue
			var c := Furniture.sweep(track, other, track.at(s, x), track.at(p.s, p.x), minf(.44, p.w * .45))
			if c == null:
				continue
			if other.fixed:
				var inward := p.vs * c.along + p.vx * c.across
				if inward < 0.0:
					p.vs -= inward * c.along * 1.23
					p.vx -= inward * c.across * 1.23
					p.spin *= -.35
			else:
				if p.owner >= 0 and p.owner < riders.size():
					_strike(riders[p.owner], other, c, 1, p)
				p.chain = 1
			break


func _office_contact(r: Rider, prev: float, old_x: float, h: float, turn: float, release: bool) -> void:
	if r.y > .5:
		return
	var s: float = track.wrap_s(r.s)
	var a := PackedFloat64Array()
	var b := PackedFloat64Array()
	for p: Body in props:
		if absf(s - p.s) > 4.65 or absf(r.x - p.x) > p.w * .5 + 1.6:
			continue
		if p.type == "cable":
			var side := signf(r.x - p.x)
			var edge := p.s + (r.x - p.x) * sin(p.yaw)
			if absf(r.x - p.x) > p.w * .5 or track.wrap_s(prev) + .34 > edge or s + .34 < edge or r.v < 2.0:
				continue
			r.spring += .17
			if (absf(r.vx) > 1.24 or absf(r.yaw) > .164) and r.v > 5.0 and r.protection <= 0.0:
				r.snag = .48
				var sv := signf(r.vx)
				r.snag_dir = sv if sv != 0.0 else (side if side != 0.0 else 1.0)
				r.brace = .36
				r.angular -= r.snag_dir * 6.4
				r.v *= .96
				r.spring -= .45
				_emit("snag", r, {"id": p.id, "s": p.s, "x": r.x, "power": absf(r.vx) / 6.0})
			continue
		if a.is_empty():
			a = track.at(prev, old_x)
			b = track.at(r.s, r.x)
		var c := Furniture.sweep(track, p, a, b, .348)
		if c == null:
			continue
		if not p.fixed:
			_strike(r, p, c)
			continue
		var normal := -(r.v * c.along + r.vx * c.across)
		var facing := absf(c.along) > .68
		var front := facing and normal > .2
		var side2: float
		if absf(p.x) > 2.55:
			side2 = -signf(p.x)
		else:
			side2 = signf(c.sx)
			if side2 == 0.0:
				side2 = -signf(p.x)
		if r.lockout <= 0.0 and normal > 1.3:
			_strike(r, p, c)
			r.lockout = .51
			r.v *= .76 if front else .94
			r.charge *= .42
			r.wall = .38
		if front:
			r.s = prev
			r.vx = side2 * 5.25
			r.x = clampf(old_x + r.vx * h, -4.59, 4.59)
			r.yaw = -side2 * .29
			r.angular = 0.0
		elif not facing and c.depth > 0.0:
			r.x = clampf(r.x + c.across * (c.depth + .004), -4.59, 4.59)
			if r.vx * c.across < 0.0:
				r.vx *= .06
		b = track.at(r.s, r.x)
	if r.snag > 0.0:
		if release or turn * r.snag_dir < -.24:
			r.snag = 0.0
			r.vx *= .51
			r.angular = 0.0
			r.protection = .44
			_emit("save", r, {"id": -1, "snag": true})
		else:
			r.angular -= r.snag_dir * 21.0 * h
			r.snag = maxf(0.0, r.snag - h)
			if r.snag <= 0.0:
				r.v *= .76
				r.brace = .22


func _plan_lane(r: Rider, s: float, requested: float, risk: float) -> float:
	var goal := requested
	var horizon := clampf(r.v * .96, 6.0, 16.0)
	var nearest := INF
	for p: Body in props:
		if p.type == "cable" or p.s < s - 4.0 or p.s > s + horizon + 4.0:
			continue
		var t := clampf((p.s - s) / maxf(5.0, r.v), 0.0, .8)
		var x := clampf(p.x + p.vx * t, -4.5, 4.5)
		var q := p.s + p.vs * t
		var cc := absf(cos(p.yaw))
		var ss := absf(sin(p.yaw))
		var radius := (p.w * cc + p.d * ss) * .5 + .65 - risk * .19
		var length := (p.d * cc + p.w * ss) * .5 + .4
		var gap := q - s - length
		if gap > horizon or q + length < s - .38 or gap > nearest:
			continue
		var lane := r.x + (goal - r.x) * minf(1.0, .5 + t)
		if absf(lane - x) > radius and absf(goal - x) > radius:
			continue
		nearest = gap
		var left := x - radius - .19
		var right := x + radius + .19
		var ca := absf(left - r.x) + absf(left - requested) * .26 + (6.0 if left < -4.1 else 0.0)
		var cb := absf(right - r.x) + absf(right - requested) * .26 + (6.0 if right > 4.1 else 0.0)
		goal = left if ca < cb else right
	return goal
