extends Node3D
## A partial Bolonez cabin for close shots. Metres, nose toward -Z, like film_car.gd.
## The driver is hand-built for this set. All the geometry is flat shaded.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const DRIVER_X := -0.37
const PASSENGER_X := 0.38
const WHEEL := Vector3(DRIVER_X, 0.863, -0.385)
const PHONE := Vector3(0.046, 0.994, -0.664)
const SHOULDER := Vector3(-0.199, 1.015, 0.119)
const HEAD_PIVOT := 1.052
const WHEEL_RAKE := -0.19
const WHEEL_RADII := Vector2(0.145, 0.141)
const STANDING_LIFT := 0.47
const SATIN := Color("#e1cda9")
const RIB := Color("#29242b")
const SKIN := Color("#c58f74")
const LEATHER := Color("#7c4d38")
const PAINT := Color("#a62529")
const TRIM := Color("#282a31")

var _phone: Node3D
var _wheel_arm: Node3D
var _phone_arm: Node3D
var _protective_arm: Node3D
var _kebab: Node3D
var _glasses: MeshInstance3D
var _city: Node3D


static func make(sunglasses := false) -> Node3D:
	var set := new()
	set.name = "FilmDriveSet"
	set._build()
	set.set_sunglasses(sunglasses)
	return set


## Origin at the soles, facing -Z. The unposed mesh is about 1.8 metres tall.
static func make_standing() -> Node3D:
	var driver := new()
	driver.name = "StandingDriver"
	driver._standing()
	return driver


func set_sunglasses(enabled: bool) -> void:
	_glasses.visible = enabled


func set_city_travel(metres: float) -> void:
	_city.position.z = metres


## The right hand switches between the wheel, the call and the guard pose.
func pose(phone: bool, protective: bool, kebab: bool, answer := false) -> void:
	_phone.visible = phone
	_protective_arm.visible = protective
	_phone_arm.visible = answer and phone and not protective
	_wheel_arm.visible = not protective and not _phone_arm.visible
	_kebab.visible = kebab


func _build() -> void:
	_cabin()
	_seat(DRIVER_X)
	_seat(PASSENGER_X)
	_dashboard()
	_driver()
	_phone = _group(self, "Phone")
	_build_phone()
	_kebab = _group(self, "BuckledKebab")
	_build_kebab()
	_night_city()
	pose(true, false, true)


func _cabin() -> void:
	var shell := Piece.new()
	# The red bonnet, its shallow pressed centre and the dark scuttle under the windscreen.
	shell.block(Vector3(0, 0.850, -1.477), Vector3(1.48, 0.095, 1.11), PAINT)
	shell.block(Vector3(0, 0.889, -1.476), Vector3(0.68, 0.039, 1.04), Color("#b42c30"))
	shell.block(Vector3(0, 0.904, -0.921), Vector3(1.48, 0.055, 0.092), TRIM)
	# Lower windscreen at the bonnet and narrower at the roof, with the Bolonez's rake.
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * 0.742, 0.916, -0.913)
		var top := Vector3(side * 0.606, 1.368, -0.366)
		shell.beam(foot, top, Vector2(0.056, 0.052), PAINT)
		shell.beam(foot + Vector3(-side * 0.023, 0, 0.018), top + Vector3(-side * 0.023, 0, 0.018),
				Vector2(0.023, 0.025), TRIM)
		shell.beam(top, Vector3(side * 0.62, 1.35, 0.99), Vector2(0.05, 0.066), PAINT)
		shell.beam(Vector3(side * 0.62, 1.35, 0.63), Vector3(side * 0.753, 0.876, 0.63),
				Vector2(0.065, 0.073), TRIM)
		shell.block(Vector3(side * 0.763, 0.819, -0.036), Vector3(0.117, 0.164, 1.79), PAINT)
		shell.block(Vector3(side * 0.724, 0.838, -0.036), Vector3(0.108, 0.114, 1.72), TRIM)
		shell.block(Vector3(side * 0.66, 0.736, 0.01), Vector3(0.038, 0.034, 0.31), Color("#4b4144"))
		shell.block(Vector3(side * 0.659, 0.795, -0.038), Vector3(0.021, 0.018, 0.087), Color("#777279"))
	shell.block(Vector3(0, 1.388, 0.294), Vector3(1.25, 0.065, 1.39), PAINT)
	shell.block(Vector3(0, 1.357, 0.30), Vector3(1.17, 0.028, 1.32), Color("#383538"))
	shell.block(Vector3(0, 0.379, 0.04), Vector3(1.47, 0.058, 1.96), TRIM)
	shell.beam(Vector3(-0.074, 1.338, -0.365), Vector3(-0.074, 1.272, -0.405),
			Vector2(0.021, 0.021), TRIM)
	shell.put(self, "Cabin", 0.44)
	var mirror := Piece.new()
	mirror.xform = Transform3D(Basis(Vector3.UP, 0.14), Vector3(-0.074, 1.251, -0.404))
	mirror.block(Vector3.ZERO, Vector3(0.198, 0.055, 0.032), Color("#4b4850"))
	mirror.block(Vector3(0, 0.001, 0.016), Vector3(0.181, 0.040, 0.005), Color("#71848e"))
	mirror.block(Vector3(0, 0.021, -0.015), Vector3(0.168, 0.005, 0.004), Color("#6a6064"))
	mirror.put(self, "RearViewMirror", 0.32, 0.25)

	var glass := Piece.new()
	glass.quad(Vector3(-0.717, 0.918, -0.914), Vector3(0.717, 0.918, -0.914),
			Vector3(0.588, 1.36, -0.374), Vector3(-0.588, 1.36, -0.374),
			Models.fin(Color("#7eb4b9")), Vector3.FORWARD)
	var pane := glass.put(self, "Windscreen", 0.19)
	var tint := pane.material_override as StandardMaterial3D
	tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.albedo_color.a = 0.065
	tint.cull_mode = BaseMaterial3D.CULL_DISABLED
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _seat(x: float) -> void:
	var seat := Piece.new()
	var cloth := Color("#38323d")
	var weave := Color("#504551")
	seat.block(Vector3(x, 0.481, 0.159), Vector3(0.433, 0.146, 0.487), cloth)
	seat.block(Vector3(x, 0.522, 0.146), Vector3(0.302, 0.104, 0.425), weave)
	for side: float in [-1.0, 1.0]:
		seat.block(Vector3(x + side * 0.173, 0.533, 0.134), Vector3(0.093, 0.092, 0.458), cloth)
	seat.xform = Transform3D(Basis(Vector3.RIGHT, 0.24), Vector3(x, 0.72, 0.397))
	seat.block(Vector3.ZERO, Vector3(0.41, 0.425, 0.135), cloth)
	seat.block(Vector3(0, 0, -0.067), Vector3(0.29, 0.356, 0.046), weave)
	for y: float in [-0.118, -0.059, 0.0, 0.059, 0.118]:
		seat.beam(Vector3(-0.129, y, -0.091), Vector3(0.129, y, -0.091),
				Vector2(0.004, 0.003), cloth)
	for side: float in [-1.0, 1.0]:
		seat.block(Vector3(side * 0.072, 0.229, 0.003), Vector3(0.013, 0.102, 0.013), Color("#858587"))
	seat.block(Vector3(0, 0.282, 0.003), Vector3(0.238, 0.112, 0.115), cloth)
	seat.put(self, "DriverSeat" if x < 0.0 else "PassengerSeat", 0.88)


