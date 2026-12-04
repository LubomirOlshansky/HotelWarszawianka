extends RefCounted
## Open Space Grand Prix's ghost (PR 3b "after hours", docs/design/chair-race.md 13.12, critique-2 item 17):
## the best AFTER HOURS lap as a pose stream, pure and static. chair_sim.gd records chair 0 at HZ samples a
## second from the lap's line (`ChairSim` opts `ghost`), this packs the best lap into bytes, chair_race.gd
## keeps them in wallet.gd's [keep] as base64 under the track's `rev` (`chair_ghost_<track>_r<rev>`, so a
## ghost of another tune is never read), and chair_match.gd draws the pale chair at `pose_at(t)` lap after lap.
##
## The format, version 1: one byte FORMAT, then a sample every 1/HZ s from the lap's start, five bytes each:
## u and v (the floor plate's metres, + OFFSET, at 1/SCALE m, little-endian u16) and the nose (u8, a turn
## in 256 steps). A lap of 21 s is 211 samples, 1,056 bytes, 1,408 characters of base64; a lap over MAX
## samples (45 s) is never kept (`encode` returns empty). A sample is a view thing only: the sim never reads
## a ghost back, so a race with one is the race without it to the bit.

const FORMAT := 1
const HZ := 10
## The sim's ticks a sample (chair_sim.gd runs at 60 Hz).
const EVERY := 6
const SAMPLE := 5
const MAX := 450
const OFFSET := 64.0
const SCALE := 256.0
static var _B64 := RegEx.create_from_string("^[A-Za-z0-9+/]+={0,2}$")


## The lap's samples (x, y the floor's metres, z the nose in rad) as bytes; empty with none or over MAX.
static func encode(poses: PackedVector3Array) -> PackedByteArray:
	var out := PackedByteArray()
	if poses.is_empty() or poses.size() > MAX:
		return out
	out.resize(1 + poses.size() * SAMPLE)
	out[0] = FORMAT
	for i in poses.size():
		var p := poses[i]
		var o := 1 + i * SAMPLE
		out.encode_u16(o, clampi(roundi((p.x + OFFSET) * SCALE), 0, 65535))
		out.encode_u16(o + 2, clampi(roundi((p.y + OFFSET) * SCALE), 0, 65535))
		out[o + 4] = posmod(roundi(p.z / TAU * 256.0), 256)
	return out


## How many samples `b` holds (0 for an empty or foreign stream).
static func samples(b: PackedByteArray) -> int:
	if b.size() < 1 + SAMPLE or b[0] != FORMAT or (b.size() - 1) % SAMPLE != 0:
		return 0
	return (b.size() - 1) / SAMPLE


## Sample i as (x, y, nose).
static func sample(b: PackedByteArray, i: int) -> Vector3:
	var o := 1 + i * SAMPLE
	return Vector3(b.decode_u16(o) / SCALE - OFFSET, b.decode_u16(o + 2) / SCALE - OFFSET, b[o + 4] / 256.0 * TAU)


## The ghost's pose `t` s into its lap: [Vector2 position, float nose], the samples either side blended
## (the nose the short way round); [] past its last sample or with no ghost.
static func pose_at(b: PackedByteArray, t: float) -> Array:
	var n := samples(b)
	if n == 0 or t < 0.0:
		return []
	var f := t * HZ
	var i := floori(f)
	if i >= n - 1:
		return [] if i > n - 1 else [Vector2(sample(b, n - 1).x, sample(b, n - 1).y), sample(b, n - 1).z]
	var a := sample(b, i)
	var c := sample(b, i + 1)
	var k := f - i
	return [Vector2(a.x, a.y).lerp(Vector2(c.x, c.y), k), lerp_angle(a.z, c.z, k)]


## The stream as text for wallet.gd's [keep], and back (empty on anything that is not a stream of FORMAT).
static func to_text(b: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(b) if not b.is_empty() else ""


static func from_text(s: String) -> PackedByteArray:
	if s == "" or s.length() % 4 != 0 or not _B64.search(s):
		return PackedByteArray()
	var b := Marshalls.base64_to_raw(s)
	return b if samples(b) > 0 else PackedByteArray()
