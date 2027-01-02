extends Node
## The streak for daring driving (F, 2027-01-01: make driving around fun): close passes, slides and broken fences in
## one go count up, each a note higher; calm driving banks them, a crash loses them. Only in free driving: no mission,
## job, chase or card. Sound first, then one small pill at the top once there are two in a row (daring_pill.gd), and
## nothing to press. Numbers and words are in data/daring.json.
##
## A pass counts only against something that drives, never against a person: a walker who has to jump aside ends the
## streak without pay. Traffic is asked 4 times a second who is near; only those few are followed every tick.

const Traffic := preload("res://scripts/traffic.gd")
const Pill := preload("res://scripts/daring_pill.gd")
const Lang := preload("res://scripts/lang.gd")
const Access := preload("res://scripts/access.gd")
## Who may be passed before the next look around: everybody this near (m).
const NEAR := 42.0
const LOOK := 0.25
const LEVEL := 2.5
## The notes of a rising streak: a major pentatonic over the first, in half steps.
const STEPS := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]

var car: CharacterBody3D
var traffic: Traffic
var wallet: Node
var sfx: Node3D
var hud: CanvasLayer
## () -> bool: the player drives freely (main.gd's own test for a start the player asks for).
var free_drive: Callable
var rules := {}
var log_on := false
var spent_usec := 0

## The streak: how many in a row, their points, calm seconds left.
var count := 0
var points := 0
var left := 0.0
var banked := 0
var lost := 0
var best := 0
var pill: Pill
## The last thing done, and the language the pill says it in.
var _last := ""
var _said := ""
var _clock := 0.0
var _look := 0.0
var _free := false
## Those near: [driver, generation, metres ahead at the last tick].
var _near: Array = []
## Driver's id and generation -> when it may count again.
var _rest := {}
var _slide := 0.0
var _slide_wait := 0.0
var _smash_at := -INF
var _hit_at := -INF
## Paid in the cap's window: [clock, zł, respect].
var _paid: Array = []


static func make(game: Node) -> Node:
	if game.flags.daring_flag == "0" or game.traffic == null or game.wallet == null \
			or (game.flags.daring_flag == "" and not game.flags._crash_auto):
		return null
	var it := new()
	it.name = "Daring"
	it.car = game.car
	it.traffic = game.traffic
	it.wallet = game.wallet
	it.sfx = game.sfx
	it.hud = game.hud
	it.log_on = game.flags.daring_flag == "log"
	it.free_drive = func() -> bool:
		return game.car.visible and not game.car.parked and game.hud.street_control() \
				and (game.first10 == null or not game.first10.guided()) \
				and String(game.activities.player_world_block.call(null, false)) == "" \
				and not game.activities.automatic_offers_held() \
				and not (game.fotka != null and game.fotka.is_open()) and not (game.promo != null and game.promo.holds_car())
	if game.road_life != null:
		game.road_life.free_drive = it.free_drive
	it.setup(read())
	var bench_folk: Node = game.crowds.bench_folk if game.crowds != null else null
	for owner: Node in [game.walkers, game.life, game.fans, bench_folk]:
		if owner != null:
			owner.person_disturbed.connect(it.crash)
	if game.soft_things != null:
		game.soft_things.broke.connect(func(_id: String, _panel: int, _kind: StringName, _at: Vector3, _dir: Vector3, _speed: float) -> void: it.smashed())
	game._build_ctx().world.add_child(it)
	return it


static func read() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/daring.json"))


func setup(r: Dictionary) -> void:
	rules = r
	process_priority = 10  # the car and the traffic have moved
	car.impact.connect(func(_other: Object, speed: float) -> void: hit(speed))
	car.traffic_contact.connect(func(_other: Object, speed: float) -> void: hit(speed))
	traffic.bike_hit.connect(func(_at: Vector3, _closing: float, _keep: float, _nudge: Vector3) -> void: crash())
	car.splashed.connect(func(_speed: float) -> void: crash())
	car.relocated.connect(drop)
	if hud != null:
		pill = Pill.new()
		hud.add_child(pill)


