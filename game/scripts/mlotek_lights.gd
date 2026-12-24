extends RefCounted
## Młotek's windows and head glass as one table (F's light reel, 2026-12-22: "windows, balconies, one
## by one"). landmarks/mlotek.gd `_build_mlotek` builds every opening from it, and a reel rig reads the same
## table through `panes()` to lay its own light on each leaf, so the two can never drift apart
## (check_sites.gd `_check_mlotek_panes`). Frame: u along the slab from its west end, v from the north side to the
## south side, heights over the site's ground. Spec docs/landmarks/specs/mlotek.md.

const O := Vector2(63.36, 31.27)
const A := Vector2(0.9252, -0.3794)
const B := Vector2(0.3794, 0.9252)
const LEN := 35.5
const WID := 17.1
const GROUND := 3.0   # the lowest row's floor: the terrace level, the yard on the north lies 3 m lower
const FLOOR := 2.8
const FLOORS := 19    # rows of flats; row 0 looks onto the front lawn
const SILL := 0.85
const HIGH := 1.4
## The top row's terrace under the jaw is a metre deeper than the balconies below it.
const EAST_BACK := 33.4
const TOP_BACK := 32.3
## The leaf rhythm of the old casements: a narrow vent beside a wide leaf.
const TWO := [1, 2]
const FOUR := [1, 2, 1, 2]
const SIX := [1, 2, 1, 2, 1, 2]

enum Face { SOUTH, NORTH, EAST, WEST, HEAD_SOUTH, HEAD_NORTH, HEAD_EAST, SLIT_SOUTH, SLIT_NORTH }

## One storey: [face, from, to (metres along the building's u, or v on the end faces), leaves, flat, room].
## Six flats a storey: 0 south-west, 1 south, 2 south-east, 3 north-west, 4 north, 5 north-east; -1 the
## stairs. A flat's first room (0) is lit first, the others later, or not at all.
const ROW := [
	[Face.SOUTH, 0.35, 5.3, [1, 1, 1, 1, 1], 0, 2],
	[Face.SOUTH, 5.9, 8.85, FOUR, 0, 0],
	[Face.SOUTH, 9.1, 10.55, TWO, 0, 1],
	[Face.SOUTH, 11.0, 15.35, SIX, 1, 0],
	[Face.SOUTH, 15.8, 20.1, SIX, 1, 1],
	[Face.SOUTH, 20.55, 24.9, SIX, 2, 0],
	[Face.SOUTH, 26.45, 28.8, [2, 1, 2], 2, 2],
	[Face.NORTH, 0.35, 5.3, [1, 1, 1, 1, 1], 3, 2],
	[Face.NORTH, 5.9, 10.25, SIX, 3, 0],
	[Face.NORTH, 11.9, 14.1, [2, 1, 2], 4, 1],
	[Face.NORTH, 15.0, 19.4, SIX, 4, 0],
	[Face.NORTH, 20.3, 24.7, SIX, 5, 1],
	[Face.NORTH, 26.65, 27.4, [1], 5, 2],
	[Face.NORTH, 28.25, 29.0, [1], 5, 2],
	[Face.EAST, 11.9, 16.7, [1, 1, 1, 1, 1], 2, 1],
	[Face.EAST, 6.1, 11.3, [1, 1, 1, 1, 1, 1, 1, 1], 5, 0],
	[Face.EAST, 0.5, 5.5, [1, 2, 1, 2], 5, 3],
	[Face.WEST, 4.95, 6.25, TWO, 3, 1],
	[Face.WEST, 7.7, 9.4, [1, 1, 1], -1, 0],
	[Face.WEST, 10.75, 12.05, TWO, 0, 1],
]

## The head's glass band: heights, panes a side, and the slits of its blind west half.
const BAND0 := 58.62
const BAND1 := 59.95
const HEAD_FROM := 26.6
const HEAD_TO := 39.45
const HEAD_V0 := -0.3
const HEAD_V1 := WID + 0.3
const SLITS := [Vector2(11.25, 15.2), Vector2(16.1, 20.0), Vector2(21.0, 24.8)]
const SLIT_ROWS := [Vector2(58.62, 59.12), Vector2(59.45, 59.95)]
const SLIT_PANES := 6
## The event room's light (F, 2026-12-22: any colour): change these three and the head changes. Blue
## at the south-east corner turning magenta at the north one, as in F's night photo.
const HEAD_BLUE := Color("#4a3cff")
const HEAD_VIOLET := Color("#9a3cff")
const HEAD_MAGENTA := Color("#ff2e9a")

