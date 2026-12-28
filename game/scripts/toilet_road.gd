extends Node3D
## What happens on the way of the portable toilets (F 2026-12-26, "what happens on the road that would be fun"): road works to
## zigzag through, a jogger who has seen the toilets and really has to go, a family of boars in no hurry, and
## at the end the concert with its queue for the toilets. The rows of
## `data/toilet_rig.json` ("road") say what comes at which metre. toilet_run.gd owns the run and steps this; the wobble a hit
## gives is toilet_load.gd's.
##
## Nothing here is solid or hurt: cones and boards fly off (loose_boxes.gd), boars jump aside, and the truck bucks (`jolt`),
## which is what costs a toilet. The town's cars keep out of the works and the crossing until the truck is there (`keeps_out`).
## Rolls of paper lead over the road (`picked`), steel plates throw the whole load into the air (`bumped`).
## Seven draws while the run is on: cones, boards, what stands still, the boars, the people, their bubbles, the rolls.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const LooseBoxes := preload("res://scripts/loose_boxes.gd")
const BoarModels := preload("res://scripts/boar_models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const RallyProps := preload("res://scripts/rally_props.gd")
const Lang := preload("res://scripts/lang.gd")

## The truck hit something: how hard it bucks, in its own frame (m/s²).
signal jolt(push: Vector3)
## Somebody has something to say (toilet_run.gd's words), or a jogger got on.
signal said(key: String)
signal hopped_on()
signal thump(at: Vector3, sound: String)
## The trailer went over a steel plate; a roll of paper was picked up, so many until now.
signal bumped()
signal picked(count: int)
## All the rolls of a group are in the truck.
signal grouped(count: int)

const CONE := Vector3(0.6, 0.75, 0.6)
const BOARD := Vector3(2.1, 1.5, 0.5)
## A gate of the works: its cones run in from the kerb over TAPER m, then straight for HOLD m; GAP m of road stay free.
const TAPER := 15.0
const HOLD := 9.0
const EVERY := 1.7
const GAP := 4.7
const BOARD_JOLT := 11.5
## The free lane leads from one gate to the next over so many metres; the line on the road follows it (`lane`).
const RAMP := 26.0
## The town's cars keep off the way for so many metres before the truck, looked up in straight pieces so long (m) and so wide
## to each side.
const FREE_M := 420.0
const STRETCH := 30.0
const WIDE := 9.0

## The boars: the truck this near (m) sends them over the road, one after the other (s), at a walk (m/s).
const BOARS := 6
const CROSS_AT := 115.0
## The words about them come when they are in the picture (m).
const SAID_AT := 48.0
## The last piglet of a pack that has one (`late`) trots out so long after the first (s): at full gas it is in the lane.
const STRAY_S := 2.3
const CROSS_EACH := 0.42
const WALK := 3.4
const BOLT := 7.5
const SCARE := Vector2(2.4, 6.5)
## At AT_SPEED (65 km/h); less when slower. Several boars are one bump: none again for JOLT_S.
const BOAR_JOLT := 13.2
const JOLT_S := 1.6
const AT_SPEED := 18.0
const SCALE: Array[float] = [1.7, 2.2]
## The last piglet stops in the middle of the road and looks at the truck for so long (s).
const STARE_S := 1.6

## The jogger: he sets off when the truck is this near (m), sees the toilets, and sprints beside the road.
const JOG_AT := 120.0
const JOG := 3.2
const SEES := 24.0
const LOOK_S := 0.4
const SPRINT := 21.0
const GIVES_UP_S := 9.0
const BEHIND := 60.0
## He keeps to the verge, and stops out of breath so far from where he stood (m): before the next side street.
const VERGE_M := 62.0
## He leaps when the trailer's tail is so near along the road and across it (m), and the truck no faster than this (m/s).
const REACH := Vector2(5.0, 5.2)
const SLOW := 20.5
const LEAP_S := 0.6
## Seen from above he has to stand out from the walkers: taller, and with what he needs in a bubble over his head.
const TALL := 1.35
const BUBBLE_UP := 3.3

## The concert: those who queue for the toilets, one each, how far apart (m), and when after an opened door each runs in (s).
const QUEUE := 12
const QUEUE_M := 0.95
const RUSH := 7.0
## Who gives up waiting runs so far off the road (m).
const BUSHES := 16.0

## The steel plates over a trench: how long and high (m), how fast the truck has to be to fly (m/s). The load flies once the
## trailer's middle is over it.
const PLATE := Vector2(4.6, 0.42)
const FLIES_AT := 8.0
const TO_AXLE := 6.0
## The rolls of toilet paper that lead over the road: one every ROLL_M, picked up within PICK (across, along; m), then ROLL_S
## in the air on its way to the trailer.
const ROLL_M := 7.0
const PICK := Vector2(2.0, 3.6)
const ROLL_S := 0.3
const ROLL_UP := 1.15

enum Boar { WAITS, WALKS, STARES, BOLTS, GONE }
enum Jog { WAITS, JOGS, LOOKS, SPRINTS, LEAPS, IN, OUT_OF_BREATH }


class Animal:
	var row := 0
	var state := Boar.WAITS
	var at := Vector2.ZERO  # metres along the way, metres to its right
	var to := -1.0          # which way across
	var t := 0.0
	var pos := Vector3.ZERO
	var yaw := 0.0
	var phase := 0.0
	var kind := 0
	var hop := 0.0
	var stared := false
	var stray := false


class Jogger:
	var state := Jog.WAITS
	var from := 0.0
	var m := 0.0
	var off := 0.0
	var t := 0.0
	var pos := Vector3.ZERO
	var yaw := 0.0
	var start := Transform3D.IDENTITY
	var key := 0


## The first bend's brake cue and practice stretch, metres along the existing route.
var lesson := Vector2.INF
var rows: Array = []
var boars: Array[Animal] = []
var joggers: Array[Jogger] = []
var cones: LooseBoxes
var boards: LooseBoxes
## metre -> [place, way ahead]; (x, z, near) -> y; the metres at both ends of each stretch the town's cars leave alone.
var spot: Callable
var ground: Callable
## The two ends of each of them on the map.
var _ends: Array[PackedVector2Array] = []
## The plates' metres and whether the truck is over them; the rolls: [metre, metres to the right], and how long each has been
## picked up (s), below 0: still there.
var _plates := PackedVector2Array()
var _over := 0
## The packs that have been announced, by row.
var _warned := {}
var _rolls := PackedVector2Array()
var _roll_at := PackedVector3Array()
var _roll_t := PackedFloat32Array()
var _roll_mm: MultiMesh
var _clock := 0.0
var paper := 0
var _stands: Dictionary = {}
var _star := Transform3D.IDENTITY
var _signs := MeshInstance3D.new()
var _boar_mm: MultiMesh
var _jog_mm: MultiMesh
var _truck_m := 0.0
var _shake := 0.0
var _calm := 0.0
## The queue: where each stands, where it is, whether it is on its way to a door (INF: not yet).
var _wait_at: Array[Transform3D] = []
var _wait_pos := PackedVector3Array()
var _wait_to := PackedVector3Array()
var _left := 0
var _bubbles: MultiMesh
## Which rolls belong together: the group of each, and how many of a group are still on the road.
var _group := PackedInt32Array()
var _missing := PackedInt32Array()
var _groups := PackedInt32Array()
## [metre, metres to the right] of the free lane through the works, in order.
var _lane := PackedVector2Array()


func setup(data: Array, spot_at: Callable, height: Callable) -> void:
	rows = data
	spot = spot_at
	ground = height
	var cone_at: Array = []
	var board_at: Array = []
	var signs := SurfaceTool.new()
	signs.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var m := float(row["m"])
		match str(row["what"]):
			"works":
				var half := float(row["half"])
				var last := m
				var first: Array = row["gates"][0]
				var lead := m + float(first[0]) - RAMP
				for gate: Array in row["gates"]:
					var taper := _taper(gate)
					_gate(m + float(gate[0]), float(gate[1]), half, taper, cone_at, board_at)
					last = m + float(gate[0]) + taper + HOLD
				if bool(row.get("lesson", false)):
					lesson = Vector2(lead - 25.0, m + float(first[0]) + _taper(first))
				signs.append_from(Props.work_sign("ROBOTY" if not Lang.is_en() else "WORKS"), 0, _at(m - 14.0, half + 1.3))
				RallyProps.marshal(signs, _at(m - 5.0, half + 1.0).rotated_local(Vector3.UP, PI))
				for gate: Array in row["gates"]:
					var side := float(gate[1])
					signs.append_from(Props.dig(7.0, 3.4), 0, _at(m + float(gate[0]) + _taper(gate) + 6.5, (half - 2.4) * side))
				_lane.append(Vector2(lead, 0.0))
				for gate: Array in row["gates"]:
					var free := -float(gate[1]) * (half - GAP * 0.5)
					_lane.append(Vector2(m + float(gate[0]) + _taper(gate) - 8.0, free))
					_lane.append(Vector2(m + float(gate[0]) + _taper(gate) + HOLD - 3.0, free))
				_lane.append(Vector2(last + RAMP, 0.0))
			"boars":
				for k in BOARS:
					var a := Animal.new()
					a.row = i
					a.stray = k == BOARS - 1 and bool(row.get("late", false))
					a.kind = BoarModels.SOW if k in [0, 3] else BoarModels.PIGLET
					boars.append(a)
			"plate":
				_plates.append(Vector2(m, float(row.get("side", 0.0))))
				_plate(signs, m, float(row["half"]), float(row.get("side", 0.0)))
			"jogger":
				var j := Jogger.new()
				j.from = m
				j.off = float(row["off"])
				j.key = i
				joggers.append(j)
			"concert":
				_concert(signs, m, float(row["half"]))
	for row: Dictionary in rows:
		if str(row["what"]) == "paper":
			_lay_paper(float(row["m"]), float(row["to"]), float(row.get("sway", 0.0)), float(row.get("waves", 1.0)), float(row.get("off", 0.0)))
	for i in ceili(float(rows[-1]["m"]) / STRETCH):
		var a: Vector3 = spot.call(i * STRETCH)[0]
		var b: Vector3 = spot.call((i + 1) * STRETCH)[0]
		_ends.append(PackedVector2Array([Vector2(a.x, a.z), Vector2(b.x, b.z)]))
	cones = _pile(cone_at, CONE, LooseBoxes.unit(Props.cone(), CONE), 0.0)
	boards = _pile(board_at, BOARD, LooseBoxes.unit(Props.barrier(), BOARD), BOARD_JOLT)
	_signs.mesh = signs.commit()
	_signs.material_override = Models.material()
	add_child(_signs)
	_boar_mm = _multi(BoarModels.mesh(), BoarModels.material(), boars.size())
	_jog_mm = _multi(RiderModels.runner_mesh(), RiderModels.material(), joggers.size() + _wait_at.size())
	_bubbles = _multi(_bubble(), Models.material(), joggers.size())
	_roll_mm = _multi(_roll(), Models.material(), _rolls.size())
	reset()


## Two steel plates over a trench, striped where they rise: the lorry flies over them. `side`: over the right half of the road
## (1), the left one (-1) or all of it (0).
func _plate(st: SurfaceTool, m: float, half: float, side: float) -> void:
	var middle := side * half * 0.5
	half = half * 0.5 + 0.4 if side != 0.0 else half
	for k in 2:
		var up := _at(m + (k - 0.5) * PLATE.x * 0.5, middle)
		var tilt := up.basis * Basis(Vector3.RIGHT, (0.5 - k) * 2.0 * atan2(PLATE.y, PLATE.x * 0.5))
		var mid := up.origin + Vector3.UP * (PLATE.y * 0.5 + 0.12)
		Props.obox(st, mid, tilt, Vector3(half * 2.0 - 1.0, 0.05, PLATE.x * 0.52), Color("#59616b"))
		var n := 12 if side == 0.0 else 6
		for i in n:
			var x := (i - (n - 1) * 0.5) * (half * 2.0 - 1.0) / n
			Props.obox(st, mid + tilt * Vector3(x, 0.04, 0.0), tilt, Vector3((half * 2.0 - 1.0) / n, 0.04, 1.3), Color("#ffc21f") if i % 2 == 0 else Color("#1d1d20"))


## Rolls from metre `from` to metre `to`: down the free lane, swaying `sway` metres to both sides `waves` times.
func _lay_paper(from: float, to: float, sway: float, waves: float, off: float) -> void:
	var n := roundi((to - from) / ROLL_M)
	_groups.append(n + 1)
	for k in n + 1:
		var m := lerpf(from, to, float(k) / n)
		_rolls.append(Vector2(m, lane(m) + off + sway * sin(TAU * waves * k / n)))
		_group.append(_groups.size() - 1)


## A roll of toilet paper on its end, its first sheet hanging out.
static func _roll() -> ArrayMesh:
	var s := Models.Shape.new()
	var white := Models.fin(Color("#fff8e6"), Models.LIT_SIGN)
	var card := Models.fin(Color("#c98f4a"))
	var rose := Models.fin(Color("#ff7fb0"), Models.LIT_SIGN)
	s.wheel(Vector3(0.4, 0.0, 0.0), 0.95, 0.8, 12, 1.0, white, card, 0, false, 0.4)
	s.wheel(Vector3(-0.4, 0.0, 0.0), 0.95, 0.8, 12, -1.0, white, card, 0, false, 0.4)
	s.box(Vector3(0.0, 0.93, 0.35), Vector3(1.56, 0.05, 1.7), white, true)
	for k in 3:
		s.box(Vector3(-0.5 + k * 0.5, 0.965, 0.35), Vector3(0.16, 0.03, 1.5), rose)
	return s.mesh()


static func _taper(gate: Array) -> float:
	return float(gate[2]) if gate.size() > 2 else TAPER


## Cones from the kerb of `side` (1: the right one) into the road, then along it, and boards across what they close.
func _gate(m: float, side: float, half: float, taper: float, cone_at: Array, board_at: Array) -> void:
	var inner := half - GAP  # how far over the middle the closed part reaches
	var n := roundi((TAPER + HOLD) / EVERY)
	for k in n + 1:
		var along := (taper + HOLD) * k / n
		var off := lerpf(half - 0.3, -inner, minf(along / taper, 1.0)) * side
		cone_at.append(_at(m + along, off))
	var wide := half + inner - 0.8
	var boards_n := maxi(floori(wide / (BOARD.x + 0.2)), 1)
	for k in boards_n:
		board_at.append(_at(m + taper + 1.5, (half - 0.5 - wide * (k + 0.5) / boards_n) * side))


## The inflatable arch a little before the end of the way, and on the right the queue, the place for the row and the stage
## after it: the view turns that way at the end, and nothing stands between.
func _concert(st: SurfaceTool, m: float, half: float) -> void:
	var word := "KONCERT" if not Lang.is_en() else "CONCERT"
	RallyProps.arch(st, _at(m - 20.0, 0.0), half + 1.6, 6.5, word, word)
	var xf := _at(m, half + 6.0).translated_local(Vector3.FORWARD * 17.0).rotated_local(Vector3.UP, PI * 0.5)  # its front (-Z) to the road
	var black := Color("#22242a")
	var steel := Color("#8d949c")
	st.append_from(_stage(black, steel, word), 0, xf)
	_star = xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 1.1, -1.55))
	for i in QUEUE:
		_wait_at.append(_at(m - 9.0 - i * QUEUE_M, half + 3.4 + 0.35 * sin(i * 2.3)))


