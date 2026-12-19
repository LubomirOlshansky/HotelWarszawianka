extends RefCounted
## Floor 38's furniture as the race meets it (docs/design/chair3d-spec.md §7): one list of bodies, each in
## its own tangent frame on the circuit, used by both the rules and the drawn office (P13 of the padel
## retrospective: what is drawn and what is hit come from the same numbers). Fixed bodies (benches,
## gates, cables) push back; desks, tables, chairs, boards and trolleys are struck, slide, turn and can
## tip over the struck edge. Debris is presentation only (the `shove`/`flip` events carry its seed).

## type, s, lane, width, depth, height, yaw (metres, radians)
const LAYOUT := [
	["bench", 13, 3.8, 2.3, 4.2, .8], ["trolley", 19, -3.4, .74, 1.31, 1.02], ["gate", 34, 3.66, .47, 1.38, 1.12],
	["gate", 34, -3.66, .47, 1.38, 1.12], ["cable", 43, -2.67, 3.5, .15, .058, .06], ["bench", 62, 3.45, 2.4, 5.6, .76],
	["desk", 69, -1.85, 1.62, .8, .76, -.07], ["chair", 71.1, -2.75, .65, .63, .94, .18], ["bench", 76, -2.85, 2.36, 5.2, .76],
	["table", 85, 2.1, 1.85, .78, .74, .12], ["bench", 91, 2.85, 2.36, 5.3, .77], ["desk", 100, .7, 1.59, .78, .78, .06],
	["chair", 102, 1.5, .63, .63, .93, -.42], ["bench", 109, -2.85, 2.36, 5.7, .76], ["board", 117, -1.97, 1.48, .57, 1.83, -.17],
	["desk", 124, 2.79, 1.52, .83, .76, .14], ["cable", 134, 2.84, 3.5, .16, .053, -.08], ["trolley", 142, 3.74, .69, 1.3, 1.01],
	["trolley", 186, -3.55, .78, 1.22, 1.11, .07], ["chair", 206, 3.55, .64, .64, .98], ["board", 240, 4.11, 1.1, .56, 1.8],
	["cable", 269, -2.8, 3.45, .14, .05, .12], ["table", 288, 3.43, 1.6, .81, .76, .17], ["trolley", 348, -3.73, .71, 1.34, .98],
]
const MASS := {"bench": 1000.0, "gate": 1000.0, "desk": 31.0, "table": 19.0, "chair": 15.0, "board": 22.0, "trolley": 34.0, "cable": 1000.0}
const FIXED := ["bench", "gate", "cable"]
## Chair masses as the struck furniture sees them (no driver weighting).
const RIDER_MASS := [80.0, 111.0, 74.0, 72.0, 119.0, 68.0]


class Body:
	extends RefCounted
	var id := 0
	var type := ""
	var s := 0.0
	var x := 0.0
	var w := 0.0
	var d := 0.0
	var h := 0.0
	var yaw := 0.0
	var mass := 0.0
	var fixed := false
	var vs := 0.0
	var vx := 0.0
	var vy := 0.0
	var y := 0.0
	var spin := 0.0
	var roll := 0.0
	var pitch := 0.0
	var flip := false
	var impact := 0.0
	var power := 0.0
	var seed := 0
	var sleep := true
	var owner := -1
	var chain := 0
	var side := false
	var dir := 0.0
	var tumble := 0.0
	var duration := 0.0
	var travel := 0.0
	# the cached tangent frame
	var _fs := INF
	var _fx := INF
	var _fyaw := INF
	var fx := 0.0
	var fz := 0.0
	var fu := 0.0
	var fv := 0.0


class Contact:
	extends RefCounted
	var side := false
	var sx := 0.0
	var sz := 0.0
	var nx := 0.0
	var nz := 0.0
	var across := 0.0
	var along := 0.0
	var depth := 0.0


static func create() -> Array:
	var out: Array = []
	for i in LAYOUT.size():
		var row: Array = LAYOUT[i]
		var b := Body.new()
		b.id = i
		b.type = row[0]
		b.s = float(row[1])
		b.x = float(row[2])
		b.w = float(row[3])
		b.d = float(row[4])
		b.h = float(row[5])
		b.yaw = float(row[6]) if row.size() > 6 else 0.0
		b.mass = MASS[b.type]
		b.fixed = b.type in FIXED
		out.append(b)
	return out


static func _frame(track: RefCounted, p: Body) -> void:
	if p.s == p._fs and p.x == p._fx and p.yaw == p._fyaw:
		return
	var a: PackedFloat64Array = track.at(p.s, p.x)
	var angle: float = a[4] + p.yaw
	p.fx = a[0]
	p.fz = a[1]
	p.fu = cos(angle)
	p.fv = sin(angle)
	p._fs = p.s
	p._fx = p.x
	p._fyaw = p.yaw


## Sweep a disc of `radius` from floor point a to b (both `track.at` results) through the body's
## footprint; null when it misses.
static func sweep(track: RefCounted, p: Body, a: PackedFloat64Array, b: PackedFloat64Array, radius: float) -> Contact:
	_frame(track, p)
	var x: float = (a[0] - p.fx) * p.fu - (a[1] - p.fz) * p.fv
	var z: float = (a[0] - p.fx) * p.fv + (a[1] - p.fz) * p.fu
	var dx: float = (b[0] - a[0]) * p.fu - (b[1] - a[1]) * p.fv
	var dz: float = (b[0] - a[0]) * p.fv + (b[1] - a[1]) * p.fu
	var w: float = p.w * 0.5 + radius
	var d: float = p.d * 0.5 + radius
	if absf(x) > w + absf(dx) or absf(z) > d + absf(dz):
		return null
	var ddx: float = dx if dx != 0.0 else 1e-10
	var ddz: float = dz if dz != 0.0 else 1e-10
	var x1: float = (-w - x) / ddx
	var x2: float = (w - x) / ddx
	var z1: float = (-d - z) / ddz
	var z2: float = (d - z) / ddz
	var tx := minf(x1, x2)
	var tz := minf(z1, z2)
	var t := maxf(tx, tz)
	if t > minf(1.0, minf(maxf(x1, x2), maxf(z1, z2))) or maxf(x1, x2) < 0.0 or maxf(z1, z2) < 0.0:
		return null
	var c := Contact.new()
	c.side = tx > tz if t >= 0.0 else (w - absf(x) < d - absf(z))
	c.sx = x + dx * maxf(0.0, t)
	c.sz = z + dz * maxf(0.0, t)
	var sgx := signf(c.sx)
	var sgz := signf(c.sz)
	c.nx = (sgx if sgx != 0.0 else 1.0) if c.side else 0.0
	c.nz = 0.0 if c.side else (sgz if sgz != 0.0 else 1.0)
	var cx: float = c.nx * p.fu + c.nz * p.fv
	var cz: float = c.nz * p.fu - c.nx * p.fv
	c.across = cz * b[2] - cx * b[3]
	c.along = cx * b[2] + cz * b[3]
	c.depth = (w - absf(x + dx)) if c.side else (d - absf(z + dz))
	return c