## A reel sets this before the city builds: every flat, stair, slit and head pane stays dark, for a
## rig that lights them itself. Off in the game.
static var dark := false
## How much darker the white window frames are then (an unlit white frame is grey, not white).
const DARK_FRAMES := 0.6
## The site's ground, written when it is built (runtime city only).
static var ground := 0.0


## The frame of a face as facade_kit's `kit_front` takes it: x, y where it starts, z, w where it ends.
static func front(face: Face, inset := 0.0) -> Vector4:
	var from := Vector2(0.0, WID - inset)
	var to := Vector2(LEN, WID - inset)
	match face:
		Face.NORTH, Face.HEAD_NORTH, Face.SLIT_NORTH:
			from = Vector2(LEN, inset)
			to = Vector2(0.0, inset)
		Face.EAST, Face.HEAD_EAST:
			from = Vector2(LEN - inset, WID)
			to = Vector2(LEN - inset, 0.0)
		Face.WEST:
			from = Vector2(inset, 0.0)
			to = Vector2(inset, WID)
	var p := O + A * from.x + B * from.y
	var q := O + A * to.x + B * to.y
	return Vector4(p.x, p.y, q.x, q.y)


## A place along the building as a place along its face's own front (which may run the other way).
static func along(face: Face, x: float) -> float:
	match face:
		Face.NORTH, Face.HEAD_NORTH, Face.SLIT_NORTH:
			return LEN - x
		Face.EAST, Face.HEAD_EAST:
			return WID - x
	return x


static func _hash(a: float, b: float) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)


## Whether a balcony bay is glazed in (about half are): the window then stands on the rail.
static func glazed(row: int, floor_no: int) -> bool:
	return floor_no < FLOORS - 1 and _hash(row * 3.7 + 1.3, floor_no * 1.9 + 0.6) < 0.5


## Whether a table row stands behind a balcony.
static func on_balcony(row: int) -> bool:
	var r: Array = ROW[row]
	return r[0] == Face.EAST or (float(r[2]) < 5.5 and r[0] != Face.WEST)


## How far a window's wall stands behind its face.
static func inset(row: int, floor_no: int) -> float:
	var r: Array = ROW[row]
	if on_balcony(row):
		if glazed(row, floor_no):
			return 0.18
		if r[0] == Face.EAST:
			return LEN - (TOP_BACK if floor_no == FLOORS - 1 else EAST_BACK)
		return 2.0
	return 0.0


## The sill over the site's ground. The stair's windows sit half a storey off the flats'.
static func sill(row: int, floor_no: int) -> float:
	return GROUND + FLOOR * floor_no + SILL + (FLOOR * 0.5 if int(ROW[row][4]) < 0 else 0.0)


## Whether the opening is there on this storey: the south door, the café and the pale stair head.
static func exists(row: int, floor_no: int) -> bool:
	var r: Array = ROW[row]
	if floor_no == 0:
		return not on_balcony(row) and not (r[0] == Face.SOUTH and r[4] == 1 and r[5] == 0)
	return not (floor_no == FLOORS - 1 and int(r[4]) < 0)


## When a window is lit, 0 first, 1 never: one draw for the flat, so its rooms go together, and later
## for its back rooms. One flat in eight is dark all night.
static func rank(row: int, floor_no: int) -> float:
	if dark:
		return 1.0
	var flat: int = ROW[row][4]
	if flat < 0:
		return 0.05 if _hash(floor_no, 77.0) < 0.6 else 1.0
	if _hash(flat * 5.3 + 2.0, floor_no * 2.7 + 9.0) < 0.12:
		return 1.0
	var room: int = ROW[row][5]
	var base := _hash(flat * 1.9 + 4.0, floor_no * 3.1 + 1.0) * 0.8
	return minf(base + (0.0 if room == 0 else 0.12 + 0.5 * _hash(row * 2.3, floor_no * 4.7)), 1.0)


## The lamp's warmth and the cloth of a window's room, 0..1: one value for a whole flat (`kit_home_window`).
static func warmth(row: int, floor_no: int) -> float:
	return _hash(float(ROW[row][4]) * 3.7 + 6.0, floor_no * 1.3 + 5.0)


## When a slit's pane is lit: short broken runs in two of the three groups (F's night photo), 1 never.
static func slit_rank(group: int) -> float:
	var third := group / (SLIT_PANES * 2)
	return 1.0 if dark or third == 1 or _hash(group * 1.7 + 3.0, 21.0) < 0.4 else 0.1


## The head's light at t: 0 the south side's west end, along the glass, 1 the north side's west end.
static func head_colour(t: float) -> Color:
	if t < 0.6:
		return HEAD_BLUE.lerp(HEAD_VIOLET, t * 0.75)
	return HEAD_BLUE.lerp(HEAD_VIOLET, 0.45).lerp(HEAD_MAGENTA, clampf((t - 0.6) / 0.09, 0.0, 1.0))


