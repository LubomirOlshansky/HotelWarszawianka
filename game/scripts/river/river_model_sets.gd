extends "res://scripts/river/river_life.gd"
## Quay acts face local +Z. Turn the whole floating stage so the same poses face the lane.
const Life := preload("res://scripts/river/river_model_sets.gd")
const AFLOAT := ["grill", "wedding", "sauna", "ferry", "fireboat", "dj", "kebab", "gym"]
const QUAY := ["angler", "yoga", "barista", "judges", "conga", "drums", "chess", "washing",
	"selfie", "megaphone", "frisbee", "towels", "bus", "scooter"]
const PINK := Color("#ff1974")
const BLUE := Color("#3831dc")
const MINT := Color("#12efb2")
const SKY := Color("#00ccff")
const LIME := Color("#ccfa16")
const TAN := Color("#ffac79")
const BARK := Color("#602e26")
const COPPER := Color("#d65a17")


static func afloat(kind: String) -> ArrayMesh:
	var stage := Life.new()
	stage.xform = Transform3D(Basis(Y, -PI / 2), Vector3.ZERO)
	match kind:
		"grill": stage._grill()
		"wedding": stage._wedding()
		"sauna": stage._sauna()
		"ferry": stage._ferry()
		"fireboat": stage._fireboat()
		"dj": stage._disco()
		"kebab": stage._kebab()
		"gym": stage._gym()
	return stage.finish()


func _at(p: Vector3, yaw := 0.0, size := 1.0) -> Transform3D:
	return Transform3D(Basis(Y, yaw).scaled(Vector3.ONE * size), p)


## A stocky toy for poses where both hands and a prop must share the same joint.
func _toy(p: Vector3, shirt: Color, left: Vector3, right: Vector3, cap := INK, pants := INK) -> void:
	for s: float in SIDES:
		_limb(p + Vector3(s * 0.16, 0.85, 0), p + X * s * 0.21, 0.235, pants)
		_limb(p + Vector3(s * 0.32, 1.34, 0), p + (left if s < 0 else right), 0.18, TAN)
	b(p + Y * 1.09, Vector3(0.65, 0.74, 0.46), shirt)
	b(p + Y * 1.69, Vector3(0.45, 0.46, 0.43), TAN)
	b(p + Y * 1.92, Vector3(0.52, 0.17, 0.53), cap)
	b(p + Vector3(0, 1.73, 0.225), Vector3(0.46, 0.1, 0.06), INK)


## Signs sit astride the boat. Reading direction reverses on the other face.
func _sign(word: String, p: Vector3, unit: float, paint: Color, letters: Color) -> void:
	var hot := word == "90"
	var w := Letters.width(word) + (5 if hot else 0)
	b(p, Vector3(0.2, 10 * unit, (w + 3) * unit), paint)
	for s: float in SIDES:
		var face := p + X * s * 0.106
		lettering(word, face + Z * s * (2.5 * unit if hot else 0.0), -Z * s, Y, unit, letters)
		if hot:
			ring(face + (Y * 2 - Z * s * 6) * unit, X * s, unit * 1.8, unit * 0.8, letters, 8)


func _shade(p: Vector3, h: float, r: float, paint: Color) -> void:
	var top := p + Y * h
	beam(p, top, 0.09, INK)
	move(top, Z, 0.16, 0.74, 0.4)
	for i in 10:
		var a := top + radial(axes(Y), i, 10) * r - Y * r * 0.34
		var c := top + radial(axes(Y), i + 1, 10) * r - Y * r * 0.34
		for s: float in SIDES:
			t(top, a, c, paint if i % 2 else GOLD, Y * s)
	still()


func _raft(paint: Color) -> void:
	for s: float in SIDES:
		pipe(Vector3(-5, 0.14, s * 1.65), Vector3(5, 0.14, s * 1.65), 0.57, paint, 8)
	b(Y * 0.69, Vector3(10.4, 0.22, 4.6), WOOD)
	for i in 16:
		b(Vector3((i - 7.5) * 0.65, 0.85, 0), Vector3(0.61, 0.1, 4.6), ROPE if i % 3 else GOLD)


func _ship(length: float, paint: Color, trim: Color) -> void:
	var old := xform
	xform *= _at(Vector3.ZERO, PI / 2)
	var half := length * 0.5
	stack(Vector3.ZERO, [[-0.38, 1.65, half - 0.8, -0.25], [0.7, 2.37, half, 0],
		[0.97, 2.45, half, 0], [1.1, 2.39, half, 0]], [paint, trim, paint])
	xform = old
	for s: float in SIDES:
		for i in 5:
			var port := Vector3((i - 2) * 1.5, 0.43, s * 2.24)
			disk(port, Z * s, 0.18, INK)


func _smoke(p: Vector3) -> void:
	for i in 5:
		var puff := p + Vector3(-0.28 * i, 0.41 * i, sin(i * 4.0) * 0.33)
		move(puff, X + Z, 0.84, 0.73 + i * 0.08, i * 0.28, 0.92)
		b(puff, Vector3.ONE * (0.46 + i * 0.11), METAL if i % 2 else Color("#889090"), Basis(Z, i))
	still()


