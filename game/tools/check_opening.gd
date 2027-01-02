extends SceneTree
## The opening's shot of the car (camera_shots.gd, docs/design/opening-flyover.md), without the map: sampled at 60
## frames a second for a car at the guide's start, from above (`open_view`) and from the street (`street_view`):
## - it is short: OPEN_TIME at most MAX_TIME s (2 in PLAN-v3; 3 since the Palace opens it, 1 Jan 2027);
## - its last picture is exactly the driver's own view: no cut at the hand-off;
## - it is smooth: no frame moves the lens more than MAX_STEP m or turns it more than MAX_TURN degrees, and the first
##   and last frames hardly move;
## - from the street the lens never goes under the car's own wheels, never nearer than NEAREST m to the car, and the car
##   is in the picture in every frame.
##   godot --headless --path game --script res://tools/check_opening.gd

const Shots := preload("res://scripts/camera_shots.gd")
const First10 := preload("res://scripts/first10.gd")
const Eyes := preload("res://scripts/eye_view.gd")
const Main := preload("res://scripts/main.gd")
const Fakes := preload("res://tools/fakes.gd")
const Hud := preload("res://scripts/hud.gd")
const FPS := 60.0
const MAX_TIME := 3.0
const MAX_STEP := 0.4
const MAX_TURN := 2.5
const NEAREST := 3.5
const GROUND := 2.0

var _problems := 0


class OpeningGame extends Main:
	func _ready() -> void:
		pass


class OpenStreet extends Fakes.FlatMap:
	func _decks_at(_x: float, _z: float, _feet = null, _skip_rail := false) -> PackedFloat32Array:
		return PackedFloat32Array()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if Shots.OPEN_TIME > MAX_TIME:
		_fail("OPEN_TIME %.1f s is over %.1f s" % [Shots.OPEN_TIME, MAX_TIME])
	for heading: float in [First10.START_HEADING, First10.START_HEADING + 180.0, First10.START_HEADING - 360.0]:
		_above(heading)
		_street(heading)
		_street(heading, true)
	_far_palace()
	_end_reason()
	await _inside_handoff()
	if _problems == 0:
		print("opening: OK (%.1f s, from above and from the street)" % Shots.OPEN_TIME)
	else:
		print("opening: %d problem(s)" % _problems)
	quit(0 if _problems == 0 else 1)


## A late tap and a natural finish must tell the audio owner which way the shot ended.
func _end_reason() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var cam := Camera3D.new()
	world.add_child(cam)
	var shots := Shots.new()
	world.add_child(shots)
	shots.setup(cam, world)
	var reasons: Array[String] = []
	shots.ended.connect(func(what: String) -> void: reasons.append(what))
	for tapped: bool in [true, false]:
		reasons.clear()
		shots.opening(Vector3.ZERO, 0.0, -30.0)
		for frame in 2:
			shots.frame(Transform3D.IDENTITY, 80.0, 1.0 / FPS)
		shots.frame(Transform3D.IDENTITY, 80.0, 1.8)
		if tapped:
			shots.skip()
		for frame in _frames():
			if not shots.playing():
				break
			shots.frame(Transform3D.IDENTITY, 80.0, 1.0 / FPS)
		var expected := "opening skipped" if tapped else "opening"
		if reasons != [expected]:
			_fail("expected '%s' at the audio handoff, got %s" % [expected, reasons])
	world.free()


## The overhead opening lends the camera back for the Inside flight while still holding the HUD.
func _inside_handoff() -> void:
	var was_calm := Main.Access.calm
	Main.Access.calm = false
	var game := OpeningGame.new()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	game.sv = SubViewport.new()
	game.sv.size = Vector2i(960, 540)
	game.add_child(game.sv)
	var world := Node3D.new()
	game.sv.add_child(world)
	game.cam = Camera3D.new()
	game.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	game.car = Main.Car.new()
	game.heli = Main.Heli.new()
	game.sun = DirectionalLight3D.new()
	game.map = OpenStreet.new()
	game.hud = Hud.new()
	game.play_stats = Main.PlayStats.new()
	game.moments = Shots.new()
	game.tod = Main.TimeOfDay.new()
	for node: Node in [game.cam, game.car, game.heli, game.sun, game.map, game.hud, game.play_stats, game.moments, game.tod]:
		world.add_child(node)
	game.hud.hide()
	game.moments.setup(game.cam, world)
	game._opening_on = true
	game.fcam.set_mode(Main.FollowCamera.VIEW_CABIN)
	game.moments.ended.connect(game._on_opening_ended, CONNECT_ONE_SHOT)
	game.moments.opening(game.car.position, 0.0, -30.0)
	var flew := false
	for frame in _frames() + 180:
		await process_frame
		game._update_camera(1.0 / FPS)
		if game.fcam.travelling() and game.fcam.travel > 0.0:
			flew = true
			if not game._opening_on or game.hud.visible or game._camera_source != "player":
				_fail("Inside handoff: the HUD must wait while the player camera flies")
				break
			game.car.throttle = 1.0
			game._read_input(1.0 / FPS)
			if not game.car.parked or game.car.throttle != 0.0:
				_fail("Inside handoff: the pedals must wait while the player camera flies")
				break
		if not game._opening_on:
			break
	if not flew:
		_fail("Inside handoff: the opening cancelled its own camera flight")
	if game._opening_on or not game.hud.visible or game.eyes.effective(game.fcam) != Main.FollowCamera.VIEW_CABIN \
			or game.cam.projection != Camera3D.PROJECTION_PERSPECTIVE:
		_fail("Inside handoff: the HUD did not return over the driver's cabin")
	game.free()
	Main.Access.calm = was_calm