## Where the star's cabin lands: the front of the stage, its door to the people.
func star_place() -> Transform3D:
	return _star


## The stage in its own frame, its front to -Z: boards, a purple cloth with the word, speakers, a row of lamps, the band.
static func _stage(black: Color, steel: Color, word: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.box(st, Vector3(0, 0.55, 0.4), Vector3(11.0, 1.1, 5.4), black)
	Props.box(st, Vector3(0, 3.4, 2.9), Vector3(11.0, 4.8, 0.3), Color("#5a2d82"))
	var px := 0.2
	# Over the lamps, so that nothing stands before it.
	Props.box(st, Vector3(0, 8.0, -1.9), Vector3(10.9, 2.2, 0.3), Color("#5a2d82"))
	Models.PixelFont.add_quads(st, word, Vector3(Models.PixelFont.width(word) * px * 0.5, 8.7, -2.07), Vector3.LEFT, Vector3.DOWN, px, Color("#ffd23f"), Models.LIT_SIGN)
	for g: float in [-1.0, 1.0]:
		Props.box(st, Vector3(g * 5.3, 3.4, -2.0), Vector3(0.25, 6.8, 0.25), steel)
		Props.box(st, Vector3(g * 5.3, 3.4, 2.9), Vector3(0.25, 6.8, 0.25), steel)
		Props.box(st, Vector3(g * 4.6, 2.3, -1.6), Vector3(1.2, 2.4, 1.1), Color("#14151a"))
		for k in 2:
			Props.box(st, Vector3(g * 4.6, 1.75 + k * 1.1, -2.17), Vector3(0.75, 0.75, 0.06), steel)
		Props.box(st, Vector3(g * 5.3, 6.8, 0.45), Vector3(0.3, 0.3, 5.1), steel)
	Props.box(st, Vector3(0, 6.8, -2.0), Vector3(10.9, 0.3, 0.3), steel)
	for k in 7:
		var paint: Color = [Color("#ff4f9a"), Color("#3ec6d6"), Color("#ffd23f")][k % 3]
		Props.box(st, Vector3(-4.5 + k * 1.5, 6.5, -2.0), Vector3(0.5, 0.35, 0.5), paint, Models.LIT_SIGN)
	for k in 3:
		var x := -2.2 + k * 2.2
		var shirt: Color = [Color("#e23b30"), Color("#f4f4ef"), Color("#3ec6d6")][k]
		Props.box(st, Vector3(x, 1.5, 0.4), Vector3(0.45, 0.8, 0.3), Color("#26282e"))
		Props.box(st, Vector3(x, 2.25, 0.4), Vector3(0.6, 0.75, 0.36), shirt)
		Props.box(st, Vector3(x, 2.82, 0.4), Vector3(0.36, 0.38, 0.36), Color("#e3b48f"))
		if k == 1:
			Props.box(st, Vector3(x, 1.5, -0.6), Vector3(1.3, 0.8, 0.8), Color("#c23a3a"))
		else:
			Props.obox(st, Vector3(x, 2.05, 0.12), Basis(Vector3.BACK, 0.5), Vector3(1.3, 0.3, 0.12), Color("#e0a92a"))
	return st.commit()


## What the jogger thinks of: a white bubble with a roll of paper, to be read from above.
static func _bubble() -> ArrayMesh:
	var s := Models.Shape.new()
	var white := Models.fin(Color.WHITE)
	var ink := Models.fin(Color("#2563ad"))
	s.box(Vector3.ZERO, Vector3(2.3, 0.12, 1.5), white, true)
	s.box(Vector3(0, -0.07, 0), Vector3(2.5, 0.1, 1.7), ink)
	for r: Rect2i in Models._text_rects("WC!"):
		var px := 0.13
		var x := (r.position.x - Models.PixelFont.width("WC!") * 0.5) * px
		var z := (r.position.y - 3.5) * px
		s.quad(Vector3(x, 0.07, z), Vector3(x + r.size.x * px, 0.07, z), Vector3(x + r.size.x * px, 0.07, z + r.size.y * px), Vector3(x, 0.07, z + r.size.y * px), ink, Vector3.UP)
	return s.mesh()


## On the road at metre `m`, `off` to the right of the way, facing along it.
func _at(m: float, off: float) -> Transform3D:
	var s: Array = spot.call(m)
	var d: Vector2 = (s[1] as Vector2).normalized()
	var p: Vector3 = s[0] + Vector3(-d.y, 0.0, d.x) * off
	p.y = ground.call(p.x, p.z, p.y)
	return Transform3D(Basis(Vector3.UP, atan2(d.x, d.y) + PI), p)


func _pile(at: Array, size: Vector3, mesh: Mesh, hard: float) -> LooseBoxes:
	var pile := LooseBoxes.new()
	pile.most = maxi(at.size(), 1)
	pile.thing_mesh = mesh
	pile.ground_at = func(x: float, z: float) -> float: return ground.call(x, z, _near_y(at))
	pile.knocked.connect(func(where: Vector3, _gain: float, by_car: bool) -> void:
		if by_car:
			thump.emit(where, "thump_soft")
			if hard > 0.0:
				_bump(hard))
	add_child(pile)
	var sizes: Array[Vector3] = []
	var paints: Array[Color] = [Color.WHITE]
	for i in at.size():
		sizes.append(size)
	if not at.is_empty():
		pile.pile(sizes, paints, Vector2.RIGHT, 7)
	_stands[pile] = at
	return pile


static func _near_y(at: Array) -> float:
	return (at[0] as Transform3D).origin.y if not at.is_empty() else 0.0


func _multi(mesh: Mesh, mat: Material, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mm


## Everything back in its place: a new run.
func reset() -> void:
	_shake = 0.0
	_calm = 0.0
	_truck_m = 0.0
	_over = 0
	_warned.clear()
	_left = 0
	paper = 0
	_missing = _groups.duplicate()
	_roll_at.resize(_rolls.size())
	_roll_t.resize(_rolls.size())
	_roll_t.fill(-1.0)
	for i in _rolls.size():
		_roll_at[i] = _at(_rolls[i].x, _rolls[i].y).origin + Vector3.UP * ROLL_UP
	_wait_pos.resize(_wait_at.size())
	_wait_to.resize(_wait_at.size())
	for i in _wait_at.size():
		_wait_pos[i] = _wait_at[i].origin
		_wait_to[i] = Vector3.INF
	for pile: LooseBoxes in _stands:
		var at: Array = _stands[pile]
		for i in at.size():
			var xf: Transform3D = at[i]
			pile.stand(i, xf.origin, xf.basis.get_euler().y)
	var place := 0
	var was := -1
	for a in boars:
		place = place + 1 if a.row == was else 0
		was = a.row
		var row: Dictionary = rows[a.row]
		a.state = Boar.WAITS
		a.to = -signf(float(row["from"]))
		a.at = Vector2(float(row["m"]) + sin(place * 2.1) * 1.3, float(row["from"]) - a.to * place * 1.5)
		a.t = -CROSS_EACH * place
		if a.stray:
			a.at.y = float(row["from"]) - a.to * 1.5
			a.t = -STRAY_S
		a.phase = fposmod(place * 0.37, 1.0)
		a.hop = 0.0
		a.stared = place != BOARS - 1
		_put_boar(a)
	for j in joggers:
		j.state = Jog.WAITS
		j.m = j.from
		j.t = 0.0
		_put_jogger(j)
	_draw()


## The free lane at metre `m`: how far to the right of the way it runs, through the works too.
func lane(m: float) -> float:
	for i in _lane.size() - 1:
		if m >= _lane[i].x and m < _lane[i + 1].x:
			return lerpf(_lane[i].y, _lane[i + 1].y, smoothstep(_lane[i].x, _lane[i + 1].x, m))
	return 0.0


## A door has opened at `at`: the next in the queue runs in.
func rush(at: Vector3) -> void:
	for i in _wait_to.size():
		if not _wait_to[i].is_finite():
			_wait_to[i] = at
			return


## The end, while the rows unload: only the queue moves.
func step_end(dt: float) -> void:
	_move_queue(dt)
	_draw()


func _move_queue(dt: float) -> void:
	for i in _wait_pos.size():
		if _wait_to[i].is_finite():
			_wait_pos[i] = _wait_pos[i].move_toward(_wait_to[i], RUSH * dt)


func _step_rolls(dt: float, m: float, off: float, trailer: Transform3D) -> void:
	for i in _rolls.size():
		if _roll_t[i] < 0.0:
			if absf(_rolls[i].x - m) < PICK.y and absf(_rolls[i].y - off) < PICK.x:
				_roll_t[i] = 0.0
				paper += 1
				picked.emit(paper)
				_missing[_group[i]] -= 1
				if _missing[_group[i]] == 0:
					grouped.emit(_groups[_group[i]])
		elif _roll_t[i] < ROLL_S:
			_roll_t[i] += dt
			_roll_at[i] = _roll_at[i].lerp(trailer * Vector3(0.0, 3.5, 2.0), 1.0 - exp(-12.0 * dt))


## The next in the queue can't wait any longer and runs for the bushes; how many still stand there.
func give_up() -> void:
	for i in range(_wait_to.size() - 1, -1, -1):
		if not _wait_to[i].is_finite():
			_wait_to[i] = _wait_at[i].origin + _wait_at[i].basis.x.normalized() * BUSHES
			_left += 1
			return


func waiting() -> int:
	return _wait_at.size() - _left


func rolls() -> int:
	return _rolls.size()


## The horn: every boar on the road within `reach` m of the truck's nose runs; the last piglet stops and stares. How many heard it.
func scare(reach: float) -> int:
	var n := 0
	for a in boars:
		if a.state in [Boar.WALKS, Boar.STARES] and absf(a.at.x - _truck_m) < reach:
			a.state = Boar.STARES if a.stray else Boar.BOLTS
			a.t = 0.0
			a.stared = true
			a.hop = 0.0 if a.stray else 1.0
			n += 1
			if n == 1:
				thump.emit(a.pos, "boar_squeal")
	return n


## Somebody is on the road before the truck who would run from the horn.
func hears(reach: float) -> bool:
	return boars.any(func(a: Animal) -> bool: return a.state == Boar.WALKS and a.at.x > _truck_m and a.at.x - _truck_m < reach)


## How many got on.
func riders() -> int:
	return joggers.filter(func(j: Jogger) -> bool: return j.state in [Jog.LEAPS, Jog.IN]).size()


## Somebody ahead will want to get on, or is running beside the truck.
func asks() -> bool:
	return joggers.any(func(j: Jogger) -> bool: return j.state in [Jog.JOGS, Jog.LOOKS, Jog.SPRINTS])


## Somebody runs beside the truck and wants to get on.
func begging() -> bool:
	return joggers.any(func(j: Jogger) -> bool: return j.state == Jog.SPRINTS)


## Whether the town's cars stay away from `p` now: the carriageway before the truck is empty, or a rig of 14 m at 84 km/h
## stands behind the first car at the next lights. Those that come out of the side streets stay, and the other direction.
func keeps_out(p: Vector2) -> bool:
	for i in _ends.size():
		if (i + 1) * STRETCH > _truck_m and i * STRETCH < _truck_m + FREE_M \
				and Geometry2D.get_closest_point_to_segment(p, _ends[i][0], _ends[i][1]).distance_to(p) < WIDE:
			return true
	return false


## One frame of a run that is on. `car`: the tractor; `trailer`: its frame, the hitch at the origin; `tail`: how far behind
## that it ends (m); `m`, `off`: where the tractor is on the way.
func step(dt: float, car: Node3D, half: Vector2, trailer: Transform3D, tail: float, m: float, off: float) -> void:
	_truck_m = m
	_calm = maxf(_calm - dt, 0.0)
	var speed: float = car.vel.length()
	for pile: LooseBoxes in _stands:
		pile.step(dt, car, half)
		var v := Vector2(car.vel.x, car.vel.z)
		for z: float in [tail * 0.35, tail * 0.75]:
			pile.hit_by(trailer * Vector3(0, 0, z), v, 1.5)
	_clock += dt
	while _over < _plates.size() and m > _plates[_over].x + TO_AXLE:
		_over += 1
		var on := _plates[_over - 1]
		if speed > FLIES_AT and m < on.x + TO_AXLE + 12.0 and (on.y == 0.0 or off * on.y > -1.0):
			bumped.emit()
	_step_rolls(dt, m, off, trailer)
	_move_queue(dt)
	for a in boars:
		_step_boar(a, dt, m + half.y, off, speed)
	for j in joggers:
		_step_jogger(j, dt, m, off, speed, trailer, tail)
	_draw()


func _bump(hard: float) -> void:
	if _calm > 0.0:
		return
	_calm = JOLT_S
	_shake = 1.0 if _shake <= 0.0 else -_shake
	jolt.emit(Vector3(hard * _shake, 0.0, hard * 0.4))


# --- the boars -----------------------------------------------------------------------------------

func _step_boar(a: Animal, dt: float, nose: float, off: float, speed: float) -> void:
	var gap := a.at.x - nose
	var pace := 0.0
	match a.state:
		Boar.WAITS:
			if gap < CROSS_AT and gap > 0.0:
				a.t += dt
				if a.t > 0.0:
					a.state = Boar.WALKS
					a.t = 0.0
		Boar.WALKS:
			pace = WALK
			if not _warned.has(a.row) and gap < SAID_AT and gap > 0.0:
				_warned[a.row] = true
				said.emit("boars")
			if gap < -14.0:  # the rig is past: quick, before the next car
				a.state = Boar.BOLTS
			if not a.stared and absf(a.at.y) < 0.4:
				a.stared = true
				a.state = Boar.STARES
				a.t = 0.0
		Boar.STARES:
			a.t += dt
			if a.t > STARE_S:
				a.state = Boar.BOLTS
		Boar.BOLTS:
			pace = BOLT
			a.hop = move_toward(a.hop, 0.0, dt * 1.8)
	var over: float = -signf(float(rows[a.row]["from"])) * a.at.y  # how far across it is
	if over > absf(float(rows[a.row]["from"])) + 7.0:
		a.state = Boar.GONE
	# The truck on top of it: it jumps aside, the way it was going, and the truck bucks.
	if a.state in [Boar.WALKS, Boar.STARES] and speed > 1.5 and gap < SCARE.y * clampf(speed / 14.0, 0.3, 1.0) and gap > -14.0 and absf(a.at.y - off) < SCARE.x:
		a.state = Boar.BOLTS
		a.hop = 1.0
		thump.emit(a.pos, "boar_squeal")
		if speed > 5.0:
			_bump(BOAR_JOLT * clampf(speed / AT_SPEED, 0.6, 1.1))
	a.at.y += a.to * pace * dt
	if pace > 0.0:
		a.phase = BoarModels.step(a.phase, pace * dt, pace, SCALE[a.kind], a.kind)
	else:
		a.phase = BoarModels.idle(a.phase, dt)
	if a.state != Boar.GONE:
		_put_boar(a)


func _put_boar(a: Animal) -> void:
	var xf := _at(a.at.x, a.at.y)
	a.pos = xf.origin
	# Across the road; the one that stares looks at the truck.
	var want := xf.basis.get_euler().y + (PI if a.state == Boar.STARES else a.to * -PI * 0.5)
	a.yaw = want if a.state == Boar.WAITS else lerp_angle(a.yaw, want, 0.2)


# --- the jogger ---------------------------------------------------------------------------------

func _step_jogger(j: Jogger, dt: float, m: float, off: float, speed: float, trailer: Transform3D, tail: float) -> void:
	j.t += dt
	var end := m - tail - 1.75
	match j.state:
		Jog.WAITS:
			j.t = 0.0
			if j.m - m < JOG_AT and j.m > m:
				j.state = Jog.JOGS
		Jog.JOGS:
			j.m += JOG * dt
			if m > j.m - SEES:
				j.state = Jog.LOOKS
				j.t = 0.0
				said.emit("jogger")
		Jog.LOOKS:
			if j.t > LOOK_S:
				j.state = Jog.SPRINTS
				j.t = 0.0
		Jog.SPRINTS:
			j.m = minf(j.m + clampf((end + 1.5 - j.m) * 2.0, 0.0, minf(SPRINT, 7.0 + j.t * 12.0)) * dt, j.from + VERGE_M)
			if absf(j.m - end) < REACH.x and absf(j.off - off) < REACH.y and speed < SLOW:
				j.start = _pose(j)
				j.state = Jog.LEAPS
				j.t = 0.0
			elif j.t > GIVES_UP_S or end - j.m > BEHIND or j.m >= j.from + VERGE_M and end > j.m + REACH.x:
				j.state = Jog.OUT_OF_BREATH
				said.emit("jogger_no")
		Jog.LEAPS:
			if j.t > LEAP_S:
				j.state = Jog.IN
				hopped_on.emit()
	if j.state == Jog.LEAPS:
		var q := clampf(j.t / LEAP_S, 0.0, 1.0)
		j.pos = j.start.origin.lerp(trailer * Vector3(0.0, 1.0, tail - 0.8), q) + Vector3.UP * sin(q * PI) * 2.6
	elif j.state != Jog.IN:
		_put_jogger(j)


func _put_jogger(j: Jogger) -> void:
	var xf := _at(j.m, j.off)
	j.pos = xf.origin
	j.yaw = xf.basis.get_euler().y


func _pose(j: Jogger) -> Transform3D:
	var turn := Basis(Vector3.UP, j.yaw + (PI * 0.6 if j.state == Jog.LOOKS else 0.0))
	if j.state == Jog.OUT_OF_BREATH:
		turn = turn * Basis(Vector3.RIGHT, -0.5)
	return Transform3D(turn.scaled(Vector3.ONE * TALL), j.pos)


# --- the drawing --------------------------------------------------------------------------------

func _draw() -> void:
	const AWAY := Transform3D(Basis(Vector3.RIGHT * 0.001, Vector3.UP * 0.001, Vector3.BACK * 0.001), Vector3.ZERO)
	for i in boars.size():
		var a := boars[i]
		var pace := WALK if a.state == Boar.WALKS else (BOLT if a.state == Boar.BOLTS else 0.0)
		var size := SCALE[a.kind]
		var lift := sin(minf(a.hop, 1.0) * PI) * 1.3
		_boar_mm.set_instance_transform(i, Transform3D(AWAY.basis, a.pos) if a.state == Boar.GONE
				else Transform3D(Basis(Vector3.UP, a.yaw).scaled(Vector3.ONE * size), a.pos + Vector3.UP * lift))
		_boar_mm.set_instance_custom_data(i, BoarModels.custom(a.kind, a.phase, BoarModels.gait(pace, size, a.kind), 0.0, true, fposmod(i * 0.41, 1.0)))
	for i in joggers.size():
		var j := joggers[i]
		var still := j.state in [Jog.WAITS, Jog.LOOKS, Jog.OUT_OF_BREATH]
		_jog_mm.set_instance_transform(i, Transform3D(AWAY.basis, j.pos) if j.state == Jog.IN else _pose(j))
		var tint := Color("#ff4f9a") if i % 2 == 0 else Color("#38d39f")
		var shows := j.state in [Jog.LOOKS, Jog.SPRINTS, Jog.LEAPS]
		_bubbles.set_instance_transform(i, Transform3D(Basis.IDENTITY if shows else AWAY.basis, j.pos + Vector3.UP * (BUBBLE_UP + 0.25 * absf(sin(j.t * 9.0)))))
		_jog_mm.set_instance_custom_data(i, Color(tint.r, tint.g, tint.b, RiderModels.alpha(RiderModels.runner_look(j.key), still)))
	for i in _rolls.size():
		var gone := _roll_t[i] >= ROLL_S
		var turn := Basis(Vector3.UP, _clock * 2.4 + _rolls[i].x * 0.05)
		_roll_mm.set_instance_transform(i, Transform3D(AWAY.basis if gone else turn, _roll_at[i] + Vector3.UP * 0.18 * sin(_clock * 4.0 + _rolls[i].x * 0.2)))
	for i in _wait_pos.size():
		var runs := _wait_to[i].is_finite()
		var there := runs and _wait_pos[i].distance_to(_wait_to[i]) < 0.3
		var turn := _wait_at[i].basis
		if runs and not there:
			turn = Basis.looking_at(_flat(_wait_to[i] - _wait_pos[i]).normalized(), Vector3.UP)
		_jog_mm.set_instance_transform(joggers.size() + i, Transform3D(AWAY.basis if there else turn.scaled(Vector3.ONE * 1.1), _wait_pos[i]))
		var coat := Color.from_hsv(fposmod(i * 0.37, 1.0), 0.6, 0.85)
		_jog_mm.set_instance_custom_data(joggers.size() + i, Color(coat.r, coat.g, coat.b, RiderModels.alpha(RiderModels.runner_look(i + 20), not runs)))


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z + 0.0001)