func _grill() -> void:
	_raft(SKY)
	_shade(Vector3(2.7, 0.9, -0.7), 3.85, 2.18, PINK)
	for i in 3:
		var p := Vector3(0.8 + i * 1.58, 1.48, 0.85)
		b(p, Vector3(0.89, 0.13, 0.86), BLUE)
		b(p + Vector3(0, 0.57, -0.54), Vector3(0.88, 1.31, 0.13), MINT, Basis(X, -0.27))
		for s: float in SIDES:
			beam(p + Z * s * 0.45 - Y * 0.58, p - Z * s * 0.4, 0.78, WHITE, 0.08)
		person(_at(p + Y * 0.1, 0, 1.28), i + 1, "cheer", true)
	var pit := Vector3(-2.49, 2.08, 0.99)
	pipe(pit - Y * 0.62, pit, 0.86, RED, 10, 1.46)
	pipe(pit, pit + Y * 0.13, 1.47, INK, 10)
	for s: float in SIDES:
		beam(pit + X * s * 0.56 - Y * 0.5, pit + X * s - Y * 1.18, 0.16, INK)
	for i in 4:
		var dog := pit + Vector3(0, 0.34, (i - 1.5) * 0.51)
		move(dog, X, 3.4, 0.58 + i * 0.12, i * 0.24)
		_sausage(dog)
	still()
	_smoke(pit + Vector3(-0.58, 0.91, 0))
	var cook := Vector3(-1.5, 0.9, -0.98)
	_toy(cook, BLUE, Vector3(-0.54, 1.41, 0.56), Vector3(0.65, 1, 0.2), WHITE)
	b(cook + Vector3(0, 0.98, 0.25), Vector3(0.56, 1, 0.08), WHITE)
	var grip := cook + Vector3(-0.54, 1.41, 0.56)
	move(grip, X, 0.27, 1.21, 0.18)
	beam(grip, grip + Z + Y * 0.51, 0.09, STEEL)
	b(grip + Z + Y * 0.51, Vector3(0.68, 0.08, 0.46), METAL)
	var flying := grip + Z + Y * 0.79
	move(flying, Z, 3.3, 1.21, 0, 1.86)
	_sausage(flying)
	still()


func _sausage(p: Vector3) -> void:
	pipe(p - X * 0.86, p + X * 0.86, 0.21, COPPER, 7)
	for s: float in SIDES:
		pipe(p + X * s * 0.84, p + X * s + Y * 0.1, 0.21, RED, 6, 0.08)
		b(p + X * s * 0.37 + Y * 0.2, Vector3(0.13, 0.04, 0.2), BARK, Basis(Y, 0.45))


func _wedding() -> void:
	_ship(12, WHITE, PINK)
	for s: float in SIDES:
		beam(X * s * 4.3 + Y, X * s * 4.3 + Y * 5.1, 0.16, GOLD)
		person(_at(Vector3(3.6 * s, 1.1, 1.2), -0.4 * s, 1.15), 6 + int(s), "cheer")
		for i in 12:
			var grain := Vector3(s * (3.4 - i * 0.17), 3.33 + sin(i) * 0.45, 1.1 + cos(i) * 0.5)
			move(grain, Z, 2, 1.1 + i * 0.07, i * 0.31, 1.88)
			pipe(grain, grain + Y * 0.27, 0.11, WHITE, 3, 0.025)
		still()
	_sign("GORZKO!", Vector3(-4.3, 4.68, 0), 0.119, PINK, WHITE)
	rope(Vector3(-4.3, 5, 0), Vector3(4.3, 5, 0), 0.72, 0.05, GOLD)
	for i in 9:
		var p := Vector3(i - 4, 4.24 + 0.04 * (i - 4) ** 2, 0)
		move(p, Y, 0.72, 0.7 + i * 0.06, 0.2 * i)
		for s: float in SIDES:
			b(p + X * s * 0.135, Vector3(0.36, 0.55, 0.15), RED if i % 2 else PINK, Basis(Z, -s * 0.79))
	still()
	for s: float in SIDES:
		var p := Vector3(s * 0.81, 1.1, 1.25)
		move(p, Z, 0.28, 1.27 + 0.18 * s, s * 0.2, 0.42)
		_toy(p, WHITE if s < 0 else INK, Vector3(-0.72, 1.65, 0), Vector3(0.72, 1.65, 0), BARK)
		if s < 0:
			pipe(p, p + Y, 0.86, WHITE, 9, 0.34)
			b(p + Vector3(0, 1.55, -0.34), Vector3(0.7, 1.1, 0.18), WHITE, Basis(X, 0.3))
		else:
			pipe(p + Y * 1.95, p + Y * 2.37, 0.31, INK)
			b(p + Y * 1.4 + Z * 0.25, Vector3(0.36, 0.16, 0.1), PINK)
	still()
	var band := Vector3(2.22, 1.1, 0.22)
	move(band, Z, 0.25, 2.1, 0.4)
	_toy(band, GOLD, Vector3(-0.56, 1, 0.5), Vector3(0.56, 1, 0.5))
	for i in 9:
		b(band + Vector3((i - 4) * 0.13, 1.12, 0.53), Vector3(0.14, 0.62, 0.46 if i % 2 else 0.39), INK if i % 2 else RED)
	for i in 5:
		b(band + Vector3(0.51, 0.87 + i * 0.12, 0.75), Vector3(0.21, 0.09, 0.07), WHITE)
	still()
	var table := Vector3(-2.61, 2.12, 0.41)
	b(table - Y * 0.55, Vector3(1.6, 1, 1), GOLD)
	b(table, Vector3(2, 0.19, 1.36), WHITE)
	for i in 4:
		var bottle := table + Vector3(i * 0.43 - 0.65, 0.1, sin(i) * 0.32)
		pipe(bottle, bottle + Y * 0.53, 0.14, MINT, 5, 0.11)
		pipe(bottle + Y * 0.5, bottle + Y * 0.74, 0.06, SKY, 5)
		b(bottle + Y * 0.24, Vector3(0.26, 0.19, 0.26), WHITE)

