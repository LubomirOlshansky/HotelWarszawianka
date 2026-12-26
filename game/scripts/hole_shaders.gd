class_name HoleShaders
extends RefCounted
## Which shaders the city's walls and ground wear. The see-through holes (the fade round the car, the ghost, the
## deck ghost and the tunnel's cut) are tests and a `discard` in every pixel of the city, also while no hole is
## open, and a GPU that sorts out hidden pixels early can't do so for a shader that may throw a pixel away. So
## while every hole is shut the walls and the ground wear a copy with the tests left out (GpuQuirks.street_shader),
## the same picture to the pixel; the moment a hole opens they get their own shaders back. The view from behind
## the car (eye_view.gd) never opens one. From above only the levels with `hole_free` (tiers.gd) do it.
## main.gd calls `prepare` behind the loading bar and `tick` each frame once it knows the holes.

const Tiers := preload("res://scripts/tiers.gd")
## The holes stay shut this long (s) before the copies go on: a row of houses opens and shuts them often, and
## each change makes the engine look at every wall in the scene again.
const REST := 1.0

## OWN: the shaders with the holes. FREE: the copies. SOLID (a test, `lens_plain=2`): without the landmarks'
## openings either.
enum { OWN, FREE, SOLID }

var worn := OWN
var ready := false  ## the copies are compiled (`prepare`)
var _shut_for := 0.0
var _own := {}  ## material -> its shader with the holes


## The copies compiled behind the loading bar, a frame for each so that the bar moves between them. Compiled at
## the switch they stopped the Galaxy A56 for 7.7 s, once per install, and in the background they still hold every
## worker thread, which the engine's culling waits for in each frame. They cost that phone 5.6 s of loading on a
## later launch too, so only a launch that will use them waits: one that starts in a street-level view
## (`starts_low`: the saved one) or at a level that is `hole_free`. Any other session draws with the shaders from
## above, which are ready. A run with no title draws nothing here: they compile when they first show.
func prepare(map: Object, starts_low: bool) -> void:
	if ready or Tiers.blocks or not (_free() or (_lens() > 0 and starts_low) or Tiers.overrides.has("lens_plain")):
		return
	if LoadYield.warm_view != null:
		var t0 := Time.get_ticks_msec()
		for m: ShaderMaterial in _paints(map):
			var own := m.shader
			m.shader = GpuQuirks.street_shader(own, _lens() > 1)
			await LoadYield.step("the walls without holes")
			m.shader = own
		print("walls without holes: shaders ready in %d ms" % (Time.get_ticks_msec() - t0))
	ready = true


## `map`: map_builder.gd's. `lens`: a street-level camera is on. `shut`: no hole is open this frame.
func tick(map: Object, lens: bool, shut: bool, dt: float) -> void:
	_shut_for = _shut_for + dt if shut else 0.0
	var want := OWN
	if ready and not Tiers.blocks:
		if lens:
			want = mini(_lens(), SOLID)
		elif _free() and shut and (worn != OWN or _shut_for >= REST):
			want = FREE
	if want == worn:
		return
	for m in _paints(map):
		if worn == OWN:
			_own[m] = m.shader
		m.shader = _own[m] if want == OWN else GpuQuirks.street_shader(_own[m], want == SOLID)
	worn = want


func _paints(map: Object) -> Array[ShaderMaterial]:
	return [map.building_material, map.flat_material]


## `--gfx=lens_plain=`: 0 the shaders with holes behind the car too, 1 the copies, 2 the solid test.
static func _lens() -> int:
	return int(Tiers.value(Tiers.level, "lens_plain", 1))


## `--gfx=hole_free=`: the copies from above.
static func _free() -> bool:
	return bool(Tiers.value(Tiers.level, "hole_free", false))