func _dashboard() -> void:
	var dash := Piece.new()
	var profile := PackedVector2Array([Vector2(-0.937, 0.785), Vector2(-0.928, 0.898),
			Vector2(-0.821, 0.918), Vector2(-0.689, 0.900), Vector2(-0.593, 0.879),
			Vector2(-0.573, 0.844), Vector2(-0.588, 0.791), Vector2(-0.641, 0.737)])
	var widths := PackedFloat32Array([0.710, 0.713, 0.701, 0.696, 0.682, 0.678, 0.669, 0.641])
	var panels := [TRIM, Color("#464653"), Color("#50505a"), Color("#41414d"),
			Color("#54515a"), Color("#33323c"), Color("#292833"), TRIM]
	var faces: Array = []
	for colour: Color in panels:
		faces.append(Models.fin(colour))
	dash.loft(profile, widths, faces, Models.fin(TRIM))
	dash.block(Vector3(DRIVER_X, 0.886, -0.663), Vector3(0.415, 0.122, 0.204), Color("#393841"))
	dash.beam(Vector3(-0.671, 0.842, -0.570), Vector3(0.671, 0.842, -0.570),
			Vector2(0.006, 0.008), Color("#77717a"))
	dash.block(Vector3(0.376, 0.813, -0.576), Vector3(0.449, 0.102, 0.017), Color("#39353c"))
	dash.block(Vector3(0.376, 0.832, -0.563), Vector3(0.116, 0.009, 0.009), TRIM)
	dash.block(Vector3(0.041, 0.626, -0.363), Vector3(0.231, 0.26, 0.51), Color("#222127"))
	for x: float in [-0.647, 0.008, 0.116, 0.638]:
		dash.block(Vector3(x, 0.864, -0.577), Vector3(0.083, 0.044, 0.019), Color("#14161b"))
		for j in 3:
			dash.block(Vector3(x, 0.853 + j * 0.011, -0.566), Vector3(0.069, 0.0035, 0.006), Color("#535057"))
	dash.put(self, "Dashboard", 0.63)

	var gauges := Piece.new()
	var needles := Piece.new()
	for i in 2:
		var at := Vector3(DRIVER_X + (float(i) - 0.5) * 0.128, 0.891, -0.551)
		gauges.disc(at, 0.055, 0.012, Color("#626573"))
		gauges.disc(at + Vector3.BACK * 0.008, 0.048, 0.009, Color("#151c24"))
		for j in 9:
			var angle := deg_to_rad(-42.0 + float(j) * 33.0)
			var d := Vector3(cos(angle), sin(angle), 0)
			var p := at + Vector3.BACK * 0.015
			needles.beam(p + d * 0.039, p + d * 0.045, Vector2(0.0022, 0.0022), Color("#82c1af"))
		var angle := 2.13 if i == 0 else 1.15
		var tip := Vector3(cos(angle), sin(angle), 0) * 0.037
		needles.beam(at + Vector3.BACK * 0.016, at + Vector3.BACK * 0.016 + tip,
				Vector2(0.003, 0.002), Color("#f67e56"))
	gauges.put(self, "Dials", 0.47)
	needles.put(self, "DialMarks", 0.45, 0.0, true)

	var wheel := Piece.new()
	wheel.xform = Transform3D(Basis(Vector3.RIGHT, WHEEL_RAKE), WHEEL)
	wheel.hoop(Vector3.ZERO, WHEEL_RADII, 0.0075, Color("#302a30"))
	for p: Vector3 in [Vector3(-0.134, 0.024, 0), Vector3(0.134, 0.024, 0), Vector3(0, -0.133, 0)]:
		wheel.beam(Vector3(0, -0.018, -0.009), p, Vector2(0.017, 0.011), Color("#494049"))
	wheel.block(Vector3(0, -0.016, 0), Vector3(0.087, 0.06, 0.041), TRIM)
	wheel.block(Vector3(0, -0.015, 0.023), Vector3(0.031, 0.013, 0.007), Color("#865c56"))
	wheel.put(self, "SteeringWheel", 0.57)
	_watch(wheel.xform)


func _watch(at_wheel: Transform3D) -> void:
	var watch := Piece.new()
	watch.xform = at_wheel * Transform3D(Basis(Vector3.RIGHT, -0.58), Vector3(0.036, 0.136, 0.009))
	watch.hoop(Vector3.ZERO, Vector2(0.012, 0.017), 0.0036, Color("#714237"), 12)
	watch.block(Vector3(0, 0, 0.018), Vector3(0.024, 0.043, 0.007), Color("#684337"))
	watch.disc(Vector3(0, 0, 0.025), 0.0168, 0.009, Color("#ba9b73"))
	watch.disc(Vector3(0, 0, 0.030), 0.0134, 0.005, Color("#302c2b"))
	for a: float in [0.0, PI * 0.5, PI, PI * 1.5]:
		var step := Vector3(cos(a), sin(a), 0)
		watch.beam(Vector3.BACK * 0.033 + step * 0.010, Vector3.BACK * 0.033 + step * 0.012,
				Vector2(0.0015, 0.0015), Color("#e9cb91"))
	watch.beam(Vector3.BACK * 0.034, Vector3(0.006, 0.003, 0.034), Vector2(0.0014, 0.0014), Color("#e9cb91"))
	watch.beam(Vector3.BACK * 0.034, Vector3(0, 0.010, 0.034), Vector2(0.0014, 0.0014), Color("#e9cb91"))
	watch.put(self, "StrappedWatch", 0.31, 0.27)


func _driver() -> void:
	var driver := _group(self, "Driver")
	var body := Piece.new()
	for x: float in [DRIVER_X - 0.09, DRIVER_X + 0.09]:
		body.beam(Vector3(x, 0.61, 0.23), Vector3(x, 0.602, -0.232), Vector2(0.154, 0.135), RIB)
	body.put(driver, "Trousers", 0.88)

	_jacket(driver)
	_head(driver)

	_wheel_grip(driver, -1.0)
	_wheel_arm = _group(driver, "RightOnWheel")
	_wheel_grip(_wheel_arm, 1.0)

	_phone_arm = _group(driver, "RightAtPhone")
	var wrist := Vector3(-0.081, 0.922, -0.513)
	_sleeve(_phone_arm, SHOULDER, Vector3(-0.143, 0.841, -0.157), wrist)
	var tap := PHONE + Basis(Vector3.RIGHT, -0.50) * Vector3(0, -0.044, 0.020)
	_glove(_phone_arm, wrist, Vector3(-0.028, 0.947, -0.577), Vector3.UP, 1.0, 0.68, tap)

	_protective_arm = _group(driver, "RightProtecting")
	wrist = Vector3(0.449, 0.809, -0.070)
	_sleeve(_protective_arm, SHOULDER, Vector3(0.071, 0.872, -0.028), wrist)
	_glove(_protective_arm, wrist, Vector3(0.506, 0.798, -0.058), Vector3.UP, 1.0, 0.65)


func _wheel_grip(parent: Node3D, side: float) -> void:
	var steering := Transform3D(Basis(Vector3.RIGHT, WHEEL_RAKE), WHEEL)
	var rim := steering * Vector3(side * WHEEL_RADII.x * 0.80, WHEEL_RADII.y * 0.60, 0)
	var wrist := steering * Vector3(side * 0.164, 0.058, 0.057)
	var knuckles := rim + Vector3(side * 0.009, 0.016, -0.008)
	var shoulder := Vector3(DRIVER_X + side * 0.171, 1.017, 0.12)
	var elbow := Vector3(DRIVER_X + side * 0.197, 0.797, -0.128)
	_sleeve(parent, shoulder, elbow, wrist)
	_glove(parent, wrist, knuckles, Vector3.UP, side, 1.0)


