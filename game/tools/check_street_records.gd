extends SceneTree

const Roads := preload("res://scripts/street_records.gd")
const Rules := preload("res://scripts/street_record_rules.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Fakes := preload("res://tools/fakes.gd")
const Messages := preload("res://scripts/messages.gd")

class TestHud extends Fakes.Hud:
	func _init() -> void:
		messages = Messages.new()
	var flashes := 0
	var mute := true

	func street_flash() -> bool:
		if not mute:
			flashes += 1
		return not mute

	func street_receipt(id: String, pair: Array, life: float, available: Callable) -> int:
		if mute:
			return Messages.DROP
		return messages.request({"channel": "toast", "id": id, "optional": true, "priority": Messages.INFO,
				"text_pl": pair[0], "text_en": pair[1], "expires": life, "availability": available})


class TestWallet extends Fakes.Wallet:
	var batches := 0

	func settle(fn: Callable) -> void:
		batches += 1
		fn.call()


var failures := PackedStringArray()
var roads: Roads
var hud: TestHud
var wallet: TestWallet
var map: Fakes.FlatMap
var rows: Array[Dictionary] = []


func _initialize() -> void:
	Fakes.require_fixed_fps(self, "check_street_records")
	_run.call_deferred()


func expect(ok: bool, label: String) -> void:
	if not ok:
		failures.append(label)


func _run() -> void:
	for fps in [30, 60, 120]:
		_fixture()
		_drive(-3.0, 153.0, fps)
		var result: Dictionary = wallet.keep.get(Roads.STREET_KEY, {}).get("Tamka", {})
		expect(absf(float(result.get("ms", 0)) - 15000) <= 100.0, "%d fps times the observed 150 m" % fps)
		expect(wallet.keep.get(Roads.RADAR_KEY, {}).get("test") == 36, "photograph interpolates speed")
		expect(rows.size() == 2 and wallet.money == 0 and wallet.respect == 0 and wallet.cautions_today == 0, "both completions are passive")
		_clear()
	_fixture(true)
	for i in 159:
		var s := float(i) + 7.0
		var h: Vector2 = roads.graph.direction(0, s)
		var p: Vector2 = roads.graph.point_at(0, s, lerpf(-1.5, 1.5, clampf((s - 25.0) / 125.0, 0.0, 1.0)))
		roads._clock += 0.1
		roads._sample(Vector3(p.x, 0.0, p.y), h, 36.0, 10.0, true)
		if not roads._pending.is_empty() and roads._clock >= float(roads._pending[0].ready):
			roads._commit()
	var curved: Dictionary = wallet.keep.get(Roads.STREET_KEY, {}).get("Tamka", {})
	expect(absf(float(curved.get("ms", 0)) - 15000) <= 100.0, "a curved block stays locked through a lane change")
	_clear()
	_fixture()
	_drive(5.0, 153.0)
	expect(not wallet.keep.has(Roads.STREET_KEY), "mid-block spawn cannot set a street record")
	_clear()
	_fixture()
	_drive(-3.0, 153.0, 60, 7.0)
	expect(wallet.keep.is_empty(), "a different level cannot score")
	_clear()
	_fixture()
	_drive(71.0, 76.0)
	expect(not roads._pending.is_empty() and rows.is_empty(), "camera waits for the next reaction update")
	roads._unsafe()
	_drive(76.0, 80.0)
	expect(rows.is_empty() and wallet.keep.is_empty(), "a late same-pass reaction vetoes the photo")
	_clear()
	_fixture()
	_drive(-3.0, 35.0)
	roads._clock += 0.1
	roads._sample(_point(34.0), Vector2.LEFT, 36.0, -10.0, true)
	_drive(34.0, 153.0)
	expect(not wallet.keep.has(Roads.STREET_KEY), "rolling back invalidates the block")
	_clear()
	_fixture()
	_drive(-3.0, 72.0)
	roads._unsafe()
	_drive(72.0, 153.0)
	expect(wallet.keep.is_empty() and hud.flashes == 0, "muted reaction cancels both passes")
	roads._interrupt()
	roads._clock = roads._unsafe_at + 4.59
	_drive(71.0, 75.8)
	expect(wallet.keep.is_empty(), "crossing at 4.99 s cannot count")
	roads._interrupt()
	roads._clock = roads._unsafe_at + 5.01
	_drive(-3.0, 153.0)
	expect(rows.size() == 2, "fresh approach after 5.01 s can count")
	_clear()
	_fixture()
	_drive(-3.0, 35.0)
	roads._clock += 0.5
	_drive(35.0, 153.0)
	expect(not wallet.keep.has(Roads.STREET_KEY), "a sample hole invalidates timing")
	_clear()
	_fixture()
	_drive(-3.0, 75.1, 60, 0.0, false)
	expect(wallet.keep.is_empty(), "blocked approaches cannot count")
	_drive(75.1, 153.0)
	expect(wallet.keep.is_empty(), "reopening admission mid-block cannot resume timing")
	_clear()
	_fixture()
	_drive(-3.0, 35.0)
	var p := _point(35.0)
	for i in 30:
		roads._clock += 0.1
		roads._sample(p, Vector2.RIGHT, 0.0, 0.0, true)
	_drive(35.0, 153.0)
	var waited: Dictionary = wallet.keep.get(Roads.STREET_KEY, {}).get("Tamka", {})
	expect(absf(float(waited.get("ms", 0)) - 18000) <= 100.0, "a stopped car stays on the clock")
	_clear()
	_fixture()
	roads._stage({"kind":"street", "id":"Tamka", "ms":15000, "cm":15000, "token":1})
	roads._stage({"kind":"radar", "id":"test", "kmh":52, "token":2})
	roads._clock += 1.0
	roads._commit()
	expect(wallet.batches == 1 and rows.size() == 2, "coincident PBs settle together")
	roads._stage({"kind":"street", "id":"Tamka", "ms":20000, "cm":20000, "token":3})
	roads._clock += 1.0
	roads._commit()
	expect(wallet.batches == 1 and rows.back().repeat and not rows.back().pb, "equal pace repeats without a save")
	hud.mute = false
	roads._stage({"kind":"radar", "id":"test", "kmh":53, "token":4})
	roads._clock += 1.0
	roads._commit()
	expect(hud.flashes == 0, "a photo without a visible receipt cannot highlight the speed plate")
	roads._receipt = {"token":4, "entry":false, "photo":true, "shown":false}
	roads._caption_displayed({"id":Roads.RECEIPT_ID})
	roads._caption_displayed({"id":Roads.RECEIPT_ID})
	expect(hud.flashes == 1, "the placed photo highlights the plate once")
	_clear()
	var cleaned := Rules.clean_saved({" Tamka ": {"ms":15000, "cm":15000}, "Bad": {"ms":2}, "Other": {"ms":INF, "cm":5}}, {"Tamka":true, "Other":true}, 192)
	expect(cleaned.size() == 1 and Rules.time_to_beat(cleaned.get("Tamka", {}), 20000) == 20000, "cleaned distance scales the target")
	var over := {}
	for i in 193:
		over["Street %03d" % i] = {"ms":12000,"cm":12000}
	expect(Rules.clean_saved(over, over, 192).size() == 192 and Rules.clean_saved(4, over, 192).is_empty(),
			"the save loader bounds the catalogue and rejects malformed sections")
	expect(Rules.better(19500, 20000, cleaned.get("Tamka", {})), "a longer block can beat the saved pace")
	expect(Roads.friend_name("Tamka", {"qskip_padel": 1}, {}) == ["Kierowca", "Driver"], "a skip alone gives the neutral driver")
	expect(Roads.friend_name("Tamka", {"qdone_padel": 1}, {}) == ["Kuba", "Kuba"], "a completed chapter supplies its friend")
	for f in failures:
		print("check_street_records: FAIL " + f)
	if failures.is_empty():
		print("check_street_records: OK")
	quit(0 if failures.is_empty() else 1)


func _fixture(curved := false) -> void:
	rows.clear()
	wallet = TestWallet.new()
	hud = TestHud.new()
	map = Fakes.FlatMap.new()
	roads = Roads.new()
	var line := [-10,0,65,0,115,12,160,12] if curved else [-10,0,160,0]
	roads.graph = LaneGraph.new({"nodes":[-10, 0, 160, line.back()], "scc":[1, 1], "ctrl":[], "edges":[
		{"a":0,"b":1,"p":line,"s0":10,"s1":160,"n":2,"o":-1.5,"lw":3.0,"v":15,"k":"tertiary","name":"Tamka"}
	]}, map)
	roads.hud = hud
	roads.wallet = wallet
	roads._settings = {"bands_kmh":[25, 50]}
	roads._index_edges()
	roads.cameras = {"test":{"id":"test", "edge":0, "s":85.0}}
	roads.cameras_by_edge = {0:[roads.cameras.test]}
	roads.exposure.connect(func(stage: String, row: Dictionary):
		if stage == "completed":
			rows.append(row))


func _point(x: float, y := 0.0) -> Vector3:
	return Vector3(x, y, lerpf(-1.5, 1.5, clampf((x - 80.0) / 30.0, 0.0, 1.0)))


func _drive(from: float, to: float, fps := 60, y := 0.0, admitted := true) -> void:
	var steps := ceili((to - from) * fps / 10.0)
	var last_sample := -INF
	for i in range(steps + 1):
		var x := lerpf(from, to, float(i) / steps)
		if i > 0:
			roads._clock += (to - from) / (10.0 * steps)
		if roads._clock - last_sample + 0.000001 >= Roads.SAMPLE:
			last_sample = roads._clock
			roads._sample(_point(x, y), Vector2.RIGHT, 36.0, 10.0, admitted and roads._clean())
		if not roads._pending.is_empty() and roads._clock >= float(roads._pending[0].ready):
			roads._commit()


func _clear() -> void:
	roads.free()
	wallet.free()
	hud.free()
	map.free()