func _physics_process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	step(dt)
	spent_usec += Time.get_ticks_usec() - t0


func step(dt: float) -> void:
	_clock += dt
	_look -= dt
	var me := car.global_position
	if _look <= 0.0:
		_look = LOOK
		_free = free_drive.call()
		_gather(me)
	if not _free:
		drop()
		return
	var b := car.global_basis
	var fwd := -Vector2(b.z.x, b.z.z).normalized()
	var mine := Vector2(car.vel.x, car.vel.z)
	var fast := mine.length()
	_passes(Vector2(me.x, me.z), fwd, mine, fast)
	_slides(dt, fast)
	if count > 0:
		left -= dt
		if pill != null:
			pill.left = clampf(left / float(rules["bank"]["calm"]), 0.0, 1.0)
			if count >= 2 and _said != Lang.code:
				_label()
		if left <= 0.0:
			_free = free_drive.call()  # a call or a chase may have begun since the last look
			if _free:
				bank()
			else:
				drop()


func _gather(me: Vector3) -> void:
	var kept := {}
	for row: Array in _near:
		kept[row[0]] = row
	_near = []
	if not _free or car.vel.length() < float(rules["close"]["speed"]) * 0.6:
		return
	for d: Traffic.Driver in traffic.drivers():
		if absf(d.pos.x - me.x) > NEAR or absf(d.pos.z - me.z) > NEAR or d.parked or d.ghost or not d.active or absf(d.pos.y - me.y) > LEVEL:
			continue
		var row: Array = kept.get(d, [])
		_near.append(row if not row.is_empty() and row[1] == d.generation else [d, d.generation, NAN])
	for key: int in _rest.keys():
		if float(_rest[key]) < _clock:
			_rest.erase(key)


## The moment the player's middle goes past the other's: the gap between the two sides then.
func _passes(me: Vector2, fwd: Vector2, mine: Vector2, fast: float) -> void:
	var c: Dictionary = rules["close"]
	for row: Array in _near:
		var d: Traffic.Driver = row[0]
		if d.generation != row[1]:
			row[2] = NAN
			continue
		var rel := Vector2(d.pos.x, d.pos.z) - me
		var ahead := rel.dot(fwd)
		var was: float = row[2]
		row[2] = ahead
		if is_nan(was) or was <= 0.0 or ahead > 0.0 or fast < float(c["speed"]) or d.v < 1.0:
			continue
		var way := Vector2(-sin(d.yaw), -cos(d.yaw))
		var kind := pass_kind(c, side_gap(rel.cross(fwd), way.dot(fwd), car.half.x, d.size), (mine - way * d.v).dot(fwd), way.dot(fwd))
		var key := d.get_instance_id()
		if kind == "" or _rest.has(key) or _clock - _hit_at < 1.0:
			continue
		if add(kind):
			_rest[key] = _clock + float(c["rest"])


## Metres between the two flanks: `side` between the middles, `facing` the cosine between the headings.
static func side_gap(side: float, facing: float, half: float, size: Vector3) -> float:
	var turned := sqrt(maxf(0.0, 1.0 - facing * facing))
	return absf(side) - half - size.x * 0.5 * absf(facing) - size.z * 0.5 * turned


static func pass_kind(c: Dictionary, gap: float, closing: float, facing: float) -> String:
	if gap < -0.3 or closing < float(c["closing"]) or absf(facing) < 0.8:
		return ""
	if facing < 0.0 and closing >= float(c["oncoming"]):
		return "oncoming" if gap <= float(c["oncoming_gap"]) else ""
	return "close" if gap <= float(c["gap"]) else ""


func _slides(dt: float, fast: float) -> void:
	var s: Dictionary = rules["drift"]
	_slide_wait -= dt
	if car.slip < float(s["slip"]) or fast < float(s["speed"]) or _clock - _hit_at < 0.8:
		_slide = 0.0
		return
	_slide += dt
	if count > 0:
		left = maxf(left, 1.0)  # a long slide isn't calm driving
	if _slide >= float(s["hold"]) and _slide_wait <= 0.0 and add("drift"):
		_slide_wait = float(s["again"])