func _sauna() -> void:
	for i in 6:
		var end := Vector3(i * 1.76 - 4.4, 0.13, 2.22)
		pipe(end - Z * 4.44, end, 0.77, WOOD, 9)
		for s: float in SIDES:
			var hoop := end - Z * (2.22 + s * 1.8)
			pipe(hoop, hoop + Z * 0.17, 0.8, STEEL, 9)
	b(Y * 0.98, Vector3(10.6, 0.2, 4.6), ROPE)
	for i in 9:
		b(Vector3(1.92, 1.25 + 0.35 * i, -0.68), Vector3(6.1, 0.34, 2.98), WOOD if i % 2 else COPPER)
	b(Vector3(1.92, 4.31, -0.68), Vector3(6.52, 0.25, 3.36), INK)
	b(Vector3(0.16, 2.37, 0.84), Vector3(1.74, 2.59, 0.13), SEA)
	b(Vector3(3, 2.86, 0.84), Vector3(2.85, 1.4, 0.13), GOLD)
	pipe(Vector3(4, 4, -1), Vector3(4, 5.74, -1), 0.31, STEEL)
	pipe(Vector3(4, 5.66, -1), Vector3(4, 6, -1), 0.56, INK, 8, 0.14)
	_sign("90", Vector3(-1.25, 3.42, -0.67), 0.156, RED, WHITE)
	var foot := Vector3(-1.8, 1.3, 1.24)
	b(foot - Y * 0.11, Vector3(0.54, 0.24, 1), INK)
	move(foot, Z, 0.083, 1.23, 0.5)
	b(foot - X * 1.65, Vector3(3.7, 0.16, 1.04), SKY)
	for i in 3:
		var p := Vector3(-4.62 if i == 0 else i * 1.8 - 0.5, 1.39 if i == 0 else 1.08, 1.46)
		move(p, Z, 0.19, 1.23 + 0.29 * i, i * 0.31, 2.46 if i == 0 else 0.24)
		_toy(p, TAN, Vector3(-0.74, 1.83, 0), Vector3(0.7, 1.8, 0), WHITE, TAN)
		b(p + Y * 0.71, Vector3(0.82, 0.62, 0.64), WHITE)
		b(p + Y * 0.94, Vector3(0.85, 0.11, 0.66), SKY)
		for s: float in SIDES:
			b(p + Vector3(0.17 * s, 1.61, 0.22), Vector3(0.14, 0.12, 0.04), RED)
	still()
	var tub := Vector3(3.02, 3.86, 1.49)
	beam(tub, tub - Z, 0.14, INK)
	move(tub, X, 1.95, 0.61)
	pipe(tub - Y * 0.42, tub + Y * 0.32, 0.36, SKY, 8, 0.49)
	disk(tub + Y * 0.33, Y, 0.39, SEA)
	still()


func _ferry() -> void:
	_ship(14, SKY, GOLD)
	b(Vector3(0, 1.56, 0), Vector3(10, 0.94, 4.12), WHITE)
	b(Y * 3.62, Vector3(10.8, 0.29, 4.54), BLUE)
	for s: float in SIDES:
		for i in 5:
			b(Vector3((i - 2) * 2.45, 2.71, s * 1.92), Vector3(0.16, 1.69, 0.16), GOLD)
		for i in 4:
			var p := Vector3((i - 1.5) * 2.46, 1.15, s * 1.84)
			var hand := p + Vector3(0.55 * s, 1.67, 0.92 * s)
			move(hand, X, s * 0.12, 0.72 + i * 0.17, s * i * 0.21)
			var base := xform
			xform *= _at(p, PI if s < 0 else 0.0) * Transform3D(Basis(X, 0.34), Vector3.ZERO)
			_toy(Vector3.ZERO, Color(COATS[i * 2]), Vector3(-0.54, 1, 0.45), Vector3(0.55, 1.88, 0.31), GOLD)
			xform = base
			move(hand, Z, 0.91, 1.81 + i * 0.14, s * 0.29 + i * 0.42)
			beam(hand, hand + Y * 0.42, 0.17, TAN)
			b(hand + Y * 0.53, Vector3(0.24, 0.41, 0.1), INK)
			b(hand + Vector3(0, 0.53, s * 0.06), Vector3(0.18, 0.31, 0.04), MINT)
			still()
	_sign("POWOLI", Vector3(-5, 4.19, 0), 0.119, GOLD, INK)
	b(Vector3(3, 4.26, 0), Vector3(3.2, 1, 2), SEA)
	var captain := Vector3(3, 3.78, 1.32)
	move(captain, Z, 0.13, 0.83)
	_toy(captain, WHITE, Vector3(-0.56, 0.8, 0), Vector3(0.66, 1.51, 0), WHITE)
	beam(captain + Vector3(0.66, 1.51, 0), captain + Vector3(0.22, 1.88, 0.22), 0.17, TAN)
	b(captain + Vector3(0, 1.88, 0.26), Vector3(0.51, 0.07, 0.33), INK)
	still()