func _above(heading: float) -> void:
	var car := Vector3(First10.START.x, GROUND, First10.START.y)
	var basis := Basis.from_euler(Vector3(deg_to_rad(-30.0), deg_to_rad(heading), 0.0))
	var home := Transform3D(basis, car + basis.z * Shots._distance(80.0))
	var size := 0.0
	var ways: Array[Transform3D] = []
	for i in _frames() + 1:
		var v := Shots.open_view(Shots.open_share(i / FPS), car, home, 80.0)
		if float(v["size"]) < size - 0.001:
			_fail("from above: frame %d zooms back in" % i)
		size = v["size"]
		# The lens itself stands far off for an orthographic view: what counts is the point it looks at.
		var xf: Transform3D = v["xf"]
		ways.append(Transform3D(xf.basis, xf.origin - xf.basis.z * Shots._distance(size)))
	if absf(size - 80.0) > 0.01:
		_fail("from above: the last view is %.1f m, not the driver's 80" % size)
	_smooth("from above", ways, Transform3D(basis, car))


## The Palace at the street's end (far_palace.gd): there from the start to just short of the museum, always nearer than the
## lens's far end and bigger than nothing, and nowhere else: not at its own foot, not on the next street.
func _far_palace() -> void:
	var cam := Camera3D.new()
	var palace := Shots.FarPalace.new()
	root.add_child(cam)
	root.add_child(palace)
	cam.fov = Eyes.HIGH_FOV
	var h := deg_to_rad(First10.START_HEADING)
	var south := Vector2(sin(h), -cos(h))
	for far: float in [140.0, 440.0]:
		cam.far = far
		if Shots.FarPalace.share(First10.START, far) < 0.9:
			_fail("the Palace is missing from the new player's first view (lens %.0f m)" % far)
		for at: Vector2 in [Vector2(-1214.0, 200.0), Vector2(-900.0, -260.0), Vector2(-985.0, 90.0), Vector2(0.0, 0.0)]:
			if Shots.FarPalace.share(at, far) > 0.0:
				_fail("the far Palace shows at %s (lens %.0f m)" % [at, far])
		for m in range(0, 300, 20):
			var p := First10.START + south * m
			var share := Shots.FarPalace.share(p, far)
			cam.global_transform = Transform3D(Basis.looking_at(Vector3(south.x, -0.3, south.y)), Vector3(p.x, GROUND + 7.0, p.y))
			palace.follow(cam, share, GROUND)
			if share > 0.1 and (cam.to_local(palace.global_position).z < -far or palace.scale.x < 0.02 or not palace.visible):
				_fail("the far Palace at %d m: %.0f m deep of %.0f, size %.2f" % [m, -cam.to_local(palace.global_position).z, far, palace.scale.x])
	cam.free()
	palace.free()


func _street(heading: float, from_palace := false) -> void:
	var car := Vector3(First10.START.x, GROUND, First10.START.y)
	var basis := Basis.from_euler(Vector3(deg_to_rad(-Eyes.HIGH_DOWN), deg_to_rad(heading), 0.0))
	var home := Transform3D(basis, car + Vector3(basis.z.x, 0.0, basis.z.z).normalized() * Eyes.HIGH_BACK + Vector3.UP * Eyes.HIGH_UP)
	var ways: Array[Transform3D] = []
	for i in _frames() + 1:
		var xf := Shots.street_view(Shots.open_share(i / FPS), car, home, from_palace)
		ways.append(xf)
		if xf.origin.y < car.y + 0.8 or xf.origin.distance_to(car) < NEAREST:
			_fail("from the street: frame %d stands at %s" % [i, xf.origin - car])
		var off := rad_to_deg((-xf.basis.z).angle_to(car + Vector3.UP - xf.origin))
		if off > Eyes.HIGH_FOV * 0.5:
			_fail("from the street: frame %d has the car %.0f degrees off its middle" % [i, off])
	_smooth("from the street", ways, home)


func _frames() -> int:
	return ceili(Shots.OPEN_TIME * FPS)


func _smooth(label: String, ways: Array[Transform3D], home: Transform3D) -> void:
	var step := 0.0
	var turn := 0.0
	for i in range(1, ways.size()):
		var d := ways[i].origin.distance_to(ways[i - 1].origin)
		step = maxf(step, d)
		turn = maxf(turn, rad_to_deg((-ways[i].basis.z).angle_to(-ways[i - 1].basis.z)))
		if (i == 1 or i == ways.size() - 1) and d > 0.02:
			_fail("%s: frame %d moves %.2f m (not eased at the ends)" % [label, i, d])
	if step > MAX_STEP or turn > MAX_TURN:
		_fail("%s: a frame moves %.2f m and turns %.2f degrees (at most %.2f and %.2f)" % [label, step, turn, MAX_STEP, MAX_TURN])
	var last := ways[-1]
	if last.origin.distance_to(home.origin) > 0.01 or (-last.basis.z).angle_to(-home.basis.z) > 0.001:
		_fail("%s: the last frame is not the driver's view (a cut at the hand-off)" % label)
	print("opening: %s: at most %.2f m and %.2f degrees a frame" % [label, step, turn])


func _fail(why: String) -> void:
	_problems += 1
	print("opening: " + why)
