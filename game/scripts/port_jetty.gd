extends "res://scripts/place.gd"
## The small-boat jetty in Port Czerniakowski just north of Most Łazienkowski, and the white floating deck
## across from it (F, 2026-12-24, the Legia and Torwar reel: both are in the frame's far corner). Boats and deck are
## out in Lato only, as the port lifts them for the winter; the empty jetty stays.
## Everything is poured. The frame of the jetty: x along it (south), z to the bank (west).

const Models := preload("res://scripts/models.gd")

const FROM := Vector2(1393.5, 945.0)
const TO := Vector2(1405.5, 1008.0)
const BERTH := 3.5
const DECK_AT := Vector2(1436.0, 1000.0)

const PLANK := Color("#a08c6c")
const STEEL := Color("#8d9599")
const HULLS: Array[Color] = [Color("#f2f2ee"), Color("#1f3a5f"), Color("#e8e6dc"), Color("#f2f2ee"), Color("#a3363a"), Color("#dfe6ea"), Color("#2e6e6a")]
const COVERS: Array[Color] = [Color("#26476a"), Color("#7b8688"), Color("#b7ab92")]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var summer := SurfaceTool.new()
	summer.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := (TO - FROM).normalized()
	var length := FROM.distance_to(TO)
	var middle := (FROM + TO) * 0.5
	var water: float = map.terrain_height(middle.x, middle.y)
	var xf := _frame(middle, along, water)
	_box(st, xf, Vector3(0, 0.45, 0), Vector3(length, 0.2, 2.0), PLANK)
	_box(st, xf, Vector3(0, 0.15, 0), Vector3(length - 0.6, 0.5, 1.5), STEEL)
	for s: float in [-0.36, 0.3]:  # two gangways to the bank
		_box(st, xf, Vector3(s * length, 0.7, 5.5), Vector3(1.4, 0.15, 9.5), PLANK)
	var n := int(length / BERTH)
	for i in n:
		if i % 7 == 5:
			continue  # a free berth
		var size := 5.2 + fposmod(i * 1.37, 1.0) * 2.2
		_boat(summer, xf * Transform3D(Basis(Vector3.UP, 0.05 * sin(i * 2.1)), Vector3((i - (n - 1) * 0.5) * BERTH, 0, -1.6 - size * 0.5)), size, i)
	_deck(summer, _frame(DECK_AT, along.rotated(0.35), water))
	pour(st, false, "PortJetty", middle)
	pour_summer(summer, true, "PortJettyBoats", middle)


func _frame(at: Vector2, a: Vector2, y: float) -> Transform3D:
	return Transform3D(Basis(Vector3(a.x, 0, a.y), Vector3.UP, Vector3(-a.y, 0, a.x)), Vector3(at.x, y, at.y))


## A motorboat, its bow away from the jetty (-z): hull, foredeck, screen, and a canvas on every second one.
func _boat(st: SurfaceTool, xf: Transform3D, size: float, i: int) -> void:
	var hull := HULLS[i % HULLS.size()]
	var w := size * 0.34
	_box(st, xf, Vector3(0, 0.4, size * 0.12), Vector3(w, 0.9, size * 0.76), hull)
	_box(st, xf, Vector3(0, 0.4, -size * 0.33), Vector3(w * 0.72, 0.78, size * 0.18), hull)
	_box(st, xf, Vector3(0, 0.4, -size * 0.45), Vector3(w * 0.36, 0.62, size * 0.1), hull)
	_box(st, xf, Vector3(0, 0.88, size * 0.2), Vector3(w * 0.76, 0.06, size * 0.48), Color("#c9ab7c"))
	if i % 2 == 1:
		_box(st, xf, Vector3(0, 1.1, size * 0.2), Vector3(w * 0.9, 0.5, size * 0.5), COVERS[(i / 2) % COVERS.size()])
	else:
		_box(st, xf, Vector3(0, 1.2, -size * 0.1), Vector3(w * 0.8, 0.6, 0.12), Color("#4b6470"))
		_box(st, xf, Vector3(0, 1.05, size * 0.3), Vector3(w * 0.7, 0.35, 0.5), Color("#eceae2"))
	_box(st, xf, Vector3(0, 0.8, size * 0.52), Vector3(0.4, 0.9, 0.4), Color("#2b2f36"))


## The floating deck: a white pontoon with two awnings, tables between them.
func _deck(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0, 0.3, 0), Vector3(25.0, 0.9, 8.0), Color("#eceae4"))
	_box(st, xf, Vector3(0, 0.78, 0), Vector3(24.2, 0.08, 7.2), Color("#b89f78"))
	for x: float in [-7.0, 6.0]:
		_box(st, xf, Vector3(x, 3.1, 0), Vector3(9.0, 0.18, 6.2), Color("#f6f5f0"))
		for c: Vector2 in [Vector2(-4, -2.8), Vector2(4, -2.8), Vector2(-4, 2.8), Vector2(4, 2.8)]:
			_box(st, xf, Vector3(x + c.x, 1.9, c.y), Vector3(0.14, 2.3, 0.14), STEEL)
	for k in 4:
		_box(st, xf, Vector3(-0.6, 1.1, -2.7 + k * 1.8), Vector3(0.9, 0.6, 0.9), Color("#d86a4a") if k % 2 == 0 else Color("#3f7fa8"))


func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_uv(Vector2(Models.FIXED, 0.0))
	var h := size * 0.5
	for axis in 3:
		for s: float in [-1.0, 1.0]:
			var n: Vector3 = xf.basis[axis] * s
			Models.box_face(st, xf * centre + n * h[axis], xf.basis[(axis + 1) % 3] * h[(axis + 1) % 3], xf.basis[(axis + 2) % 3] * h[(axis + 2) % 3], n)
