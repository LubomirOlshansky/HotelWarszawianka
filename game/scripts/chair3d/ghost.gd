extends RefCounted
## Circle Back's ghost (replay.js `Recorder.samples` and `ghostAt`, ref 41370c6): the player's whole Time
## Trial as a pose stream, pure and static. floor.gd records slot 0 HZ times a second of race time from GO
## (`add`), packs the run into bytes when it beats the best (`encode`), chair_race.gd keeps them in
## wallet.gd's [keep] as base64 (`chair_ghost_floor38_r<rev>`, its time in [best] under `ah_key`), and the
## next trial draws a see-through rider at `rider_at(t)` (stage.gd `ghost`). The web game samples 24 times a
## second with ten numbers; this keeps the same ten at HZ in SAMPLE bytes, so three laps (about 80 s) are
## about 13 KB of base64. A ghost is a view thing only: the sim never reads it, so a race with one is the
## race without it to the bit.
##
## Format 1: FORMAT, the driver id and the chair (a byte each), then per sample: s (u16, (s + S_OFF) * 32), x (s16, x * 4000), y (u8,
## y * 100), v (u8, v * 5), yaw, seat and phase (u8 each, a turn in 256 steps), lean (s8, lean * 100),
## flags (u8: 1 kick, 2 drifting).

const Race := preload("res://scripts/chair3d/race.gd")

const FORMAT := 1
const HZ := 15.0
const SAMPLE := 11
## The longest run kept: 4 minutes (the web game stops at 6000 samples, 250 s).
const MAX := 3600
const S_OFF := 16.0
static var _B64 := RegEx.create_from_string("^[A-Za-z0-9+/]+={0,2}$")

const HEAD := 3

var _bytes := PackedByteArray([FORMAT, 0, 0])
var _next := 0.0


func _init(id := 0, chair := 0) -> void:
	_bytes[1] = clampi(id, 0, 255)
	_bytes[2] = clampi(chair, 0, 255)


## Takes slot 0's pose when race time `t` reaches the next sample (the clock's `on_tick`).
func add(r: RefCounted, t: float) -> void:
	if t + 1e-9 < _next or count(_bytes) >= MAX:
		return
	_next = (floorf(t * HZ + 1e-6) + 1.0) / HZ
	var o := _bytes.size()
	_bytes.resize(o + SAMPLE)
	_bytes.encode_u16(o, clampi(roundi((float(r.s) + S_OFF) * 32.0), 0, 65535))
	_bytes.encode_s16(o + 2, clampi(roundi(float(r.x) * 4000.0), -32768, 32767))
	_bytes[o + 4] = clampi(roundi(float(r.y) * 100.0), 0, 255)
	_bytes[o + 5] = clampi(roundi(float(r.v) * 5.0), 0, 255)
	_bytes[o + 6] = _turn(float(r.yaw))
	_bytes[o + 7] = _turn(float(r.seat))
	_bytes[o + 8] = _turn(float(r.phase))
	_bytes.encode_s8(o + 9, clampi(roundi(float(r.lean) * 100.0), -128, 127))
	_bytes[o + 10] = int(bool(r.kick)) | (int(bool(r.drifting)) << 1)


## The recorded run's bytes (a copy).
func encode() -> PackedByteArray:
	return _bytes.duplicate() if count(_bytes) > 0 else PackedByteArray()


static func _turn(a: float) -> int:
	return posmod(roundi(a / TAU * 256.0), 256)


## How many samples `b` holds (0 for an empty or foreign stream).
static func count(b: PackedByteArray) -> int:
	if b.size() < HEAD + SAMPLE or b[0] != FORMAT or (b.size() - HEAD) % SAMPLE != 0 or (b.size() - HEAD) / SAMPLE > MAX:
		return 0
	return (b.size() - HEAD) / SAMPLE


## Sample i as [s, x, y, v, yaw, seat, phase, lean, kick, drifting].
static func sample(b: PackedByteArray, i: int) -> Array:
	var o := HEAD + i * SAMPLE
	return [b.decode_u16(o) / 32.0 - S_OFF, b.decode_s16(o + 2) / 4000.0, b[o + 4] / 100.0, b[o + 5] / 5.0,
		b[o + 6] / 256.0 * TAU, b[o + 7] / 256.0 * TAU, b[o + 8] / 256.0 * TAU, b.decode_s8(o + 9) / 100.0,
		(b[o + 10] & 1) != 0, (b[o + 10] & 2) != 0]


## The driver id and chair the run was made with: [id, chair].
static func who(b: PackedByteArray) -> Array:
	# Clamped: a damaged save must not seat an employee or chair that does not exist (audit, #1692).
	return [clampi(int(b[1]), 0, 9), clampi(int(b[2]), 0, 5)] if count(b) > 0 else [0, 0]


## The ghost `t` s after GO as a rider for the rig and the stage (`into`, reused each frame, else a new one),
## the samples either side blended (angles the short way round); null past its end or with no ghost.
static func rider_at(b: PackedByteArray, t: float, into: RefCounted = null) -> RefCounted:
	var n := count(b)
	if n == 0 or t < 0.0 or t * HZ > n - 1:
		return null
	var f := t * HZ
	var i := mini(floori(f), n - 1)
	var a := sample(b, i)
	var c := sample(b, mini(i + 1, n - 1))
	var k := f - i
	var r: RefCounted = into if into != null else Race.Rider.new()
	var w := who(b)
	r.id = int(w[0])
	r.chair = int(w[1])
	r.slot = -1
	r.human = false
	r.s = lerpf(a[0], c[0], k)
	r.x = lerpf(a[1], c[1], k)
	r.y = lerpf(a[2], c[2], k)
	r.v = lerpf(a[3], c[3], k)
	r.yaw = lerp_angle(a[4], c[4], k)
	r.seat = lerp_angle(a[5], c[5], k)
	r.phase = lerp_angle(a[6], c[6], k)
	r.lean = lerpf(a[7], c[7], k)
	r.kick = a[8]
	r.drifting = a[9]
	r.gas = r.v > 1.0
	return r


## The stream as text for wallet.gd's [keep], and back (empty on anything that is not a stream of FORMAT).
static func to_text(b: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(b) if count(b) > 0 else ""


static func from_text(s: String) -> PackedByteArray:
	if s == "" or s.length() % 4 != 0 or not _B64.search(s):
		return PackedByteArray()
	var b := Marshalls.base64_to_raw(s)
	return b if count(b) > 0 else PackedByteArray()