## A continuous core keeps the trajectory readable between bursts of spray.
func _fireboat() -> void:
	_ship(12, RED, LIME)
	b(Vector3(-1.68, 1.96, -0.39), Vector3(4.4, 1.74, 3.45), RED)
	b(Vector3(-1.68, 3.26, -0.39), Vector3(3.94, 0.93, 3.18), GLASS)
	b(Vector3(-1.68, 3.8, -0.39), Vector3(4.5, 0.23, 3.55), GOLD)
	for s: float in SIDES:
		pipe(Vector3(-1.68 + s, 3.91, 0), Vector3(-1.68 + s, 4.42, 0), 0.29, BLUE)
		for i in 2:
			var p := Vector3(-3.18 + 2.18 * i, 1.1, 1.8 * s)
			person(_at(p, PI if s < 0 else 0.0, 1.23), i + 1, "wave", false, "#ffb400")
			move(p, Z, 0, 1.5 + 0.5 * fposmod((i + 1) * 0.37, 1), fposmod((i + 1) * 0.618, 1), 0.123)
			pipe(p + Y * 1.98, p + Y * 2.26, 0.35, RED, 6, 0.21)
	still()
	var gun := Vector3(2.44, 2.63, 0)
	pipe(gun - Y * 1.54, gun, 0.79, GOLD, 8, 0.46)
	var tip := gun + Vector3(0, 1.51, 0.78)
	pipe(gun, tip, 0.46, RED, 8, 0.29)
	pipe(tip - Vector3(0, 0.36, 0.18), tip, 0.37, INK)
	var prev := tip
	for i in range(1, 21):
		var f := i / 20.0
		var end := tip + Z * 15 * f + Y * (30.6 * f * (1 - f) - tip.y * f)
		pipe(prev, end, 0.25, SKY if i % 3 else WHITE, 5, 0.18)
		for j in 3:
			var spray := prev.lerp(end, 0.22) + Vector3(sin(i * 7 + j * 2), cos(i + j * 2), 0) * (0.28 + f * 0.52) * (0.25 if i == 20 else 1.0)
			move(spray, Z, 0.61, 2.4 + j * 0.28, -f * 3 + j * 0.35, 0.42)
			pipe(spray, spray + (end - prev) * 0.72, 0.21, WHITE if j else SKY, 3, 0.024)
		still()
		prev = end


func _disco() -> void:
	_raft(BLUE)
	for s: float in SIDES:
		var tower := Vector3(4.08 * s, 3, 0)
		b(tower, Vector3(1.93, 4.2, 1.58), INK)
		for i in 2:
			var cone := tower + Vector3(0, i * 1.96 - 0.98, 0.81)
			ring(cone, Z, 0.93, 0.7, PINK if i else LIME)
			move(cone - Y * 3, X, 0.089, 3.1 + i * 0.52, 0.2 * s)
			pipe(cone - Z * 0.34, cone + Z * 0.45, 0.8, BLUE, 9, 0.36)
			disk(cone + Z * 0.46, Z, 0.32, MINT, 9)
		still()
		person(_at(Vector3(2.25 * s, 0.9, 1.12), 0, 1.36), 4 + int(s), "dance")
	beam(Vector3(-4, 5, 0), Vector3(4, 5, 0), 0.17, SKY)
	_sign("BAS", Vector3(-4.12, 5.64, 0), 0.16, BLUE, LIME)
	var ball := Y * 4.35
	move(ball, Y, 4, 0.36, 0.1, 0.24)
	pipe(ball - Y * 0.93, ball + Y * 0.93, 0.31, METAL, 8)
	for i in 10:
		for j in 4:
			var rot := Basis(Y, TAU * i / 10) * Basis(X, (j - 1.5) * 0.64)
			var paint: Color = [SKY, WHITE, PINK, MINT, METAL][(i * 3 + j) % 5]
			b(ball + rot.z * 0.86, Vector3(0.47 if j % 3 == 0 else 0.59, 0.57, 0.19), paint, rot)
	still()
	b(Vector3(0, 1.51, 1), Vector3(2.72, 1.25, 1), PINK)
	for s: float in SIDES:
		pipe(Vector3(s * 0.64, 2.14, 1), Vector3(s * 0.64, 2.22, 1), 0.42, INK)
	move(Y, Z, 0.23, 2.31)
	_toy(Y * 0.9, LIME, Vector3(-0.62, 1.34, 0.92), Vector3(0.55, 2.26, 0), BLUE)
	for s: float in SIDES:
		b(Vector3(s * 0.28, 2.61, 0), Vector3(0.18, 0.36, 0.36), PINK)
	still()


