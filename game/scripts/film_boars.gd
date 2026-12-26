extends Node3D
## A pack of Warsaw boars that gallops after a filmed car (F 2026-12-25: the tree on the car, as in the
## reference reel, and boars running behind it). For videos only: promo_reel_night.gd makes it from a take's
## "boars" list. The animals are the game's own (boar_models.gd), one MultiMesh; some wear the party hat.

const Boar := preload("res://scripts/boar_models.gd")
const Models := preload("res://scripts/models.gd")
const HAT := preload("res://scripts/film_maluch.gd")
## Gallops a second: the true number at a car's speed would flicker at 30 pictures a second.
const STRIDES := 2.9

## Each boar: {"back": metres behind the car, "to": the same at the shot's end, "side": metres to its right, "size",
## "young", "hat"}.
var pack: Array = []
var long := 4.0
var _herd: MultiMesh
var _hats: Array[Node3D] = []
var _shades: Array[Node3D] = []


func _init(boars: Array, seconds: float) -> void:
	pack = boars
	long = maxf(seconds, 0.1)
	_herd = MultiMesh.new()
	_herd.transform_format = MultiMesh.TRANSFORM_3D
	_herd.use_custom_data = true
	_herd.mesh = Boar.mesh()
	_herd.instance_count = pack.size()
	var all := MultiMeshInstance3D.new()
	all.multimesh = _herd
	all.material_override = _lit()
	all.custom_aabb = AABB(Vector3.ONE * -3000.0, Vector3.ONE * 6000.0)
	add_child(all)
	var cone := HAT.new()
	cone.party_hat()
	var paper := cone.mesh(true)
	for b: Dictionary in pack:
		var hat := MeshInstance3D.new()
		hat.mesh = paper
		hat.material_override = Models.material()
		hat.visible = bool(b.get("hat", false))
		add_child(hat)
		_hats.append(hat)
		var small := 0.5 if bool(b.get("young", false)) else 1.0
		var under: Node3D = (load("res://scripts/film_party.gd") as GDScript).call("shade", Vector2(0.75, 1.5) * float(b.get("size", 1.0)) * small, 0.75)
		add_child(under)
		_shades.append(under)


## The boars' own material with a little light of its own: between two street lamps they were black on black.
static func _lit() -> ShaderMaterial:
	var own := ShaderMaterial.new()
	own.shader = Shader.new()
	own.shader.code = Boar.material().shader.code.replace("* 1.4 * lights_on;", "* 1.0 * lights_on + tint * vec3(0.34, 0.32, 0.36);")
	return own


## `where` gives the road's place and direction at so many metres behind the car: [Vector3, Vector2].
func run(tl: float, where: Callable) -> void:
	for i in pack.size():
		var b: Dictionary = pack[i]
		var u := smoothstep(0.0, 1.0, clampf(tl / long, 0.0, 1.0))
		var own := i * 1.73
		var back := lerpf(float(b["back"]), float(b.get("to", b["back"])), u) + 0.22 * sin(tl * 2.1 + own)
		var side := float(b.get("side", 0.0)) + 0.16 * sin(tl * 1.7 + own * 2.0)
		var young := bool(b.get("young", false))
		var size := float(b.get("size", 1.0))
		var at: Array = where.call(back, side)
		var dir: Vector2 = at[1]
		var phase := fposmod(tl * STRIDES * (1.35 if young else 1.0) + own * 0.37, 1.0)
		var beat := phase * TAU
		var leap := (0.10 if young else 0.15) * size * maxf(0.0, sin(beat + 2.4))
		var turn := Basis(Vector3.UP, atan2(-dir.x, -dir.y) + 0.05 * sin(tl * 1.7 + own * 2.0 + PI * 0.5)).scaled(Vector3.ONE * size)
		var xf := Transform3D(turn, (at[0] as Vector3) + Vector3.UP * leap)
		_herd.set_instance_transform(i, xf)
		_shades[i].transform = Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.y)), (at[0] as Vector3) + Vector3.UP * 0.03)
		_herd.set_instance_custom_data(i, Boar.custom(Boar.PIGLET if young else Boar.SOW, phase, 3.0, 0.0, true, fposmod(own * 0.31, 1.0)))
		if _hats[i].visible:
			_hats[i].transform = xf * _nape(beat, young)


## Where boar.gdshader puts the head in a gallop.
static func _nape(beat: float, young: bool) -> Transform3D:
	var a := 0.02 + 0.06 * sin(beat * 2.0 + 0.9)
	var bob := 0.045 * -cos(beat * 2.0 + 0.6)
	var pitch := 0.03 * sin(beat * 2.0) + 0.12 * sin(beat)
	var at := Vector3(0.0, 0.72 + bob + pitch * 0.30, -0.30)
	var head := Basis(Vector3.RIGHT, -a + pitch).scaled(Vector3.ONE * (1.16 if young else 1.0))
	return Transform3D(Basis().scaled(Vector3.ONE * (0.5 if young else 1.0)), Vector3.ZERO) * Transform3D(head, at)