func _standing() -> void:
	var upper := _group(self, "UpperBody")
	upper.position = Vector3(-DRIVER_X, STANDING_LIFT, -0.146)
	_jacket(upper)
	_head(upper, -0.17)
	set_sunglasses(true)
	var pocket_wrist := Vector3(DRIVER_X + 0.095, 0.726, 0.032)
	_sleeve(upper, SHOULDER, Vector3(DRIVER_X + 0.208, 0.785, 0.139), pocket_wrist)
	_glove(upper, pocket_wrist, Vector3(DRIVER_X + 0.068, 0.674, 0.076), Vector3.FORWARD, 1.0, 0.7)
	var hanging_wrist := Vector3(DRIVER_X - 0.188, 0.485, 0.088)
	_sleeve(upper, Vector3(DRIVER_X - 0.166, 1.015, 0.124),
			Vector3(DRIVER_X - 0.211, 0.741, 0.135), hanging_wrist)
	_glove(upper, hanging_wrist, hanging_wrist + Vector3(0.009, -0.052, -0.008),
			Vector3.LEFT, -1.0, 0.65)

	var trousers := Piece.new()
	var shoes := Piece.new()
	var sole := Color("#1b181e")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.081, 1.112, 0.016)
		var knee := Vector3(side * 0.097, 0.568, -0.012 + side * 0.021)
		var ankle := Vector3(side * 0.118, 0.103, 0.006 + side * 0.053)
		trousers.tube([hip, hip.lerp(knee, 0.24), knee, knee.lerp(ankle, 0.57), ankle],
				[Vector2(0.099, 0.097), Vector2(0.098, 0.091), Vector2(0.072, 0.069),
				Vector2(0.062, 0.061), Vector2(0.051, 0.051)], Vector3.FORWARD, Color("#222128"), 10)
		shoes.xform = Transform3D(Basis(Vector3.UP, -side * 0.12), Vector3(ankle.x, 0, ankle.z))
		shoes.tube([Vector3(0, 0, -0.052), Vector3(0, 0.027, -0.052)],
				[Vector2(0.063, 0.139), Vector2(0.064, 0.140)], Vector3.FORWARD, sole, 12)
		shoes.tube([Vector3(0, 0.025, -0.052), Vector3(0, 0.053, -0.055), Vector3(0, 0.104, -0.004),
				Vector3(0, 0.128, 0.016)], [Vector2(0.063, 0.137), Vector2(0.060, 0.129),
				Vector2(0.052, 0.078), Vector2(0.046, 0.054)], Vector3.FORWARD, Color("#312831"), 12)
	trousers.put(self, "BlackTrousers", 0.81)
	shoes.put(self, "LeatherShoes", 0.48)


func _jacket(parent: Node3D) -> void:
	var jacket := Piece.new()
	# The broad front and back panels also locate the quilting and embroidered boar.
	jacket.stack([
		[Vector3(DRIVER_X, 0.598, 0.155), Vector2(0.121, 0.093)],
		[Vector3(DRIVER_X, 0.678, 0.155), Vector2(0.155, 0.116)],
		[Vector3(DRIVER_X, 0.934, 0.146), Vector2(0.175, 0.121)],
		[Vector3(DRIVER_X, 1.019, 0.128), Vector2(0.171, 0.112)],
		[Vector3(DRIVER_X, 1.069, 0.102), Vector2(0.069, 0.059)],
	], SATIN)
	_satin(jacket, parent, "SatinJacket")
	var ribs := Piece.new()
	_ribbing(ribs, Vector3(DRIVER_X, 1.058, 0.108), Vector3(DRIVER_X, 1.087, 0.100),
			Vector2(0.099, 0.078), Vector2(0.058, 0.052), Vector3.BACK)
	ribs.put(parent, "RibbedCollar", 0.79)
	_jacket_stitching(parent)


func _head(parent: Node3D, pitch := 0.0) -> void:
	var head := _group(parent, "Head")
	head.position = Vector3(DRIVER_X, HEAD_PIVOT, 0.088)
	head.rotation.x = pitch
	var face := Piece.new()
	face.xform.origin.y = -HEAD_PIVOT
	var skull := [
		Vector3(1.094, 0.031, 0.035), Vector3(1.108, 0.052, 0.055),
		Vector3(1.135, 0.066, 0.070), Vector3(1.162, 0.077, 0.081),
		Vector3(1.192, 0.077, 0.081), Vector3(1.221, 0.075, 0.077),
		Vector3(1.249, 0.070, 0.071), Vector3(1.271, 0.054, 0.056),
		Vector3(1.286, 0.027, 0.034),
	]
	face.tube([Vector3(0, 1.038, 0.009), Vector3(0, 1.082, 0.013), Vector3(0, 1.132, 0.013)],
			[Vector2(0.047, 0.047), Vector2(0.045, 0.043), Vector2(0.052, 0.049)], Vector3.FORWARD, SKIN, 12)
	var sections: Array[PackedVector3Array] = []
	for station: Vector3 in skull:
		var ring := PackedVector3Array()
		for i in 24:
			var a := TAU * float(i) / 24.0
			ring.append(_skull_point(station, a))
		sections.append(ring)
	for i in sections.size() - 1:
		face.join(sections[i], sections[i + 1], [SKIN])
	face.cap(sections[0], Vector3.DOWN, SKIN)
	face.cap(sections[-1], Vector3.UP, SKIN)

	var frames := Piece.new()
	frames.xform = face.xform
	for side: float in [-1.0, 1.0]:
		var ear := Vector3(side * 0.074, 1.169, 0.005)
		face.tube([ear - Vector3.UP * 0.019, ear + Vector3(side * 0.006, -0.009, 0),
				ear + Vector3(side * 0.006, 0.010, 0.003), ear + Vector3.UP * 0.022],
				[Vector2(0.007, 0.008), Vector2(0.012, 0.015), Vector2(0.011, 0.016),
				Vector2(0.006, 0.010)], Vector3.BACK, Color("#be856d"))
		face.tri(ear + Vector3(side * 0.016, -0.006, -0.005),
				ear + Vector3(side * 0.016, 0.011, 0.005), ear + Vector3(side * 0.018, 0.009, -0.006),
				Models.fin(Color("#926455")), Vector3(side, 0, -0.2))
		_eye(face, frames, side)
	# Bridge, tip and alae use the same cheek contour as the skull.
	var bridge := Vector3(0, 1.197, -0.079)
	var tip := Vector3(0.001, 1.162, -0.108)
	var base := Vector3(0.001, 1.154, -0.093)
	for side: float in [-1.0, 1.0]:
		var upper := Vector3(side * 0.009, 1.183, -0.081)
		var wing := Vector3(side * 0.016, 1.158, -0.079)
		face.quad(bridge, upper, wing, tip, Models.fin(SKIN), Vector3(side, 0, -1))
		face.tri(tip, wing, base, Models.fin(Color("#a46b5b")), Vector3.DOWN)
	var mouth := Color("#8c564d")
	face.tube([Vector3(-0.021, 1.134, -0.063), Vector3(-0.007, 1.136, -0.069),
			Vector3(0.008, 1.135, -0.071), Vector3(0.023, 1.138, -0.065)],
			[Vector2(0.0012, 0.0013), Vector2(0.0015, 0.0016), Vector2(0.0015, 0.0016),
			Vector2(0.001, 0.001)], Vector3.UP, mouth, 6)
	face.put(head, "Face", 0.71)
	frames.beam(Vector3(-0.012, 1.189, -0.089), Vector3(0.012, 1.189, -0.089),
			Vector2(0.0029, 0.0026), Color("#24232a"))
	_glasses = frames.put(head, "Sunglasses", 0.28, 0.12)
	_hair(head, skull)

	var pick := Piece.new()
	pick.xform = face.xform
	pick.tube([Vector3(0.020, 1.136, -0.067), Vector3(0.028, 1.136, -0.081),
			Vector3(0.066, 1.129, -0.134), Vector3(0.072, 1.127, -0.143)],
			[Vector2(0.0014, 0.0014), Vector2(0.0020, 0.0020), Vector2(0.0017, 0.0017),
			Vector2(0.0004, 0.0004)], Vector3.UP, Color("#e6c498"), 6)
	pick.put(head, "Toothpick", 0.56)


static func _skull_point(station: Vector3, angle: float) -> Vector3:
	var x := sin(angle)
	var front := cos(angle)
	var z := -station.z * front
	# The eye plane is a little flatter than the temples and the back of the head.
	z -= 0.008 * maxf(front, 0.0) * x * x
	return Vector3(station.y * x, station.x, z)