func _kebab() -> void:
	_raft(RED)
	b(Vector3(0, 1.55, 0.55), Vector3(8.2, 1.3, 0.94), RED)
	b(Vector3(0, 2.22, 0.55), Vector3(8.55, 0.15, 1.12), GOLD)
	for s: float in SIDES:
		beam(Vector3(s * 4, 1, 0), Vector3(s * 4, 5, 0), 0.19, INK)
	b(Y * 5.04, Vector3(8.65, 0.28, 3.78), LIME)
	_sign("KEBAB NA FALI", Vector3(-4.18, 5.31, 0), 0.076, RED, WHITE)
	for i in 11:
		b(Vector3((i - 5) * 0.78, 4.73, 1.8), Vector3(0.78, 0.52, 0.22), GOLD if i % 2 else RED)
	var spit := Vector3(-2.11, 2.31, 0.36)
	pipe(spit, spit + Y * 2.72, 0.12, STEEL)
	move(spit, Y, 4.6, 0.32)
	for i in 9:
		var meat := spit + Vector3(0.12 * sin(i), 0.21 + i * 0.25, 0)
		pipe(meat, meat + Y * 0.28, 0.61 + i * 0.075, COPPER if i % 3 else BARK, 7, 0.72 + i * 0.07)
		b(meat + Z * (0.59 + i * 0.077), Vector3(0.43, 0.24, 0.1), GOLD)
	still()
	var cook := Vector3(0.26, 1.42, -0.21)
	_toy(cook, WHITE, Vector3(-0.55, 1.41, 0.66), Vector3(0.68, 1, 0.59), RED)
	var grip := cook + Vector3(-0.55, 1.41, 0.66)
	move(grip, Z, 0.63, 1.72, 0.11)
	beam(grip, grip + Vector3(-0.66, 1.63, 0.49), 0.28, METAL, 0.09)
	still()
	for i in 3:
		person(_at(Vector3(i * 1.78 - 0.21, 0.9, 1.71), -0.61, 1.17), i + 2, "drink" if i == 1 else "wave")


## Tusks, a pink plug nose and a sweatband keep the boars legible in silhouette.
func _boar(p: Vector3, pose: int) -> void:
	var sit := pose == 0
	var hip := p + Y * (0.39 if sit else 0.94)
	var head := hip + Y * 1.02
	b(hip + Y * 0.33, Vector3(1.02, 1.14, 0.79), BARK)
	b(hip, Vector3(1.1, 0.42, 0.86), BLUE if sit else PINK)
	b(head, Vector3(1.13, 0.96, 0.88), BARK)
	b(head + Y * 0.32, Vector3(1.2, 0.2, 0.94), LIME)
	b(head + Z * 0.56 - Y * 0.14, Vector3(0.69, 0.41, 0.41), COPPER)
	b(head + Z * 0.8 - Y * 0.14, Vector3(0.72, 0.4, 0.12), PINK)
	for s: float in SIDES:
		b(head + Vector3(s * 0.46, 0.52, 0), Vector3(0.29, 0.49, 0.29), BARK, Basis(Z, -s * 0.53))
		b(head + Vector3(s * 0.18, -0.14, 0.87), Vector3(0.11, 0.18, 0.04), INK)
		b(head + Vector3(s * 0.29, 0.13, 0.45), Vector3(0.15, 0.09, 0.04), WHITE)
		pipe(head + Vector3(s * 0.35, -0.28, 0.62), head + Vector3(s * 0.55, 0.08, 0.66), 0.13, WHITE, 4, 0.016)
		var knee := hip + Vector3(s * 0.78, -0.13, 0.32)
		var ankle := p + X * s * 0.29
		if sit or (pose == 1 and s > 0):
			_limb(hip, knee, 0.34, BARK)
			_limb(knee, hip + Vector3(-0.23 * s, -0.18 if sit else -0.47, 0.55), 0.31, BARK)
		else:
			_limb(hip + X * s * 0.28, ankle, 0.34, BARK)
		var hand := hip + Vector3(s * 0.88, 0.13, 0.47)
		if pose == 1:
			hand = hip + Vector3(s * 0.68, 1.88, 0.29)
		elif pose == 2:
			hand = hip + Vector3(s * 1.18, 0.96, 0.21)
		_limb(hip + Vector3(s * 0.46, 0.71, 0), hand, 0.31, BARK)
		b(hand, Vector3.ONE * 0.33, INK)
	if pose == 2:
		beam(head + Z * 0.66 - Y * 0.38, head + Z * 1.14 - Y * 0.46, 0.16, GOLD)
		pipe(head + Vector3(-0.16, -0.46, 1.14), head + Vector3(0.16, -0.46, 1.14), 0.21, GOLD, 6)


func _gym() -> void:
	for i in 3:
		var p := Vector3((i - 1) * 3.82, 0.17, sin(i * 4) * 0.71)
		var paint: Color = [MINT, PINK, LIME][i]
		move(p, Z, 0.13, 0.46 + i * 0.16, i * 0.39, 0.15)
		stack(p, [[-0.27, 1.06, 2.37, 0], [0, 1.23, 2.67, 0], [0.17, 1.18, 2.61, 0]], [BLUE, paint])
		b(p + Y * 0.19, Vector3(1.84, 0.05, 3.24), WHITE)
		if i == 1:
			move(p, X, -1.44, 0.92, 0.18, 0, -1)
		_boar(p + Y * 0.22, i)
		if i == 2:
			var grip := p + Vector3(1.18, 2.12, 0.21)
			beam(grip - Y * 1.87, grip + Y * 1.46, 0.13, INK)
			b(grip + Y * 1.96, Vector3(0.66, 1.16, 0.15), RED)
		still()