## The head's panes and slits: [face, from, to, y0, y1, group, t for head_colour], along the face's front.
static func head_panes() -> Array:
	var out := []
	var step := (HEAD_TO - HEAD_FROM) / 6.0
	for k in 6:
		out.append([Face.HEAD_SOUTH, HEAD_FROM + step * k + 0.07, HEAD_FROM + step * (k + 1) - 0.07, BAND0, BAND1, k, (k + 0.5) / 21.0])
	var wide := (HEAD_V1 - HEAD_V0) / 9.0
	for k in 9:
		out.append([Face.HEAD_EAST, WID - HEAD_V1 + wide * k + 0.07, WID - HEAD_V1 + wide * (k + 1) - 0.07, BAND0, BAND1, k, (k + 6.5) / 21.0])
	for k in 6:
		out.append([Face.HEAD_NORTH, LEN - HEAD_TO + step * k + 0.07, LEN - HEAD_TO + step * (k + 1) - 0.07, BAND0, BAND1, k, (k + 15.5) / 21.0])
	for face: Face in [Face.SLIT_SOUTH, Face.SLIT_NORTH]:
		for i in SLITS.size():
			for r in SLIT_ROWS.size():
				var a := along(face, SLITS[i].x)
				var b := along(face, SLITS[i].y)
				var wide_slit := absf(b - a) / SLIT_PANES
				for k in SLIT_PANES:
					out.append([face, minf(a, b) + wide_slit * k + 0.03, minf(a, b) + wide_slit * (k + 1) - 0.03, SLIT_ROWS[r].x, SLIT_ROWS[r].y,
							(i * 2 + r) * SLIT_PANES + k, 0.0])
	return out


## How far a head pane's glass stands behind (minus: outside) its face.
static func head_inset(face: Face) -> float:
	return LEN - HEAD_TO if face == Face.HEAD_EAST else (HEAD_V0 if face == Face.HEAD_SOUTH or face == Face.HEAD_NORTH else -0.6)


## Every pane of the tower in world space, `site_ground` the height the site stands on. Per leaf:
## face, floor, group (its row in ROW, or the head pane's number), leaf, flat (-1 none), centre (on
## the glass), right, up, out (unit vectors), width, height. The glass only: frames and mullions are
## the gaps between leaves. `lift` moves the centres out of the glass.
static func panes(site_ground: float, lift := 0.0) -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	for floor_no in FLOORS:
		for row in ROW.size():
			if not exists(row, floor_no):
				continue
			var r: Array = ROW[row]
			var a := along(r[0], r[1])
			var b := along(r[0], r[2])
			var u0 := minf(a, b)
			var u1 := maxf(a, b)
			var total := 0.0
			for part: float in r[3]:
				total += part
			var y0 := site_ground + sill(row, floor_no)
			var y1 := y0 + HIGH - minf(0.12, HIGH * 0.1)
			var edge := u0
			var last: int = r[3].size() - 1
			for leaf in r[3].size():
				var next := edge + (u1 - u0) * float(r[3][leaf]) / total
				_add(all, r[0], inset(row, floor_no), edge + (0.0 if leaf == 0 else 0.035), next - (0.0 if leaf == last else 0.035),
						y0, y1, 0.08 + lift, {"floor": floor_no, "group": row, "leaf": leaf, "flat": r[4]})
				edge = next
	for p: Array in head_panes():
		_add(all, p[0], head_inset(p[0]), p[1], p[2], site_ground + p[3], site_ground + p[4], 0.06 + lift,
				{"floor": FLOORS, "group": p[5], "leaf": 0, "flat": -1})
	return all


static func _add(all: Array[Dictionary], face: Face, back: float, u0: float, u1: float, y0: float, y1: float,
		proud: float, entry: Dictionary) -> void:
	var f := front(face, back)
	var from := Vector2(f.x, f.y)
	var dir := (Vector2(f.z, f.w) - from).normalized()
	var normal := Vector2(-dir.y, dir.x)
	var at := from + dir * (u0 + u1) * 0.5 + normal * proud
	entry["face"] = face
	entry["centre"] = Vector3(at.x, (y0 + y1) * 0.5, at.y)
	entry["right"] = Vector3(dir.x, 0.0, dir.y)
	entry["up"] = Vector3.UP
	entry["out"] = Vector3(normal.x, 0.0, normal.y)
	entry["width"] = u1 - u0
	entry["height"] = y1 - y0
	all.append(entry)