func smashed() -> void:
	if _free and _clock - _smash_at > float(rules["smash"]["gap"]) and add("smash"):
		_smash_at = _clock


## One more daring thing, if the drive is still free when it earns its reward.
func add(kind: String) -> bool:
	_free = free_drive.call()
	if not _free:
		drop()
		return false
	count += 1
	points += int(rules["points"][kind])
	left = float(rules["bank"]["calm"])
	if sfx != null:
		if kind == "close" or kind == "oncoming":
			sfx.play("daring_pass")
		sfx.play("daring_note", 0.0, note(count))
	Access.buzz(18, 0.25)
	if car.has_method("nitro_add"):
		car.nitro_add(float(rules["nitro"][kind]))
	if count >= 2 and pill != null:
		_last = kind
		_label()
	_log("%s, %d in a row, %d points" % [kind, count, points])
	return true


static func note(n: int) -> float:
	return pow(2.0, float(STEPS[clampi(n - 1, 0, STEPS.size() - 1)]) / 12.0)


## The best row of the table these points reach (the first one below it).
func tier() -> Dictionary:
	var best_row: Dictionary = rules["tiers"][0]
	for row: Dictionary in rules["tiers"]:
		if points >= int(row["points"]):
			best_row = row
	return best_row


func bank() -> void:
	var n := count
	var row := tier()
	if points < int(row["points"]) or n < 2:
		_clear()
		return
	banked += 1
	best = maxi(best, n)
	var pay := room(int(row["zl"]), int(row["respect"]))
	_clear()
	if pay.x > 0:
		_paid.append([_clock, pay.x, pay.y])
		wallet.pay(pay.x, pay.y)
	if sfx != null:
		sfx.play("daring_bank")
	if pill != null:
		pill.show_end(Lang.pick(row["pl"], row["en"]), n, true)
	_log("banked %d: +%d zł, +%d respect" % [n, pay.x, pay.y])


## What of this pay the cap still lets through.
func room(zl: int, respect: int) -> Vector2i:
	var cap: Dictionary = rules["cap"]
	_paid = _paid.filter(func(p: Array) -> bool: return _clock - float(p[0]) < float(cap["window"]))
	var had := Vector2i.ZERO
	for p: Array in _paid:
		had += Vector2i(p[1], p[2])
	return Vector2i(clampi(int(cap["zl"]) - had.x, 0, zl), clampi(int(cap["respect"]) - had.y, 0, respect))


func hit(speed: float) -> void:
	if speed >= float(rules["bank"]["hit"]):
		_log("a hit at %.1f m/s, %d gone" % [speed, count])
		crash()


func crash() -> void:
	_hit_at = _clock
	if count >= 2:
		lost += 1
		if sfx != null:
			sfx.play("daring_lost")
		if pill != null:
			pill.show_end(_word("lost"), count, false)
		_log("lost %d" % count)
	_clear()


## Over without pay or a word: a card, a mission, a tow.
func drop() -> void:
	if count > 0:
		_log("dropped %d%s" % [count, "" if _free else ", not free"])
		if pill != null:
			pill.away()
	_clear()


func _clear() -> void:
	count = 0
	points = 0
	left = 0.0


## The running pill in the language of now.
func _label() -> void:
	_said = Lang.code
	pill.show_streak(Lang.pick(tier()["pl"], tier()["en"]), count, _word(_last))


func _word(kind: String) -> String:
	var pair: Array = rules["words"][kind]
	return Lang.pick(pair[0], pair[1])


func _log(text: String) -> void:
	if log_on:
		print("daring: %s (%.1f s)" % [text, _clock])


func _exit_tree() -> void:
	_log("end, %d banked, %d lost, best %d" % [banked, lost, best])