## Keep the caller’s frame intact so a whole reach can share one surface.
func quay(kind: String) -> void:
	var old := xform
	xform *= _at(-Z * 1.2)
	match kind:
		"angler": _angler()
		"barista": _barista()
		"judges": _judges()
		"drums": _drums()
		"chess": _chess()
		"washing": _washing()
		"selfie": _selfie()
		"megaphone": _megaphone()
		"frisbee": _frisbee()
		"towels": _towels()
		"bus": _bus()
		"scooter": _scooter()
		"yoga":
			for i in 3:
				var p := X * (i * 1.36 - 2.56)
				b(p, Vector3(1.25, 0.07, 2.12), MINT if i % 2 else PINK)
				move(p, Z, 0.35, 0.53 + i * 0.09, i * 0.22)
				_toy(p, LIME, Vector3(-0.46, 2.34, 0), Vector3(0.46, 2.34, 0))
				still()
			move(X * 2, Z, 0.67, 0.69, 0.36)
			_boar(X * 2, 1)
		"conga":
			for i in 6:
				var p := Vector3(i - 2.5, 0, 0.32 * sin(i))
				move(p, Z, 0.31, 1.64 + 0.023 * i, i * 0.16, 0.42)
				var frame := xform
				xform *= _at(p, 1.31)
				_toy(Vector3.ZERO, Color(COATS[i]), Vector3(-0.32, 1.42, 0.97), Vector3(0.32, 1.42, 0.97), Color(COATS[i + 3]))
				xform = frame
	still()
	xform = old


## The rod flexes at its middle. The catch swings with its tip.
func _angler() -> void:
	var p := -X * 1.98
	_toy(p, MINT, Vector3(-0.54, 1, 0.33), Vector3(0.57, 1.21, 0.44), GOLD)
	var grip := p + Vector3(0.57, 1.21, 0.44)
	var bend := grip + Vector3(1.62, 2.18, 0)
	var tip := bend + Vector3(2.18, 0.41, 0)
	pipe(grip - Z * 0.15, grip + Z * 0.17, 0.27, RED)
	beam(grip, bend, 0.14, INK)
	move(bend, Z, 0.49, 0.88, 0.31)
	beam(bend, tip, 0.105, GOLD)
	var boot := tip - Y * 1.99
	beam(tip, boot, 0.048, INK)
	b(boot - Y * 0.29, Vector3(0.48, 0.8, 0.54), RED)
	b(boot, Vector3(0.59, 0.16, 0.63), GOLD)
	b(boot + Vector3(0.24, -0.69, 0), Vector3(1, 0.34, 0.54), RED)
	b(boot + Vector3(0.24, -0.87, 0), Vector3(1.06, 0.13, 0.59), INK)
	still()
	pipe(p - X * 0.79, p - X * 0.79 + Y * 0.71, 0.33, SKY, 8, 0.47)


func _cup(p: Vector3, size: float) -> void:
	pipe(p, p + Y * size, size * 0.32, PINK, 7, size * 0.46)
	pipe(p + Y * size, p + Y * size * 1.14, size * 0.51, WHITE, 7)


func _barista() -> void:
	var p := X * 1.36
	_toy(p, BLUE, Vector3(-0.61, 1.12, 0.41), Vector3(0.66, 1.69, 0.3), RED)
	b(p + Y + Z * 0.25, Vector3(0.55, 0.82, 0.09), BARK)
	var cup := p + Vector3(0.66, 1.73, 0.3)
	move(cup, Z, 3.2, 1.09, 0.19, 1.91)
	_cup(cup, 0.55)
	still()
	for s: float in SIDES:
		var hub := Vector3(-0.92 + s * 1.31, 0.58, 0.42)
		ring(hub, Z, 0.58, 0.43, INK, 10, 0.11)
		beam(hub, hub + Vector3(-s * 0.68, 0.69, 0), 0.14, MINT)
		beam(hub - X * 0.49, hub + X * 0.49, 0.067, WHITE)
		beam(hub - Y * 0.49, hub + Y * 0.49, 0.067, WHITE)
	b(Vector3(-1.54, 1.18, 0.42), Vector3(2.11, 0.94, 1.1), GOLD)
	b(Vector3(-1.54, 1.69, 0.42), Vector3(2.23, 0.13, 1.2), BARK)
	_cup(Vector3(-1.56, 1.75, 0.4), 1.15)
	beam(Vector3(-0.52, 1.19, 0.41), Vector3(0.79, 1.12, 0.41), 0.16, MINT)
	beam(Vector3(0.39, 0.58, 0.41), Vector3(0.61, 1.51, 0.41), 0.11, INK)
	beam(Vector3(0.61, 1.51, 0), Vector3(0.61, 1.51, 0.86), 0.12, BARK)


func _judges() -> void:
	xform *= _at(-Z * 0.2)
	b(Vector3(0, 0.56, 0.51), Vector3(5.6, 1.12, 0.8), BLUE)
	b(Vector3(0, 1.12, 0.51), Vector3(5.74, 0.11, 0.87), GOLD)
	for i in 3:
		var p := X * (i - 1) * 1.81
		_toy(p, WHITE, Vector3(-0.52, 1.2, 0.58), Vector3(0.41, 1.34, 0.12), Color(HAIR[i + 1]))
		var elbow := p + Vector3(0.41, 1.34, 0.12)
		move(elbow, -X, 0.67, 1.13 + 0.19 * i, i * 0.29, 0, -1)
		var tilt := Basis(X, -0.98)
		var board := elbow + tilt * Vector3(-0.18, 0, 1.38)
		beam(elbow, board, 0.16, TAN)
		b(board, Vector3(1.48, 0.13, 1.27), LIME if i == 2 else WHITE, tilt)
		lettering("11" if i == 2 else "9", board - tilt.y * 0.071, X, tilt.z, 0.132, INK)


