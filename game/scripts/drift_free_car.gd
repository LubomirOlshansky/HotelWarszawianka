extends "res://scripts/car.gd"
## The stadium's free drift car on the screen (docs/plans/2026-12-26-drift-rebuild.md): car.gd's look, lamps and
## body, posed each physics frame from drift_body.gd, which decides everything about how it moves. It writes what
## sfx.gd (the engine by the rear wheels' speed, the tyres by the slide) and skids.gd read from any car. Its two
## front wheels turn, because the countersteer is half of what a slide looks like from behind.

const Body := preload("res://scripts/drift_body.gd")
const DriftVenue := preload("res://scripts/drift_venue.gd")

const TYRE := Color("#17171a")
const RIM := Color("#8d9096")
## How far the body leans and squats at most (rad).
const ROLL := 0.085
const PITCH := 0.03

var body: Body
var origin := Vector3.ZERO
var _fronts: Array[MeshInstance3D] = []


func _ready() -> void:
	super()
	collision_layer = 0
	collision_mask = 0
	lights = 0.0


## The car it is: its body, then the front wheels in its size.
func dress(id: String) -> void:
	set_model(id)
	for f in _fronts:
		f.queue_free()
	_fronts.clear()
	var p := Models.spec(_kind())
	var r: float = p["r"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := 0.13
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 1) / 8.0
		var p0 := Vector2(cos(a), sin(a)) * r
		var p1 := Vector2(cos(b), sin(b)) * r
		var n := Vector3(0.0, sin((a + b) * 0.5), cos((a + b) * 0.5))
		DriftVenue.lit_quad(st, [Vector3(-half, p0.y, p0.x), Vector3(half, p0.y, p0.x), Vector3(half, p1.y, p1.x), Vector3(-half, p1.y, p1.x)], n, TYRE, 0.35)
		for side: float in [-1.0, 1.0]:
			for ring: Array in [[1.0, 0.6, TYRE], [0.6, 0.0, RIM]]:
				var x := half * side
				DriftVenue.lit_quad(st, [Vector3(x, p0.y * ring[0], p0.x * ring[0]), Vector3(x, p1.y * ring[0], p1.x * ring[0]),
						Vector3(x, p1.y * ring[1] + 0.0002, p1.x * ring[1]), Vector3(x, p0.y * ring[1], p0.x * ring[1])], Vector3(side, 0.0, 0.0), ring[2], 0.35)
	var mesh := st.commit()
	for side: float in [-1.0, 1.0]:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.material_override = Models.material()
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(side * (float(p["W"]) - 0.08), r, float(p["axle_f"]))
		add_child(m)
		_fronts.append(m)


## Another livery on the same body: `colours` is {the model's own paint (hex): the new one}. The Bawarka's stripes are
## the model's, so car.gd's two paints don't change them. A panel the model draws in a darker shade of its paint
## (the sills, the bumpers) keeps that shade of the new one.
func wear(colours: Dictionary) -> void:
	var was := _body_mesh.mesh as ArrayMesh
	var arrays := was.surface_get_arrays(0)
	var paint_: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var finish: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var known := {}  # each colour of the model is looked up once
	for i in paint_.size():
		var from := paint_[i]
		var key := [from.to_html(false), finish[i].x == Models.HERO]
		if not known.has(key):
			known[key] = _livery(colours, from, key[1])
		var to: Variant = known[key]
		if to is Color:
			paint_[i] = Color(to as Color, from.a)
	arrays[Mesh.ARRAY_COLOR] = paint_
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, was.surface_get_material(0))
	_body_mesh.mesh = mesh


## The new colour for `from`: its own entry, or for painted metal the same share of the entry it is a darker shade of.
static func _livery(colours: Dictionary, from: Color, painted: bool) -> Variant:
	var own: Variant = colours.get(from.to_html(false))
	if own is Color or not painted:
		return own
	for hex: String in colours:
		var base := Color(hex)
		var share := from.v / maxf(base.v, 0.01)
		if share < 1.0 and Vector3(from.r - base.r * share, from.g - base.g * share, from.b - base.b * share).length() < 0.012:
			return (colours[hex] as Color).darkened(1.0 - share)
	return null


func _step(dt: float) -> void:
	if body == null:
		return
	global_transform = Transform3D(Basis(Vector3.UP, body.yaw), origin + Vector3(body.pos.x, 0.0, body.pos.y))
	var w := body.velocity()
	vel = Vector3(w.x, 0.0, w.y)
	forward_speed = body.spin
	slip = absf(body.v - Body.REAR * body.r)
	throttle = body.throttle
	brakes_on = body.brake > 0.0 and body.u > 0.5
	steer_now = 0.0
	for f in _fronts:
		f.rotation.y = body.wheel
	# The body leans out of the bend and squats under gas: the forces' own size, for the look.
	var lean := clampf(body.r * body.u / 14.0, -1.0, 1.0) * ROLL
	_body.rotation.z = lerpf(_body.rotation.z, -lean, 1.0 - exp(-9.0 * dt))
	_body.rotation.x = lerpf(_body.rotation.x, clampf(body._push / 9.0, -1.0, 1.0) * PITCH, 1.0 - exp(-7.0 * dt))