func _eye(face: Piece, frames: Piece, side: float) -> void:
	var inner := Vector3(side * 0.018, 1.188, -0.083)
	var outer := Vector3(side * 0.049, 1.191, -0.069)
	var mid := inner.lerp(outer, 0.47) + Vector3.FORWARD * 0.004
	face.quad(inner, mid + Vector3.UP * 0.006, outer, mid + Vector3.DOWN * 0.004,
			Models.fin(Color("#704c44")), Vector3.FORWARD)
	face.quad(inner + Vector3(side * 0.003, 0, -0.001), mid + Vector3(0, 0.0033, -0.001),
			outer + Vector3(-side * 0.003, 0, -0.001), mid + Vector3(0, -0.0025, -0.001),
			Models.fin(Color("#d6c8ad")), Vector3.FORWARD)
	face.disc(mid + Vector3(0, 0.0003, -0.0025), 0.0036, 0.0015, Color("#443d34"), 8)
	face.tube([inner + Vector3(0, 0.009, 0), mid + Vector3(0, 0.011, 0.001),
			outer + Vector3(side * 0.005, 0.007, 0.001)],
			[Vector2(0.002, 0.002), Vector2(0.0035, 0.002), Vector2(0.001, 0.001)],
			Vector3.UP, Color("#5b4032"), 6)

	var lens := PackedVector3Array([Vector3(side * 0.010, 1.194, -0.089),
			Vector3(side * 0.021, 1.197, -0.091), Vector3(side * 0.059, 1.196, -0.079),
			Vector3(side * 0.062, 1.188, -0.076), Vector3(side * 0.052, 1.181, -0.081),
			Vector3(side * 0.022, 1.180, -0.092), Vector3(side * 0.013, 1.184, -0.092)])
	frames.cap(lens, Vector3.FORWARD, Color("#222831"))
	for i in lens.size():
		frames.beam(lens[i], lens[(i + 1) % lens.size()], Vector2(0.0022, 0.0022), Color("#39323a"))
	frames.tube([lens[2], Vector3(side * 0.075, 1.192, -0.037), Vector3(side * 0.084, 1.189, 0.006),
			Vector3(side * 0.082, 1.178, 0.017)],
			[Vector2(0.002, 0.002), Vector2(0.002, 0.0025), Vector2(0.002, 0.002),
			Vector2(0.001, 0.001)], Vector3.UP, Color("#28242b"), 6)


func _hair(parent: Node3D, skull: Array) -> void:
	var hair := Piece.new()
	hair.xform.origin.y = -HEAD_PIVOT
	var layers: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(),
			PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for i in 24:
		var a := TAU * float(i) / 24.0
		var front := cos(a)
		var edge := 1.190 + 0.047 * front + 0.008 * sin(2.0 * a - 0.7) * maxf(front, 0)
		var base: Vector3 = skull[0]
		for j in skull.size() - 1:
			var low: Vector3 = skull[j]
			var high: Vector3 = skull[j + 1]
			if edge >= low.x and edge <= high.x:
				base = low.lerp(high, inverse_lerp(low.x, high.x, edge))
				break
		base.y += 0.0038
		base.z += 0.0041
		layers[0].append(_skull_point(base, a))
		var lift := 0.008 * sin(a + 0.45) + 0.004 * cos(3.0 * a)
		layers[1].append(Vector3(0.078 * sin(a + 0.06), lerpf(edge, 1.263 + lift, 0.62),
				-0.083 * cos(a + 0.06) + 0.004))
		layers[2].append(Vector3(0.070 * sin(a + 0.17) + 0.004, 1.269 + lift,
				-0.073 * cos(a + 0.17) + 0.003))
		layers[3].append(Vector3(0.048 * sin(a + 0.36) + 0.014, 1.298 + lift * 0.76,
				-0.053 * cos(a + 0.36) + 0.010))
		layers[4].append(Vector3(0.017 * sin(a + 0.53) + 0.020, 1.307 + lift * 0.25,
				-0.018 * cos(a + 0.53) + 0.020))
	var palette: Array[Color] = []
	for i in 24:
		palette.append(Color("#624934").lerp(Color("#946f4c"),
				0.31 + 0.16 * sin(float(i) * 1.7) + 0.16 * cos(TAU * float(i) / 24.0)))
	palette[21] = Color("#463126")
	for i in layers.size() - 1:
		hair.join(layers[i], layers[i + 1], palette)
	hair.cap(layers[-1], Vector3.UP, Color("#77573c"))
	# Narrow raised locks follow the same sweep as the curved crown.
	for strand: int in [0, 2, 4, 19, 22, 23]:
		var points: Array[Vector3] = []
		for i in range(1, layers.size()):
			var layer := layers[i]
			var p := layer[strand].lerp(layer[(strand + 1) % 24], 0.28)
			var lift := Vector3(p.x, maxf(p.y - 1.239, 0.0), p.z - 0.006).normalized()
			points.append(p + lift * 0.0016)
		hair.tube(points, [Vector2(0.0007, 0.0007), Vector2(0.0017, 0.0009),
				Vector2(0.0013, 0.0008), Vector2(0.0005, 0.0005)], Vector3.UP, Color("#95704e"), 6)
	hair.put(parent, "SweptDarkBlondHair", 0.69)


func _sleeve(parent: Node3D, shoulder: Vector3, elbow: Vector3, wrist: Vector3) -> void:
	var sleeve := Piece.new()
	var upper := (elbow - shoulder).normalized()
	var fore := (wrist - elbow).normalized()
	var cuff_start := wrist - fore * 0.032
	var ref := Vector3.BACK if absf(upper.y) > 0.86 else Vector3.UP
	var stations := [shoulder - upper * 0.034, shoulder.lerp(elbow, 0.23),
			elbow - upper * 0.032, elbow + fore * 0.021, elbow.lerp(cuff_start, 0.63), cuff_start]
	var radii := [Vector2(0.050, 0.050), Vector2(0.067, 0.066), Vector2(0.053, 0.052),
			Vector2(0.051, 0.050), Vector2(0.043, 0.044), Vector2(0.032, 0.032)]
	var rings := sleeve.tube(stations, radii, ref, SATIN, 12)
	var seam := Color("#b59c7c")
	for row in range(1, rings.size() - 2):
		var a := rings[row]
		var b := rings[row + 1]
		for j in range(0, a.size(), 2):
			var mid: Vector3 = a[j].lerp(b[(j + 1) % a.size()], 0.50) + (a[j] - stations[row]).normalized() * 0.002
			sleeve.beam(a[j], mid, Vector2(0.002, 0.002), seam)
			sleeve.beam(mid, b[(j + 2) % a.size()], Vector2(0.002, 0.002), seam)
	_satin(sleeve, parent, "QuiltedSleeve")
	var cuff := Piece.new()
	_ribbing(cuff, cuff_start, wrist, Vector2(0.034, 0.034), Vector2(0.029, 0.028), ref)
	cuff.put(parent, "RibbedCuff", 0.81)


static func _ribbing(piece: Piece, a: Vector3, b: Vector3, ra: Vector2, rb: Vector2, ref: Vector3) -> void:
	var axis := (b - a).normalized()
	var basis := Piece.section_basis(axis, ref)
	var first := PackedVector3Array()
	var last := PackedVector3Array()
	for i in 48:
		var angle := TAU * float(i) / 48.0
		var tooth := 1.0 if i % 2 == 0 else 0.95
		var radial := Vector2(cos(angle), sin(angle)) * tooth
		first.append(a + basis * Vector3(radial.x * ra.x, radial.y * ra.y, 0))
		last.append(b + basis * Vector3(radial.x * rb.x, radial.y * rb.y, 0))
	piece.join(first, last, [Color("#3b343c"), RIB])
	piece.cap(first, -axis, RIB)
	piece.cap(last, axis, RIB)