func _drums() -> void:
	xform *= _at(-Z * 0.32)
	for i in 2:
		var p := X * (i * 1.51 - 2.18) - Z * 0.34
		person(_at(p, 0, 1.26), i + 2, "drum")
		var drum := p + Vector3(0, 0.64, 0.9)
		pipe(drum, drum + Y * 0.5, 0.62, PINK if i else BLUE, 9)
		pipe(drum + Y * 0.48, drum + Y * 0.6, 0.64, GOLD, 9)
		move(drum, Y, 0, 3.2 + i * 0.51, 0.3 * i, 0.14)
		pipe(drum + Y * 0.59, drum + Y * 0.65, 0.56, WHITE, 9)
		still()
	var p := X * 1.36 - Z * 0.35
	move(p, Z, 0.26, 1.27)
	_toy(p, RED, Vector3(-0.43, 1.1, 0.59), Vector3(0.54, 1.22, 0.61), BLUE)
	ring(p + Vector3(0.21, 1.1, 0.61), Z, 0.86, 0.52, GOLD, 10, 0.17)
	var neck := p + Vector3(0.9, 1.11, 0.61)
	pipe(neck, neck + Y * 1.02, 0.17, GOLD)
	var bell := neck + Vector3(0, 2, 0.32)
	pipe(neck + Y, bell, 0.21, GOLD, 9, 0.91)
	var axis := (bell - neck - Y).normalized()
	disk(bell + axis * 0.01, axis, 0.76, BARK, 9)


func _chess() -> void:
	for s: float in SIDES:
		var seat := Vector3(2 * s, 0.65, 0)
		b(seat - Y * 0.33, Vector3(0.86, 0.65, 0.86), SKY)
		person(_at(seat, -s * 1.25, 1.36), 4 + int(s), "cheer", true)
	b(Y * 0.49, Vector3(0.71, 0.98, 0.71), WOOD)
	move(Y, Z, 0.29, 1.12, 0.33, 1.4)
	b(Y, Vector3(2.18, 0.16, 2.18), GOLD)
	for i in 8:
		for j in 8:
			var p := Vector3((i - 3.5) * 0.26, 1.09, (j - 3.5) * 0.26)
			panel(p, X * 0.13, Z * 0.13, INK if (i + j) % 2 else WHITE, Y)
			if i in [0, 7] and j % 2:
				pipe(p, p + Y * (0.62 if j == 3 else 0.36), 0.14, RED if i else BLUE, 5, 0.078)


func _washing() -> void:
	for s: float in SIDES:
		beam(X * 3 * s, X * 3 * s + Y * 3.18, 0.14, BLUE)
	beam(Vector3(-3, 2.96, 0), Vector3(3, 2.96, 0), 0.075, INK)
	for i in 5:
		var p := Vector3((i - 2) * 1.16, 2.96, 0)
		var paint: Color = [PINK, SKY, LIME, RED, BLUE][i]
		move(p, X, 0.81, 0.82 + i * 0.12, i * 0.18)
		b(p - Y * 0.31, Vector3(1.05, 0.61, 0.1), paint)
		b(p - Y * 0.12, Vector3(1.08, 0.17, 0.13), WHITE)
		for s: float in SIDES:
			b(p + X * s * 0.39, Vector3(0.12, 0.36, 0.17), WOOD)
			var length := 0.34 if i % 2 else 1.04
			b(p + Vector3(s * 0.32, -0.6 - length / 2, 0), Vector3(0.44, length, 0.1), paint, Basis(Z, s * 0.09))


func _selfie() -> void:
	for i in 3:
		person(_at(X * (i - 1) * 1.16 - Z * 0.34, 0, 1.21), 3 + i, "wave")
	var p := Vector3(-2.08, 0, 0.44)
	move(p, Z, 0.18, 1.29, 0.18)
	_toy(p, PINK, Vector3(-0.54, 1.6, 0.21), Vector3(0.54, 1.37, 0.4))
	var phone := p + Vector3(2.76, 3.13, 0.61)
	beam(p + Vector3(0.54, 1.37, 0.4), phone, 0.09, INK)
	b(phone, Vector3(0.84, 0.49, 0.11), BLUE)
	b(phone + Vector3(0.29, 0.12, 0.06), Vector3(0.14, 0.14, 0.04), INK)
	p = Vector3(2.02, 0, 0.88)
	move(p, -X, 1.36, 0.81, 0.22, 0, -1)
	_toy(p, SKY, Vector3(-0.69, 1.89, 0), Vector3(0.69, 1.96, 0), GOLD)


