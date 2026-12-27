extends "res://scripts/place.gd"
## Campfires on the Praga beach by Most Świętokrzyski (the still reel's frame 9818, 2026-12-23): the
## sand under the bridge (tools/praga_beach.py) is where Warsaw lights a fire by the Vistula. Two
## fires, each with a ring of driftwood logs and people standing round it to warm up; the larger one
## lies right of the bridge, the smaller one left of it.
## The logs, flames (LIT_SIGN, so they glow after dark) and people are one poured mesh; the light on
## the sand is one mesh of its own in the glow material (night only, no light node). Nothing is solid.

const Props := preload("res://scripts/props.gd")

const LOG := Color("#5a4330")
const LOG_PALE := Color("#8f7a5f")
const ASH := Color("#3a3634")
const FLAME := Color("#ff7a1e")
const FLAME_CORE := Color("#ffd36a")
const GLOW := Color(1.0, 0.55, 0.2)
const GLOW_PEAK := 0.55
const GLOW_SIDES := 16
const TROUSERS := Color("#282c35")
const JACKETS: Array[Color] = [Color("#c0392b"), Color("#3c647c"), Color("#d8a13a"), Color("#5b7a4a"),
		Color("#7a4f7d"), Color("#d9d2c4"), Color("#2f4a6e")]
## Each fire: where it burns, how many stand round it, the reach of its light on the sand (m).
const FIRES := [{"at": Vector2(706.0, -950.0), "people": 7, "reach": 9.0},
		{"at": Vector2(775.0, -893.0), "people": 4, "reach": 7.0}]
## The people stand this far from the fire, the logs lie a little nearer.
const STAND := 2.6
const LOGS_AT := 1.75


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in FIRES.size():
		var fire: Dictionary = FIRES[k]
		_fire(st, fire["at"], k)
		_circle_of_people(st, fire["at"], fire["people"], k)
		_light(glow, fire["at"], fire["reach"])
	pour(st, true, "PragaCampfire")
	var mi := MeshInstance3D.new()
	mi.name = "PragaCampfireGlow"
	mi.mesh = glow.commit()
	mi.material_override = _Models.glow_material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part(mi)


## A world point `up` metres over the sand.
func _on_sand(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(p.x, map.ground_height(p.x, p.y) + up, p.y)


## The ash bed, the crossed logs, the flames and three driftwood logs to sit on.
func _fire(st: SurfaceTool, at: Vector2, seed_k: int) -> void:
	Props.obox(st, _on_sand(at, 0.06), Basis(Vector3.UP, 0.4), Vector3(1.3, 0.12, 1.3), ASH, Props.FIXED)
	for k in 3:
		var a := TAU * k / 3.0 + 0.3
		var foot := at + Vector2.from_angle(a) * 0.65
		Props.beam(st, _on_sand(foot, 0.12), _on_sand(at - Vector2.from_angle(a) * 0.12, 0.85), 0.16, 0.16, LOG)
	for k in 4:
		var a := TAU * k / 4.0 + 0.7
		var p := at + Vector2.from_angle(a) * 0.24
		var h := 0.9 + 0.25 * float((k * 2 + seed_k) % 3)
		Props.obox(st, _on_sand(p, 0.14 + h * 0.5), Basis(Vector3.UP, a), Vector3(0.3, h, 0.3), FLAME, _Models.LIT_SIGN)
	Props.obox(st, _on_sand(at, 0.95), Basis(Vector3.UP, 0.2), Vector3(0.26, 1.5, 0.26), FLAME_CORE, _Models.LIT_SIGN)
	for k in 3:
		var a := TAU * (k + 0.25) / 3.0 + seed_k
		var side := Vector2.from_angle(a + PI / 2.0) * 0.95
		var m := at + Vector2.from_angle(a) * LOGS_AT
		Props.beam(st, _on_sand(m - side, 0.2), _on_sand(m + side, 0.2), 0.38, 0.36, LOG_PALE)


## `n` people round the fire, facing it, with a gap on the river's side for the view.
func _circle_of_people(st: SurfaceTool, at: Vector2, n: int, seed_k: int) -> void:
	for k in n:
		var a := TAU * (k + 0.5 + 0.22 * sin(k * 2.7 + seed_k)) / float(n + 1) - 2.2
		var out := Vector2.from_angle(a)
		var foot := at + out * (STAND + 0.35 * sin(k * 4.1))
		# a figure's front is -z, so it looks along `out` reversed: at the fire
		var basis := Basis(Vector3.UP, atan2(out.x, out.y))
		Props.add_person(st, Transform3D(basis, _on_sand(foot, 0.02)), JACKETS[(k * 3 + seed_k) % JACKETS.size()], TROUSERS)
		count += 1


## The fire's light on the sand: a fan, bright in the middle and gone at `reach`, laid over the
## ground's fall; the glow material pulls it towards the camera, over the sand.
func _light(st: SurfaceTool, at: Vector2, reach: float) -> void:
	var rings := [[0.0, GLOW_PEAK], [0.4, GLOW_PEAK * 0.45], [1.0, 0.0]]
	for r in 2:
		for k in GLOW_SIDES:
			var a0 := TAU * k / GLOW_SIDES
			var a1 := TAU * (k + 1) / GLOW_SIDES
			var quad := [[a0, rings[r]], [a1, rings[r]], [a1, rings[r + 1]], [a0, rings[r + 1]]]
			for i: int in ([0, 2, 3] if r == 0 else [0, 1, 2, 0, 2, 3]):
				var share: float = quad[i][1][0]
				st.set_color(Color(GLOW, quad[i][1][1]))
				st.add_vertex(_on_sand(at + Vector2.from_angle(quad[i][0]) * share * reach, 0.05))