static func _satin(piece: Piece, parent: Node3D, label: String) -> void:
	var cloth := piece.put(parent, label, 0.35, 0.08)
	var material := cloth.material_override as StandardMaterial3D
	material.clearcoat_enabled = true
	material.clearcoat = 0.33
	material.clearcoat_roughness = 0.31


func _glove(parent: Node3D, wrist: Vector3, knuckles: Vector3, dorsal: Vector3,
		thumb_side: float, curl: float, tap := Vector3.INF) -> void:
	var glove := Piece.new()
	var reach := (knuckles - wrist).normalized()
	glove.xform = Transform3D(Piece.section_basis(reach, dorsal), wrist)
	var length := wrist.distance_to(knuckles)
	var palm := PackedVector2Array([Vector2(-1, 0.52), Vector2(-0.50, 0.91), Vector2(0, 1),
			Vector2(0.50, 0.91), Vector2(1, 0.52), Vector2(1, -0.23), Vector2(0.66, -0.83),
			Vector2(0, -1), Vector2(-0.66, -0.83), Vector2(-1, -0.23)])
	var rings: Array[PackedVector3Array] = []
	for section: Vector3 in [Vector3(0.022, 0.014, -0.004), Vector3(0.026, 0.017, length * 0.36),
			Vector3(0.027, 0.016, length * 0.66), Vector3(0.026, 0.0115, length)]:
		var ring := PackedVector3Array()
		for pt in palm:
			ring.append(Vector3(pt.x * section.x, pt.y * section.y, section.z))
		rings.append(ring)
	for i in 2:
		glove.join(rings[i], rings[i + 1], [LEATHER])
	glove.cap(rings[0], Vector3.FORWARD, LEATHER)
	glove.cap(rings[-1], Vector3.BACK, LEATHER)
	var a := rings[2]
	var b := rings[3]
	for i in a.size():
		var j := (i + 1) % a.size()
		if i < 4:
			_knuckle_hole(glove, a[i], a[j], b[j], b[i])
		else:
			glove.quad(a[i], a[j], b[j], b[i], Models.fin(LEATHER), a[i] + a[j] - Vector3.BACK * 2.0 * a[i].z)

	for i in 4:
		# Finger indices run from the index to the little finger on either hand.
		var x := thumb_side * (1.5 - float(i)) * 0.0127
		var root := Vector3(x, -0.001, length - 0.007 - 0.0018 * absf(float(i) - 1.0))
		var joint := root + Vector3(x * 0.04, 0.0005, 0.020 - 0.0014 * i)
		var bend := joint + Vector3(x * 0.04, -0.010 * curl, 0.012 - 0.0015 * i)
		var tip := bend + Vector3(0, -0.015 * curl, 0.010 - 0.028 * curl)
		if i == 0 and tap != Vector3.INF:
			tip = glove.xform.affine_inverse() * tap
			joint = root.lerp(tip, 0.45) + Vector3.UP * 0.003
			bend = root.lerp(tip, 0.79) + Vector3.UP * 0.001
		glove.tube([root, joint, bend, tip], [Vector2(0.0070, 0.0071), Vector2(0.0069, 0.0068),
				Vector2(0.0060, 0.0059), Vector2(0.0044, 0.0046)], Vector3.UP, LEATHER)
	var thumb := Vector3(thumb_side, 0, 0)
	glove.tube([thumb * 0.017 + Vector3(0, -0.008, length * 0.30),
			thumb * 0.033 + Vector3(0, -0.011, length * 0.58),
			thumb * 0.033 + Vector3(0, -0.016, length * 0.87),
			thumb * 0.024 + Vector3(0, -0.019, length + 0.002)],
			[Vector2(0.010, 0.010), Vector2(0.009, 0.009), Vector2(0.0075, 0.0075),
			Vector2(0.0056, 0.0056)], Vector3.UP, Color("#794b3a"))
	glove.tube([Vector3(0, 0, -0.004), Vector3(0, 0, 0.003), Vector3(0, 0, 0.013)],
			[Vector2(0.024, 0.015), Vector2(0.025, 0.016), Vector2(0.0267, 0.0175)],
			Vector3.UP, Color("#503129"), 12)
	var strap := Color("#9a614b")
	glove.beam(Vector3(-0.018, 0.012, 0.008), Vector3(-0.009, 0.017, 0.009), Vector2(0.009, 0.003), strap)
	glove.beam(Vector3(-0.009, 0.017, 0.009), Vector3(0.010, 0.018, 0.010), Vector2(0.009, 0.003), strap)
	glove.beam(Vector3(0.009, 0.019, 0.010), Vector3(0.009, 0.021, 0.010),
			Vector2(0.0055, 0.0055), Color("#b49a77"))
	glove.put(parent, "DrivingGlove", 0.45, 0.05)