func _megaphone() -> void:
	for s: float in SIDES:
		var top := Vector3(-0.74 + s * 0.71, 2.58, 0)
		for side: float in SIDES:
			beam(Vector3(-0.74 + s * 1.21, 0, side), top, 0.16, RED)
	for i in 6:
		var mid := Vector3(-0.74, 0.33 + i * 0.4, 0.88 - i * 0.155)
		var width := X * (1.18 - i * 0.08)
		beam(mid - width, mid + width, 0.13, METAL)
	var p := Vector3(-0.74, 2.65, 0)
	b(p - Y * 0.08, Vector3(1.81, 0.16, 0.78), GOLD)
	_toy(p, BLUE, Vector3(-0.55, 1.63, 0), Vector3(0.58, 1.48, 0.39), RED)
	var elbow := p + Vector3(-0.55, 1.63, 0)
	move(elbow, Z, 0.94, 2.16)
	beam(elbow, elbow + Y * 0.68, 0.19, TAN)
	b(elbow + Y * 0.79, Vector3(0.36, 0.46, 0.23), LIME)
	var mouth := p + Vector3(0.18, 1.57, 0.27)
	move(mouth, Z, 0.21, 0.84, 0.3)
	var end := mouth + Vector3(2.57, 0.32, 0.09)
	var axis := mouth.direction_to(end)
	pipe(mouth, end, 0.16, GOLD, 9, 0.83)
	disk(end + axis * 0.01, axis, 0.72, INK, 9)
	disk(end + axis * 0.02, axis, 0.34, RED, 9)


func _frisbee() -> void:
	person(_at(-X * 2.1, 0.84, 1.24), 3, "wave")
	var dog := Vector3(1.24, 0.63, 0)
	move(dog, Z, -0.42, 1.03, 0.16, 1.48)
	b(dog, Vector3(1.22, 0.52, 0.55), GOLD)
	var head := dog + Vector3(-0.61, 0.39, 0)
	b(head, Vector3.ONE * 0.65, GOLD)
	b(head - X * 0.39, Vector3(0.46, 0.29, 0.48), WHITE)
	b(head - X * 0.63 + Y * 0.09, Vector3.ONE * 0.18, INK)
	for s: float in SIDES:
		b(head + Vector3(0.18, 0.08, s * 0.34), Vector3(0.24, 0.61, 0.14), BARK, Basis(Z, 0.61))
		b(head + Vector3(-0.16, 0.14, s * 0.33), Vector3.ONE * 0.11, INK)
		for side: float in SIDES:
			beam(dog + Vector3(side * 0.41, 0, s * 0.19), dog + Vector3(side * 0.68, -0.57, s * 0.19), 0.17, GOLD)
	beam(dog + X * 0.5, dog + X + Y * 0.67, 0.16, WHITE)
	var disc := Vector3(-0.34, 1.68, 0)
	move(disc - Y * 1.82, Z, 0.48, 1.03, 0.15, 1.16)
	pipe(disc, disc + Y * 0.14, 0.66, PINK, 9)


## Flat beach towels pivot from the seated bathers' hands into a solid striped wall.
func _towels() -> void:
	for i in 4:
		var p := Vector3((i - 1.5) * 1.52, 0.47, -0.88)
		b(p - Y * 0.24, Vector3(1.31, 0.47, 0.54), BLUE)
		person(_at(p, 0, 1.05), i + 1, "lean", true)
		var grip := p + Vector3(0, 0.44, 0.52)
		move(grip, -X, 1.72, 1.25 + i * 0.13, i * 0.16, 0, -1)
		var paint: Color = [PINK, LIME, SKY, GOLD][i]
		b(grip + Z * 0.755, Vector3(1.49, 0.08, 1.51), paint)
		for j in 2:
			b(grip + Z * (1.13 + j * 0.21), Vector3(1.5, 0.09, 0.12), WHITE)
		still()


func _bus() -> void:
	for i in 5:
		var p := Vector3((i - 2) * 1.21, 0, -0.39 if i % 2 else 0.24)
		person(_at(p, 0.29 * (2 - i), 1.13), i + 1, "phone" if i % 2 else "wave", false, "#ff8725")
	_shade(Vector3(-2.07, 0.02, 0.11), 3.22, 1.04, BLUE)


## The rider traces a full circle and winds back. Keep the handlebars on the same pivot.
func _scooter() -> void:
	for s: float in SIDES:
		var cone := X * s * 2.19
		b(cone + Y * 0.06, Vector3(0.83, 0.12, 0.83), INK)
		pipe(cone + Y * 0.12, cone + Y * 0.93, 0.35, RED, 6, 0.07)
		pipe(cone + Y * 0.43, cone + Y * 0.62, 0.27, WHITE, 6, 0.19)
	move(Vector3.ZERO, Y, PI, 0.39, 0.12, 0, 0.55)
	var p := Z * 0.63
	for s: float in SIDES:
		var wheel := p + X * s * 0.72 + Y * 0.18
		pipe(wheel - Z * 0.09, wheel + Z * 0.09, 0.18, INK, 8)
		disk(wheel + Z * 0.1, Z, 0.1, GOLD)
	b(p + Y * 0.23, Vector3(1.41, 0.16, 0.39), LIME)
	beam(p + Vector3(0.72, 0.18, 0), p + Vector3(0.51, 1.62, 0), 0.12, SKY)
	beam(p + Vector3(0.51, 1.62, -0.41), p + Vector3(0.51, 1.62, 0.41), 0.12, INK)
	xform *= _at(p + Y * 0.31 - X * 0.16, PI / 2)
	_toy(Vector3.ZERO, PINK, Vector3(-0.32, 1.31, 0.67), Vector3(0.32, 1.31, 0.67), LIME)
	beam(Vector3(0, 1.38, -0.21), Vector3(0, 1.57, -0.99), 0.18, GOLD)

