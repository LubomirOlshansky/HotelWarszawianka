extends RefCounted
## The water shared by the hulls, the wake and the sheet's vertex shader. Positions are world XZ, heights are
## metres over the still level. The hulls ride whatever `height` says, so the picture and the bounce agree.

## Chop: two crossing ripples (amplitudes, wave numbers) and how they run.
const CHOP := Vector4(0.085, 0.07, 0.79, 0.96)
const CROSS := Vector4(0.26, -0.34, 3.7, -2.9)
## A train of swells: how sharp its crests are, half its width with full waves, where they end, and the metres
## over which it starts and stops.
const SHARP := 1.5
const FULL_SIDE := 17.0
const END_SIDE := 27.0
const RUN_IN := 12.0
## The bathtub's own wake: its height, half length and half width.
const TUB := Vector3(0.42, 9.0, 4.0)
const TRAINS := 4

## Each train as (centre x, centre z, direction x, z) and (half length, height, wave number, rad/s).
var places: Array[Vector4] = []
var trains: Array[Vector4] = []
var wake := Vector4.ZERO
var wake_gain := 0.0


## Rows of the course file: from, to, x, z, direction x, z, height, length, speed against the boats.
func setup(rows: Array) -> void:
	for row: Array in rows:
		var number := TAU / float(row[7])
		places.append(Vector4(row[2], row[3], row[4], row[5]))
		trains.append(Vector4((float(row[1]) - float(row[0])) * 0.5, row[6], number, number * float(row[8])))


func set_tub(at: Vector2, forward: Vector2, speed: float) -> void:
	wake = Vector4(at.x, at.y, forward.x, forward.y)
	wake_gain = clampf(speed / 24.0, 0.0, 1.0)


func tub_factor(x: float, z: float) -> float:
	var dx := x - wake.x
	var dz := z - wake.y
	var back := -(dx * wake.z + dz * wake.w)
	var side := absf(dz * wake.z - dx * wake.w)
	return maxf(0.0, 1.0 - absf(back - TUB.y) / TUB.y) * maxf(0.0, 1.0 - side / TUB.z) * wake_gain


func swell(x: float, z: float, t: float) -> float:
	var lift := 0.0
	for i in places.size():
		var place := places[i]
		var train := trains[i]
		var dx := x - place.x
		var dz := z - place.y
		var along := dx * place.z + dz * place.w
		if absf(along) >= train.x:
			continue
		var side := absf(dz * place.z - dx * place.w)
		if side >= END_SIDE:
			continue
		var gain := smoothstep(0.0, RUN_IN, train.x - absf(along)) * (1.0 - smoothstep(FULL_SIDE, END_SIDE, side))
		lift += 2.0 * train.y * gain * pow(0.5 + 0.5 * sin(along * train.z + t * train.w), SHARP)
	return lift


func height(x: float, z: float, t: float) -> float:
	var chop := CHOP.x + CHOP.y + 0.001 + sin(x * CHOP.z + z * CROSS.x + t * CROSS.z) * CHOP.x
	chop += sin(z * CHOP.w + x * CROSS.y + t * CROSS.w) * CHOP.y
	return chop + swell(x, z, t) + tub_factor(x, z) * TUB.x


## The shader reads the same amplitudes and wavelengths as the hulls.
func configure(material: ShaderMaterial) -> void:
	material.set_shader_parameter("chop", CHOP)
	material.set_shader_parameter("cross_chop", CROSS)
	material.set_shader_parameter("tub", TUB)
	material.set_shader_parameter("swell_side", Vector4(FULL_SIDE, END_SIDE, RUN_IN, SHARP))
	for i in TRAINS:
		material.set_shader_parameter("swell_at_%d" % i, places[i] if i < places.size() else Vector4.ZERO)
		material.set_shader_parameter("swell_shape_%d" % i, trains[i] if i < trains.size() else Vector4.ZERO)


func uniforms(material: ShaderMaterial, t: float) -> void:
	material.set_shader_parameter("clock", t)
	material.set_shader_parameter("wake", wake)
	material.set_shader_parameter("wake_gain", wake_gain)