## Cut a small opening out of one dorsal panel, with a recessed skin-coloured floor.
static func _knuckle_hole(glove: Piece, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var border := PackedVector3Array([a, a.lerp(b, 0.5), b, b.lerp(c, 0.5), c, c.lerp(d, 0.5), d, d.lerp(a, 0.5)])
	var inside := PackedVector3Array()
	for i in border.size():
		var angle := (float(i) - 3.0) * TAU / 8.0
		var u := 0.5 + cos(angle) * 0.31
		var v := 0.54 + sin(angle) * 0.29
		inside.append(a.lerp(b, u).lerp(d.lerp(c, u), v))
	var floor := PackedVector3Array()
	for pt in inside:
		floor.append(pt + Vector3.DOWN * 0.003)
	for i in border.size():
		var j := (i + 1) % border.size()
		glove.quad(border[i], border[j], inside[j], inside[i], Models.fin(LEATHER), Vector3.UP)
		glove.quad(inside[i], inside[j], floor[j], floor[i], Models.fin(Color("#38231e")),
				(floor[i] + floor[j]) * -0.5 + (floor[1] + floor[5]) * 0.5)
		glove.beam(inside[i], inside[j], Vector2(0.0012, 0.0012), Color("#93604b"))
	glove.cap(floor, Vector3.UP, Color("#a66d56"))


func _jacket_stitching(parent: Node3D) -> void:
	var stitch := Piece.new()
	var seam := Color("#a9957c")
	# Quilt diamonds across the face of the jacket. The zipper breaks the two panels.
	for row in 5:
		var y := 0.705 + float(row) * 0.055
		for side: float in [-1.0, 1.0]:
			var x := DRIVER_X + side * 0.071
			var mid := Vector2(x, y)
			var corners := [mid + Vector2(-0.052, 0), mid + Vector2(0, 0.027),
					mid + Vector2(0.052, 0), mid + Vector2(0, -0.027)]
			for i in 4:
				stitch.beam(_front_point(corners[i]), _front_point(corners[(i + 1) % 4]),
						Vector2(0.0027, 0.0027), seam)
	stitch.beam(Vector3(DRIVER_X, 0.685, 0.035), Vector3(DRIVER_X, 0.934, 0.022),
			Vector2(0.0045, 0.0045), Color("#797064"))
	stitch.beam(Vector3(DRIVER_X, 0.934, 0.022), Vector3(DRIVER_X, 1.035, 0.014),
			Vector2(0.0045, 0.0045), Color("#797064"))
	stitch.block(Vector3(DRIVER_X, 1.007, 0.011), Vector3(0.012, 0.024, 0.006), Color("#998367"))
	for side: float in [-1.0, 1.0]:
		var low := _front_point(Vector2(DRIVER_X + side * 0.064, 0.687))
		var high := _front_point(Vector2(DRIVER_X + side * 0.121, 0.762))
		stitch.beam(low, high, Vector2(0.009, 0.004), Color("#8d7864"))
		stitch.beam(low + Vector3.DOWN * 0.006, high + Vector3.DOWN * 0.006,
				Vector2(0.004, 0.004), Color("#c4ae91"))
	for x: float in [-0.10, -0.05, 0.0, 0.05, 0.10]:
		for y: float in [0.773, 0.829, 0.885, 0.941, 0.991]:
			var first := _back_point(Vector2(x - 0.024, y - 0.023), 0.003)
			var mid := _back_point(Vector2(x, y), 0.003)
			var last := _back_point(Vector2(x + 0.024, y - 0.023), 0.003)
			stitch.beam(first, mid, Vector2(0.0021, 0.0021), seam)
			stitch.beam(mid, last, Vector2(0.0021, 0.0021), seam)
	stitch.put(parent, "JacketQuilting", 0.58)
	_boar(parent)


func _boar(parent: Node3D) -> void:
	var badge := Piece.new()
	# Side profile in thread: raised mane, low snout, tusk, two cloven hooves and curled tail.
	var silhouette := PackedVector2Array([
		Vector2(-0.110, 0.927), Vector2(-0.087, 0.943), Vector2(-0.061, 0.968),
		Vector2(-0.039, 0.966), Vector2(-0.019, 0.984), Vector2(-0.011, 0.973),
		Vector2(0.009, 0.993), Vector2(0.017, 0.977), Vector2(0.035, 0.990),
		Vector2(0.049, 0.967), Vector2(0.067, 0.989), Vector2(0.069, 0.962),
		Vector2(0.091, 0.941), Vector2(0.118, 0.927), Vector2(0.114, 0.905),
		Vector2(0.080, 0.901), Vector2(0.055, 0.907), Vector2(0.046, 0.893),
		Vector2(0.053, 0.867), Vector2(0.026, 0.867), Vector2(0.022, 0.896),
		Vector2(-0.044, 0.895), Vector2(-0.056, 0.867), Vector2(-0.085, 0.867),
		Vector2(-0.072, 0.892), Vector2(-0.100, 0.899),
	])
	var triangles := Geometry2D.triangulate_polygon(silhouette)
	var gold := Color("#bc8737")
	var highlight := Color("#f3c46f")
	# Triangulate across the break in the padded back so the stitches sit on the cloth.
	for i in range(0, triangles.size(), 3):
		var tri := PackedVector2Array([silhouette[triangles[i]], silhouette[triangles[i + 1]],
				silhouette[triangles[i + 2]]])
		for y: Vector2 in [Vector2(0.85, 0.934), Vector2(0.934, 1.00)]:
			var band := PackedVector2Array([Vector2(-0.13, y.x), Vector2(0.13, y.x),
					Vector2(0.13, y.y), Vector2(-0.13, y.y)])
			for poly: PackedVector2Array in Geometry2D.intersect_polygons(tri, band):
				for j in range(1, poly.size() - 1):
					badge.tri(_back_point(poly[0], 0.005), _back_point(poly[j], 0.005),
							_back_point(poly[j + 1], 0.005), Models.fin(gold), Vector3.BACK)
	for i in silhouette.size():
		_thread(badge, silhouette[i], silhouette[(i + 1) % silhouette.size()], highlight, 0.0022)
	for i in 16:
		var x := -0.081 + float(i) * 0.008
		var y := 0.918 + 0.010 * sin(float(i) * 0.28)
		_thread(badge, Vector2(x, y), Vector2(x + 0.006, y + 0.016), highlight, 0.0018)
	_thread(badge, Vector2(-0.104, 0.926), Vector2(-0.126, 0.938), gold, 0.0033)
	_thread(badge, Vector2(-0.126, 0.938), Vector2(-0.120, 0.950), highlight, 0.0026)
	_thread(badge, Vector2(-0.120, 0.950), Vector2(-0.112, 0.947), gold, 0.0026)
	_thread(badge, Vector2(0.080, 0.904), Vector2(0.097, 0.908), Color("#fff0bd"), 0.0044)
	_thread(badge, Vector2(0.097, 0.908), Vector2(0.102, 0.917), Color("#fff0bd"), 0.0030)
	_thread(badge, Vector2(0.063, 0.945), Vector2(0.072, 0.943), Color("#694624"), 0.0037)
	badge.put(parent, "GoldenBoarEmbroidery", 0.41, 0.17)


static func _back_point(p: Vector2, lift: float) -> Vector3:
	var z := lerpf(0.271, 0.267, (p.y - 0.678) / (0.934 - 0.678))
	if p.y > 0.934:
		z = lerpf(0.267, 0.240, (p.y - 0.934) / (1.019 - 0.934))
	# At the tail the stitches turn around the left bevel of the jacket.
	var width := lerpf(0.155, 0.175, clampf((p.y - 0.678) / (0.934 - 0.678), 0.0, 1.0))
	z -= maxf(absf(p.x) - width * 0.72, 0.0) * 0.65
	return Vector3(DRIVER_X + p.x, p.y, z + lift)


static func _front_point(p: Vector2) -> Vector3:
	var z := lerpf(0.039, 0.025, (p.y - 0.678) / (0.934 - 0.678))
	if p.y > 0.934:
		z = lerpf(0.025, 0.016, (p.y - 0.934) / (1.019 - 0.934))
	return Vector3(p.x, p.y, z - 0.002)


static func _thread(piece: Piece, a: Vector2, b: Vector2, colour: Color, width: float) -> void:
	var size := Vector2(width, width)
	if (a.y - 0.934) * (b.y - 0.934) < 0.0:
		var x := lerpf(a.x, b.x, (0.934 - a.y) / (b.y - a.y))
		var mid := _back_point(Vector2(x, 0.934), 0.009)
		piece.beam(_back_point(a, 0.009), mid, size, colour)
		piece.beam(mid, _back_point(b, 0.009), size, colour)
		return
	piece.beam(_back_point(a, 0.009), _back_point(b, 0.009), size, colour)


func _build_phone() -> void:
	_phone.position = PHONE
	_phone.rotation.x = -0.50
	var frame := Piece.new()
	frame.block(Vector3.ZERO, Vector3(0.115, 0.184, 0.018), Color("#161a24"))
	frame.block(Vector3(0, -0.090, -0.017), Vector3(0.088, 0.027, 0.041), TRIM)
	frame.block(Vector3(0, 0.082, 0.010), Vector3(0.026, 0.003, 0.003), Color("#5c6268"))
	frame.put(_phone, "Handset", 0.33)
	var screen := Piece.new()
	screen.box(Vector3(0, 0.000, 0.010), Vector3(0.098, 0.151, 0.004), Models.fin(Color("#183139")))
	screen.box(Vector3(0, 0.047, 0.013), Vector3(0.078, 0.001, 0.001), Models.fin(Color("#42737b")))
	_screen_text(screen, "KEBABULO", 0.035, 0.00172, Color("#d8ffed"))
	_screen_text(screen, "02:00", 0.009, 0.0031, Color("#a1e9d7"))
	screen.disc(Vector3(0, -0.044, 0.013), 0.014, 0.002, Color("#478475"), 12)
	screen.beam(Vector3(-0.006, -0.044, 0.015), Vector3(-0.002, -0.048, 0.015),
			Vector2(0.0028, 0.0028), Color("#cdf7e5"))
	screen.beam(Vector3(-0.002, -0.048, 0.015), Vector3(0.007, -0.040, 0.015),
			Vector2(0.0028, 0.0028), Color("#cdf7e5"))
	screen.put(_phone, "CallScreen", 1.0, 0.0, true)


static func _screen_text(screen: Piece, line: String, top: float, px: float, colour: Color) -> void:
	var left := -float(PixelFont.width(line)) * px * 0.5
	PixelFont.each_pixel(line, 0, func(x: int, y: int) -> void:
		var p := Vector3(left + (float(x) + 0.5) * px, top - (float(y) + 0.5) * px, 0.014)
		var u := Vector3.RIGHT * px * 0.5
		var v := Vector3.UP * px * 0.5
		screen.quad(p - u - v, p + u - v, p + u + v, p - u + v, Models.fin(colour), Vector3.BACK)
	)


func _build_kebab() -> void:
	var at := Vector3(PASSENGER_X, 0.573, 0.093)
	var foil := Piece.new()
	var foot := _wrap_ring(at, 0.0, 0.042, 0.0)
	var belly := _wrap_ring(at, 0.085, 0.063, 0.007)
	var fold := _wrap_ring(at, 0.158, 0.073, 0.009)
	var lip := _wrap_ring(at, 0.201, 0.080, 0.027)
	var silver := [Color("#a5a5a6"), Color("#dad9d6"), Color("#737a83"), Color("#bfc5c8")]
	foil.join(foot, belly, silver)
	foil.join(belly, fold, [silver[2], silver[0], silver[3], silver[1]])
	foil.join(fold, lip, silver)
	foil.cap(foot, Vector3.DOWN, silver[2])
	for i in lip.size():
		var next := (i + 1) % lip.size()
		var inside := lip[i].lerp(at + Vector3.UP * 0.185, 0.19)
		foil.tri(lip[i], lip[next], inside, Models.fin(silver[i % silver.size()]), Vector3.UP)
	foil.put(_kebab, "CrinkledFoil", 0.30, 0.54)

	var bread := Piece.new()
	var base := _wrap_ring(at, 0.161, 0.064, 0.004)
	var middle := _wrap_ring(at, 0.211, 0.071, 0.011)
	var edge := _wrap_ring(at, 0.264, 0.076, 0.017)
	var inside := _wrap_ring(at, 0.251, 0.063, 0.013)
	bread.join(base, middle, [Color("#bd8654")])
	bread.join(middle, edge, [Color("#dbab6f"), Color("#cb9457"), Color("#dfb27d"), Color("#ad7244")])
	for i in edge.size():
		var next := (i + 1) % edge.size()
		bread.quad(edge[i], edge[next], inside[next], inside[i], Models.fin(Color("#e2bc84")), Vector3.UP)
	bread.cap(inside, Vector3.UP, Color("#755039"))
	bread.put(_kebab, "GrilledFlatbread", 0.86)

	var filling := Piece.new()
	var ingredients := [Color("#89a344"), Color("#648b52"), Color("#a3573c"), Color("#c08c6c"),
			Color("#cf5440"), Color("#e6cfa3"), Color("#7d4561")]
	for i in 35:
		var a := float(i) * 2.39996
		var r := 0.054 * sqrt(float(i) / 34.0)
		var p := at + Vector3(cos(a) * r, 0.262 + sin(a * 2.3) * 0.014 + (0.054 - r) * 0.45, sin(a) * r)
		var dir := Vector3(cos(a), 0.3 * sin(a * 1.9) + 0.20, sin(a))
		var colour: Color = ingredients[i % ingredients.size()]
		filling.beam(p - dir * 0.011, p + dir * (0.009 + 0.006 * sin(a * 2.1)),
				Vector2(0.013 + 0.004 * cos(a), 0.009 + 0.003 * sin(a)), colour)
	filling.put(_kebab, "KebabFilling", 0.80)

	var belt := Piece.new()
	var path := PackedVector3Array([Vector3(0.714, 1.164, 0.581), Vector3(0.507, 0.830, 0.043),
			Vector3(0.447, 0.777, 0.017), Vector3(0.357, 0.709, 0.012),
			Vector3(0.303, 0.678, 0.037), Vector3(0.134, 0.579, 0.173)])
	var width := Vector3(0.027, -0.027, 0)
	for i in path.size() - 1:
		var a := path[i]
		var b := path[i + 1]
		belt.quad(a - width * 0.5, a + width * 0.5, b + width * 0.5, b - width * 0.5,
				Models.fin(Color("#28262f")), Vector3.FORWARD)
		for side: float in [-1.0, 1.0]:
			var edge_offset := side * width * 0.43 + Vector3.FORWARD * 0.0015
			belt.beam(a + edge_offset, b + edge_offset, Vector2(0.0024, 0.0024), Color("#6b616b"))
	belt.beam(path[-1], path[-2].lerp(path[-1], 0.81), Vector2(0.042, 0.012), Color("#929095"))
	belt.block(Vector3(0.121, 0.561, 0.196), Vector3(0.053, 0.079, 0.057), TRIM)
	belt.block(Vector3(0.121, 0.601, 0.196), Vector3(0.035, 0.009, 0.036), Color("#b94443"))
	var strap := belt.put(_kebab, "DiagonalSeatBelt", 0.86)
	(strap.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED


static func _wrap_ring(at: Vector3, h: float, r: float, crease: float) -> PackedVector3Array:
	var points := PackedVector3Array()
	for i in 12:
		var a := float(i) * TAU / 12.0
		var radius := r * (1.0 + 0.067 * sin(float(i) * 2.45 + h * 21.0))
		points.append(at + Vector3(radius * cos(a), h + crease * cos(float(i) * 2.3), radius * sin(a)))
	return points


func _night_city() -> void:
	_city = _group(self, "NightCity")
	var buildings := Piece.new()
	var windows := Piece.new()
	var poles := Piece.new()
	var window_colours := [Color("#d29b72"), Color("#a5b4a8"), Color("#7bafb6"),
			Color("#775b63"), Color("#dda584")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 219
	for side: float in [-1.0, 1.0]:
		for i in range(-8, 9):
			var z := float(i) * 7.5 + side * 1.8
			var edge := side * rng.randf_range(5.7, 8.3)
			var width := rng.randf_range(4.5, 6.6)
			var floors := rng.randi_range(4, 9)
			var height := float(floors) * 0.94 + 0.4
			var facade := Color("#25313e").lerp(Color("#443345"), rng.randf())
			buildings.block(Vector3(edge + side * 2.4, height * 0.5 - 0.42, z),
					Vector3(4.80, height, width), facade)
			buildings.block(Vector3(edge + side * 2.4, height - 0.43, z),
					Vector3(4.99, 0.15, width + 0.14), facade.darkened(0.25))
			for row in floors:
				var y := 0.43 + float(row) * 0.94
				for col in 6:
					var p := Vector3(edge - side * 0.008, y, z + (float(col) - 2.5) * width * 0.14)
					var pane: Color = window_colours[rng.randi_range(0, window_colours.size() - 1)]
					if rng.randf() > 0.57:
						pane = facade.darkened(0.33)
					_window(windows, p, Vector3.BACK * 0.24, Vector3(-side, 0, 0), pane)
				for end: float in [-1.0, 1.0]:
					for col in 4:
						var p := Vector3(edge + side * (0.64 + float(col) * 0.87), y, z + end * (width * 0.5 + 0.008))
						var pane: Color = window_colours[rng.randi_range(0, window_colours.size() - 1)]
						if rng.randf() > 0.53:
							pane = facade.darkened(0.33)
						_window(windows, p, Vector3.RIGHT * 0.24, Vector3.BACK * end, pane)

	var glow := Gradient.new()
	glow.offsets = PackedFloat32Array([0.0, 0.16, 0.38, 0.59, 1.0])
	glow.colors = PackedColorArray([Color(1, 1, 1, 0.98), Color(1, 1, 1, 0.84), Color(1, 1, 1, 0.32),
			Color(1, 1, 1, 0.075), Color(1, 1, 1, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = glow
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.87, 0.87)
	var lamp_colours := [Color(1.0, 0.60, 0.32), Color(0.46, 0.90, 0.94), Color(0.98, 0.48, 0.63)]
	for side: float in [-1.0, 1.0]:
		for i in range(-9, 10):
			var x := side * 3.58
			var z := float(i) * 6.3 + side * 1.51
			var foot := Vector3(x, -0.43, z)
			var top := Vector3(x, 2.66 + 0.18 * cos(float(i) * 2.0), z)
			var bulb := top + Vector3(-side * 0.63, 0.11, 0)
			poles.beam(foot, top, Vector2(0.040, 0.040), Color("#3c3946"))
			poles.beam(top, bulb, Vector2(0.029, 0.029), Color("#3c3946"))
			poles.block(bulb + Vector3.UP * 0.03, Vector3(0.27, 0.059, 0.13), Color("#4c414f"))
			var lamp: Color = lamp_colours[posmod(i + int(side), lamp_colours.size())]
			_bokeh(bulb, quad, texture, lamp)
	var street := Piece.new()
	street.quad(Vector3(-11, -0.43, -68), Vector3(11, -0.43, -68),
			Vector3(11, -0.43, 68), Vector3(-11, -0.43, 68), Models.fin(Color("#31303c")), Vector3.UP)
	street.put(_city, "Asphalt", 1.0, 0.0, true)
	buildings.put(_city, "BuildingSilhouettes", 1.0, 0.0, true)
	windows.put(_city, "WindowGrids", 1.0, 0.0, true)
	poles.put(_city, "StreetLampPosts", 1.0, 0.0, true)


static func _window(windows: Piece, p: Vector3, u: Vector3, out: Vector3, colour: Color) -> void:
	# Two panes with a mullion. The buildings supply the dark gap between them.
	var v := Vector3.UP * 0.23
	for side: float in [-1.0, 1.0]:
		var inner := p + u * (0.08 * side)
		var outer := p + u * side
		windows.quad(inner - v, outer - v, outer + v, inner + v, Models.fin(colour), out)


func _bokeh(at: Vector3, mesh: QuadMesh, texture: Texture2D, colour: Color) -> void:
	var lamp := MeshInstance3D.new()
	lamp.mesh = mesh
	lamp.position = at
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	material.albedo_texture = texture
	material.albedo_color = colour
	lamp.material_override = material
	_city.add_child(lamp)


static func _group(parent: Node3D, label: String) -> Node3D:
	var group := Node3D.new()
	group.name = label
	parent.add_child(group)
	return group


## The cabin, clothing and props share the same flat bevel, with more sides on things that are round.
class Piece extends Models.Shape:
	const CORNERS := [Vector2(-0.72, -1), Vector2(0.72, -1), Vector2(1, -0.72), Vector2(1, 0.72),
			Vector2(0.72, 1), Vector2(-0.72, 1), Vector2(-1, 0.72), Vector2(-1, -0.72)]

	func put(parent: Node3D, label: String, roughness: float, metallic := 0.0, unshaded := false) -> MeshInstance3D:
		var part := MeshInstance3D.new()
		part.name = label
		part.mesh = mesh()
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.roughness = roughness
		material.metallic = metallic
		if unshaded:
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		part.material_override = material
		parent.add_child(part)
		return part

	func ring(centre: Vector3, radii: Vector2) -> PackedVector3Array:
		var points := PackedVector3Array()
		for p: Vector2 in CORNERS:
			points.append(centre + Vector3(p.x * radii.x, 0, p.y * radii.y))
		return points

	static func section_basis(axis: Vector3, ref: Vector3) -> Basis:
		var hint := ref if absf(axis.dot(ref)) < 0.96 else Vector3.RIGHT
		var side := hint.cross(axis).normalized()
		return Basis(side, axis.cross(side), axis)

	func tube(centres: Array, radii: Array, ref: Vector3, colour: Color, sides := 8) -> Array[PackedVector3Array]:
		var rings: Array[PackedVector3Array] = []
		var last := centres.size() - 1
		var previous_side := Vector3.ZERO
		for i in centres.size():
			var axis: Vector3 = (centres[mini(i + 1, last)] - centres[maxi(0, i - 1)]).normalized()
			var basis := section_basis(axis, ref)
			if basis.x.dot(previous_side) < 0.0:
				basis = Basis(-basis.x, -basis.y, axis)
			previous_side = basis.x
			var points := PackedVector3Array()
			for j in sides:
				var angle := TAU * float(j) / float(sides)
				var p := Vector3(radii[i].x * cos(angle), radii[i].y * sin(angle), 0)
				points.append(centres[i] + basis * p)
			rings.append(points)
			if i > 0:
				join(rings[i - 1], points, [colour])
		cap(rings[0], centres[0] - centres[1], colour)
		cap(rings[last], centres[last] - centres[last - 1], colour)
		return rings

	func cross_section(centre: Vector3, along: Vector3, radii: Vector2) -> PackedVector3Array:
		var axis := along.normalized()
		var ref := Vector3.UP if absf(axis.y) < 0.95 else Vector3.BACK
		var side := axis.cross(ref).normalized()
		var normal := side.cross(axis)
		var points := PackedVector3Array()
		for p: Vector2 in CORNERS:
			points.append(centre + side * (p.x * radii.x) + normal * (p.y * radii.y))
		return points

	func join(a: PackedVector3Array, b: PackedVector3Array, colours: Array) -> void:
		var middle := Vector3.ZERO
		for i in a.size():
			middle += a[i] + b[i]
		middle /= 2.0 * float(a.size())
		for i in a.size():
			var j := (i + 1) % a.size()
			var out := (a[i] + a[j] + b[i] + b[j]) * 0.25 - middle
			quad(a[i], a[j], b[j], b[i], Models.fin(colours[i % colours.size()]), out)

	func cap(points: PackedVector3Array, out: Vector3, colour: Color) -> void:
		for i in range(1, points.size() - 1):
			tri(points[0], points[i], points[i + 1], Models.fin(colour), out)

	func stack(sections: Array, colour: Color) -> void:
		var previous := ring(sections[0][0], sections[0][1])
		cap(previous, Vector3.DOWN, colour)
		for i in range(1, sections.size()):
			var next := ring(sections[i][0], sections[i][1])
			join(previous, next, [colour])
			previous = next
		cap(previous, Vector3.UP, colour)

	func block(centre: Vector3, size: Vector3, colour: Color) -> void:
		var r := Vector2(size.x, size.z) * 0.5
		var h := size.y * 0.5
		var bevel := Vector3.UP * minf(h * 0.42, minf(r.x, r.y) * 0.28)
		var bottom := centre - Vector3.UP * h
		var top := centre + Vector3.UP * h
		stack([[bottom, r * 0.87], [bottom + bevel, r], [top - bevel, r], [top, r * 0.87]], colour)

	func beam(a: Vector3, b: Vector3, size: Vector2, colour: Color) -> void:
		var axis := b - a
		var start := cross_section(a, axis, size * 0.5)
		var end := cross_section(b, axis, size * 0.5)
		join(start, end, [colour])
		cap(start, -axis, colour)
		cap(end, axis, colour)

	func disc(centre: Vector3, radius: float, thickness: float, colour: Color, sides := 20) -> void:
		var front := PackedVector3Array()
		var back := PackedVector3Array()
		for i in sides:
			var angle := TAU * float(i) / float(sides)
			var p := centre + Vector3(cos(angle) * radius, sin(angle) * radius, 0)
			front.append(p + Vector3.BACK * thickness * 0.5)
			back.append(p - Vector3.BACK * thickness * 0.5)
		join(front, back, [colour])
		cap(front, Vector3.BACK, colour)
		cap(back, Vector3.FORWARD, colour)

	func hoop(centre: Vector3, radii: Vector2, radius: float, colour: Color, steps := 32) -> void:
		var rings: Array[PackedVector3Array] = []
		for i in steps:
			var angle := TAU * float(i) / float(steps)
			var radial := Vector3(cos(angle), sin(angle), 0)
			var p := centre + Vector3(radial.x * radii.x, radial.y * radii.y, 0)
			var points := PackedVector3Array()
			for j in 8:
				var a := TAU * float(j) / 8.0
				points.append(p + radius * (radial * cos(a) + Vector3.BACK * sin(a)))
			rings.append(points)
		for i in steps:
			join(rings[i], rings[(i + 1) % steps], [colour])
