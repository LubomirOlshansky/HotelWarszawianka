extends RefCounted
## The water shared by hulls, wake ribbons and the sheet's vertex shader. Positions are world XZ.
## Crest uniforms hold the moving centre and its unit direction, so both readers use the same phase.

## A 1 mm minimum keeps the opaque sheet over the existing flat river at the same datum.
const CHOP := Vector4(0.097, 0.078, 0.79, 0.96)
const CROSS := Vector4(0.26, -0.34, 3.7, -2.9)
const CREST := Vector4(0.55, 2.8, 30.0, 1.35)
const TUB := Vector4(0.36, 9.0, 4.0, 28.0)

var marks: Array[Vector4] = []
var wake := Vector4.ZERO
var wake_gain := 0.0


func setup(rows: Array) -> void:
	for row: Array in rows:
		marks.append(Vector4(row[0], row[1], row[2], row[3]))


func set_tub(at: Vector2, forward: Vector2, speed: float) -> void:
	wake = Vector4(at.x, at.y, forward.x, forward.y)
	wake_gain = clampf(speed / 24.0, 0.0, 1.0)


func crest_mark(index: int, t: float) -> Vector4:
	var mark := marks[index]
	var off := sin(t * 0.6 + float(index)) * CREST.w
	return Vector4(mark.x + mark.z * off, mark.y + mark.w * off, mark.z, mark.w)


func crest_factor(p: Vector2, mark: Vector4) -> float:
	var x := p.x - mark.x
	var z := p.y - mark.y
	return maxf(0.0, 1.0 - absf(x * mark.z + z * mark.w) / CREST.y) * maxf(0.0, 1.0 - absf(z * mark.z - x * mark.w) / CREST.z)


func tub_factor(p: Vector2) -> float:
	var x := p.x - wake.x
	var z := p.y - wake.y
	var back := -(x * wake.z + z * wake.w)
	var side := absf(z * wake.z - x * wake.w)
	return maxf(0.0, 1.0 - absf(back - TUB.y) / TUB.y) * maxf(0.0, 1.0 - side / TUB.z) * wake_gain


func height(x: float, z: float, t: float) -> float:
	var chop := CHOP.x + CHOP.y + 0.001 + sin(x * CHOP.z + z * CROSS.x + t * CROSS.z) * CHOP.x
	chop += sin(z * CHOP.w + x * CROSS.y + t * CROSS.w) * CHOP.y
	var p := Vector2(x, z)
	var lift := 0.0
	for i in marks.size():
		lift = maxf(lift, crest_factor(p, crest_mark(i, t)))
	return chop + lift * CREST.x + tub_factor(p) * TUB.x


## The shader reads the same amplitudes and wavelengths as the hull.
func configure(material: ShaderMaterial) -> void:
	material.set_shader_parameter("chop", CHOP)
	material.set_shader_parameter("cross_chop", CROSS)
	material.set_shader_parameter("crest", CREST)
	material.set_shader_parameter("tub", TUB)


## Move all three crests and carry the tub's wake with it.
func uniforms(material: ShaderMaterial, t: float) -> void:
	material.set_shader_parameter("clock", t)
	material.set_shader_parameter("crest_a", crest_mark(0, t))
	material.set_shader_parameter("crest_b", crest_mark(1, t))
	material.set_shader_parameter("crest_c", crest_mark(2, t))
	material.set_shader_parameter("wake", wake)
	material.set_shader_parameter("wake_gain", wake_gain)
